<script setup>
import { useForm, usePage } from "@inertiajs/vue3";
import { watch, ref, computed, onMounted, nextTick } from "vue";
// TOAST
import { toast } from "vue3-toastify";
import "vue3-toastify/dist/index.css";
const props = defineProps({
    form: {
        type: Object,
    },
});

const enviando = ref(false);
const form = props.form;
const textBtn = computed(() => {
    if (enviando.value) {
        return `<i class="fa fa-spin fa-spinner"></i> Enviando...`;
    }
    // editar
    // return `<i class="fa fa-edit"></i> Actualizar verificación`;

    return `<i class="fa fa-save"></i> Registrar verificación`;
});

const enviarFormulario = () => {
    enviando.value = true;
    let url = route("ingreso_productos.verificar", form.id);

    form.post(url, {
        preserveScroll: true,
        forceFormData: true,
        onSuccess: (response) => {
            console.log("correcto");
            const success =
                response.props.flash.success ?? "Proceso realizado con éxito";
            const url_blank = response.props.url_blank ?? null;
            Swal.fire({
                icon: "success",
                title: "Correcto",
                html: `<strong>${success}</strong>`,
                confirmButtonText: `Aceptar`,
                customClass: {
                    confirmButton: "btn-alert-success",
                },
            });

            if (url_blank) {
                window.open(url_blank, "_blank");
            }

            document
                .getElementsByTagName("body")[0]
                .classList.remove("modal-open");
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
            console.log("error: " + err.error);
        },
        onFinish: () => {
            enviando.value = false;
        },
    });
};

const emits = defineEmits(["envio-formulario"]);

const agregarSucursal = (detalle) => {
    if (!detalle.ingreso_recepcions) {
        detalle.ingreso_recepcions = [];
    }

    detalle.ingreso_recepcions.push({
        id: 0,
        ingreso_producto_id: form.id,
        ingreso_detalle_id: detalle.id,
        sucursal_id: "",
        producto_id: detalle.producto_id,

        cantidad: 0,
        cantidad_fisica: 0,
        cantidad_salida: 0,
        disponible: 0,

        costo: detalle.costo ?? 0,
        subtotal: 0,
        fecha_vencimiento: detalle.fecha_vencimiento ?? "",

        tipo: "RECEPCION",
    });
};

const calcularSubtotalRecepcion = (recepcion) => {
    recepcion.subtotal = (
        Number(recepcion.cantidad || 0) * Number(recepcion.costo || 0)
    ).toFixed(2);

    recepcion.cantidad_fisica = Number(recepcion.cantidad || 0);
    recepcion.disponible = Number(recepcion.cantidad || 0);
    recepcion.cantidad_salida = 0;
};

const totalesDetalles = computed(() => {
    return form.ingreso_detalles_pendientes.map((detalle) => {
        const solicitado = Number(detalle.cantidad) || 0;

        const verificado = (detalle.ingreso_recepcions || []).reduce(
            (total, recepcion) => {
                return total + (Number(recepcion.cantidad) || 0);
            },
            0,
        );

        return {
            solicitado,
            verificado,
            faltantes: Math.max(0, solicitado - verificado),
            subtotal: (detalle.ingreso_recepcions || [])
                .reduce((total, recepcion) => {
                    return total + (Number(recepcion.subtotal) || 0);
                }, 0)
                .toFixed(2),
        };
    });
});

const getTotalVerificado = (detalle) => {
    return (detalle.ingreso_recepcions ?? []).reduce(
        (total, recepcion) => total + Number(recepcion.cantidad || 0),
        0,
    );
};

const getResumenVerificacion = (detalle) => {
    const solicitado = Number(detalle.cantidad || 0);
    const recibido = getTotalVerificado(detalle);

    return {
        solicitado,
        recibido,
        faltantes: Math.max(0, solicitado - recibido),
        excedente: Math.max(0, recibido - solicitado),
    };
};

const quitarSucursal = (detalle, index_recepcion) => {
    if (detalle.ingreso_recepcions[index_recepcion].id != 0) {
        form.eliminados_recepcions.push(
            detalle.ingreso_recepcions[index_recepcion].id,
        );
    }
    detalle.ingreso_recepcions.splice(index_recepcion, 1);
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
onMounted(() => {
    cargarSucursals();
});
</script>

<template>
    <form @submit.prevent="enviarFormulario()">
        <div class="row">
            <div class="col-12">
                <div class="card shadow-sm border-0">
                    <div class="card-body bg-success-subtle pb-1 rounded">
                        <div class="row">
                            <div class="col-12">
                                <h4
                                    class="text-center text-success fs-6 fw-bold"
                                >
                                    RECEPCIÓN DE PRODUCTOS
                                </h4>
                            </div>
                            <div class="col-12">
                                <span class="float-end text-sm fw-bold"
                                    ><i class="fa fa-calendar-alt"></i>
                                    {{ form.fecha_hora_t }}</span
                                >
                                <h4 class="text-primary fw-bold fs-5">
                                    <i class="fa fa-barcode"></i>
                                    {{ form.codigo }}
                                </h4>
                            </div>
                            <div class="col-12">
                                <span class="float-end text-sm fw-bold"
                                    ><i class="fa fa-truck"></i>
                                    {{ form.proveedor?.nombre }}</span
                                >
                                <h4 class="fw-bold fs-5">
                                    <span class="txtActivo"
                                        >Total Bs. {{ form.total }}</span
                                    >
                                    <span class="vr ms-1 h-100 bg1"></span>
                                    <span class="txtInactivo">
                                        Saldo Bs.
                                        {{ form.saldo }}
                                    </span>
                                </h4>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
            <div class="col-12">
                <div
                    class="card mt-2"
                    v-for="(
                        detalle, index_detalle
                    ) in form.ingreso_detalles_pendientes"
                >
                    <div class="card-header bg2 pt-1">
                        <div class="row g-1 align-items-center">
                            <div class="col-6">
                                <div class="row">
                                    <div class="col-12">
                                        <h4
                                            class="fs-6 fw-bold text-white d-flex h-100 align-items-center"
                                        >
                                            <i class="fa fa-box me-1 fa-2x"></i>
                                            {{ detalle.producto.nombre }} <br />
                                            {{ detalle.producto.codigo }}
                                        </h4>
                                    </div>
                                </div>
                            </div>
                            <div class="col-6">
                                <div
                                    class="row g-2 text-white justify-content-end"
                                >
                                    <div
                                        class="col-6"
                                        v-if="detalle.fecha_vencimiento"
                                    >
                                        <label
                                            ><i class="fa fa-calendar-day"></i>
                                            Fecha de Vencimiento</label
                                        >
                                        <input
                                            type="date"
                                            class="form-control"
                                            v-model="detalle.fecha_vencimiento"
                                        />
                                    </div>
                                    <div class="col-6">
                                        <label
                                            ><i class="fa fa-money-bill"></i>
                                            Costo Bs.</label
                                        >
                                        <input
                                            class="form-control"
                                            v-model="detalle.costo"
                                        />
                                    </div>
                                </div>
                            </div>
                            <div class="col-12">
                                <div class="row g-1">
                                    <div class="col-3">
                                        <div class="input-group">
                                            <span
                                                class="input-group-text fw-bold bgPrimary2 text-primary text-xs"
                                            >
                                                Solicitado:
                                            </span>
                                            <div
                                                class="form-control bgPrimary2 text-primary fw-bold"
                                                v-text="
                                                    totalesDetalles[
                                                        index_detalle
                                                    ].solicitado
                                                "
                                            ></div>
                                        </div>
                                    </div>
                                    <div class="col-3">
                                        <div class="input-group">
                                            <span
                                                class="input-group-text fw-bold bgActivo2 text-success text-xs"
                                            >
                                                Recibido:
                                            </span>
                                            <div
                                                class="form-control bgActivo2 text-success fw-bold"
                                                v-text="
                                                    totalesDetalles[
                                                        index_detalle
                                                    ].verificado
                                                "
                                            ></div>
                                        </div>
                                    </div>
                                    <div class="col-3">
                                        <div class="input-group">
                                            <span
                                                class="input-group-text fw-bold text-xs bgInactivo2 text-danger"
                                            >
                                                Faltantes:
                                            </span>
                                            <div
                                                class="form-control bgInactivo2 text-danger fw-bold"
                                                v-text="
                                                    totalesDetalles[
                                                        index_detalle
                                                    ].faltantes
                                                "
                                            ></div>
                                        </div>
                                    </div>
                                    <div class="col-3">
                                        <div class="input-group">
                                            <span
                                                class="input-group-text fw-bold text-xs bg-info-subtle text-info"
                                            >
                                                Excedente:
                                            </span>
                                            <div
                                                class="form-control bg-info-subtle text-info fw-bold"
                                            >
                                                {{
                                                    getResumenVerificacion(
                                                        detalle,
                                                    ).excedente
                                                }}
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <div class="col-12">
                                <div class="input-group">
                                    <span class="input-group-text fw-bold">
                                        Total Producto Bs.
                                    </span>
                                    <div
                                        class="form-control fw-bold text-end text-success"
                                        v-text="
                                            totalesDetalles[index_detalle]
                                                .subtotal
                                        "
                                    ></div>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="card-body">
                        <div class="row g-2">
                            <template
                                v-if="detalle.ingreso_recepcions.length > 0"
                            >
                                <div
                                    class="col-sm-6 col-md-6 col-lg-3"
                                    v-for="(
                                        recepcion, index_recepcion
                                    ) in detalle.ingreso_recepcions"
                                >
                                    <div class="card">
                                        <div class="card-body p-2 pt-0">
                                            <div class="row">
                                                <div class="col-12 text-end">
                                                    <button
                                                        type="button"
                                                        class="text-danger btn fs-8 border-0 p-0"
                                                        @click="
                                                            quitarSucursal(
                                                                detalle,
                                                                index_recepcion,
                                                            )
                                                        "
                                                    >
                                                        Quitar
                                                        <i
                                                            class="fa fa-times"
                                                        ></i>
                                                    </button>
                                                </div>
                                                <div class="col-6">
                                                    <span
                                                        class="fs-8 text-muted"
                                                        >Sucursal</span
                                                    >
                                                    <el-select
                                                        v-model="
                                                            recepcion.sucursal_id
                                                        "
                                                        class="w-100"
                                                        no-data-text="Sin datos"
                                                        no-match-text="Sin resultados"
                                                        placeholder="Sucursal"
                                                        filterable
                                                    >
                                                        <template #prefix>
                                                            <i
                                                                class="fa fa-building"
                                                            ></i>
                                                        </template>
                                                        <el-option
                                                            v-for="sucursal in listSucursals"
                                                            :key="sucursal.id"
                                                            :value="sucursal.id"
                                                            :label="`${sucursal.nombre}`"
                                                        ></el-option
                                                    ></el-select>
                                                </div>
                                                <div class="col-6">
                                                    <span
                                                        class="fs-8 text-muted"
                                                        >Cantidad</span
                                                    >
                                                    <input
                                                        type="number"
                                                        min="0"
                                                        step="0.0001"
                                                        v-model.number="
                                                            recepcion.cantidad
                                                        "
                                                        @input="
                                                            calcularSubtotalRecepcion(
                                                                recepcion,
                                                            )
                                                        "
                                                        class="form-control form-control-sm"
                                                    />
                                                </div>
                                                <div class="col-12">
                                                    <div
                                                        class="row justify-content-end"
                                                    >
                                                        <div
                                                            class="col-6"
                                                            v-if="
                                                                detalle.fecha_vencimiento
                                                            "
                                                        >
                                                            <span
                                                                class="fs-8 text-muted"
                                                                >Vencimiento</span
                                                            >
                                                            <input
                                                                type="date"
                                                                v-model="
                                                                    recepcion.fecha_vencimiento
                                                                "
                                                                class="form-control form-control-sm"
                                                            />
                                                        </div>
                                                        <div class="col-6">
                                                            <span
                                                                class="fs-8 text-muted"
                                                                >Costo Bs.</span
                                                            >
                                                            <input
                                                                type="number"
                                                                min="0"
                                                                step="0.01"
                                                                v-model.number="
                                                                    recepcion.costo
                                                                "
                                                                @input="
                                                                    calcularSubtotalRecepcion(
                                                                        recepcion,
                                                                    )
                                                                "
                                                                class="form-control form-control-sm"
                                                            />
                                                        </div>
                                                    </div>
                                                </div>
                                                <div class="col-12 mt-2">
                                                    <div
                                                        class="input-group input-group-sm"
                                                    >
                                                        <span
                                                            class="input-group-text fw-bold"
                                                        >
                                                            Subtotal Bs.
                                                        </span>
                                                        <div
                                                            class="form-control text-end fw-bold text-success"
                                                            v-text="
                                                                Number(
                                                                    recepcion.subtotal ||
                                                                        0,
                                                                ).toFixed(2)
                                                            "
                                                        ></div>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </template>
                            <template v-else>
                                <div
                                    class="col-sm-6 col-md-3 col-lg-3 d-flex align-items-center justify-content-center border-dashed"
                                    style="border-color: var(--bg7)"
                                >
                                    <h4
                                        class="text-muted fs-8 fw-normal text-center p-2"
                                    >
                                        <i class="fa fa-building"></i><br />
                                        No se agregó ninguna Sucursal
                                    </h4>
                                </div>
                            </template>
                            <div class="col-sm-6 col-md-3 col-lg-3">
                                <button
                                    type="button"
                                    class="agregar btn btn-outline-primary border h-100 w-100"
                                    @click.prevent="agregarSucursal(detalle)"
                                >
                                    <i class="fa fa-plus"></i><br />
                                    Agregar Sucursal
                                    <i class="fa fa-building"></i>
                                </button>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
        <div class="row">
            <div class="col-12 mt-2 text-center">
                <button
                    type="button"
                    class="btn btn-primary btn-lg"
                    :disabled="enviando"
                    @click.prevent="enviarFormulario"
                    v-html="textBtn"
                ></button>
            </div>
        </div>
    </form>
</template>
