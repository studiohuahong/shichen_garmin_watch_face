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
    private const CHINESE_TIME_PREFIXES = ["凌晨", "上午", "下午", "晚上"];
    private const ROW_GAP_PERCENT = -3; // Extra space between rows, as a percentage of screen height.
    private const MAIN_TEXT_RISE_PX = 3;
    private const CHINESE_DATE_RISE_PX = 3;
    private const EXTRA_CLOCK_GAP = 0;
    private const DEFAULT_LETTER_COLOR = 0xF5F2E8;
    // Match the option values in settings.xml.
    private const DATE_TIME_LANGUAGE_NUMBER = 1;
    private const DATE_TIME_LANGUAGE_TRADITIONAL = 2;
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
        dc.setColor(getLetterColor("LetterColorHex"), Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, hourY - MAIN_TEXT_RISE_PX, font, hourRow, Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(centerX, quarterY - MAIN_TEXT_RISE_PX, font, quarterRow, Graphics.TEXT_JUSTIFY_CENTER);

        if (showDateTime) {
            var date = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
            var month = date.month as Number;
            var language = Application.Properties.getValue("DateTimeLanguage");
            var useNumbers = language == DATE_TIME_LANGUAGE_NUMBER;
            var use12Hour = Application.Properties.getValue("TimeFormat") == 12;
            var dateText;
            var smallFont;
            if (useNumbers) {
                dateText = month.format("%02d") + "/" + date.day.format("%02d");
                smallFont = Graphics.FONT_XTINY;
            } else {
                dateText = chineseNumber(month) + "月" + chineseNumber(date.day) + "日";
                smallFont = dateTimeFont as FontResource;
            }
            var timeText = formatClockTime(clockTime.hour, clockTime.min, language, use12Hour);
            var gap = dc.getHeight() / 15;
            var dateRise = useNumbers ? 0 : CHINESE_DATE_RISE_PX;
            var dateY = hourY - gap - dc.getFontHeight(smallFont) - dateRise;
            var timeY = quarterY + rowHeight + gap + EXTRA_CLOCK_GAP;
            dc.setColor(getLetterColor("SmallLetterColorHex"), Graphics.COLOR_TRANSPARENT);
            dc.drawText(centerX, dateY, smallFont, dateText, Graphics.TEXT_JUSTIFY_CENTER);
            dc.drawText(centerX, timeY, smallFont, timeText, Graphics.TEXT_JUSTIFY_CENTER);
        }
    }

    private function formatClockTime(hour as Number, minute as Number, language as Application.Properties.ValueType, use12Hour as Boolean) as String {
        // Map midnight and noon to 12, and hours 13 through 23 to 1 through 11.
        var displayHour = use12Hour ? ((hour + 11) % 12) + 1 : hour;
        if (language == DATE_TIME_LANGUAGE_NUMBER) {
            var hourText = use12Hour ? displayHour.format("%d") : displayHour.format("%02d");
            var period = use12Hour ? (hour < 12 ? "AM" : "PM") : "";
            return hourText + ":" + minute.format("%02d") + period;
        }

        var useTraditional = language == DATE_TIME_LANGUAGE_TRADITIONAL;
        var hourSeparator = useTraditional ? "點" : "点";
        var timeText = chineseNumber(displayHour) + hourSeparator + chineseNumber(minute);
        if (use12Hour) {
            return CHINESE_TIME_PREFIXES[hour / 6] + timeText + "分";
        }
        return timeText + (useTraditional ? "時" : "时");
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

    private function getLetterColor(propertyKey as String) as Number {
        var value = Application.Properties.getValue(propertyKey);
        if (!(value instanceof String)) {
            return DEFAULT_LETTER_COLOR;
        }

        if (value.length() == 7 && value.substring(0, 1).equals("#")) {
            value = value.substring(1, 7) as String;
        }
        if (value.length() != 6) {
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
