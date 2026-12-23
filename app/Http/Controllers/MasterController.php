<?php

namespace App\Http\Controllers;

use App\Models\Gudang;
use App\Models\Kategori;
use App\Models\Pelanggan;
use App\Models\Pemasok;
use Illuminate\Database\QueryException;
use Illuminate\Http\Request;
use Inertia\Inertia;

class MasterController extends Controller
{
    // --- KATEGORI ---
    public function kategori()
    {
        return Inertia::render('Master/Kategori', [
            'items' => Kategori::withCount('produk')->orderBy('nama_kategori')->get(),
        ]);
    }

    public function storeKategori(Request $request)
    {
        $data = $request->validate([
            'nama_kategori' => ['required', 'string', 'max:100', 'unique:kategori,nama_kategori'],
        ]);
        Kategori::create($data);
        return back()->with('success', 'Kategori berhasil ditambahkan.');
    }

    public function updateKategori(Request $request, int $id)
    {
        $item = Kategori::findOrFail($id);
        $data = $request->validate([
            'nama_kategori' => ['required', 'string', 'max:100', 'unique:kategori,nama_kategori,' . $item->id_kategori . ',id_kategori'],
        ]);
        $item->update($data);
        return back()->with('success', 'Kategori berhasil diperbarui.');
    }

    public function destroyKategori(int $id)
    {
        try {
            Kategori::findOrFail($id)->delete();
            return back()->with('success', 'Kategori berhasil dihapus.');
        } catch (QueryException $e) {
            return back()->with('error', 'Kategori masih dipakai oleh produk (ON DELETE RESTRICT).');
        }
    }

    // --- PEMASOK ---
    public function pemasok()
    {
        return Inertia::render('Master/Pemasok', [
            'items' => Pemasok::withCount('produk')->orderBy('nama_pemasok')->get(),
        ]);
    }

    public function storePemasok(Request $request)
    {
        $data = $request->validate([
            'nama_pemasok' => ['required', 'string', 'max:120'],
            'telepon' => ['required', 'string', 'max:20'],
            'email' => ['nullable', 'email', 'max:100'],
            'alamat' => ['required', 'string'],
        ]);
        Pemasok::create($data);
        return back()->with('success', 'Pemasok berhasil ditambahkan.');
    }

    public function updatePemasok(Request $request, int $id)
    {
        $item = Pemasok::findOrFail($id);
        $data = $request->validate([
            'nama_pemasok' => ['required', 'string', 'max:120'],
            'telepon' => ['required', 'string', 'max:20'],
            'email' => ['nullable', 'email', 'max:100'],
            'alamat' => ['required', 'string'],
        ]);
        $item->update($data);
        return back()->with('success', 'Pemasok berhasil diperbarui.');
    }

    public function destroyPemasok(int $id)
    {
        try {
            Pemasok::findOrFail($id)->delete();
            return back()->with('success', 'Pemasok berhasil dihapus.');
        } catch (QueryException $e) {
            return back()->with('error', 'Pemasok masih menyuplai produk aktif (ON DELETE RESTRICT).');
        }
    }

    // --- GUDANG ---
    public function gudang()
    {
        return Inertia::render('Master/Gudang', [
            'items' => Gudang::withSum('stok as total_unit', 'jumlah_stok')->orderBy('id_gudang')->get(),
        ]);
    }

    public function storeGudang(Request $request)
    {
        $data = $request->validate([
            'nama_gudang' => ['required', 'string', 'max:100'],
            'kota' => ['required', 'string', 'max:100'],
            'alamat' => ['required', 'string'],
        ]);
        Gudang::create($data);
        return back()->with('success', 'Gudang berhasil ditambahkan.');
    }

    public function updateGudang(Request $request, int $id)
    {
        $item = Gudang::findOrFail($id);
        $data = $request->validate([
            'nama_gudang' => ['required', 'string', 'max:100'],
            'kota' => ['required', 'string', 'max:100'],
            'alamat' => ['required', 'string'],
        ]);
        $item->update($data);
        return back()->with('success', 'Gudang berhasil diperbarui.');
    }

    public function destroyGudang(int $id)
    {
        try {
            Gudang::findOrFail($id)->delete();
            return back()->with('success', 'Gudang berhasil dihapus.');
        } catch (QueryException $e) {
            return back()->with('error', 'Gudang masih memiliki stok atau pesanan (ON DELETE RESTRICT).');
        }
    }

    // --- PELANGGAN ---
    public function pelanggan(Request $request)
    {
        $search = trim((string) $request->query('search', ''));
        $query = Pelanggan::withCount('pesanan');

        if ($search !== '') {
            $query->where(function ($q) use ($search) {
                $q->where('nama', 'like', "%{$search}%")
                  ->orWhere('email', 'like', "%{$search}%")
                  ->orWhere('telepon', 'like', "%{$search}%");
            });
        }

        return Inertia::render('Master/Pelanggan', [
            'items' => $query->orderByDesc('id_pelanggan')->get(),
            'filters' => ['search' => $search],
        ]);
    }

    public function storePelanggan(Request $request)
    {
        $data = $request->validate([
            'nama' => ['required', 'string', 'max:100'],
            'email' => ['required', 'email', 'max:100', 'unique:pelanggan,email'],
            'telepon' => ['required', 'string', 'max:20'],
            'alamat' => ['required', 'string'],
        ]);
        Pelanggan::create($data);
        return back()->with('success', 'Pelanggan berhasil ditambahkan.');
    }

    public function updatePelanggan(Request $request, int $id)
    {
        $item = Pelanggan::findOrFail($id);
        $data = $request->validate([
            'nama' => ['required', 'string', 'max:100'],
            'email' => ['required', 'email', 'max:100', 'unique:pelanggan,email,' . $item->id_pelanggan . ',id_pelanggan'],
            'telepon' => ['required', 'string', 'max:20'],
            'alamat' => ['required', 'string'],
        ]);
        $item->update($data);
        return back()->with('success', 'Pelanggan berhasil diperbarui.');
    }

    public function destroyPelanggan(int $id)
    {
        try {
            Pelanggan::findOrFail($id)->delete();
            return back()->with('success', 'Pelanggan berhasil dihapus.');
        } catch (QueryException $e) {
            return back()->with('error', 'Pelanggan sudah memiliki riwayat pesanan (ON DELETE RESTRICT).');
        }
    }
}