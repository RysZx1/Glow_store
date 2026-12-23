<?php

namespace App\Http\Controllers;

use App\Models\DetailPesanan;
use App\Models\Gudang;
use App\Models\Pelanggan;
use App\Models\Pembayaran;
use App\Models\Pengiriman;
use App\Models\Pesanan;
use App\Models\Produk;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Inertia\Inertia;

class PesananController extends Controller
{
    public function index(Request $request)
    {
        $search = trim((string) $request->query('search', ''));
        $status = $request->query('status');
        $idGudang = $request->query('id_gudang');

        $query = DB::table('v_rekap_pesanan_lengkap');

        if ($search !== '') {
            $query->where(function ($q) use ($search) {
                $q->where('kode_pesanan', 'like', "%{$search}%")
                  ->orWhere('nama_pelanggan', 'like', "%{$search}%");
            });
        }

        if ($status) {
            $query->where('status_pesanan', $status);
        }

        if ($idGudang) {
            $gudang = Gudang::find($idGudang);
            if ($gudang) {
                $query->where('nama_gudang', $gudang->nama_gudang);
            }
        }

        return Inertia::render('Pesanan/Index', [
            'pesanan' => $query->orderByDesc('tanggal_pesan')->get(),
            'pelanggan' => Pelanggan::orderBy('nama')->get(),
            'gudang' => Gudang::orderBy('nama_gudang')->get(),
            'produk' => Produk::whereDate('tanggal_kedaluwarsa', '>=', now()->toDateString())
                ->orderBy('nama_produk')
                ->get(['id_produk', 'kode_sku', 'nama_produk', 'merk', 'harga', 'tanggal_kedaluwarsa']),
            'filters' => [
                'search' => $search,
                'status' => $status,
                'id_gudang' => $idGudang,
            ],
        ]);
    }

    public function show(int $id)
    {
        $pesanan = Pesanan::with(['pelanggan', 'gudang', 'details.produk', 'pembayaran', 'pengiriman'])
            ->findOrFail($id);

        $totalLunas = (float) $pesanan->pembayaran
            ->where('status_bayar', 'lunas')
            ->sum('jumlah_bayar');

        return Inertia::render('Pesanan/Show', [
            'pesanan' => $pesanan,
            'totalLunas' => $totalLunas,
            'sisaTagihan' => max(0, (float) $pesanan->total_harga - $totalLunas),
        ]);
    }

    public function store(Request $request)
    {
        $data = $request->validate([
            'id_pelanggan' => ['required', 'exists:pelanggan,id_pelanggan'],
            'id_gudang' => ['required', 'exists:gudang,id_gudang'],
            'kurir' => ['required', 'string', 'max:50'],
            'items' => ['required', 'array', 'min:1'],
            'items.*.id_produk' => ['required', 'distinct', 'exists:produk,id_produk'],
            'items.*.qty' => ['required', 'integer', 'gt:0'],
        ]);

        try {
            $pesananId = DB::transaction(function () use ($data) {
                $kode = 'INV-' . now()->format('YmdHis');

                $pesanan = Pesanan::create([
                    'kode_pesanan' => $kode,
                    'id_pelanggan' => $data['id_pelanggan'],
                    'id_gudang' => $data['id_gudang'],
                    'tanggal_pesan' => now(),
                    'total_harga' => 0,
                    'status_pesanan' => 'menunggu',
                ]);

                foreach ($data['items'] as $row) {
                    $produk = Produk::findOrFail($row['id_produk']);

                    if ($produk->tanggal_kedaluwarsa->isPast()) {
                        throw new \RuntimeException("Produk {$produk->nama_produk} sudah kedaluwarsa dan tidak boleh dijual.");
                    }

                    $stokAda = DB::table('stok')
                        ->where('id_produk', $produk->id_produk)
                        ->where('id_gudang', $data['id_gudang'])
                        ->first();

                    if (! $stokAda) {
                        throw new \RuntimeException("Produk {$produk->nama_produk} belum terdaftar stoknya di gudang yang dipilih.");
                    }

                    $harga = (float) $produk->harga;
                    $qty = (int) $row['qty'];

                    // Insert detail_pesanan otomatis menjalankan trg_after_insert_detail_pesanan
                    // (kurang stok, catat log_stok 'keluar', & update total_harga).
                    // Jika stok kurang, trg_before_update_stok menolak & memicu ROLLBACK penuh.
                    DetailPesanan::create([
                        'id_pesanan' => $pesanan->id_pesanan,
                        'id_produk' => $produk->id_produk,
                        'qty' => $qty,
                        'harga_satuan' => $harga,
                        'subtotal' => $harga * $qty,
                    ]);
                }

                Pengiriman::create([
                    'id_pesanan' => $pesanan->id_pesanan,
                    'kurir' => $data['kurir'],
                    'no_resi' => null,
                    'tanggal_kirim' => null,
                    'status_kirim' => 'diproses',
                ]);

                return $pesanan->id_pesanan;
            });

            return redirect()->route('pesanan.show', $pesananId)
                ->with('success', 'Pesanan berhasil dibuat! Stok gudang otomatis terpotong.');
        } catch (\Throwable $e) {
            return back()->with('error', 'Checkout gagal (ROLLBACK): ' . $e->getMessage());
        }
    }

    public function bayar(Request $request, int $id)
    {
        $pesanan = Pesanan::findOrFail($id);

        $data = $request->validate([
            'metode_bayar' => ['required', 'string', 'max:50'],
            'jumlah_bayar' => ['required', 'numeric', 'gt:0'],
            'status_bayar' => ['required', 'in:menunggu,lunas,gagal,refund'],
        ]);

        Pembayaran::create([
            'id_pesanan' => $pesanan->id_pesanan,
            'metode_bayar' => $data['metode_bayar'],
            'jumlah_bayar' => $data['jumlah_bayar'],
            'tanggal_bayar' => $data['status_bayar'] === 'lunas' ? now() : null,
            'status_bayar' => $data['status_bayar'],
        ]);

        $totalLunas = (float) Pembayaran::where('id_pesanan', $pesanan->id_pesanan)
            ->where('status_bayar', 'lunas')
            ->sum('jumlah_bayar');

        if ($totalLunas >= (float) $pesanan->total_harga && $pesanan->status_pesanan === 'menunggu') {
            $pesanan->update(['status_pesanan' => 'diproses']);
        }

        return back()->with('success', 'Pembayaran berhasil dicatat.');
    }

    public function updatePengiriman(Request $request, int $id)
    {
        $pesanan = Pesanan::with('pengiriman')->findOrFail($id);

        $data = $request->validate([
            'kurir' => ['required', 'string', 'max:50'],
            'no_resi' => ['nullable', 'string', 'max:100'],
            'status_kirim' => ['required', 'in:diproses,dikirim,selesai,dibatalkan,retur'],
        ]);

        if (in_array($data['status_kirim'], ['dikirim', 'selesai'], true)) {
            $totalLunas = (float) Pembayaran::where('id_pesanan', $pesanan->id_pesanan)
                ->where('status_bayar', 'lunas')
                ->sum('jumlah_bayar');

            if ($totalLunas < (float) $pesanan->total_harga) {
                return back()->with('error', 'Pesanan belum lunas! Tidak bisa diubah ke status dikirim/selesai.');
            }
        }

        $pesanan->pengiriman->update([
            'kurir' => $data['kurir'],
            'no_resi' => $data['no_resi'] ?: null,
            'tanggal_kirim' => $data['status_kirim'] === 'dikirim' ? now() : $pesanan->pengiriman->tanggal_kirim,
            'status_kirim' => $data['status_kirim'],
        ]);

        $pesanan->update(['status_pesanan' => $data['status_kirim']]);

        return back()->with('success', 'Status pengiriman & pesanan berhasil diperbarui.');
    }

    public function batal(Request $request, int $id)
    {
        $data = $request->validate([
            'keterangan' => ['nullable', 'string', 'max:255'],
        ]);

        try {
            DB::statement('CALL sp_batal_pesanan(?, ?, ?)', [
                $id,
                $request->user()->id_user,
                $data['keterangan'] ?: 'Pembatalan pesanan via aplikasi GlowStore',
            ]);

            return back()->with('success', 'Pesanan dibatalkan & stok otomatis dikembalikan ke gudang.');
        } catch (\Throwable $e) {
            return back()->with('error', 'Gagal membatalkan pesanan: ' . $e->getMessage());
        }
    }
}