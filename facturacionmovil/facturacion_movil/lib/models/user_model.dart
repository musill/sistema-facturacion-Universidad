class UserModel {
  final String id; // cedula
  final String firstName; // nombre1
  final String? middleName; // nombre2 (opcional)
  final String lastName; // apellido1
  final String? secondLastName; // apellido2 (opcional)
  final String? phone; // celular (opcional)
  final String? address; // direccion (opcional)
  final String email; // email
  final String? imageUrl; // imagen (opcional)

  UserModel({
    required this.id,
    required this.firstName,
    this.middleName,
    required this.lastName,
    this.secondLastName,
    this.phone,
    this.address,
    required this.email,
    this.imageUrl,
  });

  // Método para crear una instancia desde un JSON de la API
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['cedula'] as String,
      firstName: json['nombre1'] as String,
      middleName: json['nombre2'] as String?,
      lastName: json['apellido1'] as String,
      secondLastName: json['apellido2'] as String?,
      phone: json['celular'] as String?,
      address: json['direccion'] as String?,
      email: json['email'] as String,
      imageUrl: json['imagen'] != null ? json['imagen'] as String : '', // Puede ser nulo
    );
  }

  // Método para convertir una instancia a JSON (si es necesario)
  Map<String, dynamic> toJson() {
    return {
      'cedula': id,
      'nombre1': firstName,
      'nombre2': middleName,
      'apellido1': lastName,
      'apellido2': secondLastName,
      'celular': phone,
      'direccion': address,
      'email': email,
      'imagen': imageUrl,
    };
  }
}
