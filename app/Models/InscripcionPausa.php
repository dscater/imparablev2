<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class InscripcionPausa extends Model
{
    protected $fillable = [
        'inscripcion_id',
        'fecha_solicitud',
        'fecha_inicio',
        'fecha_fin_pausa',
        'dias_pausa',
        'dias_restantes',
        'fecha_fin_anterior',
        'fecha_fin_nueva',
        'justificacion',
        'estado',
        'user_id',
        'user_aplicacion_id',
        'fecha_aplicacion',
        'fecha_reactivacion',
    ];

    protected function casts(): array
    {
        return [
            'fecha_solicitud' => 'date:Y-m-d',
            'fecha_inicio' => 'date:Y-m-d',
            'fecha_fin_pausa' => 'date:Y-m-d',
            'fecha_fin_anterior' => 'date:Y-m-d',
            'fecha_fin_nueva' => 'date:Y-m-d',
            'fecha_aplicacion' => 'datetime',
            'fecha_reactivacion' => 'datetime',
        ];
    }

    public function inscripcion()
    {
        return $this->belongsTo(Inscripcion::class);
    }

    public function user()
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    public function user_aplicacion()
    {
        return $this->belongsTo(User::class, 'user_aplicacion_id');
    }
}
