# 🚨 Hướng dẫn Test Cảnh báo Link Nguy hiểm

## Cách test tính năng cảnh báo link nguy hiểm trong các app:

### 1. **Cài đặt và Cấu hình**

1. **Cài đặt app** và mở ShieldNet
2. **Vào Settings** → Link Scanner → Bật "Cảnh báo Link Nguy hiểm"
3. **Cấp quyền Accessibility**:
   - App sẽ mở Settings → Accessibility
   - Tìm "ShieldNet Link Interceptor" 
   - Bật service này

### 2. **Tạo dữ liệu demo**

1. **Vào "Lịch sử Link Nguy hiểm"** từ HomePage
2. **Click nút "+" (Add)** để tạo dữ liệu demo
3. **Kiểm tra** đã có 5 link nguy hiểm mẫu:
   - `http://phishing-bank-site.tk` (Nguy hiểm)
   - `https://free-money-scam.ml` (Nguy hiểm)  
   - `http://insecure-shopping.com` (Cảnh báo)
   - `https://suspicious-download.ga` (Nguy hiểm)
   - `http://fake-news-site.tk` (Cảnh báo)

### 3. **Test trong các app**

#### **A. Test trong Messages/SMS:**
1. Mở app **Messages** 
2. Tạo tin nhắn mới hoặc mở cuộc trò chuyện
3. **Gõ một trong các link demo**: `http://phishing-bank-site.tk`
4. **Click vào link** → Cảnh báo sẽ xuất hiện!

#### **B. Test trong Zalo:**
1. Mở **Zalo**
2. Gửi tin nhắn chứa link: `https://free-money-scam.ml`
3. **Click vào link** → Cảnh báo sẽ hiện!

#### **C. Test trong Chrome:**
1. Mở **Chrome**
2. Gõ vào address bar: `http://insecure-shopping.com`
3. **Click Go** hoặc **Enter** → Cảnh báo xuất hiện!

#### **D. Test trong WhatsApp/Telegram:**
1. Gửi tin nhắn chứa: `https://suspicious-download.ga`
2. **Click vào link** → Cảnh báo hiện ra!

### 4. **Cách hoạt động của Cảnh báo**

Khi click vào link nguy hiểm:

1. **Overlay cảnh báo** xuất hiện ngay lập tức
2. **Hiển thị thông tin**:
   - Tiêu đề cảnh báo (🚨 hoặc ⚠️)
   - URL được click
   - Lý do nguy hiểm
   - Khuyến nghị bảo mật

3. **2 lựa chọn**:
   - **"🛡️ Không truy cập"**: Đóng cảnh báo, không mở link
   - **"⚠️ Vẫn tiếp tục"**: Đóng cảnh báo và mở link trong browser

4. **Tự động ẩn** sau 8 giây nếu không tương tác

### 5. **Apps được hỗ trợ**

Tính năng hoạt động trong các app phổ biến:

**Nhắn tin & Social:**
- Messages, Zalo, WhatsApp, Telegram
- Facebook, Instagram, Twitter
- Discord, Slack, Teams

**Browser:**
- Chrome, Firefox, Opera, Samsung Browser
- Brave, Edge, UC Browser

**Email:**
- Gmail, Outlook, Yahoo Mail

**Shopping & Services:**
- Tiki, Shopee, Lazada, Sendo
- Grab, Be, Gojek
- Banking apps, VNPay, Momo

### 6. **Troubleshooting**

**Nếu cảnh báo không hiện:**

1. **Kiểm tra quyền Accessibility**:
   - Settings → Accessibility → ShieldNet Link Interceptor → ON

2. **Kiểm tra toggle trong app**:
   - ShieldNet → Settings → "Cảnh báo Link Nguy hiểm" → ON

3. **Test với link demo**:
   - Đảm bảo đã tạo dữ liệu demo
   - Thử với link chính xác: `http://phishing-bank-site.tk`

4. **Restart app** nếu cần thiết

### 7. **Lưu ý quan trọng**

- ⚠️ **Chỉ cảnh báo với link đã được quét và xác định nguy hiểm**
- 🔒 **Không thu thập dữ liệu cá nhân** - chỉ kiểm tra URL
- 🚀 **Hoạt động nhanh** - cảnh báo xuất hiện trong vòng 1 giây
- 🎯 **Không ảnh hưởng** đến các link an toàn
- 💾 **Tiết kiệm pin** - chỉ kích hoạt khi cần thiết

---

## 🎉 Kết quả mong đợi:

Khi test thành công, bạn sẽ thấy:
1. Cảnh báo xuất hiện ngay khi click link nguy hiểm
2. Giao diện đẹp, rõ ràng với thông tin chi tiết
3. Có thể chọn tiếp tục hoặc dừng lại
4. Hoạt động mượt mà trong tất cả các app được hỗ trợ

Đây là tính năng bảo vệ thời gian thực rất hữu ích để ngăn chặn lừa đảo online! 🛡️