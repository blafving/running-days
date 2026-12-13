// RunningDaysApp.mc: the entry point named in manifest.xml (entry="RunningDaysApp").
// The system creates ONE instance of this class and calls these methods.
// The same class is also loaded for the glance and for the background refresh, so it is
// annotated (:background) and must not touch anything heavy when created.

import Toybox.Application;
import Toybox.Background;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.WatchUi;

(:background)
class RunningDaysApp extends Application.AppBase {

    const REFRESH = 2 * 3600;   // background refresh interval, seconds

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Dictionary?) as Void {
    }

    function onStop(state as Dictionary?) as Void {
    }

    // Full-screen view, shown when you tap the glance.
    function getInitialView() as [Views] or [Views, InputDelegates] {
        scheduleRefresh();
        return [new RunningDaysView(), new RunningDaysDelegate()];
    }

    (:glance)
    function getGlanceView() as [GlanceView] or [GlanceView, GlanceViewDelegate] or Null {
        scheduleRefresh();
        return [new RunningDaysGlanceView()];
    }

    // The code that runs in the background process.
    function getServiceDelegate() as [System.ServiceDelegate] {
        return [new RunningDaysServiceDelegate()];
    }

    // A background fetch finished: redraw whatever is showing.
    function onBackgroundData(data as Application.PersistableType) as Void {
        WatchUi.requestUpdate();
    }

    // Settings changed (on the watch or, if published, in the phone app).
    function onSettingsChanged() as Void {
        WatchUi.requestUpdate();
    }

    (:glance)
    function scheduleRefresh() as Void {
        if (Background.getTemporalEventRegisteredTime() == null) {
            Background.registerForTemporalEvent(new Time.Duration(REFRESH));
        }
    }
}
