<script>
import Asistencia from "@/Layouts/Asistencia.vue";

export default {
    layout: Asistencia,
};
</script>

<script setup>
import { ref, computed, onMounted, onBeforeUnmount } from "vue";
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
        descripcion: "Membresías y contratos",
        icon: "fas fa-id-card",
        color: "primary",
    },
    {
        name: "SERVICIO",
        label: "Servicios",
        descripcion: "Sesiones y servicios adicionales",
        icon: "fas fa-concierge-bell",
        color: "success",
    },
];

const modalidadActual = computed(() =>
    modalidades.find((item) => item.name === tipoValidacion.value),
);

const registro = computed(() => resultado.value?.data?.registro);

const esIndefinido = computed(() => registro.value?.indefinido === true);

const esPlan = computed(() => tipoValidacion.value === "PLAN");

const cambiarModalidad = (tipo) => {
    if (procesando.value) {
        ElMessage.warning("Espera a que termine la validación actual.");
        return;
    }

    tipoValidacion.value = tipo;
    resultado.value = null;
    codigoManual.value = "";
    errorCamara.value = "";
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
                qrbox: { width: 250, height: 250 },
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

const formatoTipo = (tipo) => (tipo === "SERVICIO" ? "Servicio" : "Plan");

const formatearFecha = (fecha) => {
    if (!fecha) return "-";

    const partes = String(fecha).substring(0, 10).split("-");

    if (partes.length !== 3) return fecha;

    return `${partes[2]}/${partes[1]}/${partes[0]}`;
};

const obtenerColorTipo = (tipo) =>
    tipo === "SERVICIO" ? "success" : "primary";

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
    <main class="attendance-page">
        <!-- ENCABEZADO -->
        <header class="page-header">
            <div class="header-info">
                <div class="header-icon">
                    <i class="fas fa-fingerprint"></i>
                </div>

                <div>
                    <h3>Control de acceso</h3>
                    <p>Gestión de ingresos y validación de clientes</p>
                </div>
            </div>

            <div class="reception-status">
                <span class="status-indicator"></span>
                Recepción operativa
            </div>
        </header>

        <!-- SELECTOR DE MODALIDAD -->
        <section class="mode-section">
            <div class="section-heading">
                <div>
                    <span class="section-overline">TIPO DE VALIDACIÓN</span>
                    <h5>Selecciona una modalidad</h5>
                </div>
                <span class="mode-hint">
                    <i class="fas fa-info-circle"></i>
                    Elige qué deseas validar
                </span>
            </div>

            <div class="mode-selector">
                <button
                    v-for="modalidad in modalidades"
                    :key="modalidad.name"
                    type="button"
                    class="mode-option"
                    :class="[
                        modalidad.name === 'PLAN'
                            ? 'mode-plan'
                            : 'mode-service',
                        tipoValidacion === modalidad.name ? 'active' : '',
                    ]"
                    :disabled="procesando"
                    @click="cambiarModalidad(modalidad.name)"
                >
                    <div class="mode-icon">
                        <i :class="modalidad.icon"></i>
                    </div>

                    <div class="mode-content">
                        <strong>{{ modalidad.label }}</strong>
                        <small>{{ modalidad.descripcion }}</small>
                    </div>

                    <div class="mode-check">
                        <i class="fas fa-check"></i>
                    </div>
                </button>
            </div>
        </section>

        <!-- ÁREA PRINCIPAL -->
        <section class="workspace">
            <!-- PANEL IZQUIERDO: LECTOR -->
            <aside class="scanner-column">
                <div class="panel scanner-panel">
                    <div class="panel-heading">
                        <div>
                            <span class="section-overline">RECEPCIÓN</span>
                            <h5>Lector de acceso</h5>
                        </div>

                        <span
                            class="camera-status"
                            :class="camaraActiva ? 'online' : 'offline'"
                        >
                            <span></span>
                            {{ camaraActiva ? "Activo" : "Inactivo" }}
                        </span>
                    </div>

                    <!-- VISUALIZADOR -->
                    <div class="scanner-viewport">
                        <div id="lector-qr"></div>

                        <div v-if="!camaraActiva" class="scanner-placeholder">
                            <div class="scanner-placeholder-icon">
                                <i class="fas fa-qrcode"></i>
                            </div>

                            <h6>Lector preparado</h6>
                            <p>
                                Activa la cámara para comenzar a escanear los
                                códigos QR.
                            </p>
                        </div>

                        <div v-if="procesando" class="scanner-processing">
                            <i class="fas fa-spinner fa-spin"></i>
                            <span>Validando acceso...</span>
                        </div>
                    </div>

                    <!-- CONTROLES DE CÁMARA -->
                    <div class="scanner-controls">
                        <el-button
                            v-if="!camaraActiva"
                            type="primary"
                            size="large"
                            class="w-100"
                            :disabled="procesando"
                            @click="iniciarCamara"
                        >
                            <i class="fas fa-camera me-2"></i>
                            Activar cámara
                        </el-button>

                        <el-button
                            v-else
                            type="danger"
                            plain
                            size="large"
                            class="w-100"
                            @click="detenerCamara"
                        >
                            <i class="fas fa-stop me-2"></i>
                            Detener cámara
                        </el-button>
                    </div>

                    <div
                        v-if="errorCamara"
                        class="alert alert-danger small mt-3 mb-0"
                    >
                        <i class="fas fa-exclamation-circle me-1"></i>
                        {{ errorCamara }}
                    </div>

                    <!-- DIVISOR -->
                    <div class="manual-divider">
                        <span>O utiliza el acceso manual</span>
                    </div>

                    <!-- VALIDACIÓN MANUAL -->
                    <div class="manual-section">
                        <label class="form-label"> Código de acceso </label>

                        <el-input
                            v-model="codigoManual"
                            size="large"
                            placeholder="Ej. 125-12345678"
                            :disabled="procesando"
                            @keyup.enter="validarManual"
                        >
                            <template #prefix>
                                <i class="fas fa-id-card"></i>
                            </template>

                            <template #append>
                                <el-button
                                    type="primary"
                                    :disabled="
                                        procesando || !codigoManual.trim()
                                    "
                                    @click="validarManual"
                                >
                                    <i class="fas fa-arrow-right"></i>
                                </el-button>
                            </template>
                        </el-input>

                        <div class="manual-help">
                            Introduce el código identificador del cliente.
                        </div>
                    </div>

                    <!-- MODALIDAD ACTUAL -->
                    <div
                        class="current-mode"
                        :class="esPlan ? 'current-plan' : 'current-service'"
                    >
                        <i :class="modalidadActual.icon"></i>

                        <div>
                            <small>MODALIDAD ACTUAL</small>
                            <strong>{{ modalidadActual.label }}</strong>
                        </div>

                        <i class="fas fa-check-circle ms-auto"></i>
                    </div>
                </div>
            </aside>

            <!-- PANEL DERECHO: RESULTADO -->
            <div class="result-column">
                <div class="panel result-panel">
                    <div class="panel-heading result-heading">
                        <div>
                            <span class="section-overline">VALIDACIÓN</span>
                            <h5>Información del acceso</h5>
                        </div>

                        <el-button
                            v-if="resultado"
                            text
                            type="info"
                            @click="limpiarResultado"
                        >
                            <i class="fas fa-times me-1"></i>
                            Limpiar
                        </el-button>
                    </div>

                    <!-- ESTADO VACÍO -->
                    <div v-if="!resultado" class="empty-result">
                        <div class="empty-illustration">
                            <i class="fas fa-user-check"></i>
                            <span class="empty-scan-line"></span>
                        </div>

                        <h5>Esperando un acceso</h5>

                        <p>
                            Cuando escanees un código QR o ingreses un código
                            manual, la información del cliente aparecerá en esta
                            sección.
                        </p>

                        <div class="empty-instructions">
                            <span>
                                <i class="fas fa-camera"></i>
                                Escanear QR
                            </span>
                            <span>
                                <i class="fas fa-keyboard"></i>
                                Código manual
                            </span>
                        </div>
                    </div>

                    <!-- RESULTADO -->
                    <div v-else class="result-content">
                        <!-- BANNER DE RESULTADO -->
                        <div
                            class="access-banner"
                            :class="
                                resultado.success
                                    ? 'access-approved'
                                    : 'access-denied'
                            "
                        >
                            <div class="access-icon">
                                <i
                                    :class="
                                        resultado.success
                                            ? 'fas fa-check'
                                            : 'fas fa-times'
                                    "
                                ></i>
                            </div>

                            <div class="access-message">
                                <strong>
                                    {{
                                        resultado.success
                                            ? "ACCESO PERMITIDO"
                                            : "ACCESO DENEGADO"
                                    }}
                                </strong>

                                <span>{{ resultado.message }}</span>
                            </div>

                            <el-tag
                                v-if="resultado.success"
                                :type="obtenerColorTipo(resultado.data.tipo)"
                                effect="dark"
                            >
                                {{ formatoTipo(resultado.data.tipo) }}
                            </el-tag>
                        </div>

                        <template v-if="resultado.success">
                            <!-- INFORMACIÓN DEL CLIENTE -->
                            <div class="client-card">
                                <div class="client-avatar">
                                    <i class="fas fa-user"></i>
                                </div>

                                <div class="client-info">
                                    <small>CLIENTE REGISTRADO</small>

                                    <h4>
                                        {{ resultado.data.cliente.nombre }}
                                    </h4>

                                    <span>
                                        <i class="fas fa-envelope"></i>
                                        {{
                                            resultado.data.cliente.correo ||
                                            "Sin correo registrado"
                                        }}
                                    </span>
                                </div>

                                <el-tag type="success" effect="light">
                                    <i class="fas fa-check-circle me-1"></i>
                                    Verificado
                                </el-tag>
                            </div>

                            <!-- CONTRATO -->
                            <div class="content-section">
                                <div class="content-section-title">
                                    <i class="fas fa-file-contract"></i>
                                    Contrato asociado
                                </div>

                                <div
                                    class="contract-card"
                                    :class="
                                        resultado.data.tipo === 'PLAN'
                                            ? 'contract-plan'
                                            : 'contract-service'
                                    "
                                >
                                    <div class="contract-icon">
                                        <i
                                            :class="
                                                resultado.data.tipo === 'PLAN'
                                                    ? 'fas fa-id-card'
                                                    : 'fas fa-concierge-bell'
                                            "
                                        ></i>
                                    </div>

                                    <div class="contract-info">
                                        <small>
                                            {{
                                                resultado.data.tipo === "PLAN"
                                                    ? "PLAN CONTRATADO"
                                                    : "SERVICIO CONTRATADO"
                                            }}
                                        </small>

                                        <h5>
                                            {{ resultado.data.producto.nombre }}
                                        </h5>
                                    </div>
                                </div>
                            </div>

                            <!-- PLAN / SERVICIO INDEFINIDO -->
                            <template v-if="esIndefinido">
                                <!-- PLAN -->
                                <div
                                    v-if="resultado.data.tipo === 'PLAN'"
                                    class="metrics-grid metrics-two"
                                >
                                    <div class="metric-card metric-primary">
                                        <small>DÍAS DISPONIBLES</small>
                                        <strong>
                                            {{ registro.dias_restantes }}
                                        </strong>
                                        <span>Días restantes</span>
                                    </div>

                                    <div class="metric-card metric-neutral">
                                        <small>HORARIO CONTRATADO</small>
                                        <strong class="metric-text">
                                            {{
                                                resultado.data.producto
                                                    .horario || "COMPLETO"
                                            }}
                                        </strong>
                                        <span>
                                            {{
                                                resultado.data.producto
                                                    .hora_ini || "--:--"
                                            }}
                                            -
                                            {{
                                                resultado.data.producto
                                                    .hora_fin || "--:--"
                                            }}
                                        </span>
                                    </div>
                                </div>

                                <!-- SERVICIO -->
                                <div
                                    v-if="resultado.data.tipo === 'SERVICIO'"
                                    class="metrics-grid metrics-three"
                                >
                                    <div class="metric-card metric-neutral">
                                        <small>CONTRATADAS</small>
                                        <strong>
                                            {{ registro.sesiones_totales }}
                                        </strong>
                                        <span>Sesiones</span>
                                    </div>

                                    <div class="metric-card metric-warning">
                                        <small>UTILIZADAS</small>
                                        <strong>
                                            {{ registro.sesiones_utilizadas }}
                                        </strong>
                                        <span>Sesiones</span>
                                    </div>

                                    <div class="metric-card metric-success">
                                        <small>DISPONIBLES</small>
                                        <strong>
                                            {{ registro.sesiones_restantes }}
                                        </strong>
                                        <span>Sesiones</span>
                                    </div>
                                </div>
                            </template>

                            <!-- PLAN / SERVICIO CON FECHAS -->
                            <div v-else class="metrics-grid metrics-two">
                                <div class="metric-card metric-neutral">
                                    <small>
                                        <i class="far fa-calendar-alt me-1"></i>
                                        FECHA DE INICIO
                                    </small>

                                    <strong class="metric-date">
                                        {{
                                            formatearFecha(
                                                registro.fecha_inicio,
                                            )
                                        }}
                                    </strong>

                                    <span>Inicio del contrato</span>
                                </div>

                                <div class="metric-card metric-warning">
                                    <small>
                                        <i
                                            class="far fa-calendar-times me-1"
                                        ></i>
                                        VENCIMIENTO
                                    </small>

                                    <strong class="metric-date">
                                        {{ formatearFecha(registro.fecha_fin) }}
                                    </strong>

                                    <span>Fecha de finalización</span>
                                </div>
                            </div>

                            <!-- HORARIO PLAN -->
                            <div
                                v-if="
                                    resultado.data.tipo === 'PLAN' &&
                                    !esIndefinido
                                "
                                class="schedule-card"
                            >
                                <div>
                                    <small>HORARIO</small>
                                    <strong>
                                        {{
                                            resultado.data.producto.horario ||
                                            "COMPLETO"
                                        }}
                                    </strong>
                                </div>

                                <div>
                                    <small>FRANJA HORARIA</small>
                                    <strong>
                                        {{
                                            resultado.data.producto.hora_ini ||
                                            "--:--"
                                        }}
                                        -
                                        {{
                                            resultado.data.producto.hora_fin ||
                                            "--:--"
                                        }}
                                    </strong>
                                </div>
                            </div>

                            <!-- REGISTRO DE ACCESO -->
                            <div class="access-record">
                                <div class="content-section-title">
                                    <i class="fas fa-fingerprint"></i>
                                    Registro de ingreso
                                </div>

                                <div class="record-grid">
                                    <div>
                                        <small>FECHA</small>
                                        <strong>
                                            <i
                                                class="far fa-calendar-check"
                                            ></i>
                                            {{
                                                resultado.data.asistencia.fecha
                                            }}
                                        </strong>
                                    </div>

                                    <div>
                                        <small>HORA</small>
                                        <strong>
                                            <i class="far fa-clock"></i>
                                            {{ resultado.data.asistencia.hora }}
                                        </strong>
                                    </div>
                                </div>
                            </div>
                        </template>
                    </div>
                </div>
            </div>
        </section>

        <!-- HISTORIAL -->
        <section class="panel history-panel">
            <div class="panel-heading history-heading">
                <div>
                    <span class="section-overline">ACTIVIDAD RECIENTE</span>
                    <h5>Historial de accesos</h5>
                    <p>Registro de ingresos de clientes.</p>
                </div>

                <div class="history-actions">
                    <span class="history-counter">
                        <i class="fas fa-list-ul"></i>
                        {{ historial.length }} registros
                    </span>

                    <el-button
                        type="primary"
                        plain
                        :loading="cargando"
                        @click="obtenerHistorial"
                    >
                        <i class="fas fa-sync-alt me-2"></i>
                        Actualizar
                    </el-button>
                </div>
            </div>

            <div class="table-responsive">
                <table class="table history-table align-middle mb-0">
                    <thead>
                        <tr>
                            <th class="ps-4">#</th>
                            <th>CLIENTE</th>
                            <th>MODALIDAD</th>
                            <th>PLAN / SERVICIO</th>
                            <th>SUCURSAL</th>
                            <th>FECHA</th>
                            <th class="text-center">HORA</th>
                        </tr>
                    </thead>

                    <tbody>
                        <tr
                            v-for="(row, index) in historial"
                            :key="row.id ?? index"
                        >
                            <td class="ps-4 text-muted">
                                {{ index + 1 }}
                            </td>

                            <td>
                                <div class="history-client">
                                    <div class="history-avatar">
                                        <i class="fas fa-user"></i>
                                    </div>
                                    <strong>{{ row.cliente }}</strong>
                                </div>
                            </td>

                            <td>
                                <el-tag
                                    :type="obtenerColorTipo(row.tipo)"
                                    effect="light"
                                    size="small"
                                >
                                    {{ formatoTipo(row.tipo) }}
                                </el-tag>
                            </td>

                            <td>{{ row.producto || "-" }}</td>

                            <td class="text-muted">
                                {{ row.sucursal || "-" }}
                            </td>

                            <td class="text-nowrap">
                                <i
                                    class="far fa-calendar-alt text-muted me-1"
                                ></i>
                                {{ row.fecha }}
                            </td>

                            <td class="text-center">
                                <span class="history-time">
                                    <i class="far fa-clock"></i>
                                    {{ row.hora }}
                                </span>
                            </td>
                        </tr>

                        <tr v-if="!historial.length">
                            <td colspan="7">
                                <div class="history-empty">
                                    <i class="far fa-folder-open"></i>
                                    <strong
                                        >No hay registros disponibles</strong
                                    >
                                    <span> Los accesos aparecerán aquí. </span>
                                </div>
                            </td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </section>

        <footer class="page-footer">
            <span>
                <i class="fas fa-shield-alt me-1"></i>
                Sistema de control de acceso
            </span>

            <span>Recepción</span>
        </footer>
    </main>
</template>

<style scoped>
/* ==========================================
   CONTENEDOR GENERAL
========================================== */

.attendance-page {
    width: 100%;
    max-width: 1480px;
    margin: 0 auto;
    padding: 28px 32px 20px;
    color: #273449;
}

/* ==========================================
   ENCABEZADO
========================================== */

.page-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 20px;
    margin-bottom: 30px;
}

.header-info {
    display: flex;
    align-items: center;
    gap: 15px;
}

.header-icon {
    width: 52px;
    height: 52px;
    display: flex;
    align-items: center;
    justify-content: center;
    background: #eaf1ff;
    color: #3569d4;
    border-radius: 14px;
    font-size: 23px;
}

.header-info h3 {
    font-size: 23px;
    font-weight: 750;
    letter-spacing: -0.6px;
    margin: 0 0 4px;
    color: #1e293b;
}

.header-info p {
    color: #8993a4;
    font-size: 13px;
    margin: 0;
}

.reception-status {
    display: flex;
    align-items: center;
    gap: 9px;
    padding: 9px 15px;
    border: 1px solid #d9eee2;
    background: #f0faf4;
    color: #198754;
    border-radius: 30px;
    font-size: 12px;
    font-weight: 700;
}

.status-indicator,
.camera-status span {
    width: 8px;
    height: 8px;
    border-radius: 50%;
    background: #22a06b;
}

/* ==========================================
   MODALIDADES
========================================== */

.mode-section {
    margin-bottom: 24px;
}

.section-heading {
    display: flex;
    justify-content: space-between;
    align-items: end;
    margin-bottom: 12px;
}

.section-overline {
    display: block;
    color: #98a2b3;
    font-size: 10px;
    font-weight: 800;
    letter-spacing: 1.1px;
    margin-bottom: 5px;
}

.section-heading h5,
.panel-heading h5 {
    font-size: 16px;
    font-weight: 750;
    color: #273449;
    margin: 0;
}

.mode-hint {
    color: #98a2b3;
    font-size: 11px;
}

.mode-selector {
    display: grid;
    grid-template-columns: repeat(2, minmax(0, 1fr));
    gap: 14px;
}

.mode-option {
    position: relative;
    display: flex;
    align-items: center;
    gap: 15px;
    width: 100%;
    min-height: 88px;
    padding: 17px 20px;
    background: #fff;
    border: 1px solid #e8edf3;
    border-radius: 12px;
    text-align: left;
    transition: all 0.2s ease;
}

.mode-option:hover:not(:disabled) {
    transform: translateY(-2px);
    border-color: #cbd5e1;
}

.mode-option:disabled {
    cursor: not-allowed;
    opacity: 0.7;
}

.mode-icon {
    width: 48px;
    height: 48px;
    display: flex;
    justify-content: center;
    align-items: center;
    flex-shrink: 0;
    border-radius: 12px;
    font-size: 20px;
    background: #f1f5f9;
    color: #64748b;
}

.mode-content {
    display: flex;
    flex-direction: column;
    gap: 4px;
}

.mode-content strong {
    font-size: 15px;
    color: #344054;
}

.mode-content small {
    color: #98a2b3;
    font-size: 11px;
}

.mode-check {
    margin-left: auto;
    width: 23px;
    height: 23px;
    display: flex;
    align-items: center;
    justify-content: center;
    border-radius: 50%;
    font-size: 11px;
    opacity: 0;
}

.mode-option.active .mode-check {
    opacity: 1;
}

.mode-plan.active {
    background: #f3f7ff;
    border: 1px solid #3974e8;
}

.mode-plan.active .mode-icon {
    background: #dce8ff;
    color: #3269d1;
}

.mode-plan.active .mode-content strong,
.mode-plan.active .mode-check {
    color: #3269d1;
}

.mode-service.active {
    background: #f1faf5;
    border: 1px solid #20a36b;
}

.mode-service.active .mode-icon {
    background: #d8f3e4;
    color: #188653;
}

.mode-service.active .mode-content strong,
.mode-service.active .mode-check {
    color: #188653;
}

/* ==========================================
   ESTRUCTURA PRINCIPAL
========================================== */

.workspace {
    display: grid;
    grid-template-columns: minmax(320px, 0.36fr) minmax(0, 0.64fr);
    gap: 20px;
    align-items: stretch;
}

.scanner-column,
.result-column {
    min-width: 0;
}

.panel {
    background: #fff;
    border: 1px solid #edf0f4;
    border-radius: 13px;
    box-shadow: 0 3px 15px rgba(30, 41, 59, 0.035);
}

.scanner-panel,
.result-panel {
    height: 100%;
    padding: 21px;
}

.panel-heading {
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 12px;
    margin-bottom: 20px;
}

.camera-status {
    display: flex;
    align-items: center;
    gap: 7px;
    font-size: 11px;
    font-weight: 700;
    padding: 6px 10px;
    border-radius: 20px;
}

.camera-status.online {
    color: #198754;
    background: #eaf8f0;
}

.camera-status.offline {
    color: #8490a1;
    background: #f1f3f6;
}

.camera-status.offline span {
    background: #aab3c0;
}

/* ==========================================
   LECTOR QR
========================================== */

.scanner-viewport {
    width: 100%;
    min-height: 290px;
    position: relative;
    display: flex;
    align-items: center;
    justify-content: center;
    background: #111c2d;
    border-radius: 11px;
    overflow: hidden;
}

#lector-qr {
    width: 100%;
    min-height: 290px;
}

#lector-qr video {
    object-fit: cover !important;
    border-radius: 10px;
}

#lector-qr img {
    display: none;
}

#lector-qr__scan_region {
    min-height: 250px;
}

#lector-qr__dashboard {
    display: none !important;
}

.scanner-placeholder {
    position: absolute;
    inset: 0;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    padding: 25px;
    text-align: center;
    pointer-events: none;
    color: #fff;
}

.scanner-placeholder-icon {
    width: 76px;
    height: 76px;
    display: flex;
    justify-content: center;
    align-items: center;
    border: 1px solid #34465e;
    background: #1d2b40;
    color: #8da9d8;
    border-radius: 18px;
    font-size: 34px;
    margin-bottom: 17px;
}

.scanner-placeholder h6 {
    font-size: 15px;
    font-weight: 700;
    margin-bottom: 7px;
}

.scanner-placeholder p {
    max-width: 230px;
    color: #9aa9bd;
    font-size: 11px;
    line-height: 1.6;
    margin: 0;
}

.scanner-processing {
    position: absolute;
    inset: 0;
    z-index: 5;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    gap: 12px;
    background: rgba(15, 23, 42, 0.86);
    color: white;
    font-size: 13px;
    font-weight: 600;
}

.scanner-processing i {
    font-size: 30px;
    color: #79a8ff;
}

.scanner-controls {
    margin-top: 15px;
}

.manual-divider {
    position: relative;
    text-align: center;
    margin: 24px 0 20px;
    border-bottom: 1px solid #edf0f4;
    line-height: 0;
}

.manual-divider span {
    position: relative;
    top: 1px;
    padding: 0 12px;
    background: #fff;
    color: #9aa3b1;
    font-size: 10px;
    font-weight: 700;
    text-transform: uppercase;
    letter-spacing: 0.5px;
}

.manual-section .form-label {
    font-size: 12px;
    font-weight: 700;
    color: #475467;
}

.manual-help {
    color: #9aa3b1;
    font-size: 10px;
    margin-top: 7px;
}

.current-mode {
    display: flex;
    align-items: center;
    gap: 12px;
    padding: 12px;
    border-radius: 9px;
    margin-top: 22px;
}

.current-mode > i:first-child {
    font-size: 18px;
}

.current-mode div {
    display: flex;
    flex-direction: column;
    gap: 3px;
}

.current-mode small {
    font-size: 9px;
    font-weight: 800;
    letter-spacing: 0.7px;
    opacity: 0.7;
}

.current-mode strong {
    font-size: 12px;
}

.current-plan {
    background: #eff5ff;
    color: #3269d1;
}

.current-service {
    background: #eefaf3;
    color: #188653;
}

/* ==========================================
   RESULTADO VACÍO
========================================== */

.result-panel {
    display: flex;
    flex-direction: column;
}

.result-heading {
    flex-shrink: 0;
}

.empty-result {
    flex: 1;
    min-height: 420px;
    display: flex;
    flex-direction: column;
    justify-content: center;
    align-items: center;
    text-align: center;
    padding: 30px;
}

.empty-illustration {
    position: relative;
    width: 105px;
    height: 105px;
    display: flex;
    align-items: center;
    justify-content: center;
    background: #f1f5fa;
    border-radius: 28px;
    color: #8ba2c4;
    font-size: 43px;
    margin-bottom: 23px;
    overflow: hidden;
}

.empty-scan-line {
    position: absolute;
    width: 65%;
    height: 2px;
    background: #4d85e5;
    opacity: 0.6;
    top: 50%;
}

.empty-result h5 {
    font-size: 18px;
    font-weight: 750;
    color: #344054;
    margin-bottom: 9px;
}

.empty-result p {
    max-width: 360px;
    color: #98a2b3;
    font-size: 12px;
    line-height: 1.7;
}

.empty-instructions {
    display: flex;
    gap: 20px;
    margin-top: 12px;
}

.empty-instructions span {
    color: #8490a1;
    font-size: 11px;
}

.empty-instructions i {
    color: #6386c1;
    margin-right: 5px;
}

/* ==========================================
   RESULTADO DE VALIDACIÓN
========================================== */

.result-content {
    display: flex;
    flex-direction: column;
    gap: 20px;
}

.access-banner {
    display: flex;
    align-items: center;
    gap: 14px;
    padding: 16px;
    border-radius: 11px;
}

.access-approved {
    background: #edf9f1;
    border: 1px solid #d8efdf;
    color: #198754;
}

.access-denied {
    background: #fff1f1;
    border: 1px solid #f5dddd;
    color: #dc3545;
}

.access-icon {
    width: 43px;
    height: 43px;
    display: flex;
    flex-shrink: 0;
    justify-content: center;
    align-items: center;
    border-radius: 50%;
    background: rgba(255, 255, 255, 0.8);
    font-size: 19px;
}

.access-message {
    display: flex;
    flex-direction: column;
    gap: 4px;
    flex: 1;
    min-width: 0;
}

.access-message strong {
    font-size: 15px;
    font-weight: 800;
}

.access-message span {
    font-size: 11px;
    line-height: 1.5;
}

.client-card {
    display: flex;
    align-items: center;
    gap: 15px;
    padding-bottom: 20px;
    border-bottom: 1px solid #edf0f4;
}

.client-avatar {
    width: 57px;
    height: 57px;
    display: flex;
    flex-shrink: 0;
    align-items: center;
    justify-content: center;
    background: #edf3ff;
    color: #3972d8;
    border-radius: 16px;
    font-size: 24px;
}

.client-info {
    flex: 1;
    min-width: 0;
}

.client-info small,
.contract-info small {
    color: #98a2b3;
    font-size: 9px;
    font-weight: 800;
    letter-spacing: 0.7px;
}

.client-info h4 {
    color: #273449;
    font-size: 17px;
    font-weight: 750;
    margin: 4px 0;
}

.client-info span {
    color: #98a2b3;
    font-size: 11px;
    overflow-wrap: anywhere;
}

.client-info span i {
    margin-right: 4px;
}

/* ==========================================
   CONTRATO
========================================== */

.content-section-title {
    display: flex;
    align-items: center;
    gap: 9px;
    color: #344054;
    font-size: 12px;
    font-weight: 750;
    margin-bottom: 12px;
}

.content-section-title i {
    color: #6386c1;
    font-size: 14px;
}

.contract-card {
    display: flex;
    align-items: center;
    gap: 14px;
    padding: 15px;
    border-radius: 10px;
    border: 1px solid transparent;
}

.contract-plan {
    background: #f3f7ff;
    border-color: #e0eaff;
}

.contract-service {
    background: #f0faf4;
    border-color: #dff1e6;
}

.contract-icon {
    width: 43px;
    height: 43px;
    display: flex;
    align-items: center;
    justify-content: center;
    border-radius: 11px;
    font-size: 19px;
    flex-shrink: 0;
}

.contract-plan .contract-icon {
    background: #dce8ff;
    color: #3269d1;
}

.contract-service .contract-icon {
    background: #d9f1e3;
    color: #188653;
}

.contract-info h5 {
    color: #273449;
    font-size: 15px;
    font-weight: 750;
    margin: 4px 0 0;
}

/* ==========================================
   MÉTRICAS
========================================== */

.metrics-grid {
    display: grid;
    gap: 12px;
}

.metrics-two {
    grid-template-columns: repeat(2, minmax(0, 1fr));
}

.metrics-three {
    grid-template-columns: repeat(3, minmax(0, 1fr));
}

.metric-card {
    display: flex;
    flex-direction: column;
    justify-content: center;
    min-height: 115px;
    padding: 15px;
    border: 1px solid transparent;
    border-radius: 10px;
}

.metric-card small {
    font-size: 9px;
    font-weight: 800;
    letter-spacing: 0.5px;
    margin-bottom: 7px;
}

.metric-card strong {
    font-size: 32px;
    line-height: 1.2;
    font-weight: 800;
}

.metric-card span {
    font-size: 10px;
    margin-top: 5px;
    opacity: 0.75;
}

.metric-card .metric-text {
    font-size: 19px;
}

.metric-card .metric-date {
    font-size: 19px;
}

.metric-primary {
    color: #3269d1;
    background: #eff5ff;
    border-color: #e1ebff;
}

.metric-neutral {
    color: #475467;
    background: #f5f7fa;
    border-color: #e9edf2;
}

.metric-warning {
    color: #b7791f;
    background: #fff8e8;
    border-color: #f9ebc9;
}

.metric-success {
    color: #198754;
    background: #eff9f3;
    border-color: #dcefe3;
}

/* ==========================================
   HORARIO
========================================== */

.schedule-card {
    display: grid;
    grid-template-columns: repeat(2, minmax(0, 1fr));
    gap: 12px;
    padding: 14px;
    background: #f7f8fa;
    border: 1px solid #edf0f4;
    border-radius: 10px;
}

.schedule-card div {
    display: flex;
    flex-direction: column;
    gap: 5px;
}

.schedule-card small,
.record-grid small {
    color: #98a2b3;
    font-size: 9px;
    font-weight: 800;
    letter-spacing: 0.5px;
}

.schedule-card strong {
    color: #344054;
    font-size: 13px;
}

/* ==========================================
   REGISTRO DE ACCESO
========================================== */

.access-record {
    border-top: 1px solid #edf0f4;
    padding-top: 18px;
}

.record-grid {
    display: grid;
    grid-template-columns: repeat(2, minmax(0, 1fr));
    gap: 12px;
}

.record-grid > div {
    display: flex;
    flex-direction: column;
    gap: 9px;
    padding: 13px;
    background: #f7f8fa;
    border-radius: 9px;
}

.record-grid strong {
    color: #344054;
    font-size: 12px;
}

.record-grid strong i {
    color: #6386c1;
    margin-right: 6px;
}

/* ==========================================
   HISTORIAL
========================================== */

.history-panel {
    margin-top: 23px;
    overflow: hidden;
}

.history-heading {
    padding: 20px 22px;
    margin: 0;
}

.history-heading p {
    color: #98a2b3;
    font-size: 11px;
    margin: 5px 0 0;
}

.history-actions {
    display: flex;
    align-items: center;
    gap: 15px;
}

.history-counter {
    color: #8490a1;
    font-size: 11px;
}

.history-table thead th {
    padding: 13px 12px;
    color: #8a95a6;
    background: #f8f9fb;
    border-top: 1px solid #edf0f4;
    border-bottom: 1px solid #edf0f4;
    font-size: 9px;
    font-weight: 800;
    letter-spacing: 0.6px;
    white-space: nowrap;
}

.history-table tbody td {
    padding: 13px 12px;
    color: #475467;
    font-size: 11px;
    border-bottom: 1px solid #f0f2f5;
}

.history-table tbody tr:last-child td {
    border-bottom: 0;
}

.history-client {
    display: flex;
    align-items: center;
    gap: 10px;
    white-space: nowrap;
}

.history-client strong {
    color: #344054;
    font-size: 11px;
}

.history-avatar {
    width: 30px;
    height: 30px;
    display: flex;
    align-items: center;
    justify-content: center;
    background: #f0f3f8;
    color: #71819a;
    border-radius: 9px;
}

.history-time {
    display: inline-flex;
    align-items: center;
    gap: 6px;
    color: #198754;
    background: #edf8f1;
    padding: 6px 9px;
    border-radius: 6px;
    font-size: 10px;
    font-weight: 700;
}

.history-empty {
    display: flex;
    flex-direction: column;
    align-items: center;
    padding: 45px 15px;
    gap: 8px;
    color: #98a2b3;
}

.history-empty i {
    font-size: 30px;
    margin-bottom: 5px;
}

.history-empty strong {
    color: #475467;
    font-size: 13px;
}

.history-empty span {
    font-size: 11px;
}

/* ==========================================
   PIE
========================================== */

.page-footer {
    display: flex;
    justify-content: space-between;
    padding: 18px 3px 5px;
    color: #a0a9b7;
    font-size: 10px;
}

/* ==========================================
   RESPONSIVE
========================================== */

@media (min-width: 1600px) {
    .attendance-page {
        max-width: 1540px;
        padding-left: 40px;
        padding-right: 40px;
    }

    .workspace {
        grid-template-columns: minmax(350px, 0.36fr) minmax(0, 0.64fr);
    }
}

@media (max-width: 1100px) {
    .attendance-page {
        padding: 22px;
    }

    .workspace {
        grid-template-columns: minmax(280px, 0.4fr) minmax(0, 0.6fr);
        gap: 14px;
    }

    .scanner-panel,
    .result-panel {
        padding: 16px;
    }

    .metrics-three {
        grid-template-columns: 1fr;
    }

    .metric-card {
        min-height: 95px;
    }
}

@media (max-width: 767px) {
    .attendance-page {
        padding: 17px 12px;
    }

    .page-header {
        align-items: flex-start;
    }

    .header-info h3 {
        font-size: 19px;
    }

    .header-info p {
        font-size: 11px;
    }

    .header-icon {
        width: 44px;
        height: 44px;
        font-size: 19px;
    }

    .reception-status {
        font-size: 10px;
        padding: 7px 10px;
    }

    .section-heading {
        align-items: flex-start;
    }

    .mode-hint {
        display: none;
    }

    .mode-selector {
        gap: 8px;
    }

    .mode-option {
        min-height: 100px;
        padding: 12px 9px;
        gap: 8px;
    }

    .mode-icon {
        width: 37px;
        height: 37px;
        font-size: 16px;
    }

    .mode-content strong {
        font-size: 12px;
    }

    .mode-content small {
        font-size: 9px;
    }

    .mode-check {
        display: none;
    }

    .workspace {
        grid-template-columns: 1fr;
        gap: 15px;
    }

    .scanner-viewport,
    #lector-qr {
        min-height: 270px;
    }

    .scanner-panel,
    .result-panel {
        padding: 15px;
    }

    .empty-result {
        min-height: 310px;
    }

    .client-card {
        flex-wrap: wrap;
    }

    .client-info {
        flex-basis: calc(100% - 75px);
    }

    .client-card > .el-tag {
        margin-left: 72px;
    }

    .access-banner {
        flex-wrap: wrap;
    }

    .metrics-three {
        grid-template-columns: repeat(3, minmax(0, 1fr));
        gap: 7px;
    }

    .metric-card {
        min-height: 100px;
        padding: 10px 8px;
    }

    .metric-card strong {
        font-size: 25px;
    }

    .metric-card small {
        font-size: 8px;
    }

    .metric-card span {
        font-size: 9px;
    }

    .history-heading {
        align-items: flex-start;
        flex-direction: column;
    }

    .history-actions {
        width: 100%;
        justify-content: space-between;
    }

    .page-footer {
        font-size: 9px;
    }
}

@media (max-width: 400px) {
    .metrics-two,
    .record-grid,
    .schedule-card {
        grid-template-columns: 1fr;
    }

    .metrics-three {
        grid-template-columns: 1fr;
    }

    .mode-option {
        flex-direction: column;
        align-items: flex-start;
    }

    .mode-content small {
        line-height: 1.4;
    }
}
</style>
