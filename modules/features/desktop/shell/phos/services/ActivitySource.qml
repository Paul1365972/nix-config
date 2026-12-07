import QtQuick

QtObject {
    required property var activity
    property bool active: true
    property string held: ""

    readonly property var offered: active ? activity : null

    onOfferedChanged: {
        const id = offered?.id ?? "";
        if (held !== id)
            Activity.remove(held);
        held = id;
        if (offered)
            Activity.register(offered);
    }
    Component.onDestruction: Activity.remove(held)
}
