#!/bin/bash
# Quick script to open PDFs folder in Finder

echo "🔍 Finding CholeMetric PDFs in simulator..."

# Find the simulator device ID for iPhone 16  
DEVICE_ID=$(xcrun simctl list devices | grep "iPhone 16" | grep "Booted" | sed -E 's/.*\(([^)]+)\).*/\1/')

if [ -z "$DEVICE_ID" ]; then
    echo "❌ iPhone 16 simulator not running!"
    echo "Run your app first, then try again."
    exit 1
fi

echo "✅ Found device: $DEVICE_ID"

# Find app  container
APP_CONTAINER=$(find ~/Library/Developer/CoreSimulator/Devices/$DEVICE_ID/data/Containers/Data/Application -name "Documents" -type d 2>/dev/null | while read dir; do
    if ls "$dir"/Gallbladder_Report_*.pdf 1> /dev/null 2>&1; then
        echo "$dir"
        break
    fi
done)

if [ -z "$APP_CONTAINER" ]; then
    echo "❌ No PDFs found yet!"
    echo "Create a scan and download a PDF first."
    exit 1
fi

echo "📂 PDFs location: $APP_CONTAINER"
echo ""
echo "Opening Finder..."
open "$APP_CONTAINER"

echo ""
echo "✅ Done! Finder window opened with your PDFs."
