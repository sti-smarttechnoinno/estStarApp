import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_service.dart';
import '../../domain/models/dashboard_models.dart';

class DashboardState {
  final double balance;
  final int monthlyOrdersCount;
  final DashboardStats stats;
  final List<Order> recentOrders;
  final bool isLoading;
  final bool balanceVisible;

  const DashboardState({
    this.balance = 0.0,
    this.monthlyOrdersCount = 0,
    required this.stats,
    required this.recentOrders,
    this.isLoading = false,
    this.balanceVisible = true,
  });

  DashboardState copyWith({
    double? balance,
    int? monthlyOrdersCount,
    DashboardStats? stats,
    List<Order>? recentOrders,
    bool? isLoading,
    bool? balanceVisible,
  }) {
    return DashboardState(
      balance: balance ?? this.balance,
      monthlyOrdersCount: monthlyOrdersCount ?? this.monthlyOrdersCount,
      stats: stats ?? this.stats,
      recentOrders: recentOrders ?? this.recentOrders,
      isLoading: isLoading ?? this.isLoading,
      balanceVisible: balanceVisible ?? this.balanceVisible,
    );
  }
}

class DashboardNotifier extends StateNotifier<DashboardState> {
  DashboardNotifier()
      : super(
          const DashboardState(
            stats: DashboardStats(
              pendingOrders: 0,
              validatedOrders: 0,
              deliveringOrders: 0,
              productsOrdered: 0,
            ),
            recentOrders: [],
          ),
        ) {
    loadRealData();
  }

  Future<void> loadRealData() async {
    state = state.copyWith(isLoading: true);
    try {
      // 1. Fetch KPIs & Balance
      final kpiRes = await ApiService.get('/orders/kpis');
      if (kpiRes is Map<String, dynamic>) {
        final balanceVal = (kpiRes['balance'] as num?)?.toDouble() ?? 0.0;
        final monthlyOrders = (kpiRes['monthlyOrdersCount'] as num?)?.toInt() ?? 0;
        final stats = DashboardStats.fromJson(kpiRes);

        state = state.copyWith(
          balance: balanceVal,
          monthlyOrdersCount: monthlyOrders,
          stats: stats,
        );
      }

      // 2. Fetch Recent Orders
      final ordersRes = await ApiService.get('/orders', queryParams: {'pageSize': '5'});
      if (ordersRes is Map<String, dynamic> && ordersRes['data'] is List) {
        final rawList = ordersRes['data'] as List;
        final ordersList = rawList
            .map((item) => Order.fromJson(item as Map<String, dynamic>))
            .toList();
        state = state.copyWith(recentOrders: ordersList);
      }
    } catch (_) {
      // Retain current state on error
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  void toggleBalanceVisibility() {
    state = state.copyWith(balanceVisible: !state.balanceVisible);
  }
}

final dashboardProvider =
    StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  return DashboardNotifier();
});
