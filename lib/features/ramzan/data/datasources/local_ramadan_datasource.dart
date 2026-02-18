import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:ramadan_reminder/core/constants/app_constants.dart';
import 'package:ramadan_reminder/core/errors/exceptions.dart' as exceptions;
import 'package:ramadan_reminder/features/ramzan/data/models/ramadan_day_model.dart';

abstract class LocalRamadanDataSource {
  Future<List<RamadanDayModel>> getRamadanSchedule();
}

class LocalRamadanDataSourceImpl implements LocalRamadanDataSource {
  @override
  Future<List<RamadanDayModel>> getRamadanSchedule() async {
    try {
      final String jsonString = await rootBundle.loadString(AppConstants.ramadanDataAssetPath);
      final Map<String, dynamic> jsonMap = json.decode(jsonString);
      final ramadanDataModel = RamadanDataModel.fromJson(jsonMap);
      return ramadanDataModel.schedule;
    } catch (e) {
      throw exceptions.ParseException('Failed to parse Ramadan data: $e');
    }
  }
}
