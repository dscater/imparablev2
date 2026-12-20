<script>
import Asistencia from "@/Layouts/Asistencia.vue";

export default {
    layout: Asistencia,
};
</script>

<script setup>
import { ref, onBeforeUnmount } from "vue";
import axios from "axios";
import { Html5Qrcode } from "html5-qrcode";

const scanner = ref(null);

const camaraActiva = ref(false);
const procesando = ref(false);

const resultado = ref(null);
const codigoManual = ref("");
const errorCamara = ref("");

let temporizador = null;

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

// FORMATO MONEDA
const formatoMoneda = (valor) => {
    return new Intl.NumberFormat("en-US", {
        minimumFractionDigits: 2,
        maximumFractionDigits: 2,
    }).format(Number(valor || 0));
};

// FORMATO FECHA DD/MM/YYYY
const formatoFecha = (fecha) => {
    if (!fecha) return "-";

    // Evitar desplazamientos de fecha por zona horaria.
    const valor = String(fecha).substring(0, 10);
    const partes = valor.split("-");

    if (partes.length !== 3) return fecha;

    const [anio, mes, dia] = partes;

    if (!anio || !mes || !dia) return fecha;

    return `${dia}/${mes}/${anio}`;
};

// ESTADO INSCRIPCIÓN
const estadoInscripcion = (estado) => {
    const estados = {
        0: { texto: "Finalizado", clase: "secondary" },
        1: { texto: "Activo", clase: "success" },
        2: { texto: "Pausado", clase: "warning" },
        3: { texto: "Pendiente", clase: "primary" },
    };

    return (
        estados[estado] || {
            texto: "Desconocido",
            clase: "secondary",
        }
    );
};

// CONSULTAR CLIENTE
const validarQr = async (token) => {
    resultado.value = null;

    try {
        const response = await axios.post(route("consultas.consultaCliente"), {
            token,
        });

        resultado.value = response.data;

        reproducirSonido("success");
    } catch (error) {
        resultado.value = {
            success: false,
            message:
                error.response?.data?.message ||
                "No fue posible consultar la información.",
        };

        reproducirSonido("error");
    } finally {
        temporizador = setTimeout(async () => {
            procesando.value = false;

            if (scanner.value?.isScanning) {
                try {
                    await scanner.value.resume();
                } catch (error) {
                    console.error(error);
                }
            }
        }, 1800);
    }
};

// INICIAR CÁMARA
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
                qrbox: { width: 230, height: 230 },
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
    }
};

// DETENER CÁMARA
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

// CONSULTA MANUAL
const validarManual = async () => {
    const codigo = codigoManual.value.trim();

    if (!codigo) return;

    if (!/^[0-9]+-[0-9]+$/.test(codigo)) {
        resultado.value = {
            success: false,
            message:
                "El código debe tener el formato ID-CI. Ejemplo: 1-123456.",
        };
        return;
    }

    if (procesando.value) return;

    procesando.value = true;
    codigoManual.value = "";

    await validarQr(codigo);
};

// NUEVA CONSULTA
const limpiarResultado = () => {
    resultado.value = null;
    codigoManual.value = "";
};

// LIMPIEZA
onBeforeUnmount(async () => {
    if (temporizador) {
        clearTimeout(temporizador);
    }

    if (scanner.value?.isScanning) {
        await scanner.value.stop();
    }

    scanner.value?.clear();
});
</script>

<template>
    <div class="consulta-page">
        <div class="container py-4 py-lg-5">
            <!-- ENCABEZADO -->
            <div class="text-center mb-4">
                <div class="icon-header mb-3">
                    <i class="fas fa-user-circle"></i>
                </div>

                <h3 class="fw-bold mb-1">Consulta de cliente</h3>

                <p class="text-muted mb-0">
                    Consulta tu información, inscripciones y pagos pendientes.
                </p>
            </div>

            <div class="row justify-content-center">
                <div class="col-xl-10">
                    <!-- BUSCADOR -->
                    <div class="card border-0 shadow-sm mb-4">
                        <div class="card-body p-3 p-md-4">
                            <div class="row align-items-center g-4">
                                <!-- ESCÁNER -->
                                <div class="col-md-5">
                                    <div class="scanner-wrapper">
                                        <div id="lector-qr"></div>

                                        <div
                                            v-if="!camaraActiva"
                                            class="scanner-placeholder"
                                        >
                                            <i class="fas fa-qrcode"></i>
                                            <span>Escanea tu código QR</span>
                                        </div>
                                    </div>

                                    <div class="d-flex gap-2 mt-3">
                                        <button
                                            v-if="!camaraActiva"
                                            class="btn btn-dark flex-grow-1"
                                            :disabled="procesando"
                                            @click="iniciarCamara"
                                        >
                                            <i class="fas fa-camera me-2"></i>
                                            Activar cámara
                                        </button>

                                        <button
                                            v-else
                                            class="btn btn-outline-danger flex-grow-1"
                                            @click="detenerCamara"
                                        >
                                            <i class="fas fa-stop me-2"></i>
                                            Detener cámara
                                        </button>
                                    </div>

                                    <div
                                        v-if="errorCamara"
                                        class="text-danger small mt-2 text-center"
                                    >
                                        {{ errorCamara }}
                                    </div>

                                    <div class="text-center mt-2">
                                        <small class="text-muted">
                                            {{
                                                camaraActiva
                                                    ? "Cámara activa"
                                                    : "La cámara se activa manualmente"
                                            }}
                                        </small>
                                    </div>
                                </div>

                                <!-- SEPARADOR -->
                                <div class="col-md-2 text-center">
                                    <span class="text-muted small fw-semibold">
                                        O
                                    </span>
                                </div>

                                <!-- CÓDIGO MANUAL -->
                                <div class="col-md-5">
                                    <h6 class="fw-bold mb-2">
                                        Consulta con código
                                    </h6>

                                    <p class="text-muted small">
                                        Introduce el código que recibiste al
                                        registrarte.
                                    </p>

                                    <form @submit.prevent="validarManual">
                                        <div class="input-group">
                                            <input
                                                v-model="codigoManual"
                                                type="text"
                                                class="form-control"
                                                placeholder="ID-CI"
                                                autocomplete="off"
                                                :disabled="procesando"
                                            />

                                            <button
                                                class="btn btn-dark"
                                                type="submit"
                                                :disabled="
                                                    procesando ||
                                                    !codigoManual.trim()
                                                "
                                            >
                                                <i class="fas fa-search"></i>
                                            </button>
                                        </div>
                                    </form>

                                    <small class="text-muted mt-2 d-block">
                                        Ejemplo: 1-123456
                                    </small>

                                    <div
                                        v-if="procesando"
                                        class="text-primary small mt-3"
                                    >
                                        <span
                                            class="spinner-border spinner-border-sm me-2"
                                        ></span>
                                        Consultando información...
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- RESULTADO -->
                    <template v-if="resultado">
                        <!-- NO ENCONTRADO -->
                        <div
                            v-if="!resultado.success"
                            class="alert alert-warning border-0 shadow-sm"
                        >
                            <div class="d-flex align-items-center">
                                <i
                                    class="fas fa-exclamation-circle fs-4 me-3"
                                ></i>
                                <div>
                                    <strong>Consulta no disponible</strong>
                                    <div>{{ resultado.message }}</div>
                                </div>
                            </div>
                        </div>

                        <!-- INFORMACIÓN -->
                        <template v-else>
                            <!-- DATOS PERSONALES -->
                            <div class="card border-0 shadow-sm mb-4">
                                <div class="card-body p-3 p-md-4">
                                    <div
                                        class="d-flex justify-content-between align-items-start mb-4"
                                    >
                                        <div>
                                            <small class="text-muted">
                                                INFORMACIÓN PERSONAL
                                            </small>

                                            <h4 class="fw-bold mb-1 mt-1">
                                                {{
                                                    resultado.data.cliente
                                                        .nombre
                                                }}
                                                {{
                                                    resultado.data.cliente
                                                        .paterno
                                                }}
                                                {{
                                                    resultado.data.cliente
                                                        .materno
                                                }}
                                            </h4>

                                            <span class="text-muted">
                                                CI:
                                                {{ resultado.data.cliente.ci }}
                                                {{
                                                    resultado.data.cliente
                                                        .ci_exp || ""
                                                }}
                                            </span>
                                        </div>

                                        <span
                                            class="badge bg-success-subtle text-success"
                                        >
                                            Registrado
                                        </span>
                                    </div>

                                    <div class="row g-3">
                                        <div class="col-md-6">
                                            <div class="info-item">
                                                <small
                                                    >Fecha de nacimiento</small
                                                >
                                                <strong>
                                                    {{
                                                        formatoFecha(
                                                            resultado.data
                                                                .cliente
                                                                .fecha_nac,
                                                        )
                                                    }}
                                                </strong>
                                            </div>
                                        </div>

                                        <div class="col-md-6">
                                            <div class="info-item">
                                                <small>Teléfono</small>
                                                <strong>
                                                    {{
                                                        resultado.data.cliente
                                                            .fono || "-"
                                                    }}
                                                </strong>
                                            </div>
                                        </div>

                                        <div class="col-md-6">
                                            <div class="info-item">
                                                <small
                                                    >Correo electrónico</small
                                                >
                                                <strong>
                                                    {{
                                                        resultado.data.cliente
                                                            .correo || "-"
                                                    }}
                                                </strong>
                                            </div>
                                        </div>

                                        <div class="col-md-6">
                                            <div class="info-item">
                                                <small>Dirección</small>
                                                <strong>
                                                    {{
                                                        resultado.data.cliente
                                                            .dir || "-"
                                                    }}
                                                </strong>
                                            </div>
                                        </div>

                                        <div class="col-md-6">
                                            <div class="info-item">
                                                <small
                                                    >Contacto de
                                                    referencia</small
                                                >
                                                <strong>
                                                    {{
                                                        resultado.data.cliente
                                                            .nom_ref || "-"
                                                    }}
                                                </strong>
                                            </div>
                                        </div>

                                        <div class="col-md-6">
                                            <div class="info-item">
                                                <small
                                                    >Teléfono de
                                                    referencia</small
                                                >
                                                <strong>
                                                    {{
                                                        resultado.data.cliente
                                                            .fono_ref || "-"
                                                    }}
                                                </strong>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <!-- RESUMEN -->
                            <div class="card border-0 shadow-sm mb-4">
                                <div class="card-body p-3 p-md-4">
                                    <h6 class="fw-bold mb-3">
                                        Resumen de cuenta
                                    </h6>

                                    <div class="row g-3 text-center">
                                        <div class="col-4">
                                            <div class="summary-item">
                                                <h3>
                                                    {{
                                                        resultado.data.resumen
                                                            .total_inscripciones
                                                    }}
                                                </h3>
                                                <small>Inscripciones</small>
                                            </div>
                                        </div>

                                        <div class="col-4">
                                            <div class="summary-item">
                                                <h3 class="text-success">
                                                    {{
                                                        resultado.data.resumen
                                                            .inscripciones_activas
                                                    }}
                                                </h3>
                                                <small>Activas</small>
                                            </div>
                                        </div>

                                        <div class="col-4">
                                            <div class="summary-item">
                                                <h3 class="text-warning">
                                                    {{
                                                        resultado.data.resumen
                                                            .ventas_pendientes
                                                    }}
                                                </h3>
                                                <small>Ventas pendientes</small>
                                            </div>
                                        </div>
                                    </div>

                                    <hr />

                                    <div
                                        class="d-flex justify-content-between align-items-center flex-wrap gap-2"
                                    >
                                        <div>
                                            <small class="text-muted">
                                                SALDO TOTAL PENDIENTE
                                            </small>
                                            <h3
                                                class="fw-bold mb-0 text-danger"
                                            >
                                                {{
                                                    formatoMoneda(
                                                        resultado.data.resumen
                                                            .total_deuda,
                                                    )
                                                }}
                                                <small class="fs-6">Bs</small>
                                            </h3>
                                        </div>

                                        <i
                                            class="fas fa-wallet fs-2 text-muted"
                                        ></i>
                                    </div>
                                </div>
                            </div>

                            <!-- INSCRIPCIONES -->
                            <div class="card border-0 shadow-sm mb-4">
                                <div class="card-body p-3 p-md-4">
                                    <h6 class="fw-bold mb-3">
                                        <i
                                            class="fas fa-calendar-check me-2 text-muted"
                                        ></i>
                                        Mis inscripciones
                                    </h6>

                                    <div class="table-responsive">
                                        <table
                                            class="table table-hover align-middle mb-0"
                                        >
                                            <thead class="table-light">
                                                <tr>
                                                    <th>Plan</th>
                                                    <th>Sucursal</th>
                                                    <th>Inicio</th>
                                                    <th>Fin</th>
                                                    <th>Días</th>
                                                    <th>Estado</th>
                                                </tr>
                                            </thead>

                                            <tbody>
                                                <tr
                                                    v-for="item in resultado
                                                        .data.inscripciones"
                                                    :key="item.id"
                                                >
                                                    <td class="fw-semibold">
                                                        {{
                                                            item.producto
                                                                ?.nombre || "-"
                                                        }}
                                                    </td>

                                                    <td>
                                                        {{
                                                            item.sucursal
                                                                ?.nombre || "-"
                                                        }}
                                                    </td>

                                                    <td>
                                                        {{
                                                            formatoFecha(
                                                                item.fecha_inicio,
                                                            )
                                                        }}
                                                    </td>

                                                    <td>
                                                        {{
                                                            item.fecha_fin
                                                                ? formatoFecha(
                                                                      item.fecha_fin,
                                                                  )
                                                                : "Indefinido"
                                                        }}
                                                    </td>

                                                    <td>
                                                        {{
                                                            item.dias_restantes ??
                                                            "-"
                                                        }}
                                                    </td>

                                                    <td>
                                                        <span
                                                            class="badge"
                                                            :class="
                                                                'bg-' +
                                                                estadoInscripcion(
                                                                    item.estado,
                                                                ).clase +
                                                                '-subtle text-' +
                                                                estadoInscripcion(
                                                                    item.estado,
                                                                ).clase
                                                            "
                                                        >
                                                            {{
                                                                estadoInscripcion(
                                                                    item.estado,
                                                                ).texto
                                                            }}
                                                        </span>
                                                    </td>
                                                </tr>

                                                <tr
                                                    v-if="
                                                        resultado.data
                                                            .inscripciones
                                                            .length === 0
                                                    "
                                                >
                                                    <td
                                                        colspan="6"
                                                        class="text-center text-muted py-4"
                                                    >
                                                        No existen inscripciones
                                                        registradas.
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </div>
                                </div>
                            </div>

                            <!-- VENTAS PENDIENTES -->
                            <div class="card border-0 shadow-sm mb-4">
                                <div class="card-body p-3 p-md-4">
                                    <h6 class="fw-bold mb-3">
                                        <i
                                            class="fas fa-file-invoice-dollar me-2 text-muted"
                                        ></i>
                                        Ventas pendientes
                                    </h6>

                                    <div class="table-responsive">
                                        <table
                                            class="table table-hover align-middle mb-0"
                                        >
                                            <thead class="table-light">
                                                <tr>
                                                    <th>Código</th>
                                                    <th>Fecha</th>
                                                    <th>Sucursal</th>
                                                    <th>Tipo</th>
                                                    <th>Total</th>
                                                    <th>Pagado</th>
                                                    <th>Saldo</th>
                                                </tr>
                                            </thead>

                                            <tbody>
                                                <tr
                                                    v-for="item in resultado
                                                        .data.ventas"
                                                    :key="item.id"
                                                >
                                                    <td class="fw-semibold">
                                                        {{ item.codigo_venta }}
                                                    </td>

                                                    <td>
                                                        {{
                                                            formatoFecha(
                                                                item.fecha,
                                                            )
                                                        }}
                                                    </td>

                                                    <td>
                                                        {{
                                                            item.sucursal
                                                                ?.nombre || "-"
                                                        }}
                                                    </td>

                                                    <td>
                                                        {{ item.tipo_venta }}
                                                    </td>

                                                    <td>
                                                        {{
                                                            formatoMoneda(
                                                                item.total,
                                                            )
                                                        }}
                                                    </td>

                                                    <td class="text-success">
                                                        {{
                                                            formatoMoneda(
                                                                item.cancelado,
                                                            )
                                                        }}
                                                    </td>

                                                    <td
                                                        class="fw-bold text-danger"
                                                    >
                                                        {{
                                                            formatoMoneda(
                                                                item.saldo,
                                                            )
                                                        }}
                                                    </td>
                                                </tr>

                                                <tr
                                                    v-if="
                                                        resultado.data.ventas
                                                            .length === 0
                                                    "
                                                >
                                                    <td
                                                        colspan="7"
                                                        class="text-center text-muted py-4"
                                                    >
                                                        <i
                                                            class="fas fa-check-circle text-success me-2"
                                                        ></i>
                                                        No tienes ventas
                                                        pendientes.
                                                    </td>
                                                </tr>
                                            </tbody>
                                        </table>
                                    </div>
                                </div>
                            </div>
                        </template>

                        <!-- NUEVA CONSULTA -->
                        <div class="text-center mb-4">
                            <button
                                class="btn btn-outline-secondary px-4"
                                @click="limpiarResultado"
                            >
                                <i class="fas fa-redo me-2"></i>
                                Nueva consulta
                            </button>
                        </div>
                    </template>

                    <!-- PIE -->
                    <div class="text-center text-muted small mt-4">
                        <i class="fas fa-lock me-1"></i>
                        Tu información es privada y está protegida.
                    </div>
                </div>
            </div>
        </div>
    </div>
</template>

<style scoped>
.consulta-page {
    min-height: 100vh;
    background: #f5f6f8;
}

.icon-header {
    font-size: 38px;
    color: #343a40;
}

.scanner-wrapper {
    position: relative;
    height: 230px;
    background: #17191c;
    border-radius: 10px;
    overflow: hidden;
}

#lector-qr {
    width: 100%;
    height: 100%;
}

#lector-qr :deep(video) {
    width: 100% !important;
    height: 230px !important;
    object-fit: cover;
}

.scanner-placeholder {
    position: absolute;
    inset: 0;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    color: white;
    gap: 12px;
    pointer-events: none;
}

.scanner-placeholder i {
    font-size: 55px;
    opacity: 0.8;
}

.info-item {
    padding: 12px 14px;
    background: #f8f9fa;
    border-radius: 8px;
    min-height: 65px;
    overflow-wrap: anywhere;
}

.info-item small {
    display: block;
    color: #6c757d;
    margin-bottom: 5px;
}

.info-item strong {
    font-size: 14px;
    font-weight: 600;
}

.summary-item {
    padding: 12px 5px;
}

.summary-item h3 {
    font-weight: 700;
    margin-bottom: 3px;
}

.summary-item small {
    color: #6c757d;
}

.table {
    font-size: 13px;
    white-space: nowrap;
}

.table th {
    font-weight: 600;
    color: #555;
}

@media (max-width: 576px) {
    .scanner-wrapper {
        height: 250px;
    }

    #lector-qr :deep(video) {
        height: 250px !important;
    }

    .summary-item h3 {
        font-size: 22px;
    }

    .info-item {
        min-height: 60px;
    }
}
</style>
