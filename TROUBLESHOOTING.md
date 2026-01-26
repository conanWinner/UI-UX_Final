# ShieldNet App - Troubleshooting Guide

## Language Switching Issues

### Problem: Language doesn't change immediately, requires app restart

**Symptoms:**
- User selects a different language in settings
- UI doesn't update immediately
- Language only changes after restarting the app

**Root Cause:**
The issue was caused by incorrect locale configuration in EasyLocalization. The system was looking for translation files with country codes (e.g., `en-US.json`) but the actual files used simple language codes (e.g., `en.json`).

**Solution Applied:**
1. **Fixed Locale Configuration**: Updated `LocalizationService` to use simple locales without country codes:
   ```dart
   // Before (incorrect):
   static const List<Locale> supportedLocales = [
     Locale('en', 'US'), // English
     Locale('vi', 'VN'), // Vietnamese
   ];

   // After (correct):
   static const List<Locale> supportedLocales = [
     Locale('en'), // English
     Locale('vi'), // Vietnamese
   ];
   ```

2. **Enhanced LanguageProvider**: Updated the language switching logic to:
   - Update EasyLocalization context first
   - Then update the provider's locale
   - Explicitly call `notifyListeners()` to trigger UI rebuild

3. **Fixed MaterialApp Configuration**: Changed from using `context.locale` to `languageProvider.currentLocale` to ensure proper reactivity:
   ```dart
   MaterialApp(
     locale: languageProvider.currentLocale, // Instead of context.locale
     // ... other properties
   )
   ```

**Testing:**
- Created comprehensive tests to verify language switching works immediately
- Added a demo screen for testing language switching functionality
- All tests pass and language switching now works without restart

**How to Test:**
1. Go to Settings → Advanced → "Language Switch Demo"
2. Try switching between English and Vietnamese
3. UI should update immediately without requiring app restart

**Performance Optimizations Added:**
- Translation caching with LRU eviction
- Performance monitoring for language switches
- Memory usage optimization
- Real-time health monitoring

**Files Modified:**
- `lib/core/services/localization_service.dart`
- `lib/core/providers/language_provider.dart`
- `lib/main.dart`
- Added comprehensive test coverage

---

## Vấn đề hiện tại: MainActivity không tồn tại

### Mô tả lỗi
```
Error: Activity class {com.example.shieldnet_app/com.example.shieldnet_app.MainActivity} does not exist.
```

### Nguyên nhân có thể
1. **MainActivity không được biên dịch vào APK** - Mặc dù Kotlin compilation thành công nhưng class không xuất hiện trong APK cuối cùng
2. **Vấn đề với AndroidManifest.xml** - Có thể có conflict trong cách khai báo MainActivity
3. **Vấn đề với Gradle build process** - Build thành công nhưng không đóng gói đúng các class

### Các bước đã thử

#### 1. Kiểm tra và sửa compilation errors
- ✅ Fixed compilation errors trong `bubble_settings_screen.dart`
- ✅ Removed unused imports
- ✅ Fixed deprecated `activeColor` → `activeThumbColor`
- ✅ Fixed `SecondaryButton` parameters

#### 2. Clean và rebuild project
```bash
flutter clean
cd android && ./gradlew clean
flutter pub get
flutter build apk --debug
```

#### 3. Kiểm tra AndroidManifest.xml
- ✅ Sửa `android:name="${applicationName}"` → `android:name="android.app.Application"`
- ✅ MainActivity được khai báo đúng với `android:name=".MainActivity"`

#### 4. Kiểm tra Kotlin compilation
- ✅ MainActivity.kt có trong danh sách file được compile
- ✅ Kotlin compilation thành công
- ❌ MainActivity không xuất hiện trong APK cuối cùng

### Các bước khắc phục tiếp theo

#### Option 1: Kiểm tra ProGuard/R8 obfuscation
```bash
# Kiểm tra xem MainActivity có bị obfuscate không
cd android
./gradlew assembleDebug --info | grep MainActivity
```

#### Option 2: Tạo MainActivity mới
1. Backup MainActivity.kt hiện tại
2. Tạo MainActivity đơn giản:
```kotlin
package com.example.shieldnet_app

import io.flutter.embedding.android.FlutterActivity

class MainActivity: FlutterActivity() {
}
```
3. Test xem có chạy được không
4. Dần dần thêm lại các functionality

#### Option 3: Kiểm tra build.gradle.kts
Có thể có vấn đề với:
- `minifyEnabled` settings
- `proguardFiles` configuration
- Kotlin compiler settings

#### Option 4: Kiểm tra package structure
```bash
# Verify package structure
find android/app/src/main/kotlin -name "*.kt" | head -10
```

#### Option 5: Debug APK content
```bash
# Extract và kiểm tra APK content
unzip -l build/app/outputs/flutter-apk/app-debug.apk | grep -i main
aapt dump badging build/app/outputs/flutter-apk/app-debug.apk | grep activity
```

### Thông tin debug hữu ích

#### Build environment
- Flutter SDK: Latest stable
- Android SDK: API 36
- Gradle: 8.12
- Kotlin: Latest
- Device: RMX2001 (ColorOS/Android)

#### Files liên quan
- `android/app/src/main/kotlin/com/example/shieldnet_app/MainActivity.kt`
- `android/app/src/main/AndroidManifest.xml`
- `android/app/build.gradle.kts`

#### Logs quan trọng
- Kotlin compilation: ✅ SUCCESS
- APK generation: ✅ SUCCESS  
- APK installation: ✅ SUCCESS
- MainActivity loading: ❌ FAIL

### Ghi chú
- Vấn đề này có thể liên quan đến ColorOS customizations
- Có thể cần test trên emulator hoặc device khác
- Build process hoàn thành nhưng runtime không tìm thấy MainActivity

### Next steps
1. Test trên Android emulator
2. Tạo minimal MainActivity để isolate vấn đề
3. Kiểm tra ProGuard/R8 rules
4. So sánh với Flutter project template mới