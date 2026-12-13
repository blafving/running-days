// RunningDaysServiceDelegate.mc: runs in the background every 2 hours (see RunningDaysApp)
// so the glance has a fresh forecast without opening the app.
// Background code gets only 64 KB on the Venu 3, so it does nothing but the fetch.

import Toybox.Background;
import Toybox.Lang;
import Toybox.System;

(:background)
class RunningDaysServiceDelegate extends System.ServiceDelegate {

    function initialize() {
        ServiceDelegate.initialize();
    }

    function onTemporalEvent() as Void {
        if (!Forecast.fetch(method(:onDone))) {
            Background.exit(false);    // no location stored yet
        }
    }

    // Forecast already saved it to Storage; this just tells the app to redraw.
    function onDone(ok as Boolean) as Void {
        Background.exit(ok);
    }
}
