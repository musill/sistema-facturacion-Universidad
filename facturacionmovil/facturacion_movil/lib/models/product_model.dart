class ProductModel {
  final int id; // productoID
  final String name; // nombre
  final int categoryId; // categoriaID
  final double price; // precio
  final int stock; // stock
  final String imageUrl; // imagen (URL del backend)

  ProductModel({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.price,
    required this.stock,
    required this.imageUrl,
  });

  // Método para crear una instancia desde un JSON de la API
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['productoID'] as int,
      name: json['nombre'] as String,
      categoryId: json['categoriaID'] as int,
      price: (json['precio'] as num).toDouble(),
      stock: json['stock'] as int,
      imageUrl: json['imagen'] != null ? json['imagen'] as String : '', // Puede ser nulo
    );
  }

  // Método para convertir una instancia a JSON (si es necesario)
  Map<String, dynamic> toJson() {
    return {
      'productoID': id,
      'nombre': name,
      'categoriaID': categoryId,
      'precio': price,
      'stock': stock,
      'imagen': imageUrl,
    };
  }
}
