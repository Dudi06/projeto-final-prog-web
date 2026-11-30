<template>
  <div class="section-title">
    <h2 class="text-lg font-semibold text-white">{{ titulo }}</h2>
  </div>
</template>

<script>
// Faixa vermelha de título de seção, com o canto superior direito cortado.
export default {
  name: 'AppSectionTitle',
  props: {
    titulo: { type: String, required: true }
  }
}
</script>

<style scoped>
.section-title {
  padding: 0.75rem 1.25rem;
  background-color: #7f0f0a;
  clip-path: polygon(0 0, calc(100% - 1.25rem) 0, 100% 1.25rem, 100% 100%, 0 100%);
}

.section-title h2 {
  margin: 0;
}
</style>
