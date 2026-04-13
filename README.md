# Parkly 🅿️

Parkly is a modern, feature-rich smart parking application designed to simplify the urban parking experience. Built with Flutter and Firebase, it offers a seamless way for users to find, book, and pay for parking spots in real-time.

## 🌟 Key Features

- **Real-time Map Integration:** Discover available parking spots near you using Google Maps.
- **Smart Search:** Search by location, name, or address with intelligent suggestions.
- **Seamless Booking:** Reserve your spot in advance with duration-based pricing.
- **M-Pesa Integration:** Secure and easy mobile payments via Daraja API (STK Push).
- **Digital Tickets:** Access your active bookings via QR codes for quick entry/exit validation.
- **Notifications:** Get timely reminders when your parking session is about to expire.
- **Dark Mode Support:** A beautiful, eye-catching UI that adapts to your system theme.
- **Biometric Security:** Optional fingerprint/face unlock for secure access.
- **Offline Caching:** View your recent bookings and saved locations even without an internet connection using Hive.

## 🚀 Tech Stack

- **Framework:** [Flutter](https://flutter.dev) (Dart)
- **State Management:** [Riverpod](https://riverpod.dev)
- **Backend:** [Firebase](https://firebase.google.com) (Auth, Firestore, Cloud Messaging, Analytics)
- **Maps:** [Google Maps Flutter](https://pub.dev/packages/google_maps_flutter)
- **Local Database:** [Hive](https://pub.dev/packages/hive)
- **Animations:** [Flutter Animate](https://pub.dev/packages/flutter_animate) & [Lottie](https://pub.dev/packages/lottie)
- **Payment Gateway:** M-Pesa Daraja API
- **Utilities:** Connectivity Plus, Permission Handler, Local Auth, Geocoding, Geolocator

## 🛠️ Getting Started

### Prerequisites

- Flutter SDK (v3.11.0 or higher)
- Dart SDK
- Android Studio / VS Code
- A Firebase project

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/yourusername/parkly.git
   cd parkly
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Firebase Setup:**
   - Create a new Firebase project at [Firebase Console](https://console.firebase.google.com/).
   - Add an Android/iOS app to your Firebase project.
   - Download the `google-services.json` (for Android) or `GoogleService-Info.plist` (for iOS) and place them in the appropriate directories.
   - Alternatively, use the FlutterFire CLI:
     ```bash
     flutterfire configure
     ```

4. **Google Maps Setup:**
   - Obtain an API key from the [Google Cloud Console](https://console.cloud.google.com/).
   - Enable "Maps SDK for Android" and "Maps SDK for iOS".
   - Add your API key to `AndroidManifest.xml` and `AppDelegate.swift`.

5. **Run the app:**
   ```bash
   flutter run
   ```

## 📂 Project Structure

```text
lib/
├── config/         # Theme (AppTheme), constants, and global configurations
├── models/         # Data models (Booking, ParkingLocation, User)
├── providers/      # Riverpod providers for state management
├── services/       # Business logic & External APIs:
│   ├── auth_service.dart          # Firebase Auth integration
│   ├── mpesa_service.dart         # Daraja API / STK Push integration
│   ├── parking_service.dart       # Firestore parking/booking logic
│   ├── location_service.dart      # Geolocation and Navigation
│   └── notification_service.dart   # Local & Push notifications
├── utils/          # Helper classes and formatting tools
├── views/          # UI screens:
│   ├── auth/       # Login, Signup, Forgot Password
│   ├── home/       # Map, Booking, Payment, Success screens
│   ├── bookings/   # Active and Past booking lists/details
│   ├── admin/      # Management interface
│   └── profile/    # User settings and profile
└── widgets/        # Reusable UI components (Sheets, Banners, Shimmers)
```

## 📋 Recent Updates

- **Modernized UI:** Migrated to Material 3 with `surface` color schemes.
- **Improved Performance:** Implemented `coreLibraryDesugaring` for better compatibility with older Android devices.
- **Code Quality:** Achieved 0 lint warnings by migrating to `.withValues()` and implementing strict `BuildContext` async guards.
- **Enhanced Map:** Added custom markers and automated dark mode map styling.

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---
Built with ❤️ for a better parking experience.
