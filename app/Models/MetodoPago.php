<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class MetodoPago extends Model
{
    protected $fillable = [
        "nombre",
        "afecta_efectivo",
        "descripcion",
        "icon"
    ];

    protected $casts = [
        'afecta_efectivo' => 'boolean',
    ];

    public function movimiento_metodos()
    {
        return $this->hasMany(
            MovimientoMetodo::class,
            'metodo_pago_id'
        );
    }
}
