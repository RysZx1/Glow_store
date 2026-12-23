<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Gudang extends Model
{
    protected $table = 'gudang';
    protected $primaryKey = 'id_gudang';
    public $timestamps = false;

    protected $fillable = ['nama_gudang', 'kota', 'alamat'];

    public function stok()
    {
        return $this->hasMany(Stok::class, 'id_gudang', 'id_gudang');
    }

    public function pesanan()
    {
        return $this->hasMany(Pesanan::class, 'id_gudang', 'id_gudang');
    }
}