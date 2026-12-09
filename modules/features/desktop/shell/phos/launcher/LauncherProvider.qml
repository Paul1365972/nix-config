import QtQuick
import Quickshell

Scope {
    property string term: ""
    property bool asked: false
    property bool exclusive: false
    property var results: []
    property string hint: ""
    property Component preview: null

    function activate(result: var, alternate: bool): void {}
    function remove(result: var): void {}
}
