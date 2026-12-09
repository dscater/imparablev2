<script setup>
import { watch, ref, computed } from "vue";
import { useForm } from "@inertiajs/vue3";
import axios from "axios";

const props = defineProps({
    visible: Boolean,
    caja: {
        type: Object,
        default: null,
    },
});

const emit = defineEmits(["update:visible", "success"]);

const form = useForm({
    caja_id: "",
    monto_apertura: 0,
    observacion_apertura: "",
});

const ultimoCierre = ref(null);
const obtenerUltimoCierre = async (cajaId) => {
    try {
        const { data } = await axios.get(
            route("operacion_cajas.ultimo_cierre", cajaId),
        );

        ultimoCierre.value = data.ultimo_cierre;

        form.monto_apertura = Number(data.monto_sugerido ?? 0);
    } catch (error) {
        console.error(error);
        ultimoCierre.value = null;
        form.monto_apertura = 0;
    }
};

const fechaCierre = computed(() => {
    if (!ultimoCierre.value) return "No disponible";

    const fecha = ultimoCierre.value?.fecha;
    const hora = ultimoCierre.value?.hora;

    const [year, month, day] = fecha.split("-");

    const horaFormato = hora ? hora.substring(0, 5) : "";

    return horaFormato
        ? `${day}/${month}/${year} ${horaFormato}`
        : `${day}/${month}/${year}`;
});

watch(
    () => props.visible,
    async (visible) => {
        if (visible && props.caja) {
            form.reset();
            form.clearErrors();

            form.caja_id = props.caja.id;

            await obtenerUltimoCierre(props.caja.id);
        }
    },
);

const cerrar = () => {
    emit("update:visible", false);
};

const guardar = () => {
    form.post(route("operacion_cajas.abrir"), {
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
        title="Apertura de caja"
        width="500px"
        destroy-on-close
        @close="cerrar"
    >
        <div v-if="caja">
            <div class="alert alert-info">
                <i class="fa fa-cash-register me-2"></i>
                Estás por abrir:
                <strong>{{ caja.nombre }}</strong>
            </div>

            <div v-if="ultimoCierre" class="alert alert-light border mb-3">
                <div class="d-flex align-items-center justify-content-between">
                    <div>
                        <div class="fw-bold">
                            <i class="fa fa-history me-1"></i>
                            Último cierre registrado
                        </div>

                        <small class="text-muted"> {{ fechaCierre }} </small>
                    </div>

                    <div class="text-end">
                        <small class="text-muted d-block">
                            Efectivo restante
                        </small>

                        <strong class="text-success fs-5">
                            Bs. {{ Number(ultimoCierre.monto_real).toFixed(2) }}
                        </strong>
                    </div>
                </div>
            </div>

            <div v-else class="alert alert-warning mb-3">
                <i class="fa fa-info-circle me-1"></i>
                Esta caja todavía no tiene cierres anteriores.
            </div>

            <el-form label-position="top">
                <el-form-item
                    label="Monto inicial de efectivo (Bs.)"
                    :error="form.errors.monto_apertura"
                >
                    <el-input-number
                        v-model="form.monto_apertura"
                        :min="0"
                        :precision="2"
                        :step="10"
                        controls-position="right"
                        class="w-100"
                    />
                </el-form-item>

                <el-form-item
                    label="Observación"
                    :error="form.errors.observacion_apertura"
                >
                    <el-input
                        v-model="form.observacion_apertura"
                        type="textarea"
                        :rows="3"
                        maxlength="500"
                        show-word-limit
                        placeholder="Observación opcional"
                    />
                </el-form-item>
            </el-form>
        </div>

        <template #footer>
            <el-button @click="cerrar"> Cancelar </el-button>

            <el-button
                type="success"
                :loading="form.processing"
                @click="guardar"
            >
                Confirmar apertura
            </el-button>
        </template>
    </el-dialog>
</template>
