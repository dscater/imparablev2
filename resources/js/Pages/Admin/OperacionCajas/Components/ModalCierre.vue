<script setup>
import { ref, watch, getCurrentInstance } from "vue";
import { useForm } from "@inertiajs/vue3";
import axios from "axios";

const { proxy } = getCurrentInstance();
const props = defineProps({
    visible: Boolean,
    apertura: {
        type: Object,
        default: null,
    },
});

const emit = defineEmits(["update:visible", "success"]);

const cargandoArqueo = ref(false);
const resumen = ref(null);
const formatoReporte = ref("pdf");

const form = useForm({
    monto_real: 0,
    observacion_cierre: "",
});

const formato = (valor) => {
    return Number(valor ?? 0).toLocaleString("es-BO", {
        minimumFractionDigits: 2,
        maximumFractionDigits: 2,
    });
};

const cargarArqueo = async () => {
    if (!props.apertura) return;

    cargandoArqueo.value = true;

    try {
        const response = await axios.get(
            route("operacion_cajas.arqueo", props.apertura.id),
        );

        resumen.value = response.data.resumen;
    } catch (e) {
        ElMessage.error(
            e.response?.data?.message ??
                "No fue posible consultar el efectivo esperado.",
        );
    } finally {
        cargandoArqueo.value = false;
    }
};

watch(
    () => props.visible,
    (visible) => {
        if (visible) {
            form.reset();
            form.clearErrors();
            resumen.value = null;
            cargarArqueo();
        }
    },
);

const cerrar = () => {
    emit("update:visible", false);
};

const guardar = async () => {
    if (!props.apertura || !resumen.value) return;

    const montoReal = Number(form.monto_real ?? 0);
    const efectivoEsperado = Number(resumen.value.saldo_efectivo ?? 0);

    const diferencia = montoReal - efectivoEsperado;

    const mensaje = `
        <div style="text-align: left;">
            <div style="margin-bottom: 12px;">
                <span style="color: #909399;">Caja:</span>
                <strong>${props.apertura.caja?.nombre ?? ""}</strong>
            </div>

            <div style="display:flex; justify-content:space-between; margin-bottom:8px;">
                <span>Efectivo esperado:</span>
                <strong>Bs. ${formato(efectivoEsperado)}</strong>
            </div>

            <div style="display:flex; justify-content:space-between; margin-bottom:8px;">
                <span>Efectivo contado:</span>
                <strong>Bs. ${formato(montoReal)}</strong>
            </div>

            <hr />

            <div style="display:flex; justify-content:space-between; margin-bottom:12px;">
                <strong>Diferencia:</strong>
                <strong style="color:${diferencia < 0 ? "#F56C6C" : diferencia > 0 ? "#67C23A" : "#606266"};">
                    Bs. ${formato(diferencia)}
                </strong>
            </div>

            ${
                montoReal === 0
                    ? `<div style="background:#fef0f0; padding:10px; border-radius:5px; color:#F56C6C;">
                        <strong>Atención:</strong> Estás intentando cerrar la caja con Bs. 0,00. Verifica el monto.
                    </div>`
                    : ""
            }
        </div>
    `;

    try {
        await proxy.$confirm(mensaje, "¿Confirmar cierre de caja?", {
            confirmButtonText: "Sí, cerrar caja",
            cancelButtonText: "Revisar nuevamente",
            type: "warning",
            dangerouslyUseHTMLString: true,
            distinguishCancelAndClose: true,
            confirmButtonClass: "el-button--danger",
        });

        const formato = formatoReporte.value;
        const aperturaId = props.apertura.id;

        form.post(route("operacion_cajas.cerrar", aperturaId), {
            preserveScroll: true,

            onSuccess: async () => {
                cerrar();
                emit("success");

                form.reset();

                await descargarReporte(aperturaId, formato);
            },
        });
    } catch (error) {
        // El usuario canceló la confirmación.
    }
};

const descargarReporte = async (aperturaId, formato) => {
    try {
        const response = await axios.get(
            route("operacion_cajas.reporte", aperturaId),
            {
                params: { formato },
                responseType: "blob",
            },
        );

        const tipo =
            formato === "pdf"
                ? "application/pdf"
                : "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";

        const blob = new Blob([response.data], { type: tipo });
        const url = window.URL.createObjectURL(blob);

        if (formato === "pdf") {
            // Abrir PDF en una nueva pestaña
            const nuevaPestana = window.open(url, "_blank");

            if (!nuevaPestana) {
                proxy.$message.warning(
                    "El navegador bloqueó la nueva pestaña. Permite las ventanas emergentes para este sitio.",
                );
            }

            // Liberar la URL después de un tiempo
            setTimeout(() => window.URL.revokeObjectURL(url), 60000);
        } else {
            // Descargar Excel
            const link = document.createElement("a");
            link.href = url;
            link.download = `cierre_caja_${aperturaId}.xlsx`;

            document.body.appendChild(link);
            link.click();
            link.remove();

            window.URL.revokeObjectURL(url);
        }
    } catch (error) {
        proxy.$message.error(
            "El cierre se realizó, pero no fue posible generar el reporte.",
        );
    }
};
</script>

<template>
    <el-dialog
        :model-value="visible"
        title="Cierre de caja"
        width="550px"
        @close="cerrar"
    >
        <div v-if="apertura">
            <div class="alert alert-warning">
                <strong>{{ apertura.caja?.nombre }}</strong>
                <div class="small">Estás por cerrar esta sesión de caja.</div>
            </div>

            <div class="card bg-light mb-3">
                <div class="card-body">
                    <div class="d-flex justify-content-between mb-2">
                        <span class="text-muted"> Monto de apertura </span>

                        <strong>
                            Bs. {{ formato(apertura.monto_apertura) }}
                        </strong>
                    </div>

                    <div
                        class="d-flex justify-content-between align-items-center"
                    >
                        <span class="text-muted"> Efectivo esperado </span>

                        <strong v-if="!cargandoArqueo && resumen">
                            Bs. {{ formato(resumen.saldo_efectivo) }}
                        </strong>

                        <el-icon v-else class="is-loading">
                            <Loading />
                        </el-icon>
                    </div>
                </div>
            </div>

            <el-form label-position="top">
                <el-form-item
                    label="Efectivo real contado (Bs.)"
                    :error="form.errors.monto_real"
                >
                    <el-input-number
                        v-model="form.monto_real"
                        :min="0"
                        :precision="2"
                        :step="10"
                        controls-position="right"
                        class="w-100"
                    />
                </el-form-item>

                <el-form-item
                    label="Observación del cierre"
                    :error="form.errors.observacion_cierre"
                >
                    <el-input
                        v-model="form.observacion_cierre"
                        type="textarea"
                        :rows="3"
                        maxlength="500"
                        show-word-limit
                        placeholder="Observaciones o explicación de diferencias"
                    />
                </el-form-item>
            </el-form>

            <el-alert
                v-if="resumen"
                type="info"
                :closable="false"
                title="La diferencia se calculará al confirmar el cierre."
            />

            <div class="mt-3">
                <label class="form-label fw-bold">
                    Formato del reporte de cierre
                </label>

                <el-radio-group v-model="formatoReporte" class="w-100">
                    <el-radio-button value="pdf">
                        <i class="fa fa-file-pdf me-2"></i>
                        PDF
                    </el-radio-button>

                    <el-radio-button value="excel">
                        <i class="fa fa-file-excel me-2"></i>
                        Excel
                    </el-radio-button>
                </el-radio-group>

                <small class="text-muted d-block mt-2">
                    El reporte se generará después de confirmar el cierre.
                </small>
            </div>
        </div>

        <template #footer>
            <el-button @click="cerrar"> Cancelar </el-button>

            <el-button
                type="danger"
                :loading="form.processing"
                :disabled="cargandoArqueo || !resumen"
                @click="guardar"
            >
                Confirmar cierre
            </el-button>
        </template>
    </el-dialog>
</template>
