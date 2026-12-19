<script setup>
import Content from "@/Components/Content.vue";
import { Head, Link, useForm } from "@inertiajs/vue3";
import { computed, onMounted, onUnmounted } from "vue";
import { useDate } from "@/composables/useDate";

const props = defineProps({
    traspaso: {
        type: Object,
        required: true,
    },
});

const form = useForm({
    fecha_recepcion: useDate().getFechaActual(),
    hora_recepcion: useDate().getHoraActual(),

    detalles: props.traspaso.traspaso_detalles.map((item) => ({
        traspaso_detalle_id: item.id,
        cantidad_recibida: Number(item.cantidad),
        observacion: item.observacion ?? "",
    })),
});

const totalEnviado = computed(() =>
    props.traspaso.traspaso_detalles.reduce(
        (total, item) => total + Number(item.cantidad),
        0,
    ),
);

const totalRecibido = computed(() =>
    form.detalles.reduce(
        (total, item) => total + (Number(item.cantidad_recibida) || 0),
        0,
    ),
);

const diferenciaTotal = computed(
    () => totalEnviado.value - totalRecibido.value,
);

const diferencia = (index) => {
    const enviado = Number(props.traspaso.traspaso_detalles[index].cantidad);

    const recibido = Number(form.detalles[index].cantidad_recibida) || 0;

    return enviado - recibido;
};

const recepcionar = () => {
    form.post(route("traspasos.recepcionar", props.traspaso.id), {
        preserveScroll: true,
    });
};

onMounted(() => {
    document.body.classList.add("sidebar-mini", "sidebar-collapse");
});

onUnmounted(() => {
    document.body.classList.remove("sidebar-mini", "sidebar-collapse");
});
</script>

<template>
    <Head title="Recepción de Traspaso" />

    <Content>
        <template #header>
            <div class="row">
                <div class="col-sm-6">
                    <h3 class="m-0">
                        <i class="fa fa-boxes"></i>
                        Recepción de Traspaso
                    </h3>
                </div>

                <div class="col-sm-6">
                    <ol class="breadcrumb float-sm-end">
                        <li class="breadcrumb-item">
                            <Link :href="route('inicio')">Inicio</Link>
                        </li>
                        <li class="breadcrumb-item">
                            <Link :href="route('traspasos.index')">
                                Traspasos
                            </Link>
                        </li>
                        <li class="breadcrumb-item active">Recepción</li>
                    </ol>
                </div>
            </div>
        </template>

        <!-- Información del traspaso -->
        <div class="card card-primary card-outline">
            <div class="card-header">
                <h3 class="card-title">
                    <i class="fa fa-info-circle"></i>
                    Información del traspaso
                </h3>
            </div>

            <div class="card-body">
                <div class="row">
                    <div class="col-md-3">
                        <strong>Código:</strong>
                        <p>{{ traspaso.codigo }}</p>
                    </div>

                    <div class="col-md-3">
                        <strong>Fecha:</strong>
                        <p>{{ traspaso.fecha_registro_t }}</p>
                    </div>

                    <div class="col-md-3">
                        <strong>Sucursal origen:</strong>
                        <p>{{ traspaso.sucursal_origen?.nombre }}</p>
                    </div>

                    <div class="col-md-3">
                        <strong>Sucursal destino:</strong>
                        <p>{{ traspaso.sucursal_destino?.nombre }}</p>
                    </div>

                    <div class="col-md-6">
                        <strong>Registrado por:</strong>
                        <p>{{ traspaso.user?.full_name }}</p>
                    </div>

                    <div class="col-md-6">
                        <strong>Descripción:</strong>
                        <p>{{ traspaso.descripcion || "Sin descripción" }}</p>
                    </div>
                </div>
            </div>
        </div>

        <!-- Detalles -->
        <div class="card">
            <div class="card-header">
                <h3 class="card-title">
                    <i class="fa fa-clipboard-check"></i>
                    Verificación de productos recibidos
                </h3>
            </div>

            <div class="card-body">
                <div class="alert alert-info">
                    <i class="fa fa-info-circle"></i>
                    Verifique las cantidades físicas recibidas e indique
                    cualquier diferencia encontrada.
                </div>

                <div class="row mt-3">
                    <div class="col-md-3">
                        <label
                            >Fecha de recepción
                            <span class="text-danger">*</span></label
                        >

                        <input
                            type="date"
                            class="form-control"
                            v-model="form.fecha_recepcion"
                            :class="{
                                'is-invalid': form.errors.fecha_recepcion,
                            }"
                        />

                        <div class="invalid-feedback">
                            {{ form.errors.fecha_recepcion }}
                        </div>
                    </div>

                    <div class="col-md-3">
                        <label
                            >Hora de recepción
                            <span class="text-danger">*</span></label
                        >

                        <input
                            type="time"
                            class="form-control"
                            v-model="form.hora_recepcion"
                            :class="{
                                'is-invalid': form.errors.hora_recepcion,
                            }"
                        />

                        <div class="invalid-feedback">
                            {{ form.errors.hora_recepcion }}
                        </div>
                    </div>
                </div>

                <div class="table-responsive">
                    <table class="table table-bordered table-striped">
                        <thead>
                            <tr>
                                <th width="50">N°</th>
                                <th>Producto</th>
                                <th width="130" class="text-center">
                                    Cant. enviada
                                </th>
                                <th width="160" class="text-center">
                                    Cant. recibida
                                </th>
                                <th width="130" class="text-center">
                                    Diferencia
                                </th>
                                <th width="250">Observación</th>
                            </tr>
                        </thead>

                        <tbody>
                            <tr
                                v-for="(
                                    item, index
                                ) in traspaso.traspaso_detalles"
                                :key="item.id"
                            >
                                <td>{{ index + 1 }}</td>

                                <td>
                                    <strong>
                                        {{ item.producto?.nombre }}
                                    </strong>
                                    <br />
                                    <small class="text-muted">
                                        Código: {{ item.producto?.codigo }}
                                    </small>
                                </td>

                                <td class="text-center">
                                    {{ item.cantidad }}
                                </td>

                                <td>
                                    <input
                                        type="number"
                                        class="form-control text-center"
                                        v-model.number="
                                            form.detalles[index]
                                                .cantidad_recibida
                                        "
                                        min="0"
                                        :max="Number(item.cantidad)"
                                        step="any"
                                        :class="{
                                            'is-invalid':
                                                form.errors[
                                                    `detalles.${index}.cantidad_recibida`
                                                ],
                                        }"
                                    />

                                    <small
                                        v-if="
                                            form.errors[
                                                `detalles.${index}.cantidad_recibida`
                                            ]
                                        "
                                        class="text-danger"
                                    >
                                        {{
                                            form.errors[
                                                `detalles.${index}.cantidad_recibida`
                                            ]
                                        }}
                                    </small>
                                </td>

                                <td class="text-center">
                                    <span
                                        class="badge"
                                        :class="
                                            diferencia(index) > 0
                                                ? 'bg-warning'
                                                : 'bg-success'
                                        "
                                    >
                                        {{ diferencia(index) }}
                                    </span>
                                </td>

                                <td>
                                    <input
                                        type="text"
                                        class="form-control"
                                        v-model="
                                            form.detalles[index].observacion
                                        "
                                        placeholder="Observación..."
                                        maxlength="255"
                                    />
                                </td>
                            </tr>

                            <tr v-if="!traspaso.traspaso_detalles.length">
                                <td colspan="6" class="text-center">
                                    No existen productos en este traspaso.
                                </td>
                            </tr>
                        </tbody>

                        <tfoot>
                            <tr>
                                <th colspan="2" class="text-right">TOTALES:</th>
                                <th class="text-center">
                                    {{ totalEnviado }}
                                </th>
                                <th class="text-center">
                                    {{ totalRecibido }}
                                </th>
                                <th class="text-center">
                                    {{ diferenciaTotal }}
                                </th>
                                <th></th>
                            </tr>
                        </tfoot>
                    </table>
                </div>

                <div v-if="form.errors.error" class="alert alert-danger mt-3">
                    {{ form.errors.error }}
                </div>
            </div>

            <div class="card-footer d-flex justify-content-between">
                <Link
                    :href="route('traspasos.index')"
                    class="btn btn-secondary"
                >
                    <i class="fa fa-arrow-left"></i>
                    Volver
                </Link>

                <button
                    type="button"
                    class="btn btn-primary"
                    @click="recepcionar"
                    :disabled="
                        form.processing || !traspaso.traspaso_detalles.length
                    "
                >
                    <i class="fa fa-check"></i>
                    {{
                        form.processing
                            ? "Procesando..."
                            : "Confirmar recepción"
                    }}
                </button>
            </div>
        </div>
    </Content>
</template>
