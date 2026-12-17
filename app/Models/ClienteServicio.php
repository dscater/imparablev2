<?php

namespace App\Models;

use Carbon\Carbon;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class ClienteServicio extends Model
{
    use HasFactory;

    protected $fillable = [
        "sucursal_id",
        "user_cliente_id",
        'cliente_id',
        'producto_id',
        'venta_detalle_id',
        'fecha_inicio',
        'fecha_fin',
        'indefinido',
        'sesiones_totales',
        'sesiones_utilizadas',
        'estado', //0: FINALIZADO, 1:ACTIVO, 2: PAUSADO, 3:PENDIENTE
        'observacion',
        'fecha_registro',
        "user_id",
        "status", //0: ELIMINADO, 1:ACTIVO
    ];

    protected $casts = [
        'fecha_inicio' => 'date:Y-m-d',
        'fecha_fin' => 'date:Y-m-d',
        'fecha_registro' => 'datetime:Y-m-d H:i:s',
        'indefinido' => 'boolean',
        'sesiones_totales' => 'integer',
        'sesiones_utilizadas' => 'integer',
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
            return $this->sesiones_totales - $this->sesiones_utilizadas;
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
        return $this->belongsTo(Sucursal::class);
    }

    public function user_cliente()
    {
        return $this->belongsTo(User::class, 'user_cliente_id');
    }

    public function cliente()
    {
        return $this->belongsTo(Cliente::class);
    }

    public function producto()
    {
        return $this->belongsTo(Producto::class);
    }

    public function venta_detalle()
    {
        return $this->belongsTo(VentaDetalle::class);
    }

    public function user()
    {
        return $this->belongsTo(User::class, 'user_id');
    }
}
