<script>
import Asistencia from "@/Layouts/Asistencia.vue";
export default {
    layout: Asistencia,
};
</script>
<script setup>
import { ref, onMounted, onBeforeUnmount } from "vue";
import axios from "axios";
import { Html5Qrcode } from "html5-qrcode";
import { ElMessage } from "element-plus";

const scanner = ref(null);

const cargando = ref(false);
const camaraActiva = ref(false);
const procesando = ref(false);

const resultado = ref(null);
const historial = ref([]);

const errorCamara = ref("");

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
        if (scanner.value && scanner.value.isScanning) {
            await scanner.value.stop();
        }

        camaraActiva.value = false;
    } catch (error) {
        console.error(error);
    }
};

const sonidoCorrecto = new Audio("/sounds/success.mp3");
const sonidoError = new Audio("/sounds/error.mp3");

sonidoCorrecto.volume = 0.35;
sonidoError.volume = 0.35;

const reproducirSonido = (tipo) => {
    const audio = tipo === "success" ? sonidoCorrecto : sonidoError;

    audio.pause();
    audio.currentTime = 0;

    audio.play().catch(() => {
        // El navegador puede bloquear el audio
        // hasta que exista una interacción del usuario.
    });
};

const validarQr = async (token) => {
    try {
        // Pausar temporalmente el lector
        if (scanner.value?.isScanning) {
            scanner.value.pause(true);
        }

        resultado.value = null;

        const response = await axios.post(route("asistencia.validar"), {
            token: token,
        });

        resultado.value = {
            tipo: "success",
            ...response.data,
        };

        ElMessage.success(response.data.message);

        reproducirSonido("success");
        // Actualizar historial
        await obtenerHistorial();
    } catch (error) {
        reproducirSonido("error");
        const data = error.response?.data;

        resultado.value = {
            tipo: "error",
            message: data?.message || "No fue posible validar el código QR.",
        };

        ElMessage.error(resultado.value.message);
    } finally {
        // Esperar antes de permitir otro escaneo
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

const obtenerHistorial = async () => {
    try {
        const response = await axios.get(route("asistencia.historial"));

        historial.value = response.data.data;
    } catch (error) {
        console.error("Error al obtener historial:", error);
    }
};

const limpiarResultado = () => {
    resultado.value = null;
};
const codigoManual = ref("");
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
    <div class="container-fluid py-4 asistencia-container">
        <!-- ENCABEZADO -->
        <div
            class="d-flex flex-wrap justify-content-between align-items-center mb-4 gap-3"
        >
            <div>
                <h3 class="fw-bold mb-1">
                    <i class="bi bi-qr-code-scan me-2"></i>
                    Control de Asistencia
                </h3>

                <p class="text-muted mb-0">
                    Escanea el código QR del cliente para validar su ingreso.
                </p>
            </div>

            <div>
                <span
                    class="badge rounded-pill bg-success-subtle text-success px-3 py-2"
                >
                    <i class="fa fa-circle me-1 small"></i>
                    Recepción
                </span>
            </div>
        </div>

        <div class="row g-4">
            <!-- LECTOR -->
            <div class="col-lg-5">
                <div class="card border-0 shadow-sm h-100">
                    <div class="card-header bg-white py-3">
                        <h5 class="mb-0 fw-bold">
                            <i class="bi bi-camera me-2"></i>
                            Lector QR
                        </h5>
                    </div>

                    <div class="card-body">
                        <div class="lector-contenedor">
                            <div id="lector-qr" class="lector-qr"></div>

                            <div
                                v-if="!camaraActiva"
                                class="lector-placeholder"
                            >
                                <i class="bi bi-qr-code-scan"></i>

                                <h6 class="mt-3">Cámara desactivada</h6>

                                <p class="text-muted small mb-0">
                                    Activa la cámara para comenzar.
                                </p>
                            </div>
                        </div>

                        <div v-if="errorCamara" class="alert alert-danger mt-3">
                            {{ errorCamara }}
                        </div>

                        <div class="d-flex gap-2 mt-4">
                            <el-button
                                type="primary"
                                size="large"
                                class="flex-grow-1"
                                :disabled="camaraActiva"
                                @click="iniciarCamara"
                            >
                                <i class="bi bi-camera me-2"></i>
                                Activar cámara
                            </el-button>

                            <el-button
                                type="danger"
                                size="large"
                                :disabled="!camaraActiva"
                                @click="detenerCamara"
                            >
                                <i class="bi bi-stop-circle me-1"></i>
                                Detener
                            </el-button>
                        </div>
                        <div class="text-center mt-3">
                            <span
                                v-if="camaraActiva"
                                class="text-success small"
                            >
                                <i class="bi bi-camera-video-fill me-1"></i>
                                Cámara activa. Esperando código QR...
                            </span>

                            <span v-else class="text-muted small">
                                Presiona activar cámara para comenzar.
                            </span>
                        </div>

                        <!-- INGRESO MANUAL -->
                        <div class="manual-container mt-4">
                            <div class="text-center mb-3">
                                <span class="fw-bold">
                                    ¿No puedes escanear el código?
                                </span>

                                <p class="text-muted small mb-0">
                                    Introduce manualmente el código de la
                                    tarjeta.
                                </p>
                            </div>

                            <div class="input-group">
                                <input
                                    v-model="codigoManual"
                                    type="text"
                                    class="form-control form-control-lg"
                                    placeholder="Ejemplo: 125-12345678"
                                    autocomplete="off"
                                    :disabled="procesando"
                                    @keyup.enter="validarManual"
                                />

                                <button
                                    class="btn btn-primary px-4"
                                    type="button"
                                    :disabled="
                                        procesando || !codigoManual.trim()
                                    "
                                    @click="validarManual"
                                >
                                    <i class="bi bi-search me-1"></i>
                                    Validar
                                </button>
                            </div>

                            <div class="text-center mt-2">
                                <small class="text-muted">
                                    Presiona ENTER para validar el código.
                                </small>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- RESULTADO -->
            <div class="col-lg-7">
                <div class="card border-0 shadow-sm h-100">
                    <div
                        class="card-header bg-white py-3 d-flex justify-content-between align-items-center"
                    >
                        <h5 class="mb-0 fw-bold">
                            <i class="bi bi-person-vcard me-2"></i>
                            Información del cliente
                        </h5>

                        <el-button
                            v-if="resultado"
                            size="small"
                            @click="limpiarResultado"
                        >
                            <template #icon
                                ><i class="fa fa-times"></i
                            ></template>
                            Limpiar
                        </el-button>
                    </div>

                    <div class="card-body">
                        <!-- SIN RESULTADO -->
                        <div v-if="!resultado" class="resultado-vacio">
                            <i class="bi bi-person-bounding-box"></i>

                            <h5 class="mt-3">Esperando cliente</h5>

                            <p class="text-muted mb-0">
                                La información aparecerá después de escanear un
                                código QR.
                            </p>
                        </div>

                        <!-- RESULTADO -->
                        <div v-else>
                            <!-- ACCESO CORRECTO -->
                            <div
                                v-if="resultado.success"
                                class="resultado-cabecera bg-success-subtle text-success"
                            >
                                <i class="bi bi-check-circle-fill"></i>

                                <div>
                                    <h5 class="fw-bold mb-1">
                                        ACCESO PERMITIDO
                                    </h5>

                                    <span>
                                        {{ resultado.message }}
                                    </span>
                                </div>
                            </div>

                            <!-- ACCESO RECHAZADO -->
                            <div
                                v-else
                                class="resultado-cabecera bg-danger-subtle text-danger"
                            >
                                <i class="bi bi-x-circle-fill"></i>

                                <div>
                                    <h5 class="fw-bold mb-1">
                                        ACCESO DENEGADO
                                    </h5>

                                    <span>
                                        {{ resultado.message }}
                                    </span>
                                </div>
                            </div>

                            <!-- DATOS DEL CLIENTE -->
                            <template v-if="resultado.success">
                                <div class="mt-4">
                                    <h4 class="fw-bold mb-1">
                                        {{ resultado.data.cliente.nombre }}
                                    </h4>

                                    <p class="text-muted mb-3">
                                        {{
                                            resultado.data.cliente.correo ||
                                            "Sin correo registrado"
                                        }}
                                    </p>

                                    <hr />

                                    <h6 class="fw-bold mb-3">
                                        Información de inscripción
                                    </h6>

                                    <div class="row g-3">
                                        <div class="col-sm-6">
                                            <div class="dato-box">
                                                <small>Plan contratado</small>

                                                <strong>
                                                    {{
                                                        resultado.data.producto
                                                            .nombre
                                                    }}
                                                </strong>
                                            </div>
                                        </div>

                                        <div class="col-sm-6">
                                            <div class="dato-box">
                                                <small>Horario</small>

                                                <strong>
                                                    {{
                                                        resultado.data.producto
                                                            .horario
                                                    }}
                                                </strong>
                                            </div>
                                        </div>

                                        <div
                                            v-if="
                                                resultado.data.producto
                                                    .indefinido == 1
                                            "
                                            class="col-sm-6"
                                        >
                                            <div class="dato-box">
                                                <small>Días disponibles</small>

                                                <strong
                                                    class="text-primary fs-4"
                                                >
                                                    {{
                                                        resultado.data
                                                            .inscripcion
                                                            .dias_restantes
                                                    }}
                                                </strong>
                                            </div>
                                        </div>

                                        <div v-else class="col-sm-6">
                                            <div class="dato-box">
                                                <small
                                                    >Fecha de vencimiento</small
                                                >

                                                <strong>
                                                    {{
                                                        resultado.data
                                                            .inscripcion
                                                            .fecha_fin
                                                    }}
                                                </strong>
                                            </div>
                                        </div>

                                        <div class="col-sm-6">
                                            <div class="dato-box">
                                                <small
                                                    >Fecha de asistencia</small
                                                >

                                                <strong>
                                                    {{
                                                        resultado.data
                                                            .asistencia.fecha
                                                    }}
                                                </strong>
                                            </div>
                                        </div>

                                        <div class="col-sm-6">
                                            <div class="dato-box">
                                                <small>Hora de ingreso</small>

                                                <strong>
                                                    {{
                                                        resultado.data
                                                            .asistencia.hora
                                                    }}
                                                </strong>
                                            </div>
                                        </div>
                                    </div>

                                    <div class="alert alert-success mt-4 mb-0">
                                        <i
                                            class="bi bi-check-circle-fill me-2"
                                        ></i>

                                        Asistencia registrada correctamente.
                                    </div>
                                </div>
                            </template>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- HISTORIAL -->
        <div class="card border-0 shadow-sm mt-4">
            <div
                class="card-header bg-white py-3 d-flex justify-content-between align-items-center"
            >
                <h5 class="mb-0 fw-bold">
                    <i class="bi bi-clock-history me-2"></i>
                    Últimas asistencias
                </h5>

                <el-button
                    size="small"
                    :loading="cargando"
                    @click="obtenerHistorial"
                >
                    <i class="fa fa-sync me-1"></i>
                    Actualizar
                </el-button>
            </div>

            <div class="card-body p-0">
                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0">
                        <thead class="table-light">
                            <tr>
                                <th class="ps-4">Cliente</th>
                                <th>Plan</th>
                                <th>Sucursal</th>
                                <th>Fecha</th>
                                <th>Hora</th>
                            </tr>
                        </thead>

                        <tbody>
                            <tr v-for="item in historial" :key="item.id">
                                <td class="ps-4 fw-semibold">
                                    {{ item.cliente }}
                                </td>

                                <td>
                                    {{ item.producto || "-" }}
                                </td>

                                <td>
                                    {{ item.sucursal || "-" }}
                                </td>

                                <td>
                                    {{ item.fecha }}
                                </td>

                                <td>
                                    <el-tag type="success">
                                        {{ item.hora }}
                                    </el-tag>
                                </td>
                            </tr>

                            <tr v-if="historial.length === 0">
                                <td colspan="5" class="text-center py-5">
                                    <i class="bi bi-inbox fs-2 text-muted"></i>

                                    <p class="text-muted mb-0 mt-2">
                                        No existen asistencias registradas.
                                    </p>
                                </td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</template>

<style scoped>
.asistencia-container {
    min-height: 100vh;
    background-color: #f5f7fa;
}

.lector-contenedor {
    position: relative;
    width: 100%;
    min-height: 340px;
    overflow: hidden;
    border-radius: 12px;
    background: #101820;
}

.lector-qr {
    width: 100%;
    min-height: 340px;
}

.lector-qr :deep(video) {
    object-fit: cover;
    border-radius: 12px;
}

.lector-qr :deep(img) {
    max-width: 100%;
}

.lector-placeholder {
    position: absolute;
    inset: 0;
    display: flex;
    flex-direction: column;
    justify-content: center;
    align-items: center;
    color: white;
    text-align: center;
    pointer-events: none;
    z-index: 2;
}

.lector-placeholder i {
    font-size: 65px;
    opacity: 0.8;
}

.resultado-vacio {
    min-height: 340px;
    display: flex;
    flex-direction: column;
    justify-content: center;
    align-items: center;
    text-align: center;
}

.resultado-vacio > i {
    font-size: 75px;
    color: #adb5bd;
}

.resultado-cabecera {
    padding: 20px;
    border-radius: 12px;
    display: flex;
    align-items: center;
    gap: 15px;
}

.resultado-cabecera > i {
    font-size: 38px;
}

.dato-box {
    background: #f8f9fa;
    padding: 15px;
    border-radius: 10px;
    height: 100%;
}

.dato-box small {
    display: block;
    color: #6c757d;
    margin-bottom: 7px;
}

.dato-box strong {
    display: block;
}

:deep(.el-button) {
    font-weight: 600;
}

@media (max-width: 576px) {
    .lector-contenedor,
    .lector-qr {
        min-height: 280px;
    }

    .resultado-vacio {
        min-height: 250px;
    }
}

.manual-container {
    background: #f8f9fa;
    border: 1px dashed #ced4da;
    border-radius: 12px;
    padding: 18px;
}

.manual-container .form-control {
    border-radius: 8px 0 0 8px;
}

.manual-container .btn {
    border-radius: 0 8px 8px 0;
}
</style>
