from django.contrib import admin
from .models import Categoria, Producto, Cliente, Factura, DetalleFactura

@admin.register(Categoria)
class ProductoAdmin(admin.ModelAdmin):
    list_display = ('categoriaID', 'nombre',)
    search_fields = ('nombre',)

@admin.register(Producto)
class ProductoAdmin(admin.ModelAdmin):
    list_display = ('productoID', 'nombre', 'precio', 'stock')
    search_fields = ('nombre',)

@admin.register(Cliente)
class ClienteAdmin(admin.ModelAdmin):
    list_display = ('cedula', 'nombre1', 'apellido1', 'email')
    search_fields = ('cedula', 'nombre1', 'apellido1', 'email')

@admin.register(Factura)
class FacturaAdmin(admin.ModelAdmin):
    list_display = ('facturaID', 'cedulaCliente', 'fecha', 'subTotal', 'iva','total')
    search_fields = ('facturaID', 'cedulaCliente__cedula')
    list_filter = ('fecha',)

@admin.register(DetalleFactura)
class DetalleFacturaAdmin(admin.ModelAdmin):
    list_display = ('detalleFacturaID', 'facturaID', 'productoID', 'cantidad', 'precio','subtotal')
    search_fields = ('facturaID__facturaID', 'productoID__nombre')
