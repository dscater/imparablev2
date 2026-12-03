<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ProductoPromocion extends Model
{
    protected $fillable = [
        "producto_id",
        "promocion_id",
        "fecha_registro",
        "user_id",
    ];


    public function producto()
    {
        return $this->belongsTo(Producto::class, 'producto_id');
    }

    public function promocion()
    {
        return $this->belongsTo(Promocion::class, 'promocion_id');
    }


    public function user()
    {
        return $this->belongsTo(User::class, 'user_id');
    }
}
