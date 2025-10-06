# 🤖 Android Support Guide

## ✅ Android Platform Fully Configured

Your app is now fully configured for Android with all necessary permissions and settings!

## 📋 What Was Added

### 1. **Android Platform Files Created**
- ✅ AndroidManifest.xml (all variants: main, debug, profile)
- ✅ build.gradle.kts configuration files
- ✅ MainActivity.kt
- ✅ App resources (icons, launch backgrounds)
- ✅ Gradle wrapper and settings

### 2. **Required Permissions Added**

The following permissions were added to `android/app/src/main/AndroidManifest.xml`:

```xml
<!-- Internet access for Google Speech API -->
<uses-permission android:name="android.permission.INTERNET" />

<!-- Microphone access for voice recording -->
<uses-permission android:name="android.permission.RECORD_AUDIO" />

<!-- Audio settings modification -->
<uses-permission android:name="android.permission.MODIFY_AUDIO_SETTINGS" />

<!-- Storage permissions for audio processing -->
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
```

### 3. **App Configuration**
- **App Name**: Changed from "googlespeech" to "Voice Recognition"
- **Package Name**: `com.example.googlespeech`
- **Minimum SDK**: Configured via Flutter (typically Android 5.0+)
- **Target SDK**: Latest via Flutter configuration

## 🚀 How to Run on Android

### Prerequisites:
1. **Android Studio** installed with Android SDK
2. **Android Emulator** or physical Android device
3. **USB Debugging** enabled (for physical device)

### Running the App:

#### Option 1: Using Flutter Command
```bash
cd /Users/van/Downloads/googlespeech
flutter run
```

#### Option 2: Using VS Code
1. Connect your Android device or start an emulator
2. Press `F5` or click "Run > Start Debugging"
3. Select your Android device from the device picker

#### Option 3: Building APK
```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release

# The APK will be at: build/app/outputs/flutter-apk/app-release.apk
```

## 🔐 Runtime Permissions

### Android 6.0+ (API 23+) Permission Handling

The app uses the `permission_handler` package which automatically handles runtime permissions. When you first try to record:

1. **Microphone Permission Dialog** will appear
2. User must **Allow** permission
3. App will then start recording

### Permission Flow:
```
User taps microphone button
    ↓
App checks RECORD_AUDIO permission
    ↓
If not granted → Shows system dialog
    ↓
User allows → Recording starts
    ↓
If denied → Shows error message
```

## 📱 Testing on Android

### Test Checklist:

- [ ] **Install App** - APK installs successfully
- [ ] **Launch App** - Opens without crashes
- [ ] **UI Display** - Gradient backgrounds, animations work
- [ ] **Language Selector** - Can select different languages
- [ ] **Permission Request** - Microphone permission dialog appears
- [ ] **Recording** - Can record audio (mic button pulses)
- [ ] **Transcription** - Speech appears as text
- [ ] **Multiple Languages** - Test English, 普通话, 廣東話
- [ ] **Theme** - Works in both light and dark mode

### Common Issues & Solutions:

#### Issue: Permission Denied
**Solution**: Go to Settings > Apps > Voice Recognition > Permissions > Enable Microphone

#### Issue: No Internet Connection Error
**Solution**: Ensure device has internet connectivity (WiFi or mobile data)

#### Issue: Service Account Error
**Solution**: Verify `assets/service_account.json` is properly configured

#### Issue: Audio Not Recording
**Solution**: 
- Check microphone hardware
- Close other apps using microphone
- Restart the app

## 🔧 Advanced Configuration

### Customizing Package Name:

Edit `android/app/build.gradle.kts`:
```kotlin
android {
    namespace = "com.cybertec.voicerecognition" // Your package name
    defaultConfig {
        applicationId = "com.cybertec.voicerecognition"
        // ...
    }
}
```

### Customizing App Name:

Edit `android/app/src/main/AndroidManifest.xml`:
```xml
<application
    android:label="Your App Name"
    ...
```

### Setting Minimum SDK Version:

If you need to set a specific minimum SDK, edit `android/app/build.gradle.kts`:
```kotlin
defaultConfig {
    minSdk = 23  // Android 6.0 or higher
    targetSdk = 34
    // ...
}
```

### Adding App Icon:

Replace files in:
- `android/app/src/main/res/mipmap-*/ic_launcher.png`

Or use Flutter launcher_icons package.

## 🎯 Production Release

### For Release APK:

1. **Generate Signing Key**:
```bash
keytool -genkey -v -keystore ~/key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias key
```

2. **Create key.properties**:
```properties
storePassword=<password>
keyPassword=<password>
keyAlias=key
storeFile=<path-to-key.jks>
```

3. **Update build.gradle.kts** with signing config

4. **Build Release APK**:
```bash
flutter build apk --release
```

### For Google Play Store:

```bash
flutter build appbundle --release
```

The `.aab` file will be at: `build/app/outputs/bundle/release/app-release.aab`

## 📊 SDK Requirements

### Recommended:
- **Minimum SDK**: 23 (Android 6.0)
- **Target SDK**: 34 (Android 14)
- **Compile SDK**: 34

### Dependencies:
All Flutter plugins automatically handle their Android requirements:
- `record: ^6.0.0` - Audio recording
- `permission_handler: ^11.1.0` - Runtime permissions
- `google_speech: ^5.3.0` - Speech recognition

## 🔍 Debugging on Android

### View Logs:
```bash
flutter logs
```

Or use Android Studio Logcat.

### Common Log Filters:
- `flutter` - Flutter framework logs
- `AudioRecorder` - Recording logs
- `GoogleSpeech` - API logs

## ✅ Verification Commands

```bash
# Check connected devices
flutter devices

# Doctor check
flutter doctor

# Run with verbose logging
flutter run -v

# Clean and rebuild
flutter clean
flutter pub get
flutter build apk
```

## 🎉 Ready to Go!

Your Android app is now fully configured with:
- ✅ All required permissions
- ✅ Proper manifest configuration
- ✅ Multi-language support (English, 普通话, 廣東話, 國語)
- ✅ Beautiful Material 3 UI
- ✅ Runtime permission handling
- ✅ Google Cloud Speech-to-Text integration

Simply run `flutter run` with an Android device connected and enjoy! 🚀

---

**Made with ❤️ by CyberTec - Full Android Support**
