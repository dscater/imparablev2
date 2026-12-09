<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class MovimientoMetodo extends Model
{
    protected $fillable = [
        "movimiento_caja_id",
        "metodo_pago_id",
        "monto",
        "afecta_efectivo",
    ];

    protected $casts = [
        'afecta_efectivo' => 'boolean',
        'monto' => 'decimal:2',
    ];


    public function movimiento_caja()
    {
        return $this->belongsTo(MovimientoCaja::class, 'movimiento_caja_id');
    }

    public function metodo_pago()
    {
        return $this->belongsTo(MetodoPago::class, 'metodo_pago_id');
    }
}
