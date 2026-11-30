<template>
  <section class="banner" aria-label="Destaques">
    <Carousel
      :value="slides"
      :numVisible="1"
      :numScroll="1"
      circular
      :autoplayInterval="intervaloAutoplay"
      :showNavigators="slides.length > 1"
      :showIndicators="slides.length > 1"
      class="banner-carousel"
    >
      <template #item="{ data }">
        <div class="banner-slide">
          <img :src="data.src" :alt="data.alt" class="banner-imagem" draggable="false" />
        </div>
      </template>
    </Carousel>
  </section>
</template>

<script>
import Carousel from 'primevue/carousel'
import slide0 from '@/assets/banners/carrossel0.png'
import slide1 from '@/assets/banners/carrossel1.png'
import slide2 from '@/assets/banners/carrossel2.png'

// Banner da página inicial: carrossel do PrimeVue com uma imagem por slide.
// slides: [{ src, alt }]. intervalo: tempo entre slides, em ms (0 desliga a troca automática).
export default {
  name: 'HomeBanner',
  components: { Carousel },
  props: {
    slides: {
      type: Array,
      default: () => [
        { src: slide0, alt: 'Nova coleção disponível! Desperte o seu duelista interior! Yu-Gi-Oh!' },
        { src: slide1, alt: 'Yu-Gi-Oh! Chaos Origins: produtos disponíveis' },
        { src: slide2, alt: 'Yu-Gi-Oh! Beyond the Brave' }
      ]
    },
    intervalo: { type: Number, default: 5000 }
  },
  data() {
    return { reduzirMovimento: false }
  },
  computed: {
    // Respeita a preferência do sistema por menos animação: sem troca automática
    intervaloAutoplay() {
      return this.reduzirMovimento ? 0 : this.intervalo
    }
  },
  created() {
    if (typeof window !== 'undefined' && window.matchMedia) {
      this.reduzirMovimento = window.matchMedia('(prefers-reduced-motion: reduce)').matches
    }
  }
}
</script>

<style scoped>
.banner {
  border-bottom: 4px solid #2563eb;
  background-color: #1a0a0a;
}

.banner-carousel {
  position: relative;
  max-width: 1600px;
  margin: 0 auto;
}

/* As imagens têm proporções diferentes (de 2,5:1 a 3,06:1).
   Um quadro único evita que a página "pule" a cada troca de slide. */
.banner-slide {
  aspect-ratio: 2.8 / 1;
  overflow: hidden;
}

.banner-imagem {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: cover;
  object-position: center;
  user-select: none;
}

/* Setas sobre a imagem, em vez de ocupar uma coluna ao lado dela */
.banner-carousel :deep(.p-carousel-content) {
  position: relative;
}

.banner-carousel :deep(.p-carousel-prev-button),
.banner-carousel :deep(.p-carousel-next-button) {
  position: absolute;
  top: 50%;
  z-index: 2;
  transform: translateY(-50%);
  background-color: rgba(0, 0, 0, 0.45) !important;
  border-color: transparent !important;
  color: #ffffff !important;
}

.banner-carousel :deep(.p-carousel-prev-button) {
  left: 0.75rem;
}

.banner-carousel :deep(.p-carousel-next-button) {
  right: 0.75rem;
}

.banner-carousel :deep(.p-carousel-prev-button:hover),
.banner-carousel :deep(.p-carousel-next-button:hover) {
  background-color: rgba(0, 0, 0, 0.7) !important;
}

/* Em telas pequenas as setas cobririam a arte: fica o gesto de deslizar e os indicadores */
@media (max-width: 640px) {
  .banner-carousel :deep(.p-carousel-prev-button),
  .banner-carousel :deep(.p-carousel-next-button) {
    display: none;
  }
}

/* Indicadores sobre a base da imagem */
.banner-carousel :deep(.p-carousel-indicator-list) {
  position: absolute;
  right: 0;
  bottom: 0.5rem;
  left: 0;
  z-index: 2;
  padding: 0;
}

/* Inativo: escuro com anel claro. Ativo: branco com anel escuro.
   Assim os dois ficam legíveis tanto sobre imagens escuras quanto claras. */
.banner-carousel :deep(.p-carousel-indicator-button) {
  background-color: rgba(0, 0, 0, 0.45);
  box-shadow: 0 0 0 1px rgba(255, 255, 255, 0.7);
}

.banner-carousel :deep(.p-carousel-indicator-active .p-carousel-indicator-button) {
  background-color: #ffffff;
  box-shadow: 0 0 0 1px rgba(0, 0, 0, 0.6);
}
</style>