import 'package:equatable/equatable.dart';

class RamadanDay extends Equatable {
  final int day;
  final DateTime date;
  final DateTime sehri;
  final DateTime sunrise;
  final DateTime iftar;

  const RamadanDay({
    required this.day,
    required this.date,
    required this.sehri,
    required this.sunrise,
    required this.iftar,
  });

  @override
  List<Object?> get props => [day, date, sehri, sunrise, iftar];

  @override
  String toString() {
    return 'RamadanDay(day: $day, date: $date, sehri: $sehri, sunrise: $sunrise, iftar: $iftar)';
  }

  RamadanDay copyWith({
    int? day,
    DateTime? date,
    DateTime? sehri,
    DateTime? sunrise,
    DateTime? iftar,
  }) {
    return RamadanDay(
      day: day ?? this.day,
      date: date ?? this.date,
      sehri: sehri ?? this.sehri,
      sunrise: sunrise ?? this.sunrise,
      iftar: iftar ?? this.iftar,
    );
  }
}
