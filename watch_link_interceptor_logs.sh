#!/bin/bash

# Script để xem log của LinkInterceptor Service
# Sử dụng: ./watch_link_interceptor_logs.sh

echo "🔍 Watching LinkInterceptor logs..."
echo "📱 Click vào bất kỳ link nào để xem log hiển thị"
echo "🛑 Nhấn Ctrl+C để dừng"
echo "=================================="

# Clear log cũ và bắt đầu theo dõi
adb logcat -c
adb logcat | grep -E "(LinkInterceptor|🔥|🔗|📎|❌|✅|🎯|📊)"