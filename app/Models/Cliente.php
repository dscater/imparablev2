<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Log;

class Cliente extends Model
{
    use HasFactory;

    protected $fillable = [
        "nombre",
        "paterno",
        "materno",
        "ci",
        "ci_exp",
        "fecha_nac",
        "dir",
        "fono",
        "nom_ref",
        "parentesco_ref",
        "fono_ref",
        "correo",
        "foto",
        "user_id",
        "fecha_registro",
        "status",
    ];

    protected $appends = ["url_foto", "fecha_registro_t", "full_ci", "full_name"];

    public function getFullNameAttribute()
    {
        return $this->nombre . ' ' . $this->paterno . ($this->materno ? ' ' . $this->materno : '');
    }

    public function getFullCiAttribute()
    {
        return $this->ci . ' ' . $this->ci_exp;
    }

    public function getFechaRegistroTAttribute()
    {
        return date("d/m/Y", strtotime($this->fecha_registro));
    }

    public function getUrlFotoAttribute()
    {
        if ($this->foto) {
            return asset("imgs/clientes/" . $this->foto);
        }
        return asset("imgs/clientes/default.png");
    }

    public function scopeBuscarNombre($query, $texto)
    {
        $texto = trim($texto);

        if (empty($texto)) {
            return $query;
        }

        $palabras = preg_split('/\s+/', $texto);

        return $query->where(function ($q) use ($palabras, $texto) {

            // Buscar por CI
            $q->where('ci', 'like', "%{$texto}%");

            // Buscar por nombre completo
            $q->orWhereRaw(
                "CONCAT_WS(' ', nombre, paterno, materno) LIKE ?",
                ["%{$texto}%"]
            );

            // Buscar palabras individuales en cualquier campo
            foreach ($palabras as $palabra) {
                $q->orWhere(function ($sub) use ($palabra) {
                    $sub->where('nombre', 'like', "%{$palabra}%")
                        ->orWhere('paterno', 'like', "%{$palabra}%")
                        ->orWhere('materno', 'like', "%{$palabra}%");
                });
            }
        });
    }


    public function cliente_servicios()
    {
        return $this->hasMany(ClienteServicio::class);
    }

    public function inscripcions()
    {
        return $this->hasMany(Inscripcion::class);
    }

    public function ventas()
    {
        return $this->hasMany(Venta::class);
    }
}
