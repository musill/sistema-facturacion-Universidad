import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ClienteProvider extends ChangeNotifier {
  Map<String, dynamic>? _clienteData;

  Map<String, dynamic>? get clienteData => _clienteData;

  Future<void> fetchClienteData(String cedula) async {
    final url = Uri.parse('http://10.0.2.2:8000/api/cliente/?cedula=$cedula');

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
      );

      print('Headers enviados: ${response.request?.headers}');

      if (response.statusCode == 200) {
        _clienteData = jsonDecode(response.body);
        notifyListeners();
      } else {
        print('Error al obtener datos del cliente: ${response.statusCode}');
      }
    } catch (e) {
      print('Error en fetchClienteData: $e');
    }
  }

  Future<bool> updateClienteData(String cedula, Map<String, dynamic> data, [File? imageFile]) async {
    final url = Uri.parse('http://10.0.2.2:8000/api/cliente/?cedula=$cedula');

    try {
      final request = http.MultipartRequest('PATCH', url);

      // Agregar datos al cuerpo de la solicitud
      data.forEach((key, value) {
        request.fields[key] = value;
      });

      // Adjuntar imagen si existe
      if (imageFile != null) {
        request.files.add(await http.MultipartFile.fromPath('imagen', imageFile.path));
      }

      // Agregar encabezados
      request.headers['Content-Type'] = 'multipart/form-data';

      final response = await request.send();

      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        _clienteData = jsonDecode(responseBody);
        notifyListeners();
        return true;
      } else {
        print('Error al actualizar datos del cliente: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('Error en updateClienteData: $e');
      return false;
    }
  }
}
