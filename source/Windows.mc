// Windows.mc: the core logic. Finds the running windows in the stored forecast.
//
// A window is a stretch of time where:
//   - the feels-like temperature stays between MinFeelsF and MaxFeelsF,
//   - unless RunInRain is on, the chance of rain or snow stays under 50% (Settings.RAIN_CHANCE),
//   - it falls between EarliestHour and LatestHour on that day,
//   - it hasn't already passed (for today), and
//   - it lasts at least MinMinutes.
// A day with at least one window is a running day.
//
// The forecast is hourly. Between hours we assume the temperature changes in a straight
// line and check every 5 minutes, so a window can start at, say, 6:20.

import Toybox.Communications;
import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;

(:glance)
module Windows {

    const STEP_SEC = 5 * 60;
    const HOUR_SEC = 3600;
    const DAY_SEC = 24 * 3600;

    // Returns one entry per day (today first), each an array of [startSec, endSec] windows
    // (Unix times). Returns null if there is no forecast yet.
    function compute(fc as Dictionary?) as Array<Array<Array<Number>>>? {
        if (fc == null) {
            return null;
        }
        var t0 = fc["t0"] as Number;
        var f = fc["f"] as Array<Number>;
        // null when rain doesn't matter (setting on, or an old forecast without it)
        var p = Settings.runInRain() ? null : fc["p"] as Array<Number>?;
        var tLast = t0 + (f.size() - 1) * HOUR_SEC;

        var lo = Settings.minFeels() * 10;
        var hi = Settings.maxFeels() * 10;
        var minDur = Settings.minMinutes() * 60;
        var earliest = Settings.earliestHour();
        var latest = Settings.latestHour();

        var now = Time.now().value();
        var today = Time.today().value();
        var days = [] as Array<Array<Array<Number>>>;

        for (var d = 0; d < Forecast.DAYS; d++) {
            var dayStart = midnight(today + d * DAY_SEC);
            var from = dayStart + earliest * HOUR_SEC;
            var to = dayStart + latest * HOUR_SEC;
            if (from < now) {
                from = ((now + STEP_SEC - 1) / STEP_SEC) * STEP_SEC;   // next 5-minute mark
            }
            if (from < t0) { from = t0; }
            if (to > tLast) { to = tLast; }

            var windows = [] as Array<Array<Number>>;
            var runStart = null as Number?;
            var lastOk = 0;
            for (var t = from; t <= to; t += STEP_SEC) {
                var v = feelsAt(t0, f, t);
                if (v != null && v >= lo && v <= hi && !isRainy(t0, p, t)) {
                    if (runStart == null) { runStart = t; }
                    lastOk = t;
                } else if (runStart != null) {
                    addIfLongEnough(windows, runStart, lastOk, minDur);
                    runStart = null;
                }
            }
            if (runStart != null) {
                addIfLongEnough(windows, runStart, lastOk, minDur);
            }
            days.add(windows);
        }
        return days;
    }

    function addIfLongEnough(windows as Array<Array<Number>>, s as Number, e as Number, minDur as Number) as Void {
        if (e - s >= minDur) {
            windows.add([s, e]);
        }
    }

    // Feels-like × 10 at time t, straight-line between the hourly values. Null if unknown.
    function feelsAt(t0 as Number, f as Array<Number>, t as Number) as Number? {
        var i = (t - t0) / HOUR_SEC;
        if (i < 0 || i >= f.size()) {
            return null;
        }
        var a = f[i];
        if (a == Forecast.MISSING) {
            return null;
        }
        var frac = (t - t0) % HOUR_SEC;
        if (frac == 0 || i + 1 >= f.size()) {
            return a;
        }
        var b = f[i + 1];
        if (b == Forecast.MISSING) {
            return null;
        }
        return a + (b - a) * frac / HOUR_SEC;
    }

    // True if time t falls in an hour with a high chance of rain or snow.
    // p[i] is for the hour ending at t0 + i hours, so round t up to the next hour.
    function isRainy(t0 as Number, p as Array<Number>?, t as Number) as Boolean {
        if (p == null) {
            return false;
        }
        var i = (t - t0 + HOUR_SEC - 1) / HOUR_SEC;
        return i >= 0 && i < p.size() && p[i] >= Settings.RAIN_CHANCE;
    }

    // today + n×24h lands an hour off midnight across a daylight-saving change; fix that.
    function midnight(t as Number) as Number {
        var h = Gregorian.info(new Time.Moment(t), Time.FORMAT_SHORT).hour as Number;
        if (h == 23) { return t + HOUR_SEC; }
        if (h == 1) { return t - HOUR_SEC; }
        return t;
    }

    // ---- Formatting ----

    // "Today", "Tomorrow", then "Tue", "Wed"...
    function dayName(d as Number) as String {
        if (d == 0) { return "Today"; }
        if (d == 1) { return "Tmrw"; }
        var t = midnight(Time.today().value() + d * DAY_SEC) + 12 * HOUR_SEC;
        return Gregorian.info(new Time.Moment(t), Time.FORMAT_MEDIUM).day_of_week as String;
    }

    // 6:20a, 7a, 12p
    function clock(t as Number, withSuffix as Boolean) as String {
        var info = Gregorian.info(new Time.Moment(t), Time.FORMAT_SHORT);
        var h = info.hour as Number;
        var m = info.min as Number;
        var h12 = h % 12 == 0 ? 12 : h % 12;
        var s = m == 0 ? h12.toString() : h12.toString() + ":" + m.format("%02d");
        if (withSuffix) {
            s += h < 12 ? "a" : "p";
        }
        return s;
    }

    // "6:20-9:40a", or "11a-1:30p" when it crosses noon
    function range(w as Array<Number>) as String {
        var sameHalf = (hourOf(w[0]) < 12) == (hourOf(w[1]) < 12);
        return clock(w[0], !sameHalf) + "-" + clock(w[1], true);
    }

    function hourOf(t as Number) as Number {
        return Gregorian.info(new Time.Moment(t), Time.FORMAT_SHORT).hour as Number;
    }

    // Short text for a day's windows: "6:20-9:40a, 6-8p" (+n if there are more).
    function dayText(windows as Array<Array<Number>>) as String {
        if (windows.size() == 0) {
            return "no window";
        }
        var s = range(windows[0]);
        if (windows.size() > 1) {
            s += ", " + range(windows[1]);
        }
        if (windows.size() > 2) {
            s += " +" + (windows.size() - 2);
        }
        return s;
    }

    // Message for the last fetch error, or null if there isn't one.
    function errorText(code as Number?) as String? {
        if (code == null) { return null; }
        if (code == Communications.BLE_CONNECTION_UNAVAILABLE) { return "No phone connection"; }
        if (code == Communications.NETWORK_REQUEST_TIMED_OUT
            || code == Communications.BLE_HOST_TIMEOUT
            || code == Communications.BLE_SERVER_TIMEOUT) { return "Phone has no internet"; }
        return "Forecast error " + code;
    }
}
