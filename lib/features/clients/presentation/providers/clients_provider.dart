import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_service.dart';
import '../../../auth/presentation/controller/auth_provider.dart';
import '../../data/datasources/mock_clients.dart';
import '../../domain/entities/client.dart';

// Provider for assigned wilayas of current delegate
final delegateAssignedWilayasProvider = Provider<List<String>>((ref) {
  final authState = ref.watch(authProvider);
  return authState.assignedWilayas;
});

// Provider for assigned region of current delegate
final delegateAssignedRegionProvider = Provider<String>((ref) {
  final authState = ref.watch(authProvider);
  return authState.assignedRegion;
});

// Raw async clients provider fetching directly from Laravel Backend API
final rawClientsProvider = FutureProvider<List<Client>>((ref) async {
  try {
    final response = await ApiService.get('/clients', queryParams: {'pageSize': '100'});
    if (response is Map<String, dynamic> && response['data'] != null) {
      final list = response['data'] as List;
      final parsed = list.map((item) => Client.fromJson(item as Map<String, dynamic>)).toList();
      if (parsed.isNotEmpty) return parsed;
    }
  } catch (_) {
    // If backend endpoint is unreachable or errors, fallback to mockClients
  }
  return mockClients;
});

// Clients assigned to the logged-in delegate only (matching region and assigned wilayas)
final clientsProvider = Provider<List<Client>>((ref) {
  final asyncClients = ref.watch(rawClientsProvider);
  final allClients = asyncClients.value;

  if (allClients != null && allClients.isNotEmpty) {
    final authState = ref.watch(authProvider);
    final region = authState.assignedRegion;
    final assignedWilayas = authState.assignedWilayas;
    final delegateId = authState.delegateId;

    final filtered = allClients.where((client) {
      final isExplicitlyAssigned = client.delegateId != null && client.delegateId == delegateId;
      final matchesRegionAndWilaya = (region.isEmpty || client.region == region) &&
          (assignedWilayas.isEmpty || assignedWilayas.contains(client.wilaya));

      return isExplicitlyAssigned || matchesRegionAndWilaya || (region.isEmpty && assignedWilayas.isEmpty);
    }).toList();

    return filtered.isNotEmpty ? filtered : allClients;
  }

  return mockClients;
});

// Favorites
final favoritesProvider = Provider<List<Client>>((ref) {
  final clients = ref.watch(clientsProvider);
  return clients.where((c) => c.isFavorite).toList();
});

// Search query
final searchQueryProvider = StateProvider<String>((ref) => '');

// Active filter
final clientsFilterProvider = StateProvider<ClientsFilter>((ref) {
  return const ClientsFilter();
});

class ClientsFilter {
  final String? wilaya;
  final BusinessType? businessType;
  final ClientStatus? status;
  final bool? hasDebt;
  final ClientSortBy sortBy;

  const ClientsFilter({
    this.wilaya,
    this.businessType,
    this.status,
    this.hasDebt,
    this.sortBy = ClientSortBy.name,
  });

  ClientsFilter copyWith({
    String? wilaya,
    BusinessType? businessType,
    ClientStatus? status,
    bool? hasDebt,
    ClientSortBy? sortBy,
    bool clearWilaya = false,
    bool clearBusinessType = false,
    bool clearStatus = false,
    bool clearHasDebt = false,
  }) {
    return ClientsFilter(
      wilaya: clearWilaya ? null : (wilaya ?? this.wilaya),
      businessType:
          clearBusinessType ? null : (businessType ?? this.businessType),
      status: clearStatus ? null : (status ?? this.status),
      hasDebt: clearHasDebt ? null : (hasDebt ?? this.hasDebt),
      sortBy: sortBy ?? this.sortBy,
    );
  }

  bool get hasActiveFilters =>
      wilaya != null ||
      businessType != null ||
      status != null ||
      hasDebt != null;
}

enum ClientSortBy { name, recent, orders, revenue }

// Filtered clients
final filteredClientsProvider = Provider<List<Client>>((ref) {
  final clients = ref.watch(clientsProvider);
  final query = ref.watch(searchQueryProvider).toLowerCase();
  final filter = ref.watch(clientsFilterProvider);

  var result = clients;

  // Search
  if (query.isNotEmpty) {
    result = result.where((c) {
      return c.name.toLowerCase().contains(query) ||
          c.code.toLowerCase().contains(query) ||
          c.phone.contains(query) ||
          c.wilaya.toLowerCase().contains(query);
    }).toList();
  }

  // Filters
  if (filter.wilaya != null) {
    result = result.where((c) => c.wilaya == filter.wilaya).toList();
  }
  if (filter.businessType != null) {
    result =
        result.where((c) => c.businessType == filter.businessType).toList();
  }
  if (filter.status != null) {
    result = result.where((c) => c.status == filter.status).toList();
  }
  if (filter.hasDebt != null) {
    result = result.where((c) => c.hasDebt == filter.hasDebt).toList();
  }

  // Sort
  switch (filter.sortBy) {
    case ClientSortBy.name:
      result.sort((a, b) => a.name.compareTo(b.name));
      break;
    case ClientSortBy.recent:
      result.sort((a, b) =>
          (b.lastOrderDate ?? DateTime(0))
              .compareTo(a.lastOrderDate ?? DateTime(0)));
      break;
    case ClientSortBy.orders:
      result.sort((a, b) => b.totalOrders.compareTo(a.totalOrders));
      break;
    case ClientSortBy.revenue:
      result.sort((a, b) => b.totalRevenue.compareTo(a.totalRevenue));
      break;
  }

  return result;
});

// Statistics
final clientsStatisticsProvider = Provider<ClientsStatistics>((ref) {
  final clients = ref.watch(clientsProvider);

  final total = clients.length;
  final active = clients.where((c) => c.status == ClientStatus.active).length;
  final todayOrders = clients
      .where((c) =>
          c.lastOrderDate != null &&
          c.lastOrderDate!.isAfter(DateTime.now().subtract(const Duration(days: 1))))
      .length;
  final totalRevenue =
      clients.fold(0.0, (sum, c) => sum + c.totalRevenue);

  return ClientsStatistics(
    total: total,
    active: active,
    todayOrders: todayOrders,
    totalRevenue: totalRevenue,
  );
});

class ClientsStatistics {
  final int total;
  final int active;
  final int todayOrders;
  final double totalRevenue;

  const ClientsStatistics({
    required this.total,
    required this.active,
    required this.todayOrders,
    required this.totalRevenue,
  });
}
