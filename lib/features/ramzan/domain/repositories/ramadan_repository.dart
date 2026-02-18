import 'package:dartz/dartz.dart';
import 'package:ramadan_reminder/core/errors/failures.dart';
import 'package:ramadan_reminder/features/ramzan/domain/entities/ramadan_day.dart';

abstract class RamadanRepository {
  Future<Either<Failure, List<RamadanDay>>> getRamadanSchedule();
  Future<Either<Failure, RamadanDay?>> getTodayRamadanDay();
  Future<Either<Failure, RamadanDay?>> getRamadanDayByDate(DateTime date);
  Future<Either<Failure, int>> getCurrentRamadanDay();
}
