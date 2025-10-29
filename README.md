# Red Watch – Garmin Watch Face for Forerunner 965

Red Watch is a minimalist Connect IQ watch face that fills the Forerunner 965 display with bold red digits for maximum legibility.

## Prerequisites
- Garmin Connect IQ SDK 8.x (install via Garmin SDK Manager) with the `fr965` device files.
- Java Development Kit 11 or newer (Temurin builds work well).
- A developer key in `~/.ssh/developer_key.der` (generate via `monkeyc --generate-key` or OpenSSL).
- Optional: Visual Studio Code with the Garmin Monkey C extension for an integrated workflow.

## Initial Setup
1. Install the prerequisites above and note the SDK directory path (referred to as `<sdk-path>`).
2. Add the SDK binaries to your shell environment for convenience:
   ```bash
   export GARMIN_SDK="<sdk-path>"
   export PATH="$GARMIN_SDK/bin:$PATH"
   export GARMIN_DEV_KEY="$HOME/.ssh/developer_key.der"
   ```
3. In VS Code, set **Monkey C › SDK Path** to `<sdk-path>` and **Developer Key Path** to `~/.ssh/developer_key.der`.

## Project Layout
```
manifest.xml         # App metadata and supported products
monkey.jungle        # Build configuration
source/
  RedWatchApp.mc     # Application entry point
  RedWatchView.mc    # Watch face rendering and power-state handling
resources/
  strings/strings.xml    # App name localization
  drawables/             # Launcher icon & manifest bindings
scripts/
  build.sh               # SDK-aware build helper
  test-simulator.sh      # Build and load into the Connect IQ simulator
bin/                 # Build artifacts (.prg) are written here
```

## Build & Test
- Quick build:
  ```bash
  ./scripts/build.sh
  ```
  Ensure the script's `SDK_PATH` and `DEV_KEY` match your environment.
- Manual build:
  ```bash
  monkeyc -d fr965 -f monkey.jungle -o bin/RedWatch.prg -y "$GARMIN_DEV_KEY" -w
  ```
- Simulator run:
  ```bash
  ./scripts/test-simulator.sh
  ```
  This launches the Connect IQ simulator (GUI) and sideloads the latest `bin/RedWatch.prg`.

## Install on Device
1. Connect the Forerunner 965 over USB; it mounts as `GARMIN`.
2. Copy the compiled watch face:
   ```bash
   cp bin/RedWatch.prg /Volumes/GARMIN/APPS/
   ```
3. Eject the device safely, then pick **Red Watch** from the watch face list.

## Development Workflow
- Customize appearance inside `source/RedWatchView.mc`; keep layout constants near their drawing logic and provide fallbacks for fonts or colors when using `Graphics.getVectorFont`.
- After changes, rebuild and either launch the simulator or sideload to hardware for verification.
- Capture simulator screenshots before submitting pull requests or publishing updates.

## Troubleshooting
- **`monkeyc` not found**: confirm `<sdk-path>/bin` is in `PATH`, or update `scripts/build.sh`.
- **Developer key errors**: regenerate with `monkeyc --generate-key` (or the OpenSSL recipe in Garmin docs) and update `build.sh`.
- **Device mismatch**: re-run the SDK Manager to install `fr965` device files.
- **Watch face missing after copy**: verify `RedWatch.prg` resides in `GARMIN/APPS/` and restart the watch.

## Reference Links
- Garmin Connect IQ SDK: https://developer.garmin.com/connect-iq/sdk/
- Monkey C language guide: https://developer.garmin.com/connect-iq/monkey-c/
- Connect IQ forums: https://forums.garmin.com/developer/connect-iq/

You now have everything needed to build, test, and iterate on Red Watch. Happy hacking!
