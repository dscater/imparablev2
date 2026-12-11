import { useForm } from "@inertiajs/vue3";
import { onMounted, ref } from "vue";
import { useDate } from "../useDate";

export const useClienteServicios = () => {
    const initialState = {
        id: 0,
        cliente_id: "",
        producto_id: "",
        venta_detalle_id: "",
        fecha_inicio: useDate().getFechaActual(),
        fecha_fin: "",
        indefinido: "",
        sesiones_totales: "",
        sesiones_utilizadas: "",
        estado: "",
        observacion: "",
        fecha_registro: "",
        cliente: null,
        producto: null,
        venta_detalle: null,
        user_id: "",
        status: "",
        _method: "POST",
    };

    const form = useForm({ ...initialState });

    const setClienteServicio = (item = null) => {
        form.clearErrors();
        form.reset();
        Object.assign(form, item);
        form._method = "PUT";
    };

    const limpiarClienteServicio = () => {
        form.clearErrors();
        form.reset();
        form.defaults({ ...initialState });
    };

    onMounted(() => {});

    return {
        form,
        setClienteServicio,
        limpiarClienteServicio,
    };
};
