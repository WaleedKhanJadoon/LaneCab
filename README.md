# LaneCab Driver App ðŸš•

A professional, feature-rich Flutter driver app for taxi/ride-sharing dispatch systems like Icabi and CabTreasure.

## Features ðŸŒŸ

### Core Functionality

- âœ… Firebase Authentication (Phone OTP)
- âœ… Real-time GPS Location Tracking
- âœ… Online/Offline Status Management
- âœ… Real-time Ride Notifications
- âœ… Automatic Location Updates to Dispatcher

### Driver Features

- ðŸ‘¤ **Driver Profile Management** - Personal info, vehicle details, bank account
- ðŸ“ **Live Location Tracking** - Real-time GPS updates every 10 meters
- ðŸŽ¯ **Ride Requests** - View available rides with full details
- ðŸ’° **Earnings Tracking** - Real-time earnings dashboard with breakdown
- â­ **Rating System** - View ratings and reviews from passengers
- ðŸ“Š **Trip History** - Complete trip records with details
- ðŸ’³ **Payment Integration Ready** - Support for multiple payment methods
- ðŸ”” **Push Notifications** - Real-time ride alerts (Firebase Cloud Messaging ready)

### UI/UX Features

- ðŸŽ¨ Modern Material 3 Design
- ðŸ“± Responsive Layout for all screen sizes
- ðŸŒ™ Clean, professional color scheme
- âš¡ Smooth animations and transitions
- ðŸ“Š Analytics-ready charts and graphs

## Architecture ðŸ—ï¸

### Project Structure

```
lib/
â”œâ”€â”€ main.dart                    # App entry point
â”œâ”€â”€ core/
â”‚   â”œâ”€â”€ models/
â”‚   â”‚   â”œâ”€â”€ driver.dart         # Driver model
â”‚   â”‚   â”œâ”€â”€ ride.dart           # Ride model
â”‚   â”‚   â”œâ”€â”€ rating.dart         # Rating model
â”‚   â”‚   â”œâ”€â”€ transaction.dart    # Transaction model
â”‚   â”‚   â””â”€â”€ job.dart            # Job model
â”‚   â”œâ”€â”€ firestore_service.dart  # Firestore database service
â”‚   â”œâ”€â”€ location_service.dart   # GPS location service
â”‚   â”œâ”€â”€ auth_storage.dart       # Local authentication storage
â”‚   â””â”€â”€ app_session.dart        # App session management
â”œâ”€â”€ screens/
â”‚   â”œâ”€â”€ driver_home_screen_pro.dart    # Main dashboard
â”‚   â”œâ”€â”€ profile_screen.dart            # Driver profile
â”‚   â”œâ”€â”€ earnings_screen.dart           # Earnings & transactions
â”‚   â”œâ”€â”€ available_rides_screen.dart    # Ride acceptance
â”‚   â”œâ”€â”€ company_code_screen.dart       # Company login
â”‚   â”œâ”€â”€ phone_screen.dart              # Phone authentication
â”‚   â”œâ”€â”€ otp_screen.dart                # OTP verification
â”‚   â”œâ”€â”€ job_offer_screen.dart          # Ride offer
â”‚   â”œâ”€â”€ job_details_screen.dart        # Trip details
â”‚   â”œâ”€â”€ fare_meter_screen.dart         # Metered fare calculation
â”‚   â””â”€â”€ map_screen.dart                # Google Maps navigation
â””â”€â”€ firebase_options.dart       # Firebase configuration
```

### Technology Stack

- **Framework**: Flutter 3.0+
- **Backend**: Firebase (Auth, Firestore, Storage)
- **Maps**: Google Maps Flutter
- **Location**: Geolocator
- **State Management**: Provider
- **Local Storage**: Shared Preferences
- **UI Kit**: Material 3

## Installation & Setup ðŸš€

### Prerequisites

- Flutter 3.0+
- Dart 3.0+
- Android SDK 31+
- Xcode 13+ (for iOS)
- Firebase Project

### 1. Clone the Repository

```bash
git clone <repository-url>
cd lanecab
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Configure Firebase

Already configured in `lib/firebase_options.dart` with project ID: **taxidispatchsystem**

### 4. Run the App

```bash
flutter run
```

Or for specific platform:

```bash
flutter run -d android
flutter run -d ios
flutter run -d chrome
```

## Firebase Setup ðŸ“±

### Collections Structure

```
drivers/
â”œâ”€â”€ {driverId}
â”‚   â”œâ”€â”€ name
â”‚   â”œâ”€â”€ phone
â”‚   â”œâ”€â”€ email
â”‚   â”œâ”€â”€ profileImageUrl
â”‚   â”œâ”€â”€ vehicleModel
â”‚   â”œâ”€â”€ vehicleNumber
â”‚   â”œâ”€â”€ vehicleColor
â”‚   â”œâ”€â”€ rating
â”‚   â”œâ”€â”€ totalTrips
â”‚   â”œâ”€â”€ reviewCount
â”‚   â”œâ”€â”€ isOnline
â”‚   â”œâ”€â”€ location (GeoPoint)
â”‚   â”œâ”€â”€ totalEarnings
â”‚   â””â”€â”€ walletBalance

rides/
â”œâ”€â”€ {rideId}
â”‚   â”œâ”€â”€ driverId
â”‚   â”œâ”€â”€ passengerId
â”‚   â”œâ”€â”€ passengerName
â”‚   â”œâ”€â”€ passengerRating
â”‚   â”œâ”€â”€ pickupAddress
â”‚   â”œâ”€â”€ dropoffAddress
â”‚   â”œâ”€â”€ fare
â”‚   â”œâ”€â”€ distance
â”‚   â”œâ”€â”€ estimatedDuration
â”‚   â”œâ”€â”€ status (pending, accepted, started, completed, cancelled)
â”‚   â”œâ”€â”€ requestedAt
â”‚   â”œâ”€â”€ acceptedAt
â”‚   â”œâ”€â”€ startedAt
â”‚   â””â”€â”€ completedAt

ratings/
â”œâ”€â”€ {ratingId}
â”‚   â”œâ”€â”€ rideId
â”‚   â”œâ”€â”€ fromUserId
â”‚   â”œâ”€â”€ toUserId
â”‚   â”œâ”€â”€ rating
â”‚   â”œâ”€â”€ comment
â”‚   â”œâ”€â”€ tags
â”‚   â””â”€â”€ ratedAt

transactions/
â”œâ”€â”€ {transactionId}
â”‚   â”œâ”€â”€ driverId
â”‚   â”œâ”€â”€ type (ride_earnings, bonus, referral, withdrawal, penalty, refund)
â”‚   â”œâ”€â”€ amount
â”‚   â”œâ”€â”€ description
â”‚   â”œâ”€â”€ timestamp
â”‚   â”œâ”€â”€ status
â”‚   â””â”€â”€ rideId
```

## Key Features Implementation ðŸ”§

### Real-time Location Tracking

```dart
// Automatic tracking and updates to Firestore
_positionSubscription = Geolocator.getPositionStream().listen((position) {
  _firestoreService.updateDriverLocation(driverId, lat, long);
});
```

### Ride Management

- Drivers see available rides in real-time
- One-tap ride acceptance
- Automatic fare calculation
- Trip timeline tracking

### Earnings Dashboard

- Daily earnings summary
- Transaction history
- Multiple revenue sources
- Withdrawal management

## API Integration Ready ðŸ”Œ

The app is designed to easily integrate with a web dispatch system:

1. **Bidirectional Communication**: Firebase Realtime updates
2. **Ride Dispatch**: Firestore listeners for new rides
3. **Payment Processing**: Transaction tracking ready
4. **Analytics**: Event logging infrastructure ready
5. **Push Notifications**: FCM tokens collection ready

## Customization Guide ðŸ“

### Change App Colors

Edit `driver_home_screen_pro.dart` - Update gradient colors:

```dart
gradient: LinearGradient(
  colors: [const Color(0xFF667EEA), const Color(0xFF764BA2)],
);
```

### Add New Features

1. Create model in `core/models/`
2. Add Firestore methods in `firestore_service.dart`
3. Create screen in `screens/`
4. Add navigation in bottom nav

### Firebase Rules (Firestore Security)

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /drivers/{driverId} {
      allow read: if request.auth.uid == driverId;
      allow write: if request.auth.uid == driverId;
    }
    match /rides/{rideId} {
      allow read: if true;
      allow write: if request.auth.uid == resource.data.driverId;
    }
  }
}
```

## Testing ðŸ§ª

### Test Firebase Connection

```dart
// In FirestoreService
final testDriver = await _instance.getDriver('testId');
print(testDriver);
```

### Test Location Service

```dart
// In any screen
final position = await LocationService.getCurrentPosition();
print('${position.latitude}, ${position.longitude}');
```

## Production Checklist âœ…

- [ ] Update app name and icon in pubspec.yaml
- [ ] Configure Firebase project ID
- [ ] Set up Firestore security rules
- [ ] Configure Android/iOS certificate signing
- [ ] Add Firebase Cloud Messaging for notifications
- [ ] Set up payment gateway integration
- [ ] Implement backend API endpoints
- [ ] Add comprehensive error handling
- [ ] Implement analytics tracking
- [ ] Set up crash reporting (Firebase Crashlytics)

## Connecting to Web Dispatch System ðŸŒ

The driver app is ready to connect with a web dispatch system:

1. **Real-time Sync**: Firestore acts as central database
2. **Ride Assignment**: Web system creates rides, drivers accept via app
3. **Location**: Web dashboard shows live driver locations
4. **Earnings**: Automatic calculation and tracking
5. **Support**: Two-way communication system ready

## Support & Documentation ðŸ“š

- [Flutter Documentation](https://flutter.dev)
- [Firebase Documentation](https://firebase.google.com/docs)
- [Google Maps API](https://developers.google.com/maps)

## License ðŸ“„

This project is licensed under the MIT License - see LICENSE file for details.

## Contributing ðŸ¤

Contributions are welcome! Please submit pull requests or open issues for bugs and suggestions.

---

**Built for Professional Ride-Sharing Platforms** ðŸš—âœ¨

