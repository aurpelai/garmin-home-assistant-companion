import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

(:glance)
class GlanceView extends WatchUi.GlanceView {
    private const ICON_GAP = 8;
    private const STALE_COLOR = Graphics.COLOR_DK_GRAY;

    private var _titleFont as Graphics.VectorFont;
    private var _statusFont as Graphics.VectorFont;

    function initialize() {
        GlanceView.initialize();

        var fontSizes = WatchUi.loadResource(Rez.JsonData.VectorFontSizes) as Dictionary;
        _titleFont = Graphics.getVectorFont({
            :face => ["RobotoCondensedBold", "RobotoRegular"],
            :size => fontSizes.get("small") as Number
        }) as Graphics.VectorFont;
        _statusFont = Graphics.getVectorFont({
            :face => ["RobotoCondensedRegular", "RobotoRegular"],
            :size => fontSizes.get("medium") as Number
        }) as Graphics.VectorFont;
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        GlanceView.onUpdate(dc);
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);

        var rows = buildStatusRows();
        var height = dc.getHeight();
        var lineCount = rows.size() + 1;

        drawTitle(dc, height / (lineCount + 1));

        for (var index = 0; index < rows.size(); index++) {
            var y = (index + 2) * height / (lineCount + 1);
            drawRow(dc, y, rows[index]);
        }
    }

    private function buildStatusRows() as Array<StatusRow> {
        if (!Settings.isConfigured()) {
            return [buildRow(Rez.Drawables.GlanceInfo, Graphics.COLOR_YELLOW, Rez.Strings.GlanceSetupIncomplete,
                false)];
        }

        if (!System.getDeviceSettings().phoneConnected) {
            return [buildRow(Rez.Drawables.GlanceError, Graphics.COLOR_RED, Rez.Strings.GlancePhoneDisconnected,
                false)];
        }

        if (!GlanceSummary.isFromCurrentConfiguration()) {
            return [];
        }

        var rows = [] as Array<StatusRow>;

        var lightRow = buildLightRow();
        if (lightRow != null) {
            rows.add(lightRow);
        }

        var climateRow = buildClimateRow();
        if (climateRow != null) {
            rows.add(climateRow);
        }

        return rows;
    }

    private function buildLightRow() as StatusRow or Null {
        var summary = GlanceSummary.getLightSummary();
        if (summary == null) {
            return null;
        }

        var icon = summary.equals(LightSummary.SOME_ON)
            ? Rez.Drawables.GlanceLightsSome
            : Rez.Drawables.GlanceLightsAll;
        var tint = summary.equals(LightSummary.ALL_OFF)
            ? Graphics.COLOR_LT_GRAY
            : Graphics.COLOR_YELLOW;
        var text = summary.equals(LightSummary.ALL_ON)
            ? Rez.Strings.GlanceAllLightsOn
            : summary.equals(LightSummary.SOME_ON)
                ? Rez.Strings.GlanceSomeLightsOn
                : Rez.Strings.GlanceAllLightsOff;

        var updatedAt = Application.Storage.getValue(GlanceSummary.LIGHT_UPDATED_AT_KEY) as Number or Null;

        return buildRow(icon, tint, text, Freshness.isStale(updatedAt, Freshness.FAST_CHANGING));
    }

    private function buildClimateRow() as StatusRow or Null {
        var temperature = GlanceSummary.getTemperature();
        var humidity = GlanceSummary.getHumidity();
        var items = [] as Array<StatusItem>;

        if (temperature != null) {
            items.add(new StatusItem(
                Rez.Drawables.GlanceThermometer,
                Graphics.COLOR_ORANGE,
                temperature
            ));
        }
        if (humidity != null) {
            items.add(new StatusItem(
                Rez.Drawables.GlanceHumidity,
                Graphics.COLOR_BLUE,
                humidity
            ));
        }

        if (items.size() == 0) {
            return null;
        }

        var updatedAt = Application.Storage.getValue(GlanceSummary.CLIMATE_UPDATED_AT_KEY) as Number or Null;

        return new StatusRow(items, Freshness.isStale(updatedAt, Freshness.SLOW_CHANGING));
    }

    private function buildRow(icon as ResourceId, tint as Number, text as ResourceId, isStale as Boolean) as StatusRow {
        return new StatusRow([new StatusItem(icon, tint, WatchUi.loadResource(text) as String)], isStale);
    }

    private function drawTitle(dc as Graphics.Dc, y as Number) as Void {
        dc.drawText(0, y, _titleFont, WatchUi.loadResource(Rez.Strings.AppName) as String,
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    private function drawRow(dc as Graphics.Dc, y as Number, row as StatusRow) as Void {
        var items = row.items;
        var columnWidth = dc.getWidth() / items.size();
        dc.setColor(row.isStale ? STALE_COLOR : Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);

        for (var index = 0; index < items.size(); index++) {
            var item = items[index];
            var x = columnWidth * index;
            var icon = WatchUi.loadResource(item.icon) as BitmapResource;
            dc.drawBitmap2(x, y - icon.getHeight() / 2, icon,
                { :tintColor => row.isStale ? STALE_COLOR : item.tint });
            dc.drawText(x + icon.getWidth() + ICON_GAP, y, _statusFont, item.text,
                Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        }
    }
}
