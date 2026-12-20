<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class CobroMetodo extends Model
{
    protected $fillable = [
        "venta_cobro_id",
        "metodo_pago_id",
        "monto",
    ];

    public function venta_cobro()
    {
        return $this->belongsTo(VentaCobro::class, 'venta_cobro_id');
    }

    public function metodo_pago()
    {
        return $this->belongsTo(MetodoPago::class, 'metodo_pago_id');
    }
}
