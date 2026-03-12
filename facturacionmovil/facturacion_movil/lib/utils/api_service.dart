import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  //const API_URL = 'http://10.0.2.2:8000/api';
  //const API_URL = 'http://localhost:8000/api';

  final String baseUrl =
      'http://10.0.2.2:8000/api'; // Cambia por la URL de tu backend

  Future<Map<String, dynamic>> login(String email, String password) async {
    final url = Uri.parse('$baseUrl/login_cliente/');
    final response = await http.post(
      url,
      body: jsonEncode({'email': email, 'password': password}),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al iniciar sesión');
    }
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    final url = Uri.parse('$baseUrl/register/');
    final response = await http.post(
      url,
      body: jsonEncode(userData),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      // Obtener mensaje de error desde la respuesta
      final responseData = jsonDecode(response.body);
      throw ApiException(responseData['error'] ?? 'Error al registrar usuario');
    }
  }

  Future<List<dynamic>> fetchCategories() async {
    final url = Uri.parse('$baseUrl/cargar_categorias/');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al cargar categorías');
    }
  }

  Future<List<dynamic>> fetchProducts(int categoryId) async {
    final url = Uri.parse('$baseUrl/buscar_productos/?categoria=$categoryId');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al cargar productos');
    }
  }
  
Future<List<dynamic>> fetchFacturas(String cedulaCliente) async {
  final url = Uri.parse('http://10.0.2.2:8000/api/facturas/?cedulaCliente=$cedulaCliente');
  final response = await http.get(url, headers: {'Content-Type': 'application/json'});

  if (response.statusCode == 200) {
    return jsonDecode(response.body);
  } else {
    throw Exception('Error al obtener el historial de facturas: ${response.statusCode}');
  }
}

  Future<Map<String, dynamic>> fetchFactura(int facturaID) async {
    final url = Uri.parse('$baseUrl/facturas/$facturaID/');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al obtener los detalles de la factura: ${response.statusCode}');
    }
  }

  Future<void> createFactura(Map<String, dynamic> facturaData) async {
    final url = Uri.parse('$baseUrl/factura/');
    final response = await http.post(
      url,
      body: jsonEncode(facturaData),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode != 201) {
      throw Exception('Error al crear factura');
    }
  }
}

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
}
