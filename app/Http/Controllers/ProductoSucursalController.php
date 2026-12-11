<?php

namespace App\Http\Controllers;

use App\Http\Requests\ProductoSucursalStoreRequest;
use App\Http\Requests\ProductoSucursalUpdateRequest;
use App\Models\Producto;
use App\Models\ProductoSucursal;
use App\Models\User;
use App\Services\CategoriaService;
use App\Services\MarcaService;
use App\Services\ProductoSucursalService;
use App\Services\SucursalService;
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

class ProductoSucursalController extends Controller
{
    public function __construct(
        private ProductoSucursalService $producto_sucursalService,
        private SucursalService $sucursal_service,
        private CategoriaService $categoria_service,
        private MarcaService $marca_service,

    ) {}

    /**
     * Página index
     *
     * @return Response
     */
    public function index(): ResponseInertia
    {
        $sucursals = $this->sucursal_service->listado(1);
        $categorias = $this->categoria_service->listado();
        $marcas = $this->marca_service->listado();

        return Inertia::render("Admin/ProductoSucursals/Index", [
            "sucursals" => $sucursals,
            "categorias" => $categorias,
            "marcas" => $marcas,
        ]);
    }

    public function buscarVenta(Request $request)
    {
        $request->validate([
            'sucursal_id' => 'required|exists:sucursals,id',
            'q' => 'required|string|min:2|max:100',
        ]);

        $sucursalId = $request->sucursal_id;
        $busqueda = trim($request->q);

        if (
            Auth::user()->tipo !== 'ADMINISTRACIÓN' &&
            (int) $sucursalId !== (int) Auth::user()->sucursal_id
        ) {
            abort(403, 'No tienes permiso para consultar esta sucursal.');
        }

        // Subconsulta para obtener el stock total por producto
        $stockQuery = DB::table('producto_sucursals')
            ->select(
                'producto_id',
                DB::raw('COALESCE(SUM(stock_actual), 0) as stock_total')
            )
            ->where('sucursal_id', $sucursalId)
            ->when(
                Auth::user()->tipo !== 'ADMINISTRACIÓN',
                function ($query) {
                    $query->where('sucursal_id', Auth::user()->sucursal_id);
                }
            )
            ->groupBy('producto_id');

        $productos = Producto::query()
            ->select(
                'productos.id',
                'productos.codigo',
                'productos.nombre',
                'productos.tipo',
                'productos.precio',
                'productos.stock_min',
                'productos.indefinido',
                'productos.duracion_dias',
                DB::raw('COALESCE(stock_totales.stock_total, 0) as stock_total')
            )
            ->leftJoinSub($stockQuery, 'stock_totales', function ($join) {
                $join->on('productos.id', '=', 'stock_totales.producto_id');
            })
            ->where('productos.activo', 1)
            ->where(function ($query) use ($busqueda) {
                $query->where('productos.nombre', 'LIKE', "%{$busqueda}%")
                    ->orWhere('productos.codigo', 'LIKE', "%{$busqueda}%");
            })
            ->limit(20)
            ->get();

        return response()->json(
            $productos->map(function ($producto) {
                return [
                    'id' => $producto->id,
                    'codigo' => $producto->codigo,
                    'nombre' => $producto->nombre,
                    'tipo' => $producto->tipo,
                    'indefinido' => $producto->indefinido,
                    'duracion_dias' => $producto->duracion_dias,
                    'precio' => (float) $producto->precio,
                    'stock_total' => (float) $producto->stock_total,
                    'stock_min' => (float) $producto->stock_min,
                ];
            })
        );
    }
    /**
     * Listado de producto_sucursals sin ids: 1 y 2
     *
     * @return JsonResponse
     */
    public function listado(Request $request): JsonResponse
    {
        return response()->JSON([
            "producto_sucursals" => $this->producto_sucursalService->listado(
                $request->input("sucursal_id", ""),
                $request->input("categoria_id", ""),
                $request->input("marca_id", ""),
                $request->input("nombreProducto", "")
            )
        ]);
    }

    public function paginado(Request $request)
    {
        $perPage = $request->perPage;
        $page = (int)($request->input("page", 1));
        $search = (string)$request->input("search", "");

        $sucursal_id = $request->input("sucursal_id", "");
        $tipo = $request->input("tipo", "");
        $categoria_id = $request->input("categoria_id", "");
        $marca_id = $request->input("marca_id", "");
        $nombreProducto = $request->input("nombreProducto", "");
        $activo = $request->input("activo", NULL);

        $orderBy = $request->orderBy;
        $orderAsc = $request->orderAsc;

        $columnsSerachLike = [
            "productos.codigo",
            "productos.nombre",
        ];
        $arrayOrderBy = [];
        if ($orderBy && $orderAsc) {
            $arrayOrderBy = [
                [$orderBy, $orderAsc]
            ];
        }

        $producto_sucursals = $this->producto_sucursalService->listadoPaginado(
            $perPage,
            $page,
            $search,
            $columnsSerachLike,
            $sucursal_id,
            $tipo,
            $categoria_id,
            $marca_id,
            $nombreProducto,
            $activo,
            $arrayOrderBy
        );
        return response()->JSON([
            "data" => $producto_sucursals->items(),
            "total" => $producto_sucursals->total(),
            "lastPage" => $producto_sucursals->lastPage()
        ]);
    }

    /**
     * Obtener lotes de productos para una sucursal específica
     *
     * @param Request $request
     * @return JsonResponse
     */
    public function getLotesProductoSucursal(Request $request)
    {
        $perPage = $request->integer("perPage", 0);
        $page = (int)($request->integer("page", 1));
        $search = (string)$request->input("search", "");

        $sucursal_id = $request->input("sucursal_id", "");
        $tipo = $request->input("tipo", "");
        $producto_id = $request->input("producto_id", "");
        $categoria_id = $request->input("categoria_id", "");
        $marca_id = $request->input("marca_id", "");
        $nombreProducto = $request->input("nombreProducto", "");
        $activo = $request->input("activo", NULL);
        $disponibles = $request->input("disponibles", NULL);

        $orderBy = $request->orderBy;
        $orderAsc = $request->orderAsc;

        $columnsSerachLike = [
            "productos.codigo",
            "productos.nombre",
        ];
        $arrayOrderBy = [];
        if ($orderBy && $orderAsc) {
            $arrayOrderBy = [
                [$orderBy, $orderAsc]
            ];
        }

        $lotes = $this->producto_sucursalService->listadoLotesPaginado(
            length: $perPage,
            page: $page,
            search: $search,
            columnsSerachLike: [
                'codigo',
                'nombre',
                'lote',
            ],
            sucursal_id: $sucursal_id,
            tipo: $tipo,
            categoria_id: '',
            marca_id: '',
            producto_id: $producto_id,
            activo: $activo,
            soloDisponibles: $disponibles
        );
        return response()->JSON([
            "data" => $lotes->items(),
            "total" => $lotes->total(),
            "lastPage" => $lotes->lastPage()
        ]);
    }


    /**
     * Registrar un nuevo producto_sucursal
     *
     * @param ProductoSucursalStoreRequest $request
     * @return RedirectResponse|Response
     */
    public function store(ProductoSucursalStoreRequest $request): RedirectResponse|Response
    {
        DB::beginTransaction();
        try {
            // crear el ProductoSucursal
            $this->producto_sucursalService->crear($request->validated());
            DB::commit();
            return redirect()->route("producto_sucursals.index")->with("bien", "Registro realizado");
        } catch (\Exception $e) {
            DB::rollBack();
            throw ValidationException::withMessages([
                'error' =>  $e->getMessage(),
            ]);
        }
    }

    /**
     * Mostrar un producto_sucursal
     *
     * @param ProductoSucursal $producto_sucursal
     * @return JsonResponse
     */
    public function show(ProductoSucursal $producto_sucursal): JsonResponse
    {
        return response()->JSON($producto_sucursal);
    }

    public function update(ProductoSucursal $producto_sucursal, ProductoSucursalUpdateRequest $request)
    {
        DB::beginTransaction();
        try {
            // actualizar producto_sucursal
            $this->producto_sucursalService->actualizar($request->validated(), $producto_sucursal);
            DB::commit();
            return redirect()->route("producto_sucursals.index")->with("bien", "Registro actualizado");
        } catch (\Exception $e) {
            DB::rollBack();
            // Log::debug($e->getMessage());
            throw ValidationException::withMessages([
                'error' =>  $e->getMessage(),
            ]);
        }
    }

    /**
     * Eliminar producto_sucursal
     *
     * @param ProductoSucursal $producto_sucursal
     * @return JsonResponse|Response
     */
    public function destroy(ProductoSucursal $producto_sucursal): JsonResponse|Response
    {
        DB::beginTransaction();
        try {
            $this->producto_sucursalService->eliminar($producto_sucursal);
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


    public function getCantidadLotesProducto(Request $request)
    {
        return response()->JSON(
            $this->producto_sucursalService->getCantidadLotesProducto(
                $request->input("sucursal_id", ""),
                $request->input("producto_id", ""),
                $request->input("cantidad", 0)
            )
        );
    }

    public function formato()
    {
        return response()->download(
            public_path("files/formato_producto_sucursals.xlsx"),
            "formato_producto_sucursals" . time() . ".xlsx"
        );
    }

    public function cargaProductoSucursals(Request $request)
    {
        $request->validate([
            "sucursal_id" => "required",
            "archivo" => [
                "required",
                "file",
                "mimes:xlsx,xls",
                "max:8192",
            ],
        ], [
            "sucursal_id.required" => "Debes seleccionar un almacén",
            "archivo.required" => "Debe seleccionar un archivo.",
            "archivo.file" => "El archivo seleccionado no es válido.",
            "archivo.mimes" => "El archivo debe ser de tipo Excel (.xlsx o .xls).",
            "archivo.max" => "El archivo no debe superar los 8 MB.",
        ]);
        DB::beginTransaction();
        try {
            // crear el Producto
            $datos["archivo"] = $request->file("archivo");
            $datos["sucursal_id"] = $request->input("sucursal_id", "");
            $this->producto_sucursalService->cargaProductoSucursals($datos);
            DB::commit();
            return redirect()->route("producto_sucursals.index")->with("bien", "Registro realizado");
        } catch (\Exception $e) {
            DB::rollBack();
            throw ValidationException::withMessages([
                'error' =>  $e->getMessage(),
            ]);
        }
    }
}
