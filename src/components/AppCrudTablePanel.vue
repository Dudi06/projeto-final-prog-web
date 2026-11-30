<template>
  <div class="crud-panel p-6 border border-surface-200 rounded-2xl bg-surface-50 shadow-sm mb-8">
    <h2 class="text-2xl font-bold text-center text-surface-800 mb-6">
      {{ title }}
    </h2>

    <!-- Barra de search e add button -->
    <div class="flex flex-col sm:flex-row justify-center items-center gap-3 mb-6">
      <div class="flex w-full sm:w-96">
        <InputText
          v-model="filters.global.value"
          :placeholder="searchPlaceholder"
          class="w-full rounded-r-none rounded-l-full"
        />
        <Button
          icon="pi pi-search"
          severity="primary"
          class="rounded-l-none rounded-r-full"
        />
      </div>

      <Button
        :label="addButtonLabel"
        icon="pi pi-plus"
        severity="primary"
        @click="$emit('add')"
      />
    </div>

    <!-- Tabela PrimeVue -->
    <DataTable
      :value="items"
      v-model:filters="filters"
      paginator
      :rows="rowsPerPage"
      scrollable
      scrollHeight="250px"
      tableStyle="min-width: 50rem"
      class="border border-surface-200 rounded-md overflow-hidden"
    >
      <!-- Coluna Fixa de Ações -->
      <Column header="" style="width: 100px" frozen>
        <template #body="{ data }">
          <div class="flex gap-2">
            <Button
              icon="pi pi-pen-to-square"
              severity="success"
              size="small"
              @click="$emit('edit', data)"
            />
            <Button
              icon="pi pi-trash"
              severity="primary"
              size="small"
              @click="$emit('delete', data)"
            />
          </div>
        </template>
      </Column>

      <!-- Colunas Dinâmicas -->
      <Column
        v-for="col in columns"
        :key="col.field"
        :field="col.field"
        :header="col.header"
        :style="col.style"
      />
    </DataTable>
  </div>
</template>

<script>
import { FilterMatchMode } from "@primevue/core/api";
import DataTable from "primevue/datatable";
import Column from "primevue/column";
import InputText from "primevue/inputtext";
import Button from "primevue/button";

export default {
  name: "CrudTablePanel",
  components: {
    DataTable,
    Column,
    InputText,
    Button
  },
  props: {
    title: { type: String, required: true },
    addButtonLabel: { type: String, default: "Adicionar Novo" },
    searchPlaceholder: { type: String, default: "Busque por Nome ou outros dados" },
    items: { type: Array, required: true },
    columns: { type: Array, required: true },
    rowsPerPage: { type: Number, default: 5 }
  },
  emits: ["add", "edit", "delete"],
  data() {
    return {
      filters: {
        global: { value: null, matchMode: FilterMatchMode.CONTAINS }
      }
    };
  }
};
</script>