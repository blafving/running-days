// Location.mc: finds roughly where the watch is and remembers it.
//
// In order of preference:
//   1. a current GPS fix (also what the simulator's Simulation > Set Position gives),
//   2. the location Garmin's weather (from the phone) was observed at, which costs no GPS,
//   3. the watch's last known GPS position, which may be old.
// Coordinates are rounded to 2 decimals (about 1 km) before being stored or sent anywhere.
// The background refresh can't look this up itself, so it uses the stored value.
// Moving more than about 10 km drops the stored forecast so the next look refetches it.

import Toybox.Application;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Position;
import Toybox.Weather;

module Location {

    // Looks up the location and stores it. Returns true if we have one (new or stored).
    function update() as Boolean {
        var info = Position.getInfo();
        var gps = usable(info.position) ? (info.position as Position.Location).toDegrees() : null;

        var deg = null as Array<Double>?;
        if (gps != null && info.accuracy >= Position.QUALITY_POOR) {
            deg = gps;
        }
        if (deg == null) {
            var cc = Weather.getCurrentConditions();
            if (cc != null && usable(cc.observationLocationPosition)) {
                deg = (cc.observationLocationPosition as Position.Location).toDegrees();
            }
        }
        if (deg == null && gps != null && info.accuracy != Position.QUALITY_NOT_AVAILABLE) {
            deg = gps;
        }
        if (deg == null) {
            return Forecast.location() != null;
        }

        var lat = round2(deg[0]);
        var lon = round2(deg[1]);
        var old = Forecast.location();
        if (old != null && (abs((old[0] as Float) - lat) > 0.1 || abs((old[1] as Float) - lon) > 0.1)) {
            Application.Storage.deleteValue(Forecast.KEY_FORECAST);   // forecast was for elsewhere
        }
        Application.Storage.setValue(Forecast.KEY_LOCATION, [lat, lon]);
        return true;
    }

    // (0, 0) means "unknown" on some firmware.
    function usable(p as Position.Location?) as Boolean {
        if (p == null) {
            return false;
        }
        var d = p.toDegrees();
        return !(d[0] == 0 && d[1] == 0);
    }

    function abs(x as Float) as Float {
        return x < 0 ? -x : x;
    }

    function round2(x as Double) as Float {
        return (Math.round(x * 100) / 100).toFloat();
    }
}
