<template>
  <div class="flex items-center">
    <!-- Logado: nome do usuário com menu -->
    <template v-if="usuario">
      <AppButton
        :label="primeiroNome"
        icon="pi pi-user"
        variant="text"
        severity="primary"
        aria-label="Menu do usuário"
        aria-haspopup="true"
        aria-controls="menu-usuario"
        class="max-w-[10rem]"
        @click="alternarMenu"
      />
      <Menu id="menu-usuario" ref="menu" :model="itens" :popup="true" />
    </template>

    <!-- Deslogado: botão de login (mesmo comportamento de antes) -->
    <AppButton
      v-else
      label="Login"
      icon="pi pi-user"
      variant="text"
      severity="primary"
      aria-label="Minha conta"
      @click="$router.push('/usuario')"
    />
  </div>
</template>

<script>
import Menu from 'primevue/menu'
import AppButton from '@/components/AppButton.vue'
import { getAuth, isAdmin, logout } from '@/services/auth'

// Área do usuário no canto direito do header.
// Deslogado: botão "Login". Logado: nome do usuário com menu (Minha conta, Administração, Sair).
// O estado é relido a cada troca de rota, então atualiza sozinho depois do login e do logout.
export default {
  name: 'HeaderUsuario',
  components: { Menu, AppButton },
  data() {
    return { usuario: null, admin: false }
  },
  computed: {
    primeiroNome() {
      const nome = this.usuario && this.usuario.nome ? this.usuario.nome.trim() : ''
      return nome.split(' ')[0] || this.usuario.login || 'Usuário'
    },
    itens() {
      const itens = [
        { label: 'Minha conta', icon: 'pi pi-user', command: () => this.$router.push('/usuario') }
      ]
      if (this.admin) {
        itens.push({
          label: 'Administração',
          icon: 'pi pi-cog',
          command: () => this.$router.push('/administrador')
        })
      }
      itens.push({ separator: true })
      itens.push({ label: 'Sair', icon: 'pi pi-sign-out', command: this.sair })
      return itens
    }
  },
  watch: {
    $route() {
      this.atualizar()
    }
  },
  created() {
    this.atualizar()
  },
  methods: {
    atualizar() {
      this.usuario = getAuth()
      this.admin = isAdmin()
    },
    alternarMenu(evento) {
      this.$refs.menu.toggle(evento)
    },
    sair() {
      logout()
      this.atualizar()
      this.$router.push({ name: 'login' })
    }
  }
}
</script>
