<?php

namespace App\Http\Controllers;

use Illuminate\Support\Facades\DB;
use Inertia\Inertia;

class LaporanController extends Controller
{
    public function index()
    {
        // Laporan 1: Penjualan & Omzet
        $penjualan = DB::table('detail_pesanan as dp')
            ->join('produk as p', 'dp.id_produk', '=', 'p.id_produk')
            ->join('pesanan as ps', 'dp.id_pesanan', '=', 'ps.id_pesanan')
            ->whereNotIn('ps.status_pesanan', ['dibatalkan', 'retur'])
            ->select(
                'p.kode_sku',
                'p.nama_produk',
                'p.merk',
                DB::raw('SUM(dp.qty) as total_terjual'),
                DB::raw('SUM(dp.subtotal) as total_pendapatan')
            )
            ->groupBy('p.id_produk', 'p.kode_sku', 'p.nama_produk', 'p.merk')
            ->orderByDesc('total_terjual')
            ->get();

        $ringkasanOmzet = DB::table('pesanan')
            ->whereIn('status_pesanan', ['selesai', 'dikirim', 'diproses'])
            ->selectRaw('COUNT(*) as jumlah_pesanan, COALESCE(SUM(total_harga), 0) as total_omzet')
            ->first();

        // Laporan 2: Stok, Restock & Kedaluwarsa (dari VIEW)
        $stok = DB::table('v_stok_kosmetik_gudang')
            ->orderByRaw("FIELD(status_stok, 'Kedaluwarsa', 'Perlu Restock', 'Aman')")
            ->orderBy('nama_gudang')
            ->get();

        // Laporan 3: Pembayaran & Pengiriman (dari VIEW)
        $pembayaranPengiriman = DB::table('v_rekap_pesanan_lengkap')
            ->orderByDesc('tanggal_pesan')
            ->get();

        return Inertia::render('Laporan/Index', [
            'penjualan' => $penjualan,
            'ringkasanOmzet' => $ringkasanOmzet,
            'stok' => $stok,
            'pembayaranPengiriman' => $pembayaranPengiriman,
        ]);
    }
}