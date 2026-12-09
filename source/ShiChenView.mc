import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

class ShiChenView extends WatchUi.WatchFace {

    private const BRANCHES = ["子", "丑", "寅", "卯", "辰", "巳", "午", "未", "申", "酉", "戌", "亥"];
    private const QUARTERS = ["初刻", "壹刻", "贰刻", "叁刻"];
    private const ROW_GAP_PERCENT = -1.5; // Extra space between rows, as a percentage of screen height.
    private var timeFont as FontResource?;

    function initialize() {
        WatchFace.initialize();
    }

    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.WatchFace(dc));
        timeFont = WatchUi.loadResource(Rez.Fonts.ShiChenTime) as FontResource;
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
        var rowGap = dc.getHeight() * ROW_GAP_PERCENT / 100;
        var upperRowShift = rowGap / 2;
        dc.setColor(Application.Properties.getValue("ForegroundColor") as Number, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, centerY - rowHeight - upperRowShift, font, hourRow, Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(centerX, centerY + (rowGap - upperRowShift), font, quarterRow, Graphics.TEXT_JUSTIFY_CENTER);
    }

}
