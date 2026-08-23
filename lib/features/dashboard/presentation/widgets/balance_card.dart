import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/extensions/string_extensions.dart';
import '../providers/dashboard_provider.dart';

class BalanceCard extends ConsumerWidget {
  const BalanceCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dashboardProvider);

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppConstants.xl),
        child: Container(
          height: AppConstants.balanceCardHeight,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFD71920),
                Color(0xFFB0151B),
                Color(0xFF8B1014),
              ],
            ),
            borderRadius: BorderRadius.circular(AppConstants.radiusXxl),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withAlpha(50),
                blurRadius: 24,
                offset: const Offset(0, 8),
                spreadRadius: -2,
              ),
            ],
          ),
          child: Stack(
            children: [
              // Watermark logo
              Positioned(
                right: -20,
                top: -20,
                child: Opacity(
                  opacity: 0.08,
                  child: Text(
                    'ESTSTAR',
                    style: TextStyle(
                      fontSize: 80,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: -3,
                    ),
                  ),
                ),
              ),

              // Card Image (Background layer - right side)
              Positioned(
                right: 8,
                top: 8,
                bottom: 8,
                child: Image.asset(
                  'assets/images/balance-card.png',
                  fit: BoxFit.contain,
                ),
              ),

              // Content (Foreground layer)
              Padding(
                padding: const EdgeInsets.all(AppConstants.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top row
                    Row(
                      children: [
                        Text(
                          'Solde disponible',
                          style: AppTypography.bodyMedium.copyWith(
                            color: Colors.white.withAlpha(200),
                          ),
                        ),
                        const SizedBox(width: AppConstants.sm),
                        GestureDetector(
                          onTap: () => ref
                              .read(dashboardProvider.notifier)
                              .toggleBalanceVisibility(),
                          child: Icon(
                            state.balanceVisible
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            size: 18,
                            color: Colors.white.withAlpha(180),
                          ),
                        ),
                      ],
                    ),

                    const Spacer(),

                    // Amount
                    Text(
                      state.balanceVisible
                          ? state.balance.formattedDA
                          : '•••••• DA',
                      style: AppTypography.balanceAmount.copyWith(
                        letterSpacing: state.balanceVisible ? -1.0 : 2.0,
                      ),
                    ),

                    const Spacer(),

                    // Bottom chips
                    Row(
                      children: [
                        _BalanceChip(
                          label: 'Commandes ce mois',
                          value: '${state.monthlyOrdersCount} Commandes',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BalanceChip extends StatelessWidget {
  final String label;
  final String value;

  const _BalanceChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(25),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withAlpha(30),
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppTypography.chipText.copyWith(
              color: Colors.white.withAlpha(200),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            value,
            style: AppTypography.chipText.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
