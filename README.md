# 🛡️ ShieldNet APP

**AI-powered protection against online scams and fraud**

ShieldNet là ứng dụng di động thông minh sử dụng AI để bảo vệ người dùng khỏi các hình thức lừa đảo trực tuyến. Ứng dụng cung cấp khả năng phát hiện và phân tích thời gian thực các nội dung, liên kết và tin nhắn đáng ngờ.

## ✨ Tính năng chính

### 🔍 **Quét tài liệu**
- Trích xuất và phân tích văn bản từ hình ảnh, tài liệu
- Nhận diện các mẫu lừa đảo phổ biến

### 🔗 **Kiểm tra liên kết**
- Xác minh URL đáng ngờ trước khi truy cập
- Cảnh báo về các trang web độc hại

### 💬 **Quét tin nhắn**
- Phát hiện các mẫu lừa đảo trong tin nhắn
- Phân tích nội dung đa ngôn ngữ (Tiếng Việt/English)

### 🫧 **Bubble Protection**
- Nút nổi truy cập nhanh để quét tức thì
- Hoạt động trên mọi ứng dụng khác

### 📱 **Bảo vệ ứng dụng**
- Giám sát các ứng dụng được bảo vệ
- Phát hiện popup lừa đảo

### 🔒 **Bảo mật tuyệt đối**
- Xử lý hoàn toàn trên thiết bị
- Không gửi dữ liệu lên server

## 🚀 Cài đặt và chạy

### Yêu cầu hệ thống
- Flutter SDK ≥ 3.9.2
- Dart SDK ≥ 3.0.0
- Android Studio / VS Code
- Android SDK (cho Android)
- Xcode (cho iOS)

### Cài đặt
```bash
# Clone repository
git clone https://github.com/conanWinner/ShieldNet_APP.git
cd ShieldNet_APP

# Cài đặt dependencies
flutter pub get

# Chạy ứng dụng
flutter run
```

### Build cho production
```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS
flutter build ios --release
```

## 🏗️ Kiến trúc dự án

```
lib/
├── app/                    # Cấu hình ứng dụng
│   ├── theme/             # Theme và màu sắc
│   ├── router/            # Điều hướng
│   └── localization/      # Đa ngôn ngữ
├── core/                  # Core services và utilities
│   ├── services/          # Bubble service, network
│   └── utils/             # Helper functions
└── features/              # Các tính năng chính
    ├── home/              # Màn hình chính
    ├── link_scanner/      # Quét liên kết
    ├── bubble_protection/ # Bubble floating
    ├── app_protection/    # Bảo vệ ứng dụng
    └── onboarding/        # Giới thiệu ứng dụng
```

## 🛠️ Công nghệ sử dụng

- **Framework**: Flutter 3.9.2
- **Language**: Dart
- **State Management**: Provider pattern
- **Local Storage**: SharedPreferences
- **ML/AI**: Google ML Kit (Text Recognition)
- **Networking**: Dio HTTP client
- **Localization**: Easy Localization
- **Permissions**: Permission Handler

## 📱 Hỗ trợ nền tảng

- ✅ Android (API 21+)
- ✅ iOS (iOS 12+)
- 🔄 Web (đang phát triển)

## 🤝 Đóng góp

1. Fork repository
2. Tạo feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to branch (`git push origin feature/AmazingFeature`)
5. Tạo Pull Request

## 📄 License

Distributed under the MIT License. See `LICENSE` for more information.

## 📞 Liên hệ

- **Developer**: conanWinner
- **Repository**: [https://github.com/conanWinner/ShieldNet_APP](https://github.com/conanWinner/ShieldNet_APP)

---

**⚡ Bảo vệ bản thân khỏi lừa đảo trực tuyến với ShieldNet!**