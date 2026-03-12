import { createRouter, createWebHistory } from "vue-router";
import FactView from "../views/FactView.vue";
import LoginView from "../views/LoginView.vue";
import HomeView from "../views/HomeView.vue";
import SearchFact from "../components/SearchFact.vue";
import ClientsView from "@/views/ClientsView.vue";
import ProductsView from "@/views/ProductsView.vue";
import UserView from "@/views/UserView.vue";
import PerfilView from "@/views/PerfilView.vue";

const routes = [
  {
    path: "/",
    name: "Login",
    component: LoginView,
  },

  {
    path: "/Home",
    name: "Home",
    component: HomeView,
    meta: { requiresAuth: true }, // Ruta protegida
    redirect: "/factura", // Redirección a /factura al cargar /Home
    children: [      
      {
        path: "/factura",
        name: "Factura",
        component: FactView,
        meta: { requiresAuth: true }, // Ruta protegida
      },
      {
        path: "/buscarFactura",
        name: "buscarFactura",
        component: SearchFact,
        meta: { requiresAuth: true }, // Ruta protegida
      },
      {
        path: "/clientes",
        name: "Clientes",
        component: ClientsView,
        meta: { requiresAuth: true },
      },

      {
        path: "/productos",
        name: "Productos",
        component: ProductsView,
        meta: { requiresAuth: true },
      },

      {
        path: "/usuarios",
        name: "Usuarios",
        component: UserView,
        meta: { requiresAuth: true },
      },

      {
        path: "/perfil",
        name: "Perfil",
        component: PerfilView,
        meta: { requiresAuth: true },
      },
    ],
  },
];

const router = createRouter({
  history: createWebHistory(process.env.BASE_URL),
  routes,
});

// Proteger rutas
router.beforeEach((to, from, next) => {
  const isAuthenticated = !!localStorage.getItem("access_token"); // Verificar si el token existe
  if (
    to.matched.some((record) => record.meta.requiresAuth) &&
    !isAuthenticated
    
  ) {
    next({ name: "Login" }); // Redirigir al login si no está autenticado
  } else {
    next(); // Permitir el acceso a la ruta
  }
});

export default router;
