#!/usr/bin/env python3
"""Waybar level meter: a slim bar that grows bottom-to-top with the signal.

Usage: levelbar.py sink|source

Captures the default sink's monitor (sink) or the default source (source) with
pw-cat and prints one waybar JSON line per change.  The module carries no text:
the bar itself is drawn in CSS from the emitted level class (l0 .. l20), so it is
a single solid bar, not a staircase of block glyphs.  Silent / muted => l0, so the
bar only shows up while sound actually passes through.
"""

import array
import json
import math
import os
import subprocess
import sys
import time

RATE = 8000
CHUNK_MS = 50
CHUNK_SAMPLES = RATE * CHUNK_MS // 1000
CHUNK_BYTES = CHUNK_SAMPLES * 2

# number of height steps the CSS knows about (classes l0 .. lSTEPS)
STEPS = 20

DB_FLOOR = -54.0   # below this the bar is empty
DB_CEIL = -3.0     # at/above this the bar is full
ATTACK = 0.65      # how fast the bar jumps up
DECAY = 0.12       # how fast it falls back
MUTE_POLL = 1.0    # seconds between mute checks


def pw_cat(kind):
    cmd = [
        "pw-cat", "--record", "--raw",
        "--format", "s16",
        "--rate", str(RATE),
        "--channels", "1",
        "--latency", f"{CHUNK_MS}ms",
        "--media-role", "Accessibility",
    ]
    if kind == "sink":
        cmd += ["-P", "{ stream.capture.sink=true }"]
    cmd += ["-"]
    return subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)


def is_muted(kind):
    target = "@DEFAULT_AUDIO_SINK@" if kind == "sink" else "@DEFAULT_AUDIO_SOURCE@"
    try:
        out = subprocess.run(
            ["wpctl", "get-volume", target],
            capture_output=True, text=True, timeout=2,
        ).stdout
    except (OSError, subprocess.SubprocessError):
        return False
    return "MUTED" in out


def emit(level, kind, muted):
    if muted:
        level = 0
    label = "Output" if kind == "sink" else "Microphone"
    tooltip = f"{label} muted" if muted else f"{label} level {level}/{STEPS}"
    # the text is a single space on purpose: waybar hides a module whose text is
    # empty, and the bar is painted by the CSS background of that (empty) label
    sys.stdout.write(json.dumps({
        "text": " ",
        "class": f"l{level}",
        "tooltip": tooltip,
    }) + "\n")
    sys.stdout.flush()


def run(kind):
    proc = pw_cat(kind)
    smoothed = 0.0
    last_emitted = None
    muted = is_muted(kind)
    next_mute_poll = time.monotonic() + MUTE_POLL
    emit(0, kind, muted)

    while True:
        buf = proc.stdout.read(CHUNK_BYTES)
        if not buf or len(buf) < CHUNK_BYTES:
            return  # pw-cat went away; outer loop restarts it

        samples = array.array("h")
        samples.frombytes(buf)
        peak = math.sqrt(sum(s * s for s in samples) / len(samples)) / 32768.0

        if peak <= 0.0:
            db = DB_FLOOR
        else:
            db = max(DB_FLOOR, min(DB_CEIL, 20.0 * math.log10(peak)))
        target = (db - DB_FLOOR) / (DB_CEIL - DB_FLOOR)

        rate = ATTACK if target > smoothed else DECAY
        smoothed += (target - smoothed) * rate

        level = (0 if smoothed < 0.02
                 else max(1, min(STEPS, math.ceil(smoothed * STEPS))))

        now = time.monotonic()
        if now >= next_mute_poll:
            muted = is_muted(kind)
            next_mute_poll = now + MUTE_POLL

        state = (level, muted)
        if state != last_emitted:
            emit(level, kind, muted)
            last_emitted = state


def main():
    if len(sys.argv) != 2 or sys.argv[1] not in ("sink", "source"):
        sys.stderr.write("usage: levelbar.py sink|source\n")
        return 2
    kind = sys.argv[1]
    while True:
        try:
            run(kind)
        except Exception:
            pass
        emit(0, kind, True)
        time.sleep(2)


if __name__ == "__main__":
    os.environ.setdefault("PIPEWIRE_LATENCY", f"{CHUNK_SAMPLES}/{RATE}")
    sys.exit(main() or 0)
