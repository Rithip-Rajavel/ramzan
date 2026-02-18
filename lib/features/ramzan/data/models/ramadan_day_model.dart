import 'package:json_annotation/json_annotation.dart';
import 'package:ramadan_reminder/core/utils/date_time_utils.dart';
import 'package:ramadan_reminder/features/ramzan/domain/entities/ramadan_day.dart';

part 'ramadan_day_model.g.dart';

@JsonSerializable()
class RamadanDayModel {
  @JsonKey(name: 'day')
  final int day;
  
  @JsonKey(name: 'date')
  final String dateString;
  
  @JsonKey(name: 'sehri')
  final String sehriTime;
  
  @JsonKey(name: 'sunrise')
  final String sunriseTime;
  
  @JsonKey(name: 'iftar')
  final String iftarTime;

  const RamadanDayModel({
    required this.day,
    required this.dateString,
    required this.sehriTime,
    required this.sunriseTime,
    required this.iftarTime,
  });

  factory RamadanDayModel.fromJson(Map<String, dynamic> json) =>
      _$RamadanDayModelFromJson(json);

  Map<String, dynamic> toJson() => _$RamadanDayModelToJson(this);

  RamadanDay toEntity() {
    final date = DateTime.parse(dateString);
    
    return RamadanDay(
      day: day,
      date: date,
      sehri: DateTimeUtils.parseTime(sehriTime, date),
      sunrise: DateTimeUtils.parseTime(sunriseTime, date),
      iftar: DateTimeUtils.parseTime(iftarTime, date),
    );
  }

  factory RamadanDayModel.fromEntity(RamadanDay entity) {
    return RamadanDayModel(
      day: entity.day,
      dateString: entity.date.toIso8601String().split('T')[0],
      sehriTime: DateTimeUtils.formatTime(entity.sehri),
      sunriseTime: DateTimeUtils.formatTime(entity.sunrise),
      iftarTime: DateTimeUtils.formatTime(entity.iftar),
    );
  }
}

@JsonSerializable()
class RamadanDataModel {
  @JsonKey(name: 'year')
  final int year;
  
  @JsonKey(name: 'hijri_year')
  final int hijriYear;
  
  @JsonKey(name: 'location')
  final String location;
  
  @JsonKey(name: 'ramadan_schedule')
  final List<RamadanDayModel> schedule;

  const RamadanDataModel({
    required this.year,
    required this.hijriYear,
    required this.location,
    required this.schedule,
  });

  factory RamadanDataModel.fromJson(Map<String, dynamic> json) =>
      _$RamadanDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$RamadanDataModelToJson(this);

  List<RamadanDay> toEntityList() {
    return schedule.map((model) => model.toEntity()).toList();
  }
}
