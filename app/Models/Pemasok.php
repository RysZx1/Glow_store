<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Pemasok extends Model
{
    protected $table = 'pemasok';
    protected $primaryKey = 'id_pemasok';
    public $timestamps = false;

    protected $fillable = ['nama_pemasok', 'telepon', 'email', 'alamat'];

    public function produk()
    {
        return $this->hasMany(Produk::class, 'id_pemasok', 'id_pemasok');
    }
}