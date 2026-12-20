<script setup>
// TOAST
import { toast } from "vue3-toastify";
import "vue3-toastify/dist/index.css";
import { watch, ref, computed, onMounted, nextTick } from "vue";
const props = defineProps({
    form: {
        type: Object,
    },
});

const listMetodosPago = ref([]);

const cargarMetodosPago = async () => {
    try {
        const res = await axios.get(route("metodo_pagos.listado"));
        listMetodosPago.value = res.data.metodo_pagos;
    } catch (e) {
        console.error(e);
    }
};

// Total de todos los métodos de pago
const montoTotal = computed(() => {
    return form.movimiento_metodos.reduce(
        (total, item) => total + (Number(item.monto) || 0),
        0,
    );
});

// Agregar método de pago
const agregarMetodoPago = () => {
    form.movimiento_metodos.push({
        metodo_pago_id: "",
        monto: 0,
    });
};

// Eliminar método de pago
const eliminarMetodoPago = (index) => {
    form.movimiento_metodos.splice(index, 1);
};

// Evitar seleccionar dos veces el mismo método
const metodosDisponibles = (index) => {
    const seleccionados = form.movimiento_metodos
        .filter((item, i) => i !== index)
        .map((item) => Number(item.metodo_pago_id));

    return listMetodosPago.value.filter(
        (metodo) => !seleccionados.includes(Number(metodo.id)),
    );
};

const enviando = ref(false);
const form = props.form;

const textBtn = computed(() => {
    if (enviando.value) {
        return `<i class="fa fa-spin fa-spinner"></i> Enviando...`;
    }
    if (form.id == 0) {
        return `<i class="fa fa-save"></i> Registrar Movimiento`;
    }
    return `<i class="fa fa-edit"></i> Actualizar Movimiento`;
});

const enviarFormulario = () => {
    enviando.value = true;
    let url =
        form.id == 0
            ? route("movimiento_cajas.store")
            : route("movimiento_cajas.update", form.id);

    form.post(url, {
        preserveScroll: true,
        forceFormData: true,
        onSuccess: (response) => {
            console.log("correcto");
            const success =
                response.props.flash.success ?? "Proceso realizado con éxito";
            Swal.fire({
                icon: "success",
                title: "Correcto",
                html: `<strong>${success}</strong>`,
                confirmButtonText: `Aceptar`,
                customClass: {
                    confirmButton: "btn-alert-success",
                },
            });

            emits("envio-formulario");
        },
        onError: (err, code) => {
            console.log(code ?? "");
            if (Object.keys(form.errors).length > 0) {
                const errores = Object.values(form.errors)
                    .map((error) => `<li>${error}</li>`)
                    .join("");

                Swal.fire({
                    icon: "error",
                    title: "Errores de validación",
                    html: `
                <p>Existen errores en el formulario:</p>
                <ul style="text-align:left;">
                    ${errores}
                </ul>
            `,
                    confirmButtonText: "Aceptar",
                    customClass: {
                        confirmButton: "btn-error",
                    },
                });
            } else {
                Swal.fire({
                    icon: "error",
                    title: "Error",
                    text: "Ocurrió un error inesperado, contacte con el administrador.",
                    confirmButtonText: "Aceptar",
                    customClass: {
                        confirmButton: "btn-error",
                    },
                });
            }
        },
        onFinish: () => {
            enviando.value = false;
        },
    });
};

const emits = defineEmits(["envio-formulario"]);

const listSucursals = ref([]);
const listTipoPagos = ref([]);
const listTipoVentas = ref([]);
const sucursal_id = ref("");

const cargarSucursals = async () => {
    try {
        const res = await axios.get(route("sucursals.listado"), {
            params: {
                activo: 1,
            },
        });
        listSucursals.value = res.data.sucursals;
    } catch (e) {
        console.log(e);
    } finally {
    }
};

const cargarTipoPagos = async () => {
    try {
        const res = await axios.get(route("tipo_pagos.listado"));
        listTipoPagos.value = res.data.tipo_pagos;
    } catch (e) {
        console.log(e);
    } finally {
    }
};

const cargarListas = () => {
    cargarMetodosPago();
    cargarSucursals();
};

onMounted(() => {
    cargarListas();
});
</script>

<template>
    <form @submit.prevent="enviarFormulario()">
        <div class="row">
            <div class="col-12">
                <div class="card">
                    <div class="card-body">
                        <div class="row">
                            <div class="col-md-4">
                                <label class="required"
                                    >Seleccionar Sucursal</label
                                >
                                <el-select
                                    v-model="form.sucursal_id"
                                    placeholder="Seleccionar Sucursal"
                                    no-data-text="Sin datos"
                                    no-match-text="Sin resultados"
                                    filterable
                                >
                                    <el-option
                                        v-for="sucursal in listSucursals"
                                        :key="sucursal.id"
                                        :label="`${sucursal.nombre}`"
                                        :value="sucursal.id"
                                    ></el-option>
                                </el-select>
                                <ul
                                    v-if="form.errors?.sucursal_id"
                                    class="d-block text-danger list-unstyled"
                                >
                                    <li class="parsley-required">
                                        {{ form.errors?.sucursal_id }}
                                    </li>
                                </ul>
                            </div>

                            <div class="col-12">
                                <div
                                    class="d-flex justify-content-between align-items-center mb-2"
                                >
                                    <label class="required">
                                        Métodos de pago
                                    </label>

                                    <button
                                        type="button"
                                        class="btn btn-sm btn-success"
                                        @click="agregarMetodoPago"
                                    >
                                        <i class="fa fa-plus"></i>
                                        Agregar método
                                    </button>
                                </div>

                                <div
                                    v-for="(
                                        item, index
                                    ) in form.movimiento_metodos"
                                    :key="index"
                                    class="row align-items-end mb-2"
                                >
                                    <div class="col-md-5">
                                        <label>Método de pago</label>

                                        <el-select
                                            v-model="item.metodo_pago_id"
                                            placeholder="Seleccionar método"
                                            filterable
                                            class="w-100"
                                        >
                                            <el-option
                                                v-for="metodo in metodosDisponibles(
                                                    index,
                                                )"
                                                :key="metodo.id"
                                                :label="metodo.nombre"
                                                :value="metodo.id"
                                            />
                                        </el-select>

                                        <small
                                            v-if="
                                                form.errors[
                                                    `movimiento_metodos.${index}.metodo_pago_id`
                                                ]
                                            "
                                            class="text-danger"
                                        >
                                            {{
                                                form.errors[
                                                    `movimiento_metodos.${index}.metodo_pago_id`
                                                ]
                                            }}
                                        </small>
                                    </div>

                                    <div class="col-md-5">
                                        <label>Monto (Bs.)</label>

                                        <input
                                            type="number"
                                            min="0"
                                            step="0.01"
                                            v-model="item.monto"
                                            class="form-control"
                                            placeholder="Ingrese el monto"
                                        />

                                        <small
                                            v-if="
                                                form.errors[
                                                    `movimiento_metodos.${index}.monto`
                                                ]
                                            "
                                            class="text-danger"
                                        >
                                            {{
                                                form.errors[
                                                    `movimiento_metodos.${index}.monto`
                                                ]
                                            }}
                                        </small>
                                    </div>

                                    <div class="col-md-2">
                                        <button
                                            type="button"
                                            class="btn btn-danger"
                                            @click="eliminarMetodoPago(index)"
                                            :disabled="
                                                form.movimiento_metodos
                                                    .length === 1
                                            "
                                        >
                                            <i class="fa fa-trash"></i>
                                        </button>
                                    </div>
                                </div>

                                <div class="text-end mt-3">
                                    <h5>
                                        Total del movimiento:
                                        <strong class="text-success">
                                            Bs. {{ montoTotal.toFixed(2) }}
                                        </strong>
                                    </h5>
                                </div>

                                <small
                                    v-if="form.errors?.movimiento_metodos"
                                    class="text-danger"
                                >
                                    {{ form.errors.movimiento_metodos }}
                                </small>
                            </div>

                            <div class="col-md-4">
                                <label class="required"
                                    >Seleccionar Ingreso/Egreso</label
                                >
                                <br />
                                <el-switch
                                    size="large"
                                    active-text="INGRESO"
                                    inactive-text="EGRESO"
                                    v-model="form.tipo_movimiento"
                                    :active-value="'INGRESO'"
                                    :inactive-value="'EGRESO'"
                                    style="
                                        --el-switch-on-color: #13ce66;
                                        --el-switch-off-color: #ff4949;
                                    "
                                />
                                <ul
                                    v-if="form.errors?.tipo_movimiento"
                                    class="d-block text-danger list-unstyled"
                                >
                                    <li class="parsley-required">
                                        {{ form.errors?.tipo_movimiento }}
                                    </li>
                                </ul>
                            </div>
                            <!-- <div class="col-md-4">
                                <label class="required">Tipo de Pago</label>
                                <el-radio-group
                                    v-model="form.tipo_pago"
                                    size="large"
                                    fill="#409eff"
                                >
                                    <el-radio-button
                                        v-for="item in listTipoPagos"
                                        :value="item.value"
                                        ><i :class="item.icon"></i>
                                        {{ item.label }}</el-radio-button
                                    >
                                </el-radio-group>
                                <ul
                                    v-if="form.errors?.tipo_pago"
                                    class="d-block text-danger list-unstyled"
                                >
                                    <li class="parsley-required">
                                        {{ form.errors?.tipo_pago }}
                                    </li>
                                </ul>
                            </div> -->
                            <div class="col-md-4">
                                <label class="required">Descripción</label>
                                <el-input
                                    type="textarea"
                                    v-model="form.descripcion"
                                    placeholder="Descripción"
                                    autosize
                                >
                                </el-input>
                                <ul
                                    v-if="form.errors?.descripcion"
                                    class="d-block text-danger list-unstyled"
                                >
                                    <li class="parsley-required">
                                        {{ form.errors?.descripcion }}
                                    </li>
                                </ul>
                            </div>
                            <div class="col-md-4">
                                <label class="required">Fecha</label>
                                <input
                                    type="date"
                                    v-model="form.fecha"
                                    class="form-control"
                                    placeholder="Fecha"
                                />
                                <ul
                                    v-if="form.errors?.fecha"
                                    class="d-block text-danger list-unstyled"
                                >
                                    <li class="parsley-required">
                                        {{ form.errors?.fecha }}
                                    </li>
                                </ul>
                            </div>
                            <div class="col-md-4">
                                <label class="required">Hora</label>
                                <input
                                    type="time"
                                    v-model="form.hora"
                                    step="1"
                                    class="form-control"
                                    placeholder="Hora"
                                />
                                <ul
                                    v-if="form.errors?.hora"
                                    class="d-block text-danger list-unstyled"
                                >
                                    <li class="parsley-required">
                                        {{ form.errors?.hora }}
                                    </li>
                                </ul>
                            </div>
                        </div>
                        <div class="row mt-2">
                            <div class="col-12">
                                <button
                                    class="btn btn-primary"
                                    v-html="textBtn"
                                    :disabled="enviando"
                                ></button>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </form>
</template>
