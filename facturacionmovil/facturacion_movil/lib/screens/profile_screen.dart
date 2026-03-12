import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/cliente_provider.dart';
import '../providers/auth_provider.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isEditing = false;
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();
  final TextEditingController nombreController = TextEditingController();
  final TextEditingController apellidoController = TextEditingController();
  final TextEditingController direccionController = TextEditingController();
  final TextEditingController celularController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final clienteProvider = Provider.of<ClienteProvider>(context, listen: false);

    if (authProvider.cedulaCliente != null) {
      clienteProvider.fetchClienteData(authProvider.cedulaCliente!).then((_) {
        final clienteData = clienteProvider.clienteData;
        if (clienteData != null) {
          nombreController.text = clienteData['nombre1'] ?? '';
          apellidoController.text = clienteData['apellido1'] ?? '';
          direccionController.text = clienteData['direccion'] ?? '';
          celularController.text = clienteData['celular'] ?? '';
        }
      });
    }
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  Future<void> _saveProfile() async {
    final clienteProvider = Provider.of<ClienteProvider>(context, listen: false);
    final updatedData = {
      'nombre1': nombreController.text,
      'apellido1': apellidoController.text,
      'direccion': direccionController.text,
      'celular': celularController.text,
    };

    final success = await clienteProvider.updateClienteData(
      clienteProvider.clienteData!['cedula'],
      updatedData,
      _imageFile,
    );

    if (success) {
      setState(() {
        isEditing = false;
        _imageFile = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Datos actualizados con éxito')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error al actualizar los datos')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final clienteProvider = Provider.of<ClienteProvider>(context);
    final clienteData = clienteProvider.clienteData;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil'),
      ),
      body: clienteData == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: isEditing ? _pickImage : null,
                    child: CircleAvatar(
                      radius: 60,
                      backgroundImage: _imageFile != null
                          ? FileImage(_imageFile!)
                          : (clienteData['imagen'] != null
                              ? NetworkImage(clienteData['imagen'])
                              : null),
                      child: _imageFile == null && clienteData['imagen'] == null
                          ? const Icon(Icons.person, size: 60)
                          : null,
                    ),
                  ),
                  const SizedBox(height: 20),
                  isEditing
                      ? Column(
                          children: [
                            _buildTextField(
                              controller: nombreController,
                              label: 'Nombre',
                            ),
                            _buildTextField(
                              controller: apellidoController,
                              label: 'Apellido',
                            ),
                            _buildTextField(
                              controller: direccionController,
                              label: 'Dirección',
                            ),
                            _buildTextField(
                              controller: celularController,
                              label: 'Celular',
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton(
                              onPressed: _saveProfile,
                              child: const Text('Guardar'),
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            _buildInfoRow('Cédula:', clienteData['cedula'] ?? "No disponible", Icons.badge),
                            _buildInfoRow('Correo:', clienteData['email'] ?? "No disponible", Icons.email),
                            _buildInfoRow('Nombre:', clienteData['nombre1'] ?? "No disponible", Icons.person),
                            _buildInfoRow('Apellido:', clienteData['apellido1'] ?? "No disponible", Icons.people),
                            _buildInfoRow('Dirección:', clienteData['direccion'] ?? "No disponible", Icons.home),
                            _buildInfoRow('Celular:', clienteData['celular'] ?? "No disponible", Icons.phone),
                            const SizedBox(height: 20),
                            ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  isEditing = true;
                                });
                              },
                              child: const Text('Editar'),
                            ),
                          ],
                        ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      Provider.of<AuthProvider>(context, listen: false).logout();
                      Navigator.of(context).pushReplacementNamed('/login');
                    },
                    child: const Text('Cerrar sesión'),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.redAccent, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
