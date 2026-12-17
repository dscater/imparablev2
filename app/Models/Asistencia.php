<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;


class Asistencia extends Model
{
    protected $fillable = [
        'inscripcion_id',
        'cliente_servicio_id',
        'cliente_id',
        'sucursal_id',
        'fecha',
        'hora',
        'user_id',
        'observacion',
    ];

    protected $casts = [
        'fecha' => 'date:Y-m-d',
    ];

    public function inscripcion()
    {
        return $this->belongsTo(Inscripcion::class);
    }

    public function clienteServicio()
    {
        return $this->belongsTo(ClienteServicio::class);
    }

    public function cliente()
    {
        return $this->belongsTo(Cliente::class);
    }

    public function sucursal()
    {
        return $this->belongsTo(Sucursal::class);
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }
}
