#!/bin/bash

echo "🧪 Testing Bubble Protection..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}Step 1: Clear logs${NC}"
adb logcat -c

echo -e "${BLUE}Step 2: Open ShieldNet app${NC}"
adb shell am start -n com.example.shieldnet_app/.MainActivity

echo -e "${YELLOW}Please do the following in the app:${NC}"
echo "1. Go to 'Bubble Protection'"
echo "2. Grant Overlay and Accessibility permissions if needed"
echo "3. Tap 'START PROTECTION'"
echo "4. Go to 'Select Protected Apps'"
echo "5. Select Chrome and Google app"
echo "6. Go back and tap 'START PROTECTION' again"
echo ""
echo -e "${YELLOW}Press Enter when done...${NC}"
read

echo -e "${BLUE}Step 3: Check if protected apps were saved${NC}"
adb logcat -d | grep -E "📥 Received protected apps|✅ Saved protected apps|📤 Broadcast sent" | tail -5

echo ""
echo -e "${BLUE}Step 4: Open Chrome to test bubble${NC}"
adb shell am start -n com.android.chrome/com.google.android.apps.chrome.Main

echo -e "${YELLOW}Wait 3 seconds for bubble to appear...${NC}"
sleep 3

echo -e "${BLUE}Step 5: Check bubble visibility logs${NC}"
adb logcat -d | grep -E "🔔 Protected apps updated|🔍 Current app|📋 Protected apps|✅ App in protected list|🔵 Adding bubble view|✅ Bubble shown" | tail -10

echo ""
echo -e "${GREEN}✅ Test complete! Check the logs above.${NC}"
echo -e "${YELLOW}If you see 'Bubble shown successfully', the bubble should be visible.${NC}"