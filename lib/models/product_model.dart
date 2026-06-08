// models/product_model.dart
class ProductModel {
  final int? id;
  final String nombre;
  final double precio;
  final int stock;
  final String categoria;
  final String? imagenUrl;

  ProductModel({
    this.id,
    required this.nombre,
    required this.precio,
    required this.stock,
    required this.categoria,
    this.imagenUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'precio': precio,
      'stock': stock,
      'categoria': categoria,
      'imagenUrl': imagenUrl,
    };
  }

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'],
      nombre: map['nombre'],
      precio: map['precio']?.toDouble() ?? 0,
      stock: map['stock'] ?? 0,
      categoria: map['categoria'] ?? '',
      imagenUrl: map['imagenUrl'],
    );
  }
}