import 'client.dart';
import 'order_item.dart';

enum OrderStatus { draft, pending, partiallyValidated, approved, rejected, preparing, delivered, cancelled }

class Order {
  final String id;
  final String orderNumber;
  final Client client;
  final List<OrderItem> items;
  final String? notes;
  final OrderStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Order({
    required this.id,
    required this.orderNumber,
    required this.client,
    required this.items,
    this.notes,
    this.status = OrderStatus.pending,
    required this.createdAt,
    required this.updatedAt,
  });

  double get subtotal =>
      items.fold(0, (sum, item) => sum + item.subtotal);

  double get totalDiscount =>
      items.fold(0, (sum, item) => sum + item.discountTotal);

  double get totalAmount => subtotal;

  int get totalQuantity =>
      items.fold(0, (sum, item) => sum + item.quantity);

  int get productCount => items.length;

  String get statusLabel {
    switch (status) {
      case OrderStatus.draft:
        return 'Brouillon';
      case OrderStatus.pending:
        return 'En attente';
      case OrderStatus.partiallyValidated:
        return 'Validée (Partielle)';
      case OrderStatus.approved:
        return 'Validée (Totale)';
      case OrderStatus.rejected:
        return 'Rejetée';
      case OrderStatus.preparing:
        return 'En préparation';
      case OrderStatus.delivered:
        return 'Livrée';
      case OrderStatus.cancelled:
        return 'Annulée';
    }
  }
}
