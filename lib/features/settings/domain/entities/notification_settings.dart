import 'package:equatable/equatable.dart';

class NotificationSettings extends Equatable {
  final bool enableSehriNotifications;
  final bool enableIftarNotifications;
  final bool enableOneHourBefore;
  final bool enableThirtyMinutesBefore;
  final bool enableTenMinutesBefore;

  const NotificationSettings({
    this.enableSehriNotifications = true,
    this.enableIftarNotifications = true,
    this.enableOneHourBefore = true,
    this.enableThirtyMinutesBefore = true,
    this.enableTenMinutesBefore = true,
  });

  List<int> get selectedOffsets {
    final offsets = <int>[];
    if (enableOneHourBefore) offsets.add(60);
    if (enableThirtyMinutesBefore) offsets.add(30);
    if (enableTenMinutesBefore) offsets.add(10);
    return offsets;
  }

  bool get hasAnyNotificationEnabled => enableSehriNotifications || enableIftarNotifications;

  NotificationSettings copyWith({
    bool? enableSehriNotifications,
    bool? enableIftarNotifications,
    bool? enableOneHourBefore,
    bool? enableThirtyMinutesBefore,
    bool? enableTenMinutesBefore,
  }) {
    return NotificationSettings(
      enableSehriNotifications: enableSehriNotifications ?? this.enableSehriNotifications,
      enableIftarNotifications: enableIftarNotifications ?? this.enableIftarNotifications,
      enableOneHourBefore: enableOneHourBefore ?? this.enableOneHourBefore,
      enableThirtyMinutesBefore: enableThirtyMinutesBefore ?? this.enableThirtyMinutesBefore,
      enableTenMinutesBefore: enableTenMinutesBefore ?? this.enableTenMinutesBefore,
    );
  }

  @override
  List<Object?> get props => [
        enableSehriNotifications,
        enableIftarNotifications,
        enableOneHourBefore,
        enableThirtyMinutesBefore,
        enableTenMinutesBefore,
      ];

  @override
  String toString() {
    return 'NotificationSettings('
        'enableSehriNotifications: $enableSehriNotifications, '
        'enableIftarNotifications: $enableIftarNotifications, '
        'enableOneHourBefore: $enableOneHourBefore, '
        'enableThirtyMinutesBefore: $enableThirtyMinutesBefore, '
        'enableTenMinutesBefore: $enableTenMinutesBefore)';
  }
}
