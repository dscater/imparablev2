<?php

namespace App\Http\Controllers;

use App\Models\Inscripcion;
use App\Models\Asistencia;
use App\Services\AsistenciaService;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Illuminate\Validation\ValidationException;
use Inertia\Inertia;
use Inertia\Response;

class AsistenciaController extends Controller
{

    public function __construct(
        private AsistenciaService $asistencia_service,
    ) {}

    /**
     * Pantalla principal del control de asistencia.
     */
    public function index(): Response
    {
        return Inertia::render('Admin/Asistencia/Index');
    }

    /**
     * Validar QR y registrar acceso.
     */
    public function validar(Request $request): JsonResponse
    {
        $request->validate([
            'token' => [
                'required',
                'string',
                'max:50',
                'regex:/^[0-9]+-[0-9]+$/'
            ],
            'tipo' => [
                'required',
                'in:PLAN,SERVICIO'
            ],
        ]);

        try {

            $resultado = $this->asistencia_service->validar(
                $request->token,
                $request->tipo
            );

            return response()->json($resultado);
        } catch (ValidationException $e) {

            return response()->json([
                'success' => false,
                'message' => collect($e->errors())->flatten()->first(),
            ], 422);
        } catch (\Throwable $e) {

            report($e);

            return response()->json([
                'success' => false,
                'message' => 'No fue posible procesar la validación.'
            ], 500);
        }
    }

    /**
     * Historial reciente de asistencias.
     */
    public function historial(): JsonResponse
    {
        try {

            $asistencias = Asistencia::with([
                'cliente',
                'inscripcion.producto',
                'clienteServicio.producto',
                'sucursal',
            ])
                ->latest('fecha')
                ->latest('hora')
                ->limit(20)
                ->get()
                ->map(function ($item) {

                    $esServicio = $item->cliente_servicio_id !== null;

                    return [
                        'id' => $item->id,

                        'cliente' => $item->cliente?->full_name
                            ?? $item->cliente?->nombre,

                        'tipo' => $esServicio ? 'SERVICIO' : 'PLAN',

                        'producto' => $esServicio
                            ? $item->clienteServicio?->producto?->nombre
                            : $item->inscripcion?->producto?->nombre,

                        'sucursal' => $item->sucursal?->nombre,

                        'fecha' => Carbon::parse($item->fecha)->format('d/m/Y'),

                        'hora' => Carbon::parse($item->hora)->format('H:i'),
                    ];
                });

            return response()->json([
                'data' => $asistencias
            ]);
        } catch (\Throwable $e) {

            report($e);

            return response()->json([
                'success' => false,
                'message' => 'No fue posible obtener el historial.'
            ], 500);
        }
    }
}
