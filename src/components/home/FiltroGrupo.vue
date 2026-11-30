<template>
  <div role="group" :aria-labelledby="`filtro-${chave}`" class="px-4 py-3">
    <h3 :id="`filtro-${chave}`" class="mb-2 mt-0 text-xs font-bold text-neutral-700">{{ titulo }}</h3>

    <ul class="m-0 list-none p-0" :class="{ 'filtro-rolavel': rolavel }">
      <li v-for="opcao in opcoes" :key="opcao.valor" class="mb-1.5 flex items-center gap-2">
        <Checkbox
          :modelValue="modelValue"
          :value="opcao.valor"
          :inputId="`filtro-${chave}-${opcao.valor}`"
          size="small"
          @update:modelValue="$emit('update:modelValue', $event)"
        />
        <label :for="`filtro-${chave}-${opcao.valor}`" class="cursor-pointer text-[11px] text-neutral-600">
          {{ opcao.label }}
        </label>
      </li>
    </ul>
  </div>
</template>

<script>
import Checkbox from 'primevue/checkbox'

// Um grupo de filtro (título + checkboxes). v-model é a lista de valores marcados.
// opcoes: [{ valor, label }]. rolavel: limita a altura e mostra barra de rolagem.
export default {
  name: 'FiltroGrupo',
  components: { Checkbox },
  props: {
    chave: { type: String, required: true },
    titulo: { type: String, required: true },
    opcoes: { type: Array, default: () => [] },
    modelValue: { type: Array, default: () => [] },
    rolavel: { type: Boolean, default: false }
  },
  emits: ['update:modelValue']
}
</script>

<style scoped>
.filtro-rolavel {
  max-height: 9.5rem;
  overflow-y: auto;
  padding-right: 0.25rem;
}
</style>
