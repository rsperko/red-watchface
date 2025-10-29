# Garmin Connect IQ Development Knowledge Base

## Overview

Connect IQ is Garmin's platform for creating custom apps, watch faces, data fields, widgets, and device applications for Garmin wearables. Development uses Monkey C, a proprietary object-oriented language.

## Best Resources

### Official Documentation
- **Main SDK Portal**: https://developer.garmin.com/connect-iq/
- **API Documentation**: https://developer.garmin.com/connect-iq/api-docs/
- **Monkey C Language Reference**: https://developer.garmin.com/connect-iq/monkey-c/
- **Connect IQ Basics**: https://developer.garmin.com/connect-iq/connect-iq-basics/
- **Compatible Devices List**: https://developer.garmin.com/connect-iq/compatible-devices/
- **User Experience Guidelines (AMOLED)**: https://developer.garmin.com/connect-iq/user-experience-guidelines/watch-faces/

### Tutorials & Guides (Quality Resources Found)
1. **Ottorino Bruni's Tutorial** (August 2025)
   - URL: https://www.ottorinobruni.com/getting-started-with-garmin-connect-iq-development-build-your-first-watch-face-with-monkey-c-and-vs-code/
   - Comprehensive beginner guide for VS Code + Monkey C
   - Covers SDK setup through deployment
   - Most up-to-date tutorial found (2025)

2. **MHarwood Web Solutions Tutorial**
   - URL: https://mharwood.uk/creating-a-simple-garmin-watch-face/
   - Focus on simple watch face creation
   - Good for understanding minimal viable watch face

3. **Antti Viitala's Guide**
   - URL: https://aviitala.com/posts/garmin-watchface-tutorial/
   - Custom watch face tutorial with good examples

4. **Medium Articles**
   - Building a Watch Face with Garmin Monkey C by Eduardo Arellano
   - Design your own Garmin watch face by Eric BT

### Example Repositories
- **AndrewKhassapov/connect-iq**: "Creating a Garmin watch-face 101"
  - https://github.com/AndrewKhassapov/connect-iq
  - Good for understanding project structure

- **HanSolo/digital5**: Digital watch face for Fenix 5X
  - https://github.com/HanSolo/digital5

- **warmsound/crystal-face**: Full-featured customizable watch face
  - https://github.com/warmsound/crystal-face

- **Brobin/watch-face**: Clean example with manifest.xml
  - https://github.com/Brobin/watch-face/blob/main/manifest.xml

### Community
- **Garmin Developer Forums**: https://forums.garmin.com/developer/connect-iq/
- **Connect IQ Store**: https://apps.garmin.com/

## Monkey C Language

### Language Characteristics
- Object-oriented, similar to Java/C#/JavaScript
- Statically typed with type inference
- Designed specifically for resource-constrained wearables
- Compiled to bytecode, runs on Connect IQ runtime
- 98.5% of typical Connect IQ projects are Monkey C

### Type System
```monkeyc
// Explicit typing
var x as Number = 5;
var name as String = "Test";
var dc as Dc;

// Type inference
var y = 10;  // inferred as Number

// Common types
Boolean, Number, String, Float, Double, Long, Char
Array, Dictionary
Null
```

### Key Language Features
- Classes and inheritance
- Modules and namespaces (Toybox.*)
- Properties and methods
- Exception handling (try/catch)
- String formatting with Lang.format()
- No direct memory management

### Import System
```monkeyc
import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;
```

Common Toybox modules:
- **Application**: App lifecycle and base classes
- **Graphics**: Drawing primitives, colors, fonts
- **Lang**: Language utilities, formatting, resources
- **System**: Clock time, device info, system stats
- **WatchUi**: UI components, views, input delegates

## Project Structure

### Essential Files

#### manifest.xml
- Defines app metadata, compatibility, permissions
- Schema version (v3 is current as of 2025)
- Must specify application type: watchface, app, datafield, widget, etc.
- Product IDs define compatible devices

```xml
<?xml version="1.0"?>
<iq:manifest version="3" xmlns:iq="http://www.garmin.com/xml/connectiq">
  <iq:application
    id="unique-uuid-here"
    type="watchface"
    name="@Strings.AppName"
    entry="MainAppClass"
    launcherIcon="@Drawables.LauncherIcon"
    minApiLevel="4.0.0">
    <iq:products>
      <iq:product id="device_id"/>
    </iq:products>
    <iq:permissions/>
    <iq:languages>
      <iq:language>eng</iq:language>
    </iq:languages>
  </iq:application>
</iq:manifest>
```

#### monkey.jungle
- Build configuration file
- Defines source and resource paths
- Can specify device-specific configurations

```
project.manifest = manifest.xml
base.sourcePath = source
base.resourcePath = resources
```

#### Source Structure
```
project/
├── manifest.xml
├── monkey.jungle
├── source/
│   ├── AppNameApp.mc        # Application entry point
│   └── AppNameView.mc       # View classes
├── resources/
│   ├── strings/
│   │   └── strings.xml      # Localized strings
│   ├── layouts/
│   │   └── layout.xml       # UI layouts (optional)
│   └── drawables/
│       └── launcher_icon.png # App icon
└── bin/                      # Build output
    └── AppName.prg          # Compiled program
```

## Watch Face Architecture

### Application Entry Point
Watch face apps extend `Application.AppBase`:

```monkeyc
class MyWatchApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Dictionary?) as Void {
        // Called on app start
    }

    function onStop(state as Dictionary?) as Void {
        // Called on app exit
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [ new MyWatchView() ];
    }
}
```

### Watch Face View
Watch face views extend `WatchUi.WatchFace`:

```monkeyc
class MyWatchView extends WatchUi.WatchFace {
    function initialize() {
        WatchFace.initialize();
    }

    // Called once to set up layout
    function onLayout(dc as Dc) as Void {
        // Can use XML layouts or programmatic layout
        setLayout(Rez.Layouts.WatchFace(dc));
    }

    // Called when view becomes visible
    function onShow() as Void {
        // Initialize resources
    }

    // Called to draw/update the watch face
    function onUpdate(dc as Dc) as Void {
        // Main drawing logic
        // Called once per minute in low-power mode
        // Called once per second in high-power mode (up to 8-10 seconds)
    }

    // Called when view is hidden
    function onHide() as Void {
        // Clean up resources
    }

    // Called when user looks at watch
    function onExitSleep() as Void {
        // Can start timers/animations
    }

    // Called when watch enters low-power mode
    function onEnterSleep() as Void {
        // Stop timers, prepare for infrequent updates
    }
}
```

### Power Management
- **Low Power Mode**: Watch face updates once per minute
- **High Power Mode**: Triggered by wrist turn or button press, updates once per second for ~8-10 seconds
- Battery optimization: Avoid showing seconds in low power mode
- AMOLED devices (like FR965): Use black background to save power

## Graphics System

### Device Context (Dc)
The `Dc` (Device Context) object is used for all drawing operations:

```monkeyc
function onUpdate(dc as Dc) as Void {
    // Clear screen
    dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
    dc.clear();

    // Get dimensions
    var width = dc.getWidth();
    var height = dc.getHeight();

    // Set drawing color
    dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_TRANSPARENT);

    // Draw text
    dc.drawText(x, y, font, text, justification);

    // Other drawing methods
    dc.drawLine(x1, y1, x2, y2);
    dc.drawCircle(x, y, radius);
    dc.fillCircle(x, y, radius);
    dc.drawRectangle(x, y, width, height);
    dc.fillRectangle(x, y, width, height);
}
```

### Colors
Built-in color constants:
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

Custom colors: `0xRRGGBB` format

### Fonts
Number fonts (largest to smallest):
```monkeyc
Graphics.FONT_NUMBER_THAI_HOT  // Largest
Graphics.FONT_NUMBER_HOT
Graphics.FONT_NUMBER_MEDIUM
Graphics.FONT_NUMBER_MILD      // Smallest
```

Text fonts:
```monkeyc
Graphics.FONT_XTINY
Graphics.FONT_TINY
Graphics.FONT_SMALL
Graphics.FONT_MEDIUM
Graphics.FONT_LARGE
```

System fonts:
```monkeyc
Graphics.FONT_SYSTEM_XTINY
Graphics.FONT_SYSTEM_TINY
Graphics.FONT_SYSTEM_SMALL
Graphics.FONT_SYSTEM_MEDIUM
Graphics.FONT_SYSTEM_LARGE
Graphics.FONT_SYSTEM_NUMBER_HOT
// etc.
```

### Text Rendering
```monkeyc
// Get text dimensions
var textWidth = dc.getTextWidthInPixels(string, font);
var textHeight = dc.getFontHeight(font);

// Justification options
Graphics.TEXT_JUSTIFY_LEFT
Graphics.TEXT_JUSTIFY_CENTER
Graphics.TEXT_JUSTIFY_RIGHT
Graphics.TEXT_JUSTIFY_VCENTER
```

## Time and Date

### Getting Current Time
```monkeyc
var clockTime = System.getClockTime();
var hour = clockTime.hour;    // 0-23 (24-hour format)
var minute = clockTime.min;   // 0-59
var second = clockTime.sec;   // 0-59
```

### Formatting Time
```monkeyc
// Using Lang.format() for string interpolation
var timeString = Lang.format("$1$:$2$", [
    clockTime.hour.format("%02d"),
    clockTime.min.format("%02d")
]);

// Number formatting
var num = 5;
num.format("%02d")  // "05"
num.format("%d")    // "5"
```

### 12-hour vs 24-hour
```monkeyc
// 24-hour (default)
var hour24 = clockTime.hour;  // 0-23

// 12-hour conversion
var hour12 = clockTime.hour % 12;
if (hour12 == 0) { hour12 = 12; }
var ampm = clockTime.hour < 12 ? "AM" : "PM";
```

### Getting Date
```monkeyc
var today = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
var year = today.year;
var month = today.month;     // 1-12
var day = today.day;         // 1-31
var dayOfWeek = today.day_of_week;  // 1=Sunday
```

## Device Information

### Forerunner 965 Specifications
- **Product ID**: `fr965`
- **Display**: AMOLED (1.4" diameter, 454 x 454 pixels)
- **Connect IQ Version**: Supports Connect IQ 6.x
- **API Level**: 4.0.0+
- **Memory**: Limited (exact amount varies by API level)
- **Battery**: Optimized for AMOLED (black pixels use no power)
- **Released**: March 2023
- **Device Files Location**: `%userprofile%\appdata\roaming\garmin\connectiq\devices\fr965` (Windows)

### Key Device Considerations
- AMOLED display: Black background saves significant battery
- High resolution: 454x454 allows for detailed graphics
- Always-on display: Watch face must handle low-power updates
- Premium running watch: Users expect fitness-focused data fields

## Build System

### SDK Components
1. **SDK Manager**: Download and manage SDK versions and device files
2. **Compiler**: `monkeyc` command-line tool
3. **Simulator**: Test apps without physical device
4. **Developer Key**: Required for signing apps (auto-generated)

### Build Process
```bash
# Command-line build
monkeyc \
  -d <device_id> \
  -f monkey.jungle \
  -o bin/output.prg \
  -y /path/to/developer_key

# Example
monkeyc -d fr965 -f monkey.jungle -o bin/RedWatch.prg -y ~/.ssh/developer_key
```

### VS Code Integration
- Monkey C extension provides:
  - Syntax highlighting
  - IntelliSense/autocomplete
  - Build commands (Ctrl+Shift+P → "Monkey C: Build")
  - Simulator launch
  - Device deployment
  - Debugging support

### Output Files
- **.prg**: Compiled program file for sideloading to device
- **.iq**: Package file for Connect IQ Store submission

## Distribution

### Sideloading (USB)
1. Connect device via USB
2. Copy `.prg` file to `GARMIN/APPS/` folder
3. Eject device
4. Watch face appears in device's watch face selector

### Connect IQ Store
1. Create developer account at https://developer.garmin.com/
2. Submit app through developer dashboard
3. Provide screenshots, description, changelog
4. Apps reviewed by Garmin (typically 3-7 days)
5. Once approved, available to all users

## Common Patterns and Best Practices

### Minimal Watch Face Pattern
```monkeyc
// App.mc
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

// View.mc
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

### Performance Considerations
1. **Minimize onUpdate() complexity**: Called frequently in high-power mode
2. **Cache calculations**: Store computed values when possible
3. **Avoid allocations in onUpdate()**: Pre-allocate resources in onLayout()
4. **Use appropriate fonts**: Larger fonts = more rendering work
5. **Limit string operations**: Format once, not repeatedly

### Battery Optimization
1. **Black background on AMOLED**: Each black pixel saves power
2. **Update frequency**: Don't show seconds in low-power mode
3. **Minimal animations**: Reduce high-power mode usage
4. **Efficient drawing**: Clear only what's necessary, draw minimal shapes

### Testing Considerations
1. **Test in simulator**: Quick iteration during development
2. **Test on actual device**: Verify performance and appearance
3. **Test power transitions**: Verify onEnterSleep/onExitSleep behavior
4. **Test different times**: Ensure layout works with all digits (8:88)
5. **Test battery impact**: Monitor actual battery usage over hours

## Troubleshooting

### Common Issues

**"Invalid PRG file"**
- Wrong device target in build
- Corrupted file during transfer
- SDK version mismatch

**Watch face doesn't appear**
- Check file location (must be GARMIN/APPS/, not GARMIN/APPS/LOGS/)
- Restart watch
- Verify device compatibility in manifest.xml

**Simulator crashes**
- Update to latest SDK
- Check for null pointer exceptions
- Verify API level compatibility

**Battery drain**
- Remove second display in low-power mode
- Simplify onUpdate() logic
- Use black background on AMOLED
- Profile with Garmin's battery tools

## API Version History

- **API 1.x**: Original Connect IQ (2015)
- **API 2.x**: Enhanced graphics, more devices
- **API 3.x**: Complications, glances (2018-2020)
- **API 4.x**: Current generation (2021+)
  - API 4.0.0: Base level for modern devices
  - API 4.1.0: Additional features
  - API 4.2.0: Enhanced graphics APIs
- **API 5.x**: Latest features (2024+)
  - May not be supported on all devices

### API Level Selection
- Use lowest API level that provides needed features
- Higher API = fewer compatible devices
- Check device compatibility docs for support matrix

## Resources Location

### SDK Installation Paths
- **Windows**: `C:\Garmin\ConnectIQ\`
- **Mac**: `~/Library/Application Support/Garmin/ConnectIQ/`
- **Linux**: `~/.Garmin/ConnectIQ/`

### Device Files
- **Windows**: `%APPDATA%\Garmin\ConnectIQ\Devices\`
- **Mac**: `~/Library/Application Support/Garmin/ConnectIQ/Devices/`

### Developer Key
- Auto-generated by SDK Manager or VS Code extension
- Typically stored in user's home directory
- Used to sign apps during build

## Advanced Topics (Not Covered in This Project)

- XML Layouts: Define UI in XML instead of code
- Data Fields: Display custom metrics during activities
- Complications: Small info displays on analog watch faces
- Widgets: Glanceable information screens
- Settings: User-configurable app settings
- Background Services: Run tasks when app not visible
- Communications: HTTP requests, Bluetooth
- Sensors: Heart rate, GPS, accelerometer, gyroscope
- Persistent Storage: Save user data between sessions
- Localization: Multi-language support
- Animations: Smooth transitions and effects

## Key Takeaways

1. **Monkey C is straightforward**: If you know Java/C#/JavaScript, you can learn it quickly
2. **Documentation is good**: Garmin's official docs are comprehensive
3. **Community is helpful**: Forums have active developers
4. **Testing is easy**: Simulator works well for basic testing
5. **Distribution is simple**: Sideloading via USB is trivial
6. **Performance matters**: Watch faces run on constrained hardware
7. **Battery is critical**: Users abandon battery-draining watch faces
8. **AMOLED optimization**: Black backgrounds are essential for modern Garmin watches
9. **API versioning**: Balance features vs device compatibility
10. **Iteration is fast**: Build-test-deploy cycle is quick

## Future Learning Paths

1. **Advanced Graphics**: Custom shapes, anti-aliasing, buffered drawing
2. **User Input**: Button handlers, touch input, gestures
3. **Data Integration**: Activity data, fitness metrics, health stats
4. **Settings UI**: User-configurable options via Connect IQ app
5. **Publishing**: Connect IQ Store submission and marketing
6. **Monetization**: Paid apps, in-app purchases
7. **Multi-device Support**: Target multiple Garmin device families
8. **Complex Layouts**: Analog faces, complications, data fields

## SDK Update Notes (2025)

- As of January 2025, SDK is actively maintained
- SDK last updated October 22, 2025
- FR965 support added in 2023 SDK updates
- VS Code is now the primary supported IDE (Eclipse deprecated)
- Connect IQ 6.x is current major version
- AMOLED devices (FR965, FR265, Venu 3, etc.) are increasingly common
- Focus on battery optimization for always-on displays
