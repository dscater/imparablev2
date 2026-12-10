<script setup>
import { onBeforeMount, onBeforeUnmount, onMounted } from "vue";
import { useAppStore } from "@/stores/aplicacion/appStore";
import { useConfiguracionStore } from "@/stores/configuracion/configuracionStore";
const configuracionStore = useConfiguracionStore();
const appStore = useAppStore();

onMounted(() => {});

onBeforeMount(async () => {});

onBeforeUnmount(() => {});
</script>
<template>
    <div>
        <slot />
    </div>
</template>
<style scoped>
.content-login {
    position: relative;
    z-index: 2;
    min-height: 100vh;
}
</style>
