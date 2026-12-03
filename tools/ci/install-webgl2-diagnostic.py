#!/usr/bin/env python3
"""Add a browser preflight to Godot's emitted HTML, leaving engine files unchanged."""
from pathlib import Path
import re
import sys

if len(sys.argv) != 3:
    raise SystemExit("usage: install_webgl2_diagnostic.py exported_index.html output_help.html")
index = Path(sys.argv[1])
help_file = Path(sys.argv[2])
html = index.read_text(encoding="utf-8")
if "LEARNQUEST_WEBGL2_PREFLIGHT" in html:
    raise SystemExit("refusing to inject duplicate browser preflight")
head = re.search(r"<head(?:\s[^>]*)?>", html, flags=re.IGNORECASE)
if not head:
    raise SystemExit("unexpected Godot export: missing <head>; fail rather than risk broken game")
preflight = r'''
<script data-learnquest="LEARNQUEST_WEBGL2_PREFLIGHT">
/* Fast, local capability check before the heavy Godot engine starts. */
(function () {
    "use strict";
    const flags = new URLSearchParams(location.search);
    if (flags.get("skip_webgl_check") === "1") return;
    let context = null;
    try {
        const canvas = document.createElement("canvas");
        context = canvas.getContext("webgl2", {
            alpha: false, antialias: false, failIfMajorPerformanceCaveat: false
        });
        if (context) {
            const lose = context.getExtension("WEBGL_lose_context");
            if (lose) lose.loseContext();
        }
    } catch (error) {
        context = null;
    }
    const reason = typeof WebAssembly === "undefined"
        ? "wasm" : (!context ? "webgl2" : null);
    if (reason) {
        const destination = new URL("./webgl2-hilfe.html", location.href);
        destination.searchParams.set("problem", reason);
        location.replace(destination.href);
    }
})();
</script>
'''
html = html[:head.end()] + preflight + html[head.end():]
index.write_text(html, encoding="utf-8")
source = Path(__file__).with_name("webgl2-hilfe.html")
help_file.write_text(source.read_text(encoding="utf-8"), encoding="utf-8")
assert "LEARNQUEST_WEBGL2_PREFLIGHT" in index.read_text(encoding="utf-8")
assert "LEARNQUEST_WEBGL2_SUPPORT" in help_file.read_text(encoding="utf-8")
print("LEARNQUEST WEBGL2 PREFLIGHT INSTALLED; GAME HTML INTACT")
