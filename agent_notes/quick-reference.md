# Garmin Connect IQ Quick Reference

## 30-Second Overview

**What**: Connect IQ = Garmin's platform for custom watch faces and apps
**Language**: Monkey C (Java-like, object-oriented)
**IDE**: Visual Studio Code + Monkey C extension
**Deploy**: Copy .prg file to watch via USB
**Target**: Forerunner 965 = device ID `fr965`, AMOLED 454x454

## Essential Links

```
SDK:     https://developer.garmin.com/connect-iq/sdk/
API:     https://developer.garmin.com/connect-iq/api-docs/
Forums:  https://forums.garmin.com/developer/connect-iq/
Store:   https://apps.garmin.com/
```

## Prerequisites Checklist

- [ ] Visual Studio Code
- [ ] Java JDK 11+
- [ ] Garmin Connect IQ SDK Manager
- [ ] Monkey C Extension (VS Code)
- [ ] Developer key (auto-generated)

## Minimal Watch Face (Copy-Paste Ready)

### Directory Structure
```
my-watch/
├── manifest.xml
├── monkey.jungle
├── source/
│   ├── MyApp.mc
│   └── MyView.mc
└── resources/strings/strings.xml
```

### manifest.xml
```xml
<?xml version="1.0"?>
<iq:manifest version="3" xmlns:iq="http://www.garmin.com/xml/connectiq">
  <iq:application
    id="XXXXXXXX-XXXX-XXXX-XXXX-XXXXXXXXXXXX"
    type="watchface"
    name="@Strings.AppName"
    entry="MyApp"
    launcherIcon="@Drawables.LauncherIcon"
    minApiLevel="4.0.0">
    <iq:products>
      <iq:product id="fr965"/>
    </iq:products>
    <iq:permissions/>
    <iq:languages><iq:language>eng</iq:language></iq:languages>
  </iq:application>
</iq:manifest>
```

### monkey.jungle
```
project.manifest = manifest.xml
base.sourcePath = source
base.resourcePath = resources
```

### strings.xml
```xml
<?xml version="1.0" encoding="utf-8"?>
<strings>
    <string id="AppName">My Watch</string>
</strings>
```

### MyApp.mc
```monkeyc
import Toybox.Application;
import Toybox.WatchUi;

class MyApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }
    function getInitialView() {
        return [ new MyView() ];
    }
}
```

### MyView.mc
```monkeyc
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

class MyView extends WatchUi.WatchFace {
    function initialize() {
        WatchFace.initialize();
    }

    function onUpdate(dc) {
        var time = System.getClockTime();
        var timeStr = Lang.format("$1$:$2$", [
            time.hour.format("%02d"),
            time.min.format("%02d")
        ]);

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            dc.getWidth() / 2,
            dc.getHeight() / 2,
            Graphics.FONT_LARGE,
            timeStr,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );
    }
}
```

## Build & Deploy Commands

### VS Code
```
Ctrl+Shift+P (Mac: Cmd+Shift+P)
→ "Monkey C: Build for Device"
→ Select "fr965"
→ .prg file created in bin/
```

### Command Line
```bash
monkeyc -d fr965 -f monkey.jungle -o bin/output.prg -y ~/developer_key
```

### Install on Watch
```bash
# Mac
cp bin/output.prg /Volumes/GARMIN/APPS/

# Windows
copy bin\output.prg E:\GARMIN\APPS\

# Then eject watch safely
```

## Common Code Snippets

### Get Current Time
```monkeyc
var time = System.getClockTime();
var hour = time.hour;    // 0-23
var min = time.min;      // 0-59
var sec = time.sec;      // 0-59
```

### Format Time (24-hour)
```monkeyc
var timeStr = Lang.format("$1$:$2$", [
    time.hour.format("%02d"),
    time.min.format("%02d")
]);
```

### Format Time (12-hour)
```monkeyc
var hour = time.hour % 12;
if (hour == 0) { hour = 12; }
var ampm = time.hour < 12 ? "AM" : "PM";
var timeStr = Lang.format("$1$:$2$ $3$", [hour, time.min.format("%02d"), ampm]);
```

### Get Screen Size
```monkeyc
var width = dc.getWidth();
var height = dc.getHeight();
```

### Draw Text (Centered)
```monkeyc
dc.drawText(
    dc.getWidth() / 2,
    dc.getHeight() / 2,
    Graphics.FONT_LARGE,
    "Text",
    Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
);
```

### Set Colors
```monkeyc
dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_BLACK);
// First = foreground, Second = background
```

### Clear Screen
```monkeyc
dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
dc.clear();
```

### Get Text Size
```monkeyc
var width = dc.getTextWidthInPixels(text, font);
var height = dc.getFontHeight(font);
```

## Common Imports

```monkeyc
import Toybox.Application;      // AppBase
import Toybox.Graphics;         // Drawing, colors, fonts
import Toybox.Lang;             // String formatting
import Toybox.System;           // Clock, device info
import Toybox.WatchUi;          // WatchFace, Views
import Toybox.Time;             // Date/time utilities
import Toybox.ActivityMonitor;  // Steps, calories
import Toybox.Activity;         // Heart rate, GPS
```

## Font Reference

### Number Fonts (Largest → Smallest)
```monkeyc
Graphics.FONT_NUMBER_THAI_HOT   // Largest
Graphics.FONT_NUMBER_HOT
Graphics.FONT_NUMBER_MEDIUM
Graphics.FONT_NUMBER_MILD       // Smallest
```

### Text Fonts (Largest → Smallest)
```monkeyc
Graphics.FONT_LARGE
Graphics.FONT_MEDIUM
Graphics.FONT_SMALL
Graphics.FONT_TINY
Graphics.FONT_XTINY
```

## Color Constants

```monkeyc
Graphics.COLOR_BLACK
Graphics.COLOR_WHITE
Graphics.COLOR_RED
Graphics.COLOR_GREEN
Graphics.COLOR_BLUE
Graphics.COLOR_YELLOW
Graphics.COLOR_ORANGE
Graphics.COLOR_PURPLE
Graphics.COLOR_PINK
Graphics.COLOR_LT_GRAY
Graphics.COLOR_DK_GRAY
Graphics.COLOR_TRANSPARENT
```

## Text Justification

```monkeyc
Graphics.TEXT_JUSTIFY_LEFT
Graphics.TEXT_JUSTIFY_CENTER
Graphics.TEXT_JUSTIFY_RIGHT
Graphics.TEXT_JUSTIFY_VCENTER

// Combine with |
Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
```

## Power Management

```monkeyc
class MyView extends WatchUi.WatchFace {
    private var _isInLowPowerMode = false;

    function onEnterSleep() {
        _isInLowPowerMode = true;
    }

    function onExitSleep() {
        _isInLowPowerMode = false;
    }

    function onUpdate(dc) {
        if (_isInLowPowerMode) {
            // Simple display, no seconds
        } else {
            // Full display with seconds
        }
    }
}
```

## Device Info

```monkeyc
// Battery
var stats = System.getSystemStats();
var battery = stats.battery;  // 0.0 - 100.0

// Steps
var info = ActivityMonitor.getInfo();
var steps = info.steps;

// Heart Rate
var actInfo = Activity.getActivityInfo();
var hr = actInfo.currentHeartRate;  // May be null

// Screen dimensions
var width = dc.getWidth();   // 454 for FR965
var height = dc.getHeight(); // 454 for FR965
```

## Common Device IDs

```
fr965   = Forerunner 965
fr955   = Forerunner 955
fr265   = Forerunner 265
fr255   = Forerunner 255
fenix7  = Fenix 7
fenix7x = Fenix 7X
venu3   = Venu 3
epix2   = Epix Gen 2
```

## Troubleshooting

| Problem | Solution |
|---------|----------|
| Watch face doesn't appear | Copy to APPS folder (not APPS/LOGS), restart watch |
| Invalid PRG error | Rebuild with correct device ID |
| Build fails | Check manifest.xml syntax, verify SDK installed |
| Simulator won't launch | Update SDK, check Java installation |
| Battery drains fast | Remove seconds, use black background (AMOLED) |
| Text cut off | Check text width before drawing |

## FR965 Specific

- **Display**: AMOLED, 454x454 pixels, 1.4" diameter
- **Device ID**: `fr965`
- **API Level**: 4.0.0+ recommended
- **Battery tip**: Use black background (AMOLED saves power)
- **Released**: March 2023
- **Memory**: Limited, avoid heavy allocations
- **Connect IQ**: Version 6.x supported

## Performance Tips

✓ Cache values in onLayout(), not onUpdate()
✓ Use black background on AMOLED
✓ No seconds in low-power mode
✓ Minimal string operations
✓ Reuse objects, avoid allocations
✓ Keep onUpdate() fast
✗ Don't show seconds constantly
✗ Don't allocate in onUpdate()
✗ Don't do heavy calculations on every update

## Testing Checklist

- [ ] Test in simulator
- [ ] Test on actual FR965
- [ ] Test low-power mode (wait 8+ seconds)
- [ ] Test high-power mode (wrist raise)
- [ ] Test all digit combinations (88:88)
- [ ] Monitor battery for 2+ hours
- [ ] Test in bright light
- [ ] Test in darkness

## VS Code Commands

```
Ctrl+Shift+P / Cmd+Shift+P

Monkey C: New Project
Monkey C: Build
Monkey C: Build for Device
Monkey C: Run
Monkey C: Edit Products
Monkey C: Generate Developer Key
```

## File Paths

```bash
# SDK (Mac)
~/Library/Application Support/Garmin/ConnectIQ/

# SDK (Windows)
C:\Garmin\ConnectIQ\

# Watch when connected (Mac)
/Volumes/GARMIN/APPS/

# Watch when connected (Windows)
E:\GARMIN\APPS\
```

## One-Liners

```monkeyc
// Current time as string
Lang.format("$1$:$2$", [System.getClockTime().hour.format("%02d"), System.getClockTime().min.format("%02d")])

// Screen center coordinates
[dc.getWidth() / 2, dc.getHeight() / 2]

// Battery percentage
System.getSystemStats().battery.format("%.0f") + "%"

// Current steps
ActivityMonitor.getInfo().steps.toString()

// Is AMOLED device (FR965)
System.getDeviceSettings().screenShape == System.SCREEN_SHAPE_ROUND
```

## Project Generation Shortcut

```bash
mkdir -p mywatch/source mywatch/resources/strings
cd mywatch

cat > manifest.xml << 'EOF'
<?xml version="1.0"?>
<iq:manifest version="3" xmlns:iq="http://www.garmin.com/xml/connectiq">
  <iq:application id="XXXXXXXX" type="watchface" name="@Strings.AppName" entry="MyApp" minApiLevel="4.0.0">
    <iq:products><iq:product id="fr965"/></iq:products>
    <iq:permissions/>
    <iq:languages><iq:language>eng</iq:language></iq:languages>
  </iq:application>
</iq:manifest>
EOF

cat > monkey.jungle << 'EOF'
project.manifest = manifest.xml
base.sourcePath = source
base.resourcePath = resources
EOF

cat > resources/strings/strings.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<strings><string id="AppName">My Watch</string></strings>
EOF

# Then create source/*.mc files
code .
```

## Remember

1. **AMOLED = Black background** (saves battery on FR965)
2. **24-hour is native** (no conversion needed)
3. **Seconds = Battery drain** (only show in high-power mode)
4. **Test on device** (simulator doesn't catch everything)
5. **UUID must be unique** (generate new for each project)
6. **API 4.0.0 is safe** (works on all modern devices)
7. **Device ID is fr965** (lowercase, no dashes)
8. **APPS folder only** (not APPS/LOGS or APPS/DATA)
9. **Safely eject** (don't just unplug USB)
10. **Restart watch** (if face doesn't appear)

## Getting Help

1. Official API docs (most accurate)
2. Garmin forums (community help)
3. GitHub examples (real code)
4. Stack Overflow (common issues)
5. Tutorial blogs (learning material)

## Next Steps After "Hello World"

1. Add date display
2. Add battery indicator
3. Add step count
4. Add heart rate
5. Add settings/configuration
6. Support multiple devices
7. Polish with icons
8. Submit to Connect IQ Store

---

**Last Updated**: January 2025
**SDK Version**: 7.x
**Connect IQ**: 6.x
**Target Device**: Forerunner 965
