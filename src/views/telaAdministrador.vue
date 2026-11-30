<template>
  <div>
    <main class="max-w-5xl mx-auto p-6">
      <p v-if="erroGeral" class="text-red-600 mb-4">{{ erroGeral }}</p>
      <p v-if="avisoColecao" class="text-amber-700 mb-4">{{ avisoColecao }}</p>

      <!-- Painel 1: Usuários (API Spring Boot) -->
      <AppCrudTablePanel
        title="Adicionar/Editar/Deletar Dados de Usuários"
        add-button-label="Adicionar Novo Usuário"
        :items="users"
        :columns="userColumns"
        @add="abrirModalNovoUsuario"
        @edit="editarUsuario"
        @delete="deletarUsuario"
      />

      <!-- Painel 2: Produtos = cartas (tabela card) -->
      <AppCrudTablePanel
        title="Adicionar/Editar/Deletar Dados dos Produtos"
        add-button-label="Adicionar Novo Produto"
        search-placeholder="Busque por carta, tipo, raridade ou coleção"
        :items="products"
        :columns="colunasProdutos"
        @add="abrirModalNovoProduto"
        @edit="editarProduto"
        @delete="deletarProduto"
      />
    </main>

    <!-- Modal de Criar / Editar Usuário -->
    <UsuarioDialog
      v-model:visible="modalUsuarioVisivel"
      :editando="editandoUsuario"
      :erro="erroUsuario"
      :valores="usuarioInicial"
      @salvar="salvarUsuario"
    />

    <!-- Modal de Criar / Editar Produto (carta) -->
    <ProdutoDialog
      v-model:visible="modalProdutoVisivel"
      :editando="editandoProduto"
      :erro="erroProduto"
      :valores="produtoInicial"
      :colecoes="colecoes"
      :colecao-disponivel="colecaoDisponivel"
      @salvar="salvarProduto"
    />
  </div>
</template>

<script>
import axios from "axios";
import AppCrudTablePanel from "@/components/AppCrudTablePanel.vue";
import UsuarioDialog from "@/components/admin/usuarios/UsuarioDialog.vue";
import ProdutoDialog from "@/components/admin/produtos/ProdutoDialog.vue";

const api = axios.create({
  baseURL: "/api"
});

// Texto de erro com o status HTTP, para facilitar achar o problema
function erroHttp(error, base) {
  if (error.response) return `${base} (HTTP ${error.response.status}).`;
  return `${base}: sem conexão com o servidor.`;
}

const PRODUTO_VAZIO = {
  id: null,
  nome: "",
  type: "",
  race: "",
  desc: "",
  url: "",
  cardmarket: null,
  tcgplayer: null,
  ebay: null,
  amazon: null,
  coolstuffinc: null,
  cardsetId: null,
  raridade: "",
  setCode: ""
};

export default {
  name: "telaAdministrador",
  components: {
    AppCrudTablePanel,
    UsuarioDialog,
    ProdutoDialog
  },
  data() {
    return {
      erroGeral: "",

      // ---- Usuários ----
      userColumns: [
        { field: "nome", header: "Nome", style: "font-weight: bold" },
        { field: "login", header: "Login" },
        { field: "email", header: "E-mail" },
        { field: "endereco", header: "Endereço" }
      ],
      users: [],
      modalUsuarioVisivel: false,
      editandoUsuario: false,
      erroUsuario: "",
      usuarioInicial: { id: null, nome: "", login: "", email: "", endereco: "", senha: "" },

      // ---- Produtos (cada produto é uma carta; coleção/raridade vêm de card_cardset) ----
      productColumns: [
        { field: "id", header: "ID Produto", style: "font-weight: bold" },
        { field: "nomeCarta", header: "Nome da Carta", style: "font-weight: bold" },
        { field: "tipo", header: "Tipo" },
        { field: "raridade", header: "Raridade" },
        { field: "colecao", header: "Nome da Coleção" },
        { field: "precoTexto", header: "Preço (Cardmarket)" }
      ],
      products: [],
      colecoes: [], // cardsets
      colecaoDisponivel: true, // false se /card-cardsets não funcionar
      avisoColecao: "",
      vinculos: [], // card_cardset
      modalProdutoVisivel: false,
      editandoProduto: false,
      erroProduto: "",
      produtoInicial: { ...PRODUTO_VAZIO }
    };
  },
  computed: {
    colunasProdutos() {
      if (this.colecaoDisponivel) return this.productColumns;
      return this.productColumns.filter((c) => c.field !== "raridade" && c.field !== "colecao");
    }
  },
  mounted() {
    this.carregarUsuarios();
    this.carregarProdutos();
  },
  methods: {
    // =============== USUÁRIOS ===============
    async carregarUsuarios() {
      try {
        const { data } = await api.get("/usuarios");
        this.users = data;
      } catch (error) {
        console.error("Erro ao carregar usuários:", error);
        this.erroGeral = erroHttp(error, "Não foi possível carregar os usuários");
      }
    },

    abrirModalNovoUsuario() {
      this.editandoUsuario = false;
      this.erroUsuario = "";
      this.usuarioInicial = { id: null, nome: "", login: "", email: "", endereco: "", senha: "" };
      this.modalUsuarioVisivel = true;
    },

    editarUsuario(usuario) {
      this.editandoUsuario = true;
      this.erroUsuario = "";
      // Senha vazia: no PUT, senha null não sobrescreve a atual
      this.usuarioInicial = {
        id: usuario.id,
        nome: usuario.nome,
        login: usuario.login,
        email: usuario.email,
        endereco: usuario.endereco,
        senha: ""
      };
      this.modalUsuarioVisivel = true;
    },

    async salvarUsuario(form) {
      this.erroUsuario = "";
      const f = form;

      if (!f.nome || !f.login || !f.email || (!this.editandoUsuario && !f.senha)) {
        this.erroUsuario = "Preencha nome, login, e-mail" + (this.editandoUsuario ? "." : " e senha.");
        return;
      }

      const payload = {
        nome: f.nome,
        login: f.login,
        email: f.email,
        endereco: f.endereco,
        ...(f.senha ? { senha: f.senha } : {})
      };

      try {
        if (this.editandoUsuario) {
          await api.put(`/usuarios/${f.id}`, payload);
        } else {
          // 'administrador' é NOT NULL no banco, então precisa ir no POST
          await api.post("/usuarios", { ...payload, administrador: false });
        }

        this.modalUsuarioVisivel = false;
        await this.carregarUsuarios(); // refresh da lista
      } catch (error) {
        console.error("Erro ao salvar usuário:", error);
        this.erroUsuario = erroHttp(error, "Não foi possível salvar o usuário");
      }
    },

    async deletarUsuario(usuario) {
      if (!window.confirm(`Excluir o usuário "${usuario.nome}"?`)) return;

      try {
        await api.delete(`/usuarios/${usuario.id}`);
        await this.carregarUsuarios();
      } catch (error) {
        console.error("Erro ao deletar usuário:", error);
        this.erroGeral = erroHttp(error, "Não foi possível excluir o usuário (ele pode ter vendas registradas)");
      }
    },

    // =============== PRODUTOS ===============
    async carregarProdutos() {
      // 1) Cartas: é o que define a lista de produtos (obrigatório)
      let cartas;
      try {
        const res = await api.get("/cards");
        cartas = res.data;
      } catch (error) {
        console.error("Erro ao carregar cartas:", error);
        this.erroGeral = erroHttp(error, "Não foi possível carregar os produtos");
        return;
      }

      // 2) Coleções e vínculos: opcionais. Se falharem, a lista de cartas continua funcionando.
      let sets = [];
      let links = [];
      this.colecaoDisponivel = true;
      this.avisoColecao = "";
      try {
        const [s, l] = await Promise.all([api.get("/cardsets"), api.get("/card-cardsets")]);
        sets = s.data;
        links = l.data;
      } catch (error) {
        console.error("Erro ao carregar coleções/vínculos:", error);
        this.colecaoDisponivel = false;
        this.avisoColecao =
          "Coleção e raridade indisponíveis: a API não conseguiu ler card_cardset " +
          `(HTTP ${error.response ? error.response.status : "sem resposta"}). Veja o log do Spring.`;
      }

      this.erroGeral = "";
      this.colecoes = sets;
      this.vinculos = links;

      const nomeColecao = new Map(sets.map((s) => [s.id, s.set_name]));

      this.products = cartas.map((c) => {
        // primeiro vínculo da carta com uma coleção (se houver)
        const vinculosDaCarta = links.filter((l) => l.card_id === c.id);
        const primeiro = vinculosDaCarta[0] || null;
        const extra = vinculosDaCarta.length > 1 ? ` (+${vinculosDaCarta.length - 1})` : "";

        return {
          id: c.id,
          nomeCarta: c.nome,
          tipo: c.type,
          raridade: primeiro ? primeiro.set_rarity : "",
          colecao: primeiro ? (nomeColecao.get(primeiro.cardset_id) || primeiro.set_name) + extra : "",
          precoTexto: c.cardmarket_price != null ? Number(c.cardmarket_price).toFixed(2) : "",
          card: c, // carta completa, usada na edição
          vinculo: primeiro
        };
      });
    },

    abrirModalNovoProduto() {
      this.editandoProduto = false;
      this.erroProduto = "";
      this.produtoInicial = { ...PRODUTO_VAZIO };
      this.modalProdutoVisivel = true;
    },

    editarProduto(produto) {
      const c = produto.card;
      const v = produto.vinculo;

      this.editandoProduto = true;
      this.erroProduto = "";
      this.produtoInicial = {
        id: c.id,
        nome: c.nome || "",
        type: c.type || "",
        race: c.race || "",
        desc: c.desc || "",
        url: c.ygoprodeck_url || "",
        cardmarket: c.cardmarket_price != null ? Number(c.cardmarket_price) : null,
        tcgplayer: c.tcgplayer_price != null ? Number(c.tcgplayer_price) : null,
        ebay: c.ebay_price != null ? Number(c.ebay_price) : null,
        amazon: c.amazon_price != null ? Number(c.amazon_price) : null,
        coolstuffinc: c.coolstuffinc_price != null ? Number(c.coolstuffinc_price) : null,
        cardsetId: v ? v.cardset_id : null,
        raridade: v ? v.set_rarity || "" : "",
        setCode: v ? v.set_code || "" : ""
      };
      this.modalProdutoVisivel = true;
    },

    async salvarProduto(form) {
      this.erroProduto = "";
      const f = form;

      if (!f.nome) {
        this.erroProduto = "Informe o nome da carta.";
        return;
      }
      if (f.cardsetId && !f.raridade) {
        this.erroProduto = "Informe a raridade para vincular a carta à coleção.";
        return;
      }

      // Nomes iguais aos campos da entidade Card
      const campos = {
        nome: f.nome,
        type: f.type,
        race: f.race,
        desc: f.desc,
        ygoprodeck_url: f.url,
        cardmarket_price: f.cardmarket,
        tcgplayer_price: f.tcgplayer,
        ebay_price: f.ebay,
        amazon_price: f.amazon,
        coolstuffinc_price: f.coolstuffinc
      };

      try {
        let carta;

        if (this.editandoProduto) {
          // O PUT de /cards substitui a carta inteira: parte da carta original
          // para não apagar campos que não estão no formulário
          const original = this.products.find((p) => p.id === f.id).card;
          const res = await api.put(`/cards/${f.id}`, { ...original, ...campos });
          carta = res.data;
        } else {
          const res = await api.post("/cards", campos);
          carta = res.data;
        }

        // Vínculo com coleção (opcional)
        if (this.colecaoDisponivel && f.cardsetId) {
          const colecao = this.colecoes.find((s) => s.id === f.cardsetId);
          const existente = this.vinculos.find(
            (l) => l.card_id === carta.id && l.cardset_id === f.cardsetId
          );

          const vinculo = {
            ...(existente || {}),
            card_id: carta.id,
            cardset_id: f.cardsetId,
            set_name: colecao ? colecao.set_name : null,
            set_code: f.setCode,
            set_rarity: f.raridade
          };

          if (existente) {
            await api.put(`/card-cardsets/${existente.id}`, vinculo);
          } else {
            await api.post("/card-cardsets", vinculo);
          }
        }

        this.modalProdutoVisivel = false;
        await this.carregarProdutos();
      } catch (error) {
        console.error("Erro ao salvar produto:", error);
        this.erroProduto = erroHttp(error, "Não foi possível salvar o produto");
        // se a carta chegou a ser criada/alterada, atualiza a tabela mesmo assim
        await this.carregarProdutos();
      }
    },

    async deletarProduto(produto) {
      const ok = window.confirm(
        `Excluir "${produto.nomeCarta}"? Os vínculos dela com coleções (e dados de monstro, se houver) também serão removidos.`
      );
      if (!ok) return;

      try {
        // card_cardset e monstro têm FK para card: precisam sair antes da carta.
        // Se a limpeza falhar, tentamos excluir a carta mesmo assim (o banco avisa se houver FK).
        try {
          for (const l of this.vinculos.filter((l) => l.card_id === produto.id)) {
            await api.delete(`/card-cardsets/${l.id}`);
          }
          const { data: monstros } = await api.get("/monstros");
          for (const m of monstros.filter((m) => m.card_id === produto.id)) {
            await api.delete(`/monstros/${m.id}`);
          }
        } catch (e) {
          console.warn("Não foi possível limpar vínculos antes de excluir:", e);
        }

        await api.delete(`/cards/${produto.id}`);
      } catch (error) {
        console.error("Erro ao deletar produto:", error);
        this.erroGeral = erroHttp(error, "Não foi possível excluir o produto (ele pode ter vendas ou vínculos)");
      } finally {
        await this.carregarProdutos();
      }
    }
  }
};
</script>