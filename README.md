# 🏥 HealthTrack AI — Flutter Health App

> **Smart health companion** dengan UI dark mode modern, tracking kesehatan, AI insights, dan Firebase integration.

---

## 📱 Preview Fitur

| Screen | Deskripsi |
|--------|-----------|
| 🏠 Dashboard | Ringkasan vitals harian (langkah, detak jantung, kalori, tidur) + streak |
| 📊 Tracking | Input + grafik berat badan, gula darah, tekanan darah |
| ⏰ Reminder | Pengingat obat & olahraga dengan notifikasi lokal |
| 🧠 AI Insight | Rekomendasi cerdas berdasarkan data kesehatan |
| 🔐 Auth | Login & Register via Firebase Authentication |

---

## 🗂️ Struktur Folder

```
lib/
├── main.dart                     # Entry point
├── app.dart                      # Root widget + routing
├── firebase_options.dart         # Firebase config (generate via CLI)
│
├── core/
│   ├── constants/
│   │   └── app_colors.dart       # Semua warna & gradient
│   ├── theme/
│   │   └── app_theme.dart        # Material 3 dark theme
│   └── utils/
│       └── health_insights.dart  # AI insight engine (mock)
│
├── models/
│   ├── user_model.dart           # User data model
│   ├── health_record.dart        # Health record model
│   └── reminder_model.dart       # Reminder model
│
├── services/
│   ├── auth_service.dart         # Firebase Auth
│   ├── firestore_service.dart    # Firestore CRUD
│   └── notification_service.dart # Local notifications
│
├── providers/
│   └── app_providers.dart        # Riverpod providers
│
├── screens/
│   ├── splash_screen.dart
│   ├── home_shell.dart           # Bottom nav wrapper
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── dashboard/
│   │   └── dashboard_screen.dart
│   ├── tracking/
│   │   └── tracking_screen.dart
│   ├── reminder/
│   │   └── reminder_screen.dart
│   └── insights/
│       └── insights_screen.dart
│
└── widgets/
    ├── custom_button.dart        # GradientButton, OutlineButton
    ├── stat_card.dart            # Dashboard stat cards
    └── section_card.dart        # Section containers + RecordTile
```

---

## 🚀 Setup & Cara Menjalankan

### 1. Prerequisites
```bash
flutter --version   # Minimal Flutter 3.16+
dart --version      # Minimal Dart 3.0+
```

### 2. Clone & Install Dependencies
```bash
# Clone atau ekstrak project ini
cd healthtrack

# Install semua package
flutter pub get
```

### 3. Setup Firebase

#### a) Buat Firebase Project
1. Buka [Firebase Console](https://console.firebase.google.com)
2. Klik **Add Project** → beri nama "HealthTrack"
3. Enable **Google Analytics** (opsional)

#### b) Aktifkan Firebase Services
Dari Firebase Console, aktifkan:
- **Authentication** → Email/Password
- **Firestore Database** → Start in test mode (sementara)

#### c) Setup dengan FlutterFire CLI
```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Login ke Firebase
firebase login

# Configure project (pilih project & platform)
flutterfire configure

# → Ini akan generate lib/firebase_options.dart secara otomatis ✅
```

#### d) Update main.dart untuk Firebase Options
Setelah generate, update `lib/main.dart`:
```dart
import 'firebase_options.dart';

// Di dalam main():
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

### 4. Android Setup

**android/app/build.gradle:**
```gradle
android {
    compileSdkVersion 34
    defaultConfig {
        minSdkVersion 21      // minimal API 21
        targetSdkVersion 34
    }
}
```

**android/app/src/main/AndroidManifest.xml** — tambahkan permissions:
```xml
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
<uses-permission android:name="android.permission.VIBRATE"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
```

### 5. iOS Setup

**ios/Runner/Info.plist** — tambahkan:
```xml
<key>NSUserNotificationUsageDescription</key>
<string>HealthTrack membutuhkan notifikasi untuk pengingat kesehatan.</string>
```

### 6. Jalankan App
```bash
# Android
flutter run

# iOS (perlu Mac + Xcode)
flutter run -d ios

# Release APK
flutter build apk --release

# Release iOS
flutter build ios --release
```

---

## 🎨 Design System

### Warna Utama
| Token | Hex | Penggunaan |
|-------|-----|-----------|
| `primary` | `#FFAF2D` | Orange accent, CTA, glow |
| `danger`  | `#FC5450` | Red accent, alerts |
| `success` | `#4ADE80` | Hijau, status normal |
| `info`    | `#60A5FA` | Biru, info card |
| `bgDark`  | `#0D0D0F` | Background utama |
| `bgCard`  | `#161618` | Card background |

### Typography
- **Font**: Sora (Google Fonts) — Modern & clean
- **Display**: 26–32px, Bold
- **Title**: 16–20px, SemiBold
- **Body**: 13–16px, Regular

---

## 📦 Package yang Digunakan

| Package | Versi | Kegunaan |
|---------|-------|----------|
| `firebase_core` | ^2.24 | Firebase core |
| `firebase_auth` | ^4.15 | Autentikasi |
| `cloud_firestore` | ^4.13 | Database |
| `flutter_riverpod` | ^2.4 | State management |
| `fl_chart` | ^0.66 | Grafik kesehatan |
| `flutter_local_notifications` | ^16.3 | Notifikasi lokal |
| `flutter_animate` | ^4.3 | Animasi |
| `google_fonts` | ^6.1 | Font Sora |
| `gap` | ^3.0 | Spacing helper |
| `uuid` | ^4.2 | ID generation |

---

## 🔐 Firestore Security Rules

Untuk production, set Firestore Rules:
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      
      match /health_records/{recordId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
      
      match /reminders/{reminderId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
    }
  }
}
```

---

## 🛠️ Fitur Roadmap

- [ ] Google Sign-In
- [ ] Export data ke PDF/Excel
- [ ] Wearable sync (Google Fit / Apple Health)
- [ ] OCR scan hasil lab
- [ ] Chat AI (OpenAI / Gemini integration)
- [ ] Widget home screen
- [ ] Multi-bahasa (i18n)
- [ ] Data backup & restore

---

## 🤝 Kontribusi

Pull request sangat diterima! Buka issue terlebih dahulu untuk mendiskusikan perubahan besar.

---

## 📄 License

MIT License — bebas digunakan untuk project personal maupun komersial.

---

> Made with ❤️ & Flutter — **HealthTrack AI**
