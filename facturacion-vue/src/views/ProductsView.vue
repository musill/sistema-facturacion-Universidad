<template>
  <h2 class="text-center mb-3">Gestión de Productos</h2>
  <div class="container mt-3">
    <form
      class="row mb-3"
      @submit.prevent="modoEdicion ? actualizarProducto() : crearProducto()"
    >
      <div class="col-md-4">
        <label for="nombre" class="form-label">Nombre:</label>
        <input
          type="text"
          id="nombre"
          class="form-control"
          v-model="producto.nombre"
          placeholder="Ingrese el nombre del producto"
          required
        />
      </div>

      <div class="col-md-4">
        <label for="categoria" class="form-label">Categoría:</label>
        <div class="d-flex align-items-center">
          <select
            id="categoria"
            class="form-select me-1"
            v-model="producto.categoriaID"
            required
          >
            <option value="" disabled>Seleccione una categoría</option>
            <option
              v-for="categoria in categorias"
              :key="categoria.categoriaID"
              :value="categoria.categoriaID"
            >
              {{ categoria.nombre }}
            </option>
          </select>
          <button
            type="button"
            class="btn btn-dark"
            data-bs-toggle="modal"
            data-bs-target="#categoriaModal"
          >
            +
          </button>
        </div>
      </div>

      <div class="col-md-4">
        <label for="precio" class="form-label">Precio:</label>
        <input
          type="number"
          id="precio"
          class="form-control"
          v-model="producto.precio"
          min="0"
          step="0.01"
          placeholder="Ingrese el precio del producto"
        />
      </div>

      <div class="col-md-4">
        <label for="stock" class="form-label">Stock:</label>
        <input
          type="number"
          id="stock"
          class="form-control"
          v-model="producto.stock"
          min="1"
          placeholder="Ingrese el stock del producto"
          required
        />
      </div>

      <div class="col-md-4">
        <label for="image" class="form-label">Cargar Imagen:</label>
        <input
          type="file"
          id="image"
          class="form-control"
          @change="uploadImage"
          ref="imageInput"
          :required="!modoEdicion"
        />
      </div>

      <div class="col-md-4 d-flex align-items-end">
        <button type="submit" class="btn btn-dark w-50 me-2">
          {{ modoEdicion ? "Actualizar Producto" : "Agregar Producto" }}
        </button>
        <button
          @click="limpiarFormulario"
          type="button"
          class="btn btn-danger w-50"
        >
          Borrar campos
        </button>
      </div>
    </form>

    <br />
    <div class="mb-4">
      <h3 class="sidebar-title mb-3">Buscar Productos:</h3>
      <div class="row">
        <div class="col-md-4">
          <input
            type="text"
            v-model="productoP"
            class="form-control"
            placeholder="Ingrese el nombre del producto"
            @input="buscarProductos"
          />
        </div>
        <div class="col-md-4">
          <select
            v-model="categoriaP"
            class="form-select"
            @change="seleccionarCategoria"
          >
            <option value="" disabled>Selecciona una categoría</option>
            <option
              v-for="cat in categorias"
              :key="cat.categoriaID"
              :value="cat.categoriaID"
            >
              {{ cat.nombre }}
            </option>
          </select>
        </div>
        <div class="col-md-4">
          <button type="button" @click="resetFields" class="btn btn-danger">
            Limpiar Búsqueda
          </button>
        </div>
      </div>
    </div>

    <div class="mt-4">
      <h3 class="sidebar-title mb-3">Listado de productos:</h3>
      <table class="table table-striped text-end">
        <thead>
          <tr>
            <th>Producto ID</th>
            <th>Nombre</th>
            <th>Categoria</th>
            <th>Precio</th>
            <th>Stock</th>
            <th>Imagen</th>
            <th>Acciones</th>
          </tr>
        </thead>
        <tbody>
          <tr v-if="paginatedProductos.length === 0">
            <td colspan="6" class="text-center">No existen registros.</td>
          </tr>
          <tr v-for="pro in paginatedProductos" :key="pro.productoID">
            <td>{{ pro.productoID }}</td>
            <td>{{ pro.nombre }}</td>
            <td>{{ pro.categoriaID.nombre }}</td>
            <td>{{ pro.precio }}</td>
            <td>{{ pro.stock }}</td>

            <td>
              <button @click="abrirModalImagen(pro)" class="btn btn-secondary">
                Ver
              </button>
            </td>
            <td>
              <button @click="cargarProducto(pro)" class="btn btn-dark me-2">
                Editar
              </button>
              <button
                :disabled="pro.tiene_detalles"
                @click="eliminarProducto(pro.productoID)"
                class="btn btn-danger"
                :class="{ disabled: pro.tiene_detalles }"
              >
                Eliminar
              </button>
            </td>
          </tr>
        </tbody>
      </table>

      <div
        class="modal fade"
        id="imageModal"
        tabindex="-1"
        aria-labelledby="imageModalLabel"
        aria-hidden="true"
      >
        <div class="modal-dialog">
          <div class="modal-content">
            <div class="modal-header">
              <h5
                class="modal-title"
                v-if="prImagen && prImagen.categoriaID"
                id="imageModalLabel"
              >
                {{ prImagen.nombre }} | {{ prImagen.categoriaID.nombre }}
              </h5>
              <button
                type="button"
                class="btn-close"
                data-bs-dismiss="modal"
                aria-label="Close"
              ></button>
            </div>
            <div class="modal-body">
              <img
                :src="imagenSeleccionada"
                alt="Imagen del Producto"
                class="img-fluid"
              />
            </div>
          </div>
        </div>
      </div>

      <paginationComponent
        :total-items="productos.length"
        :items-per-page="itemsPerPage"
        v-model="currentPage"
      />
    </div>

    <div
      class="modal fade"
      id="categoriaModal"
      tabindex="-1"
      aria-labelledby="categoriaModalLabel"
      aria-hidden="true"
    >
      <div class="modal-dialog modal-lg">
        <div class="modal-content">
          <div class="modal-header">
            <h5 class="modal-title" id="categoriaModalLabel">
              Gestión de Categorías
            </h5>
            <button
              type="button"
              class="btn-close"
              data-bs-dismiss="modal"
              aria-label="Close"
            ></button>
          </div>
          <div class="modal-body">
            <!-- Formulario para agregar/editar categorías -->
            <form
              @submit.prevent="
                modoEdicionCategoria ? actualizarCategoria() : crearCategoria()
              "
            >
              <div class="row g-3">
                <div class="col-md-7">
                  <label for="nombreCategoria" class="form-label"
                    >Nombre de la Categoría:</label
                  >
                  <input
                    type="text"
                    id="nombreCategoria"
                    class="form-control"
                    v-model="categoria.nombre"
                    placeholder="Ingrese el nombre de la categoría"
                    required
                  />
                </div>
                <div class="col-md-5 d-flex align-items-end">
                  <button type="submit" class="btn btn-dark me-2">
                    {{
                      modoEdicionCategoria
                        ? "Actualizar Categoría"
                        : "Agregar Categoría"
                    }}
                  </button>
                  <button
                    @click="limpiarFormularioCategoria"
                    type="button"
                    class="btn btn-danger"
                  >
                    Borrar campos
                  </button>
                </div>
              </div>
            </form>

            <!-- Lista de categorías -->
            <div class="mt-4">
              <h6>Lista de Categorías:</h6>
              <table class="table table-striped text-end">
                <thead>
                  <tr>
                    <th>Categoria ID</th>
                    <th>Nombre</th>
                    <th>Acciones</th>
                  </tr>
                </thead>
                <tbody>
                  <tr v-if="paginatedCategorias.length === 0">
                    <td colspan="6" class="text-center">
                      No existen registros.
                    </td>
                  </tr>
                  <tr v-for="cat in paginatedCategorias" :key="cat.categoriaID">
                    <td>{{ cat.categoriaID }}</td>
                    <td>{{ cat.nombre }}</td>
                    <td>
                      <button
                        class="btn btn-dark me-2"
                        @click="editarCategoria(cat)"
                      >
                        Editar
                      </button>
                      <button
                        :disabled="cat.tiene_productos"
                        @click="eliminarCategoria(cat.categoriaID)"
                        class="btn btn-danger"
                        :class="{ disabled: cat.tiene_productos }"
                      >
                        Eliminar
                      </button>
                    </td>
                  </tr>
                </tbody>
              </table>
              <paginationComponent
                :total-items="categorias.length"
                :items-per-page="itemsPerPage"
                v-model="currentPage"
              />
            </div>
          </div>
          <div class="modal-footer">
            <button
              type="button"
              class="btn btn-secondary"
              data-bs-dismiss="modal"
            >
              Cerrar
            </button>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script>
import apiService from "../services/apiService";
import paginationComponent from "../components/paginationComponent.vue";
import { Modal } from "bootstrap";

export default {
  components: {
    paginationComponent,
  },

  data() {
    return {
      productos: [],
      categorias: [],
      categoria: {
        nombre: "",
        categoriaID: "",
        tiene_productos: "",
      },

      producto: {
        productoID: "",
        categoriaID: "",
        nombre: "",
        precio: "",
        stock: "",
        imagen: null,
        tiene_detalles: "",
      },

      busquedaRealizada: false,
      productoP: "",
      categoriaP: "",

      productoID: "",
      productoError: "",
      modoEdicion: false,
      modoEdicionCategoria: false,
      currentPage: 1,
      itemsPerPage: 6,
      imagenSeleccionada: "",
      prImagen: "",
    };
  },
  computed: {
    paginatedProductos() {
      const start = (this.currentPage - 1) * this.itemsPerPage;
      return this.productos.slice(start, start + this.itemsPerPage);
    },

    paginatedCategorias() {
      const start = (this.currentPage - 1) * this.itemsPerPage;
      return this.categorias.slice(start, start + this.itemsPerPage);
    },
  },

  methods: {
    seleccionarCategoria() {
      this.buscarProductos(); // Realizamos la búsqueda automáticamente al cambiar la categoría
    },

    async buscarProductos() {
      this.busquedaRealizada = true; // Marca que se ha realizado una búsqueda

      try {
        const response = await apiService.cargarProductos();
        this.productos = response.data.filter((producto) => {
          return (
            (this.productoP === "" ||
              producto.nombre
                .toLowerCase()
                .includes(this.productoP.toLowerCase())) &&
            (this.categoria === "" ||
              producto.categoriaID.categoriaID === this.categoriaP)
          );
        });
      } catch (error) {
        console.error("Error al buscar productos:", error);
      }
    },

    resetFields() {
      // Resetea los campos de búsqueda
      this.productoP = "";
      this.categoriaP = "";
      this.cargarProductos();
    },

    isDuplicateNombre(nombre) {
      return this.productos.some((producto) => producto.nombre === nombre);
    },

    // Cargar todos los clientes
    async cargarProductos() {
      try {
        const response = await apiService.cargarProductos2();
        this.productos = response.data;
      } catch (error) {
        console.error("Error al cargar productos:", error);
      }
    },

    async crearProducto() {
      if (this.isDuplicateNombre(this.producto.nombre)) {
        alert("El nombre ingresado ya está registrado.");
        return;
      }
      try {
        const formData = new FormData();
        formData.append("nombre", this.producto.nombre);
        formData.append("categoriaID", this.producto.categoriaID);
        formData.append("precio", this.producto.precio);
        formData.append("stock", this.producto.stock);
        if (this.producto.imagen) {
          formData.append("imagen", this.producto.imagen);
        }

        await apiService.crearProducto(formData);
        alert("Producto creado correctamente");
        this.limpiarFormulario();
        this.cargarProductos();
      } catch (error) {
        console.error("Error al crear el producto:", error);
      }
    },

    cargarProducto(producto) {
      this.producto = { ...producto };
      this.producto.categoriaID = producto.categoriaID.categoriaID;
      this.modoEdicion = true;
      this.producto.imagen = null;
    },

    async actualizarProducto() {
      try {
        const formData = new FormData();
        formData.append("nombre", this.producto.nombre);
        formData.append("categoriaID", this.producto.categoriaID);
        formData.append("precio", this.producto.precio);
        formData.append("stock", this.producto.stock);

        if (this.producto.imagen) {
          formData.append("imagen", this.producto.imagen);
        }

        await apiService.actualizarProducto(this.producto.productoID, formData);
        alert("Producto actualizado correctamente");
        this.limpiarFormulario();
        this.cargarProductos();
      } catch (error) {
        console.error("Error al actualizar producto:", error);
      }
    },
    // Eliminar un cliente
    async eliminarProducto(id) {
      if (confirm("¿Estás seguro de que deseas eliminar este producto?")) {
        try {
          await apiService.eliminarProducto(id);
          alert("Producto eliminado correctamente");
          this.cargarProductos();
        } catch (error) {
          console.error("Error al eliminar producto:", error);
        }
      }
    },
    // Limpiar formulario
    limpiarFormulario() {
      this.producto = {
        productoID: "",
        categoriaID: "",
        nombre: "",
        precio: "",
        stock: "",
        imagen: null,
      };
      this.modoEdicion = false;
      this.$refs.imageInput.value = "";
    },

    uploadImage(event) {
      const file = event.target.files[0];
      this.producto.imagen = file;
    },

    // Cargar todos los clientes
    async cargarCategorias() {
      try {
        const response = await apiService.getCategorias();
        this.categorias = response.data;
      } catch (error) {
        console.error("Error al cargar las categorias:", error);
      }
    },

    async crearCategoria() {
      try {
        await apiService.crearCategoria(this.categoria);
        alert("Categoría creada correctamente");
        this.limpiarFormularioCategoria();
        this.cargarCategorias();
      } catch (error) {
        console.error("Error al crear categoría:", error);
      }
    },

    editarCategoria(categoria) {
      this.categoria = { ...categoria };
      this.modoEdicionCategoria = true;
    },
    async actualizarCategoria() {
      try {
        await apiService.actualizarCategoria(
          this.categoria.categoriaID,
          this.categoria
        );
        alert("Categoría actualizada correctamente");
        this.limpiarFormularioCategoria();
        this.cargarCategorias();
      } catch (error) {
        console.error("Error al actualizar categoría:", error);
      }
    },
    async eliminarCategoria(id) {
      if (confirm("¿Estás seguro de que deseas eliminar esta categoría?")) {
        try {
          await apiService.eliminarCategoria(id);
          alert("Categoría eliminada correctamente");
          this.cargarCategorias();
        } catch (error) {
          console.error("Error al eliminar categoría:", error);
        }
      }
    },

    limpiarFormularioCategoria() {
      this.categoria = { nombre: "", categoriaID: "" };
      this.modoEdicionCategoria = false;
    },

    abrirModalImagen(pr) {
      this.prImagen = { ...pr };
      this.imagenSeleccionada = pr.imagen; // Asignar la imagen seleccionada
      const modal = new Modal(document.getElementById("imageModal")); // Seleccionar el modal
      modal.show(); // Mostrar el modal
    },
  },
  mounted() {
    this.cargarProductos();
    this.cargarCategorias();
  },
};
</script>
<style>
.sidebar-title {
  margin: 0;
  font-size: 1.2em;
}
</style>
