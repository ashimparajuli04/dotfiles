pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// The one output the whole bar (Waybar + every Quickshell overlay) lives on.
//
// Waybar duplicates its bar across every connected output unless `output` is
// set, and an unset PanelWindow.screen defaults to Qt's primary screen — so
// with a second display the Waybar layout and the Quickshell pills land on
// different monitors (the "half the bar on each screen" bug). The display
// setup wizard (Displays.qml) updates preferredName when the chosen main
// display changes; every PanelWindow binds its `screen` to this.
Scope {
    id: root

    // Output name the bar is pinned to. Kept in sync with the Waybar `output`
    // by Displays.qml (bin/waybar-output writes the include file).
    //
    // The initial value is read from the same runtime file Waybar reads, and
    // it is read *synchronously*: the eager pills are constructed before
    // Displays.qml's first `swaymsg` returns, and moving a mapped layer
    // surface to another output does not work — Quickshell keeps it on the
    // output it was created on until a soft reload. Starting with eDP-1 and
    // letting the wizard switch to the real bar host therefore left every
    // eager pill on the internal display (spilling onto the bottom of the
    // external one via their -24px top margin), while lazily-created windows
    // such as DiscordVoicePill landed on the correct output. Seeding
    // preferredName from the persisted bar host keeps them all together.
    property string preferredName: {
        if (!barDisplay.loaded)
            return "eDP-1"
        try {
            var output = JSON.parse(barDisplay.text()).output
            return (typeof output === "string" && output.length > 0)
                ? output : "eDP-1"
        } catch (e) {
            return "eDP-1"
        }
    }

    // Same file bin/waybar-output writes and the Waybar config includes.
    FileView {
        id: barDisplay
        path: (Quickshell.env("XDG_STATE_HOME")
            || ((Quickshell.env("HOME") || "/home") + "/.local/state"))
            + "/newwave/waybar-display.json"
        blockLoading: true
        printErrors: false
    }

    readonly property var screen: {
        var s = Quickshell.screens
        for (var i = 0; i < s.length; i++)
            if (s[i].name === preferredName)
                return s[i]
        return s.length > 0 ? s[0] : null
    }
}
