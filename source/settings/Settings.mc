import Toybox.Application;
import Toybox.Lang;

// The user config only: the URL and token the user edits in Properties.
(:glance, :background)
module Settings {

    function resolveBaseUrl() as String {
        var value = Application.Properties.getValue("haBaseUrl") as String or Null;
        return (value == null)
            ? ""
            : trimTrailingSlash(value);
    }

    function getToken() as String {
        var value = Application.Properties.getValue("haToken") as String or Null;
        return (value == null)
            ? ""
            : value;
    }

    function isConfigured() as Boolean {
        return !resolveBaseUrl().equals("") && !getToken().equals("");
    }

    function calculateFingerprint() as Number {
        return (resolveBaseUrl() + "\n" + getToken()).hashCode();
    }

    function trimTrailingSlash(url as String) as String {
        while (url.length() > 0 && (url.substring(url.length() - 1, url.length()) as String).equals("/")) {
            url = url.substring(0, url.length() - 1) as String;
        }
        return url;
    }

}
