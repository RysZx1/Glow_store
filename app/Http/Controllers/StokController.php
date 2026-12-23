<?php

namespace App\Http\Controllers;

use App\Models\Gudang;
use App\Models\Produk;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Inertia\Inertia;

class StokController extends Controller
{
    public function index(Request $request)
    {
        $search = trim((string) $request->query('search', ''));
        $idGudang = $request->query('id_gudang');
        $statusStok = $request->query('status_stok');

        $query = DB::table('v_stok_kosmetik_gudang');

        if ($search !== '') {
            $query->where(function ($q) use ($search) {
                $q->where('nama_produk', 'like', "%{$search}%")
                  ->orWhere('kode_sku', 'like', "%{$search}%")
                  ->orWhere('merk', 'like', "%{$search}%");
            });
        }

        if ($idGudang) {
            $query->where('id_gudang', $idGudang);
        }

        if ($statusStok) {
            $query->where('status_stok', $statusStok);
        }

        $logs = DB::table('log_stok as l')
            ->join('produk as p', 'l.id_produk', '=', 'p.id_produk')
            ->join('gudang as g', 'l.id_gudang', '=', 'g.id_gudang')
            ->leftJoin('users as u', 'l.id_user', '=', 'u.id_user')
            ->select(
                'l.*',
                'p.kode_sku',
                'p.nama_produk',
                'g.nama_gudang',
                DB::raw("COALESCE(u.nama, 'Sistem Otomatis') as petugas")
            )
            ->orderByDesc('l.waktu')
            ->limit(30)
            ->get();

        return Inertia::render('Stok/Index', [
            'stok' => $query->orderBy('nama_gudang')->orderBy('jumlah_stok')->get(),
            'logs' => $logs,
            'produk' => Produk::orderBy('nama_produk')->get(['id_produk', 'kode_sku', 'nama_produk']),
            'gudang' => Gudang::orderBy('nama_gudang')->get(),
            'filters' => [
                'search' => $search,
                'id_gudang' => $idGudang,
                'status_stok' => $statusStok,
            ],
        ]);
    }

    public function restock(Request $request)
    {
        $data = $request->validate([
            'id_produk' => ['required', 'exists:produk,id_produk'],
            'id_gudang' => ['required', 'exists:gudang,id_gudang'],
            'qty' => ['required', 'integer', 'gt:0'],
            'keterangan' => ['nullable', 'string', 'max:255'],
        ]);

        try {
            DB::statement('CALL sp_restock_produk(?, ?, ?, ?, ?)', [
                $data['id_produk'],
                $data['id_gudang'],
                $request->user()->id_user,
                $data['qty'],
                $data['keterangan'] ?: 'Restock via aplikasi GlowStore',
            ]);

            return back()->with('success', 'Restock berhasil & tercatat di log_stok.');
        } catch (\Throwable $e) {
            return back()->with('error', 'Restock gagal: ' . $e->getMessage());
        }
    }
}