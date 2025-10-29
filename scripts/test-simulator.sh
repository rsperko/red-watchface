#!/bin/bash

# Red Watch Simulator Test Script
# Builds and launches the watch face in the Garmin simulator

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

find_latest_sdk() {
    python3 <<'PY'
import glob
import os
import sys

bases = [
    os.environ.get("CIQ_SDK_SEARCH_PATH"),
    os.path.join(os.path.expanduser("~"), "Library", "Application Support", "Garmin", "ConnectIQ", "Sdks"),
    os.path.join(os.path.expanduser("~"), "AppData", "Roaming", "Garmin", "ConnectIQ", "Sdks"),
    os.path.join(os.path.expanduser("~"), ".Garmin", "ConnectIQ", "Sdks"),
]

candidates = []
for base in bases:
    if not base:
        continue
    if not os.path.isdir(base):
        continue
    candidates.extend(glob.glob(os.path.join(base, "connectiq-sdk-*")))

if not candidates:
    sys.exit()

candidates.sort()
print(candidates[-1])
PY
}

# Configuration
SDK_PATH="${SDK_PATH:-${GARMIN_SDK:-${CONNECTIQ_SDK_PATH:-$(find_latest_sdk)}}}"
SIMULATOR_APP=""
MONKEYDO=""
DEVICE="fr965"
OUTPUT_REL="bin/RedWatch.prg"
OUTPUT_FILE="${PROJECT_ROOT}/${OUTPUT_REL}"
BUILD_SCRIPT="${SCRIPT_DIR}/build.sh"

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
export SDK_PATH
"$BUILD_SCRIPT"

if [ $? -ne 0 ]; then
    echo -e "${RED}Build failed, cannot run simulator${NC}"
    exit 1
fi

echo ""
echo -e "${YELLOW}Checking simulator...${NC}"

# Resolve SDK binaries after confirming path
if [ -n "$SDK_PATH" ]; then
    SIMULATOR_APP="${SDK_PATH}/bin/ConnectIQ.app"
    MONKEYDO="${SDK_PATH}/bin/monkeydo"
fi

if [ -z "$SDK_PATH" ]; then
    echo -e "${RED}ERROR: Connect IQ SDK path not found. Set CIQ_SDK_PATH (or CONNECTIQ_SDK_PATH/GARMIN_SDK) before running.${NC}"
    exit 1
fi

# Ensure required SDK tools exist
if [ ! -d "$SDK_PATH" ] || [ ! -d "$SIMULATOR_APP" ] || [ ! -f "$MONKEYDO" ]; then
    echo -e "${RED}ERROR: Connect IQ SDK tools not found under: $SDK_PATH${NC}"
    exit 1
fi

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
