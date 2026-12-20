<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Carbon\Carbon;

class Inscripcion extends Model
{
    protected $fillable = [
        "sucursal_id",
        "user_cliente_id",
        "cliente_id",
        "producto_id",
        "venta_detalle_id",
        "inscripcion_origen_id", // PARA RENOVACIONES
        "declaracion_jurada", // SI LA EDAD DEL INSCRITO ES MENOR A 18 AÑOS
        "fecha_inicio",
        "estado", //0: FINALIZADO, 1:ACTIVO, 2: PAUSADO, 3:PENDIENTE
        "dias_restantes",
        "fecha_fin",
        "fecha",
        "hora",
        "user_id",
        "status", //0: ELIMINADO, 1:ACTIVO
    ];

    protected $appends = [
        'dias_restantes_calculados',
    ];

    public function getDiasRestantesCalculadosAttribute()
    {
        // Si el producto no está disponible, no calcular
        if (!$this->producto) {
            return null;
        }

        // Si el producto tiene duración indefinida
        if ($this->producto->indefinido == 1) {
            return null;
        }

        // Si la inscripción está pausada
        if ($this->estado == 2) {
            return $this->dias_restantes;
        }

        if (!$this->fecha_fin) {
            return null;
        }

        $fecha_inicio = Carbon::parse($this->fecha_inicio)->startOfDay();
        $hoy = Carbon::now("America/La_Paz")->format("Y-m-d");
        if ($this->fecha_inicio < $hoy) {
            $fecha_inicio = Carbon::parse($hoy)->startOfDay();
        }
        $fechaFin = Carbon::parse($this->fecha_fin)->startOfDay();

        return max(0, (int) $fecha_inicio->diffInDays($fechaFin, false) + 1);
    }

    public function sucursal()
    {
        return $this->belongsTo(Sucursal::class, 'sucursal_id');
    }

    public function user_cliente()
    {
        return $this->belongsTo(User::class, 'user_cliente_id');
    }

    public function user()
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    public function asistencias()
    {
        return $this->hasMany(Asistencia::class);
    }

    public function pausas()
    {
        return $this->hasMany(InscripcionPausa::class);
    }

    public function pausaActiva()
    {
        return $this->hasOne(InscripcionPausa::class)
            ->where('estado', 'ACTIVA');
    }

    public function pausaProgramada()
    {
        return $this->hasOne(InscripcionPausa::class)
            ->where('estado', 'PROGRAMADA');
    }

    public function cliente()
    {
        return $this->belongsTo(Cliente::class, 'cliente_id');
    }

    public function producto()
    {
        return $this->belongsTo(Producto::class, 'producto_id');
    }

    public function venta_detalle()
    {
        return $this->belongsTo(VentaDetalle::class, 'venta_detalle_id');
    }

    public function inscripcionOrigen()
    {
        return $this->belongsTo(Inscripcion::class, 'inscripcion_origen_id');
    }

    public function renovaciones()
    {
        return $this->hasMany(Inscripcion::class, 'inscripcion_origen_id');
    }
}
