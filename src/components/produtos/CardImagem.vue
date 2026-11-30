<template>
  <div class="card-imagem-area">
    <img
      v-if="src && !falhou"
      :src="src"
      :alt="alt"
      class="card-imagem"
      loading="lazy"
      @error="falhou = true"
    />

    <div v-else class="card-imagem card-imagem-vazia" role="img" :aria-label="`Sem imagem: ${alt}`">
      <i class="pi pi-image" />
    </div>
  </div>
</template>

<script>
// Área cinza com a imagem da carta. Sem imagem (ou se ela falhar ao carregar),
// mostra um espaço reservado com a mesma proporção.
export default {
  name: 'CardImagem',
  props: {
    src: { type: String, default: null },
    alt: { type: String, default: '' }
  },
  data() {
    return { falhou: false }
  },
  watch: {
    src() {
      this.falhou = false
    }
  }
}
</script>

<style scoped>
.card-imagem-area {
  display: flex;
  justify-content: center;
  padding: 0.9rem 0;
  background-color: #d9d9d9;
}

.card-imagem {
  width: 42%;
  min-width: 5.5rem;
  aspect-ratio: 59 / 86;
  object-fit: cover;
  box-shadow: 0 2px 6px rgba(0, 0, 0, 0.35);
}

.card-imagem-vazia {
  display: flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(160deg, #3b2a1a, #1f2d4a);
  color: #cbd5e1;
  font-size: 1.75rem;
}
</style>
