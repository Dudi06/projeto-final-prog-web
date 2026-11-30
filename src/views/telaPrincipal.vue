<template>
  <div class="tela-principal">
    <HomeBanner />

    <div class="mx-auto flex max-w-6xl flex-col gap-8 px-4 py-10 md:flex-row">
      <FiltroLateral v-model="filtros" :grupos="grupos" class="md:w-56 md:shrink-0 md:self-start" />

      <section class="min-w-0 flex-1" aria-label="Produtos">
        <AppSectionTitle titulo="Mais Vendidos" />

        <Message v-if="aviso" severity="success" class="mt-4" :closable="false">{{ aviso }}</Message>

        <p v-if="carregando" class="mt-10 text-center text-neutral-600">
          <i class="pi pi-spin pi-spinner mr-2" />Carregando produtos...
        </p>

        <div v-else-if="erro" class="mt-6 flex flex-col items-start gap-3">
          <Message severity="error" :closable="false">{{ erro }}</Message>
          <AppButton label="Tentar novamente" outlined @click="carregar" />
        </div>

        <div v-else-if="!produtosFiltrados.length" class="mt-10 text-center text-neutral-600">
          <p v-if="!produtos.length">Nenhum produto cadastrado ainda.</p>
          <template v-else>
            <p>Nenhuma carta encontrada com esses filtros.</p>
            <AppButton label="Limpar filtros" outlined @click="limparFiltros" />
          </template>
        </div>

        <template v-else>
          <div class="mt-6 grid grid-cols-1 gap-6 sm:grid-cols-2 lg:grid-cols-3">
            <CardProduto
              v-for="(produto, indice) in produtosVisiveis"
              :key="produto.id"
              :nome="produto.nome"
              :subtitulo="produto.subtitulo"
              :edicao="produto.edicao"
              :preco="produto.preco"
              :imagem="produto.imagem"
              :variante="indice < QTD_DESTAQUES ? 'destaque' : 'completo'"
              @comprar="comprar(produto, $event)"
              @adicionar="adicionar(produto, $event)"
              @ver-edicoes="verEdicoes(produto)"
            />
          </div>

          <div v-if="temMais" class="mt-10 flex justify-center">
            <AppButton label="VER MAIS" class="px-12" @click="verMais" />
          </div>
        </template>
      </section>
    </div>
  </div>
</template>

<script>
import Message from 'primevue/message'
import AppButton from '@/components/AppButton.vue'
import AppSectionTitle from '@/components/AppSectionTitle.vue'
import HomeBanner from '@/components/home/HomeBanner.vue'
import FiltroLateral from '@/components/home/FiltroLateral.vue'
import CardProduto from '@/components/produtos/CardProduto.vue'
import {
  TIPOS_CARTA,
  FAIXAS_PRECO,
  carregarVitrine,
  filtrarProdutos
} from '@/services/produtos'
import { adicionarAoCarrinho } from '@/services/carrinho'

const POR_PAGINA = 9 // 3 destaques + 2 fileiras de 3
const QTD_DESTAQUES = 3
const FILTROS_VAZIOS = () => ({ tipos: [], edicoes: [], precos: [] })

export default {
  name: 'telaPrincipal',
  components: { Message, AppButton, AppSectionTitle, HomeBanner, FiltroLateral, CardProduto },
  data() {
    return {
      QTD_DESTAQUES,
      produtos: [],
      opcoesEdicao: [],
      edicoesDisponiveis: true,
      carregando: true,
      erro: '',
      aviso: '',
      filtros: FILTROS_VAZIOS(),
      visiveis: POR_PAGINA,
      temporizadorAviso: null
    }
  },
  computed: {
    grupos() {
      const grupos = [{ chave: 'tipos', titulo: 'Tipo Carta', opcoes: TIPOS_CARTA }]
      // O filtro de edição depende de card_cardset: some se a API não conseguir lê-la
      if (this.edicoesDisponiveis && this.opcoesEdicao.length) {
        grupos.push({ chave: 'edicoes', titulo: 'Edição', opcoes: this.opcoesEdicao, rolavel: true })
      }
      grupos.push({ chave: 'precos', titulo: 'Preço', opcoes: FAIXAS_PRECO })
      return grupos
    },
    produtosFiltrados() {
      return filtrarProdutos(this.produtos, this.filtros)
    },
    produtosVisiveis() {
      return this.produtosFiltrados.slice(0, this.visiveis)
    },
    temMais() {
      return this.visiveis < this.produtosFiltrados.length
    }
  },
  watch: {
    // mudou o filtro: volta para a primeira página
    filtros: {
      deep: true,
      handler() {
        this.visiveis = POR_PAGINA
      }
    }
  },
  created() {
    this.carregar()
  },
  beforeUnmount() {
    clearTimeout(this.temporizadorAviso)
  },
  methods: {
    async carregar() {
      this.carregando = true
      this.erro = ''
      try {
        const vitrine = await carregarVitrine()
        this.produtos = vitrine.produtos
        this.opcoesEdicao = vitrine.opcoesEdicao
        this.edicoesDisponiveis = vitrine.edicoesDisponiveis
      } catch (error) {
        console.error('Erro ao carregar a vitrine:', error)
        this.erro = error.response
          ? `Não foi possível carregar os produtos (HTTP ${error.response.status}).`
          : 'Não foi possível carregar os produtos: sem conexão com o servidor.'
      } finally {
        this.carregando = false
      }
    },
    verMais() {
      this.visiveis += POR_PAGINA
    },
    limparFiltros() {
      this.filtros = FILTROS_VAZIOS()
    },
    registrar(produto, quantidade) {
      adicionarAoCarrinho({ id: produto.id, nome: produto.nome, preco: produto.preco }, quantidade)
    },
    comprar(produto, quantidade) {
      this.registrar(produto, quantidade)
      this.$router.push('/carrinho')
    },
    adicionar(produto, quantidade) {
      this.registrar(produto, quantidade)
      this.aviso = `${quantidade}x "${produto.nome}" adicionado ao carrinho.`
      clearTimeout(this.temporizadorAviso)
      this.temporizadorAviso = setTimeout(() => {
        this.aviso = ''
      }, 3500)
    },
    verEdicoes(produto) {
      this.$router.push({ path: '/produto', query: { busca: produto.nome } })
    }
  }
}
</script>