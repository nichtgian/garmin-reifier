import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.Timer;
import Toybox.WatchUi;

class ReifierView extends WatchUi.WatchFace {
    const DATE_X = 176;        // 3 o'clock
    const SILVER = 0xAAAAAA;
    const DIGIT_CENTER = 0.62; // raise to move digits up, lower to move down

    var dial;
    var asleep = false;
    var timer;                 // drives the sweep while awake
    var lastSec = -1;
    var secStart = 0;
    var cx = 0;
    var cy = 0;
    var k = 1.0;               // design units -> screen pixels

    function initialize() {
        WatchFace.initialize();
    }

    function onLayout(dc as Dc) as Void {
        cx = dc.getWidth() / 2;
        cy = dc.getHeight() / 2;
        k = dc.getWidth() / 566.0;
        dial = WatchUi.loadResource(Rez.Drawables.Dial);
    }

    function onUpdate(dc as Dc) as Void {
        var settings = System.getDeviceSettings();
        // AMOLED always-on mode must light very few pixels
        var dim = asleep && (settings has :requiresBurnInProtection)
            && settings.requiresBurnInProtection;

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }

        var clock = System.getClockTime();
        if (!dim) {
            dc.drawBitmap(0, 0, dial);
            drawDate(dc);
            drawDigital(dc, clock);
        }

        var minAngle = (clock.min + clock.sec / 60.0) * Math.PI / 30;
        var hourAngle = ((clock.hour % 12) * 60 + clock.min) * Math.PI / 360;

        // Hour hand. The arms reach into the head so that no seam shows.
        poly(dc, [[3,-12], [9,0], [31,-133], [14,-123]], hourAngle, SILVER);
        poly(dc, [[-3,-12], [-9,0], [-31,-133], [-14,-123]], hourAngle, SILVER);
        poly(dc, [[0,-180], [31,-133], [18,-113], [0,-86], [-18,-113], [-31,-133]],
             hourAngle, SILVER);
        poly(dc, [[0,-165], [21,-133], [0,-101], [-21,-133]], hourAngle, Graphics.COLOR_WHITE);

        // Minute hand
        poly(dc, [[-11,0], [-14,-214], [0,-242], [14,-214], [11,0]], minAngle, SILVER);
        poly(dc, [[-6,-35], [-7,-212], [0,-228], [7,-212], [6,-35]],
             minAngle, Graphics.COLOR_WHITE);

        // Second hand, only while the watch is awake
        if (!asleep) {
            var now = System.getTimer();
            if (clock.sec != lastSec) {
                lastSec = clock.sec;
                secStart = now;
            }
            var ms = now - secStart;
            if (ms > 999) { ms = 999; }
            var a = (clock.sec + ms / 1000.0) * Math.PI / 30;
            poly(dc, [[-3,79], [-3,-215], [3,-215], [3,79]], a, SILVER);
            poly(dc, [[-3,-215], [-3,-270], [3,-270], [3,-215]], a, 0xAAFFFF);
            var x = cx - 79 * k * Math.sin(a);
            var y = cy + 79 * k * Math.cos(a);
            dc.setColor(SILVER, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(x, y, 17 * k);
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(x, y, 11 * k);
        }

        // Centre cap
        dc.setColor(SILVER, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy, 26 * k);
        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(cx, cy, 15 * k);
    }

    // Rotate a shape that points to 12 o'clock and fill it
    function poly(dc, shape, angle, color) {
        var sin = Math.sin(angle);
        var cos = Math.cos(angle);
        var pts = new [shape.size()];
        for (var i = 0; i < shape.size(); i++) {
            var x = shape[i][0] * k;
            var y = shape[i][1] * k;
            pts[i] = [cx + x * cos - y * sin, cy + x * sin + y * cos];
        }
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(pts);
    }

    // Centres digits on (x, y). Garmin fonts carry space below the baseline,
    // so position by the ascent instead of the full line height.
    function drawDigits(dc, x, y, text) {
        var font = Graphics.FONT_XTINY;
        var top = y - Graphics.getFontAscent(font) * DIGIT_CENTER;
        dc.drawText(x, Math.round(top), font, text, Graphics.TEXT_JUSTIFY_CENTER);
    }

    function drawDate(dc) {
        var today = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var x = Math.round(cx + DATE_X * k).toNumber();
        var halfW = Math.round(34 * k).toNumber();
        var halfH = Math.round(27 * k).toNumber();
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        // odd width and height give the box a true centre pixel
        dc.drawRectangle(x - halfW, cy - halfH, 2 * halfW + 1, 2 * halfH + 1);
        drawDigits(dc, x, cy, today.day.toString());
    }

    function drawDigital(dc, clock) {
        dc.setColor(0xAAFFFF, Graphics.COLOR_TRANSPARENT);
        drawDigits(dc, cx, cy + 66 * k,
            clock.hour.format("%02d") + ":" + clock.min.format("%02d"));
    }

    function onShow() as Void {
        if (!asleep) { startSweep(); }
    }

    function onHide() as Void {
        stopSweep();
    }

    function onEnterSleep() as Void {
        asleep = true;
        stopSweep();          // timers aren't allowed in low power mode
        WatchUi.requestUpdate();
    }

    function onExitSleep() as Void {
        asleep = false;
        startSweep();
        WatchUi.requestUpdate();
    }

    function startSweep() as Void {
        if (timer == null) {
            timer = new Timer.Timer();
            timer.start(method(:onSweep), 125, true);   // 8 steps per second
        }
    }

    function stopSweep() as Void {
        if (timer != null) {
            timer.stop();
            timer = null;
        }
    }

    function onSweep() as Void {
        WatchUi.requestUpdate();
    }
}
