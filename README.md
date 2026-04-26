# 🍽️ Khapa.com – Digital Food Discovery & Hotel Menu Management System

A full-featured Flutter + Firebase mobile application for discovering food and managing restaurant menus.

---

## 📱 App Overview

| Role | Features |
|------|----------|
| **Customer** | Discover food, search items, view hotel menus, write reviews |
| **Restaurant Owner** | Manage hotel profile, categories, food items, view analytics |

---

## 🏗️ Project Structure

```
lib/
├── main.dart                        # App entry point
├── firebase_config/
│   └── firebase_options.dart        # ⚠️ Replace with your config
├── models/
│   ├── user_model.dart
│   ├── hotel_model.dart
│   ├── category_model.dart          # Contains FoodItemModel too
│   ├── food_item_model.dart         # Re-export convenience file
│   └── review_model.dart
├── services/
│   ├── auth_service.dart
│   ├── hotel_service.dart
│   ├── food_service.dart
│   └── review_service.dart
├── providers/
│   ├── auth_provider.dart
│   ├── hotel_provider.dart
│   ├── food_provider.dart
│   └── review_provider.dart
├── screens/
│   ├── splash_screen.dart
│   ├── auth/
│   │   ├── login_screen.dart
│   │   ├── signup_screen.dart
│   │   └── role_selection_screen.dart
│   ├── customer/
│   │   ├── customer_home_screen.dart
│   │   ├── home_tab.dart
│   │   ├── search_screen.dart
│   │   ├── hotel_details_screen.dart
│   │   ├── food_details_screen.dart
│   │   ├── review_screen.dart
│   │   ├── favorites_screen.dart
│   │   └── profile_screen.dart
│   └── hotel_owner/
│       ├── hotel_dashboard_screen.dart
│       ├── hotel_setup_screen.dart
│       ├── hotel_analytics_screen.dart
│       ├── manage_menu_screen.dart
│       ├── manage_categories_screen.dart
│       └── add_food_item_screen.dart
├── widgets/
│   ├── custom_text_field.dart
│   ├── loading_button.dart
│   ├── food_card.dart
│   ├── hotel_card.dart
│   └── review_tile.dart
└── utils/
    ├── app_theme.dart
    └── app_constants.dart
```

---

## 🚀 Setup Guide

### Step 1 — Prerequisites

Make sure you have:
- Flutter SDK ≥ 3.0.0 installed → https://flutter.dev/docs/get-started/install
- Dart SDK ≥ 3.0.0
- Android Studio or VS Code with Flutter plugin
- A Firebase account → https://console.firebase.google.com

---

### Step 2 — Clone / Unzip the Project

```bash
cd app
flutter pub get
```

---

### Step 3 — Create a Firebase Project

1. Go to https://console.firebase.google.com
2. Click **Add Project** → name it `khapa-com` (or any name)
3. Disable Google Analytics (optional) → **Create Project**

---

### Step 4 — Enable Firebase Services

In the Firebase Console sidebar, enable each service:

#### 4a. Authentication
- Sidebar → **Authentication** → Get Started
- Enable **Email/Password** provider

#### 4b. Cloud Firestore
- Sidebar → **Firestore Database** → Create database
- Choose **Start in test mode** (we'll add rules later)
- Select a region closest to your users (e.g., `asia-south1` for Pakistan)

#### 4c. Firebase Storage
- Sidebar → **Storage** → Get started
- Start in **test mode** first

---

### Step 5 — Connect Flutter to Firebase (FlutterFire CLI)

This is the easiest way — it auto-generates `firebase_options.dart` for you.

```bash
# Install FlutterFire CLI globally
dart pub global activate flutterfire_cli

# From your project root, run:
flutterfire configure --project=YOUR_FIREBASE_PROJECT_ID
```

Select the platforms you want (Android, iOS, or both).
This will **overwrite** `lib/firebase_config/firebase_options.dart` with your real credentials.

> **Alternative (manual):** Go to Firebase Console → Project Settings → Your apps →
> Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS),
> place them in the correct folders, then manually fill in `firebase_options.dart`.

---

### Step 6 — Android Configuration

Edit `android/app/build.gradle`:
```gradle
android {
    defaultConfig {
        applicationId "com.khapa.app"   // Change to your package name
        minSdk 21
        targetSdk 34
    }
}
```

Ensure `android/build.gradle` has:
```gradle
buildscript {
    dependencies {
        classpath 'com.google.gms:google-services:4.4.0'
    }
}
```

And `android/app/build.gradle` ends with:
```gradle
apply plugin: 'com.google.gms.google-services'
```

---

### Step 7 — iOS Configuration (if targeting iOS)

In `ios/Runner/Info.plist`, add:
```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>Khapa needs access to your photos to upload food and restaurant images.</string>
<key>NSCameraUsageDescription</key>
<string>Khapa needs camera access to take photos for your menu.</string>
```

---

### Step 8 — Apply Firestore Security Rules

In Firebase Console → Firestore → **Rules** tab, paste the contents of `firestore.rules`.

---

### Step 9 — Apply Storage Security Rules

In Firebase Console → Storage → **Rules** tab, paste the contents of `storage.rules`.

---

### Step 10 — Create Required Firestore Indexes

Firestore requires composite indexes for multi-field queries. Go to Firebase Console →
Firestore → **Indexes** → Add the following:

| Collection   | Fields                                  | Query Scope |
|--------------|-----------------------------------------|-------------|
| food_items   | nameLower (Asc), __name__ (Asc)         | Collection  |
| food_items   | hotelId (Asc), isAvailable (Asc)        | Collection  |
| food_items   | hotelId (Asc), categoryId (Asc)         | Collection  |
| hotels       | rating (Desc), __name__ (Desc)          | Collection  |
| reviews      | hotelId (Asc), createdAt (Desc)         | Collection  |
| categories   | hotelId (Asc), categoryName (Asc)       | Collection  |

> **Tip:** When you run the app and hit a missing-index error, Firestore prints a
> direct link in the logs — just click it to auto-create the index.

---

### Step 11 — Run the App

```bash
# Check connected devices
flutter devices

# Run on Android emulator or physical device
flutter run

# Build release APK
flutter build apk --release

# Build App Bundle for Play Store
flutter build appbundle --release
```

---

## 🗄️ Firestore Database Schema

### `users` collection
```
{
  name: string,
  email: string,
  role: "customer" | "hotel",
  profileImage: string | null,
  createdAt: timestamp
}
```

### `hotels` collection
```
{
  ownerId: string,        // Firebase Auth UID
  hotelName: string,
  description: string,
  location: string,
  imageUrl: string | null,
  phone: string | null,
  rating: number,         // auto-calculated from reviews
  reviewCount: number,
  isOpen: boolean,
  createdAt: timestamp
}
```

### `categories` collection
```
{
  hotelId: string,
  categoryName: string,
  itemCount: number
}
```

### `food_items` collection
```
{
  hotelId: string,
  categoryId: string,
  name: string,
  nameLower: string,      // lowercase copy for search
  description: string,
  price: number,
  imageUrl: string | null,
  rating: number,
  reviewCount: number,
  isAvailable: boolean,
  hotelName: string,      // denormalized for search results
  createdAt: timestamp
}
```

### `reviews` collection
```
{
  hotelId: string,
  userId: string,
  userName: string,
  userImage: string | null,
  rating: number,         // 1.0 – 5.0
  comment: string,
  createdAt: timestamp
}
```

---

## 🎨 Design System

| Token | Value |
|-------|-------|
| Primary Orange | `#FF6B35` |
| Deep Orange | `#E85D25` |
| Accent Yellow | `#FFB830` |
| Dark Brown | `#2D1B0E` |
| Warm Cream (bg) | `#FFF8F0` |
| Display Font | Playfair Display |
| Body Font | Nunito |

---

## ✨ Feature Checklist

### Auth
- [x] Login with email/password
- [x] Signup with role selection
- [x] Session persistence
- [x] Logout

### Customer
- [x] Home screen (featured foods, popular restaurants, categories)
- [x] Global food search with prefix matching
- [x] Filter & sort (price, rating)
- [x] Hotel details with tabbed menu + reviews
- [x] Food details screen
- [x] Write reviews + star rating
- [x] Favorites (UI ready, persistence hookable)
- [x] Profile screen

### Restaurant Owner
- [x] Dashboard with stats
- [x] Create/Edit restaurant profile
- [x] Manage food categories (CRUD)
- [x] Manage menu items (CRUD + availability toggle)
- [x] Analytics (rating, item counts, price range)

---

## 🔮 Extending the App

### Add Google Maps
1. Get a Maps API key from Google Cloud Console
2. Add `google_maps_flutter: ^2.5.3` to `pubspec.yaml`
3. Add key to `android/app/src/main/AndroidManifest.xml`
4. Create a `MapScreen` using `GoogleMap` widget

### Add Full-Text Search
Firestore has limited text search. For production, integrate:
- **Algolia** (`algoliasearch` package)
- **Typesense** (self-hosted alternative)
- **Meilisearch**

### Add Push Notifications
1. Enable Firebase Cloud Messaging in console
2. Add `firebase_messaging: ^14.x` to `pubspec.yaml`
3. Request permission and handle token

### Add Order/Booking System
Extend with an `orders` Firestore collection and a checkout flow.

---

## 📦 Dependencies Summary

```yaml
firebase_core: ^2.24.2        # Firebase initialization
firebase_auth: ^4.16.0        # Authentication
cloud_firestore: ^4.14.0      # Database
firebase_storage: ^11.6.0     # Image uploads
provider: ^6.1.1              # State management
image_picker: ^1.0.7          # Gallery/camera picker
cached_network_image: ^3.3.1  # Cached image loading
google_fonts: ^6.1.0          # Playfair Display + Nunito
flutter_rating_bar: ^4.0.1    # Star rating widget
shimmer: ^3.0.0               # Loading skeletons
uuid: ^4.3.3                  # Unique ID generation
intl: ^0.19.0                 # Date formatting
shared_preferences: ^2.2.2    # Local storage
```

---

## 🐛 Common Issues

| Error | Fix |
|-------|-----|
| `[firebase_core/no-app]` | Call `Firebase.initializeApp()` in `main()` before `runApp()` |
| Missing index error | Click the URL in the error log to auto-create the Firestore index |
| Image upload fails | Check Storage rules and ensure `firebase_storage` is initialized |
| `PlatformException(sign_in_failed)` | Verify `google-services.json` is in `android/app/` |
| App crashes on iOS | Add photo library permissions to `Info.plist` |

---

## 📄 License

MIT License — free to use, modify, and distribute.

---

Built with ❤️ using Flutter & Firebase
"# flutter-project-Digitial-food-discovery-app-" 
"# flutter-project-Digitial-food-discovery-app-" 
