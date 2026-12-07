<script setup>
import { ref, watch } from "vue";
import axios from "axios";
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

const emit = defineEmits(["update:visible"]);

const cargando = ref(false);
const resumen = ref(null);
const error = ref("");

const formato = (valor) => {
    return Number(valor ?? 0).toLocaleString("es-BO", {
        minimumFractionDigits: 2,
        maximumFractionDigits: 2,
    });
};

const consultar = async () => {
    if (!props.apertura) return;

    cargando.value = true;
    error.value = "";
    resumen.value = null;

    try {
        const response = await axios.get(
            route("operacion_caja.arqueo", props.apertura.id),
        );

        resumen.value = response.data.resumen;
    } catch (e) {
        error.value =
            e.response?.data?.message ?? "No fue posible consultar el arqueo.";
    } finally {
        cargando.value = false;
    }
};

watch(
    () => props.visible,
    (visible) => {
        if (visible) consultar();
        else resumen.value = null;
    },
);

const cerrar = () => {
    emit("update:visible", false);
};
</script>

<template>
    <el-dialog
        :model-value="visible"
        title="Arqueo de caja"
        width="750px"
        @close="cerrar"
    >
        <div v-if="apertura" class="mb-3">
            <div class="d-flex justify-content-between flex-wrap gap-2">
                <div>
                    <div class="text-muted small">Caja</div>
                    <strong>{{ apertura.caja?.nombre }}</strong>
                </div>

                <div>
                    <div class="text-muted small">Monto de apertura</div>
                    <strong>
                        Bs. {{ formato(apertura.monto_apertura) }}
                    </strong>
                </div>
            </div>
        </div>

        <div v-if="cargando" class="text-center py-5">
            <el-icon class="is-loading" size="30">
                <Loading />
            </el-icon>
            <div class="text-muted mt-2">Calculando arqueo...</div>
        </div>

        <el-alert
            v-else-if="error"
            type="error"
            :title="error"
            :closable="false"
        />

        <template v-else-if="resumen">
            <div class="table-responsive">
                <table class="table table-bordered table-sm align-middle">
                    <thead class="table-light">
                        <tr>
                            <th>Método de pago</th>
                            <th class="text-end">Ingresos</th>
                            <th class="text-end">Egresos</th>
                            <th class="text-end">Neto</th>
                        </tr>
                    </thead>

                    <tbody>
                        <tr
                            v-for="metodo in resumen.metodos"
                            :key="metodo.metodo_pago_id"
                        >
                            <td>{{ metodo.nombre }}</td>
                            <td class="text-end">
                                Bs. {{ formato(metodo.ingresos) }}
                            </td>
                            <td class="text-end">
                                Bs. {{ formato(metodo.egresos) }}
                            </td>
                            <td class="text-end fw-semibold">
                                Bs.
                                {{
                                    formato(
                                        Number(metodo.ingresos) -
                                            Number(metodo.egresos),
                                    )
                                }}
                            </td>
                        </tr>
                    </tbody>
                </table>
            </div>

            <div class="row g-3 mt-2">
                <div class="col-md-6">
                    <div class="card bg-light">
                        <div class="card-body">
                            <small class="text-muted">
                                Total de ingresos
                            </small>
                            <h5 class="text-success mb-0">
                                Bs. {{ formato(resumen.total_ingresos) }}
                            </h5>
                        </div>
                    </div>
                </div>

                <div class="col-md-6">
                    <div class="card bg-light">
                        <div class="card-body">
                            <small class="text-muted"> Total de egresos </small>
                            <h5 class="text-danger mb-0">
                                Bs. {{ formato(resumen.total_egresos) }}
                            </h5>
                        </div>
                    </div>
                </div>

                <div class="col-12">
                    <div class="card border-success">
                        <div class="card-body">
                            <small class="text-muted">
                                Efectivo esperado en caja
                            </small>
                            <h3 class="text-success mb-0">
                                Bs. {{ formato(resumen.saldo_efectivo) }}
                            </h3>
                            <small class="text-muted">
                                Considera únicamente métodos que afectan al
                                efectivo.
                            </small>
                        </div>
                    </div>
                </div>
            </div>
        </template>

        <template #footer>
            <el-button :disabled="cargando" @click="consultar">
                Actualizar arqueo
            </el-button>

            <el-button @click="cerrar"> Cerrar </el-button>
        </template>
    </el-dialog>
</template>
