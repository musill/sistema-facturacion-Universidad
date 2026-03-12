// src/services/api.js
import axios from 'axios';

const API_URL = 'http://localhost:8000/api';

// Crear una instancia de Axios
const apiClient = axios.create({
  baseURL: API_URL,
});

// Interceptor para añadir el token a las cabeceras
apiClient.interceptors.request.use(config => {
  const token = localStorage.getItem('access_token');
  if (token) {
    config.headers['Authorization'] = `Bearer ${token}`; // Añadir el token en las cabeceras
  }
  return config;
}, error => {
  return Promise.reject(error);
});

// Interceptor para manejar errores personalizados
apiClient.interceptors.response.use(
  response => response, // Si no hay errores, continuar con la respuesta
  error => {
    // Obtener detalles del error
    const errorDetails = {
      error_message: error.message || "Error desconocido",
      status_code: error.response ? error.response.status : "Sin código",
      api_endpoint: error.config.url || "Sin URL",
      http_method: error.config.method || "unknown",
      request_data: error.config.data || null, // Datos enviados al backend (si existen)
      timestamp: new Date().toISOString(),
      user_screen: window.location.pathname, // Ruta actual del usuario en la app
    };

    // Manejo local de errores
    if (error.response) {
      switch (error.response.status) {
        case 400:
          console.error("Error de validación:", errorDetails);
          break;
        case 401:
          alert("Sesión caducada. Por favor, inicie sesión nuevamente.");
          break;
        case 403:
          alert("No tiene permiso para realizar esta acción.");
          break;
        //case 404:
        //  alert("El recurso solicitado no fue encontrado.");
        //  break;
        case 500:
          alert("Error del servidor. Por favor, inténtelo más tarde.");
          break;
        //default:
        //  alert("Ocurrió un error. Por favor, inténtelo más tarde.");
      }
    } else {
      console.error("Error de red o conexión:", errorDetails);
      alert("No se pudo conectar con el servidor. Verifique su conexión.");
    }

    // Enviar los detalles del error al backend para el registro
    //piClient.post('/log-error/', errorDetails).catch(logError => {
    //  console.error("No se pudo registrar el error:", logError);
    //});

    // Rechazar el error para que se maneje en los componentes
    return Promise.reject(error);
  }
);


export default {
  login(email, password) {
    return apiClient.post('/login/', {
      email,
      password,
    });
  },

  buscarUsuario(email) {
    return apiClient.get(`/buscar_usuario/`, {
      params: { email  },
    });
  },


  buscarClientes(cedula, nombre1) {
    return apiClient.get('/buscar_cliente', {
      params: { cedula, nombre1 },
    });
  },

  buscarUsuario2(cedula, username) {
    return apiClient.get('/buscar_user', {
      params: { cedula, username },
    });
  },

  cargarClientes() {
    return apiClient.get('/cargar_cliente')
  },

  cargarCategorias() {
    return apiClient.get('/cargar_categorias');
  },

  cargarProductos() {
    return apiClient.get('/cargar_productos');
  },

  cargarProductos2() {
    return apiClient.get('/cargar_productos2');
  },

  buscarProductos(nombre, categoria) {
    return apiClient.get('/buscar_productos', {
      params: { nombre, categoria },
    });
  },

  crearFactura(facturaData) {
    return apiClient.post('/factura/', facturaData);
  },

  buscarFactura(numeroFactura, cedulaCliente) {
    return apiClient.get('/buscar_factura', {
      params: { numeroFactura, cedulaCliente },
    });
  },

  buscarFacturaPorId(facturaID) {
    return apiClient.get(`/buscar_factura/${facturaID}/`);
  },

  buscarDetallesPorId(facturaID) {
    return apiClient.get(`/buscar_detalles/${facturaID}/`);
  },

  obtenerNumFact() {
    return apiClient.get(`/obtener_facturas`);
  },

  async verificarProductosExistentes(productosIDs) {
    return apiClient.post('/verificar_productos',
      { productosIDs });
  },
  ////////////////////////////////////////////////////////////////
  //Clientes
  getClientes() {
    return apiClient.get('/clientes/');
  },
  crearCliente(cliente) {
    return apiClient.post('/clientes/', cliente);
  },
  actualizarCliente(cedula, cliente) {
    return apiClient.put(`/clientes/${cedula}/`, cliente);
  },
  eliminarCliente(cedula) {
    return apiClient.delete(`/clientes/${cedula}/`);
  },


  //Productos
  getProductos() {
    return apiClient.get('/productos/');
  },
  crearProducto(producto) {
    return apiClient.post('/productos/', producto);
  },
  actualizarProducto(id, producto) {
    return apiClient.put(`/productos/${id}/`, producto);
  },
  eliminarProducto(id) {
    return apiClient.delete(`/productos/${id}/`);
  },

  //Categorias
  getCategorias() {
    return apiClient.get('/categorias/');
  },
  crearCategoria(categoria) {
    return apiClient.post('/categorias/', categoria);
  },
  actualizarCategoria(id, categoria) {
    return apiClient.put(`/categorias/${id}/`, categoria);
  },
  eliminarCategoria(id) {
    return apiClient.delete(`/categorias/${id}/`);
  },


  //Usuaios
  getUsers() {
    return apiClient.get('/usuarios/');
  },
  createUser(usuario) {
    return apiClient.post('/usuarios/', usuario);
  },
  updateUser(id, usuario) {
    return apiClient.put(`/usuarios/${id}/`, usuario);
  },
  
  deleteUser(id) {
    return apiClient.delete(`/usuarios/${id}/`);
  },

  //Desbloqueo
  unlockUser(user_id){
    return apiClient.post('/unlock_user/', {user_id});
  }
};
