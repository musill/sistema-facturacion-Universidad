class CartItemModel {
  final int id; // ID del producto
  final String name; // Nombre del producto
  final double price; // Precio unitario
  int quantity; // Cantidad seleccionada

  CartItemModel({
    required this.id,
    required this.name,
    required this.price,
    this.quantity = 1,
  });

  double get totalPrice => price * quantity;
}
