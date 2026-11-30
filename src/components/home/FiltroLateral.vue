<template>
  <aside class="filtro-lateral" aria-label="Filtros">
    <div class="bg-[#d6d6d6] px-4 py-3">
      <h2 class="m-0 text-sm font-semibold text-neutral-600">Categorias</h2>
    </div>

    <template v-for="(grupo, indice) in grupos" :key="grupo.chave">
      <hr v-if="indice > 0" class="mx-4 my-0 border-0 border-t border-neutral-300" />
      <FiltroGrupo
        :chave="grupo.chave"
        :titulo="grupo.titulo"
        :opcoes="grupo.opcoes"
        :rolavel="grupo.rolavel"
        :modelValue="modelValue[grupo.chave] || []"
        @update:modelValue="alterar(grupo.chave, $event)"
      />
    </template>

    <div class="h-8 bg-[#d6d6d6]" />
  </aside>
</template>

<script>
import FiltroGrupo from '@/components/home/FiltroGrupo.vue'

// Barra lateral de filtros. v-model é um objeto { [chave do grupo]: [valores marcados] }.
// grupos: [{ chave, titulo, opcoes: [{ valor, label }], rolavel? }]
export default {
  name: 'FiltroLateral',
  components: { FiltroGrupo },
  props: {
    grupos: { type: Array, default: () => [] },
    modelValue: { type: Object, default: () => ({}) }
  },
  emits: ['update:modelValue'],
  methods: {
    alterar(chave, valores) {
      this.$emit('update:modelValue', { ...this.modelValue, [chave]: valores })
    }
  }
}
</script>

<style scoped>
.filtro-lateral {
  background-color: #e6e6e6;
  box-shadow: 0 1px 3px rgba(0, 0, 0, 0.15);
  clip-path: polygon(
    0 0,
    calc(100% - 1rem) 0,
    100% 1rem,
    100% calc(100% - 1rem),
    calc(100% - 1rem) 100%,
    0 100%
  );
}
</style>
