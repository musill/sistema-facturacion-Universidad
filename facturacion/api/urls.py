from django.urls import path, include
from rest_framework.routers import DefaultRouter
from . import views
from .views import ClienteDetailView, LoginClienteView, LoginView, RegisterClienteView, UnlockUserView, LogErrorView, UpdateClienteView, obtener_factura_por_id, obtener_facturas_cliente
from django.conf.urls.static import static
from django.conf import settings

router = DefaultRouter()
router.register(r'usuarios', views.UserViewSet, basename='usuario')
router.register(r'clientes', views.ClientesViewSet, basename='cliente')
router.register(r'productos', views.ProductosViewSet, basename='producto')
router.register(r'categorias', views.CategoriasViewSet, basename='categoria')

urlpatterns = [
    #Usuarios
    path('api/', include(router.urls)),
    path('api/login/', LoginView.as_view(), name='login'),
    path('api/unlock_user/', UnlockUserView.as_view(), name='unlock-user'),
    
    path('api/buscar_usuario/', views.buscar_usuario, name='buscar_usuario'),
    path('api/buscar_user/', views.buscar_usuario2, name='buscar_usuario'),

    path('api/buscar_cliente/', views.buscar_cliente, name='buscar_cliente'),
    path('api/cargar_cliente/', views.cargar_clientes, name='buscar_cliente'),
    path('api/cargar_categorias/', views.cargar_categorias, name='cargar_categorias'),
    path('api/cargar_productos/', views.cargar_productos, name='cargar_productos'),
    path('api/cargar_productos2/', views.cargar_productos2, name='cargar_productos2'),
    path('api/buscar_productos/', views.buscar_productos, name='buscar_productos'),
    path('api/factura/', views.factura_view, name='factura'),
    path('api/buscar_factura/', views.buscar_factura, name='buscar_factura'),
    path('api/buscar_factura/<int:facturaID>/', views.buscar_factura_porID, name='buscar_factura'), 
    path('api/buscar_detalles/<int:facturaID>/', views.buscar_detalles_porID, name='buscar_detalles'),    
    path('api/obtener_facturas', views.get_num_fact, name='obtener_facturas'),  
    path('api/verificar_productos', views.verificar_productos_existentes, name='verificar_productos'), 
    #Errores
    path('api/log_error/', LogErrorView.as_view(), name='log_error'),
    #Cliente
    path('api/register/', RegisterClienteView.as_view(), name='register_cliente'),
    path('api/login_cliente/', LoginClienteView.as_view(), name='login_cliente'),
    path('api/update_cliente/', UpdateClienteView.as_view(), name='update_cliente'),
    path('api/cliente/', ClienteDetailView, name='cliente_detail'),
    path('api/facturas/', obtener_facturas_cliente, name='facturas-cliente'),
    path('api/facturas/<int:factura_id>/', obtener_factura_por_id, name='obtener_factura_por_id'),

    
] + static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)
if settings.DEBUG:
    urlpatterns += static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)