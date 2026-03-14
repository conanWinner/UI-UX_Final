# 🔐 Hướng dẫn ký Release cho Google Play Store

## ⚠️ Vấn đề
Google Play Store từ chối bundle vì đang ký bằng debug keystore.

## ✅ Giải pháp: Tạo Release Keystore

### Bước 1: Tạo Keystore File

Chạy lệnh sau trong terminal:

```bash
keytool -genkey -v -keystore ~/shieldnet-release-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias shieldnet
```

**Lưu ý quan trọng:**
- Nhập password mạnh và **GHI NHỚ KỸ** (không thể khôi phục nếu quên!)
- Validity 10000 = ~27 năm
- File sẽ được tạo tại: `/home/conanwinner/shieldnet-release-key.jks`

**Thông tin cần nhập:**
```
Enter keystore password: [Nhập password]
Re-enter new password: [Nhập lại password]
What is your first and last name? [Tên của bạn]
What is the name of your organizational unit? [Tên team/phòng ban]
What is the name of your organization? [Tên công ty]
What is the name of your City or Locality? [Thành phố]
What is the name of your State or Province? [Tỉnh/Bang]
What is the two-letter country code for this unit? [VN]
Is CN=..., OU=..., O=..., L=..., ST=..., C=... correct? [yes]

Enter key password for <shieldnet>: [Enter để dùng password giống keystore]
```

### Bước 2: Cập nhật file key.properties

File `android/key.properties` đã được tạo. Cập nhật với thông tin thực:

```properties
storePassword=YOUR_ACTUAL_PASSWORD_HERE
keyPassword=YOUR_ACTUAL_PASSWORD_HERE
keyAlias=shieldnet
storeFile=/home/conanwinner/shieldnet-release-key.jks
```

**Thay thế:**
- `YOUR_ACTUAL_PASSWORD_HERE` → Password bạn vừa tạo ở bước 1

### Bước 3: Build lại Bundle

```bash
# Clean project
flutter clean

# Get dependencies
flutter pub get

# Build release bundle (đã tự động ký)
flutter build appbundle --release
```

### Bước 4: Kiểm tra Bundle đã ký đúng

```bash
# Kiểm tra signature
jarsigner -verify -verbose -certs build/app/outputs/bundle/release/app-release.aab
```

Kết quả phải có:
```
jar verified.
```

### Bước 5: Upload lên Google Play

File bundle đã ký: `build/app/outputs/bundle/release/app-release.aab`

## 🔒 Bảo mật Keystore

### ✅ Đã làm:
- ✅ File `key.properties` đã được thêm vào `.gitignore`
- ✅ File `*.jks` đã được thêm vào `.gitignore`

### ⚠️ CẦN LÀM:

1. **Backup keystore file:**
```bash
# Copy sang USB hoặc cloud storage
cp ~/shieldnet-release-key.jks /path/to/backup/
```

2. **Lưu thông tin keystore:**
```
File: shieldnet-release-key.jks
Alias: shieldnet
Password: [GHI VÀO SỔ TAY AN TOÀN]
Location: /home/conanwinner/shieldnet-release-key.jks
Created: [Ngày tạo]
```

3. **KHÔNG BAO GIỜ:**
   - ❌ Commit keystore vào Git
   - ❌ Share keystore qua email/chat
   - ❌ Upload keystore lên cloud public
   - ❌ Quên password (không thể khôi phục!)

## 🚨 Nếu mất Keystore

**Hậu quả:**
- Không thể update app trên Google Play
- Phải tạo app mới với package name khác
- Mất tất cả user hiện tại

**Giải pháp:**
- Backup ngay sau khi tạo
- Lưu ở nhiều nơi an toàn
- Ghi nhớ password

## 📝 Checklist

- [ ] Đã tạo keystore file
- [ ] Đã cập nhật `android/key.properties` với password thực
- [ ] Đã backup keystore file
- [ ] Đã ghi nhớ password
- [ ] Đã build bundle mới: `flutter build appbundle --release`
- [ ] Đã verify signature: `jarsigner -verify`
- [ ] Bundle mới đã upload lên Google Play

## 🎯 Lệnh nhanh

```bash
# 1. Tạo keystore
keytool -genkey -v -keystore ~/shieldnet-release-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias shieldnet

# 2. Sửa android/key.properties (thay YOUR_PASSWORD)

# 3. Build
flutter clean && flutter pub get && flutter build appbundle --release

# 4. Verify
jarsigner -verify -verbose -certs build/app/outputs/bundle/release/app-release.aab

# 5. Upload build/app/outputs/bundle/release/app-release.aab
```

## 🔗 Tài liệu tham khảo

- [Flutter: Build and release an Android app](https://docs.flutter.dev/deployment/android)
- [Android: Sign your app](https://developer.android.com/studio/publish/app-signing)

---
**Lưu ý:** File này chứa thông tin nhạy cảm. Không commit vào Git!
