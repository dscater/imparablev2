import { useForm } from "@inertiajs/vue3";
import { onMounted, ref } from "vue";
import { useDate } from "../useDate";

export const useInscripcions = () => {
    const initialState = {
        id: 0,
        sucursal_id: "",
        user_cliente_id: "",
        cliente_id: "",
        producto_id: "",
        venta_detalle_id: "",
        declaracion_jurada: "",
        fecha_inicio: useDate().getFechaActual(),
        estado: "",
        fecha_pausa: "",
        dias_pausa: "",
        justificacion_pausa: "",
        dias_restantes: "",
        fecha_fin: "",
        fecha: "",
        hora: "",
        user_id: "",
        user_pausa_id: "",
        status: "",
        cliente: null,
        producto: null,
        venta_detalle: null,
        _method: "POST",
    };

    const form = useForm({ ...initialState });

    const setInscripcion = (item = null) => {
        form.clearErrors();
        form.reset();
        Object.assign(form, item);
        form._method = "PUT";
    };

    const limpiarInscripcion = () => {
        form.clearErrors();
        form.reset();
        form.defaults({ ...initialState });
    };

    onMounted(() => {});

    return {
        form,
        setInscripcion,
        limpiarInscripcion,
    };
};
