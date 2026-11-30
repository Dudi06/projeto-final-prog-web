<template>
  <div class="inline-flex items-center gap-1">
    <button
      type="button"
      class="stepper-botao"
      aria-label="Diminuir quantidade"
      :disabled="modelValue <= min"
      @click="alterar(-1)"
    >
      -
    </button>

    <span class="stepper-valor" aria-live="polite">{{ modelValue }}</span>

    <button
      type="button"
      class="stepper-botao"
      aria-label="Aumentar quantidade"
      :disabled="modelValue >= max"
      @click="alterar(1)"
    >
      +
    </button>
  </div>
</template>

<script>
// Seletor de quantidade com - e +. Usado com v-model.
export default {
  name: 'QuantidadeStepper',
  props: {
    modelValue: { type: Number, default: 1 },
    min: { type: Number, default: 1 },
    max: { type: Number, default: 99 }
  },
  emits: ['update:modelValue'],
  methods: {
    alterar(passo) {
      const novo = Math.min(this.max, Math.max(this.min, this.modelValue + passo))
      if (novo !== this.modelValue) this.$emit('update:modelValue', novo)
    }
  }
}
</script>

<style scoped>
.stepper-botao {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 1.1rem;
  height: 1.1rem;
  border: 1px solid #9ca3af;
  border-radius: 9999px;
  background: #ffffff;
  color: #374151;
  font-size: 0.75rem;
  line-height: 1;
  cursor: pointer;
}

.stepper-botao:disabled {
  opacity: 0.4;
  cursor: not-allowed;
}

.stepper-valor {
  min-width: 1.5rem;
  padding: 0 0.25rem;
  border: 1px solid #9ca3af;
  border-radius: 0.25rem;
  background: #ffffff;
  font-size: 0.7rem;
  text-align: center;
}
</style>
