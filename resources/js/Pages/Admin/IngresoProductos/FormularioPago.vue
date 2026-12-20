<script setup>
import MiModal from "@/Components/MiModal.vue";
import { useForm, usePage } from "@inertiajs/vue3";
import { useAxios } from "@/composables/axios/useAxios";
import { watch, ref, computed, onMounted, nextTick } from "vue";
const { axiosDelete } = useAxios();
// TOAST
import { toast } from "vue3-toastify";
import "vue3-toastify/dist/index.css";
const props = defineProps({
    muestra_formulario: {
        type: Boolean,
        default: false,
    },
    form: {
        type: Object,
    },
    metodo_pagos: {
        type: Array,
        default: () => [],
    },
});
const { props: props_page } = usePage();

const muestra_form = ref(props.muestra_formulario);
const enviando = ref(false);
const form = props.form;

const tituloDialog = computed(() => {
    return `<i class="fa fa-list"></i> Registro de Pagos por Compra`;
});

const textBtn = computed(() => {
    if (enviando.value) {
        return `<i class="fa fa-spin fa-spinner"></i> Enviando...`;
    }

    if (formPago.id != 0) {
        return `<i class="fa fa-edit"></i> Modificar Pago`;
    }

    return `<i class="fa fa-save"></i> Registrar Pago`;
});

const enviarFormulario = async () => {
    enviando.value = true;

    const url =
        formPago.id == 0
            ? route("ingreso_productos.registrar_pago", form.id)
            : route("ingreso_productos.actualizar_pago", formPago.id);

    try {
        const datos = formPago.data();

        datos.venta_metodos = metodosSeleccionados.value.map((item) => ({
            metodo_pago_id: item.metodo_pago_id,
            monto: Number(item.monto),
        }));

        datos.monto = totalPago.value;

        const response = await axios.post(url, datos);
        // Respuesta correcta del controlador
        if (response.data.sw) {
            Swal.fire({
                icon: "success",
                title: "Correcto",
                html: `<strong>${
                    response.data.message ?? "Proceso realizado con éxito"
                }</strong>`,
                confirmButtonText: "Aceptar",
                customClass: {
                    confirmButton: "btn-alert-success",
                },
            });

            await actualizarListaPagos();

            form.saldo = response.data.ingreso_producto.saldo;
            form.saldo = parseFloat(form.saldo).toFixed(2);

            if (response.data.url_blank) {
                window.open(response.data.url_blank, "_blank");
            }

            emits("envio-formulario");
            cancelarRegistro();
        }
    } catch (error) {
        console.log(error);

        /**
         * Errores de validación Laravel
         * Ejemplo:
         * {
         *   message: "...",
         *   errors: {
         *      monto: ["El campo monto es obligatorio"]
         *   }
         * }
         */
        if (error.response?.status === 422) {
            const errors = error.response.data.errors ?? {};

            const errores = Object.values(errors)
                .flat()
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
            const mensaje =
                error.response?.data?.message ??
                "Ocurrió un error inesperado, contacte con el administrador.";

            Swal.fire({
                icon: "error",
                title: "Error",
                text: mensaje,
                confirmButtonText: "Aceptar",
                customClass: {
                    confirmButton: "btn-error",
                },
            });
        }
    } finally {
        // Equivalente a onFinish de Inertia
        enviando.value = false;
    }
};

const emits = defineEmits(["cerrar-formulario", "envio-formulario"]);

watch(muestra_form, (newVal) => {
    if (!newVal) {
        emits("cerrar-formulario");
    }
});

const cerrarFormulario = () => {
    muestra_form.value = false;
    document.getElementsByTagName("body")[0].classList.remove("modal-open");
};

const actualizarListaPagos = () => {
    axios
        .get(route("ingreso_pagos.listaByIngreso", form.id))
        .then((response) => {
            form.ingreso_pagos = response.data.ingreso_pagos;
        });
};

const listSucursals = ref([]);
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

const initialState = {
    id: 0,
    sucursal_id: "",
    sucursal_id: "",
    ingreso_producto_id: "",
    proveedor_id: "",
    venta_metodos: [],
    monto: 0,
    fecha: "",
    hora: "",
    user_id: "",
    _method: "POST",
};
const mostrarFormulario = ref(false);

const nuevoPago = () => {
    cancelarRegistro();
    toggleFormulario(true);
};

const toggleFormulario = (sw = true) => {
    mostrarFormulario.value = sw;

    if (sw) {
        formPago.ingreso_producto_id = form.id;
        formPago.proveedor_id = form.proveedor_id;
        formPago.sucursal_id = form.sucursal_id;
        formPago.sucursal_id = form.sucursal_id;

        if (props_page.auth.user.tipo != "ADMINISTRACIÓN") {
            formPago.sucursal_id = "";
        }

        if (formPago.id == 0) {
            inicializarMetodosPago();
        }
    }
};
const cancelarRegistro = () => {
    formPago.clearErrors();
    formPago.reset();
    formPago.defaults({ ...initialState });
    toggleFormulario(false);
};

const formPago = useForm({ ...initialState });

const setIngresoPago = (item = null) => {
    formPago.clearErrors();
    formPago.reset();

    Object.assign(formPago, item);

    inicializarMetodosPago(item?.ingreso_pago_metodos ?? []);

    formPago._method = "PUT";
};
const editarPago = (item) => {
    setIngresoPago(item);
    toggleFormulario(true);
};

const eliminarPago = (item) => {
    Swal.fire({
        // icon: "question",
        title: "¿Quierés eliminar este registro?",
        html: `<strong>${item.fecha_hora_t}</strong><br/><b>Monto: </b>${item.monto}<br/>`,
        showCancelButton: true,
        confirmButtonText: "Si, eliminar",
        cancelButtonText: "No, cancelar",
        denyButtonText: `No, cancelar`,
        customClass: {
            confirmButton: "btn-danger",
        },
    }).then(async (result) => {
        /* Read more about isConfirmed, isDenied below */
        if (result.isConfirmed) {
            let respuesta = await axiosDelete(
                route("ingreso_productos.eliminar_pago", item.id),
            );
            if (respuesta && respuesta.sw) {
                await actualizarListaPagos();
                form.saldo = respuesta.ingreso_producto.saldo;
                form.saldo = parseFloat(form.saldo).toFixed(2);
                emits("envio-formulario");
            }
        }
    });
};

const totalCancelado = computed(() => {
    return form.ingreso_pagos.reduce((acc, item) => {
        return acc + Number(item.monto || 0);
    }, 0);
});
onMounted(() => {
    cargarSucursals();
    formPago.sucursal_id = form.sucursal_id;
    formPago.sucursal_id = form.sucursal_id;
});

const inicializarMetodosPago = (detalles = []) => {
    formPago.venta_metodos = props.metodo_pagos.map((metodo) => {
        const existente = detalles.find(
            (item) => item.metodo_pago_id == metodo.id,
        );

        return {
            metodo_pago_id: metodo.id,
            nombre: metodo.nombre,
            icon: metodo.icon,
            monto: existente ? Number(existente.monto) : "",
        };
    });
};

const totalPago = computed(() => {
    return formPago.venta_metodos.reduce((total, item) => {
        return total + (Number(item.monto) || 0);
    }, 0);
});

const metodosSeleccionados = computed(() => {
    return formPago.venta_metodos.filter((item) => Number(item.monto) > 0);
});
</script>

<template>
    <MiModal
        :open_modal="muestra_form"
        @close="cerrarFormulario"
        :size="'modal-xl'"
        :header-class="'bg-principal'"
        :footer-class="'justify-content-end'"
    >
        <template #header>
            <h4 class="modal-title text-white" v-html="tituloDialog"></h4>
            <button
                type="button"
                class="btn-close btn-close-white"
                @click.prevent="cerrarFormulario()"
            ></button>
        </template>

        <template #body>
            <div class="row">
                <div class="col-12">
                    <span class="float-end text-sm"
                        ><i class="fa fa-calendar-alt"></i>
                        {{ form.fecha_registro_t }}</span
                    >
                </div>
                <div class="col-12">
                    <span class="float-end text-sm"
                        ><i class="fa fa-truck"></i>
                        {{ form.proveedor.nombre }}</span
                    >
                    <h4 class="text-primary fw-bold fs-5">
                        <i class="fa fa-barcode"></i>
                        {{ form.codigo }}
                    </h4>
                    <h4 class="float-end fw-bold fs-5 text-danger">
                        Saldo Bs.: {{ form.saldo }}
                    </h4>
                    <h4 class="float-end fw-bold fs-5 text-bgDarkGrayP me-3">
                        Adelanto Bs.: {{ form.total_cancelado }}
                    </h4>
                    <h4 class="fw-bold fs-5 text-success">
                        Total Bs.: {{ form.total }}
                    </h4>
                </div>
                <div class="col-12">
                    <h5 class="fs-5 w-100 text-center">Pagos realizados</h5>
                    <div class="row">
                        <div class="col-12">
                            <button
                                class="btn btn-sm btn-primary fs-7"
                                @click="nuevoPago"
                                v-if="!mostrarFormulario"
                            >
                                <i class="fa fa-plus"></i> Nuevo Pago
                            </button>
                            <button
                                class="btn btn-sm btn-light border fs-7"
                                @click="cancelarRegistro"
                                v-if="mostrarFormulario"
                            >
                                <i class="fa fa-times"></i> Cancelar
                            </button>
                        </div>
                        <div class="col-12 my-1" v-if="mostrarFormulario">
                            <form @submit.prevent="enviarFormulario()">
                                <div class="row">
                                    <div class="col-12">
                                        <h5 class="fs-7">
                                            {{
                                                formPago.id == 0
                                                    ? "Nuevo"
                                                    : "Editar"
                                            }}
                                            Pago
                                        </h5>
                                    </div>
                                </div>
                                <div class="row">
                                    <div class="col-md-4">
                                        <label>Sucursal</label>
                                        <div class="input-group">
                                            <span class="input-group-text">
                                                <i class="fa fa-building"></i>
                                            </span>
                                            <div
                                                class="form-control border-0 p-0"
                                            >
                                                <el-select
                                                    v-model="
                                                        formPago.sucursal_id
                                                    "
                                                    class="el-select-input-group-right"
                                                    no-data-text="Sin datos"
                                                    no-match-text="Sin resultados"
                                                    placeholder="Seleccionar Sucursal"
                                                    filterable
                                                >
                                                    <el-option
                                                        v-for="item in listSucursals"
                                                        :key="item.id"
                                                        :value="item.id"
                                                        :label="`${item.nombre} `"
                                                    ></el-option>
                                                </el-select>
                                            </div>
                                        </div>
                                        <ul
                                            v-if="formPago.errors?.sucursal_id"
                                            class="d-block text-danger list-unstyled"
                                        >
                                            <li class="parsley-required">
                                                {{
                                                    formPago.errors?.sucursal_id
                                                }}
                                            </li>
                                        </ul>
                                    </div>
                                    <div class="col-12 mt-2">
                                        <div class="card border shadow-none">
                                            <div
                                                class="card-header bg-light py-2"
                                            >
                                                <h6 class="mb-0">
                                                    <i
                                                        class="fa fa-wallet me-1"
                                                    ></i>
                                                    Métodos de pago
                                                </h6>
                                            </div>

                                            <div class="card-body">
                                                <div class="row">
                                                    <div
                                                        v-for="item in formPago.venta_metodos"
                                                        :key="
                                                            item.metodo_pago_id
                                                        "
                                                        class="col-md-4 col-sm-6 mb-3"
                                                    >
                                                        <div
                                                            class="border rounded p-3 h-100"
                                                        >
                                                            <label
                                                                class="fw-bold mb-2"
                                                            >
                                                                <i
                                                                    :class="
                                                                        item.icon
                                                                    "
                                                                    class="me-1"
                                                                ></i>
                                                                {{
                                                                    item.nombre
                                                                }}
                                                            </label>

                                                            <div
                                                                class="input-group"
                                                            >
                                                                <span
                                                                    class="input-group-text"
                                                                >
                                                                    Bs.
                                                                </span>

                                                                <input
                                                                    type="number"
                                                                    class="form-control text-end"
                                                                    v-model.number="
                                                                        item.monto
                                                                    "
                                                                    min="0"
                                                                    step="0.01"
                                                                    placeholder="0.00"
                                                                />
                                                            </div>
                                                        </div>
                                                    </div>
                                                </div>

                                                <div class="border-top pt-3">
                                                    <div
                                                        class="row align-items-center"
                                                    >
                                                        <div class="col-md-6">
                                                            <span
                                                                class="text-muted"
                                                            >
                                                                Métodos
                                                                utilizados:
                                                            </span>

                                                            <strong>
                                                                {{
                                                                    metodosSeleccionados.length
                                                                }}
                                                            </strong>
                                                        </div>

                                                        <div
                                                            class="col-md-6 text-end"
                                                        >
                                                            <span
                                                                class="text-muted"
                                                            >
                                                                Total del pago:
                                                            </span>

                                                            <h4
                                                                class="text-danger fw-bold mb-0"
                                                            >
                                                                Bs.
                                                                {{
                                                                    totalPago.toFixed(
                                                                        2,
                                                                    )
                                                                }}
                                                            </h4>
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                    <div
                                        class="col-md-2 d-flex align-items-end"
                                    >
                                        <button
                                            :disabled="enviando"
                                            @click="enviarFormulario"
                                            class="btn btn-success w-100"
                                            v-html="textBtn"
                                        ></button>
                                    </div>
                                </div>
                            </form>
                        </div>
                    </div>
                    <table class="table table-bordered">
                        <thead>
                            <tr>
                                <th class="bg-principal text-white">Fecha</th>
                                <th class="bg-principal text-white">
                                    Sucursal - Sucursal
                                </th>
                                <th class="bg-principal text-white">Monto</th>
                                <th class="bg-principal text-white">
                                    Responsable
                                </th>
                                <th class="bg-principal text-white">Acción</th>
                            </tr>
                        </thead>
                        <tbody>
                            <template v-if="form.ingreso_pagos.length > 0">
                                <tr
                                    class="fs-7"
                                    v-for="(item, index) in form.ingreso_pagos"
                                    :key="item.id"
                                >
                                    <td>{{ item.fecha_hora_t }}</td>
                                    <td class="">
                                        {{ item.sucursal?.nombre }} -
                                        {{ item.sucursal?.nombre }}
                                    </td>
                                    <td>{{ Number(item.monto).toFixed(2) }}</td>
                                    <td class="text-center">
                                        {{ item.user?.nombre }}
                                        {{ item.user?.paterno }}
                                        {{ item.user?.materno }}
                                    </td>
                                    <td>
                                        <button
                                            type="button"
                                            class="btn btn-warning btn-sm fs-7"
                                            @click.prevent="editarPago(item)"
                                        >
                                            <i class="fa fa-edit"></i>
                                        </button>
                                        <button
                                            type="button"
                                            class="btn btn-danger btn-sm fs-7"
                                            @click.prevent="eliminarPago(item)"
                                        >
                                            <i class="fa fa-trash"></i>
                                        </button>
                                    </td>
                                </tr>
                                <tr>
                                    <td
                                        class="bg-principal fw-bold"
                                        colspan="2"
                                    >
                                        TOTAL
                                    </td>
                                    <td class="bg-principal fw-bold">
                                        {{ totalCancelado.toFixed(2) }}
                                    </td>
                                    <td
                                        class="bg-principal fw-bold"
                                        colspan="3"
                                    ></td>
                                </tr>
                            </template>
                            <template v-else>
                                <tr>
                                    <td
                                        colspan="5"
                                        class="text-center text-muted fs-6"
                                    >
                                        SIN REGISTROS
                                    </td>
                                </tr>
                            </template>
                        </tbody>
                    </table>
                </div>
            </div>
        </template>
        <template #footer>
            <button
                type="button"
                class="btn btn-default"
                @click.prevent="cerrarFormulario()"
            >
                Cerrar
            </button>
        </template>
    </MiModal>
</template>
