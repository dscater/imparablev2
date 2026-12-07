<script setup>
import { watch } from "vue";
import { useForm } from "@inertiajs/vue3";
import { ElInputNumber } from "element-plus";
import "element-plus/es/components/input-number/style/css";
import { ElButton } from "element-plus";
import "element-plus/es/components/button/style/css";
import { ElForm } from "element-plus";
import "element-plus/es/components/form/style/css";
import { ElFormItem } from "element-plus";
import "element-plus/es/components/form-item/style/css";
import { ElDialog } from "element-plus";
import "element-plus/es/components/dialog/style/css";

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

watch(
    () => props.visible,
    (visible) => {
        if (visible && props.caja) {
            form.reset();
            form.clearErrors();
            form.caja_id = props.caja.id;
        }
    },
);

const cerrar = () => {
    emit("update:visible", false);
};

const guardar = () => {
    form.post(route("operacion_caja.abrir"), {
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
                <i class="bi bi-cash-register me-2"></i>
                Estás por abrir:
                <strong>{{ caja.nombre }}</strong>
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
