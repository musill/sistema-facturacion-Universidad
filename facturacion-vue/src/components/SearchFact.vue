<template>
  <h2 class="text-center mb-3">Buscar Factura</h2>
  <div class="container mt-3">
    <div class="row mb-3">
      <div class="col-md-4">
        <label for="numeroFactura" class="form-label">Número de Factura:</label>
        <input type="number" v-model="numeroFactura" class="form-control" min="1" @input="validateNumeroFactura"
          placeholder="Ingrese el número de la factura" id="numeroFactura" />
      </div>
      <div class="col-md-4">
        <label for="cedulaCliente" class="form-label">Cédula del Cliente:</label>
        <input type="text" v-model="cedulaCliente" class="form-control" maxlength="10" @input="validateCedula"
          placeholder="Ingrese la cédula del cliente" id="cedulaCliente" />
      </div>

      <div class="col-md-4 d-flex align-items-end">
        <button @click="resetFields" class="btn btn-danger w-50">Borrar</button>
      </div>

      <div class="col-md-4">
      </div>

      <div class="col-md-4">
        <div v-if="cedulaError" class="text-danger mt-1">
          {{ cedulaError }}
        </div>
      </div>
    </div>
  </div>

  <div class="mt-4">
    <h3 class="sidebar-title mb-3">Resultados de Facturas:</h3>
    <table class="table table-striped text-end">
      <thead>
        <tr>
          <th>Factura ID</th>
          <th>Fecha</th>
          <th>Cédula del Cliente</th>
          <th>Nombre del Cliente</th>
          <th>Total</th>
          <th>Acción</th>
        </tr>
      </thead>
      <tbody>
        <tr v-if="paginatedFacturas.length === 0">
          <td colspan="6" class="text-center">No existen registros.</td>
        </tr>
        <tr v-for="factura in paginatedFacturas" :key="factura.facturaID">
          <td>{{ factura.facturaID }}</td>
          <td>{{ formatDate(factura.fecha) }}</td>
          <td>{{ factura.cedulaCliente.cedula }}</td>
          <td>{{ factura.cedulaCliente.nombre1 }} {{ factura.cedulaCliente.apellido1 }}</td>
          <td>${{ factura.total }}</td>
          <td>
            <!-- Botón Ver para abrir el modal -->
            <button type="button" class="btn btn-dark" @click="verFactura(factura)">
              Ver
            </button>
          </td>
        </tr>
      </tbody>
    </table>
    <paginationComponent :total-items="facturas.length" :items-per-page="itemsPerPage" v-model="currentPage" />
  </div>

  <div class="modal fade" id="facturaModal" tabindex="-1" aria-labelledby="facturaModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-xl-custom">
      <div class="modal-content">
        <div ref="facturaContent" id="facturaContent">
          <div class="modal-header">
            <h5 class="modal-title" id="facturaModalLabel">Datos de la Factura</h5>
            <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
          </div>
          <div class="modal-body mt-2">
            <p><strong>Factura Nº:</strong> {{ factura.facturaID }}</p>
            <p><strong>Fecha de emision:</strong> {{ formatDate(factura.fecha) }}</p>
            <h3 class="sidebar-title mb-3">Datos del Cliente: </h3>
            <div class="cliente-info mt-3">
              <div v-if="factura && factura.cedulaCliente" class="column">
                <p><strong>Cédula: </strong><br>{{ factura.cedulaCliente.cedula }}</p>
                <p><strong>Nombre: </strong><br>{{ factura.cedulaCliente.nombre1 }} {{ factura.cedulaCliente.nombre2 }}
                  {{
                    factura.cedulaCliente.apellido1 }} {{ factura.cedulaCliente.apellido2 }}</p>
              </div>
              <div v-if="factura && factura.cedulaCliente" class="column">
                <p><strong>Celular: </strong><br> +593 {{ factura.cedulaCliente.celular }}</p>
                <p><strong>Correo: </strong><br>{{ factura.cedulaCliente.email }}</p>
              </div>
              <div v-if="factura && factura.cedulaCliente" class="column">
                <p><strong>Direccion: </strong><br>{{ factura.cedulaCliente.direccion }}</p>
              </div>
            </div>

            <div>
              <h3 class="sidebar-title mb-3">Detalles de Facturas:</h3>
              <table class="table table-striped table-sm text-end">
                <thead>
                  <tr>
                    <th style="width: 20%;">Codigo</th>
                    <th style="width: 20%;">Nombre</th>
                    <th style="width: 20%;">Categoría</th>
                    <th style="width: 20%;">Precio Unitario</th>
                    <th style="width: 20%;">Cantidad</th>
                    <th style="width: 20%;">Subtotal</th>
                  </tr>
                </thead>
                <tbody>
                  <tr v-for="item in detalles" :key="item.productoID">
                    <td>{{ item.productoID.productoID }}</td>
                    <td>{{ item.productoID.nombre }}</td>
                    <td>{{ item.productoID.categoriaID.nombre }}</td>
                    <td>${{ item.precio }}</td>
                    <td> {{ item.cantidad }}</td>
                    <td>${{ item.subtotal }}</td>
                    <td>
                    </td>
                  </tr>
                </tbody>
              </table>
              <div class="d-flex flex-column align-items-end me-2">
                <p v-if="factura"><strong>Subtotal:</strong> ${{ factura.subTotal }}</p>
                <p v-if="factura"><strong>IVA 12%:</strong> ${{ factura.iva }}</p>
                <p v-if="factura"><strong>Total:</strong> ${{ factura.total }}</p>
              </div>
            </div>
          </div>
        </div>

        <div class="modal-footer">
          <button @click="verPDF" class="btn btn-secondary">Ver PDF</button>
          <button type="button" class="btn btn-dark" data-bs-dismiss="modal">Cerrar</button>
        </div>
      </div>
    </div>
  </div>
</template>

<script>
import apiService from "../services/apiService";
import paginationComponent from "../components/paginationComponent.vue";
import { Modal } from 'bootstrap';
import html2pdf from 'html2pdf.js';

//import DetailsFact from "../views/DetailsFact.vue";

export default {
  components: {
    paginationComponent,
    //DetailsFact
  },
  data() {
    return {
      numeroFactura: "",
      cedulaCliente: "",
      cedulaError: "",
      facturas: [],
      currentPage: 1,
      itemsPerPage: 6,


      //Modal
      facturaIDSeleccionada: "",
      factura: {},
      detalles: [],
      errorDetalles: false,
    };
  },

  computed: {
    paginatedFacturas() {
      const start = (this.currentPage - 1) * this.itemsPerPage;
      return this.facturas.slice(start, start + this.itemsPerPage);
    }
  },

  methods: {
    verFactura(factura) {
      this.facturaIDSeleccionada = factura.facturaID; // Asigna el ID de la factura seleccionada
      this.traerFactura(this.facturaIDSeleccionada);

      this.traerDetalles(this.facturaIDSeleccionada);
      this.abrirModalFactura(); // Abre el modal
    },

    abrirModalFactura() {
      const modal = new Modal(document.getElementById('facturaModal'));
      modal.show();
      this.facturaIDSeleccionada = "";
    },

    async traerFactura(facturaID) {
      const response = await apiService.buscarFacturaPorId(facturaID);
      this.factura = response.data;
    },

    async traerDetalles(facturaID) {
      try {
        const response = await apiService.buscarDetallesPorId(facturaID);
        this.detalles = response.data;
      } catch (error) {
        console.error('Error al traer detalles:', error);
        this.errorDetalles = true;
      }
    },

    validateNumeroFactura() {
      if (this.numeroFactura < 1) {
        this.numeroFactura = 1;
      }
      this.buscarFactura();
    },
    
    validateCedula() {
      // Filtrar entrada para que solo contenga dígitos
      this.cedulaCliente = this.cedulaCliente.replace(/\D/g, "");

      // Validar longitud
      if (this.cedulaCliente.length === 10) {
        // Validar que la cédula sea válida
        if (!this.isValidCedula(this.cedulaCliente)) {
          this.cedulaError = "La cédula ingresada no es válida.";
        } else {
          this.cedulaError = ""; // Si es válida, limpiar el error
          this.buscarFactura();
        }
      } else if (this.cedulaCliente.length === 0) {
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

    async buscarFactura() {
      try {
        if (!this.numeroFactura && !this.cedulaCliente) {
          alert(
            "Por favor, llena al menos uno de los campos (Numero de la factura o Cedula)."
          );
          return;
        }
        const response = await apiService.buscarFactura(
          this.numeroFactura,
          this.cedulaCliente
        );
        this.facturas = response.data;
        this.currentPage = 1; // Resetear la página actual a 1 cuando se busca
      } catch (error) {
        console.error("Error al buscar facturas:", error);
      }
    },

    resetFields() {
      // Resetea los campos de búsqueda
      this.cedulaCliente = "";
      this.numeroFactura = "";
      this.cedulaError = "";
      this.cargarFacturas();
    },


    async cargarFacturas() {
      try {
        const response = await apiService.buscarFactura(
          this.numeroFactura,
          this.cedulaCliente
        );
        this.facturas = response.data;
        this.currentPage = 1; // Resetear la página actual a 1 cuando se busca
      } catch (error) {
        console.error("Error al buscar facturas:", error);
      }
    },

    seleccionarFactura(factura) {
      this.$router.push(`/factura/${factura.facturaID}`);
    },

    formatDate(dateString) {
      const date = new Date(dateString);
      const day = String(date.getDate()).padStart(2, "0");
      const month = String(date.getMonth() + 1).padStart(2, "0"); // Enero es 0
      const year = date.getFullYear();
      const hours = String(date.getHours()).padStart(2, "0");
      const minutes = String(date.getMinutes()).padStart(2, "0");
      const seconds = String(date.getSeconds()).padStart(2, "0");
      return `${day}-${month}-${year} ${hours}:${minutes}:${seconds}`;
    },

    verPDF() {
      const element = this.$refs.facturaContent;
      const options = {
        margin: 1,
        filename: `factura_${this.factura.facturaID}.pdf`,
        image: { type: 'jpeg', quality: 0.98 },
        html2canvas: { scale: 2 },
        jsPDF: { unit: 'in', format: 'letter', orientation: 'portrait' },
      };

      html2pdf()
        .from(element)
        .set(options)
        .outputPdf('dataurlnewwindow'); // Abre el PDF en una nueva pestaña
    }
  },

  created() {
    this.cargarFacturas();
  },
};
</script>

<style scoped src="../assets/styles.css"></style>
