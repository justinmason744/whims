#!/bin/sh
# Prints the UDID of an available iOS simulator for xcodebuild's -destination.
# Prefers the named device (default "iPhone 17") on the newest iOS runtime installed,
# and falls back to the first iPhone on the newest runtime, so local Macs and CI runners
# with different simulator sets both work.
set -eu
preferred="${1:-iPhone 17}"
xcrun simctl list devices available --json | /usr/bin/python3 -c '
import json, re, sys
preferred = sys.argv[1]
runtimes = json.load(sys.stdin)["devices"]
def version(key):
    m = re.search(r"iOS-(\d+)-(\d+)", key)
    return (int(m.group(1)), int(m.group(2))) if m else None
ios = sorted((k for k in runtimes if version(k)), key=version, reverse=True)
phones = [(k, d) for k in ios for d in runtimes[k] if d["name"].startswith("iPhone")]
pick = next((d for _, d in phones if d["name"] == preferred), None) or (phones[0][1] if phones else None)
if pick is None:
    sys.exit("No available iPhone simulator. Install an iOS runtime in Xcode > Settings > Components.")
print(pick["udid"])
' "$preferred"
