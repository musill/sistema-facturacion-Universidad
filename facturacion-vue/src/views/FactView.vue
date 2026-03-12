/* global bootstrap */
<template>
  <h2 class="text-center mb-3">Sistema de Facturación</h2>
  <p><strong>Factura Nº: </strong>{{ numFact }}</p>
  <p><strong>Fecha de emision: </strong> {{ fechaActual }}</p>
  <div>
    <div class="d-flex align-items-center mb-3 mt-3">
      <h3 class="sidebar-title me-3">Datos del Cliente:</h3>
      <button
        type="button"
        class="btn btn-dark me-2"
        data-bs-toggle="modal"
        data-bs-target="#buscarClientesModal"
      >
        Buscar Cliente
      </button>
      <button @click="resetFields" class="btn btn-danger">
        Borrar Búsqueda
      </button>
    </div>

    <!-- Modal -->
    <div
      class="modal fade"
      id="buscarClientesModal"
      tabindex="-1"
      aria-labelledby="buscarClientesModalLabel"
      aria-hidden="true"
    >
      <div class="modal-dialog modal-xl-custom">
        <div class="modal-content">
          <div class="modal-header">
            <h5 class="modal-title" id="buscarClientesModalLabel">
              Buscar Clientes
            </h5>
            <button
              type="button"
              class="btn-close"
              data-bs-dismiss="modal"
              aria-label="Close"
            ></button>
          </div>
          <div class="modal-body">
            <input
              type="text"
              v-model="cedula"
              placeholder="Cédula"
              maxlength="10"
              @input="validateCedula"
              class="form-control mb-2"
            />
            <div v-if="cedulaError" class="text-danger">{{ cedulaError }}</div>
            <input
              v-model="nombre1"
              placeholder="Nombre"
              class="form-control mb-2"
              @input="buscarClientes"
            />
            <div class="d-flex justify-content-between">
              <button
                type="button"
                @click="resetFields"
                class="btn btn-danger btn-sm ms-auto"
              >
                Borrar Búsqueda
              </button>
            </div>
            <table class="table table-striped">
              <thead>
                <tr>
                  <th>Cédula</th>
                  <th>Nombre</th>
                  <th>Apellido</th>
                  <th>Correo</th>
                  <th>Direccion</th>
                </tr>
              </thead>
              <tbody>
                <tr
                  v-for="cliente in clientesPaginated"
                  :key="cliente.cedula"
                  class="table-row"
                  @click="seleccionarCliente(cliente)"
                  style="cursor: pointer"
                >
                  <td>{{ cliente.cedula }}</td>
                  <td>
                    {{ cliente.nombre1 }} {{ cliente.nombre2 }}
                    {{ cliente.apellido1 }} {{ cliente.apellido2 }}
                  </td>
                  <td>{{ cliente.celular }}</td>
                  <td>{{ cliente.email }}</td>
                  <td>{{ cliente.direccion }}</td>
                </tr>
              </tbody>
            </table>
            <paginationComponent
              :totalItems="clientes.length"
              :itemsPerPage="itemsPerPage"
              v-model="currentPage"
            />
            <div v-if="errorMessage" class="text-danger">
              {{ errorMessage }}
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

    <div v-if="clienteSeleccionado" class="cliente-info mt-3">
      <div class="column">
        <p><strong>Cédula: </strong> <br />{{ clienteSeleccionado.cedula }}</p>
        <p>
          <strong>Nombre: </strong><br />{{ clienteSeleccionado.nombre1 }}
          {{ clienteSeleccionado.nombre2 }} {{ clienteSeleccionado.apellido1 }}
          {{ clienteSeleccionado.apellido2 }}
        </p>
      </div>
      <div class="column">
        <p>
          <strong>Celular: </strong><br />
          +593 {{ clienteSeleccionado.celular }}
        </p>
        <p><strong>Correo: </strong><br />{{ clienteSeleccionado.email }}</p>
      </div>

      <div class="column">
        <p>
          <strong>Direccion: </strong><br />{{ clienteSeleccionado.direccion }}
        </p>
      </div>
    </div>

    <div v-else class="mt-3">
      <p>No se ha seleccionado ningún cliente.</p>
    </div>

    <div class="d-flex align-items-center mb-3">
      <h5 class="sidebar-title me-3">Producto Seleccionado:</h5>
      <button
        type="button"
        class="btn btn-dark me-1"
        data-bs-toggle="modal"
        data-bs-target="#buscarProductosModal"
      >
        Agregar Productos
      </button>
    </div>

    <!-- Modal -->
    <div
      class="modal fade"
      id="buscarProductosModal"
      tabindex="-1"
      aria-labelledby="buscarProductosModalLabel"
      aria-hidden="true"
    >
      <div class="modal-dialog modal-xl-custom">
        <div class="modal-content">
          <div class="modal-header">
            <h5 class="modal-title" id="buscarProductosModalLabel">
              Buscar Productos
            </h5>
            <button
              type="button"
              class="btn-close"
              data-bs-dismiss="modal"
              aria-label="Close"
            ></button>
          </div>
          <div class="modal-body">
            <input
              type="text"
              v-model="nombre"
              placeholder="Ingrese el nombre del producto"
              class="form-control mb-1"
              @input="buscarProductos"
            />
            <select
              v-model="categoria"
              class="form-select mb-2"
              @change="seleccionarCategoria"
            >
              <option value="">Selecciona una categoría</option>
              <option
                v-for="cat in categorias"
                :key="cat.categoriaID"
                :value="cat.categoriaID"
              >
                {{ cat.nombre }}
              </option>
            </select>
            <div class="d-flex justify-content-between">
              <button
                type="button"
                @click="resetFieldsProduct"
                class="btn btn-danger btn-sm ms-auto"
              >
                Borrar Búsqueda
              </button>
            </div>
            <div v-if="productosConStock.length" class="mt-3">
              <h3 class="sidebar-title mb-3">Resultados de Productos:</h3>
              <table class="table table-striped text-end">
                <thead>
                  <tr>
                    <th>Codigo</th>
                    <th>Nombre</th>
                    <th>Categoría</th>
                    <th>Precio</th>
                    <th>Stock</th>
                  </tr>
                </thead>
                <tbody>
                  <tr
                    v-for="producto in productosConStockPaginated"
                    :key="producto.productoID"
                    @click="seleccionarProducto(producto)"
                    style="cursor: pointer"
                  >
                    <td>{{ producto.productoID }}</td>
                    <td>{{ producto.nombre }}</td>
                    <td>{{ producto.categoriaID.nombre }}</td>
                    <td>${{ producto.precio }}</td>
                    <td>{{ stockLocal[producto.productoID] }}</td>
                  </tr>
                </tbody>
              </table>
              <paginationComponent
                :totalItems="productosConStock.length"
                :itemsPerPage="itemsPerPage"
                v-model="currentPage"
              />
            </div>
            <div
              v-else-if="busquedaRealizada && !productosConStock.length"
              class="mt-3"
            >
              <p>No se encontraron productos.</p>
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

    <div>
      <table class="table table-striped table-sm text-end">
        <thead>
          <tr>
            <th style="width: 10%">Codigo</th>
            <th style="width: 10%">Nombre</th>
            <th style="width: 10%">Categoría</th>
            <th style="width: 10%">Precio Unitario</th>
            <th style="width: 10%">Cantidad</th>
            <th style="width: 10%">Total</th>
            <th style="width: 10%">Acciones</th>
          </tr>
        </thead>
        <tbody>
          <tr v-if="!productoSeleccionado">
            <td colspan="6" class="text-center">
              No se ha seleccionado ningun producto
            </td>
          </tr>
          <tr v-else :key="productoSeleccionado.productoID">
            <td>{{ productoSeleccionado.productoID }}</td>
            <td>{{ productoSeleccionado.nombre }}</td>
            <td>{{ productoSeleccionado.categoriaID.nombre }}</td>
            <td>${{ productoSeleccionado.precio }}</td>
            <td style="display: flex; justify-content: flex-end">
              <input
                type="number"
                v-model.number="productoSeleccionado.cantidad"
                min="1"
                :max="productoSeleccionado.stock"
                class="form-control form-control-sm"
                style="width: 60px"
              />
            </td>
            <td>
              ${{
                (
                  productoSeleccionado.cantidad * productoSeleccionado.precio
                ).toFixed(2)
              }}
            </td>
            <td>
              <button
                @click="agregarProducto(productoSeleccionado)"
                class="btn btn-primary btn-sm me-2"
              >
                Agregar
              </button>
              <button @click="eliminarSeleccion" class="btn btn-danger btn-sm">
                Eliminar
              </button>
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <div>
      <h2 class="sidebar-title mb-3">Detalles de la Factura:</h2>

      <table class="table table-striped table-sm text-end">
        <thead>
          <tr>
            <th style="width: 10%">Codigo</th>
            <th style="width: 10%">Nombre</th>
            <th style="width: 10%">Categoría</th>
            <th style="width: 10%">Precio Unitario</th>
            <th style="width: 10%">Cantidad</th>
            <th style="width: 10%">Total</th>
            <th style="width: 10%">Acciones</th>
          </tr>
        </thead>
        <tbody>
          <!-- Verificamos si la lista de productos está vacía -->
          <tr v-if="factura.length === 0">
            <td colspan="6" class="text-center">
              No hay productos en la factura.
            </td>
          </tr>
          <tr v-else v-for="item in factura" :key="item.productoID">
            <td>{{ item.productoID }}</td>
            <td>{{ item.nombre }}</td>
            <td>{{ item.categoriaID.nombre }}</td>
            <td>${{ item.precio }}</td>
            <td>{{ item.cantidad }}</td>
            <td>${{ (item.precio * item.cantidad).toFixed(2) }}</td>
            <td>
              <button
                @click="seleccionarProducto(item)"
                class="btn btn-primary btn-sm me-2"
              >
                Editar
              </button>
              <button
                @click="eliminarProducto(item.productoID)"
                class="btn btn-danger btn-sm"
              >
                Eliminar
              </button>
            </td>
          </tr>
        </tbody>
      </table>

      <!-- Totales, solo visibles si hay productos agregados           -->
      <div class="d-flex flex-column align-items-end me-4">
        <p><strong>Subtotal:</strong> ${{ subTotal.toFixed(2) }}</p>
        <p><strong>Iva 12%:</strong> ${{ iva.toFixed(2) }}</p>
        <p><strong>Total:</strong> ${{ total.toFixed(2) }}</p>
      </div>
    </div>

    <div class="text-end mt-2">
      <button @click="guardarFactura" class="btn btn-dark me-2">
        Guardar Factura
      </button>
      <button @click="eliminarTodosLosProductos" class="btn btn-danger">
        Vaciar Carrito
      </button>
    </div>

    <!---->
  </div>
</template>

<script>
import apiService from "../services/apiService";
import moment from "moment";
import { Modal } from "bootstrap";
import paginationComponent from "../components/paginationComponent.vue";

export default {
  components: {
    paginationComponent,
  },

  data() {
    return {
      cedula: "",
      cedulaError: "",
      nombre1: "",
      clientes: [],
      errorMessage: "",
      clienteSeleccionado: null,

      categorias: [],
      productos: [],
      productoSeleccionado: null,

      nombre: "",
      categoria: "",
      busquedaRealizada: false,
      //cantidades: {},
      stockLocal: {},

      numFact: "",
      fechaActual: moment().format("DD-MM-YYYY"),
      factura: [],
      subTotalFact: 0,
      ivaFact: 0,
      totalFact: 0,
      //Buscar Factura
      numeroFactura: "",
      cedulaCliente: "",
      facturas: [],

      //Paginacion
      currentPage: 1,
      itemsPerPage: 3,
    };
  },

  computed: {
    subTotal() {
      return this.factura.reduce(
        (total, item) => total + item.precio * item.cantidad,
        0
      );
    },

    iva() {
      return this.subTotal * 0.12;
    },

    total() {
      return this.subTotal + this.iva;
    },
    productosConStock() {
      return this.productos.filter(
        (producto) => this.stockLocal[producto.productoID] > 0
      );
    },

    //Paginacion
    clientesPaginated() {
      const start = (this.currentPage - 1) * this.itemsPerPage;
      const end = start + this.itemsPerPage;
      return this.clientes.slice(start, end);
    },
    productosConStockPaginated() {
      const start = (this.currentPage - 1) * this.itemsPerPage;
      const end = start + this.itemsPerPage;
      return this.productosConStock.slice(start, end);
    },
  },

  methods: {
    validateCedula() {
      this.cedula = this.cedula.replace(/\D/g, "");

      if (this.cedula.length === 10) {
        if (!this.isValidCedula(this.cedula)) {
          this.cedulaError = "La cédula ingresada no es válida.";
        } else {
          this.cedulaError = "";
          this.buscarClientes();
        }
      } else if (this.cedula.length === 0) {
        this.cedulaError = ""; // Sin cédula ingresada, no mostrar error
      } else {
        this.cedulaError = "La cédula debe tener exactamente 10 dígitos."; // Si tiene menos de 10 dígitos
      }
    },

    isValidCedula(cedula) {
      // Validación de cédula ecuatoriana
      const provinceCode = parseInt(cedula.substring(0, 2), 10);
      if (provinceCode < 1 || provinceCode > 24) return false; // Códigos de provincia válidos

      // Cálculo de verificación de cédula
      const digits = cedula.split("").map(Number);
      const sum = digits.slice(0, 9).reduce((acc, digit, index) => {
        const value = index % 2 === 0 ? digit * 2 : digit; // Doblar cada segundo dígito
        return acc + (value > 9 ? value - 9 : value); // Sumar y restar 9 si es necesario
      }, 0);
      const remainder = sum % 10;
      const checkDigit = remainder === 0 ? 0 : 10 - remainder;

      return checkDigit === digits[9]; // Verificar el dígito de control
    },

    async cargarClientes() {
      try {
        const response = await apiService.cargarClientes();
        this.clientes = response.data;
      } catch (error) {
        console.error("Error al cargar categorías:", error);
      }
    },

    async buscarClientes() {
      try {
        const response = await apiService.buscarClientes(
          this.cedula,
          this.nombre1
        );
        this.clientes = response.data;

        if (this.clientes.length === 0) {
          this.errorMessage = "Cliente no encontrado";
        } else {
          this.errorMessage = "";
        }
      } catch (error) {
        console.error("Error al buscar clientes:", error);
      }
    },

    seleccionarCliente(cliente) {
      this.clienteSeleccionado = cliente;
      const modalElement = document.getElementById("buscarClientesModal");
      const modalInstance =
        Modal.getInstance(modalElement) || new Modal(modalElement);
      modalInstance.hide();
    },

    resetFields() {
      this.cedula = "";
      this.nombre1 = "";
      this.clienteSeleccionado = null; // Limpia el cliente seleccionado
      this.cedulaError = ""; // Limpia cualquier error
      this.errorMessage = "";
      this.cargarClientes();
    },

    resetFieldsProduct() {
      // Resetea los campos de búsqueda
      this.nombre = "";
      this.categoria = "";
      this.cargarProductos();
    },

    async cargarCategorias() {
      try {
        const response = await apiService.cargarCategorias();
        this.categorias = response.data;
      } catch (error) {
        console.error("Error al cargar categorías:", error);
      }
    },

    async cargarProductos() {
      try {
        const response = await apiService.cargarProductos();
        this.productos = response.data; // Cargar todos los productos inicialmente
        this.productos.forEach((producto) => {
          if (this.stockLocal[producto.productoID] === undefined) {
            this.stockLocal[producto.productoID] = producto.stock;
          }
        });
      } catch (error) {
        console.error("Error al cargar productos:", error);
      }
    },

    async buscarProductos() {
      this.busquedaRealizada = true; // Marca que se ha realizado una búsqueda

      try {
        const response = await apiService.cargarProductos();
        this.productos = response.data.filter((producto) => {
          return (
            (this.nombre === "" ||
              producto.nombre
                .toLowerCase()
                .includes(this.nombre.toLowerCase())) &&
            (this.categoria === "" ||
              producto.categoriaID.categoriaID === this.categoria) &&
            this.stockLocal[producto.productoID] > 0 // Verifica el stock temporal
          );
        });
      } catch (error) {
        console.error("Error al buscar productos:", error);
      }
    },

    seleccionarCategoria() {
      this.buscarProductos(); // Realizamos la búsqueda automáticamente al cambiar la categoría
    },

    seleccionarProducto(producto) {
      this.productoSeleccionado = producto;
      if (!this.productoSeleccionado.cantidad) {
        this.productoSeleccionado.cantidad = 1;
      }
      const modalElement = document.getElementById("buscarProductosModal");
      const modalInstance =
        Modal.getInstance(modalElement) || new Modal(modalElement);
      modalInstance.hide();
    },

    eliminarSeleccion() {
      this.productoSeleccionado = "";
    },

    agregarProducto(producto) {
      const cantidad = producto.cantidad;

      if (cantidad > 0 && cantidad <= producto.stock) {
        const productoExistente = this.factura.find(
          (item) => item.productoID === producto.productoID
        );

        if (!productoExistente) {
          this.factura.push(producto);
          this.stockLocal[producto.productoID] -= cantidad;
        }

        this.actualizarCantidadProducto(producto);
        this.productoSeleccionado = "";
      } else {
        alert(
          "Cantidad no válida. Debe ser menor o igual al stock disponible."
        );
      }
    },

    eliminarProducto(productoID) {
      const index = this.factura.findIndex(
        (item) => item.productoID === productoID
      );
      if (index !== -1) {
        const cantidad = this.factura[index].cantidad;

        if (this.stockLocal[productoID] !== undefined) {
          this.stockLocal[productoID] += cantidad;
        }
        this.factura.splice(index, 1); // Eliminar el producto de la lista
        //this.buscarProductos()
      }
    },

    eliminarTodosLosProductos() {
      // Actualizar el stock local para todos los productos en la factura
      this.factura.forEach((producto) => {
        if (this.stockLocal[producto.productoID] !== undefined) {
          this.stockLocal[producto.productoID] += producto.cantidad;
        }
      });
      this.factura = [];
      this.productoSeleccionado = "";
    },

    actualizarCantidadProducto(item) {
      const productoFactura = this.factura.find(
        (p) => p.productoID === item.productoID
      );
      const productoOriginal = this.productos.find(
        (p) => p.productoID === item.productoID
      );

      if (productoFactura) {
        if (
          productoFactura.cantidad > 0 &&
          productoFactura.cantidad <= productoOriginal.stock
        ) {
          const diferencia = productoOriginal.stock - productoFactura.cantidad;
          this.stockLocal[productoFactura.productoID] = diferencia;
          productoFactura.total =
            productoFactura.precio * productoFactura.cantidad;
          this.calcularTotales();
        } else {
          alert("La cantidad no puede exceder el stock disponible.");
          productoFactura.cantidad = productoOriginal.stock;
          this.calcularTotales();
        }
      }
    },

    calcularTotales() {
      this.subTotalFact = this.factura.reduce(
        (acc, item) => acc + item.precio * item.cantidad,
        0
      );
      this.ivaFact = this.subTotal * 0.12;
      this.totalFact = this.subTotal + this.iva;
    },

    async guardarFactura() {
      if (this.clienteSeleccionado != null && this.factura.length > 0) {
        const confirmar = confirm(
          "¿Está seguro de que desea guardar la factura?"
        );

        if (confirmar) {
          console.log(this.clienteSeleccionado.cedula);
          this.calcularTotales();

          try {
            // Verificar que todos los productos existan en la base de datos antes de crear la factura
            const productosIDs = this.factura.map((item) => item.productoID);
            const response = await apiService.verificarProductosExistentes(
              productosIDs
            );

            if (!response.data.todosExisten) {
              alert(
                "Uno o más productos en la factura ya no existen en la base de datos. Por favor, actualice la lista."
              );
              return; // Salir del método si falta algún producto
            }

            // Crear la factura solo si todos los productos existen
            const facturaResponse = await apiService.crearFactura({
              cedulaCliente: this.clienteSeleccionado.cedula,
              subTotal: this.subTotalFact,
              iva: parseFloat(this.ivaFact.toFixed(2)),
              total: this.totalFact,
              detalles: this.factura.map((item) => ({
                productoID: item.productoID,
                precio: item.precio,
                cantidad: item.cantidad,
                subtotal: item.precio * item.cantidad,
              })),
            });

            console.log("Factura guardada:", facturaResponse.data);
            alert("Transacción completada");
            this.factura = []; // Limpiar la lista de productos después de guardar la factura
            window.location.reload();
            this.obtener_facturas();
          } catch (error) {
            console.error("Error al guardar la factura:", error);
            alert("Error al guardar la factura. Intente nuevamente.");
          }
        } else {
          alert("Transacción cancelada.");
        }
      } else {
        alert("Agregue un producto y seleccione un cliente");
      }
    },

    async obtener_facturas() {
      try {
        const response = await apiService.obtenerNumFact();
        this.numFact = response.data.total_facturas + 1;
      } catch (error) {
        console.error("Error al obtener facturas", error);
      }
    },
  },

  created() {
    this.cargarCategorias();
    this.cargarProductos();

    if (!this.cedula && !this.nombre1) {
      this.cargarClientes();
    }
    this.obtener_facturas();
  },
};
</script>

<style scoped src="../assets/styles.css"></style>
