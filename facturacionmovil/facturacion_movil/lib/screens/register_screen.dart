import 'package:flutter/material.dart';
import '../utils/api_service.dart';
import 'dart:core';
import 'package:flutter/services.dart'; // Importa esta librería para usar inputFormatters

class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController cedulaController = TextEditingController();
  final TextEditingController nombre1Controller = TextEditingController();
  final TextEditingController nombre2Controller = TextEditingController();
  final TextEditingController apellido1Controller = TextEditingController();
  final TextEditingController apellido2Controller = TextEditingController();
  final TextEditingController celularController = TextEditingController();
  final TextEditingController direccionController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  final ApiService apiService = ApiService(); // Instancia de ApiService

  final _formKey = GlobalKey<FormState>();
  bool _isPasswordVisible = false;

  // Validar cédula ecuatoriana
  bool _validarCedulaEcuatoriana(String cedula) {
    if (cedula.length != 10) return false;

    final int tercerDigito = int.parse(cedula.substring(2, 3));
    if (tercerDigito >= 6) return false;

    final List<int> coefValCedula = [2, 1, 2, 1, 2, 1, 2, 1, 2];
    final int verificador = int.parse(cedula.substring(9, 10));
    int suma = 0;

    for (int i = 0; i < coefValCedula.length; i++) {
      int valor = int.parse(cedula.substring(i, i + 1)) * coefValCedula[i];
      suma += valor >= 10 ? valor - 9 : valor;
    }

    final int digitoCalculado = (10 - (suma % 10)) % 10;
    return digitoCalculado == verificador;
  }

  Future<void> registerUser(BuildContext context) async {
    if (_formKey.currentState!.validate()) {
      try {
        // Datos del formulario
        final userData = {
          "cedula": cedulaController.text,
          "nombre1": nombre1Controller.text,
          "nombre2": nombre2Controller.text,
          "apellido1": apellido1Controller.text,
          "apellido2": apellido2Controller.text,
          "celular": celularController.text,
          "direccion": direccionController.text,
          "email": emailController.text,
          "password": passwordController.text,
        };

        // Llamar al método de registro
        await apiService.register(userData);

        // Mostrar mensaje de éxito
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registro exitoso')),
        );

        // Navegar a otra pantalla (opcional)
        Navigator.pop(context);
      } catch (e) {
        String errorMessage = 'Error al registrar';
        if (e is ApiException) {
          // Obtener el mensaje de error desde la excepción
          errorMessage = e.message;
        }
        // Manejar errores y mostrar mensaje
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registro'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: cedulaController,
                decoration: const InputDecoration(
                  labelText: 'Cédula',
                  prefixIcon: Icon(Icons.badge),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'La cédula es obligatoria';
                  } else if (!_validarCedulaEcuatoriana(value)) {
                    return 'Ingrese una cédula válida';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: nombre1Controller,
                decoration: const InputDecoration(
                  labelText: 'Primer Nombre',
                  prefixIcon: Icon(Icons.person),
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(
                      '[a-zA-ZÁ-Úá-ú]')), // Solo letras, incluyendo acentos
                ],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'El primer nombre es obligatorio';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: nombre2Controller,
                decoration: const InputDecoration(
                  labelText: 'Segundo Nombre',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(
                      '[a-zA-ZÁ-Úá-ú]')), // Solo letras, incluyendo acentos
                ],
              ),
              TextFormField(
                controller: apellido1Controller,
                decoration: const InputDecoration(
                  labelText: 'Primer Apellido',
                  prefixIcon: Icon(Icons.family_restroom),
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(
                      '[a-zA-ZÁ-Úá-ú]')), // Solo letras, incluyendo acentos
                ],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'El primer apellido es obligatorio';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: apellido2Controller,
                decoration: const InputDecoration(
                  labelText: 'Segundo Apellido',
                  prefixIcon: Icon(Icons.family_restroom_outlined),
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(
                      '[a-zA-ZÁ-Úá-ú]')), // Solo letras, incluyendo acentos
                ],
              ),
              TextFormField(
                controller: celularController,
                decoration: const InputDecoration(
                  labelText: 'Celular',
                  prefixIcon: Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'El número de teléfono es obligatorio';
                  } else if (!RegExp(r'^\d{10}$').hasMatch(value)) {
                    return 'El número de teléfono debe tener 10 dígitos';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: direccionController,
                decoration: const InputDecoration(
                  labelText: 'Dirección',
                  prefixIcon: Icon(Icons.home),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'La direccion es obligatorio';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: 'Correo Electrónico',
                  prefixIcon: Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'El correo electrónico es obligatorio';
                  } else if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                      .hasMatch(value)) {
                    return 'Ingrese un correo electrónico válido';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: passwordController,
                obscureText: !_isPasswordVisible,
                decoration: InputDecoration(
                  labelText: 'Contraseña',
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isPasswordVisible
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(() {
                        _isPasswordVisible = !_isPasswordVisible;
                      });
                    },
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'La contraseña es obligatoria';
                  } else if (value.length < 8) {
                    return 'La contraseña debe tener al menos 8 caracteres';
                  } else if (!RegExp(r'[A-Z]').hasMatch(value)) {
                    return 'La contraseña debe tener al menos una letra mayúscula';
                  } else if (!RegExp(r'[a-z]').hasMatch(value)) {
                    return 'La contraseña debe tener al menos una letra minúscula';
                  } else if (!RegExp(r'[0-9]').hasMatch(value)) {
                    return 'La contraseña debe tener al menos un número';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: confirmPasswordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Confirmar Contraseña',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Confirme su contraseña';
                  } else if (value != passwordController.text) {
                    return 'Las contraseñas no coinciden';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => registerUser(context),
                child: const Text('Registrarse'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
