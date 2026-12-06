import qs.theme
import ".."

IconChip {
    label: Theme.look.comicChips ? "Hub" : ""
    chipFill: Theme.look.comicChips ? Theme.accent : "transparent"
    ink: Theme.look.comicChips ? Theme.accentText : Theme.barText
}
