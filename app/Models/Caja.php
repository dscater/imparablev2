<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Caja extends Model
{
    protected $fillable = [
        'sucursal_id',
        'nombre',
        'descripcion',
        'status',
    ];

    protected $casts = [
        'status' => 'boolean',
    ];

    public function sucursal()
    {
        return $this->belongsTo(Sucursal::class);
    }

    public function aperturas()
    {
        return $this->hasMany(AperturaCaja::class);
    }

    public function aperturaActiva()
    {
        return $this->hasOne(AperturaCaja::class)
            ->where('status', 1);
    }
}
