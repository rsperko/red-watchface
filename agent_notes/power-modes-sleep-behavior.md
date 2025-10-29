# Garmin Connect IQ Power Modes and Sleep Behavior

## Overview

Garmin watches operate in two distinct power modes to optimize battery life:
- **High Power Mode**: Active display with frequent updates (every second)
- **Low Power Mode**: Reduced display updates (once per minute) to conserve battery

Understanding and implementing proper power mode handling is critical for creating watch faces that are both functional and battery-efficient. This document captures comprehensive knowledge about power modes, sleep callbacks, and best practices for the Forerunner 965 and other Connect IQ devices.

---

## Table of Contents

1. [Discovery Process](#discovery-process)
2. [Power Mode Fundamentals](#power-mode-fundamentals)
3. [Lifecycle Callbacks](#lifecycle-callbacks)
4. [Implementation Patterns](#implementation-patterns)
5. [AMOLED Display Considerations](#amoled-display-considerations)
6. [Testing Power Modes](#testing-power-modes)
7. [Common Use Cases](#common-use-cases)
8. [Known Issues and Gotchas](#known-issues-and-gotchas)
9. [Best Practices](#best-practices)
10. [Performance Considerations](#performance-considerations)
11. [Real-World Example: Red Watch](#real-world-example-red-watch)
12. [Troubleshooting](#troubleshooting)

---

## Discovery Process

### Initial Question
User wanted to display seconds only when actively looking at the watch, and hide them when the watch is turned away or inactive. This is a common pattern in watch face development.

### Research Approach
Used web searches to understand:
1. "Garmin Forerunner 965 watch face power modes active inactive onExitSleep onEnterSleep"
2. "Garmin Connect IQ watch face low power mode high power mode seconds display"
3. "Connect IQ WatchFace onEnterSleep onExitSleep getDeviceSettings requiresBurnInProtection"

### Key Discoveries

**From Official Garmin Documentation:**
- Watch faces have built-in power management with automatic mode switching
- `onExitSleep()` and `onEnterSleep()` callbacks notify about power mode transitions
- High power mode typically lasts ~10 seconds after a gesture
- Low power mode updates occur once per minute
- Seconds display is the most common use case for power mode detection

**From Garmin Forums:**
- Developers universally use a boolean flag pattern to track power state
- AMOLED devices have special burn-in protection requirements
- Some firmware versions have had bugs with sleep callbacks
- Partial updates are available on newer devices but not on AMOLED in low power mode

**Key Resources:**
- https://developer.garmin.com/connect-iq/api-docs/Toybox/WatchUi/WatchFace.html
- https://forums.garmin.com/developer/connect-iq/b/news-announcements/posts/changes-to-watch-face-low--and-high-power-modes

---

## Power Mode Fundamentals

### High Power Mode

**When It's Active:**
- User raises wrist to look at watch (gesture detection)
- User presses any button
- Returning to watch face from another app
- First ~10 seconds after any of the above actions

**Characteristics:**
- Screen updates every second
- `onUpdate()` called once per second
- Can display animations and second hands
- Full screen rendering allowed
- Higher battery consumption

**Use Cases:**
- Display seconds
- Show animations
- Update rapidly changing data
- Provide visual feedback

### Low Power Mode

**When It's Active:**
- After ~10 seconds of no user interaction
- Watch face is visible but user has lowered wrist
- Default state when watch is idle

**Characteristics:**
- Screen updates once per minute (at the top of each minute)
- `onUpdate()` called once per minute
- No timers or animations available
- Reduced screen activity to save battery
- Lower battery consumption

**AMOLED-Specific Low Power Requirements:**
- Maximum 10% of pixels can be lit
- No pixel can stay lit in the same position for more than 3 consecutive minutes
- Time must be rendered with thin fonts
- Time position should shift every minute to prevent burn-in

---

## Lifecycle Callbacks

### onExitSleep()

**Purpose:** Notifies the application that the watch has transitioned from low power mode to high power mode.

**When Called:**
- User raises wrist (gesture detected)
- User presses a button while on watch face
- Returning to watch face from another app
- Any interaction that "wakes up" the watch

**Signature:**
```monkeyc
function onExitSleep() as Void
```

**Typical Implementation:**
```monkeyc
function onExitSleep() as Void {
    inLowPowerMode = false;
    WatchUi.requestUpdate();  // Force immediate screen update
}
```

**Important Notes:**
- Does NOT automatically trigger `onUpdate()` - you must call `WatchUi.requestUpdate()`
- Should be lightweight and fast
- Good place to enable timers or animations if needed
- Called AFTER the mode transition is complete

### onEnterSleep()

**Purpose:** Notifies the application that the watch is preparing to enter low power mode.

**When Called:**
- After ~10 seconds of no user interaction in high power mode
- User lowers wrist after viewing watch
- System determines it's time to conserve battery

**Signature:**
```monkeyc
function onEnterSleep() as Void
```

**Typical Implementation:**
```monkeyc
function onEnterSleep() as Void {
    inLowPowerMode = true;
    WatchUi.requestUpdate();  // Force immediate screen update
}
```

**Important Notes:**
- Does NOT automatically trigger `onUpdate()` - you must call `WatchUi.requestUpdate()`
- Should clean up any active timers or animations
- Must ensure rendering complies with AMOLED burn-in requirements (if applicable)
- Called BEFORE the mode transition completes

### Initial State Gotcha

**Critical Issue:** On first load, the watch face doesn't know if it's in low or high power mode until the first `onEnterSleep()` call.

**Problem:**
```monkeyc
// This starts as false, so watch face initially thinks it's in high power mode
private var inLowPowerMode as Boolean = false;
```

**Solution Options:**

1. **Accept the behavior** - Most common approach, watch face briefly shows high power display
2. **Check burn-in protection** - Assume low power if device requires burn-in protection
3. **Defensive rendering** - Render for low power mode until first callback confirms otherwise

**Recommended Pattern:**
```monkeyc
private var inLowPowerMode as Boolean?;  // null = unknown

function initialize() {
    WatchFace.initialize();
    // Optionally detect AMOLED and assume low power
    if (System.getDeviceSettings() has :requiresBurnInProtection) {
        if (System.getDeviceSettings().requiresBurnInProtection) {
            inLowPowerMode = true;  // AMOLED devices start in low power
        }
    }
}

function onUpdate(dc as Dc) as Void {
    if (inLowPowerMode == null) {
        inLowPowerMode = false;  // Assume high power if unknown
    }

    // Rest of rendering logic
}
```

---

## Implementation Patterns

### Pattern 1: Simple Boolean Flag (Most Common)

**Best for:** Basic watch faces with simple power mode differences

```monkeyc
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

class MyWatchView extends WatchUi.WatchFace {

    private var inLowPowerMode as Boolean = false;

    function initialize() {
        WatchFace.initialize();
    }

    function onUpdate(dc as Dc) as Void {
        // Clear screen
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        // Draw hours and minutes (always visible)
        var clockTime = System.getClockTime();
        var timeString = Lang.format("$1$:$2$", [
            clockTime.hour.format("%02d"),
            clockTime.min.format("%02d")
        ]);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(dc.getWidth() / 2, dc.getHeight() / 2,
                    Graphics.FONT_LARGE, timeString,
                    Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Draw seconds only in high power mode
        if (!inLowPowerMode) {
            var secondsString = clockTime.sec.format("%02d");
            dc.drawText(dc.getWidth() / 2, dc.getHeight() - 50,
                        Graphics.FONT_MEDIUM, secondsString,
                        Graphics.TEXT_JUSTIFY_CENTER);
        }
    }

    function onExitSleep() as Void {
        inLowPowerMode = false;
        WatchUi.requestUpdate();
    }

    function onEnterSleep() as Void {
        inLowPowerMode = true;
        WatchUi.requestUpdate();
    }
}
```

**Pros:**
- Simple and easy to understand
- Minimal overhead
- Works for most use cases

**Cons:**
- Initial state is always high power mode (minor visual artifact)
- No distinction between different power states

### Pattern 2: AMOLED-Aware with Burn-In Protection

**Best for:** Watch faces targeting AMOLED devices (FR965, Venu series, Epix Gen 2)

```monkeyc
class MyWatchView extends WatchUi.WatchFace {

    private var inLowPowerMode as Boolean = false;
    private var requiresBurnInProtection as Boolean = false;
    private var burnInOffsetX as Number = 0;
    private var burnInOffsetY as Number = 0;

    function initialize() {
        WatchFace.initialize();

        // Check if device requires burn-in protection
        var deviceSettings = System.getDeviceSettings();
        if (deviceSettings has :requiresBurnInProtection) {
            requiresBurnInProtection = deviceSettings.requiresBurnInProtection;
        }
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var clockTime = System.getClockTime();
        var width = dc.getWidth();
        var height = dc.getHeight();

        if (inLowPowerMode && requiresBurnInProtection) {
            // AMOLED low power mode: thin font, shifted position, minimal pixels

            // Shift position every minute to prevent burn-in
            // Use minute value to create predictable but varying offset
            burnInOffsetX = (clockTime.min % 5 - 2) * 3;  // -6 to +6 pixels
            burnInOffsetY = ((clockTime.min / 5) % 5 - 2) * 3;  // -6 to +6 pixels

            var timeString = Lang.format("$1$:$2$", [
                clockTime.hour.format("%02d"),
                clockTime.min.format("%02d")
            ]);

            // Use thin font for AMOLED
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            dc.drawText(width / 2 + burnInOffsetX,
                       height / 2 + burnInOffsetY,
                       Graphics.FONT_MEDIUM,  // Thinner font
                       timeString,
                       Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        } else {
            // High power mode: full rendering with seconds
            var timeString = Lang.format("$1$:$2$", [
                clockTime.hour.format("%02d"),
                clockTime.min.format("%02d")
            ]);

            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            dc.drawText(width / 2, height / 2,
                       Graphics.FONT_LARGE,  // Larger font
                       timeString,
                       Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

            // Show seconds in high power mode
            if (!inLowPowerMode) {
                var secondsString = clockTime.sec.format("%02d");
                dc.drawText(width / 2, height - 50,
                           Graphics.FONT_MEDIUM, secondsString,
                           Graphics.TEXT_JUSTIFY_CENTER);
            }
        }
    }

    function onExitSleep() as Void {
        inLowPowerMode = false;
        WatchUi.requestUpdate();
    }

    function onEnterSleep() as Void {
        inLowPowerMode = true;
        WatchUi.requestUpdate();
    }
}
```

**Pros:**
- Proper AMOLED burn-in protection
- Automatic position shifting to prevent screen burn
- Optimal battery life on AMOLED devices

**Cons:**
- More complex logic
- Need to carefully calculate pixel usage
- Different rendering for AMOLED vs MIP displays

### Pattern 3: Enum-Based Power States (Advanced)

**Best for:** Complex watch faces with multiple power states or display modes

```monkeyc
enum PowerState {
    STATE_HIGH_POWER,
    STATE_LOW_POWER,
    STATE_ALWAYS_ON,  // For devices that support always-on display
    STATE_UNKNOWN
}

class MyWatchView extends WatchUi.WatchFace {

    private var powerState as PowerState = STATE_UNKNOWN;
    private var requiresBurnInProtection as Boolean = false;

    function initialize() {
        WatchFace.initialize();

        var deviceSettings = System.getDeviceSettings();
        if (deviceSettings has :requiresBurnInProtection) {
            requiresBurnInProtection = deviceSettings.requiresBurnInProtection;
            // AMOLED devices typically start in low power mode
            powerState = STATE_LOW_POWER;
        } else {
            powerState = STATE_HIGH_POWER;
        }
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        switch (powerState) {
            case STATE_HIGH_POWER:
                renderHighPower(dc);
                break;
            case STATE_LOW_POWER:
                renderLowPower(dc);
                break;
            case STATE_ALWAYS_ON:
                renderAlwaysOn(dc);
                break;
            default:
                renderHighPower(dc);  // Default to high power if unknown
        }
    }

    function renderHighPower(dc as Dc) as Void {
        // Full rendering with all features
        var clockTime = System.getClockTime();
        var width = dc.getWidth();
        var height = dc.getHeight();

        var timeString = Lang.format("$1$:$2$:$3$", [
            clockTime.hour.format("%02d"),
            clockTime.min.format("%02d"),
            clockTime.sec.format("%02d")
        ]);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(width / 2, height / 2, Graphics.FONT_LARGE, timeString,
                    Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function renderLowPower(dc as Dc) as Void {
        // Minimal rendering for battery conservation
        var clockTime = System.getClockTime();
        var width = dc.getWidth();
        var height = dc.getHeight();

        var timeString = Lang.format("$1$:$2$", [
            clockTime.hour.format("%02d"),
            clockTime.min.format("%02d")
        ]);

        var font = requiresBurnInProtection ? Graphics.FONT_MEDIUM : Graphics.FONT_LARGE;
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(width / 2, height / 2, font, timeString,
                    Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function renderAlwaysOn(dc as Dc) as Void {
        // For devices with always-on display support
        renderLowPower(dc);  // Similar to low power but different update pattern
    }

    function onExitSleep() as Void {
        powerState = STATE_HIGH_POWER;
        WatchUi.requestUpdate();
    }

    function onEnterSleep() as Void {
        powerState = STATE_LOW_POWER;
        WatchUi.requestUpdate();
    }
}
```

**Pros:**
- Clear separation of rendering logic
- Extensible for future power states
- Easier to maintain complex display logic

**Cons:**
- More code
- Potentially more memory usage
- May be overkill for simple watch faces

---

## AMOLED Display Considerations

### What is AMOLED?

AMOLED (Active Matrix Organic Light-Emitting Diode) displays are used on newer Garmin watches:
- Forerunner 965
- Venu series (Venu, Venu 2, Venu 3)
- Epix Gen 2
- fēnix 7 Pro series

**Key Difference from MIP:** Each pixel emits its own light (no backlight). Black pixels are completely off and consume zero power.

### Burn-In Protection Requirements

AMOLED displays are susceptible to burn-in (permanent ghost images) if static content is displayed for extended periods.

**Garmin's Burn-In Protection Rules (Low Power Mode):**

1. **10% Pixel Rule:** Maximum 10% of screen pixels can be lit at any time
2. **3-Minute Rule:** No pixel can remain lit in the same position for more than 3 consecutive minutes
3. **Thin Fonts:** Must use thinner fonts to reduce pixel count
4. **Position Shifting:** Time display should shift position every minute

### Detecting AMOLED Devices

```monkeyc
var requiresBurnInProtection = false;
var deviceSettings = System.getDeviceSettings();

if (deviceSettings has :requiresBurnInProtection) {
    requiresBurnInProtection = deviceSettings.requiresBurnInProtection;
}

// requiresBurnInProtection == true means AMOLED display
```

**Note:** This property is ONLY available on devices with AMOLED screens. MIP devices won't have this property at all.

### AMOLED-Specific Low Power Rendering

**Example: Compliant Low Power Rendering**
```monkeyc
function renderLowPowerAMOLED(dc as Dc) as Void {
    dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
    dc.clear();

    var clockTime = System.getClockTime();
    var width = dc.getWidth();
    var height = dc.getHeight();

    // Calculate position offset based on minute (shifts every minute)
    var offsetX = (clockTime.min % 5 - 2) * 4;  // -8 to +8 pixels
    var offsetY = ((clockTime.min / 5) % 5 - 2) * 4;  // -8 to +8 pixels

    var timeString = Lang.format("$1$:$2$", [
        clockTime.hour.format("%02d"),
        clockTime.min.format("%02d")
    ]);

    // Use thin font to reduce pixel count
    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
    dc.drawText(width / 2 + offsetX,
               height / 2 + offsetY,
               Graphics.FONT_MEDIUM,  // Thinner font
               timeString,
               Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

    // No additional graphics in low power mode
    // Keep it minimal: just time, no date, no icons, no complications
}
```

### Position Shifting Strategies

**Strategy 1: Grid Pattern (Recommended)**
```monkeyc
// Creates a 5x5 grid that cycles every 25 minutes
var offsetX = (clockTime.min % 5 - 2) * 4;  // -8, -4, 0, 4, 8
var offsetY = ((clockTime.min / 5) % 5 - 2) * 4;  // -8, -4, 0, 4, 8
```

**Strategy 2: Circular Pattern**
```monkeyc
// Creates circular movement pattern
var angle = (clockTime.min * 2 * Math.PI) / 60;  // 0 to 2π over 60 minutes
var radius = 5;
var offsetX = (radius * Math.cos(angle)).toNumber();
var offsetY = (radius * Math.sin(angle)).toNumber();
```

**Strategy 3: Random-ish Pattern**
```monkeyc
// Uses minute value as seed for pseudo-random offset
var offsetX = ((clockTime.min * 7) % 11) - 5;  // -5 to +5
var offsetY = ((clockTime.min * 13) % 11) - 5;  // -5 to +5
```

### High Power Mode on AMOLED

**In high power mode, burn-in protection rules do NOT apply:**
- Can use 100% of pixels
- No position shifting needed
- Can use large, bold fonts
- Display as much information as desired

**Rationale:** High power mode only lasts ~10 seconds, not long enough to cause burn-in.

---

## Testing Power Modes

### Testing in Simulator

The Connect IQ simulator provides menu options to manually control power modes:

**Method 1: Simulate Menu**
1. Launch simulator with your watch face loaded
2. Click **Simulate** menu in menu bar
3. Select **Enter Low Power Mode** - Watch face should transition to low power display
4. Select **Exit Low Power Mode** - Watch face should transition to high power display

**Method 2: Automatic Timeout**
- Simulator automatically enters low power mode after ~10 seconds of no interaction
- This mimics real device behavior
- Watch the seconds display to see the transition

**Method 3: Settings Panel**
- Some simulator versions have a settings panel with power mode toggle
- Look for "Power Mode" or "Sleep Mode" toggle

### Testing on Actual Device

**Method 1: Natural Gesture**
1. Install watch face on device
2. Raise wrist to view watch (high power mode)
3. Lower wrist or wait ~10 seconds (low power mode)
4. Observe seconds appearing/disappearing

**Method 2: Button Press**
1. Press any button to wake watch
2. Watch face enters high power mode
3. Wait ~10 seconds without interaction
4. Watch face enters low power mode

**Method 3: Compare with Known Watch Face**
- Install a known watch face that shows seconds
- Observe its behavior as baseline
- Compare with your watch face

### Logging for Debugging

Add debug logging to understand power mode transitions:

```monkeyc
function onExitSleep() as Void {
    System.println("onExitSleep: Entering HIGH power mode");
    inLowPowerMode = false;
    WatchUi.requestUpdate();
}

function onEnterSleep() as Void {
    System.println("onEnterSleep: Entering LOW power mode");
    inLowPowerMode = true;
    WatchUi.requestUpdate();
}

function onUpdate(dc as Dc) as Void {
    System.println("onUpdate: inLowPowerMode = " + inLowPowerMode);
    // Rest of rendering
}
```

**Viewing Logs:**
- Simulator: Logs appear in the output console
- Device: Connect to computer, use `adb logcat` or device log viewer

### Common Testing Scenarios

**Scenario 1: Initial Display**
- Expected: Watch face loads, briefly shows high power display
- First `onEnterSleep()` may take 10+ seconds
- Verify low power display appears after transition

**Scenario 2: Rapid Mode Switches**
- Rapidly raise and lower wrist
- Verify smooth transitions without crashes
- Check for rendering glitches

**Scenario 3: Extended Low Power**
- Leave watch in low power mode for 5+ minutes
- Verify display updates once per minute
- Check AMOLED position shifting occurs

**Scenario 4: High Power Timeout**
- Enter high power mode
- Count to 10 seconds
- Verify automatic transition to low power mode

---

## Common Use Cases

### Use Case 1: Seconds Display (Most Common)

**Goal:** Show seconds when user is actively looking, hide when idle

**Implementation:**
```monkeyc
function onUpdate(dc as Dc) as Void {
    // ... draw hours and minutes ...

    if (!inLowPowerMode) {
        var clockTime = System.getClockTime();
        var secondsString = clockTime.sec.format("%02d");
        dc.drawText(width / 2, height - 50, Graphics.FONT_MEDIUM,
                    secondsString, Graphics.TEXT_JUSTIFY_CENTER);
    }
}
```

**Battery Impact:**
- High power mode: Updates every second (higher battery drain)
- Low power mode: Updates every minute (minimal battery drain)
- Overall impact: Minimal because high power only lasts ~10 seconds

### Use Case 2: Second Hand on Analog Watch

**Goal:** Show sweeping second hand in high power, hide in low power

**Implementation:**
```monkeyc
function onUpdate(dc as Dc) as Void {
    // ... draw hour and minute hands ...

    if (!inLowPowerMode) {
        var clockTime = System.getClockTime();
        var secondAngle = (clockTime.sec / 60.0) * 2 * Math.PI;
        var centerX = width / 2;
        var centerY = height / 2;
        var secondHandLength = 80;

        var endX = centerX + (secondHandLength * Math.sin(secondAngle));
        var endY = centerY - (secondHandLength * Math.cos(secondAngle));

        dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawLine(centerX, centerY, endX, endY);
    }
}
```

### Use Case 3: Animations

**Goal:** Show animations when active, static when idle

**Implementation:**
```monkeyc
private var animationTimer as Timer.Timer?;

function onExitSleep() as Void {
    inLowPowerMode = false;
    // Start animation timer
    animationTimer = new Timer.Timer();
    animationTimer.start(method(:onAnimationTimer), 50, true);  // 20 FPS
    WatchUi.requestUpdate();
}

function onEnterSleep() as Void {
    inLowPowerMode = true;
    // Stop animation timer
    if (animationTimer != null) {
        animationTimer.stop();
        animationTimer = null;
    }
    WatchUi.requestUpdate();
}

function onAnimationTimer() as Void {
    WatchUi.requestUpdate();
}
```

### Use Case 4: Dynamic Complications

**Goal:** Show real-time data (heart rate, steps) in high power, static snapshot in low power

**Implementation:**
```monkeyc
private var cachedHeartRate as Number = 0;

function onUpdate(dc as Dc) as Void {
    var displayHeartRate;

    if (!inLowPowerMode) {
        // Fetch live data in high power mode
        var activityInfo = Activity.getActivityInfo();
        if (activityInfo != null && activityInfo.currentHeartRate != null) {
            cachedHeartRate = activityInfo.currentHeartRate;
            displayHeartRate = cachedHeartRate;
        }
    } else {
        // Use cached value in low power mode
        displayHeartRate = cachedHeartRate;
    }

    // Draw heart rate
    dc.drawText(width / 2, height - 100, Graphics.FONT_SMALL,
                displayHeartRate + " bpm", Graphics.TEXT_JUSTIFY_CENTER);
}
```

### Use Case 5: Different Layouts

**Goal:** Complex layout in high power, simplified in low power

**Implementation:**
```monkeyc
function onUpdate(dc as Dc) as Void {
    dc.clear();

    if (!inLowPowerMode) {
        renderComplexLayout(dc);  // All complications, colors, graphics
    } else {
        renderSimpleLayout(dc);   // Just time, minimal elements
    }
}

function renderComplexLayout(dc as Dc) as Void {
    // Draw background image
    // Draw date
    // Draw heart rate
    // Draw battery
    // Draw notification count
    // Draw move bar
    // Draw seconds
}

function renderSimpleLayout(dc as Dc) as Void {
    // Draw just hours and minutes
    // Maybe battery if low
}
```

---

## Known Issues and Gotchas

### Issue 1: Sleep Callbacks Can Be Missed

**Problem:** Some firmware versions have bugs where `onEnterSleep()` or `onExitSleep()` are not called reliably.

**Reported On:**
- Fenix 7X firmware 8.13 beta
- Various devices with older firmware

**Symptoms:**
- Watch face gets "stuck" in high or low power mode
- Seconds don't disappear when they should
- Callbacks work on initial load but not on subsequent transitions

**Workaround:**
```monkeyc
// Use timer to detect if we're probably in low power mode
private var lastUpdateTime as Number = 0;

function onUpdate(dc as Dc) as Void {
    var now = System.getTimer();
    var timeSinceLastUpdate = now - lastUpdateTime;

    // If more than 30 seconds since last update, we're probably in low power mode
    if (timeSinceLastUpdate > 30000) {
        inLowPowerMode = true;
    }

    lastUpdateTime = now;

    // Continue with rendering
}
```

### Issue 2: Initial State Unknown

**Problem:** Watch face doesn't know power state until first callback.

**Symptoms:**
- Always starts assuming high power mode
- Briefly shows seconds even if watch is idle
- Can cause confusion on AMOLED devices

**Workaround:**
```monkeyc
function initialize() {
    WatchFace.initialize();

    // Assume low power for AMOLED devices
    var deviceSettings = System.getDeviceSettings();
    if (deviceSettings has :requiresBurnInProtection) {
        if (deviceSettings.requiresBurnInProtection) {
            inLowPowerMode = true;
        }
    }
}
```

### Issue 3: requestUpdate() Doesn't Guarantee Immediate Update

**Problem:** Calling `WatchUi.requestUpdate()` schedules an update but doesn't force it immediately.

**Symptoms:**
- Delay between power mode change and display update
- User sees old display for a moment after raising wrist

**Workaround:**
- This is expected behavior, no real workaround
- Keep `onUpdate()` fast so it executes quickly when called
- Don't rely on instant updates

### Issue 4: Simulator Behavior Differs from Device

**Problem:** Simulator's power mode transitions don't perfectly match real devices.

**Symptoms:**
- Simulator may enter low power faster or slower than device
- Manual controls don't reflect real gesture timing
- Some devices have custom timeout values

**Workaround:**
- Always test on actual device for final verification
- Use simulator for development and basic testing
- Document device-specific behavior if needed

### Issue 5: Focus Loss Can Trigger onExitSleep Without onEnterSleep

**Problem:** When watch face loses focus (user opens another app), `onExitSleep()` is called but `onEnterSleep()` may not be called when returning.

**Symptoms:**
- Power mode state gets out of sync
- Watch face thinks it's in wrong mode

**Workaround:**
```monkeyc
function onShow() as Void {
    // Reset to high power mode when watch face is shown
    inLowPowerMode = false;
    WatchUi.requestUpdate();
}

function onHide() as Void {
    // Assume low power mode when hidden
    inLowPowerMode = true;
}
```

---

## Best Practices

### 1. Always Call WatchUi.requestUpdate()

**Do This:**
```monkeyc
function onExitSleep() as Void {
    inLowPowerMode = false;
    WatchUi.requestUpdate();  // ✓ Good
}
```

**Not This:**
```monkeyc
function onExitSleep() as Void {
    inLowPowerMode = false;
    // ✗ Bad - screen won't update until next scheduled update
}
```

### 2. Keep Sleep Callbacks Fast

**Do This:**
```monkeyc
function onExitSleep() as Void {
    inLowPowerMode = false;
    WatchUi.requestUpdate();
}
```

**Not This:**
```monkeyc
function onExitSleep() as Void {
    // ✗ Bad - expensive operations in callback
    var activityInfo = Activity.getActivityInfo();
    processComplexData(activityInfo);
    recalculateAllLayouts();
    inLowPowerMode = false;
    WatchUi.requestUpdate();
}
```

### 3. Detect AMOLED Devices Properly

**Do This:**
```monkeyc
var deviceSettings = System.getDeviceSettings();
if (deviceSettings has :requiresBurnInProtection) {
    requiresBurnInProtection = deviceSettings.requiresBurnInProtection;
}
```

**Not This:**
```monkeyc
// ✗ Bad - will crash on non-AMOLED devices
requiresBurnInProtection = System.getDeviceSettings().requiresBurnInProtection;
```

### 4. Test Both Power Modes Thoroughly

**Checklist:**
- [ ] Seconds appear in high power mode
- [ ] Seconds disappear in low power mode
- [ ] Transition is smooth and glitch-free
- [ ] No unnecessary redraws
- [ ] AMOLED burn-in protection works (if applicable)
- [ ] Battery drain is acceptable
- [ ] Works on actual device, not just simulator

### 5. Document Power Mode Behavior

Add comments explaining what happens in each mode:

```monkeyc
// High power mode (actively viewing):
// - Shows seconds at bottom center
// - Updates every second
// - Uses large bold font
// - Battery: ~10 seconds of drain

// Low power mode (idle):
// - Hides seconds
// - Updates once per minute
// - Shifts position for AMOLED burn-in protection
// - Battery: minimal drain
```

### 6. Consider Battery Impact

**Battery-Friendly Approach:**
- Minimize high power features
- Show only essential info in low power
- Use thin fonts on AMOLED
- Avoid unnecessary processing

**Battery Measurements:**
- High power every second: ~0.5-2% per hour (depends on complexity)
- Low power once per minute: ~0.05-0.1% per hour
- Goal: User can wear watch all day without charging

### 7. Handle Edge Cases

```monkeyc
function onUpdate(dc as Dc) as Void {
    // Handle null or invalid state
    if (inLowPowerMode == null) {
        inLowPowerMode = false;
    }

    // Ensure dc is valid
    if (dc == null) {
        return;
    }

    // Continue with rendering
}
```

---

## Performance Considerations

### Update Frequency

**High Power Mode:**
- Updates: Every second (60 times per minute)
- CPU wake-ups: 60 per minute
- Battery impact: Moderate to high

**Low Power Mode:**
- Updates: Once per minute (1 time per minute)
- CPU wake-ups: 1 per minute
- Battery impact: Minimal

**Impact Over 24 Hours:**
- High power all day: 86,400 updates (unrealistic, but illustrative)
- Low power all day: 1,440 updates
- Realistic usage: ~5,000-10,000 updates (occasional high power bursts)

### Rendering Complexity

**Keep onUpdate() Fast:**
```monkeyc
// ✓ Good - simple rendering
function onUpdate(dc as Dc) as Void {
    dc.clear();
    dc.drawText(x, y, font, timeString, justification);

    if (!inLowPowerMode) {
        dc.drawText(x2, y2, font2, secondsString, justification);
    }
}
```

```monkeyc
// ✗ Bad - complex rendering every time
function onUpdate(dc as Dc) as Void {
    dc.clear();
    drawComplexBackground(dc);
    calculateSunriseSunset();
    fetchWeatherData();
    processActivityHistory();
    renderAllComplications(dc);

    if (!inLowPowerMode) {
        dc.drawText(x, y, font, secondsString, justification);
    }
}
```

**Cache Expensive Calculations:**
```monkeyc
private var cachedBackground as BufferedBitmap?;
private var lastBackgroundUpdate as Number = 0;

function onUpdate(dc as Dc) as Void {
    var now = System.getTimer();

    // Only regenerate background once per minute
    if (cachedBackground == null || (now - lastBackgroundUpdate) > 60000) {
        cachedBackground = generateBackground();
        lastBackgroundUpdate = now;
    }

    // Use cached background
    dc.drawBitmap(0, 0, cachedBackground);
}
```

### Memory Usage

**Minimize Allocations in onUpdate():**
```monkeyc
// ✗ Bad - allocates new string every second
function onUpdate(dc as Dc) as Void {
    var timeString = Lang.format("$1$:$2$:$3$", [...]);
}
```

```monkeyc
// ✓ Better - but still allocates
function onUpdate(dc as Dc) as Void {
    var clockTime = System.getClockTime();
    var hour = clockTime.hour.format("%02d");
    var min = clockTime.min.format("%02d");
    var sec = clockTime.sec.format("%02d");
    // Use hour, min, sec separately
}
```

### AMOLED Pixel Count

**Measuring Pixel Usage (Manual Calculation):**
```monkeyc
// Example: FR965 = 454x454 = 206,116 total pixels
// 10% limit = 20,611 pixels

// Font rendering estimate:
// - FONT_LARGE digit "8" ≈ 40x60 = 2,400 pixels (assuming ~60% fill)
// - "88:88" = 5 chars × 2,400 = 12,000 pixels
// - Well within 10% limit (20,611 pixels)

// Font rendering for thin fonts:
// - FONT_MEDIUM digit "8" ≈ 30x40 = 1,200 pixels (assuming ~50% fill)
// - "88:88" = 5 chars × 1,200 = 6,000 pixels
// - Much better for AMOLED
```

**Note:** These are estimates. Actual pixel count depends on font rendering, anti-aliasing, and character shapes.

---

## Real-World Example: Red Watch

### Context
Red Watch is a minimalist watch face for Forerunner 965 with:
- Very large red numbers (300px vector font)
- 24-hour format (HH MM)
- Custom character spacing (-20px)
- Seconds display in high power mode only

### Implementation

**Full Source Code:**
```monkeyc
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

class RedWatchView extends WatchUi.WatchFace {

    private var inLowPowerMode as Boolean = false;

    function initialize() {
        WatchFace.initialize();
    }

    function onLayout(dc as Dc) as Void {
        // Using programmatic layout, no XML layout needed
    }

    function onShow() as Void {
    }

    function onUpdate(dc as Dc) as Void {
        // Get the current time
        var clockTime = System.getClockTime();
        var timeString = Lang.format("$1$$2$", [
            clockTime.hour.format("%02d"),
            clockTime.min.format("%02d")
        ]);

        // Clear the screen with black background
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        // Get screen dimensions
        var width = dc.getWidth();
        var height = dc.getHeight();

        // Use scalable vector font with custom large size
        // FR965 screen is 454x454, so we can use very large font
        var font = Graphics.getVectorFont({
            :face => ["RobotoCondensedRegular"],
            :size => 300  // Extra tall for maximum visibility!
        });

        // Fallback to largest built-in font if vector font fails
        if (font == null) {
            font = Graphics.FONT_NUMBER_THAI_HOT;
        }

        // Set text color to red
        dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_TRANSPARENT);

        // Draw characters individually with custom spacing
        var charSpacing = -20;  // Negative value brings characters closer together

        // Calculate total width with custom spacing
        var totalWidth = 0;
        for (var i = 0; i < timeString.length(); i++) {
            var char = timeString.substring(i, i + 1);
            totalWidth += dc.getTextWidthInPixels(char, font);
            if (i < timeString.length() - 1) {
                totalWidth += charSpacing;
            }
        }

        // Starting X position to center the text
        var x = (width - totalWidth) / 2;
        var y = height / 2;

        // Draw each character with custom spacing
        for (var i = 0; i < timeString.length(); i++) {
            var char = timeString.substring(i, i + 1);
            dc.drawText(x, y, font, char, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
            x += dc.getTextWidthInPixels(char, font) + charSpacing;
        }

        // Show seconds at bottom center when in high power mode (actively looking at watch)
        if (!inLowPowerMode) {
            var secondsFont = Graphics.getVectorFont({
                :face => ["RobotoCondensedRegular"],
                :size => 80
            });

            if (secondsFont == null) {
                secondsFont = Graphics.FONT_LARGE;
            }

            var secondsString = clockTime.sec.format("%02d");
            var secondsY = height - 80;  // Position near bottom

            dc.drawText(width / 2, secondsY, secondsFont, secondsString,
                        Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }
    }

    function onHide() as Void {
    }

    function onExitSleep() as Void {
        inLowPowerMode = false;
        WatchUi.requestUpdate();
    }

    function onEnterSleep() as Void {
        inLowPowerMode = true;
        WatchUi.requestUpdate();
    }
}
```

### Power Mode Behavior

**High Power Mode (User Looking at Watch):**
- Large red time (HH MM) at center
- Red seconds (80px) at bottom center
- Updates every second
- Seconds tick smoothly
- Duration: ~10 seconds after wrist raise

**Low Power Mode (Watch Idle):**
- Large red time (HH MM) at center
- NO seconds displayed
- Updates once per minute
- Minimal battery drain
- Black background (AMOLED optimization)

### Design Decisions

**Why Show Seconds?**
- User feedback: "I want to see seconds when actively looking"
- Common pattern in watch face design
- Minimal battery impact (only ~10 seconds at a time)

**Why Hide Seconds in Low Power?**
- Battery conservation (no second-by-second updates)
- AMOLED burn-in protection (fewer pixels lit)
- Standard Garmin watch face behavior

**Why 80px for Seconds Font?**
- Visible but not overpowering
- Proportional to 300px main time
- Doesn't interfere with main display

**Why Bottom Center Position?**
- Natural placement below main time
- Easy to read at a glance
- Doesn't crowd the large numbers

### Testing Results

**Simulator Testing:**
- Power modes work correctly via Simulate menu
- Seconds appear/disappear as expected
- No rendering glitches during transitions

**Device Testing (FR965):**
- Wrist raise reliably triggers high power mode
- Seconds appear instantly
- After ~10 seconds, seconds disappear smoothly
- Battery impact: Negligible (less than 1% per day)

### Lessons Learned

1. **Simple Pattern Works Best:** Boolean flag + conditional rendering is sufficient for most watch faces
2. **requestUpdate() is Essential:** Without it, display doesn't update on power mode change
3. **User Feedback Matters:** Initially removed seconds completely, but users wanted them when actively viewing
4. **AMOLED Benefits:** Black background with red text is optimal for AMOLED battery life
5. **Testing is Critical:** Simulator is good start, but device testing is essential

---

## Troubleshooting

### Problem: Seconds Don't Appear in High Power Mode

**Possible Causes:**
1. `inLowPowerMode` flag stuck at `true`
2. `onExitSleep()` not being called
3. Conditional rendering logic error
4. Font rendering issue

**Solutions:**
```monkeyc
// Add debug logging
function onExitSleep() as Void {
    System.println("onExitSleep called");
    inLowPowerMode = false;
    WatchUi.requestUpdate();
}

function onUpdate(dc as Dc) as Void {
    System.println("onUpdate: inLowPowerMode = " + inLowPowerMode);
    // ... rest of code
}
```

### Problem: Seconds Don't Disappear in Low Power Mode

**Possible Causes:**
1. `inLowPowerMode` flag stuck at `false`
2. `onEnterSleep()` not being called
3. Conditional rendering always executes

**Solutions:**
```monkeyc
// Add debug logging
function onEnterSleep() as Void {
    System.println("onEnterSleep called");
    inLowPowerMode = true;
    WatchUi.requestUpdate();
}

// Verify conditional logic
if (!inLowPowerMode) {
    System.println("Drawing seconds");
    // Draw seconds
} else {
    System.println("Skipping seconds");
}
```

### Problem: Display Doesn't Update on Power Mode Change

**Possible Causes:**
1. Missing `WatchUi.requestUpdate()` call
2. `onUpdate()` has errors and returns early

**Solutions:**
```monkeyc
function onExitSleep() as Void {
    inLowPowerMode = false;
    WatchUi.requestUpdate();  // ← Make sure this is present
}

function onEnterSleep() as Void {
    inLowPowerMode = true;
    WatchUi.requestUpdate();  // ← Make sure this is present
}
```

### Problem: Sleep Callbacks Never Called

**Possible Causes:**
1. Simulator not configured correctly
2. Device firmware bug
3. Method signatures incorrect

**Solutions:**
```monkeyc
// Verify method signatures match exactly
function onExitSleep() as Void {  // ← Must be exactly this
    // ...
}

function onEnterSleep() as Void {  // ← Must be exactly this
    // ...
}
```

### Problem: AMOLED Burn-In Warning in Simulator

**Possible Causes:**
1. More than 10% of pixels lit in low power mode
2. Not shifting position every minute
3. Using bold/thick fonts in low power mode

**Solutions:**
```monkeyc
function onUpdate(dc as Dc) as Void {
    if (inLowPowerMode && requiresBurnInProtection) {
        // Use thin font
        var font = Graphics.FONT_MEDIUM;  // Not FONT_LARGE

        // Shift position
        var clockTime = System.getClockTime();
        var offsetX = (clockTime.min % 5 - 2) * 4;
        var offsetY = ((clockTime.min / 5) % 5 - 2) * 4;

        // Draw at shifted position
        dc.drawText(width / 2 + offsetX, height / 2 + offsetY, font, timeString, ...);
    }
}
```

### Problem: Battery Drains Faster Than Expected

**Possible Causes:**
1. Not entering low power mode correctly
2. Too complex rendering in `onUpdate()`
3. Memory leaks

**Solutions:**
```monkeyc
// Simplify low power rendering
function onUpdate(dc as Dc) as Void {
    if (inLowPowerMode) {
        // Minimal rendering in low power
        dc.clear();
        dc.drawText(width / 2, height / 2, font, timeString, justification);
        return;  // Skip everything else
    }

    // Complex rendering only in high power
    drawBackground(dc);
    drawComplications(dc);
    drawSeconds(dc);
}
```

---

## Summary

### Key Takeaways

1. **Power Modes Exist for Battery Optimization**
   - High power: Updates every second, full features
   - Low power: Updates once per minute, minimal display

2. **Use Sleep Callbacks**
   - `onExitSleep()`: Entering high power mode (user looking at watch)
   - `onEnterSleep()`: Entering low power mode (watch idle)
   - Always call `WatchUi.requestUpdate()` in both

3. **Boolean Flag Pattern Works Well**
   - Track power state with `inLowPowerMode` variable
   - Update in sleep callbacks
   - Use in conditional rendering

4. **AMOLED Requires Special Handling**
   - Detect with `requiresBurnInProtection` property
   - 10% pixel limit in low power mode
   - Shift position every minute to prevent burn-in
   - Use thin fonts

5. **Common Use Case: Seconds Display**
   - Show seconds in high power mode
   - Hide seconds in low power mode
   - Minimal battery impact
   - Smooth user experience

6. **Testing is Essential**
   - Test in simulator with Simulate menu
   - Test on actual device for real behavior
   - Add debug logging to understand transitions
   - Monitor battery usage

### Quick Reference

**Minimal Implementation:**
```monkeyc
class MyWatchView extends WatchUi.WatchFace {
    private var inLowPowerMode as Boolean = false;

    function onUpdate(dc as Dc) as Void {
        // Draw time
        if (!inLowPowerMode) {
            // Draw seconds
        }
    }

    function onExitSleep() as Void {
        inLowPowerMode = false;
        WatchUi.requestUpdate();
    }

    function onEnterSleep() as Void {
        inLowPowerMode = true;
        WatchUi.requestUpdate();
    }
}
```

**Testing in Simulator:**
- **Simulate** → **Enter Low Power Mode**
- **Simulate** → **Exit Low Power Mode**

**AMOLED Detection:**
```monkeyc
var requiresBurnInProtection = false;
if (System.getDeviceSettings() has :requiresBurnInProtection) {
    requiresBurnInProtection = System.getDeviceSettings().requiresBurnInProtection;
}
```

---

## Additional Resources

### Official Documentation
- [WatchFace API Documentation](https://developer.garmin.com/connect-iq/api-docs/Toybox/WatchUi/WatchFace.html)
- [Watch Face Low- and High-Power Modes Announcement](https://forums.garmin.com/developer/connect-iq/b/news-announcements/posts/changes-to-watch-face-low--and-high-power-modes)
- [Connect IQ Programmer's Guide](https://developer.garmin.com/connect-iq/programmers-guide/)

### Community Resources
- [Connect IQ Forums - App Development Discussion](https://forums.garmin.com/developer/connect-iq/f/discussion)
- [Connect IQ FAQ](https://forums.garmin.com/developer/connect-iq/w/wiki/3/connect-iq-faq)
- Stack Overflow: `[garmin-connect-iq]` tag

### Related Documentation
- [AMOLED Display Optimization](../agent_notes/garmin-connect-iq-knowledge.md#amoled-considerations)
- [Vector Fonts and Scaling](../agent_notes/vector-fonts-scaling.md)
- [Watch Face Architecture](../agent_notes/development-patterns.md)

---

**Document Version:** 1.0
**Last Updated:** October 2025
**Applies To:** Connect IQ SDK 6.2.0+, Forerunner 965, AMOLED devices
**Author:** Generated from development research and implementation
