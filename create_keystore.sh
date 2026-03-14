#!/bin/bash

# Script tạo keystore cho ShieldNet App
# Chạy: bash create_keystore.sh

echo "🔐 Tạo Release Keystore cho ShieldNet App"
echo "=========================================="
echo ""

# Kiểm tra keytool có sẵn không
if ! command -v keytool &> /dev/null; then
    echo "❌ keytool không tìm thấy. Cài đặt JDK trước."
    exit 1
fi

# Đường dẫn keystore
KEYSTORE_PATH="$HOME/shieldnet-release-key.jks"

# Kiểm tra keystore đã tồn tại chưa
if [ -f "$KEYSTORE_PATH" ]; then
    echo "⚠️  Keystore đã tồn tại tại: $KEYSTORE_PATH"
    read -p "Bạn có muốn tạo lại không? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "❌ Hủy bỏ."
        exit 0
    fi
    echo "🗑️  Xóa keystore cũ..."
    rm "$KEYSTORE_PATH"
fi

echo ""
echo "📝 Tạo keystore mới..."
echo "Lưu ý: Nhớ kỹ password bạn nhập!"
echo ""

# Tạo keystore
keytool -genkey -v \
    -keystore "$KEYSTORE_PATH" \
    -keyalg RSA \
    -keysize 2048 \
    -validity 10000 \
    -alias shieldnet

# Kiểm tra kết quả
if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Keystore đã được tạo thành công!"
    echo "📍 Vị trí: $KEYSTORE_PATH"
    echo ""
    echo "🔒 QUAN TRỌNG:"
    echo "   1. Backup file này ngay!"
    echo "   2. Ghi nhớ password (không thể khôi phục nếu quên)"
    echo "   3. KHÔNG commit vào Git"
    echo ""
    echo "📝 Bước tiếp theo:"
    echo "   1. Sửa file android/key.properties"
    echo "   2. Thay YOUR_ACTUAL_PASSWORD_HERE bằng password thực"
    echo "   3. Chạy: flutter build appbundle --release"
    echo ""
else
    echo ""
    echo "❌ Lỗi khi tạo keystore"
    exit 1
fi
