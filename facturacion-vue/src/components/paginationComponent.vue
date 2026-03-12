<template>
    <nav aria-label="Page navigation">
      <ul class="pagination">
        <li class="page-item" :class="{ disabled: currentPage === 1 }">
          <a class="page-link" @click.prevent="changePage(currentPage - 1)"> &lt; </a>
        </li>
  
        <template v-for="page in visiblePages" :key="page">
          <li
            class="page-item"
            :class="{ active: page === currentPage }"
          >
            <a class="page-link" @click.prevent="changePage(page)">{{ page }}</a>
          </li>
        </template>
  
        <li class="page-item" :class="{ disabled: currentPage === totalPages }">
          <a class="page-link" @click.prevent="changePage(currentPage + 1)">></a>
        </li>
      </ul>
    </nav>
  </template>
  
  <script>
  export default {
    props: {
      totalItems: {
        type: Number,
        required: true
      },
      itemsPerPage: {
        type: Number,
        required: true
      },
      modelValue: {
        type: Number,
        required: true
      }
    },
    computed: {
      totalPages() {
        return Math.ceil(this.totalItems / this.itemsPerPage);
      },
      currentPage: {
        get() {
          return this.modelValue;
        },
        set(value) {
          this.$emit('update:modelValue', value);
        }
      },
      visiblePages() {
        const pages = [];
        // Cambiar a let para permitir la reasignación
        let startPage = Math.max(1, this.currentPage - 1);
        let endPage = Math.min(this.totalPages, this.currentPage + 1);
  
        // Asegúrate de que al menos se muestren 3 páginas
        if (startPage === 1 && endPage < 3) {
          endPage = 3; // Si estamos en la primera página, mostrar hasta la tercera
        } else if (endPage === this.totalPages && startPage > this.totalPages - 2) {
          startPage = this.totalPages - 2; // Si estamos en la última página, mostrar desde dos antes
        }
  
        for (let i = startPage; i <= endPage; i++) {
          if (i > 0) pages.push(i);
        }
        return pages;
      }
    },
    methods: {
      changePage(page) {
        if (page < 1 || page > this.totalPages) return;
        this.currentPage = page;
      }
    }
  };
  </script>
  
  <style scoped>
  .pagination {
    display: flex;
    justify-content: center;
    margin: 20px 0;
  }
  .page-item {
    margin: 0 5px;
  }
  .page-link{
    cursor: pointer;
  }
  
  </style>
  