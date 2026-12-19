<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class IngresoRecepcion extends Model
{
    protected $fillable = [
        "ingreso_producto_id",
        "ingreso_detalle_id",
        "sucursal_id",
        "producto_id",
        "cantidad",
        "cantidad_fisica", // Cantidad que ingresa al stock existente del lote
        "cantidad_salida", // Cantidad salida del lote
        "disponible", // Cantidad disponible del lote
        "fecha_vencimiento",
        "costo",
        "subtotal",
        "tipo_origen", // INGRESO, TRASPASO
        "traspaso_detalle_id",
        "tipo", // RECEPCION: lo que se recibio y distribuyo a los almacenes, FALTANTE: lo que se recibio segun faltantes de RECEPCION
        "fecha",
        "hora",
        "user_id",
    ];

    public function ingreso_producto()
    {
        return $this->belongsTo(IngresoProducto::class, 'ingreso_producto_id');
    }

    public function ingreso_detalle()
    {
        return $this->belongsTo(IngresoDetalle::class, 'ingreso_detalle_id');
    }

    public function kardex_productos()
    {
        return $this->hasMany(KardexProducto::class, 'ingreso_recepcion_id');
    }

    public function traspaso_detalle()
    {
        return $this->belongsTo(TraspasoDetalle::class, 'traspaso_detalle_id');
    }

    public function sucursal()
    {
        return $this->belongsTo(Sucursal::class, 'sucursal_id');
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
