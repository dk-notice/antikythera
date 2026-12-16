#!/usr/bin/env python3
"""Compares the web renderer's pictures with the Mac app's (steps 75a and 75b), on this Mac, in Chrome.

    Web/renderer/check.py

Builds core.wasm and the Mac app (Web/core/build.sh, `swift build -c release`), has the Mac
app render each case of check-cases.json with `--render`, serves Web/ on loopback for the
check's length, and opens check.html in Chrome without a window, which draws the same cases
in WebGPU and measures each against the Mac's picture. Both pictures of each case are left in
Web/renderer/.check/ to look at. Prints one line a case and exits 1 if any is past its
tolerance below, or if the multisampling check dropped 4× in Chrome. No npm, no packages: Python's standard library and Chrome.

A case marked "fxaa" is also drawn without multisampling, smoothed by FXAA as Safari draws it
(step 76f), as `<name>-fxaa`, against the same Mac picture within the looser FXAA tolerance
below; and the page's
multisampling check must keep Chrome at 4×. A case with "cut" is drawn cut away (step 78c),
as `--cutaway` and `--cut-angle` draw it, within the cut cases' tolerance below. A case with
"guide" is drawn with that guide card's spotlight (step 80b), as `--guide` draws it, within the
guide cases' tolerance below.

Each case says whether ambient occlusion and shadows are on ("light"): the cases with both off
check the studio light alone, as step 75a did; those with both on, the occlusion and the shadows
(step 75b), four of them at the dates and options of the stored reference pictures
(Tests/AppTests/References/), all bronze, the default look on both sides since 2026-12-14. The Mac's are `--render`'s stills, averaged over 8 shifted
passes, while the web draws one pass, as the window does: the edges differ by that much as well
as by the two GPUs.
"""

import base64
import http.server
import json
import os
import select
import subprocess
import sys
import tempfile
import threading
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
WEB = ROOT / "Web"
HERE = WEB / "renderer"
OUT = HERE / ".check"
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
SIZE = (960, 600)  # as check.html draws

# Two GPUs never match pixel for pixel, and the Mac's stills average 8 passes where the web draws
# one, so edges differ pixel by pixel. Judged over 4 × 4 blocks (check.html, `compare`): per
# case, the mean difference at most 1.0 of 255, and at most 0.25% of blocks off by more than 16
# in some channel (recommended, owner OK'd, 2026-12-14). Measured in step 75a: 0.09 to 0.67 and
# 0.02 to 0.08%; the exposure 4% too low gave 1.8 to 2.5 on the front and back.
TOLERANCE = {"mean": 1.0, "over16": 0.0025}
# The FXAA cases (step 76f): one sample a pixel at density 1, where the dials' ticks are thinner
# than a pixel, against the Mac's average of 8; measured 1.27 and 2.16, and 1.3% and 3.5%. These
# limits catch a broken pass (a shifted, dark or unsmoothed picture), not a pixel's shade; how it
# looks at the screens' real density was judged in pictures (docs/features/web-renderer.md)
# (recommended, owner OK'd, 2026-12-15).
FXAA_TOLERANCE = {"mean": 3.0, "over16": 0.05}
# The cut cases (step 78c): surfaces lying in the cut plane break into slivers in one pass that
# the Mac's 8 passes average away. Measured: a half cut seen square on 0.90 and 1.22%, a quarter
# 0.19 and 0.10%; against a one-pass Mac render (set by hand, once) 0.01 and 0.01%, so the port
# draws what Metal draws (recommended, owner OK'd, 2026-12-15).
CUT_TOLERANCE = {"mean": 1.0, "over16": 0.02}
# The guide cases (step 80b): the spotlight draws the parts behind the back plate's spiral slots
# nearly black, so the slots' edges are sharp black on bright bronze, where one pass and the Mac's
# average of 8 differ most. Measured: the Saros card from the back 0.85 and 0.61%, the same view
# without it 0.86 and 0.13%; against a one-pass Mac render (set by hand, once) 0.03 and 0.00%, so
# the port draws what Metal draws (recommended, owner OK'd, 2026-12-16).
GUIDE_TOLERANCE = {"mean": 1.0, "over16": 0.01}


def run(*command, **kwargs):
    subprocess.run(command, cwd=ROOT, check=True, **kwargs)


def build():
    run(str(WEB / "core" / "build.sh"), stdout=subprocess.DEVNULL)
    run("swift", "build", "-c", "release", stdout=subprocess.DEVNULL)


def render_mac(cases):
    OUT.mkdir(exist_ok=True)
    for case in cases:
        run(str(ROOT / ".build" / "release" / "Antikythera"), "--render", str(OUT / f"mac-{case['name']}.png"),
            "--view", case["view"], "--date", case["date"], "--age", case["age"],
            "--occlusion", case["light"], "--shadows", case["light"],
            "--calendar-ring", str(case.get("ring", 365)), "--dragon-hand", "on" if case.get("dragonHand", True) else "off",
            *(["--cutaway", case["cut"]["kind"], "--cut-angle", str(case["cut"]["angle"])] if "cut" in case else []),
            *(["--guide", case["guide"]] if "guide" in case else []),
            "--credit", "off", "--size", f"{SIZE[0]}x{SIZE[1]}",
            stdout=subprocess.DEVNULL)


class Quiet(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *args):
        pass


def serve():
    """Web/ on a free loopback port, in a thread, for the check's length only."""
    handler = lambda *a, **k: Quiet(*a, directory=str(WEB), **k)
    server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), handler)
    threading.Thread(target=server.serve_forever, daemon=True).start()
    return server


class DevTools:
    """Chrome's DevTools protocol over the pipe Chrome opens with --remote-debugging-pipe: JSON
    messages ended by a zero byte, Chrome reading from our descriptor 3 and writing to 4. A
    pipe, not a port, so nothing listens on the network."""

    def __init__(self, url, profile):
        to_chrome_read, self.to_chrome = os.pipe()
        self.from_chrome, from_chrome_write = os.pipe()

        def descriptors():
            os.dup2(to_chrome_read, 3)
            os.dup2(from_chrome_write, 4)
            # Nothing else of ours goes to Chrome (the server's socket, say).
            os.closerange(5, os.sysconf("SC_OPEN_MAX"))

        self.process = subprocess.Popen(
            [CHROME, "--headless=new", "--enable-unsafe-webgpu", "--remote-debugging-pipe", f"--user-data-dir={profile}",
             "--no-first-run", url],
            # Python closes descriptors after `preexec_fn` runs, which would close 3 and 4
            # again, so `descriptors` closes the rest itself.
            close_fds=False, preexec_fn=descriptors,
            stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        os.close(to_chrome_read)
        os.close(from_chrome_write)
        self.pending = b""
        self.next_id = 0

    def call(self, method, session=None, **params):
        self.next_id += 1
        message = {"id": self.next_id, "method": method, "params": params}
        if session:
            message["sessionId"] = session
        try:
            os.write(self.to_chrome, json.dumps(message).encode() + b"\0")
        except BrokenPipeError:
            sys.exit("Chrome closed the pipe")
        deadline = time.monotonic() + 300
        while True:
            while b"\0" not in self.pending:
                if not select.select([self.from_chrome], [], [], max(deadline - time.monotonic(), 0))[0]:
                    sys.exit(f"Chrome didn't answer {method} within 5 minutes")
                chunk = os.read(self.from_chrome, 1 << 20)
                if not chunk:
                    sys.exit("Chrome closed the pipe")
                self.pending += chunk
            text, self.pending = self.pending.split(b"\0", 1)
            reply = json.loads(text)
            if reply.get("id") == self.next_id:
                if "error" in reply:
                    sys.exit(f"Chrome refused {method}: {reply['error']}")
                return reply["result"]

    def close(self):
        """Asks Chrome to quit, and stops it if it can't or won't, without hiding why the check
        ended (a Chrome already gone can't be asked)."""
        try:
            os.write(self.to_chrome, json.dumps({"id": 0, "method": "Browser.close"}).encode() + b"\0")
            self.process.wait(timeout=30)
        except (OSError, subprocess.TimeoutExpired):
            self.process.kill()
            self.process.wait()


def chrome(url):
    """What check.html's `window.checked` resolves to, in Chrome without a window, with its own
    empty profile."""
    with tempfile.TemporaryDirectory() as profile:
        tools = DevTools(url, profile)
        try:
            page = next(t for t in tools.call("Target.getTargets")["targetInfos"] if t["type"] == "page")
            session = tools.call("Target.attachToTarget", targetId=page["targetId"], flatten=True)["sessionId"]
            for _ in range(600):
                ready = tools.call("Runtime.evaluate", session, expression="window.checked !== undefined",
                                   returnByValue=True)["result"].get("value")
                if ready:
                    break
                time.sleep(0.1)
            else:
                sys.exit("check.html didn't start within a minute")
            answer = tools.call("Runtime.evaluate", session, expression="window.checked", awaitPromise=True,
                                returnByValue=True, timeout=300000)
            if "exceptionDetails" in answer:
                sys.exit(f"check.html failed: {answer['exceptionDetails']}")
            return answer["result"]["value"]
        finally:
            tools.close()


def main():
    if not os.path.exists(CHROME):
        sys.exit(f"No Chrome at {CHROME}")
    cases = json.loads((HERE / "check-cases.json").read_text())
    cut = {case["name"] for case in cases if "cut" in case}
    guided = {case["name"] for case in cases if "guide" in case}
    build()
    render_mac(cases)
    server = serve()
    try:
        answer = chrome(f"http://127.0.0.1:{server.server_address[1]}/renderer/check.html")
    finally:
        server.shutdown()
    if "error" in answer:
        sys.exit(f"check.html failed: {answer['error']}")
    print(f"WebGPU on {answer['adapter']}, {SIZE[0]} × {SIZE[1]}, against the Mac's --render; "
          f"limits over 4 × 4 blocks: mean {TOLERANCE['mean']}, "
          f"over 16 in {TOLERANCE['over16']:.2%} (FXAA: {FXAA_TOLERANCE['mean']}, {FXAA_TOLERANCE['over16']:.0%}; "
          f"cut: {CUT_TOLERANCE['mean']}, {CUT_TOLERANCE['over16']:.0%}; "
          f"guide: {GUIDE_TOLERANCE['mean']}, {GUIDE_TOLERANCE['over16']:.0%})")
    # Chrome shades once a pixel, so the page's multisampling check (step 76f) must keep its 4×.
    ms = answer["multisampling"]
    kept = ms["samples"] == 4
    without = "" if ms["ms1"] is None else f", without {ms['ms1']:.1f} ms"
    print(f"Multisampling check: a frame at 4× {ms['ms4']:.1f} ms{without}: "
          f"{'keeps 4×' if kept else 'DROPPED MULTISAMPLING IN CHROME'}")
    failed = 0 if kept else 1
    for a in answer["answers"]:
        png = a["png"].split(",", 1)[1]
        (OUT / f"web-{a['name']}.png").write_bytes(base64.b64decode(png))
        blocks = a["blocks"]
        limit = (FXAA_TOLERANCE if a["name"].endswith("-fxaa")
                 else CUT_TOLERANCE if a["name"] in cut
                 else GUIDE_TOLERANCE if a["name"] in guided else TOLERANCE)
        within = blocks["mean"] <= limit["mean"] and blocks["over16"] <= limit["over16"]
        failed += not within
        print(f"{a['name']:<20} blocks: mean {blocks['mean']:4.2f}  over 16 {blocks['over16']:6.2%}  "
              f"{'within' if within else 'PAST THE TOLERANCE'}   pixels: mean {a['mean']:4.2f}  over 16 {a['over16']:6.2%}  "
              f"over 32 {a['over32']:6.2%}")
    print(f"Pictures: {OUT.relative_to(ROOT)}/mac-*.png and web-*.png")
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
