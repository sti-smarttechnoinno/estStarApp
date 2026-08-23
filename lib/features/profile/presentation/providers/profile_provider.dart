import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/controller/auth_provider.dart';
import '../../domain/entities/profile.dart';
import '../../data/datasources/mock_profile.dart';

final profileProvider = Provider<UserProfile>((ref) {
  final authState = ref.watch(authProvider);
  if (authState.user != null) {
    return UserProfile.fromJson(authState.user!);
  }
  return mockProfile;
});

final performanceProvider = Provider<PerformanceData>((ref) {
  return mockPerformance;
});

final statisticsProvider = Provider<ProfileStatistics>((ref) {
  return mockStatistics;
});

final systemStatusProvider = Provider<SystemStatus>((ref) {
  return mockSystemStatus;
});

final settingsProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => mockSettings;

  void toggleDarkMode() {
    state = state.copyWith(darkMode: !state.darkMode);
  }

  void toggleNotifications() {
    state = state.copyWith(notificationsEnabled: !state.notificationsEnabled);
  }

  void toggleBiometric() {
    state = state.copyWith(biometricEnabled: !state.biometricEnabled);
  }
}
