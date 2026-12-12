// RunningDaysGlanceView.mc: the one-line entry in the glance loop.
// Later it will show the next window, e.g. "Today 6:20–9:40a".

import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// The whole class is annotated (:glance) so it is available in glance memory.
(:glance)
class RunningDaysGlanceView extends WatchUi.GlanceView {

    function initialize() {
        GlanceView.initialize();
    }

    // A glance's dc is a short, wide strip, not the full screen.
    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            0,
            dc.getHeight() / 2,
            Graphics.FONT_GLANCE,
            "Running Days",
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER
        );
    }
}
