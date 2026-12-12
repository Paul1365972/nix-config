pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import "NotificationText.js" as NotificationText

Singleton {
    id: root

    readonly property list<Notification> history: server.trackedNotifications.values.filter(notification => !notification.transient).reverse()
    property list<Notification> popups: []
    readonly property int count: history.length
    readonly property alias popupModel: popupModel

    readonly property var arrivals: Object.create(null)
    property var mutes: Object.create(null)
    property string copied: ""

    readonly property bool burstMuting: Settings.notificationBurstMuting
    readonly property int burstLimit: 5
    readonly property int burstWindow: 60 * 1000
    readonly property int muteDuration: 10 * 60 * 1000
    readonly property var mutedSenders: Object.keys(mutes)
        .filter(sender => burstMuting && mutes[sender].until > Shell.now.getTime())
        .map(sender => ({ sender: sender, heldBack: mutes[sender].heldBack, minutesLeft: Math.max(1, Math.floor((mutes[sender].until - Shell.now.getTime()) / 60000)) }))

    function dismissPopup(notification: Notification): void {
        popups = popups.filter(candidate => candidate !== notification);
        if (notification.transient)
            notification.expire();
    }

    function readHistory(): void {
        popups = popups.filter(notification => notification.transient);
    }

    function clearAll(): void {
        for (const notification of history.slice())
            notification.dismiss();
    }

    function sender(notification: Notification): string {
        return notification.appName || notification.desktopEntry || "Unnamed application";
    }

    function burstMuted(notification: Notification): bool {
        if (!burstMuting)
            return false;
        const name = sender(notification);
        const now = Date.now();
        const mute = mutes[name];
        if (mute !== undefined && mute.until > now) {
            mutes = Object.assign(Object.create(null), mutes, { [name]: { until: mute.until, heldBack: mute.heldBack + 1 } });
            return true;
        }
        arrivals[name] = (arrivals[name] ?? []).filter(time => now - time < burstWindow).concat([now]);
        if (arrivals[name].length <= burstLimit)
            return false;
        delete arrivals[name];
        mutes = Object.assign(Object.create(null), mutes, { [name]: { until: now + muteDuration, heldBack: 1 } });
        for (const popup of popups.filter(candidate => sender(candidate) === name))
            dismissPopup(popup);
        return true;
    }

    function unmute(name: string): void {
        const remaining = Object.assign(Object.create(null), mutes);
        delete remaining[name];
        mutes = remaining;
    }

    function copy(text: string): void {
        Quickshell.execDetached(["wl-copy", "--", text]);
        copied = text;
        forgetCopy.restart();
    }

    function open(link: string): void {
        if (NotificationText.opens(link))
            Qt.openUrlExternally(link);
    }

    ScriptModel {
        id: popupModel
        values: Array.from(root.popups)
    }

    Timer {
        id: forgetCopy
        interval: 1600
        onTriggered: root.copied = ""
    }

    NotificationServer {
        id: server

        keepOnReload: true
        actionsSupported: true
        bodyMarkupSupported: true
        bodyHyperlinksSupported: true
        imageSupported: true
        persistenceSupported: true

        onNotification: notification => {
            notification.tracked = true;
            notification.closed.connect(() => root.popups = root.popups.filter(candidate => candidate !== notification));
            if (notification.lastGeneration || (Shell.active === "calendar" && !notification.transient))
                return;
            const quiet = root.burstMuted(notification) || Settings.doNotDisturb;
            if (quiet && notification.urgency !== NotificationUrgency.Critical) {
                if (notification.transient)
                    notification.expire();
                return;
            }
            if (root.popups.includes(notification))
                root.popups = root.popups.filter(candidate => candidate !== notification);
            if (root.popups.length === 4)
                root.dismissPopup(root.popups[3]);
            root.popups = [notification, ...root.popups];
        }
    }
}
