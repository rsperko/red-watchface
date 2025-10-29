#!/bin/bash

# Red Watch Simulator Test Script
# Builds and launches the watch face in the Garmin simulator

# Configuration
SDK_PATH="[REDACTED_SDK_PATH]"
SIMULATOR_APP="${SDK_PATH}/bin/ConnectIQ.app"
MONKEYDO="${SDK_PATH}/bin/monkeydo"
DEVICE="fr965"
OUTPUT_FILE="bin/RedWatch.prg"

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo "=================================================="
echo "Testing Red Watch in Simulator"
echo "=================================================="
echo ""

# Build first
./build.sh

if [ $? -ne 0 ]; then
    echo -e "${RED}Build failed, cannot run simulator${NC}"
    exit 1
fi

echo ""
echo -e "${YELLOW}Checking simulator...${NC}"

# Check if simulator is already running
if ! pgrep -f "ConnectIQ.app" > /dev/null; then
    echo "Starting simulator GUI..."
    open "$SIMULATOR_APP"
    echo "Waiting for simulator to start (10 seconds)..."
    sleep 10
else
    echo "Simulator already running"
    sleep 2
fi

echo ""
echo -e "${YELLOW}Loading watch face into simulator...${NC}"
echo ""

# Load watch face into simulator
"$MONKEYDO" "$OUTPUT_FILE" "$DEVICE"

if [ $? -eq 0 ]; then
    echo ""
    echo -e "${GREEN}✓ Watch face loaded successfully!${NC}"
    echo ""
    echo "The simulator window should now show your Red Watch face."
    echo "Close the simulator window when done."
else
    echo ""
    echo -e "${RED}✗ Failed to load watch face${NC}"
    echo ""
    echo "Troubleshooting:"
    echo "  1. Make sure the simulator window opened"
    echo "  2. Try running this script again"
    echo "  3. Or manually: open simulator, then File > Open > bin/RedWatch.prg"
    exit 1
fi
