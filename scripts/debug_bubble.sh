#!/bin/bash

# Script để debug bubble service

echo "🔍 Debugging ShieldNet Bubble Service..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Check if device is connected
if ! adb devices | grep -q "device$"; then
    echo -e "${RED}❌ No Android device connected${NC}"
    echo "Please connect a device or start an emulator"
    exit 1
fi

echo -e "${GREEN}✅ Device connected${NC}"
echo ""

# Function to check service status
check_service() {
    echo -e "${BLUE}📱 Checking FloatingBubbleService status...${NC}"
    adb shell dumpsys activity services | grep -A 5 "FloatingBubbleService" || echo "Service not running"
    echo ""
}

# Function to check permissions
check_permissions() {
    echo -e "${BLUE}🔐 Checking permissions...${NC}"
    
    # Overlay permission
    overlay=$(adb shell appops get com.example.shieldnet_app SYSTEM_ALERT_WINDOW)
    if [[ $overlay == *"allow"* ]]; then
        echo -e "${GREEN}✅ Overlay permission: GRANTED${NC}"
    else
        echo -e "${RED}❌ Overlay permission: DENIED${NC}"
    fi
    
    # Accessibility service
    accessibility=$(adb shell settings get secure enabled_accessibility_services)
    if [[ $accessibility == *"shieldnet"* ]]; then
        echo -e "${GREEN}✅ Accessibility service: ENABLED${NC}"
    else
        echo -e "${RED}❌ Accessibility service: DISABLED${NC}"
    fi
    echo ""
}

# Function to check protected apps
check_protected_apps() {
    echo -e "${BLUE}📋 Checking protected apps...${NC}"
    adb shell "run-as com.example.shieldnet_app cat /data/data/com.example.shieldnet_app/shared_prefs/com.example.shieldnet_app.xml" 2>/dev/null | grep -A 10 "protectedApps" || echo "Cannot read protected apps (app not debuggable or not installed)"
    echo ""
}

# Function to watch logs
watch_logs() {
    echo -e "${BLUE}📝 Watching logs (Ctrl+C to stop)...${NC}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    adb logcat -c  # Clear old logs
    adb logcat | grep --color=always -E "FloatingBubble|MainActivity|BubbleControl|AppSwitchAccessibility"
}

# Main menu
echo "Select an option:"
echo "1) Check service status"
echo "2) Check permissions"
echo "3) Check protected apps"
echo "4) Watch live logs"
echo "5) Full diagnostic (all above)"
echo "6) Restart app"
echo ""
read -p "Enter option (1-6): " option

case $option in
    1)
        check_service
        ;;
    2)
        check_permissions
        ;;
    3)
        check_protected_apps
        ;;
    4)
        watch_logs
        ;;
    5)
        check_service
        check_permissions
        check_protected_apps
        echo -e "${YELLOW}Press Enter to start watching logs...${NC}"
        read
        watch_logs
        ;;
    6)
        echo -e "${YELLOW}🔄 Restarting app...${NC}"
        adb shell am force-stop com.example.shieldnet_app
        sleep 1
        adb shell am start -n com.example.shieldnet_app/.MainActivity
        echo -e "${GREEN}✅ App restarted${NC}"
        echo ""
        echo -e "${YELLOW}Press Enter to watch logs...${NC}"
        read
        watch_logs
        ;;
    *)
        echo -e "${RED}Invalid option${NC}"
        exit 1
        ;;
esac
