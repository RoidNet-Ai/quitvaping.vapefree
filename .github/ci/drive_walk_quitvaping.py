#!/usr/bin/env python3
"""External walk driver for the quitvaping.vapefree App Review recording.

Ported from the proven ekpssprep/series7series63 method (frame-checked
2026-12-13): the installed app is driven from OUTSIDE with idb
tap/swipe on the SAME simulator UDID that `simctl io recordVideo`
records. No integration test runs inside the app.

Why not integration_test: run 52720235931 recorded 291s of simulator
Home Screen while the test passed. `flutter test` on iOS launches the
app through the Xcode test harness (a cloned test destination), so the
recorded simulator never showed the app. Installing the .app with
simctl and tapping it externally on the recorded UDID avoids that.

Ad hosts are blocked in /etc/hosts by the workflow so the UMP consent
form never loads; RevenueCat stays reachable so the paywall can load
real plans/prices. This app has no ATT prompt. Starts on the Home
Screen, taps the app icon: fresh launch -> 5 onboarding steps ->
paywall -> close -> welcome offer if shown -> close -> home ->
settings (app identity + version).

Layout coordinates are for iPhone Pro Max (440x956 pt); checkpoints use
`idb ui describe-all` substring label matching.
"""
import json
import os
import subprocess
import sys
import time

UDID = os.environ["UDID"]
W, H = 440, 956
BUNDLE = "com.roidnet.quitvaping.vapefree"
OUT = os.environ.get("WALK_OUT", "out")


def run(cmd, timeout=90):
    return subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)


def idb(*args, timeout=90):
    return run(["idb", *args, "--udid", UDID], timeout=timeout)


def describe():
    r = idb("ui", "describe-all")
    if r.returncode != 0:
        print("describe failed:", (r.stdout + r.stderr)[-300:], flush=True)
        return []
    try:
        data = json.loads(r.stdout)
    except Exception:
        data = []
        for line in r.stdout.splitlines():
            line = line.strip()
            if line.startswith("{"):
                try:
                    data.append(json.loads(line))
                except Exception:
                    pass
    if isinstance(data, dict):
        data = data.get("elements", [data])
    return data


def label_of(e):
    return (e.get("AXLabel") or e.get("label") or e.get("AXValue") or "").strip()


def frame_of(e):
    f = e.get("frame") or {}
    return (float(f.get("x", 0)), float(f.get("y", 0)),
            float(f.get("width", 0)), float(f.get("height", 0)))


def center(e):
    x, y, w, h = frame_of(e)
    return x + w / 2, y + h / 2


def find(elements, text):
    out = []
    for e in elements:
        if text in label_of(e):
            x, y, w, h = frame_of(e)
            if w > 0 and h > 0:
                out.append(e)
    return out


def hold(sec):
    time.sleep(sec)


def shot(name):
    os.makedirs(OUT, exist_ok=True)
    run(["xcrun", "simctl", "io", UDID, "screenshot",
         os.path.join(OUT, name)], timeout=60)
    print(f"STEP screenshot {name}", flush=True)


def tap_xy(x, y, settle=1.3, what=""):
    print(f"STEP tap {what} at {x:.0f},{y:.0f}", flush=True)
    r = idb("ui", "tap", str(int(x)), str(int(y)))
    if r.returncode != 0:
        print("tap failed:", (r.stdout + r.stderr)[-200:], flush=True)
    hold(settle)


def swipe(dist, duration, up=True):
    x = W / 2
    y1 = H * 0.68 if up else H * 0.32
    y2 = y1 - dist if up else y1 + dist
    print(f"STEP swipe {'up' if up else 'down'} {dist} over {duration}s",
          flush=True)
    r = idb("ui", "swipe", "--duration", str(duration),
            str(int(x)), str(int(y1)), str(int(x)), str(int(y2)))
    if r.returncode != 0:
        print("swipe failed:", (r.stdout + r.stderr)[-200:], flush=True)
    hold(1.15)


def dismiss_native_dialogs(els):
    """Dismiss UMP / notification / ATT dialogs with real taps if shown."""
    labels = [label_of(e) for e in els]
    joined = " | ".join(labels)
    if "stay free" in joined or "Do not consent" in joined or \
            "Manage options" in joined:
        for text in ("Continue", "Consent", "Do not consent"):
            hits = [e for e in els if label_of(e) == text]
            if hits:
                x, y = center(hits[0])
                tap_xy(x, y, settle=2.2, what=f"UMP {text}")
                return True
        tap_xy(W / 2, H * 0.61, settle=2.2, what="UMP Continue coords")
        return True
    if "Ask App Not to Track" in joined:
        # This app does not track; choose the not-to-track option.
        hits = [e for e in els if label_of(e) == "Ask App Not to Track"]
        if hits:
            x, y = center(hits[0])
            tap_xy(x, y, settle=2.0, what="ATT Ask App Not to Track")
            return True
    if "would like to send you notifications" in joined:
        hits = [e for e in els if label_of(e) == "Allow"]
        if hits:
            x, y = center(hits[0])
            tap_xy(x, y, settle=2.0, what="notifications Allow")
            return True
    return False


def checkpoint(texts, timeout=35):
    if isinstance(texts, str):
        texts = [texts]
    deadline = time.time() + timeout
    while time.time() < deadline:
        els = describe()
        if dismiss_native_dialogs(els):
            continue
        for text in texts:
            if find(els, text):
                print(f"STEP checkpoint visible: {text}", flush=True)
                return els
        hold(0.5)
    print(f"STEP checkpoint TIMEOUT: {texts}", flush=True)
    return []


def log_plans(els, where):
    plans = [p for p in ["Weekly", "Monthly", "Yearly", "Lifetime",
                         "Remove ads"]
             if find(els, p)]
    prices = sorted({label_of(e)[:60] for e in els
                     if "$" in label_of(e) or "₺" in label_of(e)})
    print(f"PAYWALL {where} plans={plans} prices={prices} "
          f"unavailable={bool(find(els, 'Plans cannot be loaded'))}",
          flush=True)
    return plans, prices


def tap_from(els, text, settle=1.6, exact=False):
    hits = [e for e in els if label_of(e) == text] if exact else find(els, text)
    if not hits:
        print(f"STEP tap-missing in checkpoint: {text}", flush=True)
        return False
    x, y = center(hits[0])
    tap_xy(x, y, settle=settle, what=text)
    return True


REC = None


def start_recording():
    global REC
    REC = subprocess.Popen(
        ["xcrun", "simctl", "io", UDID, "recordVideo", "--codec=h264",
         "/tmp/review_raw.mov"])
    hold(1.4)
    print(f"REC_START_EPOCH={time.time():.2f}", flush=True)
    print("STEP recording started", flush=True)


def stop_recording():
    if REC is not None:
        REC.send_signal(2)
        try:
            REC.wait(timeout=30)
        except Exception:
            REC.kill()
    print("STEP recording stopped", flush=True)


HOME_MARKERS = ["You are doing this.", "I have a craving"]


def wait_plans(where, timeout=80):
    """Wait for real plans/prices, or the honest unavailable message.

    RevenueCat init can take a while in the simulator (15s customer-info
    timeout seen in run 52720235931); freeze_trim caps the frozen hold
    in the final cut, so waiting here costs no video length.
    """
    deadline = time.time() + timeout
    els = []
    while time.time() < deadline:
        els = describe()
        if dismiss_native_dialogs(els):
            continue
        plans, prices = log_plans(els, where)
        if prices:
            return els, True
        if find(els, "Plans cannot be loaded"):
            # Give one retry tap, then accept the honest state.
            if tap_from(els, "Try again", settle=3.0, exact=True):
                deadline2 = time.time() + 45
                while time.time() < deadline2:
                    els = describe()
                    plans, prices = log_plans(els, where + "-retry")
                    if prices:
                        return els, True
                    if find(els, "Plans cannot be loaded"):
                        break
                    hold(1.0)
            return els, False
        hold(1.0)
    print(f"PAYWALL {where} wait_plans TIMEOUT", flush=True)
    return els, False


def close_paywall(what="paywall"):
    """Close X is top-START (left in English). Closing the first paywall
    awaits the welcome-offer fetch, then either shows the one-time
    offer or pops home; poll for both instead of assuming."""
    els = describe()
    if not tap_from(els, "Close", settle=1.0, exact=True):
        tap_xy(28, 88, settle=1.0, what=f"close {what} coords")
    els = checkpoint(["One-time offer for you"] + HOME_MARKERS, timeout=70)
    if els and find(els, "One-time offer for you"):
        hold(3.2)
        els, priced = wait_plans("welcome", timeout=45)
        print(f"PAYWALL welcome priced={priced}", flush=True)
        shot("shot-welcome.png")
        swipe(400, 0.9)
        hold(2.6)
        swipe(470, 0.9, up=False)
        hold(1.9)
        els = describe()
        if not tap_from(els, "Close", settle=1.0, exact=True):
            tap_xy(28, 88, settle=1.0, what="close welcome coords")
        els = checkpoint(HOME_MARKERS, timeout=40)
    return els


def find_icon(timeout=40):
    """AX describe can time out right after boot/install (run
    52937510423: first describe failed, fallback simctl launch never
    brought the app front). Retry until the springboard answers."""
    deadline = time.time() + timeout
    while time.time() < deadline:
        els = describe()
        icon = find(els, "Quit Vaping")
        if icon:
            print("STEP springboard labels:",
                  [label_of(e) for e in els if label_of(e)][:25],
                  flush=True)
            return icon
        hold(1.5)
    return []


def main():
    idb("ui", "button", "HOME")
    hold(1.8)
    icon = find_icon()
    start_recording()
    if icon:
        x, y = center(icon[0])
        tap_xy(x, y, settle=0.4, what="app icon Quit Vaping")
    else:
        print("STEP icon not found, launching by bundle id", flush=True)
        r = run(["xcrun", "simctl", "launch", UDID, BUNDLE])
        print("STEP simctl launch rc=", r.returncode,
              (r.stdout + r.stderr)[-300:], flush=True)
    hold(4.5)
    # If still on the springboard, tap the icon once more.
    els = describe()
    if find(els, "Quit Vaping") and \
            not find(els, "Your vape-free journey starts now"):
        icon = find(els, "Quit Vaping")
        x, y = center(icon[0])
        tap_xy(x, y, settle=0.4, what="app icon Quit Vaping retry")
        hold(4.5)

    # 1) Onboarding, five steps.
    els = checkpoint("Your vape-free journey starts now", timeout=45)
    if not els:
        shot("shot-fatal-onboarding.png")
        print("FATAL onboarding not reached", flush=True)
        print("STEP labels:", [label_of(e)[:60] for e in describe()
                               if label_of(e)][:25], flush=True)
        stop_recording()
        return 1
    shot("shot-onboarding-1.png")
    steps = ["Tell us about your habit", "When did you quit?",
             "Why are you quitting?",
             "Here is what quitting can give you"]
    holds = [3.1, 2.8, 3.4, 3.0]
    for i, title in enumerate(steps):
        hold(holds[i])
        els = describe()
        if not tap_from(els, "Next", settle=2.6, exact=True):
            tap_xy(330, 900, settle=2.6, what="Next fallback")
        els = checkpoint(title, timeout=20)
        if not els:
            shot(f"shot-fatal-step{i + 2}.png")
            print(f"FATAL onboarding step not reached: {title}", flush=True)
            stop_recording()
            return 1
    hold(3.3)
    shot("shot-onboarding-5.png")
    els = describe()
    if not tap_from(els, "Start my journey", settle=3.0, exact=True):
        tap_xy(300, 900, settle=3.0, what="Start fallback")

    # 2) Paywall after onboarding (only when billing is live).
    els = checkpoint(["Stay on track with Pro"] + HOME_MARKERS, timeout=45)
    if els and find(els, "Stay on track with Pro"):
        hold(3.4)
        els, priced = wait_plans("main", timeout=80)
        print(f"PAYWALL main priced={priced}", flush=True)
        shot("shot-paywall.png")
        swipe(450, 0.9)
        hold(3.0)
        swipe(450, 0.9)
        hold(3.1)
        els = describe()
        log_plans(els, "main-scrolled")
        swipe(560, 0.95, up=False)
        hold(1.5)
        swipe(560, 0.95, up=False)
        hold(2.3)
        els = describe()
        if find(els, "Yearly"):
            tap_from(els, "Yearly", settle=2.2)
        els = close_paywall("paywall")
    if not els or not any(find(els, m) for m in HOME_MARKERS):
        els = checkpoint(HOME_MARKERS, timeout=30)
    if not els:
        shot("shot-fatal-home.png")
        print("FATAL home not reached", flush=True)
        print("STEP labels:", [label_of(e)[:60] for e in describe()
                               if label_of(e)][:25], flush=True)
        stop_recording()
        return 1
    print(f"HOME_EPOCH={time.time():.2f}", flush=True)
    shot("shot-home.png")

    # 3) Home: read, scroll, return.
    hold(3.2)
    swipe(470, 0.85)
    hold(2.8)
    swipe(470, 0.9)
    hold(3.0)
    swipe(560, 0.9, up=False)
    hold(1.4)
    swipe(560, 0.9, up=False)
    hold(2.4)

    # 4) Settings: identity + version at the bottom.
    els = describe()
    settings = [e for e in find(els, "Settings")
                if frame_of(e)[1] > H * 0.82]
    if settings:
        x, y = center(settings[0])
        tap_xy(x, y, settle=2.6, what="Settings tab")
    else:
        tap_xy(396, 920, settle=2.6, what="Settings tab coords")
    els = checkpoint(["Quit Vaping Pro", "My journey"], timeout=25)
    if not els:
        shot("shot-fatal-settings.png")
        print("FATAL settings not reached", flush=True)
        print("STEP labels:", [label_of(e)[:60] for e in describe()
                               if label_of(e)][:25], flush=True)
        stop_recording()
        return 1
    hold(3.4)
    shot("shot-settings.png")
    for dist, dur, pause in [(440, 0.9, 2.8), (440, 0.9, 3.0),
                             (440, 0.9, 3.2)]:
        swipe(dist, dur)
        hold(pause)
        els = describe()
        if find(els, "Version") or find(els, "Developed by RoidNet"):
            break
    els = describe()
    print("STEP settings labels:",
          [label_of(e)[:60] for e in els if label_of(e)][:25], flush=True)
    shot("shot-settings-bottom.png")
    hold(3.6)
    print(f"END_EPOCH={time.time():.2f}", flush=True)
    print("STEP walk complete", flush=True)
    hold(2.4)
    stop_recording()
    return 0


if __name__ == "__main__":
    sys.exit(main())
