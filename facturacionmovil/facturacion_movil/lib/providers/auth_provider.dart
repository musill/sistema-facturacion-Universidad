import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/api_service.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  String? _token;
  String? _cedulaCliente;

  String? get token => _token;
  String? get cedulaCliente => _cedulaCliente;

  Future<bool> login(String email, String password) async {
    try {
      final response = await _apiService.login(email, password);

      // Asignar el token de acceso
      _token = response['access'];

      // Extraer y guardar la cédula del cliente
      final user = response['user'];
      if (user != null && user['cedula'] != null) {
        _cedulaCliente = user['cedula'];
        await _saveCedulaToStorage(_cedulaCliente!);
      } else {
        throw Exception('No se encontró la cédula en la respuesta.');
      }

      notifyListeners();
      return true;
    } catch (e) {
      print('Error en login: $e');
      return false;
    }
  }

  Future<void> _saveCedulaToStorage(String cedula) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cedulaCliente', cedula);
  }

  void logout() async {
    _token = null;
    _cedulaCliente = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('cedulaCliente');

    notifyListeners();
  }

  Future<void> loadCedulaFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    _cedulaCliente = prefs.getString('cedulaCliente');
    notifyListeners();
  }
}
