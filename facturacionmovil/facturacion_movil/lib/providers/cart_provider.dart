import 'package:flutter/material.dart';
import 'dart:convert'; // Para jsonEncode y jsonDecode
import 'package:http/http.dart' as http; // Para hacer solicitudes HTTP

class CartProvider extends ChangeNotifier {
  final Map<int, Map<String, dynamic>> _cartItems = {};

  Map<int, Map<String, dynamic>> get cartItems => _cartItems;

  int get totalItems => _cartItems.values.fold<int>(
      0, (sum, item) => sum + (item['quantity'] as int));

double get totalPrice => _cartItems.values.fold<double>(
      0.0,
      (sum, item) =>
          sum +
          (item['quantity'] as int) *
              double.parse(item['product']['precio'].toString()),
    );


  void addItem(int productId, Map<String, dynamic> product) {
    if (_cartItems.containsKey(productId)) {
      _cartItems[productId]!['quantity'] += 1;
    } else {
      _cartItems[productId] = {
        'product': product,
        'quantity': 1,
      };
    }
    notifyListeners();
  }

  void removeItem(int productId) {
    if (_cartItems.containsKey(productId)) {
      if (_cartItems[productId]!['quantity'] > 1) {
        _cartItems[productId]!['quantity'] -= 1;
      } else {
        _cartItems.remove(productId);
      }
    }
    notifyListeners();
  }

  int getProductQuantity(int productId) {
    if (_cartItems.containsKey(productId)) {
      return _cartItems[productId]!['quantity'];
    }
    return 0;
  }

  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }


Future<Map<String, dynamic>?> generateInvoice(Map<String, dynamic> factura) async {
  final url = Uri.parse('http://10.0.2.2:8000/api/factura/');
  try {
    final response = await http.post(
      url,
      body: jsonEncode(factura),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 201) {
      // Éxito: Regresa la respuesta de la API
      return jsonDecode(response.body);
    } else {
      // Error: Lanza excepción con el mensaje de la API
      throw Exception('Error al generar la factura: ${response.body}');
    }
  } catch (error) {
    // Registra el error en consola para depuración
    print('Error al generar la factura: $error');
    rethrow; // Relanza el error para manejarlo en la UI
  }
}


  
}
