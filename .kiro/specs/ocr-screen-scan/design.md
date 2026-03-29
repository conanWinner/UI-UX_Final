# Tài liệu Thiết kế: ocr-screen-scan

## Tổng quan

Feature này thay thế `UnifiedAccessibilityService` bằng MediaProjection API + ML Kit OCR. Thay vì đọc cây Accessibility View Hierarchy (bị các app ngân hàng phát hiện), hệ thống chụp màn hình pixel-level và dùng OCR để trích xuất text. Người dùng có thể chọn vùng crop trước khi OCR để tăng độ chính xác và giảm nhiễu.

Luồng mới khi nhấn giữ bubble:
```
Long press (3s) → Request MediaProjection → Chụp màn hình → Hiển thị Crop_Overlay
→ User chọn vùng → OCR (ML Kit) → Text_Cleaner → Gửi Scan_API → Hiển thị kết quả
```

## Kiến trúc

```mermaid
graph TD
    A[FloatingBubbleService.kt] -->|long press| B[ScreenCaptureManager.kt]
    B -->|request permission| C[MediaProjection API]
    C -->|bitmap| D[CropOverlayActivity.kt]
    D -->|crop rect| E[OcrProcessor.kt]
    E -->|raw text| F[TextCleaner.kt]
    F -->|cleanedText + urls| G[FloatingBubbleService.kt]
    G -->|broadcast TEXT_SCANNED| H[MainActivity.kt]
    H -->|MethodChannel| I[Flutter: bubble_service.dart]
    I -->|API call| J[Scan_API]
    J -->|result| K[ScanResultPopup]

    subgraph Android Native
        A
        B
        C
        D
        E
        F
    end

    subgraph Flutter
        I
        K
    end
```

**Nguyên tắc thiết kế:**
- `ScreenCaptureManager` tách biệt hoàn toàn logic MediaProjection khỏi `FloatingBubbleService`
- `CropOverlayActivity` là Activity riêng (không phải overlay) để tránh conflict với WindowManager
- `OcrProcessor` và `TextCleaner` là pure Kotlin classes, dễ test
- Giao tiếp Flutter ↔ Native giữ nguyên qua broadcast `TEXT_SCANNED` (không thay đổi Flutter side)

## Các thành phần và giao diện

### 1. ScreenCaptureManager.kt (mới)

```kotlin
class ScreenCaptureManager(
    private val context: Context,
    private val callback: ScreenCaptureCallback
) {
    interface ScreenCaptureCallback {
        fun onPermissionRequired(intent: Intent)   // Gửi intent cho Activity để request
        fun onCaptureSuccess(bitmap: Bitmap)
        fun onCaptureFailed(reason: String)
        fun onPermissionDenied()
    }

    fun startCapture(resultCode: Int, data: Intent)  // Gọi sau khi user cho phép
    fun handlePermissionResult(granted: Boolean, resultCode: Int, data: Intent?)
    fun release()
}
```

**Lưu ý quan trọng:** MediaProjection permission phải được request từ Activity (không phải Service). `FloatingBubbleService` sẽ gửi broadcast đến `MainActivity` để request permission, sau đó `MainActivity` trả kết quả về qua broadcast.

### 2. CropOverlayActivity.kt (mới)

Activity trong suốt (transparent) hiển thị preview ảnh và UI chọn vùng.

```kotlin
class CropOverlayActivity : AppCompatActivity() {
    companion object {
        const val EXTRA_BITMAP_PATH = "bitmap_path"  // Path đến file bitmap tạm
        const val RESULT_CROP_RECT = "crop_rect"     // Trả về Rect
    }
    // Nhận bitmap path từ Intent
    // Hiển thị CropOverlayView (custom View)
    // Trả về Rect qua setResult() khi user confirm
}
```

### 3. CropOverlayView.kt (mới - Custom View)

Custom View Flutter-side hoặc Android native để vẽ khung crop.

**Quyết định thiết kế:** Dùng Android native Custom View (không phải Flutter Widget) vì:
- Cần hiển thị trên Activity trong suốt
- Tránh overhead khởi động Flutter engine
- Xử lý touch event trực tiếp

```kotlin
class CropOverlayView(context: Context) : View(context) {
    data class CropRect(val x: Float, val y: Float, val width: Float, val height: Float)

    var cropRect: CropRect = CropRect(...)  // Mặc định 80% trung tâm
    var onCropChanged: ((CropRect) -> Unit)? = null

    // Touch handling: detect góc vs toàn khung
    // onDraw: vẽ overlay mờ + khung sáng + handle ở 4 góc
}
```

**Logic xác định vùng kéo:**
- Nếu touch point trong vòng 40dp của góc → resize mode (kéo góc đó)
- Nếu touch point trong khung nhưng không ở góc → move mode (di chuyển toàn khung)
- Nếu touch point ngoài khung → không làm gì

### 4. OcrProcessor.kt (mới)

```kotlin
class OcrProcessor {
    suspend fun processImage(bitmap: Bitmap, cropRect: Rect): OcrResult

    data class OcrResult(
        val rawText: String,
        val success: Boolean,
        val errorMessage: String? = null
    )
}
```

Dùng `google_mlkit_text_recognition` qua Kotlin API trực tiếp (không qua Flutter plugin vì đang ở native side).

**Dependency:** `com.google.mlkit:text-recognition:16.0.0` (đã có trong build.gradle qua flutter plugin)

### 5. TextCleaner.kt (mới)

```kotlin
object TextCleaner {
    data class CleanResult(
        val cleanedText: String,
        val extractedUrls: List<String>
    )

    fun clean(rawText: String): CleanResult

    // Internal:
    private fun removeNonPrintable(text: String): String
    private fun normalizeWhitespace(text: String): String
    private fun extractUrls(text: String): List<String>
}
```

**Regex patterns:**
```kotlin
// URL extraction
val URL_PATTERN = Regex("""https?://[^\s]+|www\.[^\s]+""", RegexOption.IGNORE_CASE)

// Ký tự giữ lại: ASCII printable + Unicode Latin Extended (tiếng Việt) + dấu câu
val KEEP_PATTERN = Regex("""[^\x20-\x7E\u00C0-\u024F\u1E00-\u1EFF]""")
```

### 6. Cập nhật FloatingBubbleService.kt

Thay thế `performRealLinkScan()` bằng `performOcrScan()`:

```kotlin
private fun performOcrScan() {
    // 1. Gửi broadcast đến MainActivity để request MediaProjection permission
    val intent = Intent("com.vku.shieldnet.REQUEST_SCREEN_CAPTURE")
    sendBroadcast(intent)
    // 2. Chờ kết quả qua broadcast SCREEN_CAPTURE_RESULT
}

// Receiver mới:
private val screenCaptureResultReceiver = object : BroadcastReceiver() {
    override fun onReceive(context: Context?, intent: Intent?) {
        when (intent?.action) {
            "com.vku.shieldnet.SCREEN_CAPTURE_BITMAP_READY" -> {
                val bitmapPath = intent.getStringExtra("bitmap_path")
                // Launch CropOverlayActivity
            }
            "com.vku.shieldnet.SCREEN_CAPTURE_DENIED" -> {
                unlockScanning()
            }
            "com.vku.shieldnet.CROP_RESULT" -> {
                val rect = intent.getParcelableExtra<Rect>("crop_rect")
                // Chạy OCR với rect
            }
            "com.vku.shieldnet.CROP_CANCELLED" -> {
                unlockScanning()
            }
        }
    }
}
```

### 7. Cập nhật MainActivity.kt

Thêm handler cho MediaProjection permission request:

```kotlin
// Broadcast receiver mới
private val screenCaptureRequestReceiver = object : BroadcastReceiver() {
    override fun onReceive(context: Context?, intent: Intent?) {
        if (intent?.action == "com.vku.shieldnet.REQUEST_SCREEN_CAPTURE") {
            val mediaProjectionManager = getSystemService(MediaProjectionManager::class.java)
            startActivityForResult(
                mediaProjectionManager.createScreenCaptureIntent(),
                REQUEST_MEDIA_PROJECTION
            )
        }
    }
}

override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
    if (requestCode == REQUEST_MEDIA_PROJECTION) {
        if (resultCode == RESULT_OK && data != null) {
            // Chụp màn hình và lưu bitmap tạm
            screenCaptureManager.startCapture(resultCode, data)
        } else {
            sendBroadcast(Intent("com.vku.shieldnet.SCREEN_CAPTURE_DENIED"))
        }
    }
}
```

### 8. Cập nhật BubbleSetupPermissionScreen (Flutter)

Xóa Step 2 (Accessibility), giữ Step 1 (Overlay) và Step 2 mới (UsageStats). Thêm info card giải thích Screen Capture.

## Mô hình dữ liệu

### CleanResult (Kotlin)
```kotlin
data class CleanResult(
    val cleanedText: String,      // Text đã làm sạch
    val extractedUrls: List<String>  // Danh sách URL tìm thấy
)
```

### CropRect (Kotlin)
```kotlin
data class CropRect(
    val x: Float,       // Tọa độ x góc trên trái (pixel)
    val y: Float,       // Tọa độ y góc trên trái (pixel)
    val width: Float,   // Chiều rộng (pixel)
    val height: Float   // Chiều cao (pixel)
)
```

### Broadcast Protocol (giữa Service và Activity)

| Broadcast Action | Hướng | Payload |
|---|---|---|
| `REQUEST_SCREEN_CAPTURE` | Service → MainActivity | (none) |
| `SCREEN_CAPTURE_BITMAP_READY` | MainActivity → Service | `bitmap_path: String` |
| `SCREEN_CAPTURE_DENIED` | MainActivity → Service | (none) |
| `LAUNCH_CROP_OVERLAY` | Service → CropOverlayActivity | `bitmap_path: String` |
| `CROP_RESULT` | CropOverlayActivity → Service | `crop_rect: Rect` |
| `CROP_CANCELLED` | CropOverlayActivity → Service | (none) |

## Tính đúng đắn (Correctness Properties)

*Một property là đặc tính hoặc hành vi phải đúng trong mọi lần thực thi hợp lệ của hệ thống — về cơ bản là phát biểu hình thức về những gì hệ thống phải làm. Properties là cầu nối giữa đặc tả dạng ngôn ngữ tự nhiên và đảm bảo đúng đắn có thể kiểm chứng tự động.*

### Property 1: Bubble luôn được mở khóa sau mọi kết quả scan

*Với mọi* trạng thái scan (thành công, thất bại, từ chối permission, timeout, hủy crop), sau khi luồng scan kết thúc, `isScanning` phải bằng `false`.

**Validates: Requirements 1.3, 1.5, 2.5, 3.3, 3.4, 5.3, 5.4, 5.5**

### Property 2: TextCleaner không làm mất URL

*Với mọi* string đầu vào chứa URL hợp lệ (bắt đầu bằng `https://`, `http://`, hoặc `www.`), tất cả URL đó phải xuất hiện trong `extractedUrls` của `CleanResult`.

**Validates: Requirements 4.3, 4.4**

### Property 3: TextCleaner normalize whitespace đúng

*Với mọi* string đầu vào, `cleanedText` trong kết quả không được chứa hai khoảng trắng liên tiếp, không bắt đầu hoặc kết thúc bằng khoảng trắng.

**Validates: Requirements 4.2**

### Property 4: TextCleaner trả về rỗng khi text quá ngắn

*Với mọi* string mà sau khi làm sạch có độ dài < 3 ký tự, `cleanedText` phải là chuỗi rỗng và `extractedUrls` phải là danh sách rỗng.

**Validates: Requirements 4.5**

### Property 5: Crop resize giữ nguyên vị trí góc đối diện

*Với mọi* thao tác kéo một góc của khung crop, góc đối diện (diagonal) phải giữ nguyên tọa độ. Ví dụ: kéo góc dưới-phải thì góc trên-trái không đổi.

**Validates: Requirements 2.2**

### Property 6: Crop move giữ nguyên kích thước

*Với mọi* thao tác di chuyển toàn bộ khung crop, `width` và `height` của `CropRect` phải không đổi trước và sau khi di chuyển.

**Validates: Requirements 2.3**

### Property 7: Bitmap crop đúng theo tọa độ

*Với mọi* bitmap đầu vào và `CropRect` hợp lệ (nằm trong bounds của bitmap), bitmap sau khi crop phải có `width` và `height` khớp với `CropRect.width` và `CropRect.height` (±1 pixel do làm tròn).

**Validates: Requirements 3.1**

## Xử lý lỗi

| Tình huống | Xử lý |
|---|---|
| User từ chối MediaProjection | Broadcast `SCREEN_CAPTURE_DENIED` → `unlockScanning()` |
| MediaProjection API lỗi | Log lỗi → `unlockScanning()` → Toast thông báo |
| Bitmap null sau chụp | Log lỗi → `unlockScanning()` |
| Vùng crop ngoài bounds bitmap | Clamp về bounds hợp lệ trước khi crop |
| ML Kit OCR lỗi | Log lỗi → `unlockScanning()` → Toast "Không thể đọc text" |
| OCR trả về text rỗng | `unlockScanning()` → Toast "Không tìm thấy text trong vùng đã chọn" |
| Scan_API timeout (20s) | Hủy coroutine → `unlockScanning()` → Toast lỗi |
| Scan_API HTTP error | Log status code → `unlockScanning()` → Toast lỗi cụ thể |
| File bitmap tạm không tồn tại | Log lỗi → `unlockScanning()` |

**Safety timeout:** Giữ nguyên cơ chế timeout 20s hiện có trong `FloatingBubbleService` để đảm bảo bubble không bị khóa vĩnh viễn.

## Chiến lược kiểm thử

### Unit Tests (JUnit + Kotlin)

Tập trung vào các pure functions:

- `TextCleaner.clean()`: Test với nhiều loại input (text thuần, text có URL, text có ký tự đặc biệt, text tiếng Việt, text rỗng, text < 3 ký tự)
- `CropOverlayView` logic tính toán tọa độ: Test resize và move với nhiều vị trí khác nhau
- `OcrProcessor` crop bitmap: Test với nhiều kích thước bitmap và CropRect

### Property-Based Tests (kotest + kotest-property)

Dùng thư viện **Kotest** với module `kotest-property` (Kotlin-native, không cần JVM riêng).

Cấu hình: Mỗi property test chạy tối thiểu **100 iterations**.

**Tag format:** `Feature: ocr-screen-scan, Property {N}: {property_text}`

**Property 1 — Bubble unlock invariant:**
```kotlin
// Feature: ocr-screen-scan, Property 1: Bubble luôn được mở khóa sau mọi kết quả scan
checkAll(Arb.enum<ScanOutcome>()) { outcome ->
    val service = mockFloatingBubbleService()
    service.simulateScanOutcome(outcome)
    service.isScanning shouldBe false
}
```

**Property 2 — URL preservation:**
```kotlin
// Feature: ocr-screen-scan, Property 2: TextCleaner không làm mất URL
checkAll(Arb.list(Arb.validUrl(), 0..10)) { urls ->
    val text = urls.joinToString(" some text ")
    val result = TextCleaner.clean(text)
    urls.forEach { url -> result.extractedUrls shouldContain url }
}
```

**Property 3 — Whitespace normalization:**
```kotlin
// Feature: ocr-screen-scan, Property 3: TextCleaner normalize whitespace đúng
checkAll(Arb.string()) { input ->
    val result = TextCleaner.clean(input)
    result.cleanedText shouldNot contain("  ")  // Không có 2 space liên tiếp
    result.cleanedText.trim() shouldBe result.cleanedText  // Không leading/trailing space
}
```

**Property 4 — Short text returns empty:**
```kotlin
// Feature: ocr-screen-scan, Property 4: TextCleaner trả về rỗng khi text quá ngắn
checkAll(Arb.string(0..2)) { input ->
    val result = TextCleaner.clean(input)
    result.cleanedText shouldBe ""
    result.extractedUrls shouldBe emptyList()
}
```

**Property 5 — Crop resize giữ góc đối diện:**
```kotlin
// Feature: ocr-screen-scan, Property 5: Crop resize giữ nguyên vị trí góc đối diện
checkAll(Arb.cropRect(), Arb.corner(), Arb.offset()) { rect, corner, delta ->
    val newRect = rect.resizeByCorner(corner, delta)
    val oppositeCorner = rect.getOppositeCorner(corner)
    newRect.getOppositeCorner(corner) shouldBe oppositeCorner
}
```

**Property 6 — Crop move giữ kích thước:**
```kotlin
// Feature: ocr-screen-scan, Property 6: Crop move giữ nguyên kích thước
checkAll(Arb.cropRect(), Arb.offset()) { rect, delta ->
    val moved = rect.move(delta)
    moved.width shouldBe rect.width
    moved.height shouldBe rect.height
}
```

**Property 7 — Bitmap crop dimensions:**
```kotlin
// Feature: ocr-screen-scan, Property 7: Bitmap crop đúng theo tọa độ
checkAll(Arb.bitmap(), Arb.validCropRect()) { bitmap, cropRect ->
    val cropped = OcrProcessor.cropBitmap(bitmap, cropRect)
    cropped.width shouldBeInRange (cropRect.width.toInt() - 1)..(cropRect.width.toInt() + 1)
    cropped.height shouldBeInRange (cropRect.height.toInt() - 1)..(cropRect.height.toInt() + 1)
}
```

### Integration Tests

- Test luồng đầy đủ: mock MediaProjection → mock OCR → TextCleaner → kiểm tra broadcast `TEXT_SCANNED` được gửi đúng format
- Test `BubbleSetupPermissionScreen` không còn hiển thị Accessibility step
