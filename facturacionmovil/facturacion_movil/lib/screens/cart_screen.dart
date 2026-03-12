import 'package:facturacion_movil/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    final cartItems = cartProvider.cartItems;
    final totalPrice = cartProvider.totalPrice;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Carrito de Compras'),
        backgroundColor: Colors.black,
      ),
      body: cartItems.isEmpty
          ? const Center(
              child: Text(
                'Tu carrito está vacío.',
                style: TextStyle(fontSize: 18.0, color: Colors.grey),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: cartItems.length,
                    itemBuilder: (context, index) {
                      final itemKey = cartItems.keys.elementAt(index);
                      final item = cartItems[itemKey] ?? {}; // Previene null
                      final product = item['product'] ?? {};

                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 8.0,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15.0),
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8.0,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8.0),
                            child: Image.network(
                              product['imagen'] ?? '', // URL de imagen
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(
                                  Icons.image_not_supported,
                                  color: Colors.red,
                                );
                              },
                            ),
                          ),
                          title: Text(
                            product['nombre'] ?? 'Producto sin nombre',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16.0,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Precio: \$${product['precio'] ?? 0.0}',
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text('Cantidad: ${item['quantity'] ?? 0}'),
                              Text(
                                'Total: \$${((item['quantity'] ?? 0) * (double.tryParse(product['precio'].toString()) ?? 0.0)).toStringAsFixed(2)}',
                              ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove, color: Colors.red),
                                onPressed: () {
                                  cartProvider.removeItem(itemKey);
                                },
                              ),
                              Text(
                                '${item['quantity'] ?? 0}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add, color: Colors.green),
                                onPressed: () {
                                  cartProvider.addItem(itemKey, product);
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Total a Pagar: \$${totalPrice.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 20.0,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16.0),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 16.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                        ),
                        onPressed: cartItems.isEmpty
                            ? null
                            : () {
                                _showPaymentDialog(context, cartProvider);
                              },
                        child: const Text('Proceder a Pagar'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  void _showPaymentDialog(BuildContext context, CartProvider cartProvider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey.shade200,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(15.0)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Selecciona un método de pago',
                style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16.0),
              ListTile(
                leading: const Icon(Icons.attach_money, color: Colors.green),
                title: const Text('Efectivo'),
                onTap: () {
                  _processPayment(context, 'Efectivo', cartProvider);
                },
              ),
              ListTile(
                leading: const Icon(Icons.credit_card, color: Colors.blue),
                title: const Text('Tarjeta de Crédito'),
                onTap: () {
                  _processPayment(context, 'Tarjeta de Crédito', cartProvider);
                },
              ),
              ListTile(
                leading: const Icon(Icons.payment, color: Colors.orange),
                title: const Text('PayPal'),
                onTap: () {
                  _processPayment(context, 'PayPal', cartProvider);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _processPayment(BuildContext context, String method, CartProvider cartProvider) async {
    BuildContext? dialogContext;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          dialogContext = context;
          return const Center(
            child: CircularProgressIndicator(),
          );
        },
      );

      await Future.delayed(const Duration(seconds: 2));

      if (authProvider.cedulaCliente == null) {
        throw Exception('No se encontró la cédula del cliente autenticado.');
      }

      final factura = {
        'cedulaCliente': authProvider.cedulaCliente,
        'detalles': cartProvider.cartItems.entries.map((entry) {
          final product = entry.value['product'];
          final price = double.tryParse(product['precio'].toString()) ?? 0.0;
          final quantity = entry.value['quantity'] as int;
          return {
            'productoID': entry.key,
            'cantidad': quantity,
            'precio': price,
            'subtotal': (quantity * price).toStringAsFixed(2),
          };
        }).toList(),
        'metodo_pago': method,
        'subTotal': cartProvider.totalPrice.toStringAsFixed(2),
        'iva': (cartProvider.totalPrice * 0.12).toStringAsFixed(2),
        'total': (cartProvider.totalPrice * 1.12).toStringAsFixed(2),
      };

      final response = await cartProvider.generateInvoice(factura);

      cartProvider.clearCart();

      if (dialogContext != null && Navigator.canPop(dialogContext!)) {
        Navigator.pop(dialogContext!);
      }

      _showSuccessDialog(context, response);
    } catch (error) {
      if (dialogContext != null && Navigator.canPop(dialogContext!)) {
        Navigator.pop(dialogContext!);
      }

      _showErrorDialog(context, error.toString());
    }
  }

  void _showSuccessDialog(BuildContext context, Map<String, dynamic>? factura) {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('¡Pago Exitoso!'),
          content: Text(
            'Factura generada correctamente.\nNúmero: ${factura?['facturaID'] ?? 'N/A'}',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('Aceptar'),
            ),
          ],
        );
      },
    );
  }

  void _showErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Error'),
          content: Text('Hubo un problema al procesar el pago:\n$message'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Aceptar'),
            ),
          ],
        );
      },
    );
  }
}
