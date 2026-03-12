import 'package:flutter/material.dart';
import 'package:facturacion_movil/utils/api_service.dart';

class FacturaDetalleScreen extends StatefulWidget {
  final int facturaID;

  const FacturaDetalleScreen({Key? key, required this.facturaID}) : super(key: key);

  @override
  _FacturaDetalleScreenState createState() => _FacturaDetalleScreenState();
}

class _FacturaDetalleScreenState extends State<FacturaDetalleScreen> {
  final ApiService apiService = ApiService();
  Map<String, dynamic>? factura;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFactura();
  }

  Future<void> _loadFactura() async {
    try {
      final data = await apiService.fetchFactura(widget.facturaID);
      setState(() {
        factura = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al cargar los detalles de la factura: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Detalle de Factura #${widget.facturaID}'),
        backgroundColor: Colors.black,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : factura == null
              ? const Center(
                  child: Text(
                    'No se pudieron cargar los detalles de esta factura.',
                    style: TextStyle(fontSize: 16),
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Fecha: ${factura!['fecha']}',
                        style: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Subtotal: \$${factura!['subTotal']}',
                        style: const TextStyle(fontSize: 16.0),
                      ),
                      Text(
                        'IVA: \$${factura!['iva']}',
                        style: const TextStyle(fontSize: 16.0),
                      ),
                      Text(
                        'Total: \$${factura!['total']}',
                        style: const TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Detalles de Compra:',
                        style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: ListView.builder(
                          itemCount: factura!['detalles'].length,
                          itemBuilder: (context, index) {
                            final detalle = factura!['detalles'][index];
                            final producto = detalle['productoID'] ?? {};
                            return Card(
                              elevation: 3,
                              margin: const EdgeInsets.symmetric(vertical: 8.0),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Row(
                                  children: [
                                    if (producto['imagen'] != null)
                                      Image.network(
                                        producto['imagen'],
                                        width: 50,
                                        height: 50,
                                        fit: BoxFit.cover,
                                      )
                                    else
                                      const Icon(Icons.image_not_supported, size: 50),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            producto['nombre'] ?? 'Producto desconocido',
                                            style: const TextStyle(
                                              fontSize: 16.0,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text('Precio: \$${detalle['precio'] ?? '0.00'}'),
                                          Text('Cantidad: ${detalle['cantidad'] ?? '0'}'),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      'Subtotal: \$${detalle['subtotal'] ?? '0.00'}',
                                      style: const TextStyle(
                                        fontSize: 14.0,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
