#!/bin/bash

# Red Watch Build Script for Garmin Forerunner 965
# This script builds the watch face using the Connect IQ SDK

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

find_java_home() {
    python3 <<'PY'
import os
import sys

env_candidates = [
    os.environ.get("CIQ_JAVA_HOME"),
    os.environ.get("JAVA_HOME"),
]

for candidate in env_candidates:
    if candidate and os.path.isfile(os.path.join(candidate, "bin", "java")):
        print(candidate)
        sys.exit()

bases = [
    "/Library/Java/JavaVirtualMachines",
    os.path.join(os.path.expanduser("~"), "Library", "Java", "JavaVirtualMachines"),
    "/usr/lib/jvm",
]

homes = []
seen = set()
for base in bases:
    if not base or not os.path.isdir(base):
        continue
    for entry in os.listdir(base):
        location = os.path.join(base, entry)
        candidates = [
            os.path.join(location, "Contents", "Home"),
            os.path.join(location, "home"),
            location,
        ]
        for candidate in candidates:
            if candidate in seen:
                continue
            if os.path.isfile(os.path.join(candidate, "bin", "java")):
                seen.add(candidate)
                homes.append(candidate)

if not homes:
    sys.exit()

homes.sort()
print(homes[-1])
PY
}

java_available() {
    command -v java >/dev/null 2>&1 && java -version >/dev/null 2>&1
}

ensure_java() {
    if [ -n "${JAVA_HOME:-}" ]; then
        export PATH="$JAVA_HOME/bin:$PATH"
    fi

    if [ -n "${CIQ_JAVA_HOME:-}" ]; then
        export JAVA_HOME="$CIQ_JAVA_HOME"
        export PATH="$JAVA_HOME/bin:$PATH"
    fi

    if java_available; then
        return
    fi

    if [ -z "${JAVA_HOME:-}" ]; then
        JAVA_HOME_DETECTED="$(find_java_home)"
        if [ -n "$JAVA_HOME_DETECTED" ]; then
            export JAVA_HOME="$JAVA_HOME_DETECTED"
            export PATH="$JAVA_HOME/bin:$PATH"
        fi
    fi

    if java_available; then
        return
    fi

    if command -v /usr/libexec/java_home >/dev/null 2>&1; then
        JAVA_HOME_DETECTED="$(/usr/libexec/java_home 2>/dev/null)"
        if [ -n "$JAVA_HOME_DETECTED" ]; then
            export JAVA_HOME="$JAVA_HOME_DETECTED"
            export PATH="$JAVA_HOME/bin:$PATH"
        fi
    fi

    if java_available; then
        return
    fi

    echo -e "${RED}ERROR: No working Java runtime detected. Install a JDK or set CIQ_JAVA_HOME/JAVA_HOME before running this script.${NC}"
    exit 1
}

# Configuration
SDK_PATH="${SDK_PATH:-${GARMIN_SDK:-${CONNECTIQ_SDK_PATH:-$(find_latest_sdk)}}}"
MONKEYC=""
DEVICE="fr965"
JUNGLE_FILE="monkey.jungle"
OUTPUT_REL="bin/RedWatch.prg"
OUTPUT_FILE="${PROJECT_ROOT}/${OUTPUT_REL}"
DEV_KEY="${DEV_KEY:-${CIQ_DEV_KEY:-${GARMIN_DEV_KEY:-$HOME/.ssh/developer_key.der}}}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "=================================================="
echo "Building Red Watch for Garmin Forerunner 965"
echo "=================================================="
echo ""

# Resolve SDK-dependent binaries once the path is known
if [ -n "$SDK_PATH" ]; then
    MONKEYC="${SDK_PATH}/bin/monkeyc"
fi

# Check that required SDK path is provided
if [ -z "$SDK_PATH" ]; then
    echo -e "${RED}ERROR: Connect IQ SDK path not found. Set CIQ_SDK_PATH (or CONNECTIQ_SDK_PATH/GARMIN_SDK) to your Connect IQ install.${NC}"
    exit 1
fi

# Check if monkeyc exists
if [ ! -f "$MONKEYC" ]; then
    echo -e "${RED}ERROR: monkeyc compiler not found at: $MONKEYC${NC}"
    exit 1
fi

ensure_java

# Check if developer key exists
if [ ! -f "$DEV_KEY" ]; then
    echo -e "${RED}ERROR: Developer key not found at: $DEV_KEY${NC}"
    exit 1
fi

# Check if jungle file exists
if [ ! -f "${PROJECT_ROOT}/${JUNGLE_FILE}" ]; then
    echo -e "${RED}ERROR: monkey.jungle not found${NC}"
    exit 1
fi

# Always build from the project root so relative paths resolve correctly
cd "$PROJECT_ROOT"

# Create bin directory if it doesn't exist
mkdir -p "$(dirname "$OUTPUT_REL")"

# Build the project
echo "Building..."
"$MONKEYC" -d "$DEVICE" -f "$JUNGLE_FILE" -o "$OUTPUT_REL" -y "$DEV_KEY" -w

# Check build result
if [ $? -eq 0 ]; then
    echo ""
    echo -e "${GREEN}✓ BUILD SUCCESSFUL${NC}"
    echo ""
    echo "Output file: $OUTPUT_REL"
    echo "File size: $(ls -lh "$OUTPUT_REL" | awk '{print $5}')"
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
