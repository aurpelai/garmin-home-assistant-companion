import Toybox.Lang;
import Toybox.Time;

(:glance)
module Freshness {
    enum Period {
        FAST_CHANGING = 20 * 60,
        SLOW_CHANGING = 60 * 60
    }

    function isStale(updatedAt as Number or Null, period as Period) as Boolean {
        return updatedAt == null || Time.now().value() - updatedAt > period;
    }
}
