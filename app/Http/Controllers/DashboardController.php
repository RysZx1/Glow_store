<?php

namespace App\Http\Controllers;

use Illuminate\Support\Facades\DB;
use Inertia\Inertia;

class DashboardController extends Controller
{
    public function index()
    {
        $totalProduk = DB::table('produk')->count();
        $totalPelanggan = DB::table('pelanggan')->count();
        $totalPesanan = DB::table('pesanan')->count();
        $totalOmzet = (float) DB::table('pesanan')
            ->whereIn('status_pesanan', ['selesai', 'dikirim'])
            ->sum('total_harga');

        $perluRestock = DB::table('v_stok_kosmetik_gudang')
            ->where('status_stok', 'Perlu Restock')
            ->orderBy('jumlah_stok')
            ->get();

        $kedaluwarsa = DB::table('v_stok_kosmetik_gudang')
            ->where('status_stok', 'Kedaluwarsa')
            ->get();

        $pesananTerbaru = DB::table('v_rekap_pesanan_lengkap')
            ->orderByDesc('tanggal_pesan')
            ->limit(6)
            ->get();

        return Inertia::render('Dashboard', [
            'stats' => [
                'total_produk' => $totalProduk,
                'total_pelanggan' => $totalPelanggan,
                'total_pesanan' => $totalPesanan,
                'total_omzet' => $totalOmzet,
                'jumlah_restock' => $perluRestock->count(),
                'jumlah_kedaluwarsa' => $kedaluwarsa->count(),
            ],
            'perluRestock' => $perluRestock,
            'kedaluwarsa' => $kedaluwarsa,
            'pesananTerbaru' => $pesananTerbaru,
        ]);
    }
}