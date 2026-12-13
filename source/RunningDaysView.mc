// RunningDaysView.mc: the full-screen view. One row per day, today first:
//   Today  6:20-9:40a        (green: a running day)
//   Wed    no window         (gray)
// Opening it refreshes the location, and the forecast if it is over 2 hours old.

import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Time;
import Toybox.WatchUi;

class RunningDaysView extends WatchUi.View {

    private var _loading as Boolean = false;

    function initialize() {
        View.initialize();
    }

    // Called each time the view comes on screen, including after leaving settings.
    function onShow() as Void {
        var haveLocation = Location.update();
        if (haveLocation && Forecast.isStale() && !_loading) {
            _loading = Forecast.fetch(method(:onFetched));
        }
    }

    function onFetched(ok as Boolean) as Void {
        _loading = false;
        WatchUi.requestUpdate();
    }

    // There is no retained layout: every call redraws everything.
    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();

        var w = dc.getWidth();
        var cx = w / 2;
        var center = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;

        var title = WatchUi.loadResource(Rez.Strings.AppName) as String;
        dc.drawText(cx, 62, Graphics.FONT_SMALL, title, center);

        var days = Windows.compute(Forecast.stored());
        if (days == null) {
            dc.drawText(cx, dc.getHeight() / 2, Graphics.FONT_SMALL, emptyText(), center);
        } else {
            // Rows from y=120 to y=340 fit inside the round screen at this font size.
            for (var d = 0; d < days.size(); d++) {
                var y = 120 + d * 55;
                var ws = days[d];
                dc.setColor(ws.size() > 0 ? Graphics.COLOR_GREEN : Graphics.COLOR_DK_GRAY,
                    Graphics.COLOR_TRANSPARENT);
                dc.drawText(cx - 85, y, Graphics.FONT_SMALL, Windows.dayName(d),
                    Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);
                dc.drawText(cx - 65, y, Graphics.FONT_SMALL, Windows.dayText(ws),
                    Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
            }
        }

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, 395, Graphics.FONT_XTINY, footerText(), center);
    }

    private function emptyText() as String {
        if (_loading) {
            return "Getting forecast...";
        }
        if (Forecast.location() == null) {
            return "No location yet";
        }
        var err = Windows.errorText(Forecast.lastError());
        return err != null ? err : "No forecast yet";
    }

    // Settings summary, plus forecast age or the last error.
    private function footerText() as String {
        // e.g. "30m 50-92° dry" ("dry" = rainy hours are skipped)
        var s = Settings.minMinutes() + "m " + Settings.minFeels() + "-" + Settings.maxFeels() + "°"
            + (Settings.runInRain() ? "" : " dry");
        var fc = Forecast.stored();
        if (_loading) {
            return s + " · updating";
        }
        var err = Windows.errorText(Forecast.lastError());
        if (fc != null && err != null) {
            return s + " · " + err;
        }
        if (fc != null) {
            var mins = (Time.now().value() - (fc["at"] as Number)) / 60;
            return s + " · " + (mins < 60 ? mins + "m ago" : (mins / 60) + "h ago");
        }
        return s;
    }
}
