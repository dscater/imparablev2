<script setup>
import Content from "@/Components/Content.vue";
import MiPaginacion from "@/Components/MiPaginacion.vue";
import { Head, Link, router, usePage } from "@inertiajs/vue3";
import { useInscripcions } from "@/composables/inscripcions/useInscripcions";
import { useAxios } from "@/composables/axios/useAxios";
import { ref, onMounted } from "vue";
import Formulario from "./Formulario.vue";
import VerInscripcion from "./VerInscripcion.vue";
import PausarInscripcion from "./PausarInscripcion.vue";
import ReanudarInscripcion from "./ReanudarInscripcion.vue";
import EliminarInscripcion from "./EliminarInscripcion.vue";
const { props: props_page } = usePage();

const props = defineProps({
    estados: {
        type: Array,
        default: () => [],
    },
    productosPlan: {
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
                    <div v-if="loadingLista" class="text-center py-5">
                        <el-icon class="is-loading" size="30">
                            <Loading />
                        </el-icon>
                        <div class="text-muted mt-2">Cargando...</div>
                    </div>
                    <!-- SIN REGISTROS -->
                    <div
                        v-else-if="listInscripcions.length == 0"
                        class="col-12"
                    >
                        <div class="alert alert-light border text-center mb-0">
                            No existen inscripciones registradas.
                        </div>
                    </div>
                    <template v-else>
                        <!-- TARJETAS DE INSCRIPCIONES -->
                        <div
                            class="col-12 col-sm-6 col-lg-4 col-xxl-3"
                            v-for="item in listInscripcions"
                            :key="item.id"
                        >
                            <div class="card shadow-sm border-0">
                                <!-- ENCABEZADO -->
                                <div class="card-header bg-white py-3">
                                    <div
                                        class="d-flex align-items-center gap-2"
                                    >
                                        <!-- FOTO CLIENTE -->
                                        <img
                                            :src="item.cliente?.url_foto"
                                            alt="Foto cliente"
                                            class="rounded-circle border"
                                            style="
                                                width: 48px;
                                                height: 48px;
                                                object-fit: cover;
                                            "
                                        />

                                        <!-- NOMBRE -->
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

                                            <small class="text-muted">
                                                CI:
                                                {{
                                                    item.cliente?.full_ci ||
                                                    "Sin CI"
                                                }}
                                            </small>
                                        </div>
                                    </div>

                                    <!-- ESTADO -->
                                    <div class="mt-2">
                                        <span
                                            class="badge"
                                            :class="{
                                                'text-bg-success':
                                                    item.estado == 1,
                                                'text-bg-warning':
                                                    item.estado == 2,
                                                'text-bg-danger':
                                                    item.estado == 0,
                                            }"
                                        >
                                            {{
                                                item.estado == 1
                                                    ? "ACTIVO"
                                                    : item.estado == 2
                                                      ? "PAUSADO"
                                                      : "FINALIZADO"
                                            }}
                                        </span>

                                        <span
                                            v-if="item.declaracion_jurada"
                                            class="badge text-bg-info ms-1"
                                        >
                                            <i
                                                class="fas fa-file-signature me-1"
                                            ></i>
                                            Declaración jurada
                                        </span>
                                    </div>
                                </div>

                                <!-- CUERPO -->
                                <div class="card-body">
                                    <!-- PLAN -->
                                    <div class="mb-3">
                                        <small class="text-muted d-block">
                                            <i class="fas fa-dumbbell me-1"></i>
                                            Plan contratado
                                        </small>

                                        <h6 class="fw-bold text-primary mb-0">
                                            {{
                                                item.producto?.nombre ||
                                                "Sin producto"
                                            }}
                                        </h6>
                                    </div>

                                    <!-- FECHAS -->
                                    <div class="border rounded p-2 mb-3">
                                        <div
                                            class="d-flex justify-content-between mb-2"
                                        >
                                            <small class="text-muted">
                                                Fecha inicio
                                            </small>

                                            <small class="fw-semibold">
                                                {{ item.fecha_inicio || "-" }}
                                            </small>
                                        </div>
                                        <div
                                            class="d-flex justify-content-between mb-2"
                                        >
                                            <small class="text-muted">
                                                Fecha fin
                                            </small>

                                            <small class="fw-semibold">
                                                {{ item.fecha_fin || "-" }}
                                            </small>
                                        </div>
                                        <div
                                            v-if="
                                                item.producto?.indefinido == 0
                                            "
                                            class="d-flex justify-content-between"
                                        >
                                            <small class="text-muted">
                                                Días restantes
                                            </small>

                                            <strong
                                                :class="
                                                    item.dias_restantes_calculados >
                                                    0
                                                        ? 'text-success'
                                                        : 'text-danger'
                                                "
                                            >
                                                {{
                                                    item.dias_restantes_calculados ??
                                                    0
                                                }}
                                                días
                                            </strong>
                                        </div>

                                        <div
                                            v-else
                                            class="d-flex justify-content-between"
                                        >
                                            <small class="text-muted">
                                                Vigencia
                                            </small>

                                            <strong class="text-primary">
                                                INDEFINIDA
                                            </strong>
                                        </div>
                                    </div>

                                    <!-- DETALLES DESPLEGABLES -->
                                    <div>
                                        <button
                                            class="btn btn-light border btn-sm w-100 d-flex justify-content-between align-items-center"
                                            type="button"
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
                                            <span>
                                                <i
                                                    class="fas fa-info-circle me-1"
                                                ></i>
                                                Más información
                                            </span>

                                            <i class="fas fa-chevron-down"></i>
                                        </button>

                                        <div
                                            class="collapse"
                                            :id="
                                                'detalle-inscripcion-' + item.id
                                            "
                                        >
                                            <div
                                                class="border rounded p-3 mt-2"
                                            >
                                                <!-- INFORMACIÓN CLIENTE -->
                                                <h6
                                                    class="fw-bold text-primary mb-2"
                                                >
                                                    <i
                                                        class="fas fa-user me-1"
                                                    ></i>
                                                    Datos del cliente
                                                </h6>

                                                <div
                                                    class="d-flex justify-content-between mb-2"
                                                >
                                                    <small class="text-muted"
                                                        >Teléfono</small
                                                    >
                                                    <small class="fw-semibold">
                                                        {{
                                                            item.cliente
                                                                ?.fono || "-"
                                                        }}
                                                    </small>
                                                </div>

                                                <div
                                                    class="d-flex justify-content-between mb-2"
                                                >
                                                    <small class="text-muted"
                                                        >Correo</small
                                                    >
                                                    <small
                                                        class="fw-semibold text-truncate ms-2"
                                                    >
                                                        {{
                                                            item.cliente
                                                                ?.correo || "-"
                                                        }}
                                                    </small>
                                                </div>

                                                <div
                                                    class="d-flex justify-content-between mb-2"
                                                >
                                                    <small class="text-muted"
                                                        >Nacimiento</small
                                                    >
                                                    <small class="fw-semibold">
                                                        {{
                                                            item.cliente
                                                                ?.fecha_nac ||
                                                            "-"
                                                        }}
                                                    </small>
                                                </div>

                                                <hr class="my-2" />

                                                <!-- INFORMACIÓN INSCRIPCIÓN -->
                                                <h6
                                                    class="fw-bold text-primary mb-2"
                                                >
                                                    <i
                                                        class="fas fa-clipboard-list me-1"
                                                    ></i>
                                                    Datos de inscripción
                                                </h6>

                                                <div
                                                    class="d-flex justify-content-between mb-2"
                                                >
                                                    <small class="text-muted"
                                                        >Sucursal</small
                                                    >
                                                    <small class="fw-semibold">
                                                        {{
                                                            item.sucursal
                                                                ?.nombre || "-"
                                                        }}
                                                    </small>
                                                </div>

                                                <div
                                                    class="d-flex justify-content-between mb-2"
                                                >
                                                    <small class="text-muted"
                                                        >Fecha registro</small
                                                    >
                                                    <small class="fw-semibold">
                                                        {{ item.fecha || "-" }}
                                                    </small>
                                                </div>

                                                <div
                                                    class="d-flex justify-content-between mb-2"
                                                >
                                                    <small class="text-muted"
                                                        >Hora</small
                                                    >
                                                    <small class="fw-semibold">
                                                        {{ item.hora || "-" }}
                                                    </small>
                                                </div>

                                                <div
                                                    class="d-flex justify-content-between"
                                                >
                                                    <small class="text-muted"
                                                        >Registrado por</small
                                                    >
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
                                                        item.estado == 2 &&
                                                        item.pausa_activa
                                                    "
                                                >
                                                    <hr class="my-2" />

                                                    <h6
                                                        class="fw-bold text-warning mb-2"
                                                    >
                                                        <i
                                                            class="fas fa-pause-circle me-1"
                                                        ></i>
                                                        Información de pausa
                                                    </h6>

                                                    <div
                                                        class="d-flex justify-content-between mb-2"
                                                    >
                                                        <small
                                                            class="text-muted"
                                                            >Fecha pausa</small
                                                        >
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
                                                    </div>

                                                    <div
                                                        class="d-flex justify-content-between mb-2"
                                                    >
                                                        <small
                                                            class="text-muted"
                                                            >Días de
                                                            pausa</small
                                                        >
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
                                                    </div>

                                                    <div class="mb-2">
                                                        <small
                                                            class="text-muted d-block"
                                                            >Justificación</small
                                                        >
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

                                                <!-- DECLARACIÓN JURADA -->
                                                <div
                                                    v-if="
                                                        item.declaracion_jurada
                                                    "
                                                    class="alert alert-info py-2 mb-0 mt-2"
                                                >
                                                    <small>
                                                        <i
                                                            class="fas fa-file-signature me-1"
                                                        ></i>
                                                        Cuenta con declaración
                                                        jurada.
                                                    </small>
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                </div>

                                <!-- ACCIONES -->
                                <div
                                    class="card-footer bg-white border-top-0 pt-0"
                                >
                                    <div class="d-flex gap-2">
                                        <!-- VER -->
                                        <button
                                            type="button"
                                            class="btn btn-outline-primary btn-sm flex-grow-1"
                                            @click="verInscripcion(item)"
                                        >
                                            <i class="fas fa-eye me-1"></i>
                                            Ver
                                        </button>
                                        <!-- ENVIAR QR -->
                                        <button
                                            type="button"
                                            class="btn btn-outline-dark"
                                            :disabled="
                                                !item.cliente?.correo ||
                                                item.estado != 1 ||
                                                enviandoQr === item.id
                                            "
                                            @click="enviarQr(item)"
                                        >
                                            <i class="fas fa-qrcode me-1"></i>

                                            {{
                                                enviandoQr === item.id
                                                    ? "Enviando..."
                                                    : item.qr_enviado_at
                                                      ? "Reenviar código QR"
                                                      : "Enviar código QR"
                                            }}
                                        </button>

                                        <!-- PAUSAR -->
                                        <button
                                            v-if="item.estado == 1"
                                            type="button"
                                            class="btn btn-outline-warning btn-sm"
                                            title="Pausar inscripción"
                                            @click="pausarInscripcion(item)"
                                        >
                                            <i class="fas fa-pause me-1"></i>
                                            Pausar
                                        </button>

                                        <!-- REANUDAR -->
                                        <button
                                            v-if="item.estado == 2"
                                            type="button"
                                            class="btn btn-outline-success btn-sm"
                                            title="Reanudar inscripción"
                                            :disabled="!item.pausa_activa"
                                            @click="reanudarInscripcion(item)"
                                        >
                                            <i class="fas fa-play me-1"></i>
                                            Reanudar
                                        </button>
                                    </div>
                                </div>
                            </div>
                        </div>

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
        <EliminarInscripcion
            v-if="muestra_eliminar"
            :muestra_formulario="muestra_eliminar"
            :item="inscripcionSeleccionada"
            @envio-formulario="updateDatatable"
            @cerrar-formulario="muestra_eliminar = false"
        />
    </Content>
</template>
