// RunningDaysGlanceView.mc: the entry in the glance loop. Shows the next window,
// e.g. "Today 6:20-9:40a", or "Now-9:40a" if one is under way.
// Glances can't make web requests on their own; the background refresh keeps data fresh.

import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Time;
import Toybox.WatchUi;

(:glance)
class RunningDaysGlanceView extends WatchUi.GlanceView {

    function initialize() {
        GlanceView.initialize();
    }

    function onUpdate(dc as Dc) as Void {
        var h = dc.getHeight();
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(0, h / 4, Graphics.FONT_GLANCE, "RUNNING DAYS",
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(0, h * 3 / 4, Graphics.FONT_GLANCE, nextWindowText(),
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function nextWindowText() as String {
        var days = Windows.compute(Forecast.stored());
        if (days == null) {
            if (Forecast.location() == null) {
                return "Open to set location";
            }
            var err = Windows.errorText(Forecast.lastError());
            return err != null ? err : "Waiting for forecast";
        }
        var now = Time.now().value();
        for (var d = 0; d < days.size(); d++) {
            var ws = days[d];
            if (ws.size() > 0) {
                var w = ws[0];
                if (w[0] <= now) {
                    return "Now-" + Windows.clock(w[1], true);
                }
                return Windows.dayName(d) + " " + Windows.range(w);
            }
        }
        return "No window in " + Forecast.DAYS + " days";
    }
}
