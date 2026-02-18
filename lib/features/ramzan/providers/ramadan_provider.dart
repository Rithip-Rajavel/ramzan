import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramadan_reminder/core/utils/date_time_utils.dart';
import 'package:ramadan_reminder/features/ramzan/data/repositories/ramadan_repository_impl.dart';
import 'package:ramadan_reminder/features/ramzan/data/datasources/local_ramadan_datasource.dart';
import 'package:ramadan_reminder/features/ramzan/domain/entities/ramadan_day.dart';
import 'package:ramadan_reminder/features/ramzan/domain/repositories/ramadan_repository.dart';

class RamadanNotifier extends StateNotifier<AsyncValue<List<RamadanDay>>> {
  final RamadanRepository _repository;

  RamadanNotifier(this._repository) : super(const AsyncValue.loading()) {
    _loadRamadanSchedule();
  }

  Future<void> _loadRamadanSchedule() async {
    state = const AsyncValue.loading();
    final result = await _repository.getRamadanSchedule();
    
    state = result.fold(
      (failure) => AsyncValue.error(failure as Object, StackTrace.current),
      (schedule) => AsyncValue.data(schedule),
    );
  }

  RamadanDay? getTodayRamadanDay() {
    final schedule = state.value;
    if (schedule == null) return null;
    
    final today = DateTime.now();
    for (final day in schedule) {
      if (DateTimeUtils.isSameDay(day.date, today)) {
        return day;
      }
    }
    return null;
  }

  int getCurrentRamadanDay() {
    final schedule = state.value;
    if (schedule == null) return 0;
    
    final dates = schedule.map((day) => day.date).toList();
    return DateTimeUtils.getCurrentRamadanDay(dates);
  }

  RamadanDay? getNextEvent() {
    final today = getTodayRamadanDay();
    if (today == null) return null;
    
    final now = DateTime.now();
    
    // Check if sehri is still upcoming
    if (today.sehri.isAfter(now)) {
      return today;
    }
    
    // Check if iftar is still upcoming
    if (today.iftar.isAfter(now)) {
      return today;
    }
    
    // If both events have passed, get tomorrow's day
    final schedule = state.value;
    if (schedule != null) {
      final tomorrow = today.date.add(const Duration(days: 1));
      for (final day in schedule) {
        if (DateTimeUtils.isSameDay(day.date, tomorrow)) {
          return day;
        }
      }
    }
    
    return null;
  }

  String getNextEventTime() {
    final nextEvent = getNextEvent();
    if (nextEvent == null) return '';
    
    final now = DateTime.now();
    
    if (nextEvent.sehri.isAfter(now)) {
      return 'Sehri';
    } else if (nextEvent.iftar.isAfter(now)) {
      return 'Iftar';
    }
    
    return '';
  }

  DateTime? getNextEventDateTime() {
    final nextEvent = getNextEvent();
    if (nextEvent == null) return null;
    
    final now = DateTime.now();
    
    if (nextEvent.sehri.isAfter(now)) {
      return nextEvent.sehri;
    } else if (nextEvent.iftar.isAfter(now)) {
      return nextEvent.iftar;
    }
    
    return null;
  }

  Duration getTimeUntilNextEvent() {
    final nextEventTime = getNextEventDateTime();
    if (nextEventTime == null) return Duration.zero;
    
    return DateTimeUtils.getTimeUntil(nextEventTime);
  }

  void refreshSchedule() {
    _loadRamadanSchedule();
  }
}

// Provider for LocalRamadanDataSource
final localRamadanDataSourceProvider = Provider<LocalRamadanDataSource>((ref) {
  return LocalRamadanDataSourceImpl();
});

// Provider for RamadanRepository
final ramadanRepositoryProvider = Provider<RamadanRepository>((ref) {
  final dataSource = ref.watch(localRamadanDataSourceProvider);
  return RamadanRepositoryImpl(dataSource: dataSource);
});

// Provider for RamadanNotifier
final ramadanProvider = StateNotifierProvider<RamadanNotifier, AsyncValue<List<RamadanDay>>>((ref) {
  final repository = ref.watch(ramadanRepositoryProvider);
  return RamadanNotifier(repository);
});

// Provider for today's Ramadan day
final todayRamadanDayProvider = Provider<RamadanDay?>((ref) {
  final ramadanNotifier = ref.watch(ramadanProvider.notifier);
  return ramadanNotifier.getTodayRamadanDay();
});

// Provider for current Ramadan day number
final currentRamadanDayProvider = Provider<int>((ref) {
  final ramadanNotifier = ref.watch(ramadanProvider.notifier);
  return ramadanNotifier.getCurrentRamadanDay();
});

// Provider for next event information
final nextEventProvider = Provider<NextEventInfo>((ref) {
  final ramadanNotifier = ref.watch(ramadanProvider.notifier);
  return NextEventInfo(
    eventName: ramadanNotifier.getNextEventTime(),
    eventTime: ramadanNotifier.getNextEventDateTime(),
    timeUntil: ramadanNotifier.getTimeUntilNextEvent(),
  );
});

class NextEventInfo {
  final String eventName;
  final DateTime? eventTime;
  final Duration timeUntil;

  const NextEventInfo({
    required this.eventName,
    required this.eventTime,
    required this.timeUntil,
  });
}
