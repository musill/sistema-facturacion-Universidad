<template>
  <div class="sidebar bg-white text-dark p-3 d-flex flex-column">
    <div class="sidebar-header d-flex flex-column align-items-start">
      <h5 class="sidebar-title mt-1">Bienvenido</h5>
      <h5 v-if="usuario" class="sidebar-title2">
        {{ usuario.username }} | {{ usuario.role }}
      </h5>
    </div>

    <ul class="nav flex-column mt-3">
      <li class="nav-item">
        <router-link to="/factura" class="nav-link text-dark">
          <i class="fas fa-tachometer-alt"></i> Facturación
        </router-link>
      </li>
      <li class="nav-item">
        <router-link to="/buscarFactura" class="nav-link text-dark">
          <i class="fas fa-tachometer-alt"></i> Buscar Facturas
        </router-link>
      </li>

      <li class="nav-item">
        <router-link to="/clientes" class="nav-link text-dark">
          <i class="fas fa-tachometer-alt"></i> Clientes
        </router-link>
      </li>

      <div v-if="usuario && usuario.role !== 'USER'">
      <li class="nav-item">
        <router-link to="/productos" class="nav-link text-dark">
          <i class="fas fa-tachometer-alt"></i> Productos
        </router-link>
      </li>

      <li class="nav-item">
        <router-link to="/usuarios" class="nav-link text-dark">
          <i class="fas fa-tachometer-alt"></i> Usuarios
        </router-link>
      </li>
    </div>
    
    <li class="nav-item">
        <router-link to="/perfil" class="nav-link text-dark">
          <i class="fas fa-tachometer-alt"></i> Perfil
        </router-link>
      </li>
    </ul>

    <div class="mt-auto">
      <button @click="logout" class="btn btn-dark w-100 mt-2">Cerrar Sesión</button>
    </div>
  </div>
</template>

<script>
import apiService from "../services/apiService";

export default {
  data() {
    return {
      email: '',
      usuario: null,
      errorMessage: ''
    };
  },

  mounted() {
    const storedUsername = localStorage.getItem('email');
    if (storedUsername) {
      this.email = storedUsername;
      this.traerUsuario(this.email);
    } else {
      this.$router.push({ name: 'Login' });
    }
  },

  methods: {
    async traerUsuario(user) {
      try {
        const response = await apiService.buscarUsuario(user);
        if (response.data) {
          this.usuario = response.data;
          localStorage.setItem('userConected', JSON.stringify(this.usuario));
          } else {
          this.errorMessage = 'Usuario no encontrado';
        }
      } catch (error) {
        console.error("Error al buscar usuario:", error);
        this.errorMessage = 'Ocurrió un error al buscar el usuario';
      }
    },

    logout() {
      const confirmed = confirm("¿Estás seguro de que deseas cerrar la sesión?");
      if (confirmed) {
        localStorage.removeItem("access_token");
        localStorage.removeItem("username");
        alert("Sesión cerrada correctamente");
        this.$router.push({ name: "Login" });
      }
    }
  }
};
</script>

<style scoped>
.sidebar {
  height: 100vh;
  width: 250px;
  border-right: 1px solid #ddd;
  box-sizing: border-box;
}

.sidebar-header {
  font-weight: bold;
}

.sidebar-title {
  margin: 0;
  font-size: 1.2em;
}

.sidebar-title2 {
  margin: 0;
  font-size: 1.0em;
}

.nav-link {
  padding: 8px 16px;
  display: flex;
  align-items: center;
  gap: 8px;
  transition: background-color 0.3s;
  border-radius: 5px;
}

.nav-link.active {
  background-color: #343a40;
  color: white;
}

.nav-link:hover {
  background-color: #f0f0f0;
}
</style>
