import 'package:flutter/material.dart';

enum OrderStatus { pending, validated, rejected, delivered }

class Order {
  final String id;
  final String clientName;
  final DateTime date;
  final String time;
  final double amount;
  final OrderStatus status;

  const Order({
    required this.id,
    required this.clientName,
    required this.date,
    required this.time,
    required this.amount,
    required this.status,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    final rawStatus = (json['status'] as String? ?? 'pending').toLowerCase();
    OrderStatus statusEnum;
    if (rawStatus.contains('valida')) {
      statusEnum = OrderStatus.validated;
    } else if (rawStatus.contains('deliver')) {
      statusEnum = OrderStatus.delivered;
    } else if (rawStatus.contains('reject') || rawStatus.contains('cancel')) {
      statusEnum = OrderStatus.rejected;
    } else {
      statusEnum = OrderStatus.pending;
    }

    final createdAtStr = json['created_at'] as String?;
    final dateTime = createdAtStr != null ? DateTime.tryParse(createdAtStr) ?? DateTime.now() : DateTime.now();

    return Order(
      id: json['order_code'] as String? ?? json['id'] as String? ?? 'CMD-000',
      clientName: json['client_name'] as String? ?? 'Client',
      date: dateTime,
      time: '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}',
      amount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
      status: statusEnum,
    );
  }

  String get statusLabel {
    switch (status) {
      case OrderStatus.pending:
        return 'En attente';
      case OrderStatus.validated:
        return 'Validée';
      case OrderStatus.rejected:
        return 'Rejetée';
      case OrderStatus.delivered:
        return 'Livrée';
    }
  }

  Color get statusColor {
    switch (status) {
      case OrderStatus.pending:
        return const Color(0xFFF59E0B);
      case OrderStatus.validated:
        return const Color(0xFF22C55E);
      case OrderStatus.rejected:
        return const Color(0xFFEF4444);
      case OrderStatus.delivered:
        return const Color(0xFF3B82F6);
    }
  }
}

class DashboardStats {
  final int pendingOrders;
  final int validatedOrders;
  final int deliveringOrders;
  final int productsOrdered;

  const DashboardStats({
    required this.pendingOrders,
    required this.validatedOrders,
    required this.deliveringOrders,
    required this.productsOrdered,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      pendingOrders: (json['pendingOrders'] as num?)?.toInt() ?? 0,
      validatedOrders: (json['validatedOrders'] as num?)?.toInt() ?? 0,
      deliveringOrders: (json['deliveringOrders'] as num?)?.toInt() ?? 0,
      productsOrdered: (json['productsOrdered'] as num?)?.toInt() ?? 0,
    );
  }
}

class QuickAction {
  final String label;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const QuickAction({
    required this.label,
    this.subtitle,
    required this.icon,
    required this.color,
    this.onTap,
  });
}
