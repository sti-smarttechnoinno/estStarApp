import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/controller/auth_provider.dart';
import '../../domain/entities/order.dart';
import '../../data/datasources/mock_orders.dart';
import 'order_details_entity.dart';
import 'orders_history_provider.dart';

// Stores the last order created in this session for instant details navigation
final lastCreatedOrderProvider = StateProvider<Order?>((ref) => null);

// Find order by ID or orderNumber from database or session cache
final orderDetailsProvider =
    Provider.family<OrderDetailsData, String>((ref, orderId) {
  final orders = ref.watch(ordersHistoryProvider);
  final lastCreated = ref.watch(lastCreatedOrderProvider);

  Order? order;
  if (lastCreated != null &&
      (lastCreated.id == orderId || lastCreated.orderNumber == orderId)) {
    order = lastCreated;
  }

  order ??= orders.where((o) =>
      o.id == orderId ||
      o.orderNumber == orderId ||
      (orderId.isNotEmpty && o.id.toString() == orderId.toString()) ||
      o.orderNumber.replaceAll('-', '').contains(orderId.replaceAll('-', ''))).firstOrNull;

  order ??= lastCreated ?? (orders.isNotEmpty ? orders.first : mockOrders.first);

  final authUser = ref.watch(authProvider).user;
  final delegateName = authUser?['name'] as String? ?? 'Délégué';
  final delegateRegion = authUser?['region'] as String? ?? '';
  final delegateWilaya = authUser?['wilaya'] as String? ?? '';

  final now = order.createdAt;
  final timeline = _buildTimeline(order, now);
  final payment = _buildPayment(order);

  return OrderDetailsData(
    order: order,
    timeline: timeline,
    payment: payment,
    delegateName: delegateName,
    delegateRegion: delegateRegion,
    delegateWilaya: delegateWilaya,
    rejectionReason:
        order.status == OrderStatus.rejected ? 'Informations de livraison incomplètes.' : null,
  );
});

List<TimelineStep> _buildTimeline(Order order, DateTime base) {
  final steps = <TimelineStep>[];

  steps.add(TimelineStep(
    title: 'Commande créée',
    date:
        '${base.day.toString().padLeft(2, '0')} ${_monthName(base.month)} ${base.year}',
    time:
        '${base.hour.toString().padLeft(2, '0')}:${base.minute.toString().padLeft(2, '0')}',
    status: TimelineStepStatus.completed,
  ));

  steps.add(TimelineStep(
    title: 'En attente',
    date:
        '${base.day.toString().padLeft(2, '0')} ${_monthName(base.month)} ${base.year}',
    time:
        '${base.hour.toString().padLeft(2, '0')}:${base.minute.toString().padLeft(2, '0')}',
    status: order.status == OrderStatus.pending
        ? TimelineStepStatus.current
        : TimelineStepStatus.completed,
  ));

  final isPartial = order.status == OrderStatus.partiallyValidated;
  final isApproved = order.status == OrderStatus.approved;
  final partialDate = base.add(const Duration(hours: 1));

  steps.add(TimelineStep(
    title: 'Validation Partielle',
    date: (isPartial || isApproved)
        ? '${partialDate.day.toString().padLeft(2, '0')} ${_monthName(partialDate.month)} ${partialDate.year}'
        : null,
    time: (isPartial || isApproved)
        ? '${partialDate.hour.toString().padLeft(2, '0')}:${partialDate.minute.toString().padLeft(2, '0')}'
        : null,
    status: isApproved
        ? TimelineStepStatus.completed
        : isPartial
            ? TimelineStepStatus.current
            : TimelineStepStatus.upcoming,
  ));

  final approvedDate = base.add(const Duration(hours: 3));
  steps.add(TimelineStep(
    title: 'Validation Totale',
    date: isApproved
        ? '${approvedDate.day.toString().padLeft(2, '0')} ${_monthName(approvedDate.month)} ${approvedDate.year}'
        : null,
    time: isApproved
        ? '${approvedDate.hour.toString().padLeft(2, '0')}:${approvedDate.minute.toString().padLeft(2, '0')}'
        : null,
    status: isApproved ? TimelineStepStatus.completed : TimelineStepStatus.upcoming,
  ));

  return steps;
}

OrderPaymentSummary _buildPayment(Order order) {
  final subtotal = order.subtotal;
  final discount = order.totalDiscount;
  return OrderPaymentSummary(
    subtotal: subtotal + discount,
    discount: discount,
    vat: 0,
    delivery: 0,
    total: subtotal,
  );
}

String _monthName(int month) {
  const names = [
    '', 'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
    'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'
  ];
  return names[month];
}

// Re-use the existing orders provider from history
final ordersHistoryProvider = Provider<List<Order>>((ref) {
  final realOrders = ref.watch(ordersProvider).orders;
  if (realOrders.isNotEmpty) return realOrders;
  return mockOrders;
});
