import axios from 'axios'

const api = axios.create({ baseURL: '/api' })

// ---------- Opções dos filtros da vitrine ----------

export const TIPOS_CARTA = [
  { valor: 'armadilha', label: 'Armadilha' },
  { valor: 'counter', label: 'Counter' },
  { valor: 'magica', label: 'Mágica' },
  { valor: 'monstro', label: 'Monstro' },
  { valor: 'skill', label: 'Skill Card' },
  { valor: 'token', label: 'Token' }
]

// min é inclusivo e max é exclusivo
export const FAIXAS_PRECO = [
  { valor: 'f1', label: 'R$ 0 - R$ 0,50', min: 0, max: 0.5 },
  { valor: 'f2', label: 'R$ 0,50 - R$ 2,00', min: 0.5, max: 2 },
  { valor: 'f3', label: 'R$ 2,00 - R$ 10,00', min: 2, max: 10 },
  { valor: 'f4', label: 'R$ 10,00 - R$ 20,00', min: 10, max: 20 },
  { valor: 'f5', label: 'R$ 20,00 - ∞', min: 20, max: Infinity }
]

// ---------- Regras de apresentação ----------

// A tabela card tem 5 colunas de preço. A vitrine usa a primeira que estiver
// preenchida, nesta ordem. Para trocar o preço de referência, basta mudar a ordem.
const CAMPOS_PRECO = [
  'tcgplayer_price',
  'cardmarket_price',
  'ebay_price',
  'amazon_price',
  'coolstuffinc_price'
]

export function precoDaCarta(card) {
  for (const campo of CAMPOS_PRECO) {
    const valor = Number(card[campo])
    if (card[campo] != null && !Number.isNaN(valor) && valor > 0) return valor
  }
  return null
}

const formatadorBRL = new Intl.NumberFormat('pt-BR', { style: 'currency', currency: 'BRL' })

export function formatarPreco(valor) {
  return formatadorBRL.format(valor)
}

// Uma carta pode estar em mais de uma categoria (ex.: Counter também é Armadilha)
export function categoriasDaCarta(card) {
  const tipo = (card.type || '').toLowerCase()
  const raca = (card.race || '').toLowerCase()
  const categorias = []

  if (tipo.includes('monster')) categorias.push('monstro')
  if (tipo.includes('spell')) categorias.push('magica')
  if (tipo.includes('trap')) {
    categorias.push('armadilha')
    if (raca === 'counter') categorias.push('counter')
  }
  if (tipo.includes('skill')) categorias.push('skill')
  if (tipo.includes('token')) categorias.push('token')

  return categorias
}

// "Millennium Rare - (SBC1)": raridade do vínculo + código da edição (cardset)
function textoEdicao(vinculo, codigoDaEdicao) {
  if (!vinculo) return ''
  const codigo = codigoDaEdicao || vinculo.set_code
  if (vinculo.set_rarity && codigo) return `${vinculo.set_rarity} - (${codigo})`
  return vinculo.set_rarity || (codigo ? `(${codigo})` : '')
}

// ---------- Carga de dados ----------

/**
 * Busca cartas, edições (cardsets), vínculos (card_cardset) e vendas (venda_card)
 * e devolve a lista pronta para a vitrine.
 *
 * - /cards é obrigatório: se falhar, a exceção sobe para a tela mostrar o erro.
 * - edições/vínculos e vendas são opcionais: se falharem, a vitrine continua
 *   funcionando sem essas informações.
 *
 * Nenhuma imagem é guardada no banco: `imagem` fica null e o CardImagem mostra um espaço reservado.
 */
export async function carregarVitrine() {
  const { data: cards } = await api.get('/cards')

  let edicoes = []
  let vinculos = []
  let edicoesDisponiveis = true
  try {
    const [sets, links] = await Promise.all([api.get('/cardsets'), api.get('/card-cardsets')])
    edicoes = sets.data
    vinculos = links.data
  } catch (error) {
    console.warn('Edições indisponíveis:', error)
    edicoesDisponiveis = false
  }

  const vendidosPorCarta = new Map()
  try {
    const { data: vendas } = await api.get('/venda-cards')
    for (const v of vendas) {
      vendidosPorCarta.set(v.card_id, (vendidosPorCarta.get(v.card_id) || 0) + (Number(v.quantidade) || 0))
    }
  } catch (error) {
    console.warn('Vendas indisponíveis (ordem original mantida):', error)
  }

  const codigoPorEdicao = new Map(edicoes.map((e) => [e.id, e.set_code]))

  const vinculosPorCarta = new Map()
  for (const v of vinculos) {
    if (!vinculosPorCarta.has(v.card_id)) vinculosPorCarta.set(v.card_id, [])
    vinculosPorCarta.get(v.card_id).push(v)
  }

  const produtos = cards.map((c) => {
    const vinculosDaCarta = vinculosPorCarta.get(c.id) || []
    const primeiro = vinculosDaCarta[0]

    return {
      id: c.id,
      nome: c.nome,
      subtitulo: c.humanReadableCardType || c.type || '',
      edicao: textoEdicao(primeiro, primeiro ? codigoPorEdicao.get(primeiro.cardset_id) : null),
      preco: precoDaCarta(c),
      categorias: categoriasDaCarta(c),
      edicoesIds: vinculosDaCarta.map((v) => v.cardset_id),
      vendidos: vendidosPorCarta.get(c.id) || 0,
      imagem: null
    }
  })

  // Mais vendidos primeiro. O sort é estável: sem vendas, vale a ordem original.
  produtos.sort((a, b) => b.vendidos - a.vendidos)

  const opcoesEdicao = edicoes
    .map((e) => ({ valor: e.id, label: e.set_name }))
    .sort((a, b) => (a.label || '').localeCompare(b.label || ''))

  return { produtos, opcoesEdicao, edicoesDisponiveis }
}

// OR dentro de cada grupo de filtro, AND entre os grupos
export function filtrarProdutos(produtos, { tipos, edicoes, precos }) {
  return produtos.filter((p) => {
    if (tipos.length && !tipos.some((t) => p.categorias.includes(t))) return false

    if (edicoes.length && !edicoes.some((id) => p.edicoesIds.includes(id))) return false

    if (precos.length) {
      if (p.preco === null) return false
      const dentro = FAIXAS_PRECO.some(
        (f) => precos.includes(f.valor) && p.preco >= f.min && p.preco < f.max
      )
      if (!dentro) return false
    }

    return true
  })
}
