<?php

namespace App\Http\Controllers;

use App\Models\Caja;
use App\Models\AperturaCaja;
use App\Services\ArqueoCajaService;
use App\Services\CajaService;
use App\Services\SucursalService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\Facades\Log;
use Illuminate\Validation\ValidationException;
use Inertia\Inertia;
use Inertia\Response as ResponseInertia;

class AperturaCajaController extends Controller
{

    public function __construct(
        private CajaService  $caja_service,
        private SucursalService $sucursal_service
    ) {}

    public function index(Request $request): ResponseInertia
    {
        $sucursals = $this->sucursal_service->listado(1);

        $sucursalSeleccionada = $request->input('sucursal_id');
        $sucursalIds = $sucursals->pluck('id')->all();
        // Validar la sucursal cuando se selecciona una específica.
        if (
            !empty($sucursalSeleccionada) &&
            !$sucursals->contains('id', (int) $sucursalSeleccionada)
        ) {
            abort(403, 'No tienes autorización para consultar esta sucursal.');
        }

        $cajas = $this->caja_service->listado($sucursalIds, $sucursalSeleccionada);

        $miApertura = $this->caja_service->miApertura($sucursalSeleccionada);

        return Inertia::render('Admin/OperacionCajas/Index', [
            'cajas' => $cajas,
            'sucursales' => $sucursals,
            'sucursalSeleccionada' => $sucursalSeleccionada ?? '',
            'miApertura' => $miApertura,
        ]);
    }

    public function abrir(Request $request)
    {
        $datos = $request->validate([
            'caja_id' => 'required|exists:cajas,id',
            'monto_apertura' => 'required|numeric|min:0',
            'observacion_apertura' => 'nullable|string|max:1000',
        ]);

        $caja = Caja::findOrFail($datos['caja_id']);

        // Gate::authorize(
        //     'operar-sucursal',
        //     $caja->sucursal_id
        // );

        DB::transaction(function () use ($datos, $request) {

            $caja = Caja::where('id', $datos['caja_id'])
                ->lockForUpdate()
                ->firstOrFail();

            if (!$caja->status) {
                throw ValidationException::withMessages([
                    'caja_id' => 'La caja se encuentra inactiva.',
                ]);
            }

            // Comprobar si ya existe una apertura.
            $existe = AperturaCaja::where('caja_id', $caja->id)
                ->where('status', 1)
                ->exists();

            if ($existe) {
                throw ValidationException::withMessages([
                    'caja_id' => 'Esta caja ya se encuentra abierta.',
                ]);
            }

            $ahora = now();

            AperturaCaja::create([

                'caja_id' => $caja->id,

                'sucursal_id' => $caja->sucursal_id,

                'user_id' => $request->user()->id,

                'fecha_apertura' => $ahora->toDateString(),

                'hora_apertura' => $ahora->format('H:i:s'),

                'monto_apertura' => $datos['monto_apertura'],

                'observacion_apertura' =>
                $datos['observacion_apertura'] ?? null,

                'status' => 1,
            ]);
        }, 3);

        return back()->with(
            'bien',
            'Caja abierta correctamente.'
        );
    }

    public function arqueo(AperturaCaja $apertura)
    {
        // Gate::authorize(
        //     'operar-sucursal',
        //     $apertura->sucursal_id
        // );

        if (!$apertura->status) {
            throw ValidationException::withMessages([
                'apertura' => 'Esta caja ya se encuentra cerrada.',
            ]);
        }

        $resumen = app(ArqueoCajaService::class)
            ->calcular($apertura);

        return response()->json([
            'apertura' => $apertura->load([
                'caja',
                'usuario',
            ]),

            'resumen' => $resumen,
        ]);
    }

    public function cerrar(
        Request $request,
        AperturaCaja $apertura,
        ArqueoCajaService $arqueoService
    ) {
        $datos = $request->validate([
            'monto_real' => 'required|numeric|min:0',
            'observacion_cierre' => 'nullable|string|max:1000',
        ]);

        Gate::authorize(
            'operar-sucursal',
            $apertura->sucursal_id
        );

        DB::transaction(function () use (
            $apertura,
            $datos,
            $request,
            $arqueoService
        ) {

            // Bloquear la caja.
            Caja::where('id', $apertura->caja_id)
                ->lockForUpdate()
                ->firstOrFail();

            // Bloquear la apertura.
            $apertura = AperturaCaja::where('id', $apertura->id)
                ->lockForUpdate()
                ->firstOrFail();

            if (!$apertura->status) {
                throw ValidationException::withMessages([
                    'apertura' => 'Esta caja ya fue cerrada.',
                ]);
            }

            // Calcular nuevamente los datos en el servidor.
            $resumen = $arqueoService->calcular($apertura);

            $montoSistema = $resumen['saldo_efectivo'];

            $montoReal = round((float) $datos['monto_real'], 2);

            $diferencia = round(
                $montoReal - $montoSistema,
                2
            );

            $ahora = now();

            $apertura->update([

                'user_cierre_id' => $request->user()->id,

                'fecha_cierre' => $ahora->toDateString(),

                'hora_cierre' => $ahora->format('H:i:s'),

                'total_ingresos' => $resumen['total_ingresos'],

                'total_egresos' => $resumen['total_egresos'],

                'monto_sistema' => $montoSistema,

                'monto_real' => $montoReal,

                'diferencia' => $diferencia,

                'observacion_cierre' =>
                $datos['observacion_cierre'] ?? null,

                'status' => 0,
            ]);
        }, 3);

        return back()->with(
            'bien',
            'Caja cerrada correctamente.'
        );
    }
}
