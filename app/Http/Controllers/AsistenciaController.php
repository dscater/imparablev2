<?php

namespace App\Http\Controllers;

use App\Models\Inscripcion;
use App\Models\Asistencia;
use App\Models\Cliente;
use App\Models\Venta;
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


    public function consultar(): Response
    {
        return Inertia::render('Asistencia/Consultar');
    }

    public function consultaCliente(Request $request): JsonResponse
    {
        $request->validate([
            'token' => [
                'required',
                'string',
                'regex:/^[0-9]+-[0-9]+$/',
            ],
        ]);

        // Separar ID y CI
        [$clienteId, $ci] = explode('-', $request->token, 2);

        // Validar cliente
        $cliente = Cliente::where('id', $clienteId)
            ->where('ci', $ci)
            ->where('status', 1)
            ->first();

        if (!$cliente) {
            return response()->json([
                'success' => false,
                'message' => 'No se encontró un cliente con el código proporcionado.',
            ], 404);
        }

        // INSCRIPCIONES DEL CLIENTE
        $inscripciones = Inscripcion::with([
            'producto',
            'sucursal',
            'venta_detalle',
        ])
            ->where('cliente_id', $cliente->id)
            ->where('status', 1)
            ->orderByDesc('id')
            ->get();

        // VENTAS CON SALDO PENDIENTE
        $ventas = Venta::with([
            'sucursal',
        ])
            ->where('cliente_id', $cliente->id)
            ->where('status', 1)
            ->where('saldo', '>', 0)
            ->orderByDesc('id')
            ->get();

        // RESUMEN
        $totalDeuda = $ventas->sum('saldo');

        return response()->json([
            'success' => true,
            'message' => 'Cliente encontrado correctamente.',

            'data' => [
                'cliente' => $cliente,

                'inscripciones' => $inscripciones,

                'ventas' => $ventas,

                'resumen' => [
                    'total_inscripciones' => $inscripciones->count(),

                    'inscripciones_activas' => $inscripciones
                        ->where('estado', 1)
                        ->count(),

                    'ventas_pendientes' => $ventas->count(),

                    'total_deuda' => $totalDeuda,
                ],
            ],
        ]);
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
