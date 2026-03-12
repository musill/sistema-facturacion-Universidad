from rest_framework import serializers
from .models import Cliente, Producto, Categoria, DetalleFactura, Factura, CustomUser
from .validators import validate_password
from django.contrib.auth.hashers import make_password
from django.contrib.auth.models import User, Group
from rest_framework_simplejwt.serializers import TokenObtainPairSerializer
from rest_framework.serializers import SerializerMethodField

class ClienteSerializer(serializers.ModelSerializer):
    imagen = serializers.ImageField(required=False)  # Permite que la imagen sea opcional
    tiene_facturas = serializers.SerializerMethodField()

    class Meta:
        model = Cliente
        fields = [
            'cedula',
            'nombre1',
            'nombre2',
            'apellido1',
            'apellido2',
            'celular',
            'direccion',
            'email',
            'imagen',
            'password',
            'tiene_facturas',
        ]
        extra_kwargs = {'password': {'write_only': True}}

    def get_imagen(self, obj):
        request = self.context.get('request', None)
        if request and obj.imagen:  # Asegúrate de que request no sea None y que imagen tenga valor
            return request.build_absolute_uri(obj.imagen.url)
        elif obj.imagen:
            return obj.imagen.url  # Devuelve la URL relativa si no hay request
        return None
    
    def validate_password(self, value):
        if len(value) < 8:
            raise serializers.ValidationError("La contraseña debe tener al menos 8 caracteres.")
        return value
    
    def get_tiene_facturas(self, obj):
        return Factura.objects.filter(cedulaCliente=obj).exists()
    
class CategoriaSerializer(serializers.ModelSerializer):
    tiene_productos = serializers.SerializerMethodField()

    class Meta:
        model = Categoria
        fields = '__all__'
        
    def get_tiene_productos(self, obj):
        return Producto.objects.filter(categoriaID=obj).exists()
        
#####   
class ProductoSerializerValido(serializers.ModelSerializer):
    categoriaID = serializers.PrimaryKeyRelatedField(queryset=Categoria.objects.all())  # Solo el ID de la categoría

    class Meta:
        model = Producto
        fields = '__all__'
    
        
class ProductoSerializer(serializers.ModelSerializer):
    imagen = SerializerMethodField()
    categoriaID = CategoriaSerializer()
    tiene_detalles = serializers.SerializerMethodField()

    class Meta:
        model = Producto
        fields = '__all__'

    def get_imagen(self, obj):
        request = self.context.get('request')
        if request and obj.imagen:
            return request.build_absolute_uri(obj.imagen.url)
        elif obj.imagen:
            return obj.imagen.url  # Devuelve la URL relativa si `request` no está disponible
        return None

    
    def get_tiene_detalles(self, obj):
        return DetalleFactura.objects.filter(productoID=obj).exists()
        
class ProductoSerializer2(serializers.ModelSerializer):
    
    imagen = serializers.SerializerMethodField()

    class Meta:
        model = Producto
        fields = ['productoID', 'nombre', 'precio', 'imagen']
        #fields = '__all__'


    def get_imagen(self, obj):
        # Manejo seguro para evitar errores si el request o la imagen no existen
        request = self.context.get('request', None)
        if obj.imagen:
            if request:
                return request.build_absolute_uri(obj.imagen.url)
            return obj.imagen.url
        return None
    
    
class DetalleFacturaSerializer2(serializers.ModelSerializer):
    productoID = ProductoSerializer2()

    class Meta:
        model = DetalleFactura
        fields = ['productoID', 'cantidad', 'precio', 'subtotal']


class DetalleFacturaSerializer(serializers.ModelSerializer):
    productoID = ProductoSerializer()
    class Meta:
        model = DetalleFactura
        fields = '__all__'
        
class FacturaSerializer(serializers.ModelSerializer):
    cedulaCliente = ClienteSerializer()
    
    class Meta:
        model = Factura
        fields = '__all__'
        
class FacturaSerializer2(serializers.ModelSerializer):
    detalles = serializers.SerializerMethodField()

    class Meta:
        model = Factura
        fields = ['facturaID', 'fecha', 'subTotal', 'iva', 'total', 'detalles']

    def get_detalles(self, obj):
        detalles = DetalleFactura.objects.filter(facturaID=obj)
        return DetalleFacturaSerializer2(detalles, many=True, context=self.context).data



#Creacion
class CreateDetalleFacturaSerializer(serializers.ModelSerializer):
    class Meta:
        model = DetalleFactura
        fields = '__all__'
        
class CreateFacturaSerializer(serializers.ModelSerializer):
    class Meta:
        model = Factura
        fields = '__all__'

    def create(self, validated_data):        
        factura = Factura.objects.create(**validated_data)       
        return factura

#class GroupSerializer(serializers.ModelSerializer):
#    class Meta:
#        model = Group
#        fields = ['id', 'name']

class UserSerializer(serializers.ModelSerializer):
    class Meta:
        model = CustomUser
        fields = ['id','username', 'email', 'cedula', 'password', 'role', 'failed_login_attempts', 'is_blocked']
        extra_kwargs = {
            'password': {'write_only': True},
            'failed_login_attempts': {'read_only': True},  # Solo lectura
            'is_blocked': {'read_only': True},
        }

    #def validate_password(self, value):
    #    validate_password(value)
    #    return value

    def create(self, validated_data):
        user = CustomUser.objects.create_user(**validated_data)
        return user


class CustomTokenObtainPairSerializer(TokenObtainPairSerializer):
    @classmethod
    def get_token(cls, user):
        token = super().get_token(user)
        token['role'] = user.role
        return token
