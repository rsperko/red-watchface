#!/bin/bash

# Red Watch Build Script for Garmin Forerunner 965
# This script builds the watch face using the Connect IQ SDK

# Configuration
SDK_PATH="[REDACTED_SDK_PATH]"
MONKEYC="${SDK_PATH}/bin/monkeyc"
DEVICE="fr965"
JUNGLE_FILE="monkey.jungle"
OUTPUT_FILE="bin/RedWatch.prg"
DEV_KEY="$HOME/.ssh/developer_key.der"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "=================================================="
echo "Building Red Watch for Garmin Forerunner 965"
echo "=================================================="
echo ""

# Check if monkeyc exists
if [ ! -f "$MONKEYC" ]; then
    echo -e "${RED}ERROR: monkeyc compiler not found at: $MONKEYC${NC}"
    exit 1
fi

# Check if developer key exists
if [ ! -f "$DEV_KEY" ]; then
    echo -e "${RED}ERROR: Developer key not found at: $DEV_KEY${NC}"
    exit 1
fi

# Check if jungle file exists
if [ ! -f "$JUNGLE_FILE" ]; then
    echo -e "${RED}ERROR: monkey.jungle not found${NC}"
    exit 1
fi

# Create bin directory if it doesn't exist
mkdir -p bin

# Build the project
echo "Building..."
"$MONKEYC" -d "$DEVICE" -f "$JUNGLE_FILE" -o "$OUTPUT_FILE" -y "$DEV_KEY" -w

# Check build result
if [ $? -eq 0 ]; then
    echo ""
    echo -e "${GREEN}✓ BUILD SUCCESSFUL${NC}"
    echo ""
    echo "Output file: $OUTPUT_FILE"
    echo "File size: $(ls -lh $OUTPUT_FILE | awk '{print $5}')"
    echo ""
    echo "To install on your watch:"
    echo "  1. Connect your Forerunner 965 via USB"
    echo "  2. Copy $OUTPUT_FILE to GARMIN/APPS/ on your watch"
    echo "  3. Eject the watch safely"
    echo "  4. Select 'Red Watch' from your watch face menu"
    echo ""
else
    echo ""
    echo -e "${RED}✗ BUILD FAILED${NC}"
    echo ""
    exit 1
fi
