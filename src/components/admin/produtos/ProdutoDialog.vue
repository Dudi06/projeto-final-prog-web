<template>
  <Dialog
    :visible="visible"
    :header="editando ? 'Editar Produto' : 'Novo Produto'"
    :modal="true"
    class="w-full max-w-lg"
    @update:visible="$emit('update:visible', $event)"
  >
    <div class="flex flex-col gap-4 mt-2">
      <p v-if="erro" class="text-red-600">{{ erro }}</p>

      <div class="flex flex-col gap-1">
        <label for="pNome" class="font-semibold">Nome da carta</label>
        <InputText id="pNome" v-model="form.nome" />
      </div>

      <div class="grid grid-cols-2 gap-3">
        <div class="flex flex-col gap-1">
          <label for="pTipo" class="font-semibold">Tipo</label>
          <InputText id="pTipo" v-model="form.type" placeholder="Ex.: Normal Monster" />
        </div>
        <div class="flex flex-col gap-1">
          <label for="pRaca" class="font-semibold">Raça</label>
          <InputText id="pRaca" v-model="form.race" placeholder="Ex.: Dragon" />
        </div>
      </div>

      <div class="flex flex-col gap-1">
        <label for="pDesc" class="font-semibold">Descrição</label>
        <Textarea id="pDesc" v-model="form.desc" rows="3" />
      </div>

      <div class="flex flex-col gap-1">
        <label for="pUrl" class="font-semibold">URL (YGOPRODeck)</label>
        <InputText id="pUrl" v-model="form.url" />
      </div>

      <div class="grid grid-cols-2 gap-3">
        <div v-for="preco in camposPreco" :key="preco.campo" class="flex flex-col gap-1">
          <label class="font-semibold">{{ preco.label }}</label>
          <InputNumber
            v-model="form[preco.campo]"
            mode="decimal"
            :minFractionDigits="2"
            :maxFractionDigits="2"
            :min="0"
            fluid
          />
        </div>
      </div>

      <hr v-if="colecaoDisponivel" />
      <p v-if="colecaoDisponivel" class="text-sm text-surface-600">
        Coleção (opcional): vincula a carta a uma coleção.
      </p>

      <div v-if="colecaoDisponivel" class="flex flex-col gap-1">
        <label class="font-semibold">Coleção</label>
        <Select
          v-model="form.cardsetId"
          :options="colecoes"
          optionLabel="set_name"
          optionValue="id"
          placeholder="Sem coleção"
          showClear
          filter
          class="w-full"
        />
      </div>

      <div v-if="colecaoDisponivel" class="grid grid-cols-2 gap-3">
        <div class="flex flex-col gap-1">
          <label for="pRaridade" class="font-semibold">Raridade</label>
          <InputText id="pRaridade" v-model="form.raridade" :disabled="!form.cardsetId" />
        </div>
        <div class="flex flex-col gap-1">
          <label for="pSetCode" class="font-semibold">Código na coleção</label>
          <InputText id="pSetCode" v-model="form.setCode" :disabled="!form.cardsetId" />
        </div>
      </div>
    </div>

    <template #footer>
      <Button label="Cancelar" severity="secondary" text @click="$emit('update:visible', false)" />
      <Button label="Salvar" severity="danger" @click="$emit('salvar', { ...form })" />
    </template>
  </Dialog>
</template>

<script>
import Dialog from "primevue/dialog";
import InputText from "primevue/inputtext";
import InputNumber from "primevue/inputnumber";
import Textarea from "primevue/textarea";
import Select from "primevue/select";
import Button from "primevue/button";

const VALORES_VAZIOS = {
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

// Formulário de produto/carta (somente apresentação).
// A validação, o vínculo carta↔coleção e as chamadas à API ficam na tela que usa este componente.
export default {
  name: "ProdutoDialog",
  components: { Dialog, InputText, InputNumber, Textarea, Select, Button },
  props: {
    visible: { type: Boolean, default: false },
    editando: { type: Boolean, default: false },
    erro: { type: String, default: "" },
    // valores iniciais do formulário (ao abrir o modal)
    valores: { type: Object, default: () => ({ ...VALORES_VAZIOS }) },
    // lista de cardsets para o Select de coleção
    colecoes: { type: Array, default: () => [] },
    // false quando a API não consegue ler card_cardset: esconde a seção de coleção
    colecaoDisponivel: { type: Boolean, default: true }
  },
  emits: ["update:visible", "salvar"],
  data() {
    return {
      form: { ...this.valores }, // cópia local: não altera a prop
      camposPreco: [
        { campo: "cardmarket", label: "Preço Cardmarket" },
        { campo: "tcgplayer", label: "Preço TCGplayer" },
        { campo: "ebay", label: "Preço eBay" },
        { campo: "amazon", label: "Preço Amazon" },
        { campo: "coolstuffinc", label: "Preço CoolStuffInc" }
      ]
    };
  },
  watch: {
    visible(aberto) {
      if (aberto) this.form = { ...this.valores };
    }
  }
};
</script>
