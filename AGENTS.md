# Repository Guidelines

## Project Structure & Module Organization
- `source/` contains the Monkey C classes: `RedWatchApp.mc` (entry point) and `RedWatchView.mc` (rendering and power-state logic).
- `resources/` stores strings and drawables; update `strings/strings.xml` to rename the face and `drawables/` for launcher assets.
- `manifest.xml` defines metadata and target (`fr965`), while `monkey.jungle` binds source and resource paths.
- Build artifacts belong in `bin/`; helper scripts live in `scripts/`. Keep generated output out of version control unless explicitly needed.
- Deep-dive Garmin SDK notes and troubleshooting live in `agent_notes/`, especially `agent_notes/garmin-connect-iq-knowledge.md`.

## Build, Test, and Development Commands
- `scripts/build.sh` compiles the watch face for Forerunner 965; confirm `SDK_PATH` and `DEV_KEY` values before running.
- `monkeyc -d fr965 -f monkey.jungle -o bin/RedWatch.prg -y ~/.ssh/developer_key.der` reproduces the build when integrating with CI.
- `scripts/test-simulator.sh` rebuilds, launches the Connect IQ simulator, and sideloads the latest PRG for visual verification.

## Coding Style & Naming Conventions
- Use Monkey C defaults: four-space indentation, braces on the same line, PascalCase classes (`RedWatchView`), camelCase methods and locals.
- Keep drawing constants (`charSpacing`, font sizes) close to their usage with short inline comments explaining layout intent.
- Prefer `Graphics.getVectorFont` with dictionary arguments and provide fallbacks (`Graphics.FONT_*`) as shown in `RedWatchView.mc`.

## Testing Guidelines
- No automated harness exists; rely on the simulator script for regression checks and screenshots.
- When reproducing bugs, note device firmware, simulator build, and whether seconds rendering was enabled.
- Validate on-device by copying `bin/RedWatch.prg` to `GARMIN/APPS/` and checking wake and low-power transitions.

## Commit & Pull Request Guidelines
- Use short, imperative commit subjects (`Add seconds fallback font`) and add context in the body when adjusting layout math.
- Reference tracked issues with `Fixes #ID` in the body and attach before/after captures for UI-facing changes.
- Pull requests should list manual test steps (simulator plus any hardware verification) and call out SDK path changes that impact contributors.
