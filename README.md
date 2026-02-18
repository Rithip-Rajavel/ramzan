# Ramadan Reminder 2026

A production-ready Flutter application for Ramadan 2026 (1447 Hijri) with local notifications for Sehri and Iftar times in Thirupathur, Tamil Nadu.

## Features

- **Clean Architecture**: Feature-first folder structure with proper separation of concerns
- **Local Notifications**: Schedule Sehri and Iftar reminders (1 hour, 30 minutes, 10 minutes before)
- **Offline Functionality**: Works completely offline without internet connectivity
- **Material 3 UI**: Modern, beautiful interface with light/dark theme support
- **State Management**: Riverpod for reactive state management
- **Live Countdown**: Real-time countdown to next prayer time
- **Settings Management**: Configurable notification preferences

## Architecture

lib/
├── core/
│   ├── constants/          # App constants
│   ├── errors/            # Error handling
│   └── utils/             # Utility functions
├── features/
│   ├── ramzan/            # Ramadan schedule feature
│   │   ├── data/          # Data layer (models, repositories, datasources)
│   │   ├── domain/        # Domain layer (entities, repositories, usecases)
│   │   └── presentation/  # UI layer (screens, widgets, providers)
│   ├── notifications/     # Notification service
│   └── settings/          # App settings
└── shared/                # Shared components

## Technical Stack

- **Flutter**: ^3.10.0
- **State Management**: Riverpod ^2.4.9
- **Local Notifications**: flutter_local_notifications ^16.3.0
- **Timezone**: timezone ^0.9.2
- **Local Storage**: shared_preferences ^2.2.2
- **Code Generation**: json_serializable, riverpod_generator

## Notification Features

- **Scheduling**: Automatic scheduling of all 30 Ramadan days
- **Multiple Reminders**: 1 hour, 30 minutes, and 10 minutes before each prayer
- **Boot Recovery**: Automatic rescheduling after device reboot
- **Permission Handling**: Runtime permission requests (Android 13+ & iOS)
- **Timezone Support**: Automatic timezone detection and conversion

## Data Source

The app uses embedded JSON data for Ramadan 2026 schedule:
- Location: Thirupathur, Tamil Nadu
- Hijri Year: 1447
- Gregorian Year: 2026
- Duration: 30 days (February 19 - March 20, 2026)

## Getting Started

### Prerequisites

- Flutter SDK ^3.10.0
- Dart SDK ^3.0.0
- For iOS: Xcode and CocoaPods
- For Android: Android SDK with API 33+

### Installation

1. Clone the repository
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Generate code:
   ```bash
   flutter packages pub run build_runner build --delete-conflicting-outputs
   ```
4. Run the app:
   ```bash
   flutter run
   ```

### Platform Setup

#### Android
- Add notification permissions in `AndroidManifest.xml`
- Configure boot receiver for notification rescheduling
- Handle Android 13+ runtime permissions

#### iOS
- Configure notification permissions in `Info.plist`
- Add background modes for notification scheduling
- Handle iOS notification permissions

## Usage

1. **First Launch**: Grant notification permissions
2. **Home Screen**: View today's Ramadan day, prayer times, and countdown
3. **Settings**: Configure notification preferences
4. **Notifications**: Receive automatic reminders for Sehri and Iftar

## Notification Settings

- Enable/disable Sehri notifications
- Enable/disable Iftar notifications
- Choose reminder timing (1 hour, 30 minutes, 10 minutes before)
- Reschedule or clear all notifications

## Error Handling

- Production-grade error handling with custom failure types
- Graceful fallback for permission denials
- Network-independent operation
- Comprehensive logging and debugging

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Run tests and ensure code quality
5. Submit a pull request

## License

This project is licensed under the MIT License.

## Support

For issues and feature requests, please create an issue in the repository.

---

**Developed with ❤️ for Ramadan 2026**
