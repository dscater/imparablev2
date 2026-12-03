<?php

namespace App\Http\Controllers;

use App\Models\Promocion;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;

class ProductoPromocionController extends Controller
{

    public function index(Promocion $promocion)
    {
        return $promocion->producto_promocions()
            ->with(['producto:id,codigo,nombre,tipo'])
            ->get()
            ->pluck('producto')
            ->filter()
            ->values();
    }


    public function sync(Request $request, Promocion $promocion)
    {
        $request->validate([
            'productos' => ['present', 'array'],
            'productos.*' => [
                'required',
                'integer',
                'distinct',
                Rule::exists('productos', 'id')
                    ->when($promocion->tipo !== 'TODOS', function ($query) use ($promocion) {
                        $query->where('tipo', $promocion->tipo);
                    })
                    ->where('activo', 1),
            ],
        ], [
            'productos.*.exists' => 'Uno o varios productos no existen, están inactivos o no corresponden al tipo de promoción seleccionado.',
        ]);

        DB::transaction(function () use ($request, $promocion) {

            $ids = $request->productos;

            // Eliminar las asignaciones que ya no están seleccionadas
            $promocion->producto_promocions()
                ->whereNotIn('producto_id', $ids)
                ->delete();

            // Registrar las nuevas asignaciones
            $fechaActual = now();
            $user = Auth::user();
            foreach ($ids as $productoId) {
                $promocion->producto_promocions()->firstOrCreate([
                    'producto_id' => $productoId,
                    "fecha_registro" => $fechaActual,
                    "user_id" => $user->id
                ]);
            }
        });

        return back()->with(
            'success',
            'Productos de la promoción actualizados correctamente.'
        );
    }
}
