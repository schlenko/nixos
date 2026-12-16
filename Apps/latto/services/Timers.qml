pragma Singleton

import QtQuick
import Quickshell.Io

// Countdown timer, Pomodoro cycle and stopwatch. A plain countdown emits
// finished() when it reaches zero; a Pomodoro phase emits phaseEnded() and
// moves straight on to the next phase.
QtObject {
    id: root

    signal finished()
    // ended and next are "focus", "break" or "longBreak".
    signal phaseEnded(string ended, string next)

    // Countdown (milliseconds). timerRemaining is only live while running.
    property real timerPreset: 0
    property real timerRemaining: 0
    property real timerEndsAt: 0
    property bool timerRunning: false

    // Stopwatch (milliseconds).
    property bool swRunning: false
    property real swBase: 0
    property real swStartedAt: 0
    property real swElapsed: 0

    // Pomodoro. phase is "" when no cycle is running.
    property string phase: ""
    // Focus sessions finished in the current cycle (resets after a long break).
    property int focusDone: 0
    // Whether the cycle turned Do Not Disturb on, so it only turns off what it turned on.
    property bool pomodoroSetDnd: false
    readonly property bool pomodoro: phase !== ""

    readonly property string phaseLabel: phase === "focus" ? "Focus"
        : phase === "break" ? "Short break"
        : phase === "longBreak" ? "Long break"
        : ""

    readonly property string countdownText: formatTime(Math.ceil(timerRemaining / 1000) * 1000)
    readonly property string stopwatchText: formatTime(swElapsed)

    function formatTime(ms) {
        const totalSeconds = Math.floor(ms / 1000);
        const minutes = Math.floor(totalSeconds / 60);
        const seconds = totalSeconds % 60;
        return String(minutes).padStart(2, "0") + ":" + String(seconds).padStart(2, "0");
    }

    function setPreset(ms) {
        timerPreset = ms;
        timerRemaining = ms;
        timerRunning = false;
        realign();
    }

    function startTimer() {
        if (timerRemaining <= 0)
            return;
        timerEndsAt = Date.now() + timerRemaining;
        timerRunning = true;
        realign();
    }

    function pauseTimer() {
        if (!timerRunning)
            return;
        timerRemaining = Math.max(0, timerEndsAt - Date.now());
        timerRunning = false;
        realign();
    }

    function resetTimer() {
        if (pomodoro) {
            stopPomodoro();
            return;
        }
        timerRunning = false;
        timerRemaining = timerPreset;
        realign();
    }

    function phaseMinutes(name) {
        if (name === "focus") return Settings.pomodoroFocusMinutes;
        if (name === "break") return Settings.pomodoroBreakMinutes;
        return Settings.pomodoroLongBreakMinutes;
    }

    function startPomodoro() {
        focusDone = 0;
        beginPhase("focus");
    }

    function beginPhase(name) {
        phase = name;
        setPreset(phaseMinutes(name) * 60000);
        startTimer();
        updateDnd();
    }

    // Ends the current phase early and starts the next one.
    function skipPhase() {
        if (pomodoro)
            advance();
    }

    function stopPomodoro() {
        phase = "";
        focusDone = 0;
        timerRunning = false;
        timerPreset = 0;
        timerRemaining = 0;
        realign();
        updateDnd();
    }

    function advance() {
        const ended = phase;
        let next = "focus";
        if (ended === "focus") {
            focusDone++;
            next = focusDone % Math.max(1, Settings.pomodoroRounds) === 0 ? "longBreak" : "break";
        } else if (ended === "longBreak") {
            focusDone = 0;
        }
        phaseEnded(ended, next);
        beginPhase(next);
    }

    // Do Not Disturb during focus, if wanted. Never turns off a Do Not
    // Disturb the user switched on themselves.
    function updateDnd() {
        const want = Settings.pomodoroDnd && phase === "focus";
        if (want && !Notifications.doNotDisturb) {
            Notifications.setDoNotDisturb(true);
            pomodoroSetDnd = true;
        } else if (!want && pomodoroSetDnd) {
            pomodoroSetDnd = false;
            Notifications.setDoNotDisturb(false);
        }
    }

    function playSound() {
        if (Settings.timerSound) {
            sound.command = ["paplay", Settings.timerSoundFile];
            sound.running = true;
        }
    }

    function toggleStopwatch() {
        if (swRunning) {
            // From the clock, not from the last tick, so stopping keeps the
            // part of the second that had not been shown yet.
            swBase += Date.now() - swStartedAt;
            swElapsed = swBase;
            swRunning = false;
        } else {
            swStartedAt = Date.now();
            swRunning = true;
        }
        realign();
    }

    function resetStopwatch() {
        swRunning = false;
        swBase = 0;
        swElapsed = 0;
        realign();
    }

    onFinished: playSound()
    onPhaseEnded: playSound()

    property Process sound: Process {}

    // How long until the second on screen is due to change. Both readouts
    // count in whole seconds, so a fixed shorter interval ticks between
    // digits: the number holds for two ticks and jumps on the third, which
    // reads as an uneven count. Waiting out whatever the current second has
    // left instead keeps every step a second wide, however far the timer
    // itself drifts.
    function msToNextTick() {
        const now = Date.now();
        let wait = 1000;
        if (swRunning) {
            const elapsed = swBase + (now - swStartedAt);
            wait = Math.min(wait, 1000 - (elapsed % 1000));
        }
        if (timerRunning) {
            const left = Math.max(0, timerEndsAt - now);
            wait = Math.min(wait, left % 1000 === 0 ? 1000 : left % 1000);
        }
        // Aim just past the second rather than exactly at it. A QML timer is
        // driven by the animation clock, which does not keep step with the
        // wall clock the counts are measured against, and it tends to come in
        // a few tens of milliseconds early; landing short of the boundary
        // costs an extra tick to pick the new digit up.
        return Math.max(10, wait) + 60;
    }

    // Line the next tick up with the next second, and run the tick only while
    // there is something to count. Every place that starts or stops a clock
    // calls this, so the timer and the interval never disagree about when the
    // next tick is due.
    function realign() {
        // Stop first, so the new interval is counted from now rather than
        // from part way into the one that was already running.
        tick.stop();
        tick.interval = msToNextTick();
        if (timerRunning || swRunning)
            tick.start();
    }

    property Timer tick: Timer {
        id: tick
        // Started and stopped by realign(), which is also what picks the
        // interval, so the two never disagree about when the next tick is due.
        interval: 1000
        repeat: true
        onTriggered: {
            const now = Date.now();
            if (root.timerRunning) {
                const left = root.timerEndsAt - now;
                if (left <= 0) {
                    root.timerRemaining = 0;
                    root.timerRunning = false;
                    if (root.pomodoro)
                        root.advance();
                    else
                        root.finished();
                } else {
                    root.timerRemaining = left;
                }
            }
            if (root.swRunning)
                root.swElapsed = root.swBase + (now - root.swStartedAt);
            root.realign();
        }
    }
}
