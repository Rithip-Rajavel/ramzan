// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ramadan_day_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RamadanDayModel _$RamadanDayModelFromJson(Map<String, dynamic> json) =>
    RamadanDayModel(
      day: (json['day'] as num).toInt(),
      dateString: json['date'] as String,
      sehriTime: json['sehri'] as String,
      sunriseTime: json['sunrise'] as String,
      iftarTime: json['iftar'] as String,
    );

Map<String, dynamic> _$RamadanDayModelToJson(RamadanDayModel instance) =>
    <String, dynamic>{
      'day': instance.day,
      'date': instance.dateString,
      'sehri': instance.sehriTime,
      'sunrise': instance.sunriseTime,
      'iftar': instance.iftarTime,
    };

RamadanDataModel _$RamadanDataModelFromJson(Map<String, dynamic> json) =>
    RamadanDataModel(
      year: (json['year'] as num).toInt(),
      hijriYear: (json['hijri_year'] as num).toInt(),
      location: json['location'] as String,
      schedule: (json['ramadan_schedule'] as List<dynamic>)
          .map((e) => RamadanDayModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$RamadanDataModelToJson(RamadanDataModel instance) =>
    <String, dynamic>{
      'year': instance.year,
      'hijri_year': instance.hijriYear,
      'location': instance.location,
      'ramadan_schedule': instance.schedule,
    };
