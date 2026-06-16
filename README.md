# 🥛 Dairy Credit Management System
## Flutter Android App

---

## ✅ Features
- Borrower & Provider management
- Product catalog with pricing
- Transaction recording (sales & purchases)
- Payment tracking
- Inventory management with low-stock alerts
- WhatsApp message integration
- Reports & P&L summary
- Multi-language: English / हिंदी / मराठी
- Offline data persistence (SharedPreferences)

---

## 🛠️ Build Instructions

### Step 1 — Install Flutter
1. Go to https://flutter.dev/docs/get-started/install
2. Download Flutter SDK for Windows/Mac/Linux
3. Extract and add `flutter/bin` to your PATH
4. Run `flutter doctor` — fix any issues shown

### Step 2 — Install Android Studio
1. Download from https://developer.android.com/studio
2. During setup, install Android SDK (API level 33+)
3. Accept all SDK licenses: `flutter doctor --android-licenses`

### Step 3 — Get dependencies
```bash
cd dairy_credit_app
flutter pub get
```

### Step 4 — Build the APK
```bash
flutter build apk --release
```

### Step 5 — Get your APK
```
build/app/outputs/flutter-apk/app-release.apk
```
Transfer this file to your Android phone and install it.

---

## 📱 Install on Android Phone
1. Copy `app-release.apk` to your phone
2. Go to Settings → Security → Enable "Unknown Sources" (or "Install unknown apps")
3. Open the APK file and tap Install

---

## 🔧 Troubleshooting

**`flutter doctor` shows Android SDK missing:**
- Open Android Studio → SDK Manager → Install Android SDK

**Build fails with Gradle error:**
- Run: `flutter clean && flutter pub get && flutter build apk`

**WhatsApp not opening:**
- Ensure WhatsApp is installed on the device
- The app uses `wa.me` deep links

---

## 📦 Dependencies Used
| Package | Purpose |
|---------|---------|
| provider | State management |
| shared_preferences | Local data storage |
| intl | Date/number formatting |
| url_launcher | WhatsApp links |
| uuid | Unique IDs |
| google_fonts | Syne + DM Sans fonts |

---

Built with Flutter 3.x | Min Android SDK: 21 (Android 5.0+)
