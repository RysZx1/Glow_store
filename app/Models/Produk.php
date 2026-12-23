<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Produk extends Model
{
    protected $table = 'produk';
    protected $primaryKey = 'id_produk';
    public $timestamps = false;

    protected $fillable = [
        'kode_sku',
        'id_kategori',
        'id_pemasok',
        'nama_produk',
        'merk',
        'shade_varian',
        'no_bpom',
        'harga',
        'tanggal_kedaluwarsa',
    ];

    protected $casts = [
        'harga' => 'decimal:2',
        'tanggal_kedaluwarsa' => 'date:Y-m-d',
    ];

    public function kategori()
    {
        return $this->belongsTo(Kategori::class, 'id_kategori', 'id_kategori');
    }

    public function pemasok()
    {
        return $this->belongsTo(Pemasok::class, 'id_pemasok', 'id_pemasok');
    }

    public function stok()
    {
        return $this->hasMany(Stok::class, 'id_produk', 'id_produk');
    }
}