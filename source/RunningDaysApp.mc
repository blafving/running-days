// RunningDaysApp.mc: the entry point named in manifest.xml (entry="RunningDaysApp").
// The system creates ONE instance of this class and calls these methods.

// "import" brings a Toybox module's names into scope, so we can write
// AppBase instead of Toybox.Application.AppBase.
import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class RunningDaysApp extends Application.AppBase {

    // Constructor. In Monkey C you must call the parent's initialize() yourself.
    function initialize() {
        AppBase.initialize();
    }

    // Called when the app starts and stops. `state` is mostly unused for widgets.
    // "as Dictionary?" is an optional type annotation; "?" means "may be null".
    function onStart(state as Dictionary?) as Void {
    }

    function onStop(state as Dictionary?) as Void {
    }

    // Full-screen view, shown when you tap the glance. Returns [view] or [view, input delegate].
    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [new RunningDaysView()];
    }

    // The one-line glance in the widget loop.
    // (:glance) is an annotation: it tells the compiler this code must also be loaded
    // into the much smaller glance memory budget. Anything the glance touches needs it.
    (:glance)
    function getGlanceView() as [GlanceView] or [GlanceView, GlanceViewDelegate] or Null {
        return [new RunningDaysGlanceView()];
    }
}
