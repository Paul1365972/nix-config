import QtQuick
import Quickshell
import Quickshell.Io

FileView {
    required property string name
    property bool stored: true

    path: stored ? `${Quickshell.env("HOME")}/.local/state/phos/${name}.json` : ""
    // An asynchronous write reloads the adapter from its own data when it lands, undoing changes made meanwhile.
    blockWrites: true
    printErrors: false
    onAdapterUpdated: {
        if (stored)
            writeAdapter();
    }
    onLoadFailed: error => {
        if (error !== FileViewError.FileNotFound)
            console.warn(`Reading ${path} failed: ${FileViewError.toString(error)}`);
    }
    onSaveFailed: error => console.warn(`Writing ${path} failed: ${FileViewError.toString(error)}`)
}
