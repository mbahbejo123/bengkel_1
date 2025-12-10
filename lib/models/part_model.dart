// lib/models/part_model.dart

class Part {
  final String id;
  final String name;
  final String sku; // Stock Keeping Unit / Kode Barang
  int stock;
  double price; // Harga Jual

  Part({
    required this.id,
    required this.name,
    required this.sku,
    required this.stock,
    required this.price,
  });

  // Untuk keperluan pencatatan di JobCard
  Part copyWith({
    String? id,
    String? name,
    String? sku,
    int? stock,
    double? price,
  }) {
    return Part(
      id: id ?? this.id,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      stock: stock ?? this.stock,
      price: price ?? this.price,
    );
  }
}