<?php

namespace App\Http\Controllers;

use App\Models\Kategori;
use App\Models\Pemasok;
use App\Models\Produk;
use Illuminate\Database\QueryException;
use Illuminate\Http\Request;
use Inertia\Inertia;

class ProdukController extends Controller
{
    public function index(Request $request)
    {
        $search = trim((string)$request->query('search', ''));
        $idKategori =$request->query('id_kategori');
        $statusExp =$request->query('status_expired');

        $query = Produk::with(['kategori', 'pemasok'])->withSum('stok as total_stok', 'jumlah_stok');

        if ($search !== '') {$query->where(function ($q) use ($search) {
                $q->where('nama_produk', 'like', "\%{$search}%")
                  ->orWhere('kode_sku', 'like', "%{$search}%")
                  ->orWhere('merk', 'like', "%{$search}%");
            });
        }

        if ($idKategori) {
            $query->where('id_kategori',$idKategori);
        }

        if ($statusExp === 'kedaluwarsa') {$query->whereDate('tanggal_kedaluwarsa', '<', now()->toDateString());
        } elseif ($statusExp === 'hampir') {$query->whereDate('tanggal_kedaluwarsa', '>=', now()->toDateString())
                  ->whereDate('tanggal_kedaluwarsa', '<=', now()->addDays(30)->toDateString());
        } elseif ($statusExp === 'aman') {$query->whereDate('tanggal_kedaluwarsa', '>', now()->addDays(30)->toDateString());
        }

        return Inertia::render('Produk/Index', [
            'produk' => $query->orderByDesc('id_produk')->get(),
            'kategori' => Kategori::orderBy('nama_kategori')->get(),
            'pemasok' => Pemasok::orderBy('nama_pemasok')->get(),
            'filters' => [
                'search' => $search,
                'id_kategori' => $idKategori,
                'status_expired' => $statusExp,
            ],
        ]);
    }

    public function store(Request $request)
    {
        $data =$request->validate([
            'kode_sku' => ['required', 'string', 'max:50', 'unique:produk,kode_sku'],
            'id_kategori' => ['required', 'exists:kategori,id_kategori'],
            'id_pemasok' => ['required', 'exists:pemasok,id_pemasok'],
            'nama_produk' => ['required', 'string', 'max:150'],
            'merk' => ['required', 'string', 'max:100'],
            'shade_varian' => ['nullable', 'string', 'max:100'],
            'no_bpom' => ['required', 'string', 'max:50'],
            'harga' => ['required', 'numeric', 'gt:0'],
            'tanggal_kedaluwarsa' => ['required', 'date'],
        ]);

        Produk::create($data);

        return back()->with('success', 'Produk berhasil ditambahkan.');
    }

    public function update(Request $request, int$id)
    {
        $produk = Produk::findOrFail($id);

        $data =$request->validate([
            'kode_sku' => ['required', 'string', 'max:50', 'unique:produk,kode_sku,' . $produk->id_produk . ',id_produk'],
            'id_kategori' => ['required', 'exists:kategori,id_kategori'],
            'id_pemasok' => ['required', 'exists:pemasok,id_pemasok'],
            'nama_produk' => ['required', 'string', 'max:150'],
            'merk' => ['required', 'string', 'max:100'],
            'shade_varian' => ['nullable', 'string', 'max:100'],
            'no_bpom' => ['required', 'string', 'max:50'],
            'harga' => ['required', 'numeric', 'gt:0'],
            'tanggal_kedaluwarsa' => ['required', 'date'],
        ]);

        $produk->update($data);

        return back()->with('success', 'Produk berhasil diperbarui.');
    }

    public function destroy(int $id)
    {
        $produk = Produk::findOrFail($id);

        try {
            $produk->delete();
            return back()->with('success', 'Produk berhasil dihapus.');
        } catch (QueryException $e) {
            return back()->with('error', 'Produk tidak bisa dihapus karena masih terhubung dengan stok atau transaksi.');
        }
    }
}