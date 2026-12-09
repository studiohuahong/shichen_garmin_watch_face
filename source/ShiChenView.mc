import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

class ShiChenView extends WatchUi.WatchFace {

    private const BRANCHES = ["子", "丑", "寅", "卯", "辰", "巳", "午", "未", "申", "酉", "戌", "亥"];
    private const QUARTERS = ["初刻", "壹刻", "贰刻", "叁刻"];
    private const CHINESE_DIGITS = ["零", "一", "二", "三", "四", "五", "六", "七", "八", "九"];
    private const ROW_GAP_PERCENT = -1.5; // Extra space between rows, as a percentage of screen height.
    private const EXTRA_CLOCK_GAP = 5;
    private const DEFAULT_LETTER_COLOR = 0xF5F2E8;
    private var timeFont as FontResource?;
    private var dateTimeFont as FontResource?;

    function initialize() {
        WatchFace.initialize();
    }

    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.WatchFace(dc));
        timeFont = WatchUi.loadResource(Rez.Fonts.ShiChenTime) as FontResource;
        dateTimeFont = WatchUi.loadResource(Rez.Fonts.ShiChenDateTime) as FontResource;
    }

    function onUpdate(dc as Dc) as Void {
        View.onUpdate(dc);

        var clockTime = System.getClockTime();
        // 子初 begins at 23:00. Shift the day so the branches start there.
        var hour = (clockTime.hour + 1) % 24;
        var half = hour % 2 == 0 ? "初" : "正";
        var hourRow = BRANCHES[hour / 2] + half;
        var quarterRow = QUARTERS[clockTime.min / 15];

        var font = timeFont as FontResource;
        var rowHeight = dc.getFontHeight(font);
        var centerX = dc.getWidth() / 2;
        var centerY = dc.getHeight() / 2;
        var showDateTime = Application.Properties.getValue("ShowDateTime") != false;
        if (showDateTime) {
            centerY -= EXTRA_CLOCK_GAP / 2;
        }
        var rowGap = dc.getHeight() * ROW_GAP_PERCENT / 100;
        var upperRowShift = rowGap / 2;
        var hourY = centerY - rowHeight - upperRowShift;
        var quarterY = centerY + (rowGap - upperRowShift);
        dc.setColor(getLetterColor(), Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, hourY, font, hourRow, Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(centerX, quarterY, font, quarterRow, Graphics.TEXT_JUSTIFY_CENTER);

        if (showDateTime) {
            var date = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
            var dateText = chineseNumber(date.month as Number) + "月" + chineseNumber(date.day) + "日";
            var timeText = chineseNumber(clockTime.hour) + "点" + chineseNumber(clockTime.min) + "时";
            var smallFont = dateTimeFont as FontResource;
            var gap = dc.getHeight() / 20;
            dc.drawText(centerX, hourY - gap - dc.getFontHeight(smallFont), smallFont, dateText, Graphics.TEXT_JUSTIFY_CENTER);
            dc.drawText(centerX, quarterY + rowHeight + gap + EXTRA_CLOCK_GAP, smallFont, timeText, Graphics.TEXT_JUSTIFY_CENTER);
        }
    }

    private function chineseNumber(value as Number) as String {
        if (value < 10) {
            return CHINESE_DIGITS[value];
        }

        var tens = value / 10;
        var ones = value % 10;
        var prefix = tens == 1 ? "" : CHINESE_DIGITS[tens];
        var suffix = ones == 0 ? "" : CHINESE_DIGITS[ones];
        return prefix + "十" + suffix;
    }

    private function getLetterColor() as Number {
        var value = Application.Properties.getValue("LetterColorHex");
        if (!(value instanceof String) || value.length() != 6) {
            return DEFAULT_LETTER_COLOR;
        }

        for (var i = 0; i < 6; i += 1) {
            var digit = value.substring(i, i + 1) as String;
            if ("0123456789abcdefABCDEF".find(digit) == null) {
                return DEFAULT_LETTER_COLOR;
            }
        }

        var color = value.toNumberWithBase(16);
        return color != null ? color : DEFAULT_LETTER_COLOR;
    }

}
