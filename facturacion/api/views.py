# views.py
from rest_framework.decorators import api_view
from rest_framework.response import Response
from .models import Cliente, Producto, Categoria, Factura, DetalleFactura, ApiErrorLog
from .serializers import ClienteSerializer, FacturaSerializer2, ProductoSerializer,ProductoSerializer2, ProductoSerializerValido, CategoriaSerializer, FacturaSerializer, DetalleFacturaSerializer, CreateDetalleFacturaSerializer, CreateFacturaSerializer, UserSerializer
from django.contrib.auth.models import User, Group
from rest_framework.viewsets import ModelViewSet
from rest_framework import status
from .serializers import FacturaSerializer
from rest_framework import viewsets
from django.utils import timezone
from datetime import datetime
from django.core.exceptions import ObjectDoesNotExist

class ClientesViewSet(ModelViewSet):
    queryset = Cliente.objects.all()
    serializer_class = ClienteSerializer
    
    def create(self, request, *args, **kwargs):
        data = request.data.copy()

        if 'password' in data:
            data['password'] = make_password(data['password'])

        serializer = self.get_serializer(data=data)
        serializer.is_valid(raise_exception=True)
        self.perform_create(serializer)

        return Response(serializer.data, status=status.HTTP_201_CREATED)
    
    def update(self, request, *args, **kwargs):
        instance = self.get_object()
        data = request.data.copy()

        if 'password' not in data or not data['password']:
            data.pop('password', None)  # Elimina el campo si no se proporciona
        else:
            from django.contrib.auth.hashers import make_password
            data['password'] = make_password(data['password'])
        
        if 'imagen' not in data or not data.get('imagen'):
            data.pop('imagen', None)  # Elimina el campo si no se proporcion

        serializer = self.get_serializer(instance, data=data, partial=True)
        serializer.is_valid(raise_exception=True)
        self.perform_update(serializer)

        return Response(serializer.data, status=status.HTTP_200_OK)
    
class ProductosViewSet(ModelViewSet):
    queryset = Producto.objects.all()
    serializer_class = ProductoSerializerValido
    
class CategoriasViewSet(ModelViewSet):
    queryset = Categoria.objects.all()
    serializer_class = CategoriaSerializer

@api_view(['GET'])
def cargar_clientes(request):
    clientes = Cliente.objects.all()
    serializer = ClienteSerializer(clientes, many=True)
    return Response(serializer.data)

@api_view(['GET'])
def buscar_cliente(request):
    cedula = request.GET.get('cedula', '')
    nombre1 = request.GET.get('nombre1', '')

    nombre_partes = nombre1.split()

    if len(nombre_partes) >= 1:
        primer_nombre = nombre_partes[0]
    else:
        primer_nombre = ''
    
    if len(nombre_partes) >= 2:
        segundo_nombre = nombre_partes[1]
    else:
        segundo_nombre = ''
    
    if len(nombre_partes) >= 3:
        primer_apellido = nombre_partes[2]
    else:
        primer_apellido = ''
    
    if len(nombre_partes) >= 4:
        segundo_apellido = nombre_partes[3]
    else:
        segundo_apellido = ''

    # Filtrar clientes usando los términos proporcionados
    clientes = Cliente.objects.filter(
        cedula__icontains=cedula,
        nombre1__icontains=primer_nombre,
        nombre2__icontains=segundo_nombre,
        apellido1__icontains=primer_apellido,
        apellido2__icontains=segundo_apellido
    )
    

    serializer = ClienteSerializer(clientes, many=True)
    return Response(serializer.data)


@api_view(['GET'])
def cargar_categorias(request):
    categorias = Categoria.objects.all()  # Obtener todas las categorías
    serializer = CategoriaSerializer(categorias, many=True)  # Serializar los datos
    return Response(serializer.data)

@api_view(['GET'])
def cargar_productos(request):
    productos = Producto.objects.filter(stock__gt=0)  # Filtrar productos con stock > 0
    serializer = ProductoSerializer(productos, many=True)  # Serializar los datos
    return Response(serializer.data)

@api_view(['GET'])
def cargar_productos2(request):
    productos = Producto.objects.all()  # Filtrar productos con stock > 0
    serializer = ProductoSerializer(productos, many=True, context={'request': request})
    return Response(serializer.data)

#@api_view(['GET'])
#def buscar_productos(request):
 #   nombre = request.GET.get('nombre', '')
  #  categoria = request.GET.get('categoria', '')

   # productos = Producto.objects.all()
    #if nombre:
     #   productos = productos.filter(nombre__icontains=nombre)
    #if categoria:
    #    productos = productos.filter(categoria_id=categoria)

#    serializer = ProductoSerializer(productos, many=True)
 #   return Response(serializer.data)

@api_view(['GET'])
def buscar_productos(request):
    nombre = request.GET.get('nombre', '')
    categoria = request.GET.get('categoria', '')

    productos = Producto.objects.all()
    if nombre:
        productos = productos.filter(nombre__icontains=nombre)
    if categoria:
        productos = productos.filter(categoriaID_id=categoria)

    serializer = ProductoSerializer(productos, many=True, context={'request': request})
    return Response(serializer.data)

@api_view(['POST'])
def factura_view(request):
    factura_data = request.data
    #factura_data['fecha'] = timezone.now().strftime('%d-%m-%y %H:%M:%S')

    detalles_data = factura_data.pop('detalles', [])

    serializer = CreateFacturaSerializer(data=factura_data)
    if serializer.is_valid():
        factura = serializer.save()
        print("Factura creada:", factura.facturaID)

        for detalle_data in detalles_data:
            detalle_data["facturaID"] = factura.facturaID
            serializerDetalles = CreateDetalleFacturaSerializer(data=detalle_data)
            if serializerDetalles.is_valid():
                detalle = serializerDetalles.save()
                print("Detalle creado:", detalle.detalleFacturaID)
                
                producto = Producto.objects.get(pk=detalle_data['productoID'])
                producto.stock -= detalle_data['cantidad']
                producto.save()                
            else:
                print("Errores de validación del detalle:", serializerDetalles.errors)
                return Response(serializerDetalles.errors, status=status.HTTP_400_BAD_REQUEST)
        
        return Response(serializer.data, status=status.HTTP_201_CREATED)
    else:
        print("Errores de validación de la factura:", serializer.errors)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


@api_view(['GET'])
def buscar_factura(request):
    facturaID = request.GET.get('numeroFactura', '')
    cedulaCliente = request.GET.get('cedulaCliente', '')
    
    queryset = Factura.objects.all()
    if facturaID:
        queryset = queryset.filter(facturaID__exact=facturaID)
    if cedulaCliente:
        queryset = queryset.filter(cedulaCliente__cedula__icontains=cedulaCliente)  # Acceder al campo 'cedula' de 'Cliente'

    # Serializar los datos
    serializer = FacturaSerializer(queryset, many=True)
    return Response(serializer.data)

@api_view(['GET'])
def buscar_factura_porID(request, facturaID):
    factura = Factura.objects.get(facturaID=facturaID)
    serializer = FacturaSerializer(factura)
    return Response(serializer.data)

@api_view(['GET'])
def buscar_detalles_porID(request, facturaID):
    detalles = DetalleFactura.objects.filter(facturaID=facturaID)
    serializer = DetalleFacturaSerializer(detalles, many=True)
    return Response(serializer.data)

@api_view(['GET'])
def get_num_fact(request):
    if Factura.objects.exists():
        total_facturas = Factura.objects.latest('facturaID')
        return Response({'total_facturas': total_facturas.facturaID})
    else:
        return Response({'total_facturas': 0})


@api_view(['POST'])
def verificar_productos_existentes(request):
    productos_ids = request.data.get("productosIDs", [])

    productos_existentes = Producto.objects.filter(productoID__in=productos_ids)
    todos_existen = productos_existentes.count() == len(productos_ids)

    # Retornar el resultado
    return Response({"todosExisten": todos_existen})

#######################################
@api_view(['GET'])
def buscar_usuario(request):
    email = request.GET.get('email', '')
    if email:
        try:
            user = CustomUser.objects.get(email=email)
            serializer = UserSerializer(user)
            return Response(serializer.data)
        except User.DoesNotExist:
            return Response({"error": "Usuario no encontrado"}, status=status.HTTP_404_NOT_FOUND)
    else:
        return Response({"error": "El parámetro 'email' es requerido"}, status=status.HTTP_400_BAD_REQUEST)
    

@api_view(['GET'])
def buscar_usuario2(request):
    # Obtiene los parámetros de la solicitud
    cedula = request.GET.get('cedula', '')
    username = request.GET.get('username', '')

    # Verifica si ninguno de los parámetros se proporcionó
    if not cedula and not username:
        return Response(
            {"error": "Debe proporcionar al menos un parámetro: 'cedula' o 'username'"},
            status=status.HTTP_400_BAD_REQUEST
        )

    try:
        # Busca al usuario por cédula o correo electrónico
        if cedula:
            user = CustomUser.objects.get(cedula=cedula)
        elif username:
            user = CustomUser.objects.get(username=username)

        # Serializa y devuelve los datos del usuario encontrado
        serializer = UserSerializer(user)
        return Response(serializer.data, status=status.HTTP_200_OK)

    except ObjectDoesNotExist:
        # Usuario no encontrado
        return Response(
            {"error": "Usuario no encontrado"}, 
            status=status.HTTP_404_NOT_FOUND
        )

    except Exception as e:
        # Captura cualquier otra excepción inesperada
        return Response(
            {"error": f"Ocurrió un error inesperado: {str(e)}"},
            status=status.HTTP_500_INTERNAL_SERVER_ERROR
        )

##################Nuevos usuarios
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status
from .serializers import UserSerializer
from rest_framework_simplejwt.views import TokenObtainPairView
from .serializers import CustomTokenObtainPairSerializer
from .models import CustomUser
from rest_framework.exceptions import AuthenticationFailed
from django.contrib.auth import authenticate
from rest_framework.permissions import IsAdminUser
from django.shortcuts import get_object_or_404


class LoginView(APIView):
    # Usamos el serializer que genera el token
    serializer_class = CustomTokenObtainPairSerializer

    def post(self, request, *args, **kwargs):
        email = request.data.get('email')
        password = request.data.get('password')

        # Validación de los datos de entrada
        if not email or not password:
            return Response({"detail": "Correo electrónico y contraseña son requeridos."}, status=status.HTTP_400_BAD_REQUEST)

        user = CustomUser.objects.filter(email=email).first()

        # Si no existe el usuario
        if not user:
            return Response({"detail": "Usuario no encontrado."}, status=status.HTTP_404_NOT_FOUND)

        # Verificación si la cuenta está bloqueada
        if user.is_blocked and user.role == 'USER':
            return Response({"detail": "Tu cuenta está bloqueada debido a intentos fallidos. Contacta al administrador."}, status=status.HTTP_403_FORBIDDEN)

        # Intento de autenticación del usuario
        user = authenticate(request, username=email, password=password)

        if user is None:
            # Incrementar intentos fallidos
            user = CustomUser.objects.filter(email=email).first()
            if user:
                if user.role == 'USER':  # Solo bloquear usuarios comunes
                    user.failed_login_attempts += 1
                    if user.failed_login_attempts >= 3:
                        user.is_blocked = True  # Bloquear usuario después de 3 intentos fallidos
                user.save()
            return Response({"detail": "Credenciales incorrectas."}, status=status.HTTP_401_UNAUTHORIZED)

        # Restablecer intentos fallidos si la autenticación es exitosa
        user.failed_login_attempts = 0
        user.save()

        # Usar el serializer para generar el token
        serializer = CustomTokenObtainPairSerializer()
        token = serializer.get_token(user)

        # Enviar el token en la respuesta
        return Response({
            'refresh': str(token),
            'access': str(token.access_token),
            'user': UserSerializer(user).data  # Puedes agregar más detalles del usuario si lo deseas
        }, status=status.HTTP_200_OK)


class UserViewSet(ModelViewSet):
    queryset = CustomUser.objects.all()
    serializer_class = UserSerializer
    
    def update(self, request, *args, **kwargs):
        instance = self.get_object()
        data = request.data.copy()

        if 'password' not in data or not data['password']:
            data.pop('password', None)  # Elimina el campo si no se proporciona
        else:
            from django.contrib.auth.hashers import make_password
            data['password'] = make_password(data['password'])

        serializer = self.get_serializer(instance, data=data, partial=True)
        serializer.is_valid(raise_exception=True)
        self.perform_update(serializer)

        return Response(serializer.data, status=status.HTTP_200_OK)
    
    def create(self, request, *args, **kwargs):
        data = request.data
        errors = {}

        if CustomUser.objects.filter(email=data.get('email')).exists():
            errors['email'] = ["El correo electrónico ya está registrado."]

        if CustomUser.objects.filter(cedula=data.get('cedula')).exists():
            errors['cedula'] = ["La cédula ya está registrada."]

        if CustomUser.objects.filter(username=data.get('username')).exists():
            errors['username'] = ["El Username ya está registrado."]

        if errors:
            return Response(errors, status=status.HTTP_400_BAD_REQUEST)

        return super().create(request, *args, **kwargs)

class UnlockUserView(APIView):

    def post(self, request, *args, **kwargs):
        # Obtener el email o ID del usuario a desbloquear desde el cuerpo de la solicitud
        user_id = request.data.get('user_id')

        if not user_id:
            return Response({"detail": "ID de usuario es requerido."}, status=status.HTTP_400_BAD_REQUEST)

        # Buscar el usuario en la base de datos
        user = get_object_or_404(CustomUser, id=user_id)

        # Verificar si el usuario está bloqueado
        if not user.is_blocked:
            return Response({"detail": "El usuario no está bloqueado."}, status=status.HTTP_400_BAD_REQUEST)

        # Desbloquear al usuario
        user.is_blocked = False
        user.failed_login_attempts = 0  # Opcional: reiniciar intentos fallidos
        user.save()

        return Response({"detail": f"El usuario {user.email} ha sido desbloqueado exitosamente."}, status=status.HTTP_200_OK)

#####Vista de errores
class LogErrorView(APIView):
    def post(self, request):
        data = request.data
        try:
            ApiErrorLog.objects.create(
                error_message=data.get('error_message'),
                status_code=data.get('status_code'),
                api_endpoint=data.get('api_endpoint'),
                http_method=data.get('http_method'),
                request_data=data.get('request_data'),
                user_screen=data.get('user_screen'),
            )
            return Response({"message": "Error registrado con éxito"}, status=status.HTTP_201_CREATED)
        except Exception as e:
            return Response({"error": str(e)}, status=status.HTTP_500_INTERNAL_SERVER_ERROR)

from rest_framework.permissions import IsAuthenticated
from django.contrib.auth.hashers import make_password
from django.contrib.auth import authenticate

    ### vista para clientes movil
class RegisterClienteView(APIView):
    def post(self, request):
        data = request.data
        data['password'] = make_password(data['password'])  # Cifrar contraseña
        
        if Cliente.objects.filter(cedula=data['cedula']).exists():
            return Response({"error": "La cedula ya esta registrada"}, status=status.HTTP_400_BAD_REQUEST)
        if Cliente.objects.filter(email=data['email']).exists():
            return Response({"error": "El correo ya esta registrado"}, status=status.HTTP_400_BAD_REQUEST)
        
        serializer = ClienteSerializer(data=data)
        
        if serializer.is_valid():
            serializer.save()
            return Response({"message": "Cliente registrado con éxito"}, status=status.HTTP_201_CREATED)
        else:
            return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

from django.contrib.auth.hashers import check_password
from django.contrib.auth.hashers import check_password

class LoginClienteView(APIView):
    def post(self, request):
        email = request.data.get('email')
        password = request.data.get('password')

        if not email or not password:
            return Response({"detail": "Correo y contraseña son requeridos."}, status=status.HTTP_400_BAD_REQUEST)

        # Buscar al cliente por email
        cliente = Cliente.objects.filter(email=email).first()

        if cliente and check_password(password, cliente.password):
            # Devuelve el token junto con la información del cliente
            return Response({
                "message": "Inicio de sesión exitoso",
                "user": {
                    "cedula": cliente.cedula,
                    "nombre": cliente.nombre1,
                    "apellido": cliente.apellido1,
                    "email": cliente.email
                },
                "access": "fake_access_token",  # Genera un token real si es necesario
                "refresh": "fake_refresh_token"  # Genera un token real si es necesario
            }, status=status.HTTP_200_OK)
        else:
            return Response({"detail": "Credenciales incorrectas"}, status=status.HTTP_401_UNAUTHORIZED)

class UpdateClienteView(APIView):
    permission_classes = [IsAuthenticated]

    def patch(self, request):
        cliente = Cliente.objects.filter(email=request.user.email).first()
        if not cliente:
            return Response({"detail": "Cliente no encontrado"}, status=status.HTTP_404_NOT_FOUND)

        excluded_fields = ['email', 'password']
        update_data = {k: v for k, v in request.data.items() if k not in excluded_fields}

        serializer = ClienteSerializer(cliente, data=update_data, partial=True)
        if serializer.is_valid():
            serializer.save()
            return Response({"message": "Datos actualizados con éxito", "data": serializer.data}, status=status.HTTP_200_OK)
        else:
            return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)
        


from rest_framework.response import Response
from rest_framework import status
from .models import Cliente
from .serializers import ClienteSerializer
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import AllowAny

@api_view(['GET', 'PATCH'])
@permission_classes([AllowAny])
def ClienteDetailView(request):
    cedula = request.GET.get('cedula', None)
    if not cedula:
        return Response({"error": "La cédula es requerida."}, status=status.HTTP_400_BAD_REQUEST)

    try:
        cliente = Cliente.objects.get(cedula=cedula)
    except Cliente.DoesNotExist:
        return Response({"error": "Cliente no encontrado."}, status=status.HTTP_404_NOT_FOUND)

    if request.method == 'GET':
        serializer = ClienteSerializer(cliente, context={'request': request})  # Pasamos el request en el contexto
        return Response(serializer.data, status=status.HTTP_200_OK)

    if request.method == 'PATCH':
        serializer = ClienteSerializer(cliente, data=request.data, partial=True, context={'request': request})
        if serializer.is_valid():
            serializer.save()
            return Response(serializer.data, status=status.HTTP_200_OK)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

@api_view(['GET'])
def obtener_facturas_cliente(request):
    cedula_cliente = request.GET.get('cedulaCliente', None)
    if not cedula_cliente:
        return Response({"error": "La cédula del cliente es requerida."}, status=status.HTTP_400_BAD_REQUEST)

    facturas = Factura.objects.filter(cedulaCliente__cedula=cedula_cliente).order_by('-fecha')
    serializer = FacturaSerializer2(facturas, many=True, context={'request': request})
    return Response(serializer.data, status=status.HTTP_200_OK)
@api_view(['GET'])
def obtener_factura_por_id(request, factura_id):
    try:
        factura = Factura.objects.get(facturaID=factura_id)
        serializer = FacturaSerializer2(factura, context={'request': request})
        return Response(serializer.data, status=status.HTTP_200_OK)
    except Factura.DoesNotExist:
        return Response({"error": "Factura no encontrada."}, status=status.HTTP_404_NOT_FOUND)

@api_view(['GET'])
def buscar_factura_porID(request, facturaID):
    try:
        factura = Factura.objects.get(facturaID=facturaID)
        serializer = FacturaSerializer2(factura, context={'request': request})
        return Response(serializer.data, status=status.HTTP_200_OK)
    except Factura.DoesNotExist:
        return Response({"error": "Factura no encontrada."}, status=status.HTTP_404_NOT_FOUND)



#####Vista de errores
class LogErrorView(APIView):
    def post(self, request):
        data = request.data
        try:
            ApiErrorLog.objects.create(
                error_message=data.get('error_message'),
                status_code=data.get('status_code'),
                api_endpoint=data.get('api_endpoint'),
                http_method=data.get('http_method'),
                request_data=data.get('request_data'),
                user_screen=data.get('user_screen'),
            )
            return Response({"message": "Error registrado con éxito"}, status=status.HTTP_201_CREATED)
        except Exception as e:
            return Response({"error": str(e)}, status=status.HTTP_500_INTERNAL_SERVER_ERROR)
    

