# Garmin Connect IQ Vector Fonts and Scaling

## Overview

This document captures detailed knowledge about scalable/vector fonts in Garmin Connect IQ, specifically for the Forerunner 965 and similar devices. Vector fonts were introduced in Connect IQ 6.2.0 (2023) and provide the ability to render fonts at custom sizes, unlike fixed bitmap fonts.

## Discovery: Vector Fonts Are Available on FR965

### Research Process

Initially attempted to make bitmap fonts taller using offset rendering (drawing text multiple times with vertical offsets), which only made them thicker, not actually taller.

**Key breakthrough**: Web search revealed FR965 supports scalable vector fonts via `Graphics.getVectorFont()`.

### Confirming Device Support

To check if a device supports vector fonts, examine the SDK device files:

```bash
# Location of device configuration
~/Library/Application Support/Garmin/ConnectIQ/Devices/fr965/simulator.json

# Find vector fonts (type: system_ttf)
cat simulator.json | grep -B 2 -A 2 "system_ttf"
```

## Available Vector Fonts on FR965

### Font Face Names

The FR965 supports these scalable vector fonts:

**Primary Western Fonts:**
- `RobotoRegular` - Standard Roboto (readable, modern)
- `RobotoItalic` - Italic variant
- `RobotoCondensedRegular` - Condensed variant (better for tight spaces)
- `RobotoCondensedBold` - Bold condensed (strong, readable)
- `BionicBold` - Specialized bold font

**International Fonts:**
- `NotoNaskhArabicRegular` / `NotoNaskhArabicBold` - Arabic
- `NotoSansHebrewRegular` / `NotoSansHebrewBold` - Hebrew
- `NotoSansArmenianRegular` / `NotoSansArmenianBold` - Armenian
- `NotoSansSCMedium` - Simplified Chinese
- `KosugiRegular` - Japanese
- `NanumGothicBold` - Korean
- `PridiRegular` - Thai

### How to Find Available Fonts

Method 1: Check simulator.json
```bash
cat "$HOME/Library/Application Support/Garmin/ConnectIQ/Devices/fr965/simulator.json" | grep -B 2 -A 2 "system_ttf"
```

Method 2: Official device reference
- Visit Garmin's device reference page for FR965
- Look for fonts marked as "Scalable" in the Fonts section

## Using Vector Fonts

### Basic Usage

```monkeyc
// Get a vector font with custom size
var font = Graphics.getVectorFont({
    :face => ["RobotoCondensedBold"],
    :size => 200  // Height in pixels
});

// Use it like any other font
dc.drawText(x, y, font, "Hello", Graphics.TEXT_JUSTIFY_CENTER);
```

### VectorFontOptions Structure

```monkeyc
{
    :face => String or Array<String>,  // Font face name(s)
    :size => Numeric,                   // Height in pixels (positive number)
    :font => FontDefinition,            // Existing font to scale (CIQ 5.1.0+)
    :scale => Float                     // Scale factor (CIQ 5.1.0+)
}
```

### Complete Example

```monkeyc
function onUpdate(dc as Dc) as Void {
    var clockTime = System.getClockTime();
    var timeString = Lang.format("$1$:$2$", [
        clockTime.hour.format("%02d"),
        clockTime.min.format("%02d")
    ]);

    dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
    dc.clear();

    // Create large vector font
    var font = Graphics.getVectorFont({
        :face => ["RobotoCondensedBold", "BionicBold"],  // Fallback array
        :size => 280  // 280 pixels tall
    });

    // Always check for null (device may not support vector fonts)
    if (font == null) {
        font = Graphics.FONT_NUMBER_THAI_HOT;  // Fallback
    }

    var width = dc.getWidth();
    var height = dc.getHeight();

    dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_TRANSPARENT);
    dc.drawText(
        width / 2,
        height / 2,
        font,
        timeString,
        Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
    );
}
```

## Font Sizing

### Size Parameter Behavior

- **Type**: `Lang.Numeric` (positive number)
- **Unit**: Pixels (approximate font height)
- **Range**: No documented maximum, tested successfully up to 280-300px on FR965
- **Behavior**: Slightly larger than equivalent system font height

**Important Note**: If you use `getFontHeight()` on a system font and pass that value to `getVectorFont()` with the same font face, the resulting vector font will be slightly bigger. Some developers report needing to subtract 3 pixels for equivalent sizing.

### Practical Size Guidelines for FR965

FR965 screen: **454x454 pixels**

Recommended sizes for watch faces:
- **Small text**: 20-40px
- **Medium text**: 50-80px
- **Large numbers**: 100-150px
- **Extra large (time display)**: 200-300px
- **Maximum practical**: ~350px (leaves room for margins)

### Testing Different Sizes

```monkeyc
// Testing progression
:size => 100   // Small
:size => 150   // Medium
:size => 200   // Large
:size => 250   // Extra large
:size => 280   // Very large (used in Red Watch)
:size => 300   // Near maximum for FR965
```

### Size Calculation Example

```monkeyc
// Scale font relative to screen size
var screenHeight = dc.getHeight();
var fontSize = (screenHeight * 0.6).toNumber();  // 60% of screen height

var font = Graphics.getVectorFont({
    :face => ["RobotoCondensedBold"],
    :size => fontSize
});
```

## Font Face Selection

### Using Fallback Arrays

Provide multiple font faces as fallback options:

```monkeyc
var font = Graphics.getVectorFont({
    :face => ["RobotoCondensedBold", "BionicBold", "RobotoRegular"],
    :size => 200
});
```

The system will use the first available font in the array.

### Font Choice Recommendations

**For numbers/time display:**
- `RobotoCondensedBold` - Excellent readability, strong weight
- `BionicBold` - Very readable, modern
- `RobotoCondensedRegular` - Clean, lighter weight

**For general text:**
- `RobotoRegular` - Standard, highly readable
- `RobotoCondensedRegular` - Saves space

**For emphasis:**
- `RobotoCondensedBold` - Strong without being too heavy
- `BionicBold` - Maximum impact

## Character Spacing Control

### The Problem

Garmin Connect IQ's `drawText()` method does **not** provide built-in letter spacing or kerning control. Font spacing is determined by the font file itself.

### The Solution: Manual Character Placement

Draw each character individually with custom spacing:

```monkeyc
function drawTextWithCustomSpacing(dc, x, y, font, text, spacing) {
    // Calculate total width with custom spacing
    var totalWidth = 0;
    for (var i = 0; i < text.length(); i++) {
        var char = text.substring(i, i + 1);
        totalWidth += dc.getTextWidthInPixels(char, font);
        if (i < text.length() - 1) {
            totalWidth += spacing;
        }
    }

    // Starting position to center text
    var startX = x - (totalWidth / 2);
    var currentX = startX;

    // Draw each character with custom spacing
    for (var i = 0; i < text.length(); i++) {
        var char = text.substring(i, i + 1);
        dc.drawText(currentX, y, font, char, Graphics.TEXT_JUSTIFY_LEFT);
        currentX += dc.getTextWidthInPixels(char, font) + spacing;
    }
}
```

### Complete Example from Red Watch

```monkeyc
// Red Watch implementation with -20px character spacing
var charSpacing = -20;  // Negative = closer together, positive = farther apart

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
```

### Spacing Guidelines

**Typical spacing values:**
- `-40` to `-30`: Very tight (may overlap)
- `-20` to `-10`: Compact (good for maximizing screen space)
- `0`: Natural font spacing
- `10` to `20`: Loose (better readability for small text)
- `30` to `50`: Very loose (stylistic effect)

### Font Metrics Methods

```monkeyc
// Get width of text
var width = dc.getTextWidthInPixels("Text", font);

// Get height of font
var height = dc.getFontHeight(font);

// Get individual character width
var charWidth = dc.getTextWidthInPixels("A", font);

// Font ascent/descent (baseline measurements)
var ascent = dc.getFontAscent(font);
var descent = dc.getFontDescent(font);
```

## Performance Considerations

### Vector Font Rendering Costs

Vector fonts are **more computationally expensive** than bitmap fonts:

1. **Font operations**: `getFontHeight()`, `getTextDimensions()`, `getTextWidthInPixels()`
2. **Rendering**: `drawText()` with vector fonts
3. **Character iteration**: Drawing individual characters compounds the cost

### Optimization Strategies

**1. Cache the font object**
```monkeyc
class MyView extends WatchUi.WatchFace {
    private var _font;

    function onLayout(dc) {
        // Create font once
        _font = Graphics.getVectorFont({
            :face => ["RobotoCondensedBold"],
            :size => 280
        });
    }

    function onUpdate(dc) {
        // Reuse cached font
        dc.drawText(x, y, _font, text, justification);
    }
}
```

**2. Minimize character-by-character operations**
```monkeyc
// Pre-calculate widths if possible
var charWidths = {};
for (var i = 0; i < 10; i++) {
    charWidths[i] = dc.getTextWidthInPixels(i.toString(), font);
}
```

**3. Watch for "Code Executed Too Long" errors**
- Occurs when `onUpdate()` takes too long
- More likely with vector fonts, especially large sizes
- More likely when drawing many individual characters

**4. Profile in simulator**
- Test with different font sizes
- Monitor performance during transitions
- Test in low-power and high-power modes

### Battery Impact

Vector fonts have minimal battery impact for watch faces because:
- Watch faces update infrequently (once per minute in low-power mode)
- Font rendering happens in `onUpdate()`, not continuously
- FR965's AMOLED display saves power with black backgrounds

## Known Issues and Limitations

### Bug: Scalable Font Size Inconsistency (FR965)

**Issue**: Font sizes may render incorrectly on F265/F265s/F965/Venu3/Venu3s devices.

**Source**: Garmin Forums - "BUG - Scalable fonts incorrect size on F265/F265s/F965/Venu3/Venu3s"

**Workaround**: Test thoroughly in simulator and on actual device. May need to adjust size parameter empirically.

### Font Availability Varies by Device

Not all vector fonts are available on all devices:
- Check device simulator.json for `"type": "system_ttf"`
- Always provide fallback fonts in array
- Always check for `null` return from `getVectorFont()`

### BionicBold Font Issues

**Issue**: BionicBold may be missing or incorrect after firmware updates on some devices.

**Solution**: Always include fallback font faces:
```monkeyc
:face => ["BionicBold", "RobotoCondensedBold", "RobotoRegular"]
```

### Maximum Size Limitations

No official documentation on maximum size, but practical limits:
- **Memory constraints**: Very large fonts consume more memory
- **Rendering performance**: Extremely large fonts (400px+) may cause slowdowns
- **Screen constraints**: FR965 is 454x454, so 350px+ leaves minimal margins

### Exception Handling

```monkeyc
// getVectorFont() throws exceptions if:
// - :size or :scale are not positive numbers
// - Parameters are unsupported types
// - Values are out of range

try {
    var font = Graphics.getVectorFont({
        :face => ["RobotoCondensedBold"],
        :size => fontSize
    });

    if (font == null) {
        font = Graphics.FONT_LARGE;  // Fallback
    }
} catch (ex) {
    font = Graphics.FONT_LARGE;  // Fallback on exception
}
```

## Testing Vector Fonts

### Testing in Simulator

```bash
# Build and launch simulator
cd your-project
./scripts/build.sh
./scripts/test-simulator.sh

# Or manually
monkeydo bin/YourApp.prg fr965
```

### Testing Checklist

- [ ] Test multiple font sizes (small, medium, large, extra large)
- [ ] Test all font faces used
- [ ] Test on actual FR965 device (simulator may differ)
- [ ] Test in low-power mode (dim screen, once per minute updates)
- [ ] Test in high-power mode (bright screen, frequent updates)
- [ ] Test with different times (all digits: 88:88)
- [ ] Monitor for "Code Executed Too Long" errors
- [ ] Check battery impact over several hours
- [ ] Test with custom character spacing if used

### Testing Different Sizes Quickly

```monkeyc
// Use a setting to test different sizes
var TEST_SIZES = [150, 200, 250, 280, 300];
var currentSizeIndex = 0;

function onUpdate(dc) {
    var font = Graphics.getVectorFont({
        :face => ["RobotoCondensedBold"],
        :size => TEST_SIZES[currentSizeIndex]
    });

    // Draw font size indicator
    dc.drawText(10, 10, Graphics.FONT_TINY,
                "Size: " + TEST_SIZES[currentSizeIndex],
                Graphics.TEXT_JUSTIFY_LEFT);
}
```

## API Reference Summary

### Graphics.getVectorFont()

```monkeyc
Graphics.getVectorFont(options as VectorFontOptions) as VectorFont or Null
```

**Parameters:**
- `options`: Dictionary with `:face`, `:size`, `:font`, and/or `:scale`

**Returns:**
- `VectorFont` object on success
- `null` if font cannot be created

**Throws:**
- Exception if parameters are invalid

### VectorFontOptions

```monkeyc
{
    :face => String or Array<String>,     // Required if not using :font
    :size => Lang.Numeric,                 // Required, positive pixels
    :font => Graphics.FontDefinition,      // Optional, CIQ 5.1.0+
    :scale => Lang.Float                   // Optional, CIQ 5.1.0+
}
```

### Key Methods for Vector Fonts

```monkeyc
// Get font height
dc.getFontHeight(font as FontReference) as Number

// Get text width
dc.getTextWidthInPixels(text as String, font as FontReference) as Number

// Get font ascent
dc.getFontAscent(font as FontReference) as Number

// Get font descent
dc.getFontDescent(font as FontReference) as Number

// Draw text with vector font (same as bitmap fonts)
dc.drawText(
    x as Number,
    y as Number,
    font as FontReference,
    text as String,
    justification as TextJustification
) as Void
```

## Best Practices

### 1. Always Provide Fallbacks

```monkeyc
// Fallback array
var font = Graphics.getVectorFont({
    :face => ["RobotoCondensedBold", "BionicBold", "RobotoRegular"],
    :size => 280
});

// Fallback to bitmap font
if (font == null) {
    font = Graphics.FONT_NUMBER_THAI_HOT;
}
```

### 2. Cache Font Objects

```monkeyc
// BAD: Creates font every update
function onUpdate(dc) {
    var font = Graphics.getVectorFont({:face => ["Roboto"], :size => 200});
    dc.drawText(x, y, font, text, justification);
}

// GOOD: Create once, reuse
class MyView {
    private var _font;

    function onLayout(dc) {
        _font = Graphics.getVectorFont({:face => ["Roboto"], :size => 200});
    }

    function onUpdate(dc) {
        dc.drawText(x, y, _font, text, justification);
    }
}
```

### 3. Test on Actual Device

Simulator may not accurately represent:
- Font rendering quality
- Performance characteristics
- Battery impact
- Font availability (rare but possible)

### 4. Use Appropriate Sizes

```monkeyc
// Good: Relative sizing
var screenHeight = dc.getHeight();
var fontSize = (screenHeight * 0.5).toNumber();

// Bad: Hardcoded size that doesn't scale
var fontSize = 280;  // Only good for FR965
```

### 5. Document Font Choices

```monkeyc
// Use scalable vector font for maximum flexibility
// RobotoCondensedBold: Strong, readable, modern
// Fallback to BionicBold for devices without RobotoCondensed
var font = Graphics.getVectorFont({
    :face => ["RobotoCondensedBold", "BionicBold"],
    :size => 280  // ~62% of FR965 screen height (454px)
});
```

## Real-World Example: Red Watch

### Requirements
- Very large red numbers
- 24-hour time format
- Fill the screen
- Extra bold appearance
- Tight character spacing

### Implementation Evolution

**Version 1: Bitmap Font + Offset Rendering**
```monkeyc
// Attempted to make taller by drawing with vertical offsets
// Result: Made numbers thicker, not taller
var font = Graphics.FONT_NUMBER_THAI_HOT;
for (var yOffset = -20; yOffset <= 20; yOffset++) {
    dc.drawText(x, y + yOffset, font, text, justification);
}
// FAILED: Just made it blobby, not taller
```

**Version 2: Vector Font Discovery**
```monkeyc
// Discovered getVectorFont() with custom sizes
var font = Graphics.getVectorFont({
    :face => ["RobotoCondensedBold"],
    :size => 200  // Much larger than bitmap fonts!
});
// SUCCESS: Actually taller numbers
```

**Version 3: Increased Size**
```monkeyc
// User wanted taller, increased size
var font = Graphics.getVectorFont({
    :face => ["RobotoCondensedBold"],
    :size => 280  // 40% taller
});
// SUCCESS: Very large numbers
```

**Version 4: Regular Weight**
```monkeyc
// User wanted less bold, switched to Regular
var font = Graphics.getVectorFont({
    :face => ["RobotoCondensedRegular"],  // Regular instead of Bold
    :size => 280
});
// Removed offset rendering (was drawing 49 times)
// SUCCESS: Clean, tall numbers
```

**Version 5: Custom Character Spacing (Final)**
```monkeyc
// User wanted tighter spacing between characters
var charSpacing = -20;  // Bring characters closer

// Draw each character individually
for (var i = 0; i < timeString.length(); i++) {
    var char = timeString.substring(i, i + 1);
    dc.drawText(x, y, font, char, Graphics.TEXT_JUSTIFY_LEFT);
    x += dc.getTextWidthInPixels(char, font) + charSpacing;
}
// SUCCESS: Compact, tall, clean numbers
```

### Final Configuration

```monkeyc
// Font: RobotoCondensedRegular at 280px
// Spacing: -20px between characters
// Color: Red (#FF0000) on black background
// Format: 24-hour (HH:MM)
// Screen: FR965 (454x454 AMOLED)
```

## Comparison: Bitmap vs Vector Fonts

| Feature | Bitmap Fonts | Vector Fonts |
|---------|--------------|--------------|
| **Sizes** | Fixed (e.g., FONT_LARGE, FONT_SMALL) | Any size via `:size` parameter |
| **Quality** | Optimized at specific sizes | Scalable, may be slightly less crisp |
| **Performance** | Fast | Slightly slower |
| **Availability** | All devices | CIQ 6.2.0+ devices only |
| **Max Size** | FONT_NUMBER_THAI_HOT (~80-90px) | Tested to 300px+, no documented limit |
| **Customization** | None (except custom bitmap fonts) | Size, face selection |
| **Memory** | Minimal | More memory for large sizes |
| **Device Support** | Universal | Check simulator.json |

### When to Use Vector Fonts

**Use Vector Fonts When:**
- Need sizes larger than built-in fonts
- Need fine size control
- Device supports them (CIQ 6.2.0+)
- Watch face (infrequent updates)

**Use Bitmap Fonts When:**
- Target older devices (pre-CIQ 6.2.0)
- Maximum performance critical
- Data field (frequent updates during activity)
- Built-in sizes are sufficient

## Additional Resources

### Official Documentation
- **API Docs**: https://developer.garmin.com/connect-iq/api-docs/Toybox/Graphics.html
- **VectorFont Class**: https://developer.garmin.com/connect-iq/api-docs/Toybox/Graphics/VectorFont.html
- **System 6.2 Announcement**: https://forums.garmin.com/developer/connect-iq/b/news-announcements/posts/new-connect-iq-for-you-in-system-6-2

### Community Resources
- **Garmin Forums - Connect IQ**: https://forums.garmin.com/developer/connect-iq/
- **Vector Font Issues**: Search forums for "vector font" or "getVectorFont"
- **Font Availability**: Search forums for "scalable fonts" + device name

### Related Topics
- Custom bitmap fonts (for pre-CIQ 6.2.0 devices)
- Font generation with BMFont or FontBuilder
- Character spacing in custom .fnt files
- Advanced text rendering techniques

## Key Takeaways

1. **Vector fonts enable custom sizes** - Can create fonts much larger than built-in bitmap fonts
2. **FR965 supports vector fonts** - Check simulator.json for available font faces
3. **Size is in pixels** - `:size => 280` creates 280-pixel tall font
4. **Always provide fallbacks** - Both font face arrays and null checks
5. **Character spacing requires manual rendering** - Draw each character individually with custom offsets
6. **Performance is acceptable for watch faces** - Update frequency is low enough
7. **Test on actual device** - Simulator may not match exactly
8. **Cache font objects** - Create once in `onLayout()`, reuse in `onUpdate()`

## Troubleshooting Guide

| Problem | Solution |
|---------|----------|
| `getVectorFont()` returns null | Check device supports vector fonts, verify font face name |
| Font too small/large | Adjust `:size` parameter (test: 150, 200, 250, 280, 300) |
| "Code Executed Too Long" error | Reduce complexity, cache fonts, minimize character iteration |
| Wrong font displayed | Check font face name spelling, provide fallback array |
| Characters overlap | Increase `charSpacing` value (use positive number) |
| Characters too far apart | Decrease `charSpacing` value (use negative number) |
| Font not centered | Recalculate total width with custom spacing |
| Battery drain | Verify updates are infrequent, use black AMOLED background |

---

**Document Version**: 1.0
**Last Updated**: October 2025
**Target SDK**: Connect IQ 8.3.0
**Test Device**: Forerunner 965
**Project**: Red Watch Face
