import 'package:facturacion_movil/screens/factura_detalle_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/cliente_provider.dart';
import '../utils/api_service.dart';

class HistorialScreen extends StatefulWidget {
  @override
  _HistorialScreenState createState() => _HistorialScreenState();
}

class _HistorialScreenState extends State<HistorialScreen> {
  final ApiService apiService = ApiService();
  List<dynamic> facturas = [];
  List<dynamic> filteredFacturas = [];
  bool isLoading = true;

  DateTime? startDate;
  DateTime? endDate;

  @override
  void initState() {
    super.initState();
    _loadFacturas();
  }

  Future<void> _loadFacturas() async {
    try {
      final clienteProvider =
          Provider.of<ClienteProvider>(context, listen: false);
      final cedula = clienteProvider.clienteData?['cedula'];

      if (cedula != null) {
        final data = await apiService.fetchFacturas(cedula);

        setState(() {
          facturas = data;
          filteredFacturas = data; // Inicialmente muestra todas las facturas
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al cargar el historial de facturas: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _filterByDate() {
    if (startDate != null && endDate != null) {
      setState(() {
        filteredFacturas = facturas.where((factura) {
          final DateTime facturaDate =
              DateTime.parse(factura['fecha']).toLocal();

          // Comparamos solo las fechas (sin hora)
          final DateTime startOnly =
              DateTime(startDate!.year, startDate!.month, startDate!.day);
          final DateTime endOnly =
              DateTime(endDate!.year, endDate!.month, endDate!.day);

          return facturaDate
                  .isAfter(startOnly.subtract(const Duration(days: 1))) &&
              facturaDate.isBefore(endOnly.add(const Duration(days: 1)));
        }).toList();
      });
    }
  }

  Future<void> _selectDateRange() async {
    final pickedRange = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      initialDateRange: startDate != null && endDate != null
          ? DateTimeRange(start: startDate!, end: endDate!)
          : null,
    );

    if (pickedRange != null) {
      setState(() {
        startDate = pickedRange.start;
        endDate = pickedRange.end;
      });
      _filterByDate();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Compras'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_alt),
            onPressed: _selectDateRange, // Llama al selector de rango de fechas
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : filteredFacturas.isEmpty
              ? const Center(
                  child: Text(
                    'No tienes facturas registradas en este rango de fechas.',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: filteredFacturas.length,
                  itemBuilder: (context, index) {
                    final factura = filteredFacturas[index];
                    return Card(
                      elevation: 4,
                      margin: const EdgeInsets.symmetric(vertical: 8.0),
                      child: ListTile(
                        leading:
                            const Icon(Icons.receipt_long, color: Colors.red),
                        title: Text('Factura: ${factura['facturaID']}'),
                        subtitle: Text('Total: \$${factura['total']}'),
                        trailing: Text(
                          factura['fecha'].substring(
                              0, 10), // Muestra solo la fecha (YYYY-MM-DD)
                          style: const TextStyle(color: Colors.grey),
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => FacturaDetalleScreen(
                                facturaID:
                                    factura['facturaID'], // Pasa solo el ID
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
    );
  }
}
