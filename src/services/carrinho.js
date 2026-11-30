// Carrinho mínimo guardado no localStorage, para os botões "Comprar" e "Adicionar ao carrinho"
// da vitrine funcionarem. Cada item: { id, nome, preco, quantidade }.
// A tela de carrinho pode ler a lista com getCarrinho().

const KEY = 'carrinho'

export function getCarrinho() {
  try {
    const raw = localStorage.getItem(KEY)
    return raw ? JSON.parse(raw) : []
  } catch (error) {
    console.warn('Carrinho ilegível, reiniciando:', error)
    return []
  }
}

function salvar(itens) {
  localStorage.setItem(KEY, JSON.stringify(itens))
}

export function totalDeItens() {
  return getCarrinho().reduce((soma, item) => soma + item.quantidade, 0)
}

// Soma a quantidade se o produto já estiver no carrinho. Devolve o total de itens.
export function adicionarAoCarrinho({ id, nome, preco }, quantidade = 1) {
  const itens = getCarrinho()
  const existente = itens.find((item) => item.id === id)

  if (existente) {
    existente.quantidade += quantidade
    existente.preco = preco
  } else {
    itens.push({ id, nome, preco, quantidade })
  }

  salvar(itens)
  return totalDeItens()
}

export function limparCarrinho() {
  localStorage.removeItem(KEY)
}
