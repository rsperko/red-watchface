import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

class RedWatchView extends WatchUi.WatchFace {

    private var inLowPowerMode as Boolean = false;

    function initialize() {
        WatchFace.initialize();
    }

    // Load your resources here
    function onLayout(dc as Dc) as Void {
        // Using programmatic layout, no XML layout needed
    }

    // Called when this View is brought to the foreground. Restore
    // the state of this View and prepare it to be shown. This includes
    // loading resources into memory.
    function onShow() as Void {
    }

    // Update the view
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
                :size => 180
            });

            if (secondsFont == null) {
                secondsFont = Graphics.FONT_LARGE;
            }

            var secondsString = clockTime.sec.format("%02d");
            var secondsY = height - 65;  // Position near bottom

            dc.drawText(width / 2, secondsY, secondsFont, secondsString,
                        Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }
    }

    // Called when this View is removed from the screen. Save the
    // state of this View here. This includes freeing resources from
    // memory.
    function onHide() as Void {
    }

    // The user has just looked at their watch. Timers and animations may be started here.
    function onExitSleep() as Void {
        inLowPowerMode = false;
        WatchUi.requestUpdate();
    }

    // Terminate any active timers and prepare for slow updates.
    function onEnterSleep() as Void {
        inLowPowerMode = true;
        WatchUi.requestUpdate();
    }

}
