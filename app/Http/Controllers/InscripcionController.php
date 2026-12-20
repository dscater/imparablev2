<?php

namespace App\Http\Controllers;

use App\Http\Requests\InscripcionPausaRequest;
use App\Http\Requests\InscripcionRenovacionRequest;
use App\Http\Requests\InscripcionStoreRequest;
use App\Http\Requests\InscripcionUpdateRequest;
use App\Models\Inscripcion;
use App\Models\User;
use App\Services\InscripcionService;
use Exception;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Response;
use Illuminate\Validation\ValidationException;
use Inertia\Inertia;
use Inertia\Response as ResponseInertia;
use App\Models\InscripcionPausa;
use Carbon\Carbon;
use App\Mail\InscripcionQrMail;
use App\Services\InscripcionQrService;
use App\Services\InscripcionRenovacionService;
use App\Services\MetodoPagoService;
use App\Services\ProductoService;
use Illuminate\Support\Facades\Mail;

class InscripcionController extends Controller
{
    public function __construct(
        private InscripcionService $inscripcionService,
        private ProductoService $producto_service,
        private MetodoPagoService $metodo_pago_service,
    ) {}

    /**
     * Página index
     *P
     * @return Response
     */
    public function index(): ResponseInertia
    {
        $productosPlan = $this->producto_service->listado(1, "PLAN");
        $metodo_pagos = $this->metodo_pago_service->listado();
        //0: INACTIVO, 1:ACTIVO, 2: PAUSADO
        $estados = [
            ["value" => 1, "label" => "ACTIVO"],
            ["value" => 0, "label" => "FINALIZADO"],
            ["value" => 2, "label" => "PAUSADO"],
            ["value" => 3, "label" => "PENDIENTE"],
        ];

        return Inertia::render("Admin/Inscripcions/Index", [
            "productosPlan" => $productosPlan,
            "estados" => $estados,
            "metodo_pagos" => $metodo_pagos,
        ]);
    }

    /**
     * Listado de inscripcions sin ids: 1 y 2
     *
     * @return JsonResponse
     */
    public function listado(): JsonResponse
    {
        return response()->JSON([
            "inscripcions" => $this->inscripcionService->listado()
        ]);
    }

    public function paginado(Request $request)
    {
        $perPage = $request->perPage;
        $page = (int)($request->input("page", 1));
        $search = (string)$request->input("search", "");
        $estado = $request->input("estado", "");
        $producto_id = $request->input("producto_id", "");
        $orderBy = $request->orderBy;
        $orderAsc = $request->orderAsc;

        $columnsSerachLike = [
            "nombre",
            "descripcion",
        ];
        $arrayOrderBy = [];
        if ($orderBy && $orderAsc) {
            $arrayOrderBy = [
                [$orderBy, $orderAsc]
            ];
        }

        $inscripcions = $this->inscripcionService->listadoPaginado(
            $perPage,
            $page,
            $search,
            $estado,
            $producto_id,
            $arrayOrderBy
        );
        return response()->JSON([
            "data" => $inscripcions->items(),
            "total" => $inscripcions->total(),
            "lastPage" => $inscripcions->lastPage()
        ]);
    }

    /**
     * Registrar un nuevo inscripcion
     *
     * @param InscripcionStoreRequest $request
     * @return RedirectResponse|Response
     */
    public function store(InscripcionStoreRequest $request): RedirectResponse|Response
    {
        DB::beginTransaction();
        try {
            // crear el Inscripcion
            // $this->inscripcionService->crear($request->validated());
            DB::commit();
            return redirect()->route("inscripcions.index")->with("bien", "Registro realizado");
        } catch (\Exception $e) {
            DB::rollBack();
            throw ValidationException::withMessages([
                'error' =>  $e->getMessage(),
            ]);
        }
    }

    public function pausar(
        Inscripcion $inscripcion,
        InscripcionPausaRequest $request
    ) {
        DB::beginTransaction();
        try {
            $this->inscripcionService->pausar(
                $request->validated(),
                $inscripcion
            );
            DB::commit();
            return redirect()
                ->route('inscripcions.index')
                ->with('bien', 'Pausa registrada correctamente.');
        } catch (ValidationException $e) {

            DB::rollBack();

            throw $e;
        } catch (\Throwable $e) {
            DB::rollBack();
            throw ValidationException::withMessages([
                'error' => $e->getMessage(),
            ]);
        }
    }

    public function reanudar(Inscripcion $inscripcion)
    {
        DB::transaction(function () use ($inscripcion) {

            // Volver a consultar y bloquear la inscripción
            $inscripcion = Inscripcion::with('producto')
                ->where('status', 1)
                ->lockForUpdate()
                ->findOrFail($inscripcion->id);

            if ((int) $inscripcion->estado !== 2) {
                throw ValidationException::withMessages([
                    'inscripcion' => 'La inscripción no se encuentra pausada.',
                ]);
            }

            $pausa = InscripcionPausa::where('inscripcion_id', $inscripcion->id)
                ->where('estado', 'ACTIVA')
                ->lockForUpdate()
                ->first();

            if (!$pausa) {
                throw ValidationException::withMessages([
                    'pausa' => 'No existe una pausa activa para esta inscripción.',
                ]);
            }

            $hoy = Carbon::today();

            $fechaInicioPausa = Carbon::parse($pausa->fecha_inicio)->startOfDay();

            if ($fechaInicioPausa->gt($hoy)) {
                throw ValidationException::withMessages([
                    'pausa' => 'La pausa todavía no ha comenzado.',
                ]);
            }

            $diasPausaReal = (int) $fechaInicioPausa->diffInDays($hoy);

            $esIndefinido = (int) $inscripcion->producto?->indefinido === 1;

            if (!$esIndefinido && !$pausa->fecha_fin_anterior) {
                throw ValidationException::withMessages([
                    'pausa' => 'No se encontró la fecha de vencimiento anterior.',
                ]);
            }

            $fechaFinNueva = null;

            if (!$esIndefinido) {
                $fechaFinNueva = Carbon::parse($pausa->fecha_fin_anterior)
                    ->startOfDay()
                    ->addDays($diasPausaReal);

                $inscripcion->fecha_fin = $fechaFinNueva->toDateString();
            }

            $pausa->update([
                'estado' => 'FINALIZADA',
                'fecha_fin_nueva' => $fechaFinNueva?->toDateString(),
                'fecha_reactivacion' => now(),
            ]);

            $inscripcion->estado = 1;
            $inscripcion->save();
        });

        return back()->with('bien', 'La inscripción fue reanudada correctamente.');
    }
    /**
     * Mostrar un inscripcion
     *
     * @param Inscripcion $inscripcion
     * @return JsonResponse
     */
    public function show(Inscripcion $inscripcion): JsonResponse
    {
        return response()->JSON($inscripcion);
    }

    public function update(Inscripcion $inscripcion, InscripcionUpdateRequest $request)
    {
        DB::beginTransaction();
        try {
            // actualizar inscripcion
            $this->inscripcionService->actualizar($request->validated(), $inscripcion);
            DB::commit();
            return redirect()->route("inscripcions.index")->with("bien", "Registro actualizado");
        } catch (\Exception $e) {
            DB::rollBack();
            // Log::debug($e->getMessage());
            throw ValidationException::withMessages([
                'error' =>  $e->getMessage(),
            ]);
        }
    }

    /**
     * Eliminar inscripcion
     *
     * @param Inscripcion $inscripcion
     * @return JsonResponse|Response
     */
    public function destroy(Inscripcion $inscripcion, Request $request): JsonResponse|Response|RedirectResponse
    {
        DB::beginTransaction();
        try {
            $this->inscripcionService->eliminar($inscripcion);
            DB::commit();
            if ($request->ajax())
                return response()->JSON([
                    'sw' => true,
                    'message' => 'El registro se eliminó correctamente'
                ], 200);

            return redirect()->route("inscripcions.index")->with("bien", "Registro actualizado");
        } catch (\Exception $e) {
            DB::rollBack();
            throw ValidationException::withMessages([
                'error' =>  $e->getMessage(),
            ]);
        }
    }

    public function verTarjeta(Inscripcion $inscripcion)
    {
        if ($inscripcion->status != 1 || $inscripcion->estado != 1) {
            abort(403, 'La inscripción no está activa.');
        }

        $inscripcion->loadMissing([
            'cliente',
            'user_cliente',
            'producto',
        ]);

        $tarjeta = $this->inscripcionService
            ->generarTarjeta($inscripcion);

        return response($tarjeta, 200, [
            'Content-Type' => 'image/png',
            'Content-Disposition' => 'inline; filename="tarjeta-qr.png"',
            'Cache-Control' => 'private, no-store',
        ]);
    }

    public function descargarTarjeta(Inscripcion $inscripcion)
    {
        if ($inscripcion->status != 1 || $inscripcion->estado != 1) {
            abort(403, 'La inscripción no está activa.');
        }

        $inscripcion->loadMissing([
            'cliente',
            'user_cliente',
            'producto',
        ]);

        $tarjeta = $this->inscripcionService
            ->generarTarjeta($inscripcion);

        return response($tarjeta, 200, [
            'Content-Type' => 'image/png',
            'Content-Disposition' =>
            'attachment; filename="tarjeta-qr-' . $inscripcion->id . '.png"',
            'Cache-Control' => 'private, no-store',
        ]);
    }

    public function enviarQr(Inscripcion $inscripcion)
    {
        // Verificar que la inscripción no esté eliminada
        if ($inscripcion->status != 1) {
            return back()->with('error', 'Inscripción no disponible.');
        }

        // Solo enviar QR de inscripciones activas
        if ($inscripcion->estado != 1) {
            return back()->with(
                'error',
                'La inscripción debe estar activa para enviar el QR.'
            );
        }

        // Cargar relaciones
        $inscripcion->loadMissing([
            'cliente',
            'user_cliente',
            'producto',
        ]);

        // Obtener correo del cliente
        $correo = $inscripcion->cliente?->correo;

        if (!$correo || !filter_var($correo, FILTER_VALIDATE_EMAIL)) {
            return back()->with(
                'error',
                'El cliente no tiene un correo electrónico válido.'
            );
        }

        try {

            // Generar código QR
            $tarjeta = $this->inscripcionService->generarTarjeta($inscripcion);

            // Enviar correo
            Mail::to($correo)->send(
                new InscripcionQrMail($inscripcion, $tarjeta)
            );

            // Registrar fecha de envío
            $inscripcion->update([
                'qr_enviado_at' => now()
            ]);

            return back()->with(
                'bien',
                'Código QR enviado correctamente a ' . $correo
            );
        } catch (\Throwable $e) {

            report($e);

            return back()->with(
                'error',
                'No fue posible enviar el código QR.'
            );
        }
    }


    public function renovar(
        InscripcionRenovacionRequest $request,
        Inscripcion $inscripcion,
        InscripcionRenovacionService $service
    ): RedirectResponse {

        DB::beginTransaction();
        try {
            $venta = $service->renovar(
                $inscripcion,
                $request->validated()
            );
            DB::commit();
            return redirect()
                ->back()
                ->with('bien', 'Renovación realizada correctamente.')
                ->with('url_blank', route('ventas.pdf_rollo', $venta->id));
        } catch (ValidationException $e) {
            DB::rollBack();
            throw $e;
        } catch (\Throwable $e) {
            DB::rollBack();
            report($e);
            throw ValidationException::withMessages([
                'error' => 'No se pudo realizar la renovación: ' . $e->getMessage(),
            ]);
        }
    }
}
