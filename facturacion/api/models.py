from django.db import models
from django.core.exceptions import ValidationError
from django.contrib.auth.models import AbstractUser
from django.contrib.auth.hashers import make_password

class Categoria(models.Model):
    categoriaID = models.AutoField(primary_key=True)
    nombre = models.CharField(max_length=100, unique=True)
    
    def __str__(self):
        return self.nombre
    
class Producto(models.Model):
    productoID = models.AutoField(primary_key=True)
    nombre = models.CharField(max_length=100, unique=True)
    categoriaID = models.ForeignKey(Categoria, on_delete=models.CASCADE)
    precio = models.DecimalField(max_digits=10, decimal_places=2)
    stock = models.IntegerField()
    imagen = models.ImageField(upload_to='productos/', null=True, blank=True)  # Nuevo campo


    def clean(self):
        if self.stock < 0:
            raise ValidationError('El stock no puede ser negativo.')
    
    def __str__(self):
        return self.nombre

class Cliente(models.Model):
    cedula = models.CharField(max_length=10, primary_key=True)
    nombre1 = models.CharField(max_length=255)
    nombre2 = models.CharField(max_length=255, blank=True)
    apellido1 = models.CharField(max_length=255)
    apellido2 = models.CharField(max_length=255, blank=True)
    celular = models.CharField(max_length=10, blank=True, null=True)
    direccion = models.CharField(max_length=255, blank=True, null=True)
    email = models.EmailField(max_length=255, unique=True) 
    password = models.CharField(max_length=128)  # Contraseña cifrada
    imagen = models.ImageField(upload_to='clientes/', null=True, blank=True)  # Nuevo campo

    def __str__(self):
        return f"{self.nombre1} {self.apellido1}"

class Factura(models.Model):
    facturaID = models.AutoField(primary_key=True)
    cedulaCliente = models.ForeignKey(Cliente, on_delete=models.CASCADE)
    fecha = models.DateTimeField(auto_now_add=True)
    subTotal = models.DecimalField(max_digits=10, decimal_places=2, default=0.00)
    iva = models.DecimalField(max_digits=10, decimal_places=2, default=0.00)
    total = models.DecimalField(max_digits=10, decimal_places=2, default=0.00)

    def __str__(self):
        return f'Orden {self.facturaID} - {self.cedulaCliente}'

class DetalleFactura(models.Model):
    detalleFacturaID = models.AutoField(primary_key=True)
    facturaID = models.ForeignKey(Factura, on_delete=models.CASCADE)
    productoID = models.ForeignKey(Producto, on_delete=models.CASCADE)
    precio = models.DecimalField(max_digits=10, decimal_places=2)
    cantidad = models.PositiveIntegerField()
    subtotal = models.DecimalField(max_digits=10, decimal_places=2, default=0.00)
    
    def __str__(self):
        return f'Detalle {self.detalleFacturaID} de {self.facturaID}'

####Usuario
class CustomUser(AbstractUser):
    email = models.EmailField(unique=True)  # Campo de correo único
    cedula = models.CharField(max_length=10, unique=True)
    password = models.CharField(max_length=128)  # Contraseña cifrada
    ROLE_CHOICES = [
        ('ADMIN', 'Administrador'),
        ('USER', 'Usuario'),
    ]
    role = models.CharField(max_length=10, choices=ROLE_CHOICES, default='USER')
    failed_login_attempts = models.PositiveIntegerField(default=0)  # Intentos fallidos
    is_blocked = models.BooleanField(default=False)  # Estado de bloqueo

    # Configuración para usar email como identificador principal
    USERNAME_FIELD = 'email'
    REQUIRED_FIELDS = ['username', 'cedula', 'role']

    def save(self, *args, **kwargs):
        if self.password and not self.password.startswith('pbkdf2_'):  # Verifica si la contraseña no está cifrada
            self.password = make_password(self.password)
        super().save(*args, **kwargs)

    def __str__(self):
        return self.email
    
    
class ApiErrorLog(models.Model):
    error_message = models.TextField()
    status_code = models.IntegerField(null=True, blank=True)
    api_endpoint = models.CharField(max_length=255)
    http_method = models.CharField(max_length=10)
    request_data = models.JSONField(null=True, blank=True)
    timestamp = models.DateTimeField(auto_now_add=True)
    user_screen = models.CharField(max_length=255, null=True, blank=True)

    def __str__(self):
        return f"{self.status_code} - {self.api_endpoint}"
