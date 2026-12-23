<?php

use App\Http\Controllers\AuthController;
use App\Http\Controllers\DashboardController;
use App\Http\Controllers\LaporanController;
use App\Http\Controllers\MasterController;
use App\Http\Controllers\PesananController;
use App\Http\Controllers\ProdukController;
use App\Http\Controllers\StokController;
use Illuminate\Support\Facades\Route;

Route::get('/', fn () => redirect()->route('login'));

Route::middleware('guest')->group(function () {
    Route::get('/login', [AuthController::class, 'showLogin'])->name('login');
    Route::post('/login', [AuthController::class, 'login'])->name('login.attempt');
});

Route::middleware('auth')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout'])->name('logout');
    Route::get('/dashboard', [DashboardController::class, 'index'])->name('dashboard');

    // Produk & Pencarian/Filter
    Route::get('/produk', [ProdukController::class, 'index'])->name('produk.index');
    Route::post('/produk', [ProdukController::class, 'store'])->middleware('role:admin')->name('produk.store');
    Route::put('/produk/{id}', [ProdukController::class, 'update'])->middleware('role:admin')->name('produk.update');
    Route::delete('/produk/{id}', [ProdukController::class, 'destroy'])->middleware('role:admin')->name('produk.destroy');

    // Stok & Restock (Stored Procedure)
    Route::get('/stok', [StokController::class, 'index'])->name('stok.index');
    Route::post('/stok/restock', [StokController::class, 'restock'])->name('stok.restock');

    // Pesanan, Pembayaran (1:N), Pengiriman (1:1), Batal (Stored Procedure)
    Route::get('/pesanan', [PesananController::class, 'index'])->name('pesanan.index');
    Route::post('/pesanan', [PesananController::class, 'store'])->name('pesanan.store');
    Route::get('/pesanan/{id}', [PesananController::class, 'show'])->name('pesanan.show');
    Route::post('/pesanan/{id}/bayar', [PesananController::class, 'bayar'])->name('pesanan.bayar');
    Route::put('/pesanan/{id}/pengiriman', [PesananController::class, 'updatePengiriman'])->name('pesanan.pengiriman');
    Route::post('/pesanan/{id}/batal', [PesananController::class, 'batal'])->middleware('role:admin')->name('pesanan.batal');

    // 3 Laporan
    Route::get('/laporan', [LaporanController::class, 'index'])->name('laporan.index');

    // Master Data (Khusus Admin)
    Route::middleware('role:admin')->group(function () {
        Route::get('/kategori', [MasterController::class, 'kategori'])->name('kategori.index');
        Route::post('/kategori', [MasterController::class, 'storeKategori'])->name('kategori.store');
        Route::put('/kategori/{id}', [MasterController::class, 'updateKategori'])->name('kategori.update');
        Route::delete('/kategori/{id}', [MasterController::class, 'destroyKategori'])->name('kategori.destroy');

        Route::get('/pemasok', [MasterController::class, 'pemasok'])->name('pemasok.index');
        Route::post('/pemasok', [MasterController::class, 'storePemasok'])->name('pemasok.store');
        Route::put('/pemasok/{id}', [MasterController::class, 'updatePemasok'])->name('pemasok.update');
        Route::delete('/pemasok/{id}', [MasterController::class, 'destroyPemasok'])->name('pemasok.destroy');

        Route::get('/gudang', [MasterController::class, 'gudang'])->name('gudang.index');
        Route::post('/gudang', [MasterController::class, 'storeGudang'])->name('gudang.store');
        Route::put('/gudang/{id}', [MasterController::class, 'updateGudang'])->name('gudang.update');
        Route::delete('/gudang/{id}', [MasterController::class, 'destroyGudang'])->name('gudang.destroy');

        Route::get('/pelanggan', [MasterController::class, 'pelanggan'])->name('pelanggan.index');
        Route::post('/pelanggan', [MasterController::class, 'storePelanggan'])->name('pelanggan.store');
        Route::put('/pelanggan/{id}', [MasterController::class, 'updatePelanggan'])->name('pelanggan.update');
        Route::delete('/pelanggan/{id}', [MasterController::class, 'destroyPelanggan'])->name('pelanggan.destroy');
    });
});