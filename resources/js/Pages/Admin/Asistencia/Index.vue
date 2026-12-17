<script>
import Asistencia from "@/Layouts/Asistencia.vue";

export default {
    layout: Asistencia,
};
</script>

<script setup>
import { ref, onMounted, onBeforeUnmount, computed } from "vue";
import axios from "axios";
import { Html5Qrcode } from "html5-qrcode";
import { ElMessage } from "element-plus";

// ==========================================
// ESTADOS
// ==========================================

const scanner = ref(null);

const camaraActiva = ref(false);
const procesando = ref(false);
const cargando = ref(false);

const resultado = ref(null);
const historial = ref([]);

const codigoManual = ref("");
const errorCamara = ref("");

const tipoValidacion = ref("PLAN");

// ==========================================
// MODALIDADES
// ==========================================

const modalidades = [
    {
        name: "PLAN",
        label: "Planes",
        descripcion: "Control de membresías y planes contratados.",
        icon: "fas fa-id-card",
        color: "primary",
    },
    {
        name: "SERVICIO",
        label: "Servicios",
        descripcion: "Control de sesiones y servicios adicionales.",
        icon: "fas fa-concierge-bell",
        color: "success",
    },
];

const modalidadActual = computed(() =>
    modalidades.find((item) => item.name === tipoValidacion.value),
);

const registro = computed(() => resultado.value?.data?.registro);

const esIndefinido = computed(() => registro.value?.indefinido === true);

const cambiarModalidad = (tipo) => {
    if (procesando.value) {
        ElMessage.warning("Espera a que termine la validación actual.");
        return;
    }

    tipoValidacion.value = tipo;
    resultado.value = null;
    codigoManual.value = "";
};

// ==========================================
// SONIDOS
// ==========================================

const sonidoCorrecto = new Audio("/sounds/success.mp3");
const sonidoError = new Audio("/sounds/error.mp3");

sonidoCorrecto.volume = 0.35;
sonidoError.volume = 0.35;

const reproducirSonido = (tipo) => {
    const audio = tipo === "success" ? sonidoCorrecto : sonidoError;

    audio.pause();
    audio.currentTime = 0;

    audio.play().catch(() => {});
};

// ==========================================
// CÁMARA
// ==========================================

const iniciarCamara = async () => {
    try {
        errorCamara.value = "";

        if (!scanner.value) {
            scanner.value = new Html5Qrcode("lector-qr");
        }

        await scanner.value.start(
            { facingMode: "environment" },
            {
                fps: 10,
                qrbox: {
                    width: 250,
                    height: 250,
                },
                aspectRatio: 1,
            },
            async (decodedText) => {
                if (procesando.value) return;

                procesando.value = true;
                await validarQr(decodedText);
            },
            () => {},
        );

        camaraActiva.value = true;
    } catch (error) {
        console.error(error);

        errorCamara.value =
            "No fue posible acceder a la cámara. Verifica los permisos del navegador.";

        ElMessage.error(errorCamara.value);
    }
};

const detenerCamara = async () => {
    try {
        if (scanner.value?.isScanning) {
            await scanner.value.stop();
        }

        camaraActiva.value = false;
    } catch (error) {
        console.error(error);
    }
};

// ==========================================
// VALIDACIÓN QR
// ==========================================

const validarQr = async (token) => {
    try {
        if (scanner.value?.isScanning) {
            scanner.value.pause(true);
        }

        resultado.value = null;

        const response = await axios.post(route("asistencia.validar"), {
            token,
            tipo: tipoValidacion.value,
        });

        resultado.value = response.data;

        ElMessage.success(response.data.message);
        reproducirSonido("success");

        await obtenerHistorial();
    } catch (error) {
        const data = error.response?.data;

        resultado.value = {
            success: false,
            message: data?.message || "No fue posible validar el código QR.",
        };

        reproducirSonido("error");
        ElMessage.error(resultado.value.message);
    } finally {
        setTimeout(() => {
            procesando.value = false;

            if (scanner.value?.isScanning) {
                try {
                    scanner.value.resume();
                } catch (error) {
                    console.error(error);
                }
            }
        }, 2500);
    }
};

// ==========================================
// VALIDACIÓN MANUAL
// ==========================================

const validarManual = async () => {
    const codigo = codigoManual.value.trim();

    if (!codigo) {
        ElMessage.warning("Introduce el código del cliente.");
        return;
    }

    if (!/^[0-9]+-[0-9]+$/.test(codigo)) {
        ElMessage.warning("El formato del código no es válido.");
        return;
    }

    if (procesando.value) return;

    procesando.value = true;

    await validarQr(codigo);

    codigoManual.value = "";
};

// ==========================================
// HISTORIAL
// ==========================================

const obtenerHistorial = async () => {
    cargando.value = true;

    try {
        const response = await axios.get(route("asistencia.historial"));

        historial.value = response.data.data || [];
    } catch (error) {
        console.error(error);
        ElMessage.error("No fue posible cargar el historial.");
    } finally {
        cargando.value = false;
    }
};

// ==========================================
// UTILIDADES
// ==========================================

const limpiarResultado = () => {
    resultado.value = null;
};

const formatoTipo = (tipo) => {
    return tipo === "SERVICIO" ? "Servicio" : "Plan";
};

const formatearFecha = (fecha) => {
    if (!fecha) return "-";

    // Evitar desfases de fecha por zona horaria.
    const partes = String(fecha).substring(0, 10).split("-");

    if (partes.length !== 3) return fecha;

    return `${partes[2]}/${partes[1]}/${partes[0]}`;
};

const obtenerColorTipo = (tipo) => {
    return tipo === "SERVICIO" ? "success" : "primary";
};

// ==========================================
// CICLO DE VIDA
// ==========================================

onMounted(() => {
    obtenerHistorial();
});

onBeforeUnmount(async () => {
    if (scanner.value?.isScanning) {
        await scanner.value.stop();
    }

    scanner.value?.clear();
});
</script>

<template>
    <div class="container-fluid py-3 bg-light min-vh-100">
        <div class="access-container mx-auto">
            <!-- ENCABEZADO -->
            <div
                class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3"
            >
                <div>
                    <h4 class="fw-bold text-dark mb-1">
                        <i class="fas fa-qrcode text-primary me-2"></i>
                        Control de acceso
                    </h4>
                    <small class="text-muted">
                        Administración de ingresos de clientes, planes y
                        servicios.
                    </small>
                </div>

                <el-tag type="success" effect="light" size="large">
                    <i class="fas fa-circle me-1"></i>
                    Recepción
                </el-tag>
            </div>

            <!-- MODALIDAD -->
            <div class="card border-0 shadow-sm mb-3">
                <div class="card-body p-3">
                    <div
                        class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3"
                    >
                        <div>
                            <h6 class="fw-bold mb-1">
                                Modalidad de validación
                            </h6>
                            <small class="text-muted">
                                Selecciona el tipo de contrato que deseas
                                verificar.
                            </small>
                        </div>

                        <el-tag :type="modalidadActual.color" effect="light">
                            {{ modalidadActual.label }}
                        </el-tag>
                    </div>

                    <!-- NAV TABS -->
                    <div class="access-tabs">
                        <button
                            v-for="modalidad in modalidades"
                            :key="modalidad.name"
                            type="button"
                            class="access-tab"
                            :class="{
                                active: tipoValidacion === modalidad.name,
                            }"
                            @click="cambiarModalidad(modalidad.name)"
                        >
                            <i :class="modalidad.icon"></i>

                            <span class="fw-semibold">
                                {{ modalidad.label }}
                            </span>

                            <i
                                v-if="tipoValidacion === modalidad.name"
                                class="fas fa-check-circle ms-auto tab-check"
                            ></i>
                        </button>
                    </div>

                    <div
                        class="d-flex align-items-center gap-2 mt-3 text-muted small"
                    >
                        <i
                            :class="modalidadActual.icon"
                            class="text-primary"
                        ></i>
                        {{ modalidadActual.descripcion }}
                    </div>
                </div>
            </div>

            <!-- CONTENIDO PRINCIPAL -->
            <div class="row g-3 align-items-stretch">
                <!-- LECTOR QR -->
                <div class="col-xl-4 col-lg-5">
                    <div class="card border-0 shadow-sm h-100">
                        <div class="card-header bg-white border-bottom py-3">
                            <div
                                class="d-flex justify-content-between align-items-center"
                            >
                                <span class="fw-bold">
                                    <i
                                        class="fas fa-camera text-primary me-2"
                                    ></i>
                                    Lector QR
                                </span>

                                <el-tag
                                    :type="camaraActiva ? 'success' : 'info'"
                                    effect="light"
                                    size="small"
                                >
                                    {{ camaraActiva ? "Activo" : "Inactivo" }}
                                </el-tag>
                            </div>
                        </div>

                        <div class="card-body p-3">
                            <!-- CÁMARA -->
                            <div class="qr-camera-wrapper">
                                <div id="lector-qr" class="w-100"></div>

                                <div
                                    v-if="!camaraActiva"
                                    class="camera-placeholder"
                                >
                                    <i class="fas fa-qrcode fa-3x mb-3"></i>
                                    <h6 class="fw-bold mb-1">
                                        Cámara desactivada
                                    </h6>
                                    <small
                                        >Activa la cámara para comenzar.</small
                                    >
                                </div>
                            </div>

                            <div
                                v-if="errorCamara"
                                class="alert alert-danger py-2 mt-2 mb-0 small"
                            >
                                <i class="fas fa-exclamation-circle me-1"></i>
                                {{ errorCamara }}
                            </div>

                            <!-- BOTONES -->
                            <div class="d-flex gap-2 mt-3">
                                <el-button
                                    type="primary"
                                    class="flex-grow-1"
                                    :disabled="camaraActiva"
                                    @click="iniciarCamara"
                                >
                                    <i class="fas fa-video me-1"></i>
                                    Activar
                                </el-button>

                                <el-button
                                    type="danger"
                                    :disabled="!camaraActiva"
                                    @click="detenerCamara"
                                >
                                    <i class="fas fa-stop me-1"></i>
                                    Detener
                                </el-button>
                            </div>

                            <hr class="my-3" />

                            <!-- VALIDACIÓN MANUAL -->
                            <div>
                                <h6 class="fw-bold mb-1">
                                    <i
                                        class="fas fa-keyboard text-primary me-2"
                                    ></i>
                                    Validación manual
                                </h6>

                                <small class="text-muted d-block mb-3">
                                    Introduce el código de acceso del cliente.
                                </small>

                                <el-input
                                    v-model="codigoManual"
                                    size="large"
                                    placeholder="Ejemplo: 125-12345678"
                                    :disabled="procesando"
                                    @keyup.enter="validarManual"
                                >
                                    <template #prefix>
                                        <i
                                            class="fas fa-id-card text-muted"
                                        ></i>
                                    </template>

                                    <template #append>
                                        <el-button
                                            type="primary"
                                            :disabled="
                                                procesando ||
                                                !codigoManual.trim()
                                            "
                                            @click="validarManual"
                                        >
                                            <i class="fas fa-search"></i>
                                            Validar
                                        </el-button>
                                    </template>
                                </el-input>

                                <div class="text-muted small mt-2">
                                    <i class="fas fa-info-circle me-1"></i>
                                    Se verificará el
                                    {{ modalidadActual.label.toLowerCase() }}
                                    seleccionado.
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- RESULTADO -->
                <div class="col-xl-8 col-lg-7">
                    <div class="card border-0 shadow-sm h-100">
                        <div class="card-header bg-white border-bottom py-3">
                            <div
                                class="d-flex justify-content-between align-items-center"
                            >
                                <span class="fw-bold">
                                    <i
                                        class="fas fa-clipboard-check text-primary me-2"
                                    ></i>
                                    Resultado de validación
                                </span>

                                <el-button
                                    v-if="resultado"
                                    size="small"
                                    plain
                                    @click="limpiarResultado"
                                >
                                    <i class="fas fa-eraser me-1"></i>
                                    Limpiar
                                </el-button>
                            </div>
                        </div>

                        <div class="card-body p-3">
                            <!-- ESTADO VACÍO -->
                            <div v-if="!resultado" class="result-empty">
                                <i class="fas fa-user-clock"></i>

                                <h6 class="fw-bold mt-3 mb-1">
                                    Esperando validación
                                </h6>

                                <p class="text-muted small mb-0">
                                    Escanea el código QR o introduce el código
                                    manualmente para consultar el acceso.
                                </p>
                            </div>

                            <!-- RESULTADO -->
                            <div v-else>
                                <!-- ESTADO DE VALIDACIÓN -->
                                <div
                                    class="validation-banner"
                                    :class="
                                        resultado.success
                                            ? 'validation-success'
                                            : 'validation-error'
                                    "
                                >
                                    <div
                                        class="d-flex align-items-center gap-3"
                                    >
                                        <div class="validation-icon">
                                            <i
                                                :class="
                                                    resultado.success
                                                        ? 'fas fa-check'
                                                        : 'fas fa-times'
                                                "
                                            ></i>
                                        </div>

                                        <div class="flex-grow-1">
                                            <h5 class="fw-bold mb-1">
                                                {{
                                                    resultado.success
                                                        ? "ACCESO PERMITIDO"
                                                        : "ACCESO DENEGADO"
                                                }}
                                            </h5>

                                            <div class="small">
                                                {{ resultado.message }}
                                            </div>
                                        </div>

                                        <el-tag
                                            v-if="resultado.success"
                                            :type="
                                                obtenerColorTipo(
                                                    resultado.data.tipo,
                                                )
                                            "
                                            effect="light"
                                        >
                                            {{
                                                formatoTipo(resultado.data.tipo)
                                            }}
                                        </el-tag>
                                    </div>
                                </div>

                                <!-- INFORMACIÓN DEL CLIENTE -->
                                <template v-if="resultado.success">
                                    <div class="section-heading mt-3 mb-2">
                                        <i
                                            class="fas fa-user text-primary me-2"
                                        ></i>
                                        Información del cliente
                                    </div>

                                    <div class="client-info mb-3">
                                        <el-avatar
                                            :size="48"
                                            class="bg-primary"
                                        >
                                            <i class="fas fa-user fa-lg"></i>
                                        </el-avatar>

                                        <div class="flex-grow-1">
                                            <div class="fw-bold text-dark">
                                                {{
                                                    resultado.data.cliente
                                                        .nombre
                                                }}
                                            </div>

                                            <small class="text-muted">
                                                <i
                                                    class="fas fa-envelope me-1"
                                                ></i>
                                                {{
                                                    resultado.data.cliente
                                                        .correo ||
                                                    "Sin correo registrado"
                                                }}
                                            </small>
                                        </div>

                                        <el-tag type="success" effect="light">
                                            <i
                                                class="fas fa-check-circle me-1"
                                            ></i>
                                            Validado
                                        </el-tag>
                                    </div>

                                    <!-- CONTRATO -->
                                    <div class="section-heading mb-2">
                                        <i
                                            class="fas fa-file-contract text-primary me-2"
                                        ></i>
                                        Información del contrato
                                    </div>

                                    <!-- PRODUCTO -->
                                    <div class="product-info mb-3">
                                        <div class="product-icon">
                                            <i
                                                :class="
                                                    resultado.data.tipo ===
                                                    'PLAN'
                                                        ? 'fas fa-id-card'
                                                        : 'fas fa-concierge-bell'
                                                "
                                            ></i>
                                        </div>

                                        <div>
                                            <small class="text-muted d-block">
                                                {{
                                                    resultado.data.tipo ===
                                                    "PLAN"
                                                        ? "Plan contratado"
                                                        : "Servicio contratado"
                                                }}
                                            </small>

                                            <strong>
                                                {{
                                                    resultado.data.producto
                                                        .nombre
                                                }}
                                            </strong>
                                        </div>
                                    </div>

                                    <!-- CONTRATO INDEFINIDO -->
                                    <div
                                        v-if="esIndefinido"
                                        class="row g-2 mb-3"
                                    >
                                        <!-- PLAN -->
                                        <template
                                            v-if="
                                                resultado.data.tipo === 'PLAN'
                                            "
                                        >
                                            <div class="col-md-6">
                                                <div class="info-box">
                                                    <small class="text-muted">
                                                        Días disponibles
                                                    </small>

                                                    <div
                                                        class="info-number text-primary"
                                                    >
                                                        {{
                                                            registro.dias_restantes
                                                        }}
                                                    </div>

                                                    <small class="text-muted">
                                                        Días restantes
                                                    </small>
                                                </div>
                                            </div>

                                            <div class="col-md-6">
                                                <div class="info-box">
                                                    <small class="text-muted">
                                                        Horario contratado
                                                    </small>

                                                    <div class="fw-bold fs-5">
                                                        {{
                                                            resultado.data
                                                                .producto
                                                                .horario ||
                                                            "COMPLETO"
                                                        }}
                                                    </div>

                                                    <small class="text-muted">
                                                        {{
                                                            resultado.data
                                                                .producto
                                                                .hora_ini ||
                                                            "--:--"
                                                        }}
                                                        -
                                                        {{
                                                            resultado.data
                                                                .producto
                                                                .hora_fin ||
                                                            "--:--"
                                                        }}
                                                    </small>
                                                </div>
                                            </div>
                                        </template>

                                        <!-- SERVICIO -->
                                        <template
                                            v-if="
                                                resultado.data.tipo ===
                                                'SERVICIO'
                                            "
                                        >
                                            <div class="col-md-4">
                                                <div class="info-box">
                                                    <small class="text-muted">
                                                        Sesiones contratadas
                                                    </small>

                                                    <div class="info-number">
                                                        {{
                                                            registro.sesiones_totales
                                                        }}
                                                    </div>
                                                </div>
                                            </div>

                                            <div class="col-md-4">
                                                <div class="info-box">
                                                    <small class="text-muted">
                                                        Sesiones utilizadas
                                                    </small>

                                                    <div
                                                        class="info-number text-warning"
                                                    >
                                                        {{
                                                            registro.sesiones_utilizadas
                                                        }}
                                                    </div>
                                                </div>
                                            </div>

                                            <div class="col-md-4">
                                                <div class="info-box">
                                                    <small class="text-muted">
                                                        Sesiones restantes
                                                    </small>

                                                    <div
                                                        class="info-number text-success"
                                                    >
                                                        {{
                                                            registro.sesiones_restantes
                                                        }}
                                                    </div>
                                                </div>
                                            </div>
                                        </template>
                                    </div>

                                    <!-- CONTRATOS CON FECHA -->
                                    <div
                                        v-if="!esIndefinido"
                                        class="row g-2 mb-3"
                                    >
                                        <div class="col-md-6">
                                            <div class="date-box">
                                                <small
                                                    class="text-muted d-block mb-1"
                                                >
                                                    <i
                                                        class="far fa-calendar-alt me-1"
                                                    ></i>
                                                    Fecha de inicio
                                                </small>

                                                <strong>
                                                    {{
                                                        formatearFecha(
                                                            registro.fecha_inicio,
                                                        )
                                                    }}
                                                </strong>
                                            </div>
                                        </div>

                                        <div class="col-md-6">
                                            <div
                                                class="date-box expiration-box"
                                            >
                                                <small
                                                    class="text-warning fw-semibold d-block mb-1"
                                                >
                                                    <i
                                                        class="fas fa-calendar-times me-1"
                                                    ></i>
                                                    Fecha de vencimiento
                                                </small>

                                                <strong class="text-danger">
                                                    {{
                                                        formatearFecha(
                                                            registro.fecha_fin,
                                                        )
                                                    }}
                                                </strong>

                                                <div class="mt-1">
                                                    <el-tag
                                                        type="warning"
                                                        size="small"
                                                        effect="light"
                                                    >
                                                        Vigencia por fecha
                                                    </el-tag>
                                                </div>
                                            </div>
                                        </div>
                                    </div>

                                    <!-- HORARIO DEL PLAN -->
                                    <div
                                        v-if="
                                            resultado.data.tipo === 'PLAN' &&
                                            !esIndefinido
                                        "
                                        class="mb-3"
                                    >
                                        <el-descriptions
                                            :column="2"
                                            border
                                            size="small"
                                        >
                                            <el-descriptions-item
                                                label="Horario"
                                            >
                                                {{
                                                    resultado.data.producto
                                                        .horario || "COMPLETO"
                                                }}
                                            </el-descriptions-item>

                                            <el-descriptions-item
                                                label="Franja horaria"
                                            >
                                                {{
                                                    resultado.data.producto
                                                        .hora_ini || "--:--"
                                                }}
                                                -
                                                {{
                                                    resultado.data.producto
                                                        .hora_fin || "--:--"
                                                }}
                                            </el-descriptions-item>
                                        </el-descriptions>
                                    </div>

                                    <!-- REGISTRO DE ACCESO -->
                                    <div class="section-heading mb-2">
                                        <i
                                            class="fas fa-fingerprint text-primary me-2"
                                        ></i>
                                        Registro de acceso
                                    </div>

                                    <div class="row g-2 mb-3">
                                        <div class="col-md-6">
                                            <div class="access-detail">
                                                <i
                                                    class="far fa-calendar-check text-primary"
                                                ></i>
                                                <div>
                                                    <small
                                                        class="text-muted d-block"
                                                        >Fecha</small
                                                    >
                                                    <strong>
                                                        {{
                                                            resultado.data
                                                                .asistencia
                                                                .fecha
                                                        }}
                                                    </strong>
                                                </div>
                                            </div>
                                        </div>

                                        <div class="col-md-6">
                                            <div class="access-detail">
                                                <i
                                                    class="far fa-clock text-primary"
                                                ></i>
                                                <div>
                                                    <small
                                                        class="text-muted d-block"
                                                        >Hora</small
                                                    >
                                                    <strong>
                                                        {{
                                                            resultado.data
                                                                .asistencia.hora
                                                        }}
                                                    </strong>
                                                </div>
                                            </div>
                                        </div>
                                    </div>

                                    <el-alert
                                        type="success"
                                        :closable="false"
                                        show-icon
                                        :title="
                                            resultado.data.tipo === 'PLAN'
                                                ? 'Asistencia registrada correctamente.'
                                                : 'Acceso al servicio registrado correctamente.'
                                        "
                                    />
                                </template>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- HISTORIAL -->
            <div class="card border-0 shadow-sm mt-3">
                <div class="card-header bg-white border-bottom py-3">
                    <div
                        class="d-flex justify-content-between align-items-center flex-wrap gap-2"
                    >
                        <div>
                            <h6 class="fw-bold mb-1">
                                <i class="fas fa-history text-primary me-2"></i>
                                Historial de accesos
                            </h6>

                            <small class="text-muted">
                                Últimos registros de ingreso de clientes.
                            </small>
                        </div>

                        <el-button
                            type="primary"
                            plain
                            size="small"
                            :loading="cargando"
                            @click="obtenerHistorial"
                        >
                            <i class="fas fa-sync-alt me-1"></i>
                            Actualizar
                        </el-button>
                    </div>
                </div>

                <div class="card-body p-0">
                    <div class="table-responsive">
                        <table class="table clean-table align-middle mb-0">
                            <thead>
                                <tr>
                                    <th class="ps-3" style="width: 55px">#</th>
                                    <th>Cliente</th>
                                    <th>Modalidad</th>
                                    <th>Plan / Servicio</th>
                                    <th>Sucursal</th>
                                    <th>Fecha</th>
                                    <th class="text-center pe-3">Hora</th>
                                </tr>
                            </thead>

                            <tbody>
                                <template v-if="historial.length">
                                    <tr
                                        v-for="(row, index) in historial"
                                        :key="row.id ?? index"
                                    >
                                        <td class="ps-3 text-muted">
                                            {{ index + 1 }}
                                        </td>

                                        <td>
                                            <div
                                                class="d-flex align-items-center gap-2"
                                            >
                                                <div class="user-avatar">
                                                    <i class="fas fa-user"></i>
                                                </div>

                                                <span
                                                    class="fw-medium text-dark"
                                                >
                                                    {{ row.cliente }}
                                                </span>
                                            </div>
                                        </td>

                                        <td>
                                            <el-tag
                                                :type="
                                                    obtenerColorTipo(row.tipo)
                                                "
                                                effect="light"
                                                size="small"
                                            >
                                                <i
                                                    :class="
                                                        row.tipo === 'SERVICIO'
                                                            ? 'fas fa-concierge-bell'
                                                            : 'fas fa-id-card'
                                                    "
                                                    class="me-1"
                                                ></i>

                                                {{ row.tipo || "PLAN" }}
                                            </el-tag>
                                        </td>

                                        <td class="text-dark">
                                            {{ row.producto || "-" }}
                                        </td>

                                        <td class="small">
                                            {{ row.sucursal || "-" }}
                                        </td>

                                        <td>
                                            <span class="text-dark">
                                                <i
                                                    class="far fa-calendar-alt text-muted me-1"
                                                ></i>
                                                {{ row.fecha }}
                                            </span>
                                        </td>

                                        <td class="text-center pe-3">
                                            <el-tag
                                                type="success"
                                                effect="light"
                                                size="small"
                                            >
                                                <i
                                                    class="far fa-clock me-1"
                                                ></i>
                                                {{ row.hora }}
                                            </el-tag>
                                        </td>
                                    </tr>
                                </template>

                                <tr v-else>
                                    <td colspan="7" class="empty-state">
                                        <i class="far fa-folder-open"></i>

                                        <div class="fw-medium mt-2">
                                            No existen accesos registrados
                                        </div>

                                        <small>
                                            Los registros de acceso aparecerán
                                            aquí.
                                        </small>
                                    </td>
                                </tr>
                            </tbody>
                        </table>
                    </div>
                </div>

                <div class="card-footer bg-white border-0 py-2 px-3">
                    <div
                        class="d-flex justify-content-between align-items-center flex-wrap gap-2"
                    >
                        <small class="text-muted">
                            Total de registros mostrados:
                            <strong>{{ historial.length }}</strong>
                        </small>

                        <small class="text-muted">
                            <i class="fas fa-history me-1"></i>
                            Historial de recepción
                        </small>
                    </div>
                </div>
            </div>
        </div>
    </div>
</template>

<style scoped>
/* CONTENEDOR GENERAL */
.access-container {
    width: 100%;
    max-width: 1700px;
}

/* NAVEGACIÓN */
.access-tabs {
    display: flex;
    gap: 10px;
    border-bottom: 1px solid #e9ecef;
}

.access-tab {
    display: flex;
    align-items: center;
    gap: 10px;
    min-width: 180px;
    padding: 12px 16px;
    border: 1px solid #e9ecef;
    border-bottom: 3px solid transparent;
    border-radius: 7px 7px 0 0;
    background: #f8f9fa;
    color: #6c757d;
    transition: all 0.2s ease;
    text-align: left;
}

.access-tab:hover {
    background: #f0f4ff;
    color: var(--el-color-primary);
}

.access-tab.active {
    color: var(--el-color-primary);
    background: #fff;
    border-color: #dce5f5;
    border-bottom: 3px solid var(--el-color-primary);
}

.access-tab > i:first-child {
    font-size: 17px;
}

.tab-check {
    font-size: 14px;
}

/* CÁMARA */
.qr-camera-wrapper {
    position: relative;
    min-height: 260px;
    background: #212529;
    border-radius: 9px;
    overflow: hidden;
}

#lector-qr {
    width: 100%;
}

.camera-placeholder {
    position: absolute;
    inset: 0;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    color: white;
    background: #212529;
    text-align: center;
    pointer-events: none;
}

.camera-placeholder i {
    color: #adb5bd;
}

.camera-placeholder small {
    color: #adb5bd;
}

/* RESULTADO VACÍO */
.result-empty {
    min-height: 340px;
    display: flex;
    flex-direction: column;
    justify-content: center;
    align-items: center;
    text-align: center;
    padding: 25px;
}

.result-empty > i {
    font-size: 55px;
    color: #adb5bd;
    opacity: 0.65;
}

/* BANNER DE VALIDACIÓN */
.validation-banner {
    padding: 14px 16px;
    border-radius: 8px;
    border-left: 5px solid;
}

.validation-success {
    background: #eaf7ef;
    border-color: #198754;
    color: #146c43;
}

.validation-error {
    background: #fceeee;
    border-color: #dc3545;
    color: #b02a37;
}

.validation-icon {
    width: 42px;
    height: 42px;
    flex-shrink: 0;
    border-radius: 50%;
    display: flex;
    justify-content: center;
    align-items: center;
    font-size: 20px;
    background: rgba(255, 255, 255, 0.7);
}

/* SECCIONES */
.section-heading {
    font-size: 13px;
    font-weight: 700;
    color: #343a40;
    padding-bottom: 7px;
    border-bottom: 1px solid #e9ecef;
}

/* CLIENTE */
.client-info {
    display: flex;
    align-items: center;
    gap: 12px;
    padding: 10px;
    background: #f8f9fa;
    border-radius: 8px;
}

/* PRODUCTO */
.product-info {
    display: flex;
    align-items: center;
    gap: 13px;
    padding: 12px;
    border: 1px solid #e9ecef;
    border-radius: 8px;
    background: #fff;
}

.product-icon {
    width: 42px;
    height: 42px;
    border-radius: 8px;
    background: #edf3ff;
    color: var(--el-color-primary);
    display: flex;
    justify-content: center;
    align-items: center;
    font-size: 20px;
}

/* INFORMACIÓN */
.info-box {
    height: 100%;
    text-align: center;
    padding: 12px 8px;
    background: #f8f9fa;
    border: 1px solid #e9ecef;
    border-radius: 8px;
}

.info-number {
    font-size: 27px;
    font-weight: 700;
    margin: 4px 0;
}

.date-box {
    height: 100%;
    padding: 12px;
    border: 1px solid #e9ecef;
    border-radius: 8px;
    background: #f8f9fa;
}

.expiration-box {
    background: #fffaf0;
    border-color: #ffe1a6;
}

/* ACCESO */
.access-detail {
    display: flex;
    align-items: center;
    gap: 12px;
    padding: 10px 12px;
    background: #f8f9fa;
    border: 1px solid #e9ecef;
    border-radius: 8px;
}

.access-detail > i {
    font-size: 20px;
}

/* HISTORIAL */
.user-avatar {
    width: 30px;
    height: 30px;
    flex-shrink: 0;
    border-radius: 50%;
    display: flex;
    justify-content: center;
    align-items: center;
    background: #edf3ff;
    color: var(--el-color-primary);
    font-size: 12px;
}

.empty-state {
    padding: 35px 15px !important;
    text-align: center;
    color: #6c757d;
}

.empty-state > i {
    font-size: 30px;
    opacity: 0.5;
}

/* RESPONSIVE */
@media (min-width: 1600px) {
    .access-container {
        max-width: 1550px;
    }

    .qr-camera-wrapper {
        min-height: 240px;
    }

    .card-body {
        padding: 14px !important;
    }
}

@media (max-width: 767px) {
    .access-tabs {
        flex-direction: column;
        border-bottom: 0;
    }

    .access-tab {
        width: 100%;
        border: 1px solid #e9ecef;
        border-radius: 7px;
    }

    .access-tab.active {
        border: 1px solid var(--el-color-primary);
        background: #edf3ff;
    }

    .validation-banner .el-tag {
        display: none;
    }

    .client-info {
        flex-wrap: wrap;
    }

    .result-empty {
        min-height: 240px;
    }
}
</style>
