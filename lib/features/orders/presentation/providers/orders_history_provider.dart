import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_service.dart';
import '../../../auth/presentation/controller/auth_provider.dart';
import '../../domain/entities/client.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/order_item.dart';
import '../../domain/entities/product.dart';

// Orders list provider connected to real Laravel database
final ordersProvider =
    StateNotifierProvider<OrdersNotifier, OrdersState>((ref) {
  return OrdersNotifier(ref);
});

class OrdersState {
  final List<Order> orders;
  final bool isLoading;
  final bool hasMore;
  final int page;
  final String? error;

  const OrdersState({
    this.orders = const [],
    this.isLoading = false,
    this.hasMore = false,
    this.page = 0,
    this.error,
  });

  OrdersState copyWith({
    List<Order>? orders,
    bool? isLoading,
    bool? hasMore,
    int? page,
    String? error,
  }) {
    return OrdersState(
      orders: orders ?? this.orders,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      page: page ?? this.page,
      error: error,
    );
  }
}

class OrdersNotifier extends StateNotifier<OrdersState> {
  final Ref ref;

  OrdersNotifier(this.ref) : super(const OrdersState()) {
    loadOrders();
  }

  void addOrder(Order newOrder) {
    final exists = state.orders.any((o) => o.id == newOrder.id || o.orderNumber == newOrder.orderNumber);
    if (!exists) {
      state = state.copyWith(orders: [newOrder, ...state.orders]);
    }
  }

  Future<void> loadOrders() async {
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await ApiService.get('/orders', queryParams: {'pageSize': '100'});

      List<Order> loadedOrders = [];

      if (response is Map<String, dynamic> && response['data'] is List) {
        final List list = response['data'];
        final authUser = ref.read(authProvider).user;
        final currentDelegateName = (authUser?['name'] as String? ?? '').trim().toLowerCase();

        for (final item in list) {
          if (item is Map<String, dynamic>) {
            final delegateName = (item['delegate_name'] as String? ?? '').trim().toLowerCase();

            // Filter: Show ONLY the orders created by THIS delegate!
            if (currentDelegateName.isNotEmpty &&
                delegateName.isNotEmpty &&
                delegateName != 'unassigned' &&
                !delegateName.contains(currentDelegateName) &&
                !currentDelegateName.contains(delegateName)) {
              continue; // Skip orders belonging to other delegates
            }

            final orderId = item['id']?.toString() ?? '';
            final orderCode = item['order_code']?.toString() ?? '';
            final clientName = item['client_name']?.toString() ?? 'Client';
            final region = item['region']?.toString() ?? '';
            final wilaya = item['wilaya']?.toString() ?? '';
            final notes = item['notes']?.toString();
            final statusStr = item['status']?.toString() ?? 'pending';

            OrderStatus status = OrderStatus.pending;
            if (statusStr == 'validated' || statusStr == 'approved') {
              status = OrderStatus.approved;
            } else if (statusStr == 'partially_validated') {
              status = OrderStatus.partiallyValidated;
            } else if (statusStr == 'delivered') {
              status = OrderStatus.delivered;
            } else if (statusStr == 'cancelled' || statusStr == 'rejected') {
              status = OrderStatus.cancelled;
            }

            final itemsList = (item['items'] as List?)?.map((i) {
              final prodName = i['product_name']?.toString() ?? 'Produit';
              final refCode = i['reference']?.toString() ?? '';
              final qty = (i['quantity'] as num?)?.toInt() ?? 1;
              final price = (i['unit_price'] as num?)?.toDouble() ?? 0.0;

              return OrderItem(
                product: Product(
                  id: i['product_id']?.toString() ?? 'p_${DateTime.now().millisecondsSinceEpoch}',
                  name: prodName,
                  code: refCode,
                  nominalPrice: price,
                  stockQuantity: 999,
                ),
                quantity: qty,
              );
            }).toList() ?? [];

            final clientId = item['client_id']?.toString() ?? '';
            final clientMap = item['client'] as Map<String, dynamic>?;

            final clientCode = clientMap?['code']?.toString() ??
                clientMap?['client_code']?.toString() ??
                (clientId.isNotEmpty ? 'CLI-${clientId.substring(0, clientId.length.clamp(0, 6))}' : 'CLI-001');

            final clientAddress = clientMap?['address']?.toString() ??
                item['client_address']?.toString() ??
                item['address']?.toString() ??
                '';

            final clientPhone = clientMap?['phone']?.toString() ??
                item['client_phone']?.toString() ??
                item['phone']?.toString() ??
                '';

            final clientObj = Client(
              id: clientId.isNotEmpty ? clientId : (clientMap?['id']?.toString() ?? 'CLI-001'),
              code: clientCode,
              name: clientName,
              region: region.isNotEmpty ? region : (clientMap?['region']?.toString() ?? 'Centre Est'),
              wilaya: wilaya.isNotEmpty ? wilaya : (clientMap?['wilaya']?.toString() ?? 'Sétif'),
              address: clientAddress,
              phone: clientPhone,
            );

            final createdAtStr = item['created_at']?.toString();
            final createdAt = createdAtStr != null ? DateTime.parse(createdAtStr) : DateTime.now();

            loadedOrders.add(
              Order(
                id: orderId,
                orderNumber: orderCode,
                client: clientObj,
                items: itemsList,
                notes: notes,
                status: status,
                createdAt: createdAt,
                updatedAt: createdAt,
              ),
            );
          }
        }
      }

      state = state.copyWith(
        orders: loadedOrders,
        isLoading: false,
        hasMore: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> refresh() async {
    state = const OrdersState();
    await loadOrders();
  }
}

// Search query provider
final searchQueryProvider = StateProvider<String>((ref) => '');

// Active status filter provider
final activeStatusFilterProvider = StateProvider<OrderStatus?>((ref) => null);

// Filtered orders provider
final filteredOrdersProvider = Provider<List<Order>>((ref) {
  final orders = ref.watch(ordersProvider).orders;
  final query = ref.watch(searchQueryProvider).toLowerCase();
  final statusFilter = ref.watch(activeStatusFilterProvider);

  var filtered = orders;

  if (statusFilter != null) {
    filtered = filtered.where((o) => o.status == statusFilter).toList();
  }

  if (query.isNotEmpty) {
    filtered = filtered.where((o) {
      return o.orderNumber.toLowerCase().contains(query) ||
          o.client.name.toLowerCase().contains(query) ||
          o.client.wilaya.toLowerCase().contains(query) ||
          o.client.region.toLowerCase().contains(query) ||
          o.items.any((i) => i.product.name.toLowerCase().contains(query));
    }).toList();
  }

  return filtered;
});

// Statistics provider computed from real delegate orders
final ordersStatisticsProvider = Provider<OrdersStatsData>((ref) {
  final orders = ref.watch(ordersProvider).orders;

  final total = orders.length;
  final pending = orders.where((o) => o.status == OrderStatus.pending).length;
  final approved = orders.where((o) => o.status == OrderStatus.approved || o.status == OrderStatus.delivered).length;
  final totalAmount = orders.fold(0.0, (sum, o) => sum + o.totalAmount);

  return OrdersStatsData(
    total: total,
    pending: pending,
    approved: approved,
    totalAmount: totalAmount,
  );
});

class OrdersStatsData {
  final int total;
  final int pending;
  final int approved;
  final double totalAmount;

  const OrdersStatsData({
    required this.total,
    required this.pending,
    required this.approved,
    required this.totalAmount,
  });
}
