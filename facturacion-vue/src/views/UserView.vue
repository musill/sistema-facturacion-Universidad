<template>
  <h2 class="text-center mb-3">Gestión de Usuarios</h2>
  <div class="container mt-3">
    <form
      class="row mb-3"
      @submit.prevent="modoEdicion ? actualizarUsuario() : crearUsuario()"
    >
      <div class="col-md-4">
        <label for="cedula" class="form-label">Cedula:</label>
        <input
          :disabled="modoEdicion"
          type="text"
          id="cedula"
          class="form-control"
          v-model="user.cedula"
          placeholder="Ingrese la cedula del usuario"
          required
          @input="validateCedula"
        />
        <div v-if="cedulaError" class="text-danger mt-1">
          {{ cedulaError }}
        </div>
      </div>

      <div class="col-md-4">
        <label for="nombre" class="form-label">Nombre de usuario:</label>
        <input
          type="text"
          id="nombre"
          class="form-control"
          v-model="user.username"
          placeholder="Ingrese el nombre de usuario"
          required
        />
      </div>

      <div class="col-md-4">
        <label for="email" class="form-label">Correo:</label>
        <input
          :disabled="modoEdicion"
          type="email"
          id="email"
          class="form-control"
          v-model="user.email"
          placeholder="Ingrese el email del usuario"
          required
        />
      </div>

      <div class="col-md-4">
        <label for="rol" class="form-label">Rol:</label>
        <select id="rol" class="form-select" v-model="user.role" required>
          <option disabled value="">Seleccione el rol del usuario</option>
          <option value="ADMIN">Administrador</option>
          <option value="USER">Usuario</option>
        </select>
      </div>

      <div class="col-md-4">
        <label for="password" class="form-label">{{
          modoEdicion ? "Nueva contraseña (Opcional):" : "Contraseña:"
        }}</label>
        <input
          type="password"
          id="password"
          class="form-control"
          v-model="user.password"
          placeholder="Ingrese la contraseña del usuario"
          :required="!modoEdicion"
          maxlength="10"
        />
        <small v-if="user.password" class="form-text text-muted">
          La contraseña debe tener:
          <ul>
            <li
              v-bind:class="{
                'text-success': passwordValidations.length,
                'text-danger': !passwordValidations.length,
              }"
            >
              Entre 4 y 10 caracteres.
            </li>

            <li
              v-bind:class="{
                'text-success': passwordValidations.number,
                'text-danger': !passwordValidations.number,
              }"
            >
              Un número.
            </li>
            <li
              v-bind:class="{
                'text-success': passwordValidations.uppercase,
                'text-danger': !passwordValidations.uppercase,
              }"
            >
              Una letra mayúscula.
            </li>
            <li
              v-bind:class="{
                'text-success': passwordValidations.special,
                'text-danger': !passwordValidations.special,
              }"
            >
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
          <button
            type="button"
            class="btn btn-danger w-50"
            @click="limpiarFormulario()"
          >
            Cancelar
          </button>
        </div>
      </div>
    </form>

    <br />

    <div class="mb-4">
      <h3 class="sidebar-title mb-3">Buscar Clientes:</h3>
      <div class="row">
        <div class="col-md-4">
          <input
            type="text"
            v-model="cedulaC"
            class="form-control"
            placeholder="Buscar por cédula"
            @input="validateCedula2"
            maxlength="10"
          />
          <div v-if="cedulaError2" class="text-danger">{{ cedulaError2 }}</div>
        </div>
        <div class="col-md-4">
          <input
            type="text"
            v-model="nombreC"
            class="form-control"
            placeholder="Buscar por nombre"
            @input="buscarC"
          />
        </div>
        <div class="col-md-4">
          <button type="button" @click="resetFields" class="btn btn-danger">
            Limpiar Búsqueda
          </button>
        </div>
      </div>
    </div>

    <div class="mt-4">
      <h3 class="sidebar-title mb-3">Listado de Usuarios:</h3>
      <table class="table table-striped text-end">
        <thead>
          <tr>
            <th>Usuario ID</th>
            <th>Cedula</th>
            <th>Nombre de usuario</th>
            <th>Correo</th>
            <th>Rol</th>
            <th>Acciones</th>
          </tr>
        </thead>
        <tbody>
          <tr v-if="paginatedUser.length === 0">
            <td colspan="5" class="text-center">No existen registros.</td>
          </tr>
          <tr v-for="user in paginatedUser" :key="user.id">
            <td>{{ user.id }}</td>
            <td>{{ user.cedula }}</td>
            <td>{{ user.username }}</td>
            <td>{{ user.email }}</td>
            <td>{{ user.role || "Sin Grupo" }}</td>
            <td>
              <button
                :disabled="!user.is_blocked"
                @click="unlockUser(user.id)"
                class="btn btn-secondary me-2"
              >
                Desbloquear
              </button>
              <button @click="cargarUser(user)" class="btn btn-dark me-2">
                Editar
              </button>
              <button @click="eliminarUsuario(user.id)" class="btn btn-danger">
                Eliminar
              </button>
            </td>
          </tr>
        </tbody>
      </table>
      <paginationComponent
        :total-items="users.length"
        :items-per-page="itemsPerPage"
        v-model="currentPage"
      />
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
      perfil: "",
      users: [],
      user: {
        id: "",
        username: "",
        email: "",
        password: "",
        role: "",
        is_blocked: "",
        failed_login_attempts: "",
      },
      cedulaC: "",
      nombreC: "",
      cedulaError2: "",
      nombredeUsuario: "",
      modoEdicion: false,
      cedulaError: "",
      currentPage: 1,
      itemsPerPage: 6,
      usuario: "",
    };
  },
  computed: {
    paginatedUser() {
        if (!Array.isArray(this.users)) {
            console.error('Error: "users" no es un arreglo');
            return [];
        }

        const filteredUsers = this.users.filter(
            (user) => user.email !== this.perfil.email
        );
        const start = (this.currentPage - 1) * this.itemsPerPage;
        return filteredUsers.slice(start, start + this.itemsPerPage);
    },

    passwordValidations() {
      return {
        length:
          this.user.password.length >= 4 && this.user.password.length <= 10, // Validación de longitud
        number: /\d/.test(this.user.password),
        uppercase: /[A-Z]/.test(this.user.password),
        special: /[!@#$%^&*(),.?":{}|<>]/.test(this.user.password),
      };
    },
  },

  methods: {
    async buscarC() {
    try {
        const response = await apiService.buscarUsuario2(this.cedulaC, this.nombreC);

        // Asegúrate de que la respuesta sea un arreglo
        if (Array.isArray(response.data)) {
            this.users = response.data;
        } else if (response.data) {
            this.users = [response.data]; // Si es un objeto, conviértelo en un arreglo
        } else {
            this.users = [];
        }

        // Manejo de error en caso de no encontrar usuarios
        if (this.users.length === 0) {
            this.errorMessage = "Usuario no encontrado";
        } else {
            this.errorMessage = "";
        }
    } catch (error) {
        console.error("Error al buscar clientes:", error);
        this.errorMessage = "Ocurrió un error al buscar usuarios";
    }
},


    async cargarPerfil() {
      const storedUser = localStorage.getItem("userConected");
      if (storedUser) {
        this.perfil = JSON.parse(storedUser); // Convertir de JSON a objeto
      }
    },
    isDuplicateEmail(email) {
      return this.users.some((user) => user.email === email);
    },

    isDuplicateCedula(cedula) {
      return this.users.some((user) => user.cedula === cedula);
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

    validateCedula() {
      this.user.cedula = this.user.cedula.replace(/\D/g, "");

      if (this.user.cedula.length > 10) {
        this.user.cedula = this.user.cedula.slice(0, 10);
      }

      if (this.user.cedula.length === 10) {
        if (!this.isValidCedula(this.user.cedula)) {
          this.cedulaError = "La cédula ingresada no es válida.";
        } else {
          this.cedulaError = "";
        }
      } else {
        this.cedulaError = "La cédula debe tener exactamente 10 dígitos.";
      }
    },

    isValidCedula(cedula) {
      let total = 0;
      const longitud = 10;
      const digitoRegion = parseInt(cedula.substring(0, 2));

      if (
        digitoRegion >= 1 &&
        digitoRegion <= 24 &&
        cedula.length === longitud
      ) {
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
        return residuo === 0
          ? digitoVerificador === 0
          : 10 - residuo === digitoVerificador;
      }
      return false;
    },
    /////////////////////

    async cargarUsuarios() {
      try {
        const response = await apiService.getUsers();
        this.users = response.data;
      } catch (error) {
        console.error("Error al cargar usuarios:", error);
      }
    },

    // Crear usuario
    async crearUsuario() {
      try {
        if (
          !this.passwordValidations.length ||
          !this.passwordValidations.number ||
          !this.passwordValidations.uppercase ||
          !this.passwordValidations.special
        ) {
          alert("La contraseña no cumple con los requisitos.");
          return;
        }
        //if (this.isDuplicateCedula(this.user.cedula)) {
        //    alert("La cédula ingresada ya está registrada.");
        //    return;
        //}

        //if (this.isDuplicateEmail(this.user.email)) {
        //    alert("El email ingresado ya está registrado.");
        //    return;
        //}

        await apiService.createUser(this.user);
        alert("Usuario creado con éxito");
        this.limpiarFormulario();
        this.cargarUsuarios();
      } catch (error) {
        if (error.response && error.response.data) {
          this.errors = error.response.data;
          this.showErrorsAsAlerts();
        } else {
          alert(
            "Hubo un error al crear el usuario. Intenta de nuevo más tarde."
          );
        }
      }
    },

    showErrorsAsAlerts() {
      // Recorremos los errores y mostramos cada mensaje como una alerta
      for (const [field, messages] of Object.entries(this.errors)) {
        messages.forEach((message) => {
          alert(`${field}: ${message}`); // Mostrar el error en una alerta
        });
      }
    },

    async actualizarUsuario() {
      try {
        if (
          this.user.password &&
          (!this.passwordValidations.length ||
            !this.passwordValidations.number ||
            !this.passwordValidations.uppercase ||
            !this.passwordValidations.special)
        ) {
          alert("La contraseña no cumple con los requisitos.");
          return;
        }

        const usuarioActualizado = {
          ...this.user, // Copia los datos actuales
        };

        if (!usuarioActualizado.password) {
          delete usuarioActualizado.password; // Elimina el campo si está vacío o nulo
        }

        const response = await apiService.updateUser(
          usuarioActualizado.id,
          usuarioActualizado
        );
        if (response.data) {
          this.user = response.data;
          alert("Usuario actualizado correctamente.");
        }
        this.limpiarFormulario();
        this.cargarUsuarios();
      } catch (error) {
        console.error("Error al actualizar el usuario:", error);
        alert("Ocurrió un error al actualizar el usuario.");
      }
    },

    // Eliminar usuario
    async eliminarUsuario(id) {
      if (confirm("¿Desea eliminar este usuario?")) {
        try {
          await apiService.deleteUser(id);
          alert("Usuario eliminado con éxito");
          this.cargarUsuarios();
        } catch (error) {
          console.error("Error al eliminar usuario:", error);
        }
      }
    },

    //Desbloquear user
    async unlockUser(id) {
      if (confirm("Desea desbloquear a este usuario?")) {
        try {
          await apiService.unlockUser(id);
          alert("Usuario desbloqueado con éxito");
          this.cargarUsuarios();
        } catch (error) {
          console.error("Error al desbloquear el usuario:", error);
        }
      }
    },

    // Cargar usuario en formulario
    cargarUser(user) {
      this.user = {
        id: user.id,
        username: user.username,
        email: user.email,
        role: user.role,
        cedula: user.cedula,
        is_blocked: user.is_blocked,
        failed_login_attempts: user.failed_login_attempts,
      };
      this.modoEdicion = true;
    },
    // Limpiar formulario
    limpiarFormulario() {
      this.user = {
        id: "",
        username: "",
        email: "",
        password: "",
        role: "",
        cedula: "",
        is_blocked: "",
        failed_login_attempts: "",
      };
      this.modoEdicion = false;
    },
    resetFields() {
      this.cedulaC = "";
      this.nombreC = "";
      this.cedulaError2 = "";
      this.cargarUsuarios();
    },
  },
  mounted() {
    this.cargarUsuarios();
    this.cargarPerfil();
  },
};
</script>
