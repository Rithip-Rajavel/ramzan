import 'package:dartz/dartz.dart';
import 'package:ramadan_reminder/core/errors/exceptions.dart' as exceptions;
import 'package:ramadan_reminder/core/errors/failures.dart' as failures;
import 'package:ramadan_reminder/core/utils/date_time_utils.dart';
import 'package:ramadan_reminder/features/ramzan/domain/entities/ramadan_day.dart';
import 'package:ramadan_reminder/features/ramzan/domain/repositories/ramadan_repository.dart';
import 'package:ramadan_reminder/features/ramzan/data/datasources/local_ramadan_datasource.dart';

class RamadanRepositoryImpl implements RamadanRepository {
  final LocalRamadanDataSource dataSource;

  RamadanRepositoryImpl({required this.dataSource});

  @override
  Future<Either<failures.Failure, List<RamadanDay>>> getRamadanSchedule() async {
    try {
      final ramadanDayModels = await dataSource.getRamadanSchedule();
      final ramadanDays = ramadanDayModels.map((model) => model.toEntity()).toList();
      return Right(ramadanDays);
    } on exceptions.ParseException catch (e) {
      return Left(failures.CacheFailure(e.message));
    } catch (e) {
      return Left(failures.CacheFailure('Failed to load Ramadan schedule: $e'));
    }
  }

  @override
  Future<Either<failures.Failure, RamadanDay?>> getTodayRamadanDay() async {
    try {
      final scheduleResult = await getRamadanSchedule();
      return scheduleResult.fold(
        (failure) => Left(failure),
        (schedule) {
          final today = DateTime.now();
          for (final day in schedule) {
            if (DateTimeUtils.isSameDay(day.date, today)) {
              return Right(day);
            }
          }
          return const Right(null);
        },
      );
    } catch (e) {
      return Left(failures.CacheFailure('Failed to get today\'s Ramadan day: $e'));
    }
  }

  @override
  Future<Either<failures.Failure, RamadanDay?>> getRamadanDayByDate(DateTime date) async {
    try {
      final scheduleResult = await getRamadanSchedule();
      return scheduleResult.fold(
        (failure) => Left(failure),
        (schedule) {
          for (final day in schedule) {
            if (DateTimeUtils.isSameDay(day.date, date)) {
              return Right(day);
            }
          }
          return const Right(null);
        },
      );
    } catch (e) {
      return Left(failures.CacheFailure('Failed to get Ramadan day for date: $e'));
    }
  }

  @override
  Future<Either<failures.Failure, int>> getCurrentRamadanDay() async {
    try {
      final scheduleResult = await getRamadanSchedule();
      return scheduleResult.fold(
        (failure) => Left(failure),
        (schedule) {
          final dates = schedule.map((day) => day.date).toList();
          final currentDay = DateTimeUtils.getCurrentRamadanDay(dates);
          return Right(currentDay);
        },
      );
    } catch (e) {
      return Left(failures.CacheFailure('Failed to get current Ramadan day: $e'));
    }
  }
}
