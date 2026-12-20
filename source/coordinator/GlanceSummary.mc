import Toybox.Application;
import Toybox.Lang;
import Toybox.Time;

(:glance, :background)
module GlanceSummary {
    const LIGHTS_KEY = "glanceLights";
    const LIGHT_UPDATED_AT_KEY = "glanceLightsUpdatedAt";
    const TEMPERATURE_KEY = "glanceTemperature";
    const HUMIDITY_KEY = "glanceHumidity";
    const CLIMATE_UPDATED_AT_KEY = "glanceClimateUpdatedAt";
    const FINGERPRINT_KEY = "glanceFingerprint";

    function setLightSummary(summary as String or Null) as Void {
        discardPreviousConfiguration();
        set(LIGHTS_KEY, summary);
        setUpdatedAt(LIGHT_UPDATED_AT_KEY);
    }

    function setClimate(temperature as Object or Null, humidity as Object or Null) as Void {
        discardPreviousConfiguration();
        set(TEMPERATURE_KEY, temperature);
        set(HUMIDITY_KEY, humidity);
        setUpdatedAt(CLIMATE_UPDATED_AT_KEY);
    }

    function getLightSummary() as String or Null {
        return Application.Storage.getValue(LIGHTS_KEY) as String or Null;
    }

    function getLightUpdatedAt() as Number or Null {
        return Application.Storage.getValue(LIGHT_UPDATED_AT_KEY) as Number or Null;
    }

    function getTemperature() as String or Null {
        return Application.Storage.getValue(TEMPERATURE_KEY) as String or Null;
    }

    function getHumidity() as String or Null {
        return Application.Storage.getValue(HUMIDITY_KEY) as String or Null;
    }

    function getClimateUpdatedAt() as Number or Null {
        return Application.Storage.getValue(CLIMATE_UPDATED_AT_KEY) as Number or Null;
    }

    function isFromCurrentConfiguration() as Boolean {
        var fingerprint = Application.Storage.getValue(FINGERPRINT_KEY) as Number or Null;

        return fingerprint == Settings.calculateFingerprint();
    }

    function discardPreviousConfiguration() as Void {
        if (isFromCurrentConfiguration()) {
            return;
        }

        Application.Storage.deleteValue(LIGHTS_KEY);
        Application.Storage.deleteValue(TEMPERATURE_KEY);
        Application.Storage.deleteValue(HUMIDITY_KEY);
        Application.Storage.setValue(FINGERPRINT_KEY, Settings.calculateFingerprint());
    }

    function set(key as String, value as Object or Null) as Void {
        if (value instanceof String) {
            Application.Storage.setValue(key, value);
            return;
        }

        Application.Storage.deleteValue(key);
    }

    function setUpdatedAt(key as String) as Void {
        Application.Storage.setValue(key, Time.now().value());
    }
}
