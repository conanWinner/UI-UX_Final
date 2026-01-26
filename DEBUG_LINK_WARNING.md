# 🔧 Debug Hướng dẫn - Cảnh báo Link Nguy hiểm

## Các bước kiểm tra khi cảnh báo không hiển thị:

### 1. **Kiểm tra cài đặt cơ bản**

#### A. Trong ShieldNet App:
1. **Mở ShieldNet** → Settings → Link Scanner
2. **Kiểm tra toggle "Cảnh báo Link Nguy hiểm"** → phải là ON (màu xanh)
3. **Click nút "Chạy Test"** → xem kết quả:
   - ✅ Service đang chạy: Có
   - ✅ Link nguy hiểm trong DB: > 0

#### B. Tạo dữ liệu demo:
1. **Vào "Lịch sử Link Nguy hiểm"** từ HomePage
2. **Click nút "+" (Add)** để tạo dữ liệu demo
3. **Kiểm tra** có 5 link nguy hiểm xuất hiện

### 2. **Kiểm tra quyền Accessibility**

#### A. Mở Android Settings:
1. **Settings** → **Accessibility** 
2. **Tìm "ShieldNet Link Interceptor"**
3. **Đảm bảo toggle là ON**

#### B. Nếu không tìm thấy service:
1. **Restart ShieldNet app**
2. **Thử toggle "Cảnh báo Link Nguy hiểm" OFF → ON**
3. **App sẽ tự động mở Accessibility Settings**

### 3. **Test với Logcat (Quan trọng!)**

#### A. Kết nối ADB và xem logs:
```bash
adb logcat | grep "LinkInterceptor"
```

#### B. Các logs cần thấy khi service hoạt động:
```
✅ LinkInterceptorService created
✅ LinkInterceptorService connected and configured
🔍 AccessibilityEvent: [số] from [package_name]
👆 VIEW_CLICKED detected in [package_name]
```

#### C. Khi click vào link, cần thấy:
```
👆 Processing view click in [package_name]
📝 Extracting URLs from clicked node...
🔗 Found [số] URLs in clicked view: [danh_sách_url]
🔍 Checking [số] URLs against dangerous links database...
📊 Database contains [số] dangerous links
```

### 4. **Test từng bước**

#### Bước 1: Test Service
1. **Mở ShieldNet** → Settings → "Chạy Test"
2. **Kết quả mong đợi**:
   - Service đang chạy: ✅ Có
   - Link nguy hiểm trong DB: 5 (hoặc > 0)

#### Bước 2: Test Click Detection
1. **Mở Messages app**
2. **Gõ bất kỳ text nào** và click
3. **Xem logcat** → phải thấy: `👆 VIEW_CLICKED detected in com.google.android.apps.messaging`

#### Bước 3: Test URL Detection
1. **Gõ URL demo**: `http://phishing-bank-site.tk`
2. **Click vào URL**
3. **Xem logcat** → phải thấy: `🔗 Found URL in text: http://phishing-bank-site.tk`

#### Bước 4: Test Database Match
1. **Sau khi click URL nguy hiểm**
2. **Xem logcat** → phải thấy: `🚨 DANGEROUS LINK DETECTED`
3. **Cảnh báo overlay xuất hiện**

### 5. **Các vấn đề thường gặp**

#### A. Service không chạy:
**Triệu chứng**: Test cho "Service đang chạy: ❌ Không"
**Giải pháp**:
1. Restart app
2. Kiểm tra Accessibility Settings
3. Thử disable/enable lại service

#### B. Không phát hiện click:
**Triệu chứng**: Không thấy log `VIEW_CLICKED detected`
**Giải pháp**:
1. Kiểm tra app có trong danh sách packageNames không
2. Thử với Chrome hoặc Messages (chắc chắn được hỗ trợ)

#### C. Không tìm thấy URL:
**Triệu chứng**: Thấy click nhưng "Found 0 URLs"
**Giải pháp**:
1. Đảm bảo URL có format đúng: `http://phishing-bank-site.tk`
2. Thử copy/paste thay vì gõ tay
3. Kiểm tra URL có trong text của node không

#### D. Không match database:
**Triệu chứng**: Tìm thấy URL nhưng "No dangerous links found"
**Giải pháp**:
1. Kiểm tra database có dữ liệu không (Test button)
2. Đảm bảo URL chính xác: `http://phishing-bank-site.tk`
3. Thử tạo lại dữ liệu demo

### 6. **Test URLs cụ thể**

Thử với các URL demo này:
- `http://phishing-bank-site.tk`
- `https://free-money-scam.ml`
- `http://insecure-shopping.com`
- `https://suspicious-download.ga`
- `http://fake-news-site.tk`

### 7. **Apps được test**

Thử với các app này (đã được cấu hình):
- **Messages** (com.google.android.apps.messaging)
- **Chrome** (com.android.chrome)
- **WhatsApp** (com.whatsapp)
- **Zalo** (com.zing.zalo)

### 8. **Logcat Commands hữu ích**

```bash
# Xem tất cả logs của ShieldNet
adb logcat | grep "ShieldNet\|LinkInterceptor\|DangerousLink"

# Xem chỉ logs quan trọng
adb logcat | grep "DANGEROUS LINK DETECTED\|VIEW_CLICKED\|Found.*URL"

# Clear logs và theo dõi real-time
adb logcat -c && adb logcat | grep "LinkInterceptor"
```

### 9. **Kết quả mong đợi**

Khi hoạt động đúng, sequence sẽ như sau:
1. **Click vào link nguy hiểm**
2. **Log**: `👆 VIEW_CLICKED detected`
3. **Log**: `🔗 Found URL in text: [url]`
4. **Log**: `🚨 DANGEROUS LINK DETECTED`
5. **Overlay cảnh báo xuất hiện** trong vòng 1-2 giây

---

## 🚨 Nếu vẫn không hoạt động:

1. **Gửi logs** từ logcat khi test
2. **Kiểm tra Android version** (cần Android 7.0+)
3. **Thử restart device** nếu cần
4. **Đảm bảo không có app khác** can thiệp Accessibility

Hệ thống này hoạt động tốt trên hầu hết các device Android hiện đại! 🛡️