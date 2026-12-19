<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class TraspasoDetalle extends Model
{
    protected $fillable = [
        "traspaso_id",
        "ingreso_detalle_id",
        "ingreso_recepcion_id",
        "ingreso_recepcion_destino_id",
        "producto_id",
        "cantidad",
        "cantidad_recibida",
        "diferencia",
        "observacion",
    ];

    public function traspaso()
    {
        return $this->belongsTo(Traspaso::class, 'traspaso_id');
    }

    public function ingreso_detalle()
    {
        return $this->belongsTo(IngresoDetalle::class, 'ingreso_detalle_id');
    }

    public function ingreso_recepcion()
    {
        return $this->belongsTo(IngresoRecepcion::class, 'ingreso_recepcion_id');
    }

    public function ingreso_recepcion_destino()
    {
        return $this->belongsTo(IngresoRecepcion::class, 'ingreso_recepcion_destino_id');
    }

    public function producto()
    {
        return $this->belongsTo(Producto::class, 'producto_id');
    }
}
