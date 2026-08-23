class Product {
  final String id;
  final String code;
  final String name;
  final String? barcode;
  final double nominalPrice;
  final double discountPercent;
  final int stockQuantity;
  final String? imageUrl;

  const Product({
    required this.id,
    required this.code,
    required this.name,
    this.barcode,
    required this.nominalPrice,
    this.discountPercent = 0,
    required this.stockQuantity,
    this.imageUrl,
  });

  double get sellingPrice =>
      nominalPrice * (1 - discountPercent / 100);

  double get discountAmount =>
      nominalPrice * discountPercent / 100;

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawPrice = json['nominalPrice'] ?? json['nominal_price'] ?? json['price'] ?? json['faceValue'] ?? 0;
    final rawDiscount = json['discountPercent'] ?? json['discount_percent'] ?? 0;
    final rawStock = json['stockQuantity'] ?? json['stock_quantity'] ?? json['stock'] ?? 0;

    return Product(
      id: json['id']?.toString() ?? '',
      code: json['sku']?.toString() ?? json['code']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Produit sans nom',
      barcode: json['barcode']?.toString(),
      nominalPrice: (rawPrice is num) ? rawPrice.toDouble() : (double.tryParse(rawPrice.toString()) ?? 0.0),
      discountPercent: (rawDiscount is num) ? rawDiscount.toDouble() : (double.tryParse(rawDiscount.toString()) ?? 0.0),
      stockQuantity: (rawStock is num) ? rawStock.toInt() : (int.tryParse(rawStock.toString()) ?? 0),
      imageUrl: json['imageUrl']?.toString() ?? json['image_url']?.toString(),
    );
  }
}
