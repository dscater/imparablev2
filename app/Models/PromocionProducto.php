<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class PromocionProducto extends Model
{
    protected $fillable = [
        "promocion_id",
        "producto_id",
        "fecha_registro",
        "user_id",
    ];

    public function promocion()
    {
        return $this->belongsTo(Promocion::class, 'promocion_id');
    }

    public function producto()
    {
        return $this->belongsTo(Producto::class, 'producto_id');
    }

    public function user()
    {
        return $this->belongsTo(User::class, 'user_id');
    }
}
