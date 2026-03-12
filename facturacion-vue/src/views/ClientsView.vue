<template>
    <h2 class="text-center mb-3">Gestión de Clientes</h2>
    <div class="container mt-3">
        <form class="row mb-3" @submit.prevent="modoEdicion ? actualizarCliente() : crearCliente()">
            <div class="col-md-3">
                <label for="cedulaCliente" class="form-label">Cédula del Cliente:</label>
                <input type="text" id="cedula" class="form-control" placeholder="Ingrese la cédula del cliente"
                    v-model="cliente.cedula" required :disabled="modoEdicion" @input="validateCedula" />

                <div v-if="cedulaError" class="text-danger mt-1">
                    {{ cedulaError }}
                </div>
            </div>
            <div class="col-md-3">
                <label for="nombre1" class="form-label">Nombre 1:</label>
                <input type="text" id="nombre1" class="form-control" v-model="cliente.nombre1"
                    placeholder="Ingrese el primer nombre del cliente" required @input="validateText"
                    pattern="^[A-Za-z]+$" title="Solo se permiten letras, sin espacios ni caracteres especiales." />
            </div>

            <div class="col-md-3">
                <label for="nombre2" class="form-label">Nombre 2(opcional):</label>
                <input type="text" id="nombre2" class="form-control" v-model="cliente.nombre2"
                    placeholder="Ingrese el segundo nombre del cliente" @input="validateText" pattern="^[A-Za-z]+$"
                    title="Solo se permiten letras, sin espacios ni caracteres especiales." />

            </div>

            <div class="col-md-3">
                <label for="apellido1" class="form-label">Apellido 1:</label>
                <input type="text" id="apellido1" class="form-control" v-model="cliente.apellido1"
                    placeholder="Ingrese el primer apellido del cliente" required @input="validateText"
                    pattern="^[A-Za-z]+$" title="Solo se permiten letras, sin espacios ni caracteres especiales." />
            </div>

            <div class="col-md-3">
                <label for="apellido2" class="form-label">Apellido 2(opcional):</label>
                <input type="text" id="apellido2" class="form-control" v-model="cliente.apellido2"
                    placeholder="Ingrese el segundo apellido del cliente" @input="validateText" pattern="^[A-Za-z]+$"
                    title="Solo se permiten letras, sin espacios ni caracteres especiales." />
            </div>

            <div class="col-md-3">
                <label for="celular" class="form-label">Celular:</label>
                <input type="text" id="celular" class="form-control" v-model="cliente.celular"
                    placeholder="Ingrese el segundo nombre del cliente" required @input="validateNumero" />
            </div>

            <div class="col-md-3">
                <label for="direccion" class="form-label">Direccion:</label>
                <input type="text" id="direccion" class="form-control" v-model="cliente.direccion"
                    placeholder="Ingrese la direccion del cliente" required />
            </div>

            <div class="col-md-3">
                <label for="email" class="form-label">Correo:</label>
                <input type="email" id="email" class="form-control" v-model="cliente.email"
                    placeholder="Ingrese el email del cliente" required :disabled="modoEdicion" />
            </div>

            <div class="col-md-3">
                <label for="password" class="form-label">{{
                    modoEdicion ? "Nueva contraseña (Opcional):" : "Contraseña:"
                    }}</label>
                <input type="password" id="password" class="form-control" v-model="cliente.password"
                    placeholder="Ingrese la contraseña del usuario" :required="!modoEdicion" maxlength="10" />
                <small v-if="cliente.password" class="form-text text-muted">
                    La contraseña debe tener:
                    <ul>
                        <li
                            v-bind:class="{ 'text-success': passwordValidations.length, 'text-danger': !passwordValidations.length }">
                            Entre 4 y 10 caracteres.</li>

                        <li v-bind:class="{
                            'text-success': passwordValidations.number,
                            'text-danger': !passwordValidations.number,
                        }">
                            Un número.
                        </li>
                        <li v-bind:class="{
                            'text-success': passwordValidations.uppercase,
                            'text-danger': !passwordValidations.uppercase,
                        }">
                            Una letra mayúscula.
                        </li>
                        <li v-bind:class="{
                            'text-success': passwordValidations.special,
                            'text-danger': !passwordValidations.special,
                        }">
                            Un carácter especial.
                        </li>
                    </ul>
                </small>
            </div>


            <div class="col-md-4">
                <label for="password" class="form-label">&nbsp;</label>
                <div class="d-flex align-items-start">
                    <button type="submit" class="btn btn-dark w-50 me-2">
                        {{ modoEdicion ? "Actualizar" : "Crear" }} Usuario
                    </button>
                    <button type="button" class="btn btn-danger w-50" @click="limpiarFormulario()">
                        Borrar campos
                    </button>
                </div>
            </div>
        </form>
        <br>

        <div class="mb-4">
            <h3 class="sidebar-title mb-3">Buscar Clientes:</h3>
            <div class="row">
                <div class="col-md-4">
                    <input type="text" v-model="cedulaC" class="form-control" placeholder="Buscar por cédula"
                        @input="validateCedula2" maxlength="10" />
                    <div v-if="cedulaError2" class="text-danger">{{ cedulaError2 }}</div>
                </div>
                <div class="col-md-4">
                    <input type="text" v-model="nombreC" class="form-control" placeholder="Buscar por nombre"
                        @input="buscarC" />
                </div>
                <div class="col-md-4">
                    <button type="button" @click="resetFields" class="btn btn-danger">Limpiar Búsqueda</button>
                </div>
            </div>
        </div>


        <div class="mt-4">
            <h3 class="sidebar-title mb-3">Resultados de Clientes:</h3>
            <table class="table table-striped text-end">
                <thead>
                    <tr>
                        <th>Cédula</th>
                        <th>Nombre Completo</th>
                        <th>Celular</th>
                        <th>Direccion</th>
                        <th>Email</th>
                        <th>Acciones</th>
                    </tr>
                </thead>
                <tbody>
                    <tr v-if="paginatedClientes.length === 0">
                        <td colspan="6" class="text-center">No existen registros.</td>
                    </tr>
                    <tr v-for="cli in paginatedClientes" :key="cli.cedula">
                        <td>{{ cli.cedula }}</td>
                        <td>{{ cli.nombre1 }} {{ cli.nombre2 }} {{ cli.apellido1 }} {{ cli.apellido2 }}</td>
                        <td>{{ cli.celular }}</td>
                        <td>{{ cli.direccion }}</td>
                        <td>{{ cli.email }}</td>
                        <td>
                            <button @click="cargarCliente(cli)" class="btn btn-dark me-2">Editar</button>
                            <button :disabled="cli.tiene_facturas" @click="eliminarCliente(cli.cedula)"
                                class="btn btn-danger" :class="{ 'disabled': cli.tiene_facturas }">
                                Eliminar
                            </button>
                        </td>

                    </tr>
                </tbody>
            </table>
            <paginationComponent :total-items="clientes.length" :items-per-page="itemsPerPage" v-model="currentPage" />

        </div>
    </div>
</template>

<script>
import apiService from "../services/apiService";
import paginationComponent from "../components/paginationComponent.vue";

export default {
    components: {
        paginationComponent,
    },

    data() {
        return {
            clientes: [],
            cliente: {
                cedula: "",
                nombre1: "",
                nombre2: "",
                apellido1: "",
                apellido2: "",
                celular: "",
                direccion: "",
                email: "",
                tiene_facturas: "",
                password: "",
                imagen: ""
            },
            cedulaCliente: "",
            cedulaError: "",
            modoEdicion: false, // Cambia a true si estás editando
            currentPage: 1,
            itemsPerPage: 6,
            cedulaC: "",
            nombreC: "",
            cedulaError2: ""
        };
    },
    computed: {
        paginatedClientes() {
            const start = (this.currentPage - 1) * this.itemsPerPage;
            return this.clientes.slice(start, start + this.itemsPerPage);
        },
        passwordValidations() {
            return {
                length:
                    this.cliente.password.length >= 4 && this.cliente.password.length <= 10, // Validación de longitud
                number: /\d/.test(this.cliente.password),
                uppercase: /[A-Z]/.test(this.cliente.password),
                special: /[!@#$%^&*(),.?":{}|<>]/.test(this.cliente.password),
            };
        },
    },

    methods: {
        async buscarC() {
            try {
                const response = await apiService.buscarClientes(
                    this.cedulaC,
                    this.nombreC
                );
                this.clientes = response.data;

                if (this.clientes.length === 0) {
                    this.errorMessage = 'Cliente no encontrado';
                } else {
                    this.errorMessage = '';
                }
            } catch (error) {
                console.error("Error al buscar clientes:", error);
            }
        },

        validateText(event) {
            // Remueve caracteres no permitidos
            event.target.value = event.target.value.replace(/[^A-Za-z]/g, '');
        },
        isDuplicateCedula(cedula) {
            return this.clientes.some(cliente => cliente.cedula === cedula);
        },

        isDuplicateEmail(email) {
            return this.clientes.some((user) => user.email === email);
        },

        validateCedula() {
            this.cliente.cedula = this.cliente.cedula.replace(/\D/g, "");

            if (this.cliente.cedula.length > 10) {
                this.cliente.cedula = this.cliente.cedula.slice(0, 10);
            }

            if (this.cliente.cedula.length === 10) {
                if (!this.isValidCedula(this.cliente.cedula)) {
                    this.cedulaError = "La cédula ingresada no es válida.";
                } else {
                    this.cedulaError = "";
                }
            } else {
                this.cedulaError = "La cédula debe tener exactamente 10 dígitos.";
            }
        },

        validateCedula2() {
            this.cedulaC = this.cedulaC.replace(/\D/g, "");

            if (this.cedulaC.length > 10) {
                this.cedulaC = this.cedulaC.slice(0, 10);
            }

            if (this.cedulaC.length === 10) {
                if (!this.isValidCedula(this.cedulaC)) {
                    this.cedulaError2 = "La cédula ingresada no es válida.";
                } else {
                    this.cedulaError2 = "";
                    this.buscarC();
                }
            } else {
                this.cedulaError2 = "La cédula debe tener exactamente 10 dígitos.";
            }
        },

        isValidCedula(cedula) {
            let total = 0;
            const longitud = 10;
            const digitoRegion = parseInt(cedula.substring(0, 2));

            if (digitoRegion >= 1 && digitoRegion <= 24 && cedula.length === longitud) {
                for (let i = 0; i < longitud - 1; i++) {
                    let numero = parseInt(cedula.charAt(i));
                    if (i % 2 === 0) {
                        numero *= 2;
                        if (numero > 9) numero -= 9;
                    }
                    total += numero;
                }
                const digitoVerificador = parseInt(cedula.charAt(longitud - 1));
                const residuo = total % 10;
                return residuo === 0 ? digitoVerificador === 0 : 10 - residuo === digitoVerificador;
            }
            return false;
        },

        validateNumero() {
            // Filtrar entrada para que solo contenga números
            this.cliente.celular = this.cliente.celular.replace(/\D/g, "");

            // Limitar a 10 dígitos
            if (this.cliente.celular.length > 10) {
                this.cliente.celular = this.cliente.celular.slice(0, 10);
            }
        },



        // Cargar todos los clientes
        async cargarClientes() {
            try {
                const response = await apiService.getClientes();
                this.clientes = response.data;
            } catch (error) {
                console.error("Error al cargar clientes:", error);
            }
        },

        // Crear un nuevo cliente
        async crearCliente() {
            if (!this.passwordValidations.length || !this.passwordValidations.number || !this.passwordValidations.uppercase || !this.passwordValidations.special) {
                alert("La contraseña no cumple con los requisitos.");
                return;
            }
            if (this.isDuplicateCedula(this.cliente.cedula)) {
                alert("La cédula ingresada ya está registrada.");
                return;
            }
            if (this.isDuplicateEmail(this.cliente.email)) {
                alert("El email ingresado ya está registrado.");
                return;
            }
            try {
                await apiService.crearCliente(this.cliente);
                alert("Cliente creado correctamente");
                this.limpiarFormulario();
                this.cargarClientes();
            } catch (error) {
                console.error("Error al crear cliente:", error);
            }
        },
        // Cargar cliente para edición
        cargarCliente(cliente) {
            this.cliente = { ...cliente };
            this.modoEdicion = true;
        },
        // Actualizar un cliente existente
        async actualizarCliente() {
            try {
                if (this.cliente.password && (
                    !this.passwordValidations.length ||
                    !this.passwordValidations.number ||
                    !this.passwordValidations.uppercase ||
                    !this.passwordValidations.special
                )) {
                    alert("La contraseña no cumple con los requisitos.");
                    return;
                }
                const usuarioActualizado = {
                    ...this.cliente, // Copia los datos actuales
                };

                if (!usuarioActualizado.password) {
                    delete usuarioActualizado.password; // Elimina el campo si está vacío o nulo
                }

                if (!usuarioActualizado.imagen || usuarioActualizado.imagen) {
                    delete usuarioActualizado.imagen;
                }

                const response = await apiService.actualizarCliente(
                    usuarioActualizado.cedula,
                    usuarioActualizado
                );

                if (response.data) {
                    this.cliente = response.data;
                    alert("Cliente actualizado correctamente");
                }
                this.limpiarFormulario();
                this.cargarClientes();
            } catch (error) {
                console.error("Error al actualizar cliente:", error);
            }
        },
        // Eliminar un cliente
        async eliminarCliente(cedula) {
            if (confirm("¿Estás seguro de que deseas eliminar este cliente?")) {
                try {
                    await apiService.eliminarCliente(cedula);
                    alert("Cliente eliminado correctamente");
                    this.limpiarFormulario();
                    this.cargarClientes();
                } catch (error) {
                    console.error("Error al eliminar cliente:", error);
                }
            }
        },
        // Limpiar formulario
        limpiarFormulario() {
            this.cliente = "";
            this.modoEdicion = false;
        },
        resetFields() {
      this.cedulaC = "";
      this.nombreC = "";
      this.cargarClientes();
    },
    },

    mounted() {
        this.cargarClientes();
    },
};
</script>
<style>
.sidebar-title {
    margin: 0;
    font-size: 1.2em;
}
</style>