import { useForm } from "@inertiajs/vue3";
import { onMounted, ref } from "vue";

export const useCajas = () => {
    const initialState = {
        id: 0,
        sucursal_id: "",
        nombre: "",
        descripcion: "",
        status: false,
        _method: "POST",
    };

    const form = useForm({ ...initialState });

    const setCaja = (item = null) => {
        form.clearErrors();
        form.reset();
        Object.assign(form, item);
        form._method = "PUT";
    };

    const limpiarCaja = () => {
        form.clearErrors();
        form.reset();
        form.defaults({ ...initialState });
    };

    onMounted(() => {});

    return {
        form,
        setCaja,
        limpiarCaja,
    };
};
