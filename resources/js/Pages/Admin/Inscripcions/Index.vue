<script setup>
import Content from "@/Components/Content.vue";
import MiPaginacion from "@/Components/MiPaginacion.vue";
import { Head, Link, router, usePage } from "@inertiajs/vue3";
import { useInscripcions } from "@/composables/inscripcions/useInscripcions";
import { useAxios } from "@/composables/axios/useAxios";
import { ref, onMounted, computed, getCurrentInstance } from "vue";
import Formulario from "./Formulario.vue";
import VerInscripcion from "./VerInscripcion.vue";
import PausarInscripcion from "./PausarInscripcion.vue";
import ReanudarInscripcion from "./ReanudarInscripcion.vue";
import ModalRenovarInscripcion from "./ModalRenovarInscripcion.vue";
import EliminarInscripcion from "./EliminarInscripcion.vue";
const { props: props_page } = usePage();
const { proxy } = getCurrentInstance();

const props = defineProps({
    estados: {
        type: Array,
        default: () => [],
    },
    productosPlan: {
        type: Array,
        default: () => [],
    },
    metodo_pagos: {
        type: Array,
        default: () => [],
    },
});

const { setInscripcion, limpiarInscripcion, form } = useInscripcions();
const { axiosDelete } = useAxios();

const multiSearch = ref({
    estado: "",
    producto_id: "",
    search: "",
    filtro: [],
});

const loadingLista = ref(true);
const listInscripcions = ref([]);
const currentPage = ref(1);
const perPage = ref(24);
const total_registros = ref(0);
const cambioDePagina = async (value) => {
    loadingLista.value = true;
    currentPage.value = value;
    cargarInscripciones();
};
const cargarInscripciones = async (page = 1) => {
    let url = route("inscripcions.paginado", {
        perPage: perPage.value,
        page: currentPage.value,
        orderBy: "id",
        orderAsc: "desc",
    });
    loadingLista.value = true;
    try {
        const respuesta = await axios.get(url, {
            params: multiSearch.value,
        });
        listInscripcions.value = respuesta.data.data;
        total_registros.value = respuesta.data.total;
    } catch (error) {
        console.error("Error al cargar inscripciones:", error);
    } finally {
        loadingLista.value = false;
    }
};

const timeOutCargarInscripcions = ref(null);
const buscarInscripcions = () => {
    clearInterval(timeOutCargarInscripcions.value);
    timeOutCargarInscripcions.value = setTimeout(() => {
        cargarInscripciones();
    }, 300);
};

onMounted(() => {
    cargarInscripciones();
});

const muestra_formulario = ref(false);
const muestra_ver = ref(false);
const muestra_pausar = ref(false);
const muestra_reanudar = ref(false);
const muestra_eliminar = ref(false);
const modalRenovacion = ref(false);

const inscripcionSeleccionada = ref(null);

const agregarRegistro = () => {
    limpiarInscripcion();
    muestra_formulario.value = true;
};

const verInscripcion = (item) => {
    inscripcionSeleccionada.value = item;
    muestra_ver.value = true;
};

const pausarInscripcion = (item) => {
    inscripcionSeleccionada.value = item;
    muestra_pausar.value = true;
};

const reanudarInscripcion = (item) => {
    inscripcionSeleccionada.value = item;
    muestra_reanudar.value = true;
};

const abrirRenovacion = (item) => {
    inscripcionSeleccionada.value = item;
    modalRenovacion.value = true;
};

const updateDatatable = () => {
    muestra_pausar.value = false;
    muestra_eliminar.value = false;

    // Aquí ejecuta tu método habitual para actualizar el listado.
    cargarInscripciones();
};

const updateSinLimpiar = async () => {
    cargarInscripciones();
};

// const eliminarInscripcion = (item) => {
//     Swal.fire({
//         title: "¿Quierés eliminar este registro?",
//         html: `<strong>${item.nombre}</strong>`,
//         showCancelButton: true,
//         confirmButtonText: "Si, eliminar",
//         cancelButtonText: "No, cancelar",
//         denyButtonText: `No, cancelar`,
//         customClass: {
//             confirmButton: "btn-danger",
//         },
//     }).then(async (result) => {
//         /* Read more about isConfirmed, isDenied below */
//         if (result.isConfirmed) {
//             let respuesta = await axiosDelete(
//                 route("inscripcions.destroy", item.id),
//             );
//             if (respuesta && respuesta.sw) {
//                 updateDatatable();
//             }
//         }
//     });
// };

const enviandoQr = ref(null);

const enviarQr = (item) => {
    if (!item.cliente?.correo) {
        Swal.fire(
            "Atención",
            "El cliente no tiene correo electrónico registrado.",
            "warning",
        );

        return;
    }

    Swal.fire({
        title: "¿Enviar código QR?",
        text: `Se enviará al correo ${item.cliente.correo}`,
        icon: "question",
        showCancelButton: true,
        confirmButtonText: "Sí, enviar",
        cancelButtonText: "Cancelar",
    }).then((result) => {
        if (!result.isConfirmed) return;

        enviandoQr.value = item.id;

        router.post(
            route("inscripcions.enviarQr", item.id),
            {},
            {
                preserveScroll: true,

                onSuccess: (page) => {
                    const flash = page.props.flash;

                    if (flash?.bien) {
                        Swal.fire("¡Correcto!", flash.bien, "success");
                    } else if (flash?.error) {
                        Swal.fire("Atención", flash.error, "warning");
                    }
                },

                onError: (errors) => {
                    const mensaje = Object.values(errors).flat().join("\n");

                    Swal.fire(
                        "Error",
                        mensaje || "Ocurrió un error al procesar la solicitud.",
                        "error",
                    );
                },

                onFinish: () => {
                    enviandoQr.value = null;
                },
            },
        );
    });
};

const muestraTarjeta = ref(false);
const tarjetaSeleccionada = ref(null);
const tarjetaCargando = ref(false);
const tarjetaError = ref(false);

const verTarjetaQR = (item) => {
    tarjetaCargando.value = true;
    tarjetaError.value = false;

    tarjetaSeleccionada.value = item;

    muestraTarjeta.value = true;
};

const recargarTarjeta = () => {
    tarjetaCargando.value = true;
    tarjetaError.value = false;

    // Fuerza una nueva carga de la imagen.
    const imagen = new Image();

    imagen.onload = () => {
        tarjetaCargando.value = false;
    };

    imagen.onerror = () => {
        tarjetaCargando.value = false;
        tarjetaError.value = true;
    };

    imagen.src = urlTarjeta.value;
};

const urlTarjeta = computed(() => {
    if (!tarjetaSeleccionada.value) return "";

    return route("inscripcions.verTarjeta", {
        inscripcion: tarjetaSeleccionada.value.id,
    });
});

const descargarTarjetaQR = () => {
    if (!tarjetaSeleccionada.value) return;

    window.location.href = route("inscripcions.descargarTarjeta", {
        inscripcion: tarjetaSeleccionada.value.id,
    });
};

const copiarCodigo = async (codigo) => {
    try {
        await navigator.clipboard.writeText(codigo);
        proxy.$message.success("Código copiado correctamente");
        ElMessage.success("");
    } catch (error) {
        proxy.$message.error("No se pudo copiar el código");
    }
};
</script>
<template>
    <Head title="Inscripciones"></Head>
    <Content>
        <template #header>
            <div class="row">
                <div class="col-sm-6">
                    <h3 class="m-0">
                        <i class="fa fa-id-card"></i> Inscripciones
                    </h3>
                </div>
                <!-- /.col -->
                <div class="col-sm-6">
                    <ol class="breadcrumb float-sm-end">
                        <li class="breadcrumb-item">
                            <Link :href="route('inicio')">Inicio</Link>
                        </li>
                        <li class="breadcrumb-item active">Inscripciones</li>
                    </ol>
                </div>
                <!-- /.col -->
            </div>
            <!-- /.row -->
        </template>

        <el-dialog
            v-model="muestraTarjeta"
            title="Tarjeta de identificación"
            width="420px"
            align-center
            destroy-on-close
            :close-on-click-modal="false"
        >
            <div v-if="tarjetaSeleccionada" class="text-center">
                <!-- INFORMACIÓN DEL CLIENTE -->
                <div class="mb-3">
                    <h6 class="fw-bold mb-1">
                        {{ tarjetaSeleccionada.cliente?.full_name }}
                    </h6>

                    <span class="text-muted small">
                        Código:
                        <strong class="text-success">
                            {{ tarjetaSeleccionada.user_cliente?.codigo }}
                        </strong>
                    </span>
                </div>

                <!-- CONTENEDOR DE TARJETA -->
                <div class="qr-card-container border rounded-3 bg-light">
                    <!-- LOADING -->
                    <div v-if="tarjetaCargando" class="qr-loading">
                        <el-icon class="is-loading text-success" size="38">
                            <Loading />
                        </el-icon>

                        <p class="fw-semibold text-secondary mt-3 mb-1">
                            Preparando tarjeta...
                        </p>

                        <small class="text-muted">
                            Por favor, espera un momento.
                        </small>
                    </div>

                    <!-- ERROR -->
                    <div v-else-if="tarjetaError" class="qr-loading">
                        <i
                            class="fas fa-exclamation-circle text-danger fa-2x"
                        ></i>

                        <p class="text-danger fw-semibold mt-3 mb-1">
                            No se pudo cargar la tarjeta
                        </p>

                        <small class="text-muted">
                            Comprueba tu conexión e inténtalo nuevamente.
                        </small>

                        <button
                            class="btn btn-sm btn-outline-success mt-3"
                            @click="recargarTarjeta"
                        >
                            <i class="fas fa-redo me-1"></i>
                            Reintentar
                        </button>
                    </div>

                    <!-- IMAGEN -->
                    <img
                        v-show="!tarjetaCargando && !tarjetaError"
                        :src="urlTarjeta"
                        alt="Tarjeta QR del cliente"
                        class="img-fluid qr-card-image"
                        @load="tarjetaCargando = false"
                        @error="
                            tarjetaError = true;
                            tarjetaCargando = false;
                        "
                    />
                </div>

                <!-- DESCARGAR -->
                <div class="d-grid mt-3">
                    <button
                        type="button"
                        class="btn btn-success"
                        :disabled="tarjetaCargando || tarjetaError"
                        @click="descargarTarjetaQR"
                    >
                        <i class="fas fa-download me-2"></i>
                        Descargar tarjeta PNG
                    </button>
                </div>
            </div>
        </el-dialog>

        <div class="row">
            <div class="col-12">
                <div class="card mb-2 shadow-sm border-0">
                    <div class="card-body">
                        <div
                            class="d-flex align-items-center justify-content-between mb-1"
                        >
                            <div class="d-flex align-items-center gap-2">
                                <div class="section-icon">
                                    <i class="fas fa-filter"></i>
                                </div>
                                <div>
                                    <h6 class="mb-0 fw-semibold">Filtros</h6>
                                    <small class="text-muted">
                                        Personaliza los resultados de búsqueda
                                    </small>
                                </div>
                            </div>

                            <button
                                type="button"
                                class="btn btn-sm btn-light border"
                                @click="limpiarFiltros"
                            >
                                <i class="fas fa-undo-alt me-1"></i>
                                Limpiar
                            </button>
                        </div>
                        <div class="row">
                            <div class="col-md-4">
                                <label class="form-label">Estado</label>
                                <div class="input-group input-group-sm">
                                    <span class="input-group-text bg-white">
                                        <i class="fas fa-check text-muted"></i>
                                    </span>
                                    <div class="form-control border-0 p-0">
                                        <el-select
                                            v-model="multiSearch.estado"
                                            placeholder="Todos"
                                            class="el-select-input-group-right"
                                            no-data-text="Sin datos"
                                            no-match-text="Sin resultados"
                                            clearable
                                            filterable
                                            @change="cargarInscripciones"
                                        >
                                            <el-option
                                                value=""
                                                label="Todos"
                                            ></el-option>
                                            <el-option
                                                v-for="item in estados"
                                                :key="item.value"
                                                :value="item.value"
                                                :label="item.label"
                                            ></el-option>
                                        </el-select>
                                    </div>
                                </div>
                            </div>
                            <div class="col-md-4">
                                <label class="form-label"
                                    >Plan Contratado</label
                                >
                                <div class="input-group input-group-sm">
                                    <span class="input-group-text bg-white">
                                        <i
                                            class="fas fa-dumbbell text-muted"
                                        ></i>
                                    </span>

                                    <div class="form-control border-0 p-0">
                                        <el-select
                                            v-model="multiSearch.producto_id"
                                            placeholder="Todos"
                                            class="el-select-input-group-right"
                                            no-data-text="Sin datos"
                                            no-match-text="Sin resultados"
                                            clearable
                                            filterable
                                            @change="cargarInscripciones"
                                        >
                                            <el-option
                                                value=""
                                                label="Todos"
                                            ></el-option>
                                            <el-option
                                                v-for="item in productosPlan"
                                                :key="item.id"
                                                :value="item.id"
                                                :label="item.nombre"
                                            ></el-option>
                                        </el-select>
                                    </div>
                                </div>
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">Cliente</label>
                                <div class="input-group input-group-sm">
                                    <span class="input-group-text bg-white">
                                        <i class="fas fa-user text-muted"></i>
                                    </span>
                                    <input
                                        type="search"
                                        v-model="multiSearch.search"
                                        placeholder="Nro de C.I. o Nombre de Cliente"
                                        class="form-control border-1 border-right-0"
                                        @input="buscarInscripcions"
                                    />
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="row g-3">
                    <!-- CARGANDO -->
                    <div v-if="loadingLista" class="col-12 text-center py-5">
                        <el-icon class="is-loading" size="30">
                            <Loading />
                        </el-icon>
                        <p class="text-muted small mt-2 mb-0">
                            Cargando inscripciones...
                        </p>
                    </div>

                    <!-- SIN REGISTROS -->
                    <div
                        v-else-if="listInscripcions.length === 0"
                        class="col-12"
                    >
                        <div class="card border-0 shadow-sm">
                            <div class="card-body text-center py-5">
                                <i
                                    class="fas fa-users fa-2x text-muted mb-3"
                                ></i>
                                <h6 class="fw-semibold mb-1">
                                    No hay inscripciones disponibles
                                </h6>
                                <p class="text-muted small mb-0">
                                    No se encontraron resultados con los filtros
                                    seleccionados.
                                </p>
                            </div>
                        </div>
                    </div>

                    <template v-else>
                        <!-- TARJETAS -->
                        <div
                            v-for="item in listInscripcions"
                            :key="item.id"
                            class="col-12 col-sm-6 col-lg-4 col-xxl-3"
                        >
                            <div
                                class="card inscription-card h-100 border-0 shadow-sm"
                            >
                                <!-- HEADER -->
                                <div
                                    class="card-header bg-white border-0 px-3 pt-3 pb-0"
                                >
                                    <div
                                        class="d-flex align-items-center justify-content-between"
                                    >
                                        <small class="text-muted fw-semibold">
                                            #{{ item.id }}
                                        </small>

                                        <div
                                            class="d-flex align-items-center gap-2"
                                        >
                                            <span
                                                class="badge rounded-pill px-2 py-2"
                                                :class="{
                                                    'bg-success-subtle text-success':
                                                        Number(item.estado) ===
                                                        1,
                                                    'bg-warning-subtle text-warning':
                                                        Number(item.estado) ===
                                                        2,
                                                    'bg-danger-subtle text-danger':
                                                        Number(item.estado) ===
                                                        0,
                                                    'bg-info-subtle text-info':
                                                        Number(item.estado) ===
                                                        3,
                                                }"
                                            >
                                                {{
                                                    estados.find(
                                                        (e) =>
                                                            Number(e.value) ===
                                                            Number(item.estado),
                                                    )?.label || "DESCONOCIDO"
                                                }}
                                            </span>

                                            <div class="dropdown">
                                                <button
                                                    type="button"
                                                    class="btn btn-sm btn-light border-0"
                                                    data-bs-toggle="dropdown"
                                                    aria-expanded="false"
                                                    title="Más opciones"
                                                >
                                                    <i
                                                        class="fas fa-ellipsis-v"
                                                    ></i>
                                                </button>

                                                <ul
                                                    class="dropdown-menu dropdown-menu-end shadow-sm border-0"
                                                >
                                                    <!-- ENVIAR QR -->
                                                    <li>
                                                        <button
                                                            type="button"
                                                            class="dropdown-item small py-2"
                                                            :disabled="
                                                                !item.cliente
                                                                    ?.correo ||
                                                                Number(
                                                                    item.estado,
                                                                ) !== 1 ||
                                                                enviandoQr ===
                                                                    item.id
                                                            "
                                                            @click="
                                                                enviarQr(item)
                                                            "
                                                        >
                                                            <i
                                                                class="fas fa-qrcode me-2 text-success"
                                                            ></i>
                                                            {{
                                                                enviandoQr ===
                                                                item.id
                                                                    ? "Enviando..."
                                                                    : item.qr_enviado_at
                                                                      ? "Reenviar código QR"
                                                                      : "Enviar código QR"
                                                            }}
                                                        </button>
                                                    </li>

                                                    <!-- TARJETA QR -->
                                                    <li
                                                        v-if="
                                                            Number(
                                                                item.estado,
                                                            ) === 1 &&
                                                            Number(
                                                                item.status,
                                                            ) === 1 &&
                                                            item.user_cliente
                                                                ?.codigo
                                                        "
                                                    >
                                                        <button
                                                            type="button"
                                                            class="dropdown-item small py-2"
                                                            @click="
                                                                verTarjetaQR(
                                                                    item,
                                                                )
                                                            "
                                                        >
                                                            <i
                                                                class="fas fa-id-card me-2 text-success"
                                                            ></i>
                                                            Ver tarjeta QR
                                                        </button>
                                                    </li>

                                                    <li>
                                                        <hr
                                                            class="dropdown-divider"
                                                        />
                                                    </li>

                                                    <!-- PAUSAR -->
                                                    <li
                                                        v-if="
                                                            Number(
                                                                item.estado,
                                                            ) === 1
                                                        "
                                                    >
                                                        <button
                                                            type="button"
                                                            class="dropdown-item small py-2"
                                                            @click="
                                                                pausarInscripcion(
                                                                    item,
                                                                )
                                                            "
                                                        >
                                                            <i
                                                                class="fas fa-pause-circle me-2 text-warning"
                                                            ></i>
                                                            Pausar inscripción
                                                        </button>
                                                    </li>

                                                    <!-- REANUDAR -->
                                                    <li
                                                        v-if="
                                                            Number(
                                                                item.estado,
                                                            ) === 2
                                                        "
                                                    >
                                                        <button
                                                            type="button"
                                                            class="dropdown-item small py-2"
                                                            :disabled="
                                                                !item.pausa_activa
                                                            "
                                                            @click="
                                                                reanudarInscripcion(
                                                                    item,
                                                                )
                                                            "
                                                        >
                                                            <i
                                                                class="fas fa-play-circle me-2 text-success"
                                                            ></i>
                                                            Reanudar inscripción
                                                        </button>
                                                    </li>
                                                </ul>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                <div class="card-body px-3 pt-2 pb-2">
                                    <!-- CLIENTE -->
                                    <div
                                        class="d-flex align-items-center gap-3"
                                    >
                                        <img
                                            :src="item.cliente?.url_foto"
                                            alt="Foto cliente"
                                            class="inscription-avatar"
                                        />

                                        <div
                                            class="flex-grow-1 overflow-hidden"
                                        >
                                            <h6
                                                class="fw-bold mb-1 text-truncate"
                                            >
                                                {{
                                                    item.cliente?.full_name ||
                                                    "Cliente no disponible"
                                                }}
                                            </h6>

                                            <small
                                                class="text-muted d-block text-truncate"
                                            >
                                                <i
                                                    class="far fa-id-card me-1"
                                                ></i>
                                                {{
                                                    item.cliente?.full_ci ||
                                                    "Sin CI"
                                                }}
                                            </small>

                                            <small
                                                v-if="item.cliente?.fono"
                                                class="text-muted d-block mt-1"
                                            >
                                                <i
                                                    class="fas fa-phone-alt me-1"
                                                ></i>
                                                {{ item.cliente.fono }}
                                            </small>
                                        </div>
                                    </div>

                                    <!-- CÓDIGO DE ACCESO -->
                                    <div class="access-code mt-3 py-2">
                                        <div
                                            class="d-flex justify-content-between align-items-center"
                                        >
                                            <small class="text-muted fw-bold">
                                                <i
                                                    class="fas fa-qrcode me-1"
                                                ></i>
                                                CÓDIGO DE ACCESO
                                            </small>

                                            <button
                                                v-if="item.user_cliente?.codigo"
                                                type="button"
                                                class="btn btn-sm btn-light border-0 py-0 px-2"
                                                title="Copiar código"
                                                @click="
                                                    copiarCodigo(
                                                        item.user_cliente
                                                            .codigo,
                                                    )
                                                "
                                            >
                                                <i class="far fa-copy"></i>
                                            </button>
                                        </div>

                                        <div class="text-center">
                                            <span class="access-code-number">
                                                {{
                                                    item.user_cliente?.codigo ||
                                                    "SIN CÓDIGO"
                                                }}
                                            </span>
                                        </div>
                                    </div>

                                    <!-- PLAN -->
                                    <div
                                        class="d-flex align-items-center justify-content-between mt-3"
                                    >
                                        <div class="overflow-hidden">
                                            <small class="text-muted d-block">
                                                PLAN CONTRATADO
                                            </small>

                                            <div
                                                class="fw-semibold text-truncate"
                                            >
                                                <i
                                                    class="fas fa-dumbbell text-success me-1"
                                                ></i>
                                                {{
                                                    item.producto?.nombre ||
                                                    "Sin producto"
                                                }}
                                            </div>
                                        </div>

                                        <span
                                            v-if="item.declaracion_jurada"
                                            class="text-info ms-2"
                                            title="Declaración jurada registrada"
                                        >
                                            <i
                                                class="fas fa-file-signature"
                                            ></i>
                                        </span>
                                    </div>

                                    <!-- VIGENCIA -->
                                    <div class="validity-box mt-3">
                                        <div class="row g-2">
                                            <div class="col-6">
                                                <small
                                                    class="text-muted d-block"
                                                >
                                                    <i
                                                        class="far fa-calendar-alt me-1"
                                                    ></i>
                                                    Inicio
                                                </small>

                                                <span class="fw-semibold small">
                                                    {{
                                                        item.fecha_inicio || "-"
                                                    }}
                                                </span>
                                            </div>

                                            <div class="col-6">
                                                <small
                                                    class="text-muted d-block"
                                                >
                                                    <i
                                                        class="far fa-calendar-check me-1"
                                                    ></i>
                                                    Finalización
                                                </small>

                                                <span class="fw-semibold small">
                                                    {{ item.fecha_fin || "-" }}
                                                </span>
                                            </div>
                                        </div>

                                        <div class="border-top my-2"></div>

                                        <div
                                            class="d-flex justify-content-between align-items-center"
                                        >
                                            <small class="text-muted">
                                                {{
                                                    Number(
                                                        item.producto
                                                            ?.indefinido,
                                                    ) === 1
                                                        ? "Vigencia"
                                                        : "Tiempo restante"
                                                }}
                                            </small>

                                            <span
                                                v-if="
                                                    Number(
                                                        item.producto
                                                            ?.indefinido,
                                                    ) === 1
                                                "
                                                class="badge bg-primary-subtle text-primary"
                                            >
                                                <i
                                                    class="fas fa-infinity me-1"
                                                ></i>
                                                Indefinida
                                            </span>

                                            <span
                                                v-else
                                                class="fw-bold small"
                                                :class="
                                                    Number(
                                                        item.dias_restantes_calculados,
                                                    ) > 0
                                                        ? 'text-success'
                                                        : 'text-danger'
                                                "
                                            >
                                                <i
                                                    class="far fa-clock me-1"
                                                ></i>
                                                {{
                                                    item.dias_restantes_calculados ??
                                                    0
                                                }}
                                                días
                                            </span>
                                        </div>
                                    </div>

                                    <!-- INFORMACIÓN ADICIONAL -->
                                    <div class="mt-3">
                                        <button
                                            type="button"
                                            class="btn btn-link btn-sm text-muted text-decoration-none p-0"
                                            data-bs-toggle="collapse"
                                            :data-bs-target="
                                                '#detalle-inscripcion-' +
                                                item.id
                                            "
                                            :aria-controls="
                                                'detalle-inscripcion-' + item.id
                                            "
                                            aria-expanded="false"
                                        >
                                            <i
                                                class="fas fa-chevron-down me-1"
                                            ></i>
                                            Información adicional
                                        </button>

                                        <div
                                            class="collapse"
                                            :id="
                                                'detalle-inscripcion-' + item.id
                                            "
                                        >
                                            <div class="additional-info mt-2">
                                                <div class="mb-2">
                                                    <small
                                                        class="text-muted d-block"
                                                    >
                                                        Correo electrónico
                                                    </small>
                                                    <small
                                                        class="fw-semibold text-break"
                                                    >
                                                        {{
                                                            item.cliente
                                                                ?.correo || "-"
                                                        }}
                                                    </small>
                                                </div>

                                                <div class="mb-2">
                                                    <small
                                                        class="text-muted d-block"
                                                    >
                                                        Fecha de nacimiento
                                                    </small>
                                                    <small class="fw-semibold">
                                                        {{
                                                            item.cliente
                                                                ?.fecha_nac ||
                                                            "-"
                                                        }}
                                                    </small>
                                                </div>

                                                <div
                                                    class="border-top pt-2 mt-2"
                                                >
                                                    <small
                                                        class="text-muted d-block"
                                                        >Sucursal</small
                                                    >
                                                    <small class="fw-semibold">
                                                        {{
                                                            item.sucursal
                                                                ?.nombre || "-"
                                                        }}
                                                    </small>

                                                    <small
                                                        class="text-muted d-block mt-2"
                                                        >Registro</small
                                                    >
                                                    <small class="fw-semibold">
                                                        {{ item.fecha || "-" }}
                                                        {{ item.hora || "" }}
                                                    </small>

                                                    <small
                                                        class="text-muted d-block mt-2"
                                                    >
                                                        Registrado por
                                                    </small>
                                                    <small class="fw-semibold">
                                                        {{
                                                            item.user
                                                                ?.full_name ||
                                                            "-"
                                                        }}
                                                    </small>
                                                </div>

                                                <!-- INFORMACIÓN DE PAUSA -->
                                                <template
                                                    v-if="
                                                        Number(item.estado) ===
                                                            2 &&
                                                        item.pausa_activa
                                                    "
                                                >
                                                    <div
                                                        class="border-top pt-2 mt-2"
                                                    >
                                                        <small
                                                            class="text-warning fw-bold"
                                                        >
                                                            <i
                                                                class="fas fa-pause-circle me-1"
                                                            ></i>
                                                            Información de pausa
                                                        </small>

                                                        <small
                                                            class="text-muted d-block mt-2"
                                                        >
                                                            Fecha de pausa
                                                        </small>
                                                        <small
                                                            class="fw-semibold"
                                                        >
                                                            {{
                                                                item
                                                                    .pausa_activa
                                                                    .fecha_inicio ||
                                                                "-"
                                                            }}
                                                        </small>

                                                        <small
                                                            class="text-muted d-block mt-2"
                                                        >
                                                            Días de pausa
                                                        </small>
                                                        <small
                                                            class="fw-semibold"
                                                        >
                                                            {{
                                                                item
                                                                    .pausa_activa
                                                                    .dias_pausa ??
                                                                0
                                                            }}
                                                        </small>

                                                        <small
                                                            class="text-muted d-block mt-2"
                                                        >
                                                            Justificación
                                                        </small>
                                                        <small
                                                            class="fw-semibold"
                                                        >
                                                            {{
                                                                item
                                                                    .pausa_activa
                                                                    .justificacion ||
                                                                "-"
                                                            }}
                                                        </small>
                                                    </div>
                                                </template>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                <!-- ACCIONES -->
                                <div
                                    class="card-footer bg-white border-0 px-3 pt-2 pb-3 mt-auto"
                                >
                                    <div class="d-flex gap-2">
                                        <button
                                            type="button"
                                            class="btn btn-outline-secondary btn-sm flex-grow-1"
                                            @click="verInscripcion(item)"
                                        >
                                            <i class="far fa-eye me-1"></i>
                                            Ver
                                        </button>

                                        <button
                                            v-if="
                                                [0, 1].includes(
                                                    Number(item.estado),
                                                ) && Number(item.status) === 1
                                            "
                                            type="button"
                                            class="btn btn-success btn-sm flex-grow-1"
                                            @click="abrirRenovacion(item)"
                                        >
                                            <i class="fas fa-sync-alt me-1"></i>
                                            Renovar
                                        </button>
                                    </div>

                                    <div class="text-center mt-2">
                                        <small
                                            class="text-muted"
                                            style="font-size: 10px"
                                        >
                                            <i
                                                class="far fa-calendar-alt me-1"
                                            ></i>
                                            Registrado el
                                            {{ item.fecha || "-" }}
                                        </small>
                                    </div>
                                </div>
                            </div>
                        </div>
                        ```

                        <!-- PAGINACIÓN -->
                        <div class="col-12">
                            <MiPaginacion
                                :pagination-class="'pagination pagination-sm m-0'"
                                :total-data="total_registros"
                                :current-page="currentPage"
                                :per-page="perPage"
                                @updatePage="cambioDePagina"
                            />
                        </div>
                    </template>
                </div>
            </div>
        </div>
        <Formulario
            v-if="muestra_formulario"
            :muestra_formulario="muestra_formulario"
            :form="form"
            @envio-formulario="updateDatatable"
            @cerrar-formulario="muestra_formulario = false"
        ></Formulario>
        <VerInscripcion
            v-if="muestra_ver"
            :muestra_formulario="muestra_ver"
            :item="inscripcionSeleccionada"
            @cerrar-formulario="muestra_ver = false"
        />
        <PausarInscripcion
            v-if="muestra_pausar"
            :muestra_formulario="muestra_pausar"
            :item="inscripcionSeleccionada"
            @envio-formulario="updateDatatable"
            @cerrar-formulario="muestra_pausar = false"
        />
        <ReanudarInscripcion
            v-if="muestra_reanudar"
            :muestra_formulario="muestra_reanudar"
            :item="inscripcionSeleccionada"
            @envio-formulario="updateDatatable"
            @cerrar-formulario="muestra_reanudar = false"
        />
        <ModalRenovarInscripcion
            v-if="inscripcionSeleccionada"
            v-model="modalRenovacion"
            :inscripcion="inscripcionSeleccionada"
            :planes="productosPlan"
            :metodos-pago="metodo_pagos"
        />
        <EliminarInscripcion
            v-if="muestra_eliminar"
            :muestra_formulario="muestra_eliminar"
            :item="inscripcionSeleccionada"
            @envio-formulario="updateDatatable"
            @cerrar-formulario="muestra_eliminar = false"
        />
    </Content>
</template>
<style scoped>
.inscription-card {
    border-radius: 12px;
    overflow: visible;
    transition:
        transform 0.2s ease,
        box-shadow 0.2s ease;
}

.inscription-card:hover {
    transform: translateY(-3px);
    box-shadow: 0 6px 18px rgba(0, 0, 0, 0.09) !important;
}

.inscription-avatar {
    width: 58px;
    height: 58px;
    min-width: 58px;
    object-fit: cover;
    border-radius: 50%;
    border: 2px solid #e9ecef;
    background: #f8f9fa;
}

.access-code {
    background: #f4faf6;
    border: 1px dashed #a8d5b8;
    border-radius: 9px;
    padding: 10px 12px;
}

.access-code-number {
    color: #198754;
    font-size: 1.55rem;
    font-weight: 800;
    letter-spacing: 2px;
    line-height: 1.4;
}

.plan-section {
    min-width: 0;
}

.validity-box {
    background: #f8f9fa;
    border: 1px solid #edf0f2;
    border-radius: 9px;
    padding: 11px;
}

.additional-info {
    background: #f8f9fa;
    border: 1px solid #e9ecef;
    border-radius: 8px;
    padding: 12px;
}

.inscription-card .dropdown-menu {
    min-width: 205px;
    border-radius: 9px;
    z-index: 1050;
}

.inscription-card .dropdown-item {
    transition: background-color 0.15s ease;
}

.inscription-card .dropdown-item:disabled {
    opacity: 0.5;
}

.inscription-card .card-footer {
    border-radius: 0 0 12px 12px;
}

.qr-card-container {
    min-height: 300px;
    max-height: 490px;
    padding: 12px;
    display: flex;
    justify-content: center;
    align-items: center;
    overflow: hidden;
    position: relative;
}

.qr-card-image {
    max-height: 460px;
    width: 100%;
    object-fit: contain;
}

.qr-loading {
    min-height: 280px;
    width: 100%;
    display: flex;
    flex-direction: column;
    justify-content: center;
    align-items: center;
    padding: 25px;
}
</style>
