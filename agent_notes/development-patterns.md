# Garmin Connect IQ Development Patterns

## Watch Face Development Workflow

### Recommended Development Flow
1. Research and planning
2. Create project structure (manifest, jungle, source)
3. Implement minimal viable watch face
4. Test in simulator
5. Refine design and layout
6. Test on actual device
7. Optimize for battery
8. Document installation
9. Sideload or publish

### Quick Start Template

This is the absolute minimum for a working watch face:

**Directory structure:**
```
my-watchface/
├── manifest.xml
├── monkey.jungle
├── source/
│   ├── MyApp.mc
│   └── MyView.mc
└── resources/
    └── strings/
        └── strings.xml
```

**manifest.xml:**
```xml
<?xml version="1.0"?>
<iq:manifest version="3" xmlns:iq="http://www.garmin.com/xml/connectiq">
  <iq:application
    id="<generate-uuid>"
    type="watchface"
    name="@Strings.AppName"
    entry="MyApp"
    launcherIcon="@Drawables.LauncherIcon"
    minApiLevel="4.0.0">
    <iq:products>
      <iq:product id="fr965"/>
    </iq:products>
    <iq:permissions/>
    <iq:languages>
      <iq:language>eng</iq:language>
    </iq:languages>
  </iq:application>
</iq:manifest>
```

**monkey.jungle:**
```
project.manifest = manifest.xml
base.sourcePath = source
base.resourcePath = resources
```

**strings.xml:**
```xml
<?xml version="1.0" encoding="utf-8"?>
<strings>
    <string id="AppName">My Watch</string>
</strings>
```

**MyApp.mc:**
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

**MyView.mc:**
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

## Layout Patterns

### Programmatic Layout (Used in Red Watch)

**Advantages:**
- No XML to manage
- Full programmatic control
- Easy to calculate dynamic positioning
- Good for simple designs

**Pattern:**
```monkeyc
function onUpdate(dc as Dc) as Void {
    // 1. Clear background
    dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
    dc.clear();

    // 2. Get screen dimensions
    var width = dc.getWidth();
    var height = dc.getHeight();

    // 3. Prepare content
    var time = System.getClockTime();
    var timeString = Lang.format("$1$:$2$", [
        time.hour.format("%02d"),
        time.min.format("%02d")
    ]);

    // 4. Set drawing attributes
    dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_TRANSPARENT);
    var font = Graphics.FONT_NUMBER_THAI_HOT;

    // 5. Calculate positioning
    var textWidth = dc.getTextWidthInPixels(timeString, font);
    var textHeight = dc.getFontHeight(font);
    var x = (width - textWidth) / 2;
    var y = (height - textHeight) / 2;

    // 6. Draw
    dc.drawText(x, y, font, timeString, Graphics.TEXT_JUSTIFY_LEFT);
}
```

### XML Layout Pattern

**Advantages:**
- Separates UI from logic
- Can use Garmin's layout system
- Better for complex layouts
- Supports device-specific layouts

**layout.xml:**
```xml
<layout id="WatchFace">
    <label id="TimeLabel"
           x="center"
           y="center"
           font="Gfx.FONT_NUMBER_HOT"
           justification="Gfx.TEXT_JUSTIFY_CENTER"
           color="Gfx.COLOR_WHITE" />
</layout>
```

**Code:**
```monkeyc
function onLayout(dc) {
    setLayout(Rez.Layouts.WatchFace(dc));
}

function onUpdate(dc) {
    var time = System.getClockTime();
    var timeStr = Lang.format("$1$:$2$", [
        time.hour.format("%02d"),
        time.min.format("%02d")
    ]);

    var view = View.findDrawableById("TimeLabel");
    view.setText(timeStr);

    View.onUpdate(dc);
}
```

## Text Centering Patterns

### Horizontal + Vertical Center
```monkeyc
// Method 1: Using justification flags
dc.drawText(
    dc.getWidth() / 2,
    dc.getHeight() / 2,
    font,
    text,
    Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
);

// Method 2: Manual calculation
var textWidth = dc.getTextWidthInPixels(text, font);
var textHeight = dc.getFontHeight(font);
var x = (dc.getWidth() - textWidth) / 2;
var y = (dc.getHeight() - textHeight) / 2;
dc.drawText(x, y, font, text, Graphics.TEXT_JUSTIFY_LEFT);
```

### Multiple Lines Centered
```monkeyc
var centerX = dc.getWidth() / 2;
var centerY = dc.getHeight() / 2;
var lineHeight = dc.getFontHeight(font);

dc.drawText(
    centerX,
    centerY - lineHeight,
    font,
    "Line 1",
    Graphics.TEXT_JUSTIFY_CENTER
);

dc.drawText(
    centerX,
    centerY,
    font,
    "Line 2",
    Graphics.TEXT_JUSTIFY_CENTER
);
```

## Color and Style Patterns

### AMOLED-Optimized (FR965)
```monkeyc
// Black background saves battery on AMOLED
dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
dc.clear();

// Bright accent color for visibility
dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_TRANSPARENT);
```

### Multi-Color Display
```monkeyc
function onUpdate(dc) {
    dc.clear();

    // Draw time in red
    dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_TRANSPARENT);
    dc.drawText(x1, y1, font, timeStr, justification);

    // Draw date in white
    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
    dc.drawText(x2, y2, smallFont, dateStr, justification);

    // Draw battery indicator in green/yellow/red
    var batteryColor = battery > 50 ? Graphics.COLOR_GREEN :
                       battery > 20 ? Graphics.COLOR_YELLOW :
                       Graphics.COLOR_RED;
    dc.setColor(batteryColor, Graphics.COLOR_TRANSPARENT);
    dc.drawText(x3, y3, tinyFont, battery + "%", justification);
}
```

## Time Formatting Patterns

### 24-Hour Format
```monkeyc
var time = System.getClockTime();
var timeStr = Lang.format("$1$:$2$", [
    time.hour.format("%02d"),      // 00-23
    time.min.format("%02d")        // 00-59
]);
// Result: "14:30", "09:05", "00:00"
```

### 12-Hour Format
```monkeyc
var time = System.getClockTime();
var hour = time.hour % 12;
if (hour == 0) { hour = 12; }
var ampm = time.hour < 12 ? "AM" : "PM";

var timeStr = Lang.format("$1$:$2$ $3$", [
    hour,                          // 1-12
    time.min.format("%02d"),       // 00-59
    ampm
]);
// Result: "2:30 PM", "12:05 AM"
```

### With Seconds
```monkeyc
var time = System.getClockTime();
var timeStr = Lang.format("$1$:$2$:$3$", [
    time.hour.format("%02d"),
    time.min.format("%02d"),
    time.sec.format("%02d")
]);
// Result: "14:30:45"
```

### Date Patterns
```monkeyc
var now = Time.now();
var info = Gregorian.info(now, Time.FORMAT_MEDIUM);

// Basic date
var dateStr = Lang.format("$1$/$2$/$3$", [
    info.month,
    info.day,
    info.year
]);
// Result: "3/15/2025"

// Day of week
var days = ["", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
var dayStr = days[info.day_of_week];
// Result: "Sat"

// Month name
var months = ["", "Jan", "Feb", "Mar", "Apr", "May", "Jun",
              "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
var monthStr = months[info.month];
// Result: "Mar"
```

## Device Info Patterns

### Battery Status
```monkeyc
var stats = System.getSystemStats();
var battery = stats.battery;  // 0.0 - 100.0
var batteryStr = battery.format("%.0f") + "%";
```

### Step Count
```monkeyc
var info = ActivityMonitor.getInfo();
var steps = info.steps;
var stepGoal = info.stepGoal;
var stepStr = steps.toString() + " / " + stepGoal.toString();
```

### Heart Rate
```monkeyc
var info = Activity.getActivityInfo();
if (info.currentHeartRate != null) {
    var hr = info.currentHeartRate;
    var hrStr = hr.toString() + " bpm";
}
```

### Notifications
```monkeyc
var settings = System.getDeviceSettings();
var notifCount = settings.notificationCount;
if (notifCount > 0) {
    var notifStr = notifCount.toString() + " new";
}
```

## Performance Patterns

### Caching Computed Values
```monkeyc
class MyView extends WatchUi.WatchFace {
    private var _centerX;
    private var _centerY;
    private var _font;

    function onLayout(dc) {
        // Cache values that don't change
        _centerX = dc.getWidth() / 2;
        _centerY = dc.getHeight() / 2;
        _font = Graphics.FONT_NUMBER_THAI_HOT;
    }

    function onUpdate(dc) {
        // Use cached values
        var time = System.getClockTime();
        var timeStr = Lang.format("$1$:$2$", [
            time.hour.format("%02d"),
            time.min.format("%02d")
        ]);

        dc.clear();
        dc.drawText(_centerX, _centerY, _font, timeStr,
                    Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }
}
```

### Conditional Rendering
```monkeyc
function onUpdate(dc) {
    // Always show time
    drawTime(dc);

    // Only show seconds in high-power mode
    if (!_isInLowPowerMode) {
        drawSeconds(dc);
    }
}

function onEnterSleep() {
    _isInLowPowerMode = true;
}

function onExitSleep() {
    _isInLowPowerMode = false;
}
```

### Minimal Redraws
```monkeyc
function onUpdate(dc) {
    var time = System.getClockTime();

    // Only update if minute changed
    if (time.min != _lastMinute) {
        dc.clear();
        drawTime(dc);
        _lastMinute = time.min;
    }

    // Always update seconds in high-power mode
    if (!_isInLowPowerMode) {
        drawSeconds(dc);
    }
}
```

## Font Selection Patterns

### Largest Readable Font
```monkeyc
// Try fonts from largest to smallest until one fits
var fonts = [
    Graphics.FONT_NUMBER_THAI_HOT,
    Graphics.FONT_NUMBER_HOT,
    Graphics.FONT_NUMBER_MEDIUM,
    Graphics.FONT_NUMBER_MILD
];

var selectedFont = null;
var maxWidth = dc.getWidth() * 0.9;  // 90% of screen

for (var i = 0; i < fonts.size(); i++) {
    var width = dc.getTextWidthInPixels(text, fonts[i]);
    if (width <= maxWidth) {
        selectedFont = fonts[i];
        break;
    }
}
```

### Dynamic Font Sizing
```monkeyc
function selectFont(text, dc) {
    var width = dc.getWidth();
    var testWidth = dc.getTextWidthInPixels(text, Graphics.FONT_NUMBER_THAI_HOT);

    if (testWidth <= width * 0.95) {
        return Graphics.FONT_NUMBER_THAI_HOT;
    } else if (testWidth <= width * 0.85) {
        return Graphics.FONT_NUMBER_HOT;
    } else {
        return Graphics.FONT_NUMBER_MEDIUM;
    }
}
```

## Error Handling Patterns

### Null Safety
```monkeyc
function onUpdate(dc) {
    var info = Activity.getActivityInfo();

    // Safe heart rate access
    var hr = null;
    if (info != null && info.currentHeartRate != null) {
        hr = info.currentHeartRate;
    }

    var hrStr = hr != null ? hr.toString() + " bpm" : "--";
}
```

### Try-Catch for External Data
```monkeyc
function getData() {
    try {
        var info = ActivityMonitor.getInfo();
        return info.steps;
    } catch (ex) {
        return 0;  // Default fallback
    }
}
```

## Multi-Device Support Patterns

### Device-Specific Scaling
```monkeyc
function onLayout(dc) {
    var width = dc.getWidth();

    // Scale font based on screen size
    if (width >= 450) {
        _font = Graphics.FONT_NUMBER_THAI_HOT;  // Large screens
    } else if (width >= 300) {
        _font = Graphics.FONT_NUMBER_HOT;       // Medium screens
    } else {
        _font = Graphics.FONT_NUMBER_MEDIUM;    // Small screens
    }
}
```

### manifest.xml with Multiple Devices
```xml
<iq:products>
    <!-- Forerunner Series -->
    <iq:product id="fr965"/>
    <iq:product id="fr955"/>
    <iq:product id="fr265"/>
    <iq:product id="fr255"/>

    <!-- Fenix Series -->
    <iq:product id="fenix7"/>
    <iq:product id="fenix7s"/>
    <iq:product id="fenix7x"/>

    <!-- Venu Series -->
    <iq:product id="venu3"/>
    <iq:product id="venu3s"/>
</iq:products>
```

## Debugging Patterns

### Console Logging
```monkeyc
// Add at top of file
import Toybox.System;

// Use in code
System.println("Current time: " + time.hour + ":" + time.min);
System.println("Screen size: " + dc.getWidth() + "x" + dc.getHeight());
```

### Visual Debugging
```monkeyc
function onUpdate(dc) {
    // Draw normal watch face
    drawWatchFace(dc);

    // Debug: Show screen center
    dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
    dc.fillCircle(dc.getWidth() / 2, dc.getHeight() / 2, 5);

    // Debug: Show bounding box
    dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_TRANSPARENT);
    dc.drawRectangle(10, 10, dc.getWidth() - 20, dc.getHeight() - 20);
}
```

## Common Gotchas

### 1. Layout Not Defined
**Problem:** `setLayout(Rez.Layouts.WatchFace(dc))` fails if no layout.xml exists

**Solution:** Either create layout.xml or don't call setLayout()

### 2. Font Size Too Large
**Problem:** Text rendering cuts off or crashes

**Solution:** Always check text width before drawing:
```monkeyc
var width = dc.getTextWidthInPixels(text, font);
if (width > dc.getWidth()) {
    // Use smaller font
}
```

### 3. Battery Drain from Seconds
**Problem:** Showing seconds drains battery quickly

**Solution:** Only show seconds in high-power mode:
```monkeyc
function onUpdate(dc) {
    if (_isInLowPowerMode) {
        drawTimeWithoutSeconds(dc);
    } else {
        drawTimeWithSeconds(dc);
    }
}
```

### 4. Time Zone Issues
**Problem:** Time shows wrong when traveling

**Solution:** Always use `System.getClockTime()` (not Time.now() for display)

### 5. Memory Limitations
**Problem:** App crashes on lower-end devices

**Solution:**
- Minimize object allocation in onUpdate()
- Reuse objects when possible
- Profile with Garmin's memory tools
- Test on actual devices, not just simulator

## Testing Checklist

### Visual Testing
- [ ] Test all digits (88:88) for layout
- [ ] Test midnight (00:00) and noon (12:00)
- [ ] Test transition times (09:59 → 10:00)
- [ ] Verify centering on actual device
- [ ] Check visibility in bright sunlight
- [ ] Check visibility in darkness

### Functional Testing
- [ ] Test low-power mode (wait 8 seconds)
- [ ] Test high-power mode (wrist raise)
- [ ] Test sleep/wake transitions
- [ ] Verify 24-hour format
- [ ] Test for several hours on device
- [ ] Monitor battery drain

### Device Testing
- [ ] Test in simulator
- [ ] Test on actual FR965
- [ ] Test different screen brightness
- [ ] Test during activity
- [ ] Test with notifications
- [ ] Test with low battery

### Build Testing
- [ ] Clean build succeeds
- [ ] .prg file created
- [ ] File size reasonable (<100KB for simple face)
- [ ] Installs via USB
- [ ] Appears in watch face selector
- [ ] Uninstalls cleanly

## Optimization Checklist

### Battery Optimization
- [ ] Black background on AMOLED
- [ ] No seconds in low-power mode
- [ ] Minimal onUpdate() operations
- [ ] No unnecessary redraws
- [ ] Efficient font choices

### Memory Optimization
- [ ] Cache computed values
- [ ] Reuse objects
- [ ] Minimize allocations in onUpdate()
- [ ] No memory leaks

### Performance Optimization
- [ ] Fast onUpdate() execution
- [ ] Minimal string operations
- [ ] Efficient drawing calls
- [ ] No blocking operations

## Publishing Checklist

### Before Submission
- [ ] Test on actual device
- [ ] Verify battery usage acceptable
- [ ] Create icon (launcher icon)
- [ ] Take screenshots on device
- [ ] Write description
- [ ] Write changelog
- [ ] Set version number
- [ ] Choose appropriate category
- [ ] Set privacy policy (if needed)

### Store Requirements
- [ ] Unique app ID (UUID)
- [ ] Descriptive name
- [ ] Clear screenshots
- [ ] Accurate device compatibility list
- [ ] Working download link
- [ ] Contact information

## Quick Reference: Build Commands

### VS Code
```
Ctrl+Shift+P (Cmd+Shift+P on Mac)

Commands:
- Monkey C: New Project
- Monkey C: Build
- Monkey C: Build for Device
- Monkey C: Run
- Monkey C: Generate Developer Key
- Monkey C: Edit Products
```

### Command Line
```bash
# Build for specific device
monkeyc -d fr965 -f monkey.jungle -o bin/output.prg -y ~/developer_key

# Build for multiple devices
monkeyc -d fr965;fr955;fenix7 -f monkey.jungle -o bin/output.prg -y ~/developer_key

# Test in simulator
connectiq
# or
monkeydo bin/output.prg fr965
```

### Common Paths
```bash
# Mac SDK
~/Library/Application Support/Garmin/ConnectIQ/

# Windows SDK
C:\Garmin\ConnectIQ\

# Device on USB (Mac)
/Volumes/GARMIN/APPS/

# Device on USB (Windows)
E:\GARMIN\APPS\  # Drive letter varies
```

## Resources Quick Links

- Docs: https://developer.garmin.com/connect-iq/
- API: https://developer.garmin.com/connect-iq/api-docs/
- Forums: https://forums.garmin.com/developer/connect-iq/
- Store: https://apps.garmin.com/
- GitHub Examples: Search "garmin connect iq" on GitHub
