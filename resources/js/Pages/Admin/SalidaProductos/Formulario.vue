<script setup>
// TOAST
import { toast } from "vue3-toastify";
import "vue3-toastify/dist/index.css";
import { watch, ref, computed, onMounted, nextTick } from "vue";
import MiPaginacion from "@/Components/MiPaginacion.vue";
const props = defineProps({
    form: {
        type: Object,
    },
    sucursals: {
        type: Array,
        default: () => [],
    },
    tipo_salidas: {
        type: Array,
        default: () => [],
    },
});

const enviando = ref(false);
const form = props.form;

const textBtn = computed(() => {
    if (enviando.value) {
        return `<i class="fa fa-spin fa-spinner"></i> Enviando...`;
    }
    if (form.id == 0) {
        return `<i class="fa fa-save"></i> Registrar SalidaProducto`;
    }
    return `<i class="fa fa-edit"></i> Actualizar`;
});

const enviarFormulario = () => {
    enviando.value = true;
    let url =
        form.id == 0
            ? route("salida_productos.store")
            : route("salida_productos.update", form.id);

    form.post(url, {
        preserveScroll: true,
        forceFormData: true,
        onSuccess: (response) => {
            console.log("correcto");
            const success =
                response.props.flash.success ?? "Proceso realizado con éxito";
            const url_blank = response.props.url_blank ?? null;
            Swal.fire({
                icon: "success",
                title: "Correcto",
                html: `<strong>${success}</strong>`,
                confirmButtonText: `Aceptar`,
                customClass: {
                    confirmButton: "btn-alert-success",
                },
            });

            if (url_blank) {
                window.open(url_blank, "_blank");
            }

            cargarLotesProductoSucursal();
            emits("envio-formulario");
        },
        onError: (err, code) => {
            console.log(code ?? "");
            if (Object.keys(form.errors).length > 0) {
                const errores = Object.values(form.errors)
                    .map((error) => `<li>${error}</li>`)
                    .join("");

                Swal.fire({
                    icon: "error",
                    title: "Errores de validación",
                    html: `
                <p>Existen errores en el formulario:</p>
                <ul style="text-align:left;">
                    ${errores}
                </ul>
            `,
                    confirmButtonText: "Aceptar",
                    customClass: {
                        confirmButton: "btn-error",
                    },
                });
            } else {
                Swal.fire({
                    icon: "error",
                    title: "Error",
                    text: "Ocurrió un error inesperado, contacte con el administrador.",
                    confirmButtonText: "Aceptar",
                    customClass: {
                        confirmButton: "btn-error",
                    },
                });
            }
        },
        onFinish: () => {
            enviando.value = false;
        },
    });
};

const emits = defineEmits(["envio-formulario"]);

const tipo_salida_producto_id_default = ref("");
const listLotesProductoSucursal = ref([]);
const loadingLista = ref(true);
const categoria_id = ref("todos");
const marca_id = ref("todos");
const producto_id = ref("");
const currentPage = ref(1);
const perPage = ref(24);
const total_registros = ref(0);
const cambioDePagina = async (value) => {
    loadingLista.value = true;
    currentPage.value = value;
};

const cargarLotesProductoSucursal = async () => {
    loadingLista.value = true;
    listLotesProductoSucursal.value = [];
    if (producto_id.value == "" || form.sucursal_id == "") {
        loadingLista.value = false;
        return;
    }
    axios
        .get(route("producto_sucursals.getLotesProductoSucursal"), {
            params: {
                sucursal_id: form.sucursal_id,
                producto_id: producto_id.value,
                categoria_id: categoria_id.value,
                marca_id: marca_id.value,
                disponibles: true,
                page: currentPage.value,
                per_page: perPage.value,
            },
        })
        .then((response) => {
            listLotesProductoSucursal.value = [
                ...response.data.data.map((item) => ({
                    ...item,
                    cantidad_salida_producto: 1,
                    disponible_aux: item.disponible,
                    tipo_salida_id: tipo_salida_producto_id_default.value || "",
                })),
            ];
            total_registros.value = response.data.total;
        })
        .catch((error) => {
            console.error("Error al cargar lotes de productos:", error);
            listLotesProductoSucursal.value = [];
            total_registros.value = 0;
        })
        .finally(() => {
            loadingLista.value = false;
        });
};

const listProductos = ref([]);
const cargandoProductos = ref(false);
let temporizadorProductos = null;
let ultimaBusqueda = 0;

const buscarProductos = (texto) => {
    clearTimeout(temporizadorProductos);

    const busqueda = texto?.trim() ?? "";
    const peticion = ++ultimaBusqueda;

    if (busqueda.length < 2) {
        listProductos.value = [];
        cargandoProductos.value = false;
        return;
    }

    temporizadorProductos = setTimeout(async () => {
        cargandoProductos.value = true;

        try {
            const response = await axios.get(route("productos.buscar"), {
                params: { q: busqueda, tipo: "PRODUCTO" },
            });

            // Ignorar respuestas de búsquedas anteriores.
            if (peticion === ultimaBusqueda) {
                listProductos.value = response.data;
            }
        } catch (error) {
            if (peticion === ultimaBusqueda) {
                listProductos.value = [];
                console.error("Error al buscar productos:", error);
            }
        } finally {
            if (peticion === ultimaBusqueda) {
                cargandoProductos.value = false;
            }
        }
    }, 300);
};

const detectarCambioSelect = () => {
    currentPage.value = 1;
    cargarLotesProductoSucursal();
};

const intervalNombre = ref(null);
const filtrarNombres = () => {
    clearInterval(intervalNombre.value);
    intervalNombre.value = setTimeout(() => {
        cargarLotesProductoSucursal();
    }, 370);
};

const cargarListas = () => {};

const agregarProductoSalidaProducto = async (item) => {
    const disponible = Number(item.disponible);
    const cantidad = Number(item.cantidad_salida_producto);
    const tipo_salida_id = Number(item.tipo_salida_id);
    if (!disponible || disponible < cantidad) {
        toast.error("Stock insuficiente para agregar el producto");
        return;
    }

    if (!cantidad || cantidad <= 0) {
        toast.error("Debe ingresar una cantidad valido");
        return;
    }

    if (!tipo_salida_id || tipo_salida_id <= 0) {
        toast.error("Debe seleccionar un tipo de salida valido");
        return;
    }

    try {
        const resp = await axios.get(route("productos.show", item.producto_id));
        const producto = resp.data;

        const indexExiste = form.salida_detalles.findIndex(
            (elem) =>
                elem.producto_id == producto.id &&
                elem.ingreso_detalle_id == item.id,
        );
        // console.log(indexExiste);
        if (indexExiste < 0) {
            // no existe
            form.salida_detalles.push({
                id: 0,
                salida_producto_id: "",
                ingreso_detalle_id: item.id,
                ingreso_detalle: item,
                producto: producto,
                producto_id: producto.id,
                cantidad: cantidad,
                tipo_salida_id: tipo_salida_id,
                tipo_salida: props.tipo_salidas.find(
                    (elem) => elem.id == tipo_salida_id,
                ),
            });
        } else {
            // existe
            const cantidadFila = form.salida_detalles[indexExiste].cantidad;
            const nuevaCantidad =
                parseFloat(cantidad) + parseFloat(cantidadFila);

            form.salida_detalles[indexExiste].cantidad = nuevaCantidad;
        }
        // console.log(item);
        item.cantidad = 1;
        toast.success("Producto Agregado!!!", { autoClose: 200 });

        item.disponible = disponible - cantidad;
    } catch (e) {
        console.log(e);
        toast.error(
            "Ocurrió un error al intentar agregar el producto; intente nuevamente",
        );
    }
};

const detectarCambioFila = (item, index) => {
    const cant = Number(item.cantidad);
    if (!cant) {
        return;
    }

    recalcularStockActualCambioDetalle(item.ingreso_detalle_id, cant, index);
    // const subtotal = cant * costo;
    // form.salida_detalles[index].subtotal = subtotal.toFixed(2);
};

const quitarFila = (item, index) => {
    const id = item.id;
    if (id != 0) {
        form.eliminados.push(id);
    }

    sumarDetalleEliminado(
        item.ingreso_detalle_id,
        Number(form.salida_detalles[index].cantidad),
    );

    form.salida_detalles.splice(index, 1);
    toast.success("Se quitó el producto!!!", { autoClose: 200 });
};

const sumarDetalleEliminado = (ingreso_detalle_id, cantidad) => {
    const item_sucursal_origen = listLotesProductoSucursal.value.find(
        (elem) => elem.id == ingreso_detalle_id,
    );
    if (!item_sucursal_origen) return;
    item_sucursal_origen.disponible =
        Number(item_sucursal_origen.disponible) + Number(cantidad);
};

const recalcularStockActualCambioDetalle = (
    ingreso_detalle_id,
    cantidad,
    index = null,
) => {
    const item_sucursal_origen = listLotesProductoSucursal.value.find(
        (elem) => elem.id == ingreso_detalle_id,
    );

    if (!item_sucursal_origen) return;
    if (index !== null) {
        if (cantidad > item_sucursal_origen.disponible_aux) {
            toast.error("Stock insuficiente para la cantidad ingresada");
            form.salida_detalles[index].cantidad =
                item_sucursal_origen.disponible_aux;
            return;
        }
    }
    item_sucursal_origen.disponible =
        Number(item_sucursal_origen.disponible_aux) - Number(cantidad);
};

const totalSalidaProducto = computed(() => {
    if (!form?.salida_detalles) return 0;
    return form.salida_detalles.reduce((acc, item) => {
        return acc + parseFloat(item.cantidad || 0);
    }, 0);
});

watch([totalSalidaProducto], () => {
    form.cantidad = totalSalidaProducto.value;
});

onMounted(() => {
    cargarListas();
    if (form.id != 0 && form.sucursal_id) {
        // sucursal_id.value = form.sucursal_id;
        cargarLotesProductoSucursal();
    }
});
</script>

<template>
    <form @submit.prevent="enviarFormulario()">
        <div class="row">
            <div class="col-md-7">
                <div class="card">
                    <div class="card-header shadow-bottom">
                        <div class="row">
                            <div class="col-12 mt-2">
                                <div class="input-group">
                                    <span class="input-group-text">
                                        <i class="fa fa-building"></i>
                                    </span>
                                    <div class="form-control border-0 p-0">
                                        <el-select
                                            v-model="form.sucursal_id"
                                            class="el-select-input-group-right"
                                            no-data-text="Sin datos"
                                            no-match-text="Sin resultados"
                                            placeholder="Seleccionar Sucursal"
                                            filterable
                                            @change="detectarCambioSelect"
                                        >
                                            <el-option
                                                v-for="item in sucursals"
                                                :key="item.id"
                                                :value="item.id"
                                                :label="`${item.nombre}`"
                                            ></el-option>
                                        </el-select>
                                    </div>
                                </div>
                                <ul
                                    v-if="form.errors?.sucursal_id"
                                    class="d-block text-danger list-unstyled"
                                >
                                    <li class="parsley-required">
                                        {{ form.errors?.sucursal_id }}
                                    </li>
                                </ul>
                            </div>
                        </div>
                        <div class="row">
                            <div class="col-12 mt-2">
                                <div class="input-group">
                                    <span class="input-group-text">
                                        <i class="fa fa-barcode"></i>
                                    </span>
                                    <div class="form-control border-0 p-0">
                                        <el-select
                                            v-model="producto_id"
                                            class="w-100"
                                            size="large"
                                            no-data-text="Sin datos"
                                            no-match-text="Sin resultados"
                                            loading-text="Buscando..."
                                            placeholder="Código o Nombre del Producto"
                                            filterable
                                            remote
                                            clearable
                                            :remote-method="buscarProductos"
                                            :loading="cargandoProductos"
                                            :reserve-keyword="true"
                                            @change="detectarCambioSelect"
                                        >
                                            <el-option
                                                v-for="item in listProductos"
                                                :key="item.id"
                                                :value="item.id"
                                                :label="`${item.codigo} - ${item.nombre}`"
                                            />
                                        </el-select>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="card-header">
                        <div class="col-12">
                            <h4 class="card-title text-center w-100">
                                <a
                                    href=""
                                    class="text-xs float-end"
                                    @click.prevent="cargarLotesProductoSucursal"
                                    ><i class="fa fa-sync"></i> Actualizar</a
                                >
                                <i class="fa fa-truck-loading"></i> Seleccionar
                                Productos por Lotes
                            </h4>
                        </div>
                    </div>
                    <div
                        class="card-body bgGrayLight"
                        style="max-height: 63vh; overflow: auto"
                    >
                        <div class="row" v-if="form.sucursal_id && producto_id">
                            <div class="col-12">
                                <div class="vacio_info" v-if="loadingLista">
                                    <i
                                        class="fa fa-spin fa-spinner fs-1 text-primary"
                                    ></i>
                                </div>
                                <div class="row" v-if="!loadingLista">
                                    <div
                                        class="col-12 col-lg-3 col-md-6"
                                        v-for="item in listLotesProductoSucursal"
                                        :key="item.id"
                                    >
                                        <div class="card">
                                            <div class="card-body p-0">
                                                <div class="row mx-0">
                                                    <div
                                                        class="col-12 p-2 border-bottom fw-bold"
                                                    >
                                                        <span class="text-xs"
                                                            >Lote:
                                                        </span>
                                                        <span
                                                            class="text2 text-lg"
                                                        >
                                                            {{
                                                                item.codigo_ingreso
                                                            }}
                                                        </span>
                                                    </div>
                                                </div>
                                                <div class="row mx-0">
                                                    <div
                                                        class="col-4 p-2 text-center text-md border-end align-items-center d-flex flex-direction-column justify-content-center"
                                                    >
                                                        {{ item.disponible }}
                                                        <br />
                                                        <span class="text-xs"
                                                            >Disp.</span
                                                        >
                                                    </div>
                                                    <div
                                                        class="col-8 p-2 align-items-center d-flex"
                                                    >
                                                        <div class="row">
                                                            <div class="col-12">
                                                                <div
                                                                    class="input-group"
                                                                >
                                                                    <input
                                                                        type="number"
                                                                        v-model="
                                                                            item.cantidad_salida_producto
                                                                        "
                                                                        class="form-control form-control-sm text-center"
                                                                    />
                                                                    <button
                                                                        type="button"
                                                                        class="btn btn-outline-primary btn-sm"
                                                                        @click="
                                                                            agregarProductoSalidaProducto(
                                                                                item,
                                                                            )
                                                                        "
                                                                    >
                                                                        <i
                                                                            class="fa fa-plus"
                                                                        ></i>
                                                                    </button>
                                                                </div>
                                                            </div>
                                                            <div
                                                                class="col-12 mt-1"
                                                            >
                                                                <el-select
                                                                    placeholder="Motivo de Salida"
                                                                    class=""
                                                                    v-model="
                                                                        item.tipo_salida_id
                                                                    "
                                                                >
                                                                    <el-option
                                                                        value=""
                                                                    >
                                                                        Motivo
                                                                        de
                                                                        Salida
                                                                    </el-option>
                                                                    <el-option
                                                                        v-for="tipo_salida in tipo_salidas"
                                                                        :key="
                                                                            tipo_salida.id
                                                                        "
                                                                        :value="
                                                                            tipo_salida.id
                                                                        "
                                                                        :label="
                                                                            tipo_salida.nombre
                                                                        "
                                                                    >
                                                                    </el-option>
                                                                </el-select>
                                                            </div>
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="vacio_info text-muted py-5" v-else>
                            <i class="fa fa-building fs-1"></i>
                            <div>Selecciona una sucursal y un Producto</div>
                        </div>
                    </div>
                    <div class="card-footer" v-if="form.sucursal_id">
                        <div class="col-12">
                            Total registros: {{ total_registros }}
                            <MiPaginacion
                                :pagination-class="'float-end mb-0'"
                                :total-data="total_registros"
                                :current-page="currentPage"
                                :per-page="perPage"
                                @updatePage="cambioDePagina"
                            ></MiPaginacion>
                        </div>
                    </div>
                </div>
            </div>
            <div class="col-md-5">
                <div class="card">
                    <div class="card-header bg-warning">
                        <div class="row">
                            <div class="col-12">
                                <h4 class="card-title pt-1">
                                    <i class="fa fa-clipboard-check"></i> Datos
                                    del salida_producto
                                </h4>
                                <div
                                    class="float-end badge bg-warning-subtle text-dark rounded-circle fs-6"
                                >
                                    {{ form.salida_detalles.length }}
                                </div>
                            </div>
                        </div>
                        <div class="row">
                            <div class="col-12 mt-2">
                                <label class="">Descripción</label>
                                <el-input
                                    type="textarea"
                                    :class="{
                                        'parsley-error':
                                            form.errors?.descripcion,
                                    }"
                                    v-model="form.descripcion"
                                    autosize
                                ></el-input>
                                <ul
                                    v-if="form.errors?.descripcion"
                                    class="d-block text-danger list-unstyled"
                                >
                                    <li class="parsley-required">
                                        {{ form.errors?.descripcion }}
                                    </li>
                                </ul>
                            </div>
                        </div>
                    </div>
                    <div
                        class="card-body p-0 bgGrayLight"
                        style="max-height: 53vh; overflow: auto"
                    >
                        <div
                            class="content-listado-productos bgGrayLight"
                            v-if="form.salida_detalles.length > 0"
                        >
                            <div
                                class="item-producto"
                                v-for="(item, index) in form.salida_detalles"
                                :key="`${item.id}`"
                            >
                                <h4 class="fw-bold fs-7">
                                    {{ item.producto.nombre }}
                                    <span
                                        class="text2 text-md badge bg-primary-subtle"
                                    >
                                        {{
                                            item.ingreso_detalle.codigo_ingreso
                                        }}
                                    </span>
                                    <a
                                        href="#"
                                        class="float-end text-sm text-danger text-decoration-none"
                                        @click.prevent="quitarFila(item, index)"
                                    >
                                        <i class="fa fa-trash-alt"></i> Quitar
                                    </a>
                                </h4>
                                <div class="container-fluid">
                                    <div class="row">
                                        <div class="col-2 text-center">
                                            <div class="text-sm">
                                                {{ item.ingreso_detalle.costo }}
                                            </div>
                                            <div class="text-xxs">
                                                Costo Bs.
                                            </div>
                                        </div>
                                        <div class="col-6 text-center">
                                            <div class="text-sm">
                                                <el-select
                                                    placeholder="Motivo de Salida"
                                                    size="small"
                                                    v-model="
                                                        item.tipo_salida_id
                                                    "
                                                >
                                                    <el-option
                                                        v-for="tipo_salida in tipo_salidas"
                                                        :key="tipo_salida.id"
                                                        :value="tipo_salida.id"
                                                        :label="
                                                            tipo_salida.nombre
                                                        "
                                                    >
                                                    </el-option>
                                                </el-select>
                                            </div>
                                            <div class="text-xxs">
                                                Motivo de Salida
                                            </div>
                                        </div>
                                        <div class="col-4">
                                            <input
                                                type="number"
                                                class="p-1 py-0 form-control text-xs text-center"
                                                v-model="item.cantidad"
                                                @change="
                                                    detectarCambioFila(
                                                        item,
                                                        index,
                                                    )
                                                "
                                                @keyup="
                                                    detectarCambioFila(
                                                        item,
                                                        index,
                                                    )
                                                "
                                            />
                                            <div class="text-xxs">Cant.</div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="vacio_info text-muted py-5" v-else>
                            <i class="fa fa-box-open fs-2"></i>
                            <div>No hay productos</div>
                        </div>
                    </div>
                    <div class="card-body bg6">
                        <div class="row">
                            <div class="col-12 fw-bolder text-primary fs-5">
                                Total Productos
                                <div class="float-end fw-bold fs-4">
                                    {{ totalSalidaProducto }}
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="card-footer">
                        <div class="row">
                            <div class="col-12">
                                <button
                                    type="button"
                                    class="btn btn-primary btn-sm w-100"
                                    :disabled="enviando"
                                    @click.prevent="enviarFormulario"
                                    v-html="textBtn"
                                ></button>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </form>
</template>
