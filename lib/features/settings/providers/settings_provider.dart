import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramadan_reminder/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:ramadan_reminder/features/settings/domain/entities/notification_settings.dart';
import 'package:ramadan_reminder/features/settings/domain/repositories/settings_repository.dart';

class SettingsNotifier extends StateNotifier<AsyncValue<NotificationSettings>> {
  final SettingsRepository _repository;

  SettingsNotifier(this._repository) : super(const AsyncValue.loading()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    state = const AsyncValue.loading();
    final result = await _repository.getNotificationSettings();
    
    state = result.fold(
      (failure) => AsyncValue.error(failure as Object, StackTrace.current),
      (settings) => AsyncValue.data(settings),
    );
  }

  Future<void> updateSettings(NotificationSettings newSettings) async {
    state = const AsyncValue.loading();
    final result = await _repository.saveNotificationSettings(newSettings);
    
    result.fold(
      (failure) => state = AsyncValue.error(failure as Object, StackTrace.current),
      (success) => state = AsyncValue.data(newSettings),
    );
  }

  Future<void> toggleSehriNotifications(bool value) async {
    final currentSettings = state.value ?? const NotificationSettings();
    await updateSettings(currentSettings.copyWith(enableSehriNotifications: value));
  }

  Future<void> toggleIftarNotifications(bool value) async {
    final currentSettings = state.value ?? const NotificationSettings();
    await updateSettings(currentSettings.copyWith(enableIftarNotifications: value));
  }

  Future<void> toggleOneHourBefore(bool value) async {
    final currentSettings = state.value ?? const NotificationSettings();
    await updateSettings(currentSettings.copyWith(enableOneHourBefore: value));
  }

  Future<void> toggleThirtyMinutesBefore(bool value) async {
    final currentSettings = state.value ?? const NotificationSettings();
    await updateSettings(currentSettings.copyWith(enableThirtyMinutesBefore: value));
  }

  Future<void> toggleTenMinutesBefore(bool value) async {
    final currentSettings = state.value ?? const NotificationSettings();
    await updateSettings(currentSettings.copyWith(enableTenMinutesBefore: value));
  }
}

// Provider for SettingsRepository
final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepositoryImpl();
});

// Provider for SettingsNotifier
final settingsProvider = StateNotifierProvider<SettingsNotifier, AsyncValue<NotificationSettings>>((ref) {
  final repository = ref.watch(settingsRepositoryProvider);
  return SettingsNotifier(repository);
});
