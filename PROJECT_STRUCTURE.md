# Parkly Project Architecture

This document provides a detailed overview of the Parkly Flutter project structure and core components.

## 🏛️ Architecture Overview
Parkly follows a **Feature-First** structure combined with **Riverpod** for state management and **Firebase** as the primary backend.

## 📂 Directory Breakdown

### `lib/config/`
Global configuration and styling.
- `app_constants.dart`: API keys (Google Maps), default coordinates (Nairobi), and UI constants.
- `app_theme.dart`: Material 3 theme definitions, custom color schemes, and typography (Urbanist & DM Sans).

### `lib/models/`
Data structures and serialization.
- `user_model.dart`: User profile and preferences.
- `parking_location.dart`: Parking spot details, coordinates, and availability status.
- `booking_model.dart`: Reservation details, timeframes, and status.

### `lib/providers/`
State management logic using Riverpod.
- `app_providers.dart`: Global providers for services, user state, and navigation.
- `parking_providers.dart`: Logic for filtering and fetching parking locations.

### `lib/services/`
External service integrations.
- `auth_service.dart`: Handles Firebase Authentication (Email/Password, Google).
- `parking_service.dart`: Manages Firestore CRUD operations for bookings and spots.
- `mpesa_service.dart`: Integrates with Safaricom's Daraja API for STK Push payments.
- `location_service.dart`: Wraps Geolocator and Google Maps for routing.
- `notification_service.dart`: Manages Firebase Cloud Messaging and local alerts.

### `lib/views/`
UI screens organized by feature.
- `auth/`: Login, Signup, and Password Recovery.
- `home/`: The interactive map, search interface, and booking flow.
- `bookings/`: History and active reservation management.
- `profile/`: User account settings and support.
- `admin/`: Internal management dashboard for parking operators.

### `lib/widgets/`
Reusable UI components.
- `parking_detail_sheet.dart`: Interactive bottom sheet for spot details.
- `search_bar_widget.dart`: Custom search with autocomplete.
- `active_booking_banner.dart`: Persistent notification for ongoing sessions.
- `shimmer_loading.dart`: Skeleton loaders for better UX.

## 🛠️ Key Workflows

### 1. Booking Flow
`Map Selection` -> `Booking Sheet` -> `M-Pesa Payment` -> `QR Ticket Generation` -> `Active Session`

### 2. Real-time Updates
The app uses Firestore Streams to listen for changes in parking availability, which automatically updates map markers via Riverpod.

### 3. Payment Integration
Payments are handled via a secure backend call to the Daraja API, triggering an STK Push on the user's phone. The app listens for the callback to confirm the booking.

---
*Last Updated: May 2026*
