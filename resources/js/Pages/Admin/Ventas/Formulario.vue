<script setup>
// TOAST
import { toast } from "vue3-toastify";
import "vue3-toastify/dist/index.css";
import { router } from "@inertiajs/vue3";
import { watch, ref, computed, onMounted, nextTick } from "vue";
import FormularioCliente from "../Clientes/FormularioCliente.vue";
import { useClientes } from "@/composables/clientes/useClientes";
import { useDate } from "@/composables/useDate.js";
import { ElPopover } from "element-plus";
import "element-plus/es/components/popover/style/css";
import { ElCheckboxGroup } from "element-plus";
import "element-plus/es/components/checkbox-group/style/css";

const props = defineProps({
    form: {
        type: Object,
    },
    sucursals: {
        type: Array,
        default: () => [],
    },
    categorias: {
        type: Array,
        default: () => [],
    },
    marcas: {
        type: Array,
        default: () => [],
    },
    tipo_ventas: {
        type: Array,
        default: () => [],
    },
    metodo_pagos: {
        type: Array,
        default: () => [],
    },
    tipo_productos: {
        type: Array,
        default: () => [],
    },
    caja_abierta: {
        type: Object,
        default: null,
    },
});

const enviando = ref(false);
const form = props.form;

const textBtn = computed(() => {
    if (enviando.value) {
        return `<i class="fa fa-spin fa-spinner"></i> Enviando...`;
    }
    if (form.id == 0) {
        return `<i class="fa fa-save"></i> Registrar Venta`;
    }
    return `<i class="fa fa-edit"></i> Actualizar Venta`;
});

const txtBtnCancelar = computed(() => {
    if (form.id == 0) {
        return `<i class="fa fa-times"></i> Cancelar Venta`;
    }
    return `<i class="fa fa-times"></i> Cancelar Actualización`;
});

const cancelarVenta = () => {
    const message =
        form.id == 0
            ? `Se cancelará la NUEVA VENTA`
            : `Se cancelará la ACTUALIZACIÓN DE LA VENTA ${form.codigo_venta}`;

    Swal.fire({
        // icon: "question",
        title: "¿Cancelar regitro?",
        html: `${message}`,
        showCancelButton: true,
        confirmButtonText: "Si, Cancelar",
        cancelButtonText: "No, cancelar",
        denyButtonText: `No, cancelar`,
        customClass: {
            confirmButton: "btn-danger",
        },
    }).then(async (result) => {
        /* Read more about isConfirmed, isDenied below */
        if (result.isConfirmed) {
            if (form.id != 0) {
                router.get(route("ventas.index"));
            } else {
                form.reset();
            }
        }
    });
};

const enviarFormulario = () => {
    enviando.value = true;
    form.sucursal_id = sucursal_id.value;
    let url =
        form.id == 0 ? route("ventas.store") : route("ventas.update", form.id);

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

const tipo_venta_id_default = ref("");
const listProductoSucursals = ref([]);
const loadingLista = ref(true);
const sucursal_id = ref("");

// BUSCADOR REMOTO DE PRODUCTOS
const productosEncontrados = ref([]);
const productoSeleccionado = ref(null);
const buscandoProductos = ref(false);

let temporizadorProductos = null;
let ultimaBusquedaProducto = 0;

const buscarProductosVenta = (texto) => {
    clearTimeout(temporizadorProductos);

    const busqueda = texto?.trim() ?? "";
    const peticion = ++ultimaBusquedaProducto;

    if (!sucursal_id.value) {
        productosEncontrados.value = [];
        return;
    }

    if (busqueda.length < 2) {
        productosEncontrados.value = [];
        return;
    }

    temporizadorProductos = setTimeout(async () => {
        buscandoProductos.value = true;

        try {
            const response = await axios.get(
                route("producto_sucursals.buscarVenta"),
                {
                    params: {
                        q: busqueda,
                        sucursal_id: sucursal_id.value,
                        activo: 1,
                    },
                },
            );

            if (peticion === ultimaBusquedaProducto) {
                productosEncontrados.value = response.data.map((item) => ({
                    ...item,
                    cantidad: 1,
                    precio_venta: Number(item.precio),
                    stock_aux: Number(item.stock_total),
                    tipo_venta_id: tipo_venta_id_default.value,
                }));

                // Mantener los productos disponibles para
                // recalcular correctamente el stock.
                productosEncontrados.value.forEach((producto) => {
                    const existe = listProductoSucursals.value.find(
                        (p) => p.id == producto.id,
                    );

                    if (existe) {
                        Object.assign(existe, producto);
                    } else {
                        listProductoSucursals.value.push(producto);
                    }
                });
            }
        } catch (error) {
            console.error("Error buscando productos:", error);
            productosEncontrados.value = [];
        } finally {
            if (peticion === ultimaBusquedaProducto) {
                buscandoProductos.value = false;
            }
        }
    }, 350);
};

const seleccionarProductoVenta = async (productoId) => {
    if (!productoId) return;

    const item = productosEncontrados.value.find(
        (producto) => producto.id === productoId,
    );

    if (!item) return;

    await agregarProductoVenta(item);

    productoSeleccionado.value = null;
};

const cambiarSucursalVenta = () => {
    productosEncontrados.value = [];
    listProductoSucursals.value = [];
    productoSeleccionado.value = null;

    ultimaBusquedaProducto++;

    if (form.id != 0 && sucursal_id.value != form.sucursal_id) {
        const ids = form.venta_detalles
            .filter((detalle) => detalle.id)
            .map((detalle) => detalle.id);

        form.eliminados = [...form.eliminados, ...ids];
        form.venta_detalles = [];
    }
};

const cargarListas = () => {};

const listClientes = ref([]);
const cargandoClientes = ref(false);

let temporizadorClientes = null;
let ultimaBusqueda = 0;

const buscarClientes = (texto) => {
    clearTimeout(temporizadorClientes);

    const busqueda = texto?.trim() ?? "";
    const peticion = ++ultimaBusqueda;

    if (busqueda.length < 2) {
        listClientes.value = [];
        cargandoClientes.value = false;
        return;
    }

    temporizadorClientes = setTimeout(async () => {
        cargandoClientes.value = true;

        try {
            const response = await axios.get("/admin/clientes/buscar", {
                params: { q: busqueda },
            });

            // Ignorar respuestas de búsquedas anteriores.
            if (peticion === ultimaBusqueda) {
                listClientes.value = response.data;
            }
        } catch (error) {
            if (peticion === ultimaBusqueda) {
                listClientes.value = [];
                console.error("Error al buscar clientes:", error);
            }
        } finally {
            if (peticion === ultimaBusqueda) {
                cargandoClientes.value = false;
            }
        }
    }, 300);
};

const obtenerPrecioClienteProducto = (producto_id) => {
    const cliente_producto = listClienteProductos.value.filter(
        (item) => item.producto_id == producto_id,
    )[0];
    if (cliente_producto) {
        return Number(parseFloat(cliente_producto.precio));
    }
    return -1;
};

const reasignarPreciosPorClienteProductos = () => {
    const porcentaje = form.porcentaje_descuento;
    form.venta_detalles.map((elem) => {
        let cliente_producto_precio = obtenerPrecioClienteProducto(
            elem.producto_id,
        );
        if (cliente_producto_precio > -1) {
            elem.precio = cliente_producto_precio;
        }

        const con_descuento = elem.precio - elem.descuento_uni;
        elem.porcen_dt = porcentaje;
        elem.descuento_total = con_descuento * (porcentaje / 100);
        elem.total_uni = elem.cantidad * con_descuento;
        elem.total_uni = parseFloat(elem.total_uni).toFixed(2);

        // TOTAL PARA CALCULAR GANANCIA BRUTA
        elem.precio_uni = con_descuento - elem.descuento_total;
        elem.total = elem.cantidad * elem.precio_uni;
    });
    toast.success("Precios reasignados por cliente", {
        autoClose: 220,
    });
};

const sonidoCorrecto = new Audio("/sounds/success.mp3");
const sonidoError = new Audio("/sounds/error.mp3");

sonidoCorrecto.volume = 0.35;
sonidoError.volume = 0.35;

const reproducirSonido = (tipo) => {
    const audio = tipo === "success" ? sonidoCorrecto : sonidoError;

    audio.pause();
    audio.currentTime = 0;

    audio.play().catch(() => {
        // El navegador puede bloquear el audio
        // hasta que exista una interacción del usuario.
    });
};

const mostrarErrorVenta = (mensaje) => {
    reproducirSonido("error");
    toast.error(mensaje);
};

const agregandoProducto = ref(false);
const agregarProductoVenta = async (item) => {
    agregandoProducto.value = true;

    const stock_total = Number(item.stock_total);

    let precio = Number(item.precio_venta);

    const cliente_producto_precio = obtenerPrecioClienteProducto(item.id);

    if (cliente_producto_precio > -1) {
        precio = cliente_producto_precio;
    }

    const cantidad = Number(item.cantidad);

    if (item.tipo === "PRODUCTO" && (!stock_total || stock_total < cantidad)) {
        mostrarErrorVenta("Stock insuficiente para agregar el producto");

        agregandoProducto.value = false;
        return false;
    }

    if (!precio || precio <= 0) {
        mostrarErrorVenta("Debe ingresar un precio válido");

        agregandoProducto.value = false;
        return false;
    }

    if (!cantidad || cantidad <= 0) {
        mostrarErrorVenta("Debe ingresar una cantidad válida");

        agregandoProducto.value = false;
        return false;
    }

    try {
        let resp = null;
        let producto = null;
        let venta_lotes = [];

        if (item.tipo !== "PRODUCTO") {
            resp = await axios.get(route("productos.show", item.id));

            producto = resp.data;
        } else {
            resp = await axios.get(
                route("producto_sucursals.getCantidadLotesProducto"),
                {
                    params: {
                        sucursal_id: sucursal_id.value,
                        producto_id: item.id,
                        cantidad: cantidad,
                    },
                },
            );

            producto = resp.data.producto;
            venta_lotes = resp.data.venta_lotes;
        }

        const mensajeError =
            resp.data?.error ||
            resp.data?.mensaje_error ||
            resp.data?.errors?.message;

        if (mensajeError) {
            mostrarErrorVenta(mensajeError);
            return false;
        }

        const subtotal = cantidad * precio;

        const indexExiste = form.venta_detalles.findIndex(
            (elem) => elem.producto_id == producto.id,
        );

        if (indexExiste < 0) {
            const detalle_promocions = await obtenerPromocionesProducto(
                item.id,
                cantidad,
            );

            const inscripcions = await verificaInscripcionesPlan(
                item,
                cantidad,
            );

            const cliente_servicios = await verificarServiciosProducto(
                producto,
                cantidad,
            );

            form.venta_detalles.push({
                id: 0,
                venta_id: "",
                producto: producto,
                producto_id: producto.id,
                cantidad: cantidad,
                venta_lotes: venta_lotes,
                precio: precio,
                descuento_uni: 0,
                porcen_du: 0,
                descuento_total: 0,
                porcen_dt: 0,
                descuento_promocion: 0,
                porcen_promocion: 0,
                tm_descuento_uni: 0,
                tp_descuento_uni: 0,
                precio_uni: precio,
                total_sd: subtotal.toFixed(2),
                total_uni: subtotal.toFixed(2),
                desc_final_monto: 0,
                desc_final_porcentaje: 0,
                precio_total: precio,
                costo_total: 0,
                total: subtotal.toFixed(2),
                detalle_promocions: detalle_promocions,
                inscripcions: inscripcions,
                cliente_servicios: cliente_servicios,
            });

            calcularDescuentosYTotalesFila(form.venta_detalles.length - 1);
        } else {
            const cantidadFila = form.venta_detalles[indexExiste].cantidad;

            const nuevaCantidad =
                parseFloat(cantidad) + parseFloat(cantidadFila);

            const detalle_promocions = await obtenerPromocionesProducto(
                item.id,
                nuevaCantidad,
                indexExiste,
            );

            const inscripcions = await verificaInscripcionesPlan(
                item,
                nuevaCantidad,
                indexExiste,
            );

            form.venta_detalles[indexExiste].cantidad = nuevaCantidad;

            form.venta_detalles[indexExiste].detalle_promocions =
                detalle_promocions;

            form.venta_detalles[indexExiste].inscripcions = inscripcions;

            const cliente_servicios = await verificarServiciosProducto(
                producto,
                nuevaCantidad,
                indexExiste,
            );

            form.venta_detalles[indexExiste].cliente_servicios =
                cliente_servicios;

            calcularDescuentosYTotalesFila(indexExiste);
        }

        item.cantidad = 1;
        item.stock_total = stock_total - cantidad;

        // if (item.tipo === "PRODUCTO") {
        //     item.stock_total = stock_total - cantidad;

        //     const index = form.venta_detalles.findIndex(
        //         (elem) => elem.producto_id == item.id,
        //     );

        //     if (index >= 0) {
        //         form.venta_detalles[index].producto.stock_total =
        //             item.stock_total;
        //     }
        // }

        reproducirSonido("success");

        toast.success("Producto agregado correctamente", {
            autoClose: 250,
        });

        return true;
    } catch (e) {
        console.error(e);

        const mensajeError =
            e.response?.data?.message ||
            e.response?.data?.error ||
            e.response?.data?.mensaje_error;

        mostrarErrorVenta(
            mensajeError ||
                "Ocurrió un error al intentar agregar el producto. Intente nuevamente.",
        );

        return false;
    } finally {
        agregandoProducto.value = false;
    }
};

const verificaInscripcionesPlan = (producto, cantidad, index = -1) => {
    let inscripciones = [];

    if (index > -1) {
        // form.venta_detalles[index].inscripcions.map((elem) => {
        //     elem.cliente_id = "";
        //     elem.cliente = "";
        // });
        inscripciones = form.venta_detalles[index].inscripcions;
    }

    if (producto.tipo == "PLAN") {
        if (index > -1) {
            const cant_inscripcions_actual =
                form.venta_detalles[index].inscripcions.length;
            if (cant_inscripcions_actual < cantidad) {
                const restante =
                    cantidad - form.venta_detalles[index].inscripcions.length;
                for (let i = 1; i <= restante; i++) {
                    const fecha_inicio = useDate().getFechaActual();
                    inscripciones.push({
                        id: 0,
                        sucursal_id: "",
                        user_cliente_id: "",
                        cliente_id: "",
                        producto_id: producto.id,
                        venta_detalle_id: "",
                        declaracion_jurada: "",
                        fecha_inicio: fecha_inicio,
                        fecha_fin:
                            Number(producto.indefinido) === 1
                                ? ""
                                : calcularFechaFin(
                                      fecha_inicio,
                                      producto.duracion_dias,
                                  ),
                        estado: "",
                        fecha_pausa: "",
                        dias_pausa: "",
                        justificacion_pausa: "",
                        dias_restantes: "",
                    });
                }
            } else if (cant_inscripcions_actual > cantidad) {
                const restante = form.venta_detalles[index].inscripcions.length;
                for (let i = restante; i > cantidad; i--) {
                    console.log("i", i);
                    inscripciones.splice(i - 1, 1);
                }
            }
        } else {
            console.log("NO EXISTE", index);
            for (let i = 1; i <= cantidad; i++) {
                const fecha_inicio = useDate().getFechaActual();

                inscripciones.push({
                    id: 0,
                    sucursal_id: "",
                    user_cliente_id: "",
                    cliente_id: "",
                    producto_id: producto.id,
                    venta_detalle_id: "",
                    declaracion_jurada: "",
                    fecha_inicio: fecha_inicio,
                    fecha_fin:
                        Number(producto.indefinido) === 1
                            ? ""
                            : calcularFechaFin(
                                  fecha_inicio,
                                  producto.duracion_dias,
                              ),
                    estado: "",
                    fecha_pausa: "",
                    dias_pausa: "",
                    justificacion_pausa: "",
                    dias_restantes: "",
                });
            }
        }
    }

    return inscripciones;
};

const verificarServiciosProducto = (producto, cantidad, index = -1) => {
    let servicios = [];

    if (index > -1) {
        servicios = form.venta_detalles[index].cliente_servicios || [];
    }

    if (producto.tipo !== "SERVICIO") {
        return servicios;
    }

    if (index > -1) {
        const diferencia = cantidad - servicios.length;

        if (diferencia > 0) {
            for (let i = 0; i < diferencia; i++) {
                const fecha_inicio = useDate().getFechaActual();
                servicios.push({
                    id: 0,
                    cliente_id: "",
                    producto_id: producto.id,
                    venta_detalle_id: "",
                    fecha_inicio: fecha_inicio,
                    fecha_fin:
                        Number(producto.indefinido) === 1
                            ? ""
                            : calcularFechaFin(
                                  fecha_inicio,
                                  producto.duracion_dias,
                              ),
                    indefinido: producto.indefinido,
                    sesiones_totales: null,
                    sesiones_utilizadas: 0,
                    estado: "ACTIVO",
                    observacion: "",
                });
            }
        } else if (diferencia < 0) {
            servicios.splice(cantidad);
        }
    } else {
        for (let i = 0; i < cantidad; i++) {
            const fecha_inicio = useDate().getFechaActual();
            servicios.push({
                id: 0,
                cliente_id: "",
                producto_id: producto.id,
                venta_detalle_id: "",
                fecha_inicio: fecha_inicio,
                fecha_fin:
                    Number(producto.indefinido) === 1
                        ? ""
                        : calcularFechaFin(
                              fecha_inicio,
                              producto.duracion_dias,
                          ),
                indefinido: producto.indefinido,
                sesiones_totales: null,
                sesiones_utilizadas: 0,
                estado: "ACTIVO",
                observacion: "",
            });
        }
    }

    return servicios;
};

const obtenerPromocionesProducto = async (
    producto_id,
    cantidad,
    index = -1,
) => {
    try {
        let cliente_id = "";
        if (index > -1) {
            if (form.venta_detalles[index].inscripcions.length == 1) {
                // SOLO SI HAY UN SOLO CLIENTE
                cliente_id =
                    form.venta_detalles[index].inscripcions[0].cliente_id;
            }
        }

        const resp_promocion = await axios.get(
            route("promocions.getPromocionProducto"),
            {
                params: {
                    producto_id: producto_id,
                    cantidad: cantidad,
                    cliente_id: cliente_id,
                },
            },
        );
        // console.log("promociones");
        // console.log(resp_promocion.data);
        return resp_promocion.data;
    } catch (e) {
        console.log(e);
        toast.error(
            "Ocurrió un error al intentar obtener promociones del producto. Intente mas tarde",
        );
    }
};

const calcularFechaFin = (fecha_inicio, duracion_dias) => {
    if (!fecha_inicio || !duracion_dias) return "";

    const fecha = new Date(`${fecha_inicio}T12:00:00`);

    fecha.setDate(fecha.getDate() + Number(duracion_dias) - 1);

    const anio = fecha.getFullYear();
    const mes = String(fecha.getMonth() + 1).padStart(2, "0");
    const dia = String(fecha.getDate()).padStart(2, "0");

    return `${anio}-${mes}-${dia}`;
};

const formatearFecha = (fecha) => {
    if (!fecha) return "—";

    const [anio, mes, dia] = fecha.split("-");
    return `${dia}/${mes}/${anio}`;
};

const actualizarVigencia = (asignacion, producto) => {
    if (Number(producto.indefinido) === 1) {
        asignacion.indefinido = 1;
        asignacion.fecha_fin = "";
    } else {
        asignacion.indefinido = 0;
        asignacion.fecha_fin = calcularFechaFin(
            asignacion.fecha_inicio,
            producto.duracion_dias,
        );
    }
};

const calcularDescuentosYTotalesFila = (index) => {
    const producto = form.venta_detalles[index].producto;
    if (!producto) {
        toast.error(
            "Ocurrió un error al intentar calcular los datos. Intente nuevamente por favor",
            {
                autoClose: 200,
            },
        );
    }

    const cant = parseFloat(form.venta_detalles[index].cantidad);
    const precio = parseFloat(form.venta_detalles[index].precio);
    const descuento_uni = Number(form.venta_detalles[index].descuento_uni || 0);
    const descuento_total = Number(
        form.venta_detalles[index].descuento_total || 0,
    );
    let precio_uni = precio - descuento_uni;
    const porcen_du = parseFloat(100 - (precio_uni * 100) / precio).toFixed(2);

    let total_sd = cant * precio;
    let total_uni = cant * precio_uni;
    let total =
        cant *
        (precio - (parseFloat(descuento_uni) + parseFloat(descuento_total)));

    let total_descuento_promocion = 0;
    let porcen_promocion = 0;
    if (form.venta_detalles[index].detalle_promocions.length > 0) {
        form.venta_detalles[index].detalle_promocions.forEach((elem) => {
            if (elem.porcentaje_monto == "PORCENTAJE") {
                total_descuento_promocion += Math.round(
                    (elem.porcentaje * precio) / 100,
                    2,
                );
            } else {
                total_descuento_promocion += parseFloat(elem.monto);
            }
        });

        precio_uni = precio - descuento_uni - total_descuento_promocion;
        const precio_cp = precio - total_descuento_promocion;
        porcen_promocion = parseFloat(100 - (precio_cp * 100) / precio).toFixed(
            7,
        );

        total_uni = cant * precio_uni;
        total =
            cant *
            (precio -
                (parseFloat(descuento_uni) +
                    parseFloat(descuento_total) +
                    parseFloat(total_descuento_promocion)));
    }
    form.venta_detalles[index].porcen_du = porcen_du;
    form.venta_detalles[index].descuento_promocion = total_descuento_promocion;
    form.venta_detalles[index].porcen_promocion = porcen_promocion;
    form.venta_detalles[index].tm_descuento_uni =
        total_descuento_promocion + descuento_uni;
    form.venta_detalles[index].tp_descuento_uni =
        parseFloat(porcen_promocion) + parseFloat(porcen_du);
    form.venta_detalles[index].precio_uni = precio_uni;
    form.venta_detalles[index].descuento_uni = descuento_uni;
    form.venta_detalles[index].total_sd = total_sd;
    form.venta_detalles[index].total_uni = total_uni;
    form.venta_detalles[index].total = total;

    aplicarDescuentosTotal();
};

const aplicarDescuentosTotal = () => {
    let porcentaje = 0;
    const descuento = Number(form.descuento ?? 0);
    form.venta_detalles.map((elem) => {
        if (descuento > 0) {
            porcentaje = (form.total * 100) / form.subtotal;
            porcentaje = 100 - porcentaje;
            porcentaje = parseFloat(porcentaje.toFixed(7));
        }
        form.porcentaje_descuento = porcentaje;
        elem.porcen_dt = porcentaje;
        elem.descuento_total = Math.round((porcentaje / 100) * elem.precio, 2);
        elem.desc_final_monto = Math.round(
            parseFloat(elem.tm_descuento_uni) +
                parseFloat(elem.descuento_total),
            2,
        );
        elem.desc_final_porcentaje =
            parseFloat(elem.tp_descuento_uni) + parseFloat(elem.porcen_dt);
        elem.precio_total =
            parseFloat(elem.precio) - parseFloat(elem.desc_final_monto);
        elem.total = parseFloat(elem.precio_total) * parseFloat(elem.cantidad);
        elem.total = parseFloat(elem.total).toFixed(2);
        // TOTAL PARA CALCULAR GANANCIA BRUTA
        // console.log(elem.precio_uni);
        // console.log(elem.descuento_total);
    });
};

const detectarCambioFila = async (item, index) => {
    const cant = Number(item.cantidad);
    const precio = Number(item.precio);
    const descuento_uni = Number(item.descuento_uni ?? 0);
    const descuento_total = Number(item.descuento_total ?? 0);
    if (!cant || !precio) {
        return;
    }

    form.venta_detalles[index].detalle_promocions = [];

    // inscripciones
    form.venta_detalles[index].inscripcions = await verificaInscripcionesPlan(
        item.producto,
        cant,
        index,
    );

    // servicios
    form.venta_detalles[index].cliente_servicios = verificarServiciosProducto(
        item.producto,
        cant,
        index,
    );

    // promociones
    form.venta_detalles[index].detalle_promocions =
        await obtenerPromocionesProducto(item.producto_id, cant, index);

    // descuentos
    calcularDescuentosYTotalesFila(index);

    // stock
    recalcularStockActualCambioDetalle(item.producto_id, cant, index);
};

const quitarFila = (item, index) => {
    const id = item.id;
    if (id != 0) {
        form.eliminados.push(id);
    }

    if (item.producto.tipo == "PRODUCTO")
        sumarDetalleEliminado(
            item.producto_id,
            Number(form.venta_detalles[index].cantidad),
        );
    form.venta_detalles.splice(index, 1);
    toast.success("Se quitó el producto!!!", {
        autoClose: 250,
    });
};

const sumarDetalleEliminado = (producto_id, cantidad) => {
    const item_sucursal_origen = listProductoSucursals.value.find(
        (elem) => elem.id == producto_id,
    );
    item_sucursal_origen.stock_total =
        Number(item_sucursal_origen.stock_total) + Number(cantidad);
};

const recalcularStockActualCambioDetalle = (
    producto_id,
    cantidad,
    index = null,
) => {
    const item_sucursal_origen = listProductoSucursals.value.find(
        (elem) => elem.id == producto_id,
    );
    // console.log("itemsucursal origen");
    // console.log(item_sucursal_origen);
    if (!item_sucursal_origen) return;
    if (index !== null) {
        if (
            item_sucursal_origen.tipo == "PRODUCTO" &&
            cantidad > item_sucursal_origen.stock_aux
        ) {
            toast.error("Stock insuficiente para la cantidad ingresada");
            form.venta_detalles[index].cantidad =
                item_sucursal_origen.stock_aux;
            return;
        }
    }

    item_sucursal_origen.stock_total =
        Number(item_sucursal_origen.stock_aux) - Number(cantidad);
};

const totalBeneficiariosFila = (index) => {
    return form.venta_detalles[index].inscripcions.filter(
        (elem) => elem.cliente_id != null && elem.cliente_id != "",
    ).length;
};

const sincronizarVentaMetodos = () => {
    const metodosActuales = new Map(
        form.venta_metodos.map((item) => [item.metodo_pago_id, item]),
    );

    form.venta_metodos = form.venta_metodos_ids.map((metodoPagoId) => {
        const metodoExistente = metodosActuales.get(metodoPagoId);

        return (
            metodoExistente || {
                metodo_pago_id: metodoPagoId,
                monto: 0,
            }
        );
    });
};

watch(
    () => [...form.venta_metodos_ids],
    () => {
        sincronizarVentaMetodos();
    },
    {
        immediate: true,
    },
);

const subTotalVenta = computed(() => {
    if (!form?.venta_detalles) {
        return 0;
    }

    return form.venta_detalles.reduce((acc, item) => {
        return acc + (parseFloat(item.total_uni) || 0);
    }, 0);
});

const descuentoVenta = computed(() => {
    const descuentoGeneral = parseFloat(form.descuento) || 0;

    const descuentoConceptos = form.venta_detalles.reduce((acc, item) => {
        return (
            acc +
            (parseFloat(item.tm_descuento_uni) || 0) *
                (parseFloat(item.cantidad) || 0)
        );
    }, 0);

    return descuentoGeneral + descuentoConceptos;
});

const totalVenta = computed(() => {
    const subtotal = parseFloat(subTotalVenta.value) || 0;

    const descuentoGeneral = parseFloat(form.descuento) || 0;

    return Math.max(subtotal - descuentoGeneral, 0);
});

const totalCancelado = computed(() => {
    return form.venta_metodos.reduce((total, metodo) => {
        return total + (parseFloat(metodo.monto) || 0);
    }, 0);
});
const saldoVenta = computed(() => {
    const total = parseFloat(totalVenta.value) || 0;
    const cancelado = parseFloat(totalCancelado.value) || 0;

    return Math.max(total - cancelado, 0);
});
const excedenteVenta = computed(() => {
    const total = parseFloat(totalVenta.value) || 0;
    const cancelado = parseFloat(totalCancelado.value) || 0;

    return Math.max(cancelado - total, 0);
});

watch(
    [subTotalVenta, totalVenta, totalCancelado, saldoVenta],
    () => {
        form.subtotal = subTotalVenta.value.toFixed(2);

        form.total = totalVenta.value.toFixed(2);

        form.cancelado = totalCancelado.value.toFixed(2);

        form.saldo = saldoVenta.value.toFixed(2);
    },
    {
        immediate: true,
    },
);

const cambiarTipoVenta = () => {
    form.total_cancelado = form.total;
    if (form.tipo_venta == "CRÉDITO") {
        form.total_cancelado = 0;
    }
};

const metodosPagoSeleccionados = computed(() => {
    return form.venta_metodos;
});

const obtenerNombreMetodoPago = (metodoPagoId) => {
    const metodo = props.metodo_pagos.find((item) => item.id === metodoPagoId);

    return metodo?.nombre || "Método de pago";
};
const totalMontoMetodosPago = computed(() => {
    return metodosPagoSeleccionados.value.reduce((total, metodo) => {
        return total + Number(metodo.monto || 0);
    }, 0);
});

const toggleMetodoPago = (metodoPagoId) => {
    const index = form.venta_metodos_ids.indexOf(metodoPagoId);

    if (index === -1) {
        form.venta_metodos_ids.push(metodoPagoId);
    } else {
        form.venta_metodos_ids.splice(index, 1);
    }
};

const obtenerMontoMetodo = (metodoPagoId) => {
    const metodo = form.venta_metodos.find(
        (item) => item.metodo_pago_id === metodoPagoId,
    );

    return metodo?.monto ?? 0;
};

const actualizarMontoMetodo = (metodoPagoId, monto) => {
    const metodo = form.venta_metodos.find(
        (item) => item.metodo_pago_id === metodoPagoId,
    );

    if (!metodo) {
        return;
    }

    metodo.monto = Number(monto) || 0;
};
// CLIENTE
const muestra_form_cliente = ref(false);
const { setCliente, limpiarCliente, form: formCliente } = useClientes();
const cerrarFormCliente = () => {
    limpiarCliente();
    muestra_form_cliente.value = false;
};

const destinoCliente = ref(null);

const nuevoCliente = (destino = null) => {
    destinoCliente.value = destino;
    limpiarCliente();
    muestra_form_cliente.value = true;
};

const actualizarClientes = (cliente) => {
    const existe = listClientes.value.some((item) => item.id === cliente.id);

    if (!existe) {
        listClientes.value.push(cliente);
    }

    if (destinoCliente.value) {
        destinoCliente.value.cliente_id = cliente.id;
    } else {
        form.cliente_id = cliente.id;
    }

    destinoCliente.value = null;
    muestra_form_cliente.value = false;
    limpiarCliente();
};

const listClienteProductos = ref([]);
const muestra_cliente_productos = ref(false);
const buscarClienteProductos = () => {
    listClienteProductos.value = [];
    if (form.cliente_id) {
        axios
            .get(route("cliente_productos.listado"), {
                params: {
                    cliente_id: form.cliente_id,
                },
            })
            .then((response) => {
                listClienteProductos.value = response.data.cliente_productos;
                if (listClienteProductos.value.length > 0)
                    reasignarPreciosPorClienteProductos();
            });
    }
};

onMounted(() => {
    cargarListas();
    if (form.id != 0) {
        // Edición de venta
        sucursal_id.value = form.sucursal_id;
        buscarClientes(form.cliente.nombre);
    } else if (props.caja_abierta) {
        // Nueva venta: utilizar la sucursal de la caja abierta
        sucursal_id.value = props.caja_abierta.sucursal_id;
    }
});
</script>

<template>
    <form @submit.prevent="enviarFormulario()">
        <FormularioCliente
            v-if="muestra_form_cliente"
            :form="formCliente"
            :muestra_formulario="muestra_form_cliente"
            @envio-formulario="actualizarClientes"
            @cerrar-formulario="cerrarFormCliente"
        />

        <div class="container-fluid py-3 bg-light">
            <div class="row g-3">
                <!-- PRODUCTOS Y CONCEPTOS -->
                <div class="col-12 col-md-7">
                    <div class="card product-concepts-card border-0 shadow-sm">
                        <!-- CABECERA -->
                        <div
                            class="card-header product-concepts-header text-white border-0"
                            style="
                                background: linear-gradient(
                                    135deg,
                                    var(--bg1),
                                    var(--bg2)
                                );
                            "
                        >
                            <div class="d-flex align-items-center gap-2">
                                <div class="product-concepts-header-icon">
                                    <i class="fas fa-shopping-bag"></i>
                                </div>

                                <div class="min-width-0">
                                    <div class="fw-bold text-truncate">
                                        Productos y conceptos
                                    </div>

                                    <small class="text-white-50">
                                        Busca y agrega productos, servicios o
                                        planes
                                    </small>
                                </div>
                            </div>
                        </div>

                        <!-- INFORMACIÓN DE CAJA ABIERTA -->
                        <div
                            v-if="caja_abierta"
                            class="alert alert-success d-flex align-items-center gap-3 rounded-3 mx-3 mt-1 mb-0"
                        >
                            <div class="flex-grow-1">
                                <strong class="d-block text-sm">
                                    <i class="fas fa-cash-register"></i>

                                    {{ caja_abierta.caja?.nombre }}
                                </strong>

                                <small class="text-xs">
                                    <i class="fa fa-building"></i>
                                    {{ caja_abierta.sucursal?.nombre }}
                                    · Caja abierta
                                </small>
                            </div>
                            <span class="badge bg-success text-sm">
                                <i class="fas fa-check-circle me-1"></i>
                                Activa
                            </span>
                        </div>

                        <div
                            v-else-if="form.id == 0"
                            class="alert alert-warning d-flex align-items-center gap-2 rounded-3 mx-3 mt-3 mb-0"
                        >
                            <i class="fas fa-exclamation-triangle fs-5"></i>

                            <div>
                                <strong class="d-block"
                                    >No tienes una caja abierta</strong
                                >
                                <small>
                                    Debes abrir una caja para realizar
                                    operaciones que requieran registrar
                                    movimientos de efectivo.
                                </small>
                            </div>
                        </div>
                        <!-- SUCURSAL Y BUSCADOR -->
                        <div class="product-search-panel">
                            <div class="row g-2 align-items-start">
                                <!-- SUCURSAL -->
                                <!-- <div class="col-12 col-lg-4">
                                    <div class="sale-field sale-branch-field">
                                        <label class="product-field-label">
                                            <span> Sucursal </span>
                                            <small>Ubicación de la venta</small>
                                        </label>

                                        <el-select
                                            v-model="sucursal_id"
                                            class="w-100 custom-sucursal-select"
                                            placeholder="Seleccionar sucursal"
                                            filterable
                                            :disabled="
                                                !caja_abierta && form.id == 0
                                            "
                                            @change="cambiarSucursalVenta"
                                        >
                                            <template #prefix>
                                                <i class="fas fa-building"></i>
                                            </template>
                                            <el-option
                                                v-for="item in sucursals"
                                                :key="item.id"
                                                :value="item.id"
                                                :label="item.nombre"
                                            />
                                        </el-select>
                                        <small class="product-search-hint">
                                            <i
                                                class="fas fa-info-circle me-1"
                                            ></i>
                                            El usuario debe tener su caja
                                            abierta aquí
                                        </small>
                                    </div>
                                </div> -->

                                <!-- BUSCADOR -->
                                <div class="col-12">
                                    <div class="sale-field sale-product-field">
                                        <label class="product-field-label">
                                            <span> Buscar concepto </span>
                                            <small>
                                                Producto, servicio o plan
                                            </small>
                                        </label>

                                        <el-select
                                            v-model="productoSeleccionado"
                                            class="w-100 venta-producto-select"
                                            popper-class="producto-select-popper"
                                            filterable
                                            remote
                                            clearable
                                            reserve-keyword
                                            :remote-method="
                                                buscarProductosVenta
                                            "
                                            :loading="buscandoProductos"
                                            :disabled="
                                                !sucursal_id ||
                                                agregandoProducto
                                            "
                                            placeholder="Escribe el nombre o código..."
                                            no-data-text="No se encontraron resultados"
                                            no-match-text="No se encontraron coincidencias"
                                            loading-text="Buscando productos..."
                                            @change="seleccionarProductoVenta"
                                        >
                                            <template #prefix>
                                                <i class="fas fa-search"></i>
                                            </template>

                                            <el-option
                                                v-for="item in productosEncontrados"
                                                :key="item.id"
                                                :value="item.id"
                                                :label="`${item.nombre} - ${item.codigo}`"
                                                :disabled="
                                                    item.tipo === 'PRODUCTO' &&
                                                    Number(item.stock_total) <=
                                                        0
                                                "
                                            >
                                                <div
                                                    class="product-search-result"
                                                >
                                                    <div
                                                        class="product-result-main"
                                                    >
                                                        <span
                                                            class="product-result-icon"
                                                            :class="{
                                                                'result-product':
                                                                    item.tipo ===
                                                                    'PRODUCTO',
                                                                'result-service':
                                                                    item.tipo ===
                                                                    'SERVICIO',
                                                                'result-plan':
                                                                    item.tipo ===
                                                                    'PLAN',
                                                            }"
                                                        >
                                                            <i
                                                                :class="{
                                                                    'fas fa-box':
                                                                        item.tipo ===
                                                                        'PRODUCTO',
                                                                    'fas fa-concierge-bell':
                                                                        item.tipo ===
                                                                        'SERVICIO',
                                                                    'fas fa-id-card':
                                                                        item.tipo ===
                                                                        'PLAN',
                                                                }"
                                                            ></i>
                                                        </span>

                                                        <div
                                                            class="product-result-content"
                                                        >
                                                            <div
                                                                class="product-result-name"
                                                                :title="
                                                                    item.nombre
                                                                "
                                                            >
                                                                {{
                                                                    item.nombre
                                                                }}
                                                            </div>

                                                            <small
                                                                class="text-muted"
                                                            >
                                                                {{
                                                                    item.codigo ||
                                                                    "Sin código"
                                                                }}
                                                                ·
                                                                {{ item.tipo }}
                                                            </small>
                                                        </div>
                                                    </div>

                                                    <div
                                                        class="product-result-info"
                                                    >
                                                        <strong>
                                                            Bs.
                                                            {{
                                                                Number(
                                                                    item.precio ||
                                                                        0,
                                                                ).toFixed(2)
                                                            }}
                                                        </strong>

                                                        <small
                                                            v-if="
                                                                item.tipo ===
                                                                'PRODUCTO'
                                                            "
                                                            :class="
                                                                Number(
                                                                    item.stock_total,
                                                                ) > 0
                                                                    ? 'text-success'
                                                                    : 'text-danger'
                                                            "
                                                        >
                                                            <i
                                                                class="fas fa-cubes me-1"
                                                            ></i>
                                                            Stock:
                                                            {{
                                                                item.stock_total
                                                            }}
                                                        </small>

                                                        <small
                                                            v-else
                                                            class="text-muted"
                                                        >
                                                            No requiere stock
                                                        </small>
                                                    </div>
                                                </div>
                                            </el-option>
                                        </el-select>
                                        <small class="product-search-hint">
                                            <i
                                                class="fas fa-info-circle me-1"
                                            ></i>
                                            Escribe al menos 2 caracteres para
                                            buscar.
                                        </small>
                                    </div>
                                </div>
                            </div>

                            <div
                                v-if="!sucursal_id"
                                class="product-branch-warning"
                            >
                                <i class="fas fa-exclamation-circle"></i>

                                <span>
                                    Selecciona una sucursal para comenzar a
                                    agregar productos.
                                </span>
                            </div>
                        </div>

                        <!-- CONCEPTOS AGREGADOS -->
                        <div class="card-body p-0">
                            <div
                                class="section-heading-primary bg-primary-subtle"
                            >
                                <div class="section-heading-icon">
                                    <i class="fa fa-shopping-basket"></i>
                                </div>
                                <div class="d-flex align-items-center gap-2">
                                    <div class="min-width-0">
                                        <strong
                                            class="d-block text-truncate fs-6"
                                        >
                                            Productos/Conceptos Agregados
                                        </strong>
                                    </div>
                                </div>

                                <span class="badge section-heading-badge">
                                    {{ form.venta_detalles.length }}
                                </span>
                            </div>

                            <!-- LISTA DE CONCEPTOS -->
                            <div
                                v-if="form.venta_detalles.length > 0"
                                class="concept-list"
                            >
                                <div
                                    v-for="(item, index) in form.venta_detalles"
                                    :key="index"
                                    class="concept-row"
                                    :class="{
                                        'concept-row-product':
                                            item.producto.tipo === 'PRODUCTO',
                                        'concept-row-service':
                                            item.producto.tipo === 'SERVICIO',
                                        'concept-row-plan':
                                            item.producto.tipo === 'PLAN',
                                    }"
                                >
                                    <!-- INFORMACIÓN DEL PRODUCTO -->
                                    <div class="concept-main">
                                        <div
                                            class="d-flex align-items-center gap-2"
                                        >
                                            <span
                                                class="concept-icon"
                                                :class="{
                                                    'concept-icon-product':
                                                        item.producto.tipo ===
                                                        'PRODUCTO',
                                                    'concept-icon-service':
                                                        item.producto.tipo ===
                                                        'SERVICIO',
                                                    'concept-icon-plan':
                                                        item.producto.tipo ===
                                                        'PLAN',
                                                }"
                                            >
                                                <i
                                                    :class="{
                                                        'fas fa-box':
                                                            item.producto
                                                                .tipo ===
                                                            'PRODUCTO',
                                                        'fas fa-concierge-bell':
                                                            item.producto
                                                                .tipo ===
                                                            'SERVICIO',
                                                        'fas fa-id-card':
                                                            item.producto
                                                                .tipo ===
                                                            'PLAN',
                                                    }"
                                                ></i>
                                            </span>

                                            <div class="concept-info">
                                                <div
                                                    class="d-flex align-items-center gap-2"
                                                >
                                                    <strong
                                                        class="concept-name"
                                                        :title="
                                                            item.producto.nombre
                                                        "
                                                    >
                                                        {{
                                                            item.producto.nombre
                                                        }}
                                                    </strong>

                                                    <span
                                                        class="badge rounded-pill concept-badge"
                                                        :class="{
                                                            'concept-badge-product':
                                                                item.producto
                                                                    .tipo ===
                                                                'PRODUCTO',
                                                            'concept-badge-service':
                                                                item.producto
                                                                    .tipo ===
                                                                'SERVICIO',
                                                            'concept-badge-plan':
                                                                item.producto
                                                                    .tipo ===
                                                                'PLAN',
                                                        }"
                                                    >
                                                        {{
                                                            item.producto
                                                                .tipo ||
                                                            "PRODUCTO"
                                                        }}
                                                    </span>
                                                </div>

                                                <div class="concept-meta">
                                                    <span>
                                                        <i
                                                            class="fas fa-barcode"
                                                        ></i>
                                                        {{
                                                            item.producto.codigo
                                                        }}
                                                    </span>

                                                    <span
                                                        v-if="
                                                            item.producto
                                                                .tipo ===
                                                            'PRODUCTO'
                                                        "
                                                    >
                                                        <i
                                                            class="fas fa-box"
                                                        ></i>
                                                        Producto
                                                    </span>

                                                    <span
                                                        v-if="
                                                            item.producto
                                                                .tipo ===
                                                            'SERVICIO'
                                                        "
                                                    >
                                                        <i
                                                            class="fas fa-clock"
                                                        ></i>
                                                        Servicio
                                                    </span>

                                                    <span
                                                        v-if="
                                                            item.producto
                                                                .tipo === 'PLAN'
                                                        "
                                                    >
                                                        <i
                                                            class="fas fa-calendar"
                                                        ></i>
                                                        Plan
                                                    </span>
                                                </div>
                                            </div>
                                        </div>
                                    </div>

                                    <!-- CANTIDAD -->
                                    <div
                                        class="concept-control concept-quantity"
                                    >
                                        <label>Cant.</label>

                                        <input
                                            type="number"
                                            min="1"
                                            class="form-control form-control-sm text-center fw-bold"
                                            v-model.number="item.cantidad"
                                            @change="
                                                detectarCambioFila(item, index)
                                            "
                                        />
                                    </div>

                                    <!-- PRECIO -->
                                    <div class="concept-control concept-price">
                                        <label>Precio Bs.</label>

                                        <input
                                            type="number"
                                            min="0"
                                            step="0.01"
                                            class="form-control form-control-sm text-end"
                                            v-model.number="item.precio"
                                            @change="
                                                detectarCambioFila(item, index)
                                            "
                                        />
                                    </div>

                                    <!-- TOTAL -->
                                    <div class="concept-control concept-total">
                                        <label>Total</label>

                                        <div
                                            class="form-control form-control-sm text-end fw-bold subtotal-box"
                                        >
                                            Bs.
                                            {{
                                                Number(
                                                    item.total_sd || 0,
                                                ).toFixed(2)
                                            }}
                                        </div>
                                    </div>

                                    <!-- ELIMINAR -->
                                    <div class="concept-remove">
                                        <button
                                            type="button"
                                            class="btn btn-sm btn-outline-danger border-0"
                                            title="Quitar concepto"
                                            @click="quitarFila(item, index)"
                                        >
                                            <i class="fas fa-trash-alt"></i>
                                        </button>
                                    </div>

                                    <!-- RESUMEN FINANCIERO -->
                                    <div class="concept-financial-summary">
                                        <div>
                                            <span>Desc. concepto</span>

                                            <strong class="text-discount">
                                                -Bs.
                                                {{
                                                    Number(
                                                        item.tm_descuento_uni ||
                                                            0,
                                                    ).toFixed(2)
                                                }}
                                                ({{
                                                    Number(
                                                        item.tp_descuento_uni ||
                                                            0,
                                                    ).toFixed(2)
                                                }}%)
                                            </strong>
                                        </div>

                                        <div>
                                            <span>Precio final</span>

                                            <strong class="text-total">
                                                Bs.
                                                {{
                                                    Number(
                                                        item.total_uni ||
                                                            item.precio_venta ||
                                                            0,
                                                    ).toFixed(2)
                                                }}
                                            </strong>
                                        </div>
                                    </div>

                                    <!-- PROMOCIONES -->
                                    <details class="discount-details">
                                        <summary>
                                            <span>
                                                <i class="fas fa-tags me-1"></i>
                                                Promociones y descuentos
                                            </span>

                                            <span
                                                class="d-flex align-items-center gap-2"
                                            >
                                                <span
                                                    class="badge discount-count-badge"
                                                >
                                                    {{
                                                        item.detalle_promocions
                                                            .length
                                                    }}
                                                    aplicados
                                                </span>

                                                <i
                                                    class="fas fa-chevron-down details-arrow"
                                                ></i>
                                            </span>
                                        </summary>

                                        <div class="concept-details-body">
                                            <div
                                                v-for="item_promocion in item.detalle_promocions"
                                                :key="item_promocion.id"
                                                class="discount-item discount-item-promotion"
                                            >
                                                <span>
                                                    <i
                                                        class="fas fa-tag me-1"
                                                    ></i>
                                                    {{
                                                        item_promocion.promocion
                                                            .nombre
                                                    }}
                                                </span>

                                                <strong
                                                    v-if="
                                                        item_promocion.porcentaje_monto ===
                                                        'PORCENTAJE'
                                                    "
                                                >
                                                    -{{
                                                        item_promocion.porcentaje
                                                    }}%
                                                </strong>

                                                <strong v-else>
                                                    -{{ item_promocion.monto }}
                                                    Bs.
                                                </strong>
                                            </div>

                                            <div
                                                class="discount-item discount-item-manual"
                                            >
                                                <span>
                                                    <i
                                                        class="fas fa-hand-pointer me-1"
                                                    ></i>
                                                    Descuento independiente
                                                </span>

                                                <div
                                                    class="input-group input-group-sm discount-manual-input"
                                                >
                                                    <span
                                                        class="input-group-text"
                                                    >
                                                        Bs.
                                                    </span>

                                                    <input
                                                        v-model="
                                                            item.descuento_uni
                                                        "
                                                        type="number"
                                                        class="form-control text-end"
                                                        min="0"
                                                        step="0.01"
                                                        placeholder="0.00"
                                                        @keyup="
                                                            detectarCambioFila(
                                                                item,
                                                                index,
                                                            )
                                                        "
                                                        @change="
                                                            detectarCambioFila(
                                                                item,
                                                                index,
                                                            )
                                                        "
                                                    />
                                                </div>
                                            </div>
                                        </div>
                                    </details>

                                    <!-- PLAN -->
                                    <details
                                        v-if="item.producto.tipo === 'PLAN'"
                                        class="plan-assignment"
                                    >
                                        <summary>
                                            <span>
                                                <i
                                                    class="fas fa-users me-1"
                                                ></i>
                                                Beneficiarios del plan
                                            </span>

                                            <span
                                                class="d-flex align-items-center gap-2"
                                            >
                                                <span
                                                    class="badge bg-success-subtle text-success"
                                                >
                                                    {{
                                                        totalBeneficiariosFila(
                                                            index,
                                                        )
                                                    }}
                                                    / {{ item.cantidad }} cupos
                                                </span>

                                                <i
                                                    class="fas fa-chevron-down details-arrow"
                                                ></i>
                                            </span>
                                        </summary>

                                        <div class="plan-assignment-body pt-0">
                                            <div
                                                v-for="(
                                                    item_inscripcion,
                                                    index_inscripcion
                                                ) in item.inscripcions"
                                                :key="index_inscripcion"
                                                class="row g-2"
                                            >
                                                <div class="col-7">
                                                    <label
                                                        class="form-label compact-label"
                                                    >
                                                        <i
                                                            class="fa fa-user"
                                                        ></i>
                                                        Beneficiario
                                                        {{
                                                            index_inscripcion +
                                                            1
                                                        }}
                                                    </label>
                                                    <div
                                                        class="input-group input-group-sm"
                                                    >
                                                        <div
                                                            class="form-control border-0 p-0"
                                                        >
                                                            <el-select
                                                                v-model="
                                                                    item_inscripcion.cliente_id
                                                                "
                                                                class="w-100 el-select-input-group-left"
                                                                size="small"
                                                                no-data-text="Sin datos"
                                                                no-match-text="Sin resultados"
                                                                loading-text="Buscando..."
                                                                placeholder="Seleccionar cliente"
                                                                filterable
                                                                remote
                                                                clearable
                                                                :remote-method="
                                                                    buscarClientes
                                                                "
                                                                :loading="
                                                                    cargandoClientes
                                                                "
                                                                reserve-keyword
                                                                @change="
                                                                    detectarCambioFila(
                                                                        item,
                                                                        index,
                                                                    )
                                                                "
                                                            >
                                                                <el-option
                                                                    v-for="cliente in listClientes"
                                                                    :key="
                                                                        cliente.id
                                                                    "
                                                                    :value="
                                                                        cliente.id
                                                                    "
                                                                    :label="`${cliente.nombre} ${cliente.paterno} ${cliente.materno ?? ''} - ${cliente.ci} ${cliente.ci_exp}`"
                                                                />
                                                            </el-select>
                                                        </div>

                                                        <button
                                                            class="btn btn-sm btn-outline-success text-xs"
                                                            @click.prevent="
                                                                nuevoCliente(
                                                                    item_inscripcion,
                                                                )
                                                            "
                                                        >
                                                            <i
                                                                class="fas fa-user-plus"
                                                            ></i>
                                                        </button>
                                                    </div>
                                                </div>

                                                <div class="col-5">
                                                    <label
                                                        class="form-label compact-label"
                                                    >
                                                        <i
                                                            class="fa fa-calendar-alt"
                                                        ></i>
                                                        Inicio
                                                    </label>

                                                    <input
                                                        type="date"
                                                        class="form-control form-control-sm"
                                                        v-model="
                                                            item_inscripcion.fecha_inicio
                                                        "
                                                        @change="
                                                            actualizarVigencia(
                                                                item_inscripcion,
                                                                item.producto,
                                                            )
                                                        "
                                                    />
                                                </div>

                                                <div class="col-12">
                                                    <div
                                                        v-if="
                                                            Number(
                                                                item.producto
                                                                    .indefinido,
                                                            ) === 1
                                                        "
                                                        class="alert alert-success py-2 mb-2 d-flex align-items-center"
                                                    >
                                                        <i
                                                            class="fas fa-infinity me-1"
                                                        ></i>
                                                        <strong class="me-1"
                                                            >Duración:</strong
                                                        >
                                                        {{
                                                            item.producto
                                                                .duracion_dias
                                                        }}
                                                        días
                                                    </div>

                                                    <div v-else>
                                                        <label
                                                            class="form-label compact-label"
                                                        >
                                                            <i
                                                                class="fas fa-calendar-check"
                                                            ></i>
                                                            Fecha de
                                                            finalización
                                                        </label>

                                                        <div
                                                            class="form-control form-control-sm bg-light fw-semibold text-secondary"
                                                        >
                                                            {{
                                                                formatearFecha(
                                                                    item_inscripcion.fecha_fin,
                                                                )
                                                            }}
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                    </details>

                                    <!-- SERVICIO -->
                                    <details
                                        v-if="item.producto.tipo === 'SERVICIO'"
                                        class="service-info"
                                    >
                                        <summary>
                                            <span>
                                                <i
                                                    class="fas fa-users me-1"
                                                ></i>
                                                Beneficiarios del servicio
                                            </span>

                                            <span
                                                class="d-flex align-items-center gap-2"
                                            >
                                                <span
                                                    class="badge bg-info-subtle text-info"
                                                >
                                                    {{
                                                        item.cliente_servicios.filter(
                                                            (elem) =>
                                                                elem.cliente_id,
                                                        ).length
                                                    }}
                                                    /
                                                    {{ item.cantidad }}
                                                    asignados
                                                </span>

                                                <i
                                                    class="fas fa-chevron-down details-arrow"
                                                ></i>
                                            </span>
                                        </summary>

                                        <div class="service-info-body pt-0">
                                            <div
                                                v-for="(
                                                    item_servicio,
                                                    index_servicio
                                                ) in item.cliente_servicios"
                                                :key="index_servicio"
                                                class="row g-2"
                                            >
                                                <!-- CLIENTE -->
                                                <div class="col-7">
                                                    <label
                                                        class="form-label compact-label"
                                                    >
                                                        <i
                                                            class="fa fa-user"
                                                        ></i>
                                                        Beneficiario
                                                        {{ index_servicio + 1 }}
                                                    </label>

                                                    <div class="input-group">
                                                        <div
                                                            class="form-control border-0 p-0"
                                                        >
                                                            <el-select
                                                                v-model="
                                                                    item_servicio.cliente_id
                                                                "
                                                                class="w-100 el-select-input-group-left"
                                                                size="small"
                                                                no-data-text="Sin datos"
                                                                no-match-text="Sin resultados"
                                                                loading-text="Buscando..."
                                                                placeholder="Seleccionar cliente"
                                                                filterable
                                                                remote
                                                                clearable
                                                                :remote-method="
                                                                    buscarClientes
                                                                "
                                                                :loading="
                                                                    cargandoClientes
                                                                "
                                                                reserve-keyword
                                                                @change="
                                                                    detectarCambioFila(
                                                                        item,
                                                                        index,
                                                                    )
                                                                "
                                                            >
                                                                <el-option
                                                                    v-for="cliente in listClientes"
                                                                    :key="
                                                                        cliente.id
                                                                    "
                                                                    :value="
                                                                        cliente.id
                                                                    "
                                                                    :label="`${cliente.nombre} ${cliente.paterno} ${cliente.materno ?? ''} - ${cliente.ci} ${cliente.ci_exp}`"
                                                                />
                                                            </el-select>
                                                        </div>

                                                        <button
                                                            type="button"
                                                            class="btn btn-sm btn-outline-info text-xs p-0 px-1"
                                                            title="Registrar beneficiario"
                                                            @click="
                                                                nuevoCliente(
                                                                    item_servicio,
                                                                )
                                                            "
                                                        >
                                                            <i
                                                                class="fas fa-user-plus"
                                                            ></i>
                                                        </button>
                                                    </div>
                                                </div>

                                                <!-- FECHA DE INICIO -->
                                                <div class="col-5">
                                                    <label
                                                        class="form-label compact-label"
                                                    >
                                                        <i
                                                            class="fas fa-calendar-alt"
                                                        ></i>
                                                        Inicio
                                                    </label>

                                                    <input
                                                        type="date"
                                                        class="form-control form-control-sm"
                                                        v-model="
                                                            item_servicio.fecha_inicio
                                                        "
                                                        @change="
                                                            actualizarVigencia(
                                                                item_servicio,
                                                                item.producto,
                                                            )
                                                        "
                                                    />
                                                </div>

                                                <!-- VIGENCIA -->

                                                <div class="col-12">
                                                    <div
                                                        v-if="
                                                            Number(
                                                                item.producto
                                                                    .indefinido,
                                                            ) === 1
                                                        "
                                                        class="alert alert-success py-2 mb-2 d-flex align-items-center"
                                                    >
                                                        <i
                                                            class="fas fa-infinity me-1"
                                                        ></i>
                                                        <strong class="me-1"
                                                            >Duración:</strong
                                                        >
                                                        {{
                                                            item.producto
                                                                .duracion_dias
                                                        }}
                                                        días
                                                    </div>

                                                    <div v-else>
                                                        <label
                                                            class="form-label compact-label"
                                                        >
                                                            <i
                                                                class="fas fa-calendar-check"
                                                            ></i>
                                                            Fecha de
                                                            finalización
                                                        </label>

                                                        <div
                                                            class="form-control form-control-sm bg-light fw-semibold text-secondary"
                                                        >
                                                            {{
                                                                formatearFecha(
                                                                    item_servicio.fecha_fin,
                                                                )
                                                            }}
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                    </details>
                                </div>
                            </div>

                            <!-- ESTADO VACÍO -->
                            <div v-else class="empty-concepts-state">
                                <i class="fas fa-shopping-basket"></i>

                                <div>Aún no hay conceptos agregados</div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- RESUMEN -->
                <div class="col-12 col-md-5">
                    <div class="card border-0 shadow-sm">
                        <div
                            class="card-header text-white border-0 px-3 py-3"
                            style="
                                background: linear-gradient(
                                    135deg,
                                    var(--bg2),
                                    var(--bg1)
                                );
                            "
                        >
                            <div
                                class="d-flex align-items-center justify-content-between gap-2"
                            >
                                <div
                                    class="d-flex align-items-center gap-2 min-width-0"
                                >
                                    <div
                                        class="d-flex align-items-center justify-content-center rounded-3 flex-shrink-0 bg-white text-primary"
                                        style="width: 42px; height: 42px"
                                    >
                                        <i class="fas fa-shopping-cart"></i>
                                    </div>
                                    <div class="min-width-0">
                                        <h5
                                            class="mb-1 fw-semibold text-white text-truncate"
                                        >
                                            Resumen de venta
                                        </h5>
                                        <small
                                            class="text-white-50 d-block text-truncate"
                                        >
                                            <span v-if="form.id != 0"
                                                >Código:
                                                {{ form.codigo_venta }}</span
                                            >
                                            <span v-else>Nueva venta</span>
                                        </small>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div class="card-body border-bottom pb-2 pt-1">
                            <div class="row g-2">
                                <div class="col-6">
                                    <label class="form-label small fw-bold"
                                        >Fecha</label
                                    >
                                    <input
                                        type="date"
                                        class="form-control form-control-sm"
                                        v-model="form.fecha"
                                    />
                                </div>
                                <div class="col-6">
                                    <label class="form-label small fw-bold"
                                        >Hora</label
                                    >
                                    <input
                                        type="time"
                                        class="form-control form-control-sm"
                                        v-model="form.hora"
                                    />
                                </div>
                            </div>
                            <div class="mt-1">
                                <label class="form-label small fw-bold"
                                    >Cliente</label
                                >
                                <div class="input-group">
                                    <div class="form-control p-0 border-0">
                                        <el-select
                                            v-model="form.cliente_id"
                                            class="w-100"
                                            size="large"
                                            no-data-text="Sin datos"
                                            no-match-text="Sin resultados"
                                            loading-text="Buscando..."
                                            placeholder="Sin Nombre"
                                            filterable
                                            remote
                                            clearable
                                            :remote-method="buscarClientes"
                                            :loading="cargandoClientes"
                                            :reserve-keyword="true"
                                        >
                                            <el-option
                                                v-for="item in listClientes"
                                                :key="item.id"
                                                :value="item.id"
                                                :label="`${item.nombre} ${item.paterno} ${item.materno ?? ''} - ${item.ci} ${item.ci_exp}`"
                                            />
                                        </el-select>
                                    </div>
                                    <button
                                        type="button"
                                        class="btn btn-primary"
                                        title="Nuevo cliente"
                                        @click.prevent="nuevoCliente(form)"
                                    >
                                        <i class="fas fa-user-plus"></i>
                                    </button>
                                </div>
                                <ul
                                    v-if="form.errors?.cliente_id"
                                    class="text-danger list-unstyled mb-0 mt-1"
                                >
                                    <li class="small">
                                        {{ form.errors.cliente_id }}
                                    </li>
                                </ul>
                            </div>

                            <!-- <div
                                v-if="listClienteProductos.length > 0"
                                class="alert alert-primary d-flex align-items-center justify-content-between gap-2 mt-3 mb-0 py-2"
                            >
                                <div class="d-flex align-items-center gap-2">
                                    <i class="fas fa-boxes"></i>
                                    <div>
                                        <strong class="d-block small"
                                            >Productos asignados</strong
                                        >
                                        <small
                                            >{{
                                                listClienteProductos.length
                                            }}
                                            productos</small
                                        >
                                    </div>
                                </div>
                                <div class="d-flex gap-1">
                                    <button
                                        type="button"
                                        class="btn btn-sm btn-light"
                                        title="Ver productos"
                                        @click.prevent="
                                            muestra_cliente_productos = true
                                        "
                                    >
                                        <i class="fas fa-eye"></i>
                                    </button>
                                    <button
                                        type="button"
                                        class="btn btn-sm btn-light"
                                        title="Asignar precios"
                                        @click.prevent="
                                            reasignarPreciosPorClienteProductos
                                        "
                                    >
                                        <i class="fas fa-sync"></i>
                                    </button>
                                </div>
                                <ListaPorCliente
                                    v-if="muestra_cliente_productos"
                                    :muestra_formulario="
                                        muestra_cliente_productos
                                    "
                                    :cliente_productos="listClienteProductos"
                                    @cerrar-formulario="
                                        muestra_cliente_productos = false
                                    "
                                />
                            </div> -->
                        </div>
                        <!-- TIPO DE VENTA -->
                        <details class="section-details">
                            <summary
                                class="section-summary section-summary-primary"
                            >
                                <span class="section-summary-icon"
                                    ><i class="fas fa-file-invoice-dollar"></i
                                ></span>
                                <span class="flex-grow-1"
                                    ><strong class="d-block"
                                        >Tipo de venta</strong
                                    ><small
                                        >Define cómo se registrará la
                                        venta</small
                                    ></span
                                >
                                <span class="badge section-summary-value">
                                    {{
                                        tipo_ventas.find(
                                            (item) =>
                                                item.value === form.tipo_venta,
                                        )?.label || "Sin seleccionar"
                                    }}
                                </span>
                                <i
                                    class="fas fa-chevron-down section-arrow"
                                ></i>
                            </summary>
                            <div class="px-3 py-3">
                                <el-radio-group
                                    v-model="form.tipo_venta"
                                    class="row g-2 w-100"
                                    @change="cambiarTipoVenta"
                                >
                                    <div
                                        v-for="item in tipo_ventas"
                                        :key="item.value"
                                        class="col-12 col-sm-6"
                                    >
                                        <div
                                            class="border rounded p-2 h-100 sale-type-option cursor-pointer"
                                            :class="{
                                                'sale-type-selected':
                                                    form.tipo_venta ===
                                                    item.value,
                                            }"
                                            @click="
                                                form.tipo_venta = item.value
                                            "
                                        >
                                            <div
                                                class="d-flex align-items-center justify-content-between"
                                            >
                                                <i
                                                    :class="item.icon"
                                                    class="text-primary"
                                                ></i>
                                                <i
                                                    v-if="
                                                        form.tipo_venta ===
                                                        item.value
                                                    "
                                                    class="fas fa-check-circle text-primary"
                                                ></i>
                                                <i
                                                    v-else
                                                    class="far fa-circle text-muted"
                                                ></i>
                                            </div>
                                            <div class="fw-bold small mt-2">
                                                {{ item.label }}
                                            </div>
                                            <small class="text-muted">{{
                                                item.value === "contado"
                                                    ? "Pago inmediato"
                                                    : "Pago pendiente o en cuotas"
                                            }}</small>
                                        </div>
                                    </div>
                                </el-radio-group>
                            </div>
                        </details>

                        <!-- DESCUENTO -->
                        <details class="section-details">
                            <summary
                                class="section-summary section-summary-discount"
                            >
                                <span class="section-summary-icon"
                                    ><i class="fas fa-tag"></i
                                ></span>
                                <span class="flex-grow-1"
                                    ><strong class="d-block">Descuento</strong
                                    ><small
                                        >Ajusta el importe final de la
                                        venta</small
                                    ></span
                                >
                                <span class="badge section-summary-value"
                                    >Bs.
                                    {{
                                        Number(descuentoVenta || 0).toFixed(2)
                                    }}</span
                                >
                                <i
                                    class="fas fa-chevron-down section-arrow"
                                ></i>
                            </summary>
                            <div class="px-3 py-2">
                                <div class="discount-total-row mb-0">
                                    <span>
                                        <i class="fas fa-tags me-2"></i>
                                        Descuentos de conceptos
                                    </span>
                                    <strong class="text-discount">
                                        -Bs.
                                        {{
                                            form.venta_detalles
                                                .reduce(
                                                    (total, item) =>
                                                        total +
                                                        Number(
                                                            item.tm_descuento_uni ||
                                                                0,
                                                        ) *
                                                            Number(
                                                                item.cantidad,
                                                            ),
                                                    0,
                                                )
                                                .toFixed(2)
                                        }}
                                    </strong>
                                </div>

                                <label
                                    for="descuento"
                                    class="form-label small fw-bold"
                                    >Descuento final de venta</label
                                >
                                <div class="input-group">
                                    <span class="input-group-text">Bs.</span>
                                    <input
                                        id="descuento"
                                        type="number"
                                        class="form-control"
                                        v-model.number="form.descuento"
                                        min="0"
                                        step="0.01"
                                        placeholder="0.00"
                                        @keyup="aplicarDescuentosTotal"
                                        @change="aplicarDescuentosTotal"
                                    />
                                </div>
                                <small class="text-muted d-block mt-1 text-xs"
                                    >Este descuento se aplica después de los
                                    descuentos propios de cada concepto.</small
                                >
                            </div>
                        </details>

                        <!-- MÉTODOS DE PAGO -->
                        <details class="section-details">
                            <summary
                                class="section-summary section-summary-success"
                            >
                                <span class="section-summary-icon">
                                    <i class="fas fa-credit-card"></i>
                                </span>

                                <span class="flex-grow-1">
                                    <strong class="d-block">
                                        Métodos de pago
                                    </strong>

                                    <small>
                                        Selecciona cómo se realizará el pago
                                    </small>
                                </span>

                                <!-- RESUMEN DE MÉTODOS Y MONTO PAGADO -->
                                <el-popover
                                    placement="top"
                                    width="280"
                                    trigger="hover"
                                >
                                    <div class="payment-popover">
                                        <div class="fw-bold small mb-2">
                                            Métodos asignados
                                        </div>

                                        <div
                                            v-if="
                                                metodosPagoSeleccionados.length ===
                                                0
                                            "
                                            class="text-muted small"
                                        >
                                            No hay métodos seleccionados.
                                        </div>

                                        <div v-else>
                                            <div
                                                v-for="metodo in metodosPagoSeleccionados"
                                                :key="metodo.metodo_pago_id"
                                                class="payment-popover-item"
                                            >
                                                <span class="text-truncate">
                                                    {{
                                                        obtenerNombreMetodoPago(
                                                            metodo.metodo_pago_id,
                                                        )
                                                    }}
                                                </span>

                                                <strong>
                                                    Bs.
                                                    {{
                                                        Number(
                                                            metodo.monto || 0,
                                                        ).toFixed(2)
                                                    }}
                                                </strong>
                                            </div>

                                            <div class="payment-popover-total">
                                                <span>Total pagado</span>

                                                <strong>
                                                    Bs.
                                                    {{
                                                        totalMontoMetodosPago.toFixed(
                                                            2,
                                                        )
                                                    }}
                                                </strong>
                                            </div>

                                            <div
                                                v-if="saldoVenta > 0"
                                                class="payment-popover-balance"
                                            >
                                                <span>Saldo restante</span>

                                                <strong>
                                                    Bs.
                                                    {{ saldoVenta.toFixed(2) }}
                                                </strong>
                                            </div>
                                        </div>
                                    </div>

                                    <template #reference>
                                        <span
                                            class="badge section-summary-value payment-summary-badge"
                                        >
                                            {{
                                                metodosPagoSeleccionados.length
                                            }}
                                        </span>
                                    </template>
                                </el-popover>

                                <i
                                    class="fas fa-chevron-down section-arrow"
                                ></i>
                            </summary>

                            <div class="px-3 py-3">
                                <el-checkbox-group
                                    v-model="form.venta_metodos_ids"
                                    class="w-100"
                                >
                                    <div
                                        v-for="metodo_pago in metodo_pagos"
                                        :key="metodo_pago.id"
                                        class="border rounded p-2 mb-2 payment-option"
                                        :class="{
                                            'payment-selected':
                                                form.venta_metodos_ids.includes(
                                                    metodo_pago.id,
                                                ),
                                        }"
                                        :aria-pressed="
                                            form.venta_metodos_ids.includes(
                                                metodo_pago.id,
                                            )
                                        "
                                        @click="
                                            toggleMetodoPago(metodo_pago.id)
                                        "
                                    >
                                        <div
                                            class="d-flex align-items-center gap-2"
                                        >
                                            <div class="payment-icon">
                                                <i
                                                    :class="metodo_pago.icon"
                                                ></i>
                                            </div>

                                            <div
                                                class="flex-grow-1 min-width-0"
                                            >
                                                <div class="fw-bold small">
                                                    {{ metodo_pago.nombre }}
                                                </div>

                                                <small
                                                    class="text-muted text-truncate d-block"
                                                >
                                                    {{
                                                        metodo_pago.descripcion
                                                    }}
                                                </small>
                                            </div>

                                            <!-- Checkbox vinculado al grupo,
                         pero oculto visualmente -->
                                            <el-checkbox
                                                class="payment-checkbox-hidden"
                                                :value="metodo_pago.id"
                                                @click.stop
                                            />

                                            <i
                                                v-if="
                                                    form.venta_metodos_ids.includes(
                                                        metodo_pago.id,
                                                    )
                                                "
                                                class="fas fa-check-circle payment-check-icon"
                                            ></i>
                                        </div>

                                        <!-- MONTO DEL MÉTODO -->
                                        <div
                                            v-if="
                                                form.venta_metodos_ids.includes(
                                                    metodo_pago.id,
                                                )
                                            "
                                            class="mt-2"
                                            @click.stop
                                        >
                                            <el-input
                                                type="number"
                                                min="0"
                                                step="0.01"
                                                placeholder="Monto pagado"
                                                :model-value="
                                                    obtenerMontoMetodo(
                                                        metodo_pago.id,
                                                    )
                                                "
                                                @update:model-value="
                                                    actualizarMontoMetodo(
                                                        metodo_pago.id,
                                                        $event,
                                                    )
                                                "
                                            >
                                                <template #prepend>
                                                    Bs.
                                                </template>
                                            </el-input>
                                        </div>
                                    </div>
                                </el-checkbox-group>
                            </div>
                        </details>

                        <!-- TOTALES -->
                        <div class="p-3 bg-light">
                            <div
                                class="d-flex justify-content-between mb-2 small"
                            >
                                <span class="text-muted"
                                    ><i class="fas fa-calculator me-2"></i
                                    >Subtotal</span
                                >
                                <strong
                                    >Bs. {{ subTotalVenta.toFixed(2) }}</strong
                                >
                            </div>
                            <div
                                class="d-flex justify-content-between mb-2 small"
                            >
                                <span class="text-muted"
                                    ><i class="fas fa-tag me-2"></i
                                    >Descuento</span
                                >
                                <strong class="text-discount"
                                    >Bs.
                                    {{
                                        Number(form.descuento || 0).toFixed(2)
                                    }}</strong
                                >
                            </div>
                            <hr />
                            <div
                                class="d-flex justify-content-between align-items-center"
                            >
                                <span class="fw-bold text-total"
                                    ><i class="fas fa-shopping-cart me-2"></i
                                    >Total</span
                                >
                                <strong class="fs-4 text-total"
                                    >Bs. {{ totalVenta.toFixed(2) }}</strong
                                >
                            </div>
                            <div
                                class="d-flex justify-content-between mt-2 small"
                            >
                                <span class="text-balance"
                                    ><i class="fas fa-wallet me-2"></i>Saldo
                                    pendiente</span
                                >
                                <strong class="text-balance fs-7"
                                    >Bs. {{ saldoVenta.toFixed(2) }}</strong
                                >
                            </div>
                        </div>

                        <!-- ACCIONES -->
                        <div class="card-footer bg-white p-3">
                            <button
                                type="button"
                                class="btn btn-primary btn-lg w-100"
                                :disabled="enviando"
                                @click.prevent="enviarFormulario"
                                v-html="textBtn"
                            ></button>
                            <button
                                type="button"
                                class="btn btn-light w-100 mt-2"
                                @click="cancelarVenta"
                                v-html="txtBtnCancelar"
                            ></button>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </form>
</template>
<style scoped src="@/assets/css/venta.css"></style>
