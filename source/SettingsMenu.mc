// SettingsMenu.mc: the on-watch settings. Tap the full view (or hold the lower button)
// to open it; pick a setting, then pick its new value from a list.

import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

// Opens the settings menu from the full view.
class RunningDaysDelegate extends WatchUi.BehaviorDelegate {

    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onSelect() as Boolean {
        return onMenu();
    }

    function onMenu() as Boolean {
        var menu = new WatchUi.Menu2({:title => "Settings"});
        addItem(menu, Settings.MIN_MINUTES, "Shortest run");
        addItem(menu, Settings.MIN_FEELS, "Coolest feels-like");
        addItem(menu, Settings.MAX_FEELS, "Warmest feels-like");
        addItem(menu, Settings.EARLIEST, "Earliest start");
        addItem(menu, Settings.LATEST, "Latest finish");
        // On/off settings use a toggle instead of a value list.
        menu.addItem(new WatchUi.ToggleMenuItem("Run in rain", {:enabled => "Yes", :disabled => "No"},
            Settings.RUN_IN_RAIN, Settings.runInRain(), null));
        WatchUi.pushView(menu, new SettingsMenuDelegate(), WatchUi.SLIDE_UP);
        return true;
    }

    private function addItem(menu as WatchUi.Menu2, key as String, label as String) as Void {
        menu.addItem(new WatchUi.MenuItem(label, SettingValues.format(key, SettingValues.current(key)), key, null));
    }
}

// The choices for each setting, and how to show them.
module SettingValues {

    function current(key as String) as Number {
        if (key.equals(Settings.MIN_MINUTES)) { return Settings.minMinutes(); }
        if (key.equals(Settings.MIN_FEELS)) { return Settings.minFeels(); }
        if (key.equals(Settings.MAX_FEELS)) { return Settings.maxFeels(); }
        if (key.equals(Settings.EARLIEST)) { return Settings.earliestHour(); }
        return Settings.latestHour();
    }

    // [first, last, step]
    function choices(key as String) as Array<Number> {
        if (key.equals(Settings.MIN_MINUTES)) { return [15, 180, 15]; }
        if (key.equals(Settings.MIN_FEELS)) { return [0, Settings.maxFeels() - 2, 2]; }
        if (key.equals(Settings.MAX_FEELS)) { return [Settings.minFeels() + 2, 110, 2]; }
        if (key.equals(Settings.EARLIEST)) { return [0, Settings.latestHour() - 1, 1]; }
        return [Settings.earliestHour() + 1, 24, 1];
    }

    function format(key as String, v as Number) as String {
        if (key.equals(Settings.MIN_MINUTES)) {
            return v < 60 ? v + " min" : (v / 60) + "h" + (v % 60 == 0 ? "" : " " + (v % 60) + "m");
        }
        if (key.equals(Settings.EARLIEST) || key.equals(Settings.LATEST)) {
            if (v == 0 || v == 24) { return "Midnight"; }
            if (v == 12) { return "Noon"; }
            return (v % 12) + (v < 12 ? " am" : " pm");
        }
        return v + "°F";
    }
}

// Handles a pick in the settings list: opens the list of values for that setting.
class SettingsMenuDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var key = item.getId() as String;
        if (item instanceof WatchUi.ToggleMenuItem) {
            // The menu has already flipped the toggle; just save its new state.
            Application.Properties.setValue(key, item.isEnabled());
            return;
        }
        var c =SettingValues.choices(key);
        var cur = SettingValues.current(key);
        var menu = new WatchUi.Menu2({:title => item.getLabel()});
        var focus = 0;
        var i = 0;
        for (var v = c[0]; v <= c[1]; v += c[2]) {
            menu.addItem(new WatchUi.MenuItem(SettingValues.format(key, v), null, v, null));
            if (v == cur) { focus = i; }
            i++;
        }
        menu.setFocus(focus);
        WatchUi.pushView(menu, new ValueMenuDelegate(key, item), WatchUi.SLIDE_LEFT);
    }
}

// Handles a pick in a value list: saves it and goes back to the settings list.
class ValueMenuDelegate extends WatchUi.Menu2InputDelegate {

    private var _key as String;
    private var _parentItem as WatchUi.MenuItem;

    function initialize(key as String, parentItem as WatchUi.MenuItem) {
        Menu2InputDelegate.initialize();
        _key = key;
        _parentItem = parentItem;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var v = item.getId() as Number;
        Application.Properties.setValue(_key, v);
        _parentItem.setSubLabel(SettingValues.format(_key, v));
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
