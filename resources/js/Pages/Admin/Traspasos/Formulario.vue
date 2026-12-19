<script setup>
import { ref, computed, watch, onMounted, onBeforeUnmount } from "vue";
import { toast } from "vue3-toastify";
import "vue3-toastify/dist/index.css";
import MiPaginacion from "@/Components/MiPaginacion.vue";

const props = defineProps({
    form: {
        type: Object,
        required: true,
    },
    sucursals: {
        type: Array,
        default: () => [],
    },
});

const emits = defineEmits(["envio-formulario"]);

const form = props.form;

const enviando = ref(false);
const loadingLista = ref(false);

const sucursal_origen_id = ref("");
const sucursal_destino_id = ref("");
const producto_id = ref("");

const categoria_id = ref("todos");
const marca_id = ref("todos");

const listLotesProductoSucursal = ref([]);
const listProductos = ref([]);

const cargandoProductos = ref(false);
const currentPage = ref(1);
const perPage = ref(24);
const total_registros = ref(0);

let temporizadorProductos = null;
let ultimaBusqueda = 0;
let temporizadorFiltros = null;

const textBtn = computed(() => {
    if (enviando.value) {
        return `<i class="fa fa-spin fa-spinner"></i> Enviando...`;
    }

    return form.id == 0
        ? `<i class="fa fa-save"></i> Registrar Traspaso`
        : `<i class="fa fa-edit"></i> Actualizar`;
});

// Sucursales disponibles como destino.
const listSucursalsDestino = computed(() => {
    return props.sucursals.filter(
        (item) => item.id != sucursal_origen_id.value,
    );
});

// No modificar refs dentro de un computed.
watch(sucursal_origen_id, (nuevoValor, anteriorValor) => {
    if (nuevoValor !== anteriorValor) {
        sucursal_destino_id.value = "";
        currentPage.value = 1;
        listLotesProductoSucursal.value = [];
        cargarLotesProductoSucursal();
    }
});

// Cambiar sucursal destino no afecta los lotes de origen.
const detectarCambioSelect = () => {
    currentPage.value = 1;
    cargarLotesProductoSucursal();
};

const cambioDePagina = (value) => {
    currentPage.value = value;
    cargarLotesProductoSucursal();
};

// Cargar recepciones individuales, no IngresoDetalle agrupados.
const cargarLotesProductoSucursal = async () => {
    if (!producto_id.value || !sucursal_origen_id.value) {
        listLotesProductoSucursal.value = [];
        total_registros.value = 0;
        return;
    }

    loadingLista.value = true;

    try {
        const response = await axios.get(
            route("producto_sucursals.getLotesProductoSucursal"),
            {
                params: {
                    sucursal_id: sucursal_origen_id.value,
                    producto_id: producto_id.value,
                    categoria_id: categoria_id.value,
                    marca_id: marca_id.value,
                    disponibles: true,
                    page: currentPage.value,
                    per_page: perPage.value,
                },
            },
        );

        listLotesProductoSucursal.value = response.data.data.map((item) => ({
            ...item,

            // La PK debe ser IngresoRecepcion.id.
            ingreso_recepcion_id: item.ingreso_recepcion_id ?? item.id,

            cantidad_traspaso: 1,
            disponible_aux: Number(item.disponible),
            disponible: Number(item.disponible),
        }));

        total_registros.value = response.data.total;

        // Si estamos editando, reflejar las cantidades que ya están
        // seleccionadas en el formulario.
        listLotesProductoSucursal.value.forEach((lote) => {
            const detalleExistente = form.traspaso_detalles.find(
                (detalle) =>
                    Number(detalle.ingreso_recepcion_id) ===
                    Number(lote.ingreso_recepcion_id),
            );

            if (detalleExistente) {
                lote.disponible =
                    lote.disponible_aux - Number(detalleExistente.cantidad);
            }
        });
    } catch (error) {
        console.error("Error al cargar recepciones:", error);
        listLotesProductoSucursal.value = [];
        total_registros.value = 0;

        toast.error("No se pudieron cargar los lotes disponibles");
    } finally {
        loadingLista.value = false;
    }
};

// Búsqueda remota de productos.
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
                params: {
                    q: busqueda,
                    tipo: "PRODUCTO",
                },
            });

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

// Agregar una recepción al traspaso.
const agregarProductoTraspaso = async (item) => {
    const disponible = Number(item.disponible);
    const cantidad = Number(item.cantidad_traspaso);
    const recepcionId = Number(item.ingreso_recepcion_id);

    if (!cantidad || cantidad <= 0) {
        toast.error("Debe ingresar una cantidad válida");
        return;
    }

    if (!recepcionId) {
        toast.error(
            "La recepción seleccionada no tiene un identificador válido",
        );
        return;
    }

    if (cantidad > disponible) {
        toast.error("Stock insuficiente para agregar el producto");
        return;
    }

    try {
        const producto = (
            await axios.get(route("productos.show", item.producto_id))
        ).data;

        // La misma recepción no debe duplicarse en el formulario.
        const indexExiste = form.traspaso_detalles.findIndex(
            (detalle) => Number(detalle.ingreso_recepcion_id) === recepcionId,
        );

        if (indexExiste < 0) {
            form.traspaso_detalles.push({
                id: 0,
                traspaso_id: null,

                // Referencia principal al lote físico.
                ingreso_recepcion_id: recepcionId,

                // Se conserva el detalle general como dato relacionado.
                ingreso_detalle_id: item.ingreso_detalle_id ?? null,

                ingreso_recepcion: item,
                producto: producto,
                producto_id: producto.id,
                cantidad: cantidad,
            });
        } else {
            const detalle = form.traspaso_detalles[indexExiste];
            const nuevaCantidad = Number(detalle.cantidad) + cantidad;

            if (nuevaCantidad > item.disponible_aux) {
                toast.error("La cantidad acumulada supera el disponible");
                return;
            }

            detalle.cantidad = nuevaCantidad;
        }

        item.disponible = disponible - cantidad;
        item.cantidad_traspaso = 1;

        toast.success("Recepción agregada al traspaso", {
            autoClose: 200,
        });
    } catch (error) {
        console.error(error);

        toast.error("Ocurrió un error al intentar agregar el producto");
    }
};

// Modificar la cantidad de una recepción seleccionada.
const detectarCambioFila = (item, index) => {
    const cantidad = Number(item.cantidad);
    const recepcionId = Number(item.ingreso_recepcion_id);

    const lote = listLotesProductoSucursal.value.find(
        (elemento) => Number(elemento.ingreso_recepcion_id) === recepcionId,
    );

    if (!lote) return;

    if (!cantidad || cantidad <= 0) {
        form.traspaso_detalles[index].cantidad = 1;
        lote.disponible = lote.disponible_aux - 1;
        return;
    }

    if (cantidad > lote.disponible_aux) {
        toast.error("Stock insuficiente para la cantidad ingresada");

        form.traspaso_detalles[index].cantidad = lote.disponible_aux;
        lote.disponible = 0;
        return;
    }

    lote.disponible = lote.disponible_aux - cantidad;
};

// Quitar una recepción del traspaso.
const quitarFila = (item, index) => {
    if (item.id != 0) {
        form.eliminados.push(item.id);
    }

    sumarDetalleEliminado(item.ingreso_recepcion_id, Number(item.cantidad));

    form.traspaso_detalles.splice(index, 1);

    toast.success("Se quitó la recepción", {
        autoClose: 200,
    });
};

// Restaurar el disponible de la recepción.
const sumarDetalleEliminado = (ingreso_recepcion_id, cantidad) => {
    const lote = listLotesProductoSucursal.value.find(
        (item) =>
            Number(item.ingreso_recepcion_id) === Number(ingreso_recepcion_id),
    );

    if (!lote) return;

    lote.disponible = Math.min(
        lote.disponible_aux,
        Number(lote.disponible) + cantidad,
    );
};

// Total de unidades del traspaso.
const totalTraspaso = computed(() => {
    return form.traspaso_detalles.reduce((acc, item) => {
        return acc + Number(item.cantidad || 0);
    }, 0);
});

watch(totalTraspaso, (total) => {
    form.cantidad = total;
});

// Enviar formulario.
const enviarFormulario = () => {
    if (enviando.value) return;

    if (!sucursal_origen_id.value) {
        toast.error("Seleccione la sucursal de origen");
        return;
    }

    if (!sucursal_destino_id.value) {
        toast.error("Seleccione la sucursal de destino");
        return;
    }

    if (form.traspaso_detalles.length === 0) {
        toast.error("Debe agregar al menos una recepción");
        return;
    }

    enviando.value = true;

    form.sucursal_origen_id = sucursal_origen_id.value;
    form.sucursal_destino_id = sucursal_destino_id.value;

    const url =
        form.id == 0
            ? route("traspasos.store")
            : route("traspasos.update", form.id);

    form.post(url, {
        preserveScroll: true,
        forceFormData: true,

        onSuccess: (response) => {
            const success =
                response.props.flash?.success ??
                response.props.flash?.bien ??
                "Proceso realizado con éxito";

            const url_blank = response.props.url_blank ?? null;

            Swal.fire({
                icon: "success",
                title: "Correcto",
                html: `<strong>${success}</strong>`,
                confirmButtonText: "Aceptar",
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

        onError: () => {
            if (Object.keys(form.errors).length > 0) {
                const errores = Object.values(form.errors)
                    .map((error) => `<li>${error}</li>`)
                    .join("");

                Swal.fire({
                    icon: "error",
                    title: "Errores de validación",
                    html: `
                        <p>Existen errores en el formulario:</p>
                        <ul style="text-align:left;">${errores}</ul>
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
                    text: "Ocurrió un error inesperado.",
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

onMounted(() => {
    if (form.id != 0 && form.sucursal_origen_id) {
        sucursal_origen_id.value = form.sucursal_origen_id;
        sucursal_destino_id.value = form.sucursal_destino_id ?? "";
    }
});

onBeforeUnmount(() => {
    clearTimeout(temporizadorProductos);
    clearTimeout(temporizadorFiltros);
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
                                <div class="row g-2" v-if="!loadingLista">
                                    <div
                                        class="col-12 col-lg-3 col-md-6"
                                        v-for="item in listLotesProductoSucursal"
                                        :key="item.id"
                                    >
                                        <div class="card">
                                            <div class="card-body p-0">
                                                <div class="row mx-0">
                                                    <div
                                                        class="col-12 p-2 border-bottom"
                                                    >
                                                        <div
                                                            class="d-flex justify-content-between"
                                                        >
                                                            <span
                                                                class="text-xs"
                                                                >Código de
                                                                ingreso</span
                                                            >
                                                            <span
                                                                class="badge bg-primary"
                                                            >
                                                                {{
                                                                    item.codigo_ingreso
                                                                }}
                                                            </span>
                                                        </div>

                                                        <div
                                                            class="d-flex justify-content-between mt-1"
                                                        >
                                                            <span
                                                                class="text-xs"
                                                                >N.º de
                                                                recepción</span
                                                            >
                                                            <strong
                                                                class="text-primary"
                                                            >
                                                                #{{
                                                                    item.ingreso_recepcion_id
                                                                }}
                                                            </strong>
                                                        </div>

                                                        <div
                                                            class="d-flex justify-content-between mt-1"
                                                        >
                                                            <span
                                                                class="text-xs"
                                                                >Tipo</span
                                                            >
                                                            <span
                                                                class="text-xs"
                                                            >
                                                                {{ item.tipo }}
                                                            </span>
                                                        </div>

                                                        <div
                                                            class="text-xs text-muted mt-1"
                                                        >
                                                            Fecha:
                                                            {{ item.fecha }}
                                                        </div>
                                                    </div>
                                                </div>

                                                <div class="row mx-0">
                                                    <div
                                                        class="col-6 p-2 text-center border-end text-primary fw-bold"
                                                    >
                                                        {{ item.disponible }}
                                                        <br />
                                                        <span class="text-xs"
                                                            >Disponible</span
                                                        >
                                                    </div>

                                                    <div
                                                        class="col-6 p-2 text-center fw-bold"
                                                    >
                                                        {{
                                                            Number(
                                                                item.costo,
                                                            ).toFixed(2)
                                                        }}
                                                        <br />
                                                        <span class="text-xs"
                                                            >Costo Bs.</span
                                                        >
                                                    </div>

                                                    <div
                                                        class="col-12 border-top py-2"
                                                    >
                                                        <div
                                                            class="input-group"
                                                        >
                                                            <input
                                                                type="number"
                                                                min="0.01"
                                                                step="0.01"
                                                                v-model.number="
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
                                :key="item.ingreso_recepcion_id"
                            >
                                <h4 class="fw-bold fs-7">
                                    {{ item.producto.nombre }}

                                    <span class="badge bg-primary p-1 text-xs">
                                        Recepción #{{
                                            item.ingreso_recepcion_id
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
                                                Bs.
                                                {{
                                                    Number(
                                                        item.ingreso_recepcion
                                                            .costo,
                                                    ).toFixed(2)
                                                }}
                                            </div>
                                            <div class="text-xxs">
                                                Costo unitario
                                            </div>
                                        </div>

                                        <div class="col-4">
                                            <input
                                                type="number"
                                                min="0.01"
                                                step="0.01"
                                                class="p-1 py-0 form-control text-xs text-center"
                                                v-model.number="item.cantidad"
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
                                            <div class="text-xxs">Cantidad</div>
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
