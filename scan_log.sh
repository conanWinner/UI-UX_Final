#!/bin/bash
# Filter logcat chỉ hiện log liên quan đến scan flow
# Usage: ./scan_log.sh

DEVICE=${1:-""}  # optional: pass device serial as arg

ADB_CMD="adb"
if [ -n "$DEVICE" ]; then
  ADB_CMD="adb -s $DEVICE"
fi

echo "📡 Bắt đầu theo dõi scan log..."
echo "   Tags: ScreenTextScanner | LinkScanManager | FloatingBubble | flutter (scan)"
echo "   Nhấn Ctrl+C để dừng"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

$ADB_CMD logcat -c  # clear buffer trước

$ADB_CMD logcat \
  ScreenTextScanner:D \
  LinkScanManager:D \
  FloatingBubble:D \
  ScanNotification:D \
  flutter:D \
  *:S \
  | grep --line-buffered -E \
    "ScreenTextScanner|LinkScanManager|FloatingBubble|ScanNotification|\
🔍|📊|🔗|📝|🌐|📡|✅|❌|⚠️|📤|📥|\
Scan type|scanType|fullText|urls:|text length|\
Making API request|API response|API scan completed|\
Text scan|URL scan|isSafe|label=|result=|\
Sent scan data|Received method call|onTextScanned|\
Handling scan case|Case:|links_only|text_only|links_and_text|\
Result sent to Kotlin|showScanResult"
