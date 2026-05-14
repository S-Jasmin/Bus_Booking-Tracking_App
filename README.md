# Bus Tracking App

A Flutter mobile application for real-time bus tracking and management, powered by Firebase.

## Features

### Passengers
- Sign up / Sign in with Firebase Auth
- View bus schedules and routes
- Book and cancel tickets
- Track buses live on the map ("Where is my bus?")
- View booked and cancelled ticket history
- Manage profile

### Manager
- Manager home dashboard
- Bus management (add, update, remove buses)
- Bus management dashboard with overview
- User management
- Driver phone directory
- Schedule management
- Manager profile

### Admin
- Admin sign up / sign in
- Full platform administration

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter (Dart) |
| Auth | Firebase Authentication |
| Database | Firebase Realtime Database + Cloud Firestore |
| Storage | Firebase Storage |
| Maps | Google Maps Flutter + flutter_map |
| PDF | pdf + printing |
| Fonts | Google Fonts |
| HTTP | http |

## Project Structure

```
lib/
├── adminscreen/        # Admin auth screens
├── screens/            # Passenger & manager screens
├── firebase_options.dart
└── main.dart
```

## Getting Started

### Prerequisites
- Flutter SDK `^3.7.0`
- Firebase project configured for Android & iOS
- Google Maps API key

### Setup

1. Clone the repository
2. Run `flutter pub get`
3. Add your `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
4. Add your Google Maps API key to the Android manifest and iOS AppDelegate
5. Run the app:

```bash
flutter run
```

## Firebase Services Used

- **Authentication** — email/password login for users, managers, and admins
- **Realtime Database** — live bus location updates
- **Cloud Firestore** — bookings, schedules, user data
- **Storage** — profile images and assets
