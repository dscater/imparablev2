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
});

const enviando = ref(false);
const form = props.form;

const textBtn = computed(() => {
    if (enviando.value) {
        return `<i class="fa fa-spin fa-spinner"></i> Enviando...`;
    }
    if (form.id == 0) {
        return `<i class="fa fa-save"></i> Registrar Traspaso`;
    }
    return `<i class="fa fa-edit"></i> Actualizar`;
});

const enviarFormulario = () => {
    enviando.value = true;
    form.sucursal_origen_id = sucursal_origen_id.value;
    form.sucursal_destino_id = sucursal_destino_id.value;
    let url =
        form.id == 0
            ? route("traspasos.store")
            : route("traspasos.update", form.id);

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

// const listSucursals = ref([]);
const listSucursalsDestino = computed(() => {
    sucursal_destino_id.value = "";
    if (!props.sucursals) return [];
    return props.sucursals.filter(
        (item) => item.id != sucursal_origen_id.value,
    );
});
const tipo_traspaso_id_default = ref("");
const listLotesProductoSucursal = ref([]);
const loadingLista = ref(true);
const sucursal_origen_id = ref("");
const sucursal_destino_id = ref("");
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

    if (producto_id.value == "" || sucursal_origen_id.value == "") {
        loadingLista.value = false;
        return;
    }

    axios
        .get(route("producto_sucursals.getLotesProductoSucursal"), {
            params: {
                sucursal_id: sucursal_origen_id.value,
                producto_id: producto_id.value,
                categoria_id: categoria_id.value,
                marca_id: marca_id.value,
                disponibles: true,
                page: currentPage.value,
                per_page: perPage.value,
            },
        })
        .then((response) => {
            listLotesProductoSucursal.value = response.data.data.map(
                (item) => ({
                    ...item,
                    cantidad_traspaso: 1,
                    disponible_aux: Number(item.disponible),
                }),
            );

            total_registros.value = response.data.total;
        })
        .catch((error) => {
            console.error("Error al cargar lotes:", error);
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

const agregarProductoTraspaso = async (item) => {
    const disponible = Number(item.disponible);
    const cantidad = Number(item.cantidad_traspaso);
    if (!disponible || disponible < cantidad) {
        toast.error("Stock insuficiente para agregar el producto");
        return;
    }

    if (!cantidad || cantidad <= 0) {
        toast.error("Debe ingresar una cantidad valido");
        return;
    }

    try {
        const resp = await axios.get(route("productos.show", item.producto_id));
        const producto = resp.data;

        const indexExiste = form.traspaso_detalles.findIndex(
            (elem) =>
                elem.producto_id == producto.id &&
                elem.ingreso_detalle_id == item.id,
        );
        // console.log(indexExiste);
        if (indexExiste < 0) {
            // no existe
            form.traspaso_detalles.push({
                id: 0,
                traspaso_id: "",
                ingreso_detalle_id: item.id,
                ingreso_detalle: item,
                producto: producto,
                producto_id: producto.id,
                cantidad: cantidad,
            });
        } else {
            // existe
            const cantidadFila = form.traspaso_detalles[indexExiste].cantidad;
            const nuevaCantidad =
                parseFloat(cantidad) + parseFloat(cantidadFila);

            form.traspaso_detalles[indexExiste].cantidad = nuevaCantidad;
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
    // form.traspaso_detalles[index].subtotal = subtotal.toFixed(2);
};

const quitarFila = (item, index) => {
    const id = item.id;
    if (id != 0) {
        form.eliminados.push(id);
    }

    sumarDetalleEliminado(
        item.ingreso_detalle_id,
        Number(form.traspaso_detalles[index].cantidad),
    );

    form.traspaso_detalles.splice(index, 1);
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
            form.traspaso_detalles[index].cantidad =
                item_sucursal_origen.disponible_aux;
            return;
        }
    }
    item_sucursal_origen.disponible =
        Number(item_sucursal_origen.disponible_aux) - Number(cantidad);
};

const totalTraspaso = computed(() => {
    if (!form?.traspaso_detalles) return 0;
    return form.traspaso_detalles.reduce((acc, item) => {
        return acc + parseFloat(item.cantidad || 0);
    }, 0);
});

watch([totalTraspaso], () => {
    form.cantidad = totalTraspaso.value;
});

onMounted(() => {
    cargarListas();
    if (form.id != 0 && form.sucursal_origen_id) {
        sucursal_origen_id.value = form.sucursal_origen_id;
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
                                            v-model="sucursal_origen_id"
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
                                    v-if="form.errors?.sucursal_origen_id"
                                    class="d-block text-danger list-unstyled"
                                >
                                    <li class="parsley-required">
                                        {{ form.errors?.sucursal_origen_id }}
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
                        <div
                            class="row"
                            v-if="sucursal_origen_id && producto_id"
                        >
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
                                                        class="col-4 p-2 text-center text-md border-end"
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
                                                        <div
                                                            class="input-group"
                                                        >
                                                            <input
                                                                type="number"
                                                                v-model="
                                                                    item.cantidad_traspaso
                                                                "
                                                                class="form-control form-control-sm text-center"
                                                            />
                                                            <button
                                                                type="button"
                                                                class="btn btn-outline-primary btn-sm"
                                                                @click="
                                                                    agregarProductoTraspaso(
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
                    <div class="card-footer" v-if="sucursal_origen_id">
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
                    <div class="card-header bg-info">
                        <div class="row">
                            <div class="col-12">
                                <h4 class="card-title pt-1">
                                    <i class="fa fa-clipboard-check"></i> Datos
                                    del traspaso
                                </h4>
                                <div
                                    class="float-end badge bg-primary rounded-circle fs-6"
                                >
                                    {{ form.traspaso_detalles.length }}
                                </div>
                            </div>
                        </div>
                        <div class="row">
                            <div class="col-12 mt-2">
                                <div class="row">
                                    <div class="col-6">
                                        <label class="required">Fecha</label>
                                        <div class="input-group">
                                            <span class="input-group-text">
                                                <i
                                                    class="fa fa-calendar-alt"
                                                ></i>
                                            </span>
                                            <input
                                                type="date"
                                                class="form-control"
                                                v-model="form.fecha"
                                            />
                                        </div>
                                        <ul
                                            v-if="form.errors?.fecha"
                                            class="d-block text-danger list-unstyled"
                                        >
                                            <li class="parsley-required">
                                                {{ form.errors?.fecha }}
                                            </li>
                                        </ul>
                                    </div>
                                    <div class="col-6">
                                        <label class="required">Hora</label>
                                        <div class="input-group">
                                            <span class="input-group-text">
                                                <i
                                                    class="fa fa-calendar-alt"
                                                ></i>
                                            </span>
                                            <input
                                                type="time"
                                                class="form-control"
                                                v-model="form.hora"
                                            />
                                        </div>
                                        <ul
                                            v-if="form.errors?.hora"
                                            class="d-block text-danger list-unstyled"
                                        >
                                            <li class="parsley-required">
                                                {{ form.errors?.hora }}
                                            </li>
                                        </ul>
                                    </div>
                                </div>
                            </div>
                            <div class="col-12 mt-2">
                                <label class="">Código Traspaso</label>
                                <div class="input-group">
                                    <span class="input-group-text">
                                        <i class="fa fa-tag"></i>
                                    </span>
                                    <div class="form-control border-0 p-0">
                                        <input
                                            type="text"
                                            class="form-control"
                                            v-model="form.codigo"
                                            placeholder="Código Traspaso (Opcional Automatico)"
                                        />
                                    </div>
                                </div>
                                <ul
                                    v-if="form.errors?.sucursal_origen_id"
                                    class="d-block text-danger list-unstyled"
                                >
                                    <li class="parsley-required">
                                        {{ form.errors?.sucursal_origen_id }}
                                    </li>
                                </ul>
                            </div>
                            <div class="col-12 mt-2">
                                <label class="required">Sucursal Destino</label>
                                <div class="input-group">
                                    <span class="input-group-text">
                                        <i class="fa fa-building"></i>
                                    </span>
                                    <div class="form-control border-0 p-0">
                                        <el-select
                                            v-model="sucursal_destino_id"
                                            class="el-select-input-group-right"
                                            no-data-text="Sin datos"
                                            no-match-text="Sin resultados"
                                            placeholder="Seleccionar Sucursal Destino"
                                            filterable
                                        >
                                            <el-option
                                                v-for="item in listSucursalsDestino"
                                                :key="item.id"
                                                :value="item.id"
                                                :label="`${item.nombre}`"
                                            ></el-option>
                                        </el-select>
                                    </div>
                                </div>
                                <ul
                                    v-if="form.errors?.sucursal_destino_id"
                                    class="d-block text-danger list-unstyled"
                                >
                                    <li class="parsley-required">
                                        {{ form.errors?.sucursal_destino_id }}
                                    </li>
                                </ul>
                            </div>
                            <div class="col-12 mt-2">
                                <label class="required">Descripción</label>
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
                            v-if="form.traspaso_detalles.length > 0"
                        >
                            <div
                                class="item-producto"
                                v-for="(item, index) in form.traspaso_detalles"
                                :key="`${item.id}${item.codigo_ingreso}`"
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
                                        <div class="col-8 text-center">
                                            <div class="text-sm">
                                                {{ item.ingreso_detalle.costo }}
                                            </div>
                                            <div class="text-xxs">
                                                Costo Bs.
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
                                    {{ totalTraspaso }}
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
