<script setup>
import { ref, watch } from "vue";
import { useForm } from "@inertiajs/vue3";
import axios from "axios";
import { ElForm } from "element-plus";
import "element-plus/es/components/form/style/css";
import { ElFormItem } from "element-plus";
import "element-plus/es/components/form-item/style/css";
import { ElInputNumber } from "element-plus";
import "element-plus/es/components/input-number/style/css";
import { ElIcon } from "element-plus";
import "element-plus/es/components/icon/style/css";
import { ElAlert } from "element-plus";
import "element-plus/es/components/alert/style/css";
import { ElButton } from "element-plus";
import "element-plus/es/components/button/style/css";
import { ElDialog } from "element-plus";
import "element-plus/es/components/dialog/style/css";
import { ElMessage } from "element-plus";
import { Loading } from "@element-plus/icons-vue";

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
            route("operacion_caja.arqueo", props.apertura.id),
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

const guardar = () => {
    if (!props.apertura) return;

    form.post(route("operacion_caja.cerrar", props.apertura.id), {
        preserveScroll: true,
        onSuccess: () => {
            cerrar();
            emit("success");
            form.reset();
        },
    });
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
