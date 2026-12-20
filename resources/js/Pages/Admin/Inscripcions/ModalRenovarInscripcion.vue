<script setup>
import { computed, watch } from "vue";
import { useForm } from "@inertiajs/vue3";

const props = defineProps({
    modelValue: Boolean,
    inscripcion: {
        type: Object,
        required: true,
    },
    planes: {
        type: Array,
        default: () => [],
    },
    metodosPago: {
        type: Array,
        default: () => [],
    },
});

const emit = defineEmits(["update:modelValue", "success"]);

const form = useForm({
    producto_id: "",
    precio: 0,
    fecha_inicio: "",
    declaracion_jurada: "",
    nit_ci: "",
    tipo_venta: "AL CONTADO",
    venta_metodos: [],
});

const fechaMinima = computed(() => {
    if (props.inscripcion?.fecha_fin) {
        const fecha = new Date(props.inscripcion.fecha_fin + "T00:00:00");
        fecha.setDate(fecha.getDate() + 1);
        return formatearFecha(fecha);
    }

    return formatearFecha(new Date());
});

const formatearFecha = (fecha) => {
    const anio = fecha.getFullYear();
    const mes = String(fecha.getMonth() + 1).padStart(2, "0");
    const dia = String(fecha.getDate()).padStart(2, "0");

    return `${anio}-${mes}-${dia}`;
};

const planSeleccionado = computed(() => {
    return props.planes.find((item) => item.id == form.producto_id);
});

const esContado = computed(() => {
    return form.tipo_venta === "AL CONTADO";
});

watch(
    () => props.modelValue,
    (visible) => {
        if (visible) {
            inicializarFormulario();
        }
    },
);

watch(
    () => form.producto_id,
    (id) => {
        const plan = props.planes.find((item) => item.id == id);

        if (plan) {
            form.precio = Number(plan.precio);
        }
    },
);

watch(
    () => form.tipo_venta,
    (tipo) => {
        if (tipo === "AL CONTADO") {
            form.venta_metodos = [];
        } else {
            form.venta_metodos = [];
        }
    },
);

const inicializarFormulario = () => {
    form.reset();

    form.producto_id = props.inscripcion.producto_id;
    form.precio = Number(props.inscripcion.producto?.precio ?? 0);

    form.fecha_inicio = fechaMinima.value;
    form.tipo_venta = "AL CONTADO";

    form.venta_metodos = [];
};

const agregarMetodoPago = () => {
    form.venta_metodos.push({
        metodo_pago_id: "",
        monto: Number(form.precio),
    });
};

const eliminarMetodoPago = (index) => {
    form.venta_metodos.splice(index, 1);
};

const totalPagado = computed(() => {
    return form.venta_metodos.reduce(
        (total, item) => total + Number(item.monto || 0),
        0,
    );
});

const diferenciaPago = computed(() => {
    return Number(form.precio) - totalPagado.value;
});

const cerrar = () => {
    emit("update:modelValue", false);
};

const guardar = () => {
    if (!form.producto_id) {
        return;
    }

    form.post(route("inscripcions.renovar", props.inscripcion.id), {
        preserveScroll: true,
        onSuccess: () => {
            emit("success");
            cerrar();
        },
    });
};
</script>

<template>
    <el-dialog
        :model-value="modelValue"
        title="Renovar inscripción"
        width="650px"
        destroy-on-close
        @close="cerrar"
    >
        <div class="mb-3">
            <div class="d-flex align-items-center gap-3">
                <div class="rounded-circle bg-primary-subtle p-3">
                    <i class="fas fa-sync-alt text-primary fs-4"></i>
                </div>

                <div>
                    <h5 class="mb-0">
                        {{
                            inscripcion.cliente?.full_name ??
                            inscripcion.cliente?.nombre
                        }}
                    </h5>

                    <small class="text-muted">
                        Renovación de inscripción #{{ inscripcion.id }}
                    </small>
                </div>
            </div>
        </div>

        <el-alert
            v-if="inscripcion.fecha_fin"
            type="info"
            :closable="false"
            show-icon
            class="mb-3"
        >
            La inscripción actual finaliza el
            <strong>{{ inscripcion.fecha_fin }}</strong
            >. La nueva inscripción debe comenzar después de esa fecha.
        </el-alert>

        <div class="row g-3">
            <div class="col-12">
                <label class="form-label fw-semibold"> Plan </label>

                <el-select
                    v-model="form.producto_id"
                    filterable
                    class="w-100"
                    placeholder="Seleccione un plan"
                >
                    <el-option
                        v-for="plan in planes"
                        :key="plan.id"
                        :label="`${plan.nombre} - ${plan.duracion_dias ?? 'Indefinido'} días`"
                        :value="plan.id"
                    />
                </el-select>

                <small v-if="form.errors.producto_id" class="text-danger">
                    {{ form.errors.producto_id }}
                </small>
            </div>

            <div class="col-md-6">
                <label class="form-label fw-semibold"> Precio acordado </label>

                <el-input-number
                    v-model="form.precio"
                    :min="0.01"
                    :precision="2"
                    :step="10"
                    class="w-100"
                    controls-position="right"
                />

                <small class="text-muted">
                    Este precio no modifica el precio del producto.
                </small>

                <small v-if="form.errors.precio" class="text-danger d-block">
                    {{ form.errors.precio }}
                </small>
            </div>

            <div class="col-md-6">
                <label class="form-label fw-semibold"> Fecha de inicio </label>

                <el-date-picker
                    v-model="form.fecha_inicio"
                    type="date"
                    value-format="YYYY-MM-DD"
                    format="DD/MM/YYYY"
                    :disabled-date="
                        (date) => formatearFecha(date) < fechaMinima
                    "
                    class="w-100"
                    placeholder="Seleccione fecha"
                />

                <small class="text-muted">
                    Fecha mínima: {{ fechaMinima }}
                </small>

                <small
                    v-if="form.errors.fecha_inicio"
                    class="text-danger d-block"
                >
                    {{ form.errors.fecha_inicio }}
                </small>
            </div>

            <div class="col-12">
                <label class="form-label fw-semibold">
                    Declaración jurada
                </label>

                <el-input
                    v-model="form.declaracion_jurada"
                    type="textarea"
                    :rows="2"
                    placeholder="Observaciones o declaración..."
                />
            </div>

            <div class="col-12">
                <el-divider content-position="left">
                    Información de pago
                </el-divider>

                <label class="form-label fw-semibold"> Tipo de venta </label>

                <el-radio-group v-model="form.tipo_venta">
                    <el-radio-button value="AL CONTADO">
                        Contado
                    </el-radio-button>

                    <el-radio-button value="CRÉDITO"> Crédito </el-radio-button>
                </el-radio-group>
            </div>

            <template v-if="esContado">
                <div class="col-12">
                    <div
                        class="d-flex justify-content-between align-items-center mb-2"
                    >
                        <label class="form-label fw-semibold mb-0">
                            Métodos de pago
                        </label>

                        <el-button
                            type="primary"
                            size="small"
                            @click="agregarMetodoPago"
                        >
                            <i class="fas fa-plus me-1"></i>
                            Agregar
                        </el-button>
                    </div>

                    <div
                        v-for="(metodo, index) in form.venta_metodos"
                        :key="index"
                        class="row g-2 mb-2"
                    >
                        <div class="col-7">
                            <el-select
                                v-model="metodo.metodo_pago_id"
                                class="w-100"
                                placeholder="Método de pago"
                            >
                                <el-option
                                    v-for="mp in metodosPago"
                                    :key="mp.id"
                                    :label="mp.nombre"
                                    :value="mp.id"
                                />
                            </el-select>
                        </div>

                        <div class="col-4">
                            <el-input-number
                                v-model="metodo.monto"
                                :min="0"
                                :precision="2"
                                class="w-100"
                            />
                        </div>

                        <div class="col-1">
                            <el-button
                                type="danger"
                                circle
                                plain
                                @click="eliminarMetodoPago(index)"
                            >
                                <i class="fas fa-trash"></i>
                            </el-button>
                        </div>
                    </div>

                    <el-alert
                        v-if="form.venta_metodos.length"
                        :type="
                            Math.abs(diferenciaPago) < 0.01
                                ? 'success'
                                : 'warning'
                        "
                        :closable="false"
                        class="mt-2"
                    >
                        Total: {{ Number(form.precio).toFixed(2) }} | Pagado:
                        {{ totalPagado.toFixed(2) }} | Diferencia:
                        {{ diferenciaPago.toFixed(2) }}
                    </el-alert>

                    <small v-if="form.errors.venta_metodos" class="text-danger">
                        {{ form.errors.venta_metodos }}
                    </small>
                </div>
            </template>

            <div class="col-12">
                <el-alert
                    v-if="planSeleccionado"
                    type="success"
                    :closable="false"
                >
                    <strong>{{ planSeleccionado.nombre }}</strong>
                    <div>
                        Duración:
                        {{
                            planSeleccionado.indefinido
                                ? "Por días de asistencia"
                                : `${planSeleccionado.duracion_dias} días`
                        }}
                    </div>
                </el-alert>
            </div>
        </div>

        <template #footer>
            <div class="d-flex justify-content-end gap-2">
                <el-button @click="cerrar"> Cancelar </el-button>

                <el-button
                    type="primary"
                    :loading="form.processing"
                    :disabled="
                        !form.producto_id ||
                        !form.fecha_inicio ||
                        !form.precio ||
                        (esContado &&
                            (!form.venta_metodos.length ||
                                Math.abs(diferenciaPago) >= 0.01))
                    "
                    @click="guardar"
                >
                    <i class="fas fa-sync-alt me-1"></i>
                    Confirmar renovación
                </el-button>
            </div>
        </template>
    </el-dialog>
</template>
