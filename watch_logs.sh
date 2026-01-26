#!/bin/bash
# Clear existing logs
adb logcat -c

# Watch logs for TextScanner and related components
echo "🔍 Watching logs for TextScanner, LinkScanner, and related components..."
echo "Press Ctrl+C to stop"
echo ""

adb logcat | grep -E "TextScanner|LinkScanner|URLDetection|FloatingBubble|MainActivity"