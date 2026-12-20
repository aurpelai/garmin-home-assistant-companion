import Toybox.Lang;

(:glance)
class StatusRow {
    public var items as Array<StatusItem>;
    public var isStale as Boolean;

    function initialize(items as Array<StatusItem>, isStale as Boolean) {
        self.items = items;
        self.isStale = isStale;
    }
}
