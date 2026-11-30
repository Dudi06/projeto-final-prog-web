<template>
  <article class="flex flex-col bg-[#ebebeb] shadow-md">
    <CardImagem :src="imagem" :alt="nome" />

    <div class="flex flex-col items-center gap-1 px-3 pb-4 pt-3 text-center">
      <h3 class="m-0 text-sm font-bold text-neutral-800">{{ nome }}</h3>
      <p v-if="subtitulo" class="m-0 text-[11px] text-neutral-500">{{ subtitulo }}</p>
      <p v-if="edicao" class="m-0 text-[11px] text-neutral-700">{{ edicao }}</p>

      <!-- Variante destaque: só o botão COMPRAR -->
      <AppButton
        v-if="variante === 'destaque'"
        label="COMPRAR"
        size="small"
        class="mt-2"
        :disabled="semPreco"
        @click="$emit('comprar', 1)"
      />

      <!-- Variante completa: quantidade, preço, ver edições e carrinho -->
      <template v-else>
        <div class="mt-2 flex items-center gap-3">
          <QuantidadeStepper v-model="quantidade" />
          <span v-if="!semPreco" class="text-base font-bold text-green-700">{{ precoFormatado }}</span>
          <span v-else class="text-xs italic text-neutral-500">Sem preço</span>
        </div>

        <div class="mt-2 flex items-center gap-2">
          <AppButton label="Ver + Edições" size="small" @click="$emit('ver-edicoes')" />
          <Button
            icon="pi pi-shopping-cart"
            size="small"
            outlined
            aria-label="Adicionar ao carrinho"
            :disabled="semPreco"
            @click="$emit('adicionar', quantidade)"
          />
        </div>
      </template>
    </div>
  </article>
</template>

<script>
import Button from 'primevue/button'
import AppButton from '@/components/AppButton.vue'
import CardImagem from '@/components/produtos/CardImagem.vue'
import QuantidadeStepper from '@/components/produtos/QuantidadeStepper.vue'
import { formatarPreco } from '@/services/produtos'

// Card de produto da vitrine. Só apresentação: quem usa decide o que cada evento faz.
// variante: 'destaque' (só COMPRAR) ou 'completo' (quantidade, preço, ver edições, carrinho).
export default {
  name: 'CardProduto',
  components: { Button, AppButton, CardImagem, QuantidadeStepper },
  props: {
    nome: { type: String, required: true },
    subtitulo: { type: String, default: '' },
    edicao: { type: String, default: '' },
    preco: { type: Number, default: null },
    imagem: { type: String, default: null },
    variante: {
      type: String,
      default: 'completo',
      validator: (valor) => ['destaque', 'completo'].includes(valor)
    }
  },
  emits: ['comprar', 'adicionar', 'ver-edicoes'],
  data() {
    return { quantidade: 1 }
  },
  computed: {
    semPreco() {
      return this.preco === null
    },
    precoFormatado() {
      return this.semPreco ? '' : formatarPreco(this.preco)
    }
  }
}
</script>
