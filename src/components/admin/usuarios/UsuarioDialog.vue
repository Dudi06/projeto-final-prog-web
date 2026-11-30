<template>
  <Dialog
    :visible="visible"
    :header="editando ? 'Editar Usuário' : 'Novo Usuário'"
    :modal="true"
    class="w-full max-w-md"
    @update:visible="$emit('update:visible', $event)"
  >
    <div class="flex flex-col gap-4 mt-2">
      <p v-if="erro" class="text-red-600">{{ erro }}</p>

      <div class="flex flex-col gap-1">
        <label for="nome" class="font-semibold">Nome</label>
        <InputText id="nome" v-model="form.nome" />
      </div>

      <div class="flex flex-col gap-1">
        <label for="login" class="font-semibold">Login</label>
        <InputText id="login" v-model="form.login" />
      </div>

      <div class="flex flex-col gap-1">
        <label for="email" class="font-semibold">E-mail</label>
        <InputText id="email" v-model="form.email" type="email" />
      </div>

      <div class="flex flex-col gap-1">
        <label for="endereco" class="font-semibold">Endereço</label>
        <InputText id="endereco" v-model="form.endereco" />
      </div>

      <div class="flex flex-col gap-1">
        <label for="senha" class="font-semibold">
          Senha {{ editando ? "(deixe em branco para manter)" : "" }}
        </label>
        <InputText id="senha" v-model="form.senha" type="password" />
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
import Button from "primevue/button";

// Formulário de usuário (somente apresentação).
// A validação e as chamadas à API ficam na tela que usa este componente.
export default {
  name: "UsuarioDialog",
  components: { Dialog, InputText, Button },
  props: {
    visible: { type: Boolean, default: false },
    editando: { type: Boolean, default: false },
    erro: { type: String, default: "" },
    // valores iniciais do formulário (ao abrir o modal)
    valores: {
      type: Object,
      default: () => ({ id: null, nome: "", login: "", email: "", endereco: "", senha: "" })
    }
  },
  emits: ["update:visible", "salvar"],
  data() {
    return {
      form: { ...this.valores } // cópia local: não altera a prop
    };
  },
  watch: {
    visible(aberto) {
      if (aberto) this.form = { ...this.valores };
    }
  }
};
</script>
