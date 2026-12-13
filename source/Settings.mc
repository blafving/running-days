// Settings.mc: reads the user's settings (resources/properties.xml holds the defaults).
// The on-watch menu (SettingsMenu.mc) writes them with Properties.setValue().

import Toybox.Application;
import Toybox.Lang;

(:glance, :background)
module Settings {

    const MIN_MINUTES = "MinMinutes";
    const MIN_FEELS = "MinFeelsF";
    const MAX_FEELS = "MaxFeelsF";
    const EARLIEST = "EarliestHour";
    const LATEST = "LatestHour";
    const RUN_IN_RAIN = "RunInRain";

    // An hour counts as rainy when its chance of rain (or snow) is at least this, in %.
    const RAIN_CHANCE = 50;

    // Returns the stored value, or `fallback` if it is missing or not a number.
    function get(key as String, fallback as Number) as Number {
        try {
            var v = Application.Properties.getValue(key);
            if (v instanceof Number) {
                return v;
            }
        } catch (e) {
        }
        return fallback;
    }

    function minMinutes() as Number { return get(MIN_MINUTES, 30); }
    function minFeels() as Number { return get(MIN_FEELS, 50); }
    function maxFeels() as Number { return get(MAX_FEELS, 92); }
    function earliestHour() as Number { return get(EARLIEST, 5); }
    function latestHour() as Number { return get(LATEST, 21); }

    // true = rain is fine, so it doesn't rule out a window.
    function runInRain() as Boolean {
        try {
            var v = Application.Properties.getValue(RUN_IN_RAIN);
            if (v instanceof Boolean) {
                return v;
            }
        } catch (e) {
        }
        return false;
    }
}
