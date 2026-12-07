import QtQuick
import qs.theme
import qs.services
import ".."

IconChip {
    ink: Equalizer.engaged && !Equalizer.bypassed ? Theme.accent : Theme.barText
}
