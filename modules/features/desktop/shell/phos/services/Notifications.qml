pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root

    readonly property list<Notification> history: server.trackedNotifications.values.filter(notification => !notification.transient).reverse()
    property list<Notification> popups: []
    readonly property int count: history.length

    function dismissPopup(notification: Notification): void {
        popups = popups.filter(candidate => candidate !== notification);
        if (notification.transient)
            notification.expire();
    }

    function clearAll(): void {
        for (const notification of server.trackedNotifications.values.slice())
            notification.dismiss();
        popups = [];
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
            if (notification.lastGeneration)
                return;
            if (Settings.doNotDisturb && notification.urgency !== NotificationUrgency.Critical) {
                if (notification.transient)
                    notification.expire();
                return;
            }
            if (root.popups.length === 4)
                root.dismissPopup(root.popups[3]);
            root.popups = [notification, ...root.popups];
        }
    }
}
