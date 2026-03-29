# Kế hoạch Triển khai: ocr-screen-scan

## Tổng quan

Triển khai theo thứ tự từ dưới lên: các pure functions (TextCleaner, OcrProcessor) trước, sau đó tích hợp MediaProjection, rồi Flutter UI, cuối cùng xóa Accessibility Service. Mỗi bước đều có thể test độc lập trước khi tích hợp.

## Tasks

- [x] 1. Tạo TextCleaner.kt — pure function làm sạch text OCR
  - Tạo file `android/app/src/main/kotlin/com/vku/shieldnet/TextCleaner.kt`
  - Implement `clean(rawText: String): CleanResult` với data class `CleanResult(cleanedText, extractedUrls)`
  - Logic: extract URLs trước (regex `https?://[^\s]+|www\.[^\s]+`), sau đó strip ký tự không phải ASCII/Latin Extended, normalize whitespace, trim
  - Trả về `CleanResult("", emptyList())` nếu cleanedText sau xử lý < 3 ký tự
  - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5_

  - [ ]* 1.1 Viết unit tests cho TextCleaner
    - Test với text thuần tiếng Việt, text có URL, text có ký tự đặc biệt, text rỗng, text < 3 ký tự
    - _Requirements: 4.1, 4.2, 4.3, 4.5_

  - [ ]* 1.2 Viết property test cho TextCleaner — URL preservation
    - **Property 2: TextCleaner không làm mất URL**
    - **Validates: Requirements 4.3, 4.4**

  - [ ]* 1.3 Viết property test cho TextCleaner — whitespace normalization
    - **Property 3: TextCleaner normalize whitespace đúng**
    - **Validates: Requirements 4.2**

  - [ ]* 1.4 Viết property test cho TextCleaner — short text empty
    - **Property 4: TextCleaner trả về rỗng khi text quá ngắn**
    - **Validates: Requirements 4.5**

- [x] 2. Tạo OcrProcessor.kt — crop bitmap và chạy ML Kit OCR
  - Tạo file `android/app/src/main/kotlin/com/vku/shieldnet/OcrProcessor.kt`
  - Implement `cropBitmap(bitmap: Bitmap, cropRect: Rect): Bitmap` — clamp cropRect về bounds bitmap trước khi crop
  - Implement `process(bitmap: Bitmap, cropRect: Rect): OcrResult` — gọi `cropBitmap` rồi chạy `TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)`
  - `process` là blocking call, gọi từ background thread
  - _Requirements: 3.1, 3.2, 3.4_

  - [ ]* 2.1 Viết unit tests cho OcrProcessor.cropBitmap
    - Test crop đúng kích thước, test CropRect ở biên, test CropRect vượt bounds (clamp)
    - _Requirements: 3.1_

  - [ ]* 2.2 Viết property test cho OcrProcessor — bitmap crop dimensions
    - **Property 7: Bitmap crop đúng kích thước theo tọa độ**
    - **Validates: Requirements 3.1**

- [ ] 3. Tạo ScreenCaptureManager.kt — quản lý MediaProjection
  - Tạo file `android/app/src/main/kotlin/com/vku/shieldnet/ScreenCaptureManager.kt`
  - Implement `captureScreen(resultCode: Int, data: Intent): Bitmap?` — tạo `MediaProjection`, dùng `ImageReader` để chụp 1 frame, trả về `Bitmap`
  - Implement `bitmapToBytes(bitmap: Bitmap, quality: Int = 85): ByteArray` — compress JPEG
  - Implement `release()` — giải phóng `MediaProjection` và `ImageReader`
  - _Requirements: 1.4, 1.5_

- [ ] 4. Cập nhật MainActivity.kt — thêm xử lý MediaProjection và OCR
  - Thêm `private var screenCaptureManager: ScreenCaptureManager` và `private var ocrProcessor: OcrProcessor`
  - Thêm `private var currentBitmap: Bitmap?` và `private var pendingOcrResult: MethodChannel.Result?`
  - Thêm handler `"startOcrScan"` trong `bubbleMethodChannel`: gọi `MediaProjectionManager.createScreenCaptureIntent()` và `startActivityForResult`
  - Thêm handler `"performOcr"` trong `bubbleMethodChannel`: nhận cropRect, chạy `ocrProcessor.process()` + `TextCleaner.clean()` trên background thread, trả kết quả
  - Override `onActivityResult` để xử lý `REQ_MEDIA_PROJECTION`: chụp màn hình, trả `imageBytes` về Flutter
  - Thêm broadcast receiver cho `START_OCR_SCAN` từ `FloatingBubbleService` để invoke Flutter method `startOcrScan`
  - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5, 3.1, 4.1_

- [ ] 5. Tạo CropOverlayScreen.dart — Flutter UI chọn vùng crop
  - Tạo file `lib/features/bubble_protection/presentation/screens/crop_overlay_screen.dart`
  - Nhận `Uint8List imageBytes` qua constructor
  - Hiển thị ảnh full-screen với `Image.memory`
  - Implement `CropHandlePainter` (CustomPainter): vẽ overlay mờ bên ngoài khung, khung sáng, handle tròn ở 4 góc
  - Implement `GestureDetector` logic: detect kéo góc (trong vòng 40dp) vs kéo trong khung (move)
  - Khung mặc định: 80% diện tích trung tâm
  - Map tọa độ screen → image space trước khi gọi `performOcr`
  - Nút "Quét vùng này" gọi `BubbleService.performOcr()` rồi pop với kết quả
  - Nút "Hủy" pop màn hình và gửi broadcast `SCAN_CANCELLED`
  - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5, 2.6_

  - [ ]* 5.1 Viết unit tests cho crop logic (resize và move)
    - Test resize: góc đối diện không đổi
    - Test move: width/height không đổi
    - _Requirements: 2.2, 2.3_

  - [ ]* 5.2 Viết property test cho crop resize — góc đối diện bất biến
    - **Property 5: Crop resize giữ nguyên vị trí góc đối diện**
    - **Validates: Requirements 2.2**

  - [ ]* 5.3 Viết property test cho crop move — kích thước bất biến
    - **Property 6: Crop move giữ nguyên kích thước**
    - **Validates: Requirements 2.3**

- [ ] 6. Cập nhật BubbleService.dart — thêm OCR methods
  - Thêm `static Future<Map<String, dynamic>> startOcrScan()` gọi MethodChannel `startOcrScan`
  - Thêm `static Future<Map<String, dynamic>> performOcr({required int x, y, width, height})` gọi MethodChannel `performOcr`
  - Giữ nguyên tất cả methods hiện có
  - _Requirements: 1.1, 3.1_

- [ ] 7. Cập nhật FloatingBubbleService.kt — thay scan flow
  - Thay `performRealLinkScan()` bằng `performOcrScan()`
  - `performOcrScan()` gửi broadcast `START_OCR_SCAN` đến `MainActivity`
  - Xóa tham chiếu đến `LinkScanManager.scanContentAndLinks()` trong long press flow
  - Giữ nguyên: `isScanning` lock/unlock, timeout 20s, broadcast receivers `SHOW_SCAN_RESULT` và `SCAN_CANCELLED`
  - _Requirements: 1.1, 5.1, 5.5_

  - [ ]* 7.1 Viết property test cho bubble unlock invariant
    - **Property 1: Bubble luôn được mở khóa sau mọi kết quả scan**
    - **Validates: Requirements 1.3, 1.5, 2.5, 3.3, 3.4, 5.3, 5.4, 5.5**

- [ ] 8. Checkpoint — Kiểm tra luồng OCR end-to-end
  - Đảm bảo tất cả tests pass, ask the user if questions arise.

- [ ] 9. Xóa UnifiedAccessibilityService và các tham chiếu
  - Xóa file `android/app/src/main/kotlin/com/vku/shieldnet/UnifiedAccessibilityService.kt`
  - Xóa file `android/app/src/main/kotlin/com/vku/shieldnet/ScreenTextScanner.kt` (nếu chỉ dùng bởi Accessibility)
  - Xóa file `android/app/src/main/res/xml/unified_accessibility_config.xml`
  - Trong `AndroidManifest.xml`: xóa `<service android:name=".UnifiedAccessibilityService" ...>` và thêm `mediaProjection` vào `foregroundServiceType` của `FloatingBubbleService`
  - Trong `LinkScanManager.kt`: xóa tham chiếu đến `UnifiedAccessibilityService.getInstance()`
  - _Requirements: 6.1, 6.2, 6.3, 6.4, 6.5_

- [ ] 10. Xóa Accessibility khỏi Flutter và cập nhật Permission Screen
  - Trong `BubbleService.dart`: xóa `hasAccessibilityPermission()` và `requestAccessibilityPermission()`
  - Trong `MainActivity.kt`: xóa `isAccessibilityServiceEnabled()`, `isUnifiedAccessibilityServiceEnabled()`, `requestAccessibilityPermission()` và các case trong MethodChannel handler
  - Trong `BubbleSetupPermissionScreen.dart`: xóa Step 2 (Accessibility), đổi Step 3 (UsageStats) thành Step 2, thêm info card giải thích Screen Capture sẽ được hỏi khi nhấn giữ bubble lần đầu
  - Xóa `AccessibilityDisclosureDialog` nếu không còn dùng ở nơi nào khác
  - _Requirements: 7.1, 7.2, 7.3, 7.4_

- [ ] 11. Checkpoint cuối — Đảm bảo tất cả tests pass
  - Đảm bảo tất cả tests pass, ask the user if questions arise.

## Ghi chú

- Tasks đánh dấu `*` là optional, có thể bỏ qua để ra MVP nhanh hơn
- Mỗi property test tham chiếu đến property trong design.md
- Property tests dùng Kotest + kotest-property, 100 iterations/test
- Giữ nguyên `UsageStatsManager` và toàn bộ logic hiển thị/ẩn bubble
