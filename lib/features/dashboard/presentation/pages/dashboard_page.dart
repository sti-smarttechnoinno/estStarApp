import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/balance_card.dart';
import '../widgets/quick_actions_section.dart';
import '../widgets/statistics_section.dart';
import '../widgets/recent_orders_section.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RefreshIndicator(
      onRefresh: () => ref.read(dashboardProvider.notifier).loadRealData(),
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          const DashboardHeader(),
          const SliverToBoxAdapter(
              child: SizedBox(height: AppConstants.sm)),
          const BalanceCard(),
          const SliverToBoxAdapter(
              child: SizedBox(height: AppConstants.xxl)),
          const QuickActionsSection(),
          const SliverToBoxAdapter(
              child: SizedBox(height: AppConstants.xxl)),
          const StatisticsSection(),
          const SliverToBoxAdapter(
              child: SizedBox(height: AppConstants.xxl)),
          const RecentOrdersSection(),
          SliverToBoxAdapter(
            child: SizedBox(
              height: AppConstants.bottomNavHeight + AppConstants.xxl,
            ),
          ),
        ],
      ),
    );
  }
}
