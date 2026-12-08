<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class AperturaCaja extends Model
{
    protected $fillable = [
        'caja_id',
        'sucursal_id',
        'user_id',
        'user_cierre_id',

        'fecha_apertura',
        'hora_apertura',
        'monto_apertura',

        'fecha_cierre',
        'hora_cierre',

        'total_ingresos',
        'total_egresos',

        'monto_sistema',
        'monto_real',
        'diferencia',

        'observacion_apertura',
        'observacion_cierre',

        'status',
    ];

    protected $casts = [
        'fecha_apertura' => 'date:Y-m-d',
        'fecha_cierre' => 'date:Y-m-d',

        'monto_apertura' => 'decimal:2',
        'total_ingresos' => 'decimal:2',
        'total_egresos' => 'decimal:2',

        'monto_sistema' => 'decimal:2',
        'monto_real' => 'decimal:2',
        'diferencia' => 'decimal:2',

        'status' => 'boolean',
    ];

    public function caja()
    {
        return $this->belongsTo(Caja::class);
    }

    public function sucursal()
    {
        return $this->belongsTo(Sucursal::class);
    }

    public function usuario()
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    public function usuarioCierre()
    {
        return $this->belongsTo(User::class, 'user_cierre_id');
    }

    public function movimientos()
    {
        return $this->hasMany(
            MovimientoCaja::class,
            'apertura_caja_id'
        );
    }
}
