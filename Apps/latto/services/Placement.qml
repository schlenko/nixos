pragma Singleton

import QtQuick
import Quickshell

// Where the island sits, in compositor layout coordinates.
//
// Latto still puts a layer surface on every output -- a layer surface cannot
// be moved between outputs -- but there is only ever one island on them. Its
// position is global, so each window draws whatever part of the pill falls on
// its own screen: usually that is a single screen, and a pill left on a bezel
// is drawn by both, which is what lets it cross in one piece.
QtObject {
    id: root

    // The pill's right edge and top, in layout coordinates.
    property real posR: 0
    property real posY: 0
    // Set once the home position is known; until then the windows keep the
    // pill hidden instead of flashing it at the layout origin.
    property bool placed: false
    // The screen the island was last handed to. Every screen the island is
    // over draws its share of it; the owner is the one that speaks for it
    // where a single answer is needed.
    property string ownerName: ""
    // Whether the owning screen has a fullscreen window. Shared so a pill
    // spanning two screens keeps one shape.
    property bool ownerFullscreen: false
    // Set once the island has been dragged, after which it stays where it was
    // put rather than following the home position.
    property bool moved: false

    // Offsets of the home position from the top-right corner of the main
    // screen. IslandWindow fills topMargin in; it differs between the
    // standalone pill and a hosted bar.
    property real edgeMargin: 20
    property real topMargin: 38

    // The screen the island opens on, whichever screen asked for it.
    readonly property var mainScreen: {
        const screens = Quickshell.screens;
        if (screens.length === 0)
            return null;
        if (Settings.mainScreen !== "") {
            const named = screenNamed(Settings.mainScreen);
            if (named)
                return named;
        }
        // Otherwise the output at the layout origin, which is the one the
        // compositor lists first.
        for (let i = 0; i < screens.length; i++)
            if (screens[i].x === 0 && screens[i].y === 0)
                return screens[i];
        return screens[0];
    }

    function screenNamed(name) {
        const screens = Quickshell.screens;
        for (let i = 0; i < screens.length; i++)
            if (screens[i].name === name)
                return screens[i];
        return null;
    }

    function screenAt(x, y) {
        const screens = Quickshell.screens;
        for (let i = 0; i < screens.length; i++) {
            const s = screens[i];
            if (x >= s.x && x < s.x + s.width && y >= s.y && y < s.y + s.height)
                return s;
        }
        return null;
    }

    // The box every screen fits inside, so a dragged island cannot be pushed
    // off the desktop.
    function bounds() {
        const screens = Quickshell.screens;
        if (screens.length === 0)
            return null;
        let b = { left: Infinity, top: Infinity, right: -Infinity, bottom: -Infinity };
        for (let i = 0; i < screens.length; i++) {
            const s = screens[i];
            b.left = Math.min(b.left, s.x);
            b.top = Math.min(b.top, s.y);
            b.right = Math.max(b.right, s.x + s.width);
            b.bottom = Math.max(b.bottom, s.y + s.height);
        }
        return b;
    }

    // Park the island at its default spot on the main screen.
    function home() {
        const s = mainScreen;
        if (!s)
            return;
        posR = s.x + s.width - edgeMargin;
        posY = s.y + topMargin;
        ownerName = s.name;
        placed = true;
    }

    // Drag the island to a new spot, given the size the pill has right now.
    function moveTo(r, y, w, h) {
        const b = bounds();
        if (!b)
            return;
        posR = Math.max(b.left + w, Math.min(b.right, r));
        posY = Math.max(b.top, Math.min(b.bottom - h, y));
        moved = true;
    }

    // Hand the island to a screen; called when a drag is let go.
    function claim(screen) {
        if (screen)
            ownerName = screen.name;
    }

    onMainScreenChanged: if (!moved) home()
    onTopMarginChanged: if (!moved) home()
    Component.onCompleted: home()

    // A monitor coming or going can leave the island on a screen that is no
    // longer there, or arrive before any screen was known at all.
    property Connections screenWatch: Connections {
        target: Quickshell

        function onScreensChanged() {
            if (!root.placed || !root.moved || !root.screenNamed(root.ownerName))
                root.home();
        }
    }
}
