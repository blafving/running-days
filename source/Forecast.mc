// Forecast.mc: gets the hourly feels-like forecast from Open-Meteo and keeps it in Storage.
//
// Garmin's own Toybox.Weather has no hourly feels-like temperature and only covers about
// a day, so we ask Open-Meteo (free, no key) through the phone with makeWebRequest.
//
// What we store under "fc" (small enough for the 8 KB background limit and glance memory):
//   "t0" = Unix time of the first hour (local midnight today, where the forecast is)
//   "f"  = feels-like °F × 10 for each hour, as whole numbers (-9999 = missing)
//   "p"  = chance of rain or snow (%) for each hour. Open-Meteo gives it for the hour
//          ending at that time, so p[i] covers the hour before t0 + i hours.
//   "at" = Unix time we fetched it
// Windows are worked out from this when drawing, so a settings change applies at once.

import Toybox.Application;
import Toybox.Communications;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Time;

(:glance, :background)
module Forecast {

    const KEY_FORECAST = "fc";
    const KEY_LOCATION = "loc";   // [lat, lon], already rounded
    const KEY_ERROR = "err";      // last fetch error code (Number), or null after success

    const MISSING = -9999;
    const DAYS = 5;               // today + the next four days
    const MAX_AGE_SEC = 2 * 3600; // refetch when the forecast is older than this

    function stored() as Dictionary? {
        return Application.Storage.getValue(KEY_FORECAST) as Dictionary?;
    }

    function location() as Array? {
        return Application.Storage.getValue(KEY_LOCATION) as Array?;
    }

    function lastError() as Number? {
        return Application.Storage.getValue(KEY_ERROR) as Number?;
    }

    function isStale() as Boolean {
        var fc = stored();
        if (fc == null || fc["p"] == null) {   // no "p": saved before rain was added
            return true;
        }
        return Time.now().value() - (fc["at"] as Number) > MAX_AGE_SEC;
    }

    // Starts a fetch. `done` is called with true or false when it finishes.
    // Returns false (and calls nothing) if we don't know where the watch is yet.
    function fetch(done as Method(ok as Boolean) as Void) as Boolean {
        var loc = location();
        if (loc == null) {
            return false;
        }
        new Fetcher(done).start(loc[0] as Float, loc[1] as Float);
        return true;
    }

    // makeWebRequest calls back a method on an object, so the request lives in a class.
    class Fetcher {
        private var _done as Method(ok as Boolean) as Void;

        function initialize(done as Method(ok as Boolean) as Void) {
            _done = done;
        }

        function start(lat as Float, lon as Float) as Void {
            Communications.makeWebRequest(
                "https://api.open-meteo.com/v1/forecast",
                {
                    "latitude" => lat.format("%.2f"),
                    "longitude" => lon.format("%.2f"),
                    "hourly" => "apparent_temperature,precipitation_probability",
                    "temperature_unit" => "fahrenheit",
                    "timezone" => "auto",          // days start at local midnight
                    "forecast_days" => DAYS,
                    "timeformat" => "unixtime"
                },
                {
                    :method => Communications.HTTP_REQUEST_METHOD_GET,
                    :responseType => Communications.HTTP_RESPONSE_CONTENT_TYPE_JSON
                },
                method(:onReceive)
            );
        }

        function onReceive(code as Number, data as Dictionary or String or Null) as Void {
            var ok = false;
            if (code == 200 && data instanceof Dictionary) {
                ok = save(data);
                if (!ok) {
                    code = 0;    // 200 but not the shape we expected
                }
            }
            Application.Storage.setValue(KEY_ERROR, ok ? null : code);
            _done.invoke(ok);
        }

        // Turns Open-Meteo's JSON into our compact form and stores it.
        private function save(data as Dictionary) as Boolean {
            var hourly = data["hourly"] as Dictionary?;
            if (hourly == null) {
                return false;
            }
            var times = hourly["time"] as Array?;
            var temps = hourly["apparent_temperature"] as Array?;
            var rain = hourly["precipitation_probability"] as Array?;
            if (times == null || temps == null || rain == null || times.size() == 0
                || times.size() != temps.size() || times.size() != rain.size()) {
                return false;
            }
            var n = temps.size();
            var f = new Array<Number>[n];
            var p = new Array<Number>[n];
            for (var i = 0; i < n; i++) {
                var t = temps[i];
                f[i] = (t == null) ? MISSING : Math.round((t as Numeric).toFloat() * 10).toNumber();
                var r = rain[i];
                p[i] = (r == null) ? 0 : (r as Numeric).toNumber();   // unknown: assume dry
            }
            Application.Storage.setValue(KEY_FORECAST, {
                "t0" => (times[0] as Numeric).toNumber(),
                "f" => f,
                "p" => p,
                "at" => Time.now().value()
            });
            return true;
        }
    }
}
