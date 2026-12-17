<?php

namespace App\Http\Controllers;

use App\Http\Requests\ClienteServicioStoreRequest;
use App\Http\Requests\ClienteServicioUpdateRequest;
use App\Models\ClienteServicio;
use App\Models\User;
use App\Services\ClienteServicioService;
use App\Services\ProductoService;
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
use Carbon\Carbon;

class ClienteServicioController extends Controller
{
    public function __construct(
        private ClienteServicioService $cliente_servicioService,
        private ProductoService $producto_service,

    ) {}

    /**
     * Página index
     *
     * @return Response
     */
    public function index(): ResponseInertia
    {
        $productosServicio = $this->producto_service->listado(1, "SERVICIO");
        //0: INACTIVO, 1:ACTIVO, 2: PAUSADO
        $estados = [
            ["value" => 1, "label" => "ACTIVO"],
            ["value" => 0, "label" => "FINALIZADO"],
            // ["value" => 2, "label" => "PAUSADO"],
        ];
        return Inertia::render("Admin/ClienteServicios/Index", [
            "productosServicio" => $productosServicio,
            "estados" => $estados,
        ]);
    }

    /**
     * Listado de cliente_servicios sin ids: 1 y 2
     *
     * @return JsonResponse
     */
    public function listado(): JsonResponse
    {
        return response()->JSON([
            "cliente_servicios" => $this->cliente_servicioService->listado()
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
        $columnsFilter = [];
        $columnsBetweenFilter = [];
        $arrayOrderBy = [];
        if ($orderBy && $orderAsc) {
            $arrayOrderBy = [
                [$orderBy, $orderAsc]
            ];
        }

        $cliente_servicios = $this->cliente_servicioService->listadoPaginado(
            $perPage,
            $page,
            $search,
            $estado,
            $producto_id,
            $arrayOrderBy
        );
        return response()->JSON([
            "data" => $cliente_servicios->items(),
            "total" => $cliente_servicios->total(),
            "lastPage" => $cliente_servicios->lastPage()
        ]);
    }

    /**
     * Registrar un nuevo cliente_servicio
     *
     * @param ClienteServicioStoreRequest $request
     * @return RedirectResponse|Response
     */
    public function store(ClienteServicioStoreRequest $request): RedirectResponse|Response
    {
        DB::beginTransaction();
        try {
            // crear el ClienteServicio
            // $this->cliente_servicioService->crear($request->validated());
            DB::commit();
            return redirect()->route("cliente_servicios.index")->with("bien", "Registro realizado");
        } catch (\Exception $e) {
            DB::rollBack();
            throw ValidationException::withMessages([
                'error' =>  $e->getMessage(),
            ]);
        }
    }

    /**
     * Mostrar un cliente_servicio
     *
     * @param ClienteServicio $cliente_servicio
     * @return JsonResponse
     */
    public function show(ClienteServicio $cliente_servicio): JsonResponse
    {
        return response()->JSON($cliente_servicio);
    }

    public function update(ClienteServicio $cliente_servicio, ClienteServicioUpdateRequest $request)
    {
        DB::beginTransaction();
        try {
            // actualizar cliente_servicio
            $this->cliente_servicioService->actualizar($request->validated(), $cliente_servicio);
            DB::commit();
            return redirect()->route("cliente_servicios.index")->with("bien", "Registro actualizado");
        } catch (\Exception $e) {
            DB::rollBack();
            // Log::debug($e->getMessage());
            throw ValidationException::withMessages([
                'error' =>  $e->getMessage(),
            ]);
        }
    }

    /**
     * Eliminar cliente_servicio
     *
     * @param ClienteServicio $cliente_servicio
     * @return JsonResponse|Response
     */
    public function destroy(ClienteServicio $cliente_servicio, Request $request): JsonResponse|Response|RedirectResponse
    {
        DB::beginTransaction();
        try {
            $this->cliente_servicioService->eliminar($cliente_servicio);
            DB::commit();
            if ($request->ajax())
                return response()->JSON([
                    'sw' => true,
                    'message' => 'El registro se eliminó correctamente'
                ], 200);

            return redirect()->route("cliente_servicios.index")->with("bien", "Registro actualizado");
        } catch (\Exception $e) {
            DB::rollBack();
            throw ValidationException::withMessages([
                'error' =>  $e->getMessage(),
            ]);
        }
    }
}
