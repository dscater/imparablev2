<?php

namespace App\Http\Controllers;

use App\Http\Requests\ProductoStoreRequest;
use App\Http\Requests\ProductoUpdateRequest;
use App\Models\Producto;
use App\Models\User;
use App\Services\CategoriaService;
use App\Services\ListaHorarioService;
use App\Services\MarcaService;
use App\Services\ProductoService;
use App\Services\TipoProductoService;
use App\Services\UnidadMedidaService;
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

class ProductoController extends Controller
{
    public function __construct(
        private ProductoService $productoService,
        private TipoProductoService $tipoProductoService,
        private ListaHorarioService $lista_horario_service,
        private UnidadMedidaService $unidadMedidaService,
        private CategoriaService $categoriaService,
        private MarcaService $marcaService
    ) {}

    /**
     * Página index
     *
     * @return Response
     */
    public function index(): ResponseInertia
    {
        return Inertia::render("Admin/Productos/Index");
    }



    public function buscar(Request $request)
    {
        $request->validate([
            'q' => ['required', 'string', 'min:2', 'max:100'],
            'tipo' => ['nullable', 'string', 'in:TODOS,PRODUCTO,SERVICIO,PLAN'],
        ]);

        $busqueda = trim($request->input('q'));
        $tipo = $request->input('tipo');

        return Producto::query()
            ->select([
                'id',
                'codigo',
                'nombre',
                'tipo',
            ])
            ->where('activo', 1)
            ->when(
                $tipo && $tipo !== 'TODOS',
                fn($query) => $query->where('tipo', $tipo)
            )
            ->where(function ($query) use ($busqueda) {
                $query->where('codigo', 'like', "%{$busqueda}%")
                    ->orWhere('nombre', 'like', "%{$busqueda}%");
            })
            ->orderBy('codigo')
            ->limit(20)
            ->get();
    }


    /**
     * Listado de productos sin ids: 1 y 2
     *
     * @return JsonResponse
     */
    public function listado(Request $request): JsonResponse
    {
        return response()->JSON([
            "productos" => $this->productoService->listado($request->input("activo", null))
        ]);
    }

    public function paginado(Request $request)
    {
        $perPage = $request->perPage;
        $page = (int)($request->input("page", 1));
        $search = (string)$request->input("search", "");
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

        $productos = $this->productoService->listadoPaginado($perPage, $page, $search, $columnsSerachLike, $columnsFilter, $columnsBetweenFilter, $arrayOrderBy);
        return response()->JSON([
            "data" => $productos->items(),
            "total" => $productos->total(),
            "lastPage" => $productos->lastPage()
        ]);
    }

    public function create(): ResponseInertia
    {
        $tipo_productos = $this->tipoProductoService->listado();
        $lista_horarios = $this->lista_horario_service->listado();
        $categorias = $this->categoriaService->listado();
        $marcas = $this->marcaService->listado();
        $unidad_medidas = $this->unidadMedidaService->listado();
        return Inertia::render(
            "Admin/Productos/Create",
            [
                "tipo_productos" => $tipo_productos,
                "lista_horarios" => $lista_horarios,
                "categorias" => $categorias,
                "marcas" => $marcas,
                "unidad_medidas" => $unidad_medidas,
            ]
        );
    }

    /**
     * Registrar un nuevo producto
     *
     * @param ProductoStoreRequest $request
     * @return RedirectResponse|Response
     */
    public function store(ProductoStoreRequest $request): RedirectResponse|Response
    {
        DB::beginTransaction();
        try {
            // crear el Producto
            $this->productoService->crear($request->validated());
            DB::commit();
            return redirect()->route("productos.index")->with("bien", "Registro realizado");
        } catch (\Exception $e) {
            DB::rollBack();
            throw ValidationException::withMessages([
                'error' =>  $e->getMessage(),
            ]);
        }
    }

    /**
     * Mostrar un producto
     *
     * @param Producto $producto
     * @return JsonResponse
     */
    public function show(Producto $producto): JsonResponse
    {
        return response()->JSON($producto);
    }

    public function edit(Producto $producto): ResponseInertia
    {
        $tipo_productos = $this->tipoProductoService->listado();
        $lista_horarios = $this->lista_horario_service->listado();
        $categorias = $this->categoriaService->listado();
        $marcas = $this->marcaService->listado();
        $unidad_medidas = $this->unidadMedidaService->listado();
        return Inertia::render(
            "Admin/Productos/Edit",
            [
                "producto" => $producto,
                "tipo_productos" => $tipo_productos,
                "lista_horarios" => $lista_horarios,
                "categorias" => $categorias,
                "marcas" => $marcas,
                "unidad_medidas" => $unidad_medidas,
            ]
        );
    }

    public function update(Producto $producto, ProductoUpdateRequest $request)
    {
        DB::beginTransaction();
        try {
            // actualizar producto
            $this->productoService->actualizar($request->validated(), $producto);
            DB::commit();
            return redirect()->route("productos.index")->with("bien", "Registro actualizado");
        } catch (\Exception $e) {
            DB::rollBack();
            // Log::debug($e->getMessage());
            throw ValidationException::withMessages([
                'error' =>  $e->getMessage(),
            ]);
        }
    }

    /**
     * Eliminar producto
     *
     * @param Producto $producto
     * @return JsonResponse|Response
     */
    public function destroy(Producto $producto): JsonResponse|Response
    {
        DB::beginTransaction();
        try {
            $this->productoService->eliminar($producto);
            DB::commit();
            return response()->JSON([
                'sw' => true,
                'message' => 'El registro se eliminó correctamente'
            ], 200);
        } catch (\Exception $e) {
            DB::rollBack();
            throw ValidationException::withMessages([
                'error' =>  $e->getMessage(),
            ]);
        }
    }

    public function formato()
    {
        return response()->download(
            public_path("files/formato_productos.xlsx"),
            "formato_productos" . time() . ".xlsx"
        );
    }

    public function cargaProductos(Request $request)
    {
        $request->validate([
            "archivo" => [
                "required",
                "file",
                "mimes:xlsx,xls",
                "max:8192",
            ],
        ], [
            "archivo.required" => "Debe seleccionar un archivo.",
            "archivo.file" => "El archivo seleccionado no es válido.",
            "archivo.mimes" => "El archivo debe ser de tipo Excel (.xlsx o .xls).",
            "archivo.max" => "El archivo no debe superar los 8 MB.",
        ]);
        DB::beginTransaction();
        try {
            // crear el Producto
            $datos["archivo"] = $request->file("archivo");
            $this->productoService->cargarProductos($datos);
            DB::commit();
            return redirect()->route("productos.index")->with("bien", "Registro realizado");
        } catch (\Exception $e) {
            DB::rollBack();
            throw ValidationException::withMessages([
                'error' =>  $e->getMessage(),
            ]);
        }
    }
}
