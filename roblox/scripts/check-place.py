"""Verify the Rojo artifact contains the editable source in the correct Roblox services."""
from collections import Counter
from pathlib import Path
import sys
from xml.etree import ElementTree

ROBLOX_ROOT = Path(__file__).resolve().parents[1]
SERVICE_FOLDERS = {
    ("ReplicatedStorage", "CleanShared"): "shared",
    ("ServerScriptService", "CleanServer"): "server",
    ("StarterPlayer", "StarterPlayerScripts", "CleanClient"): "client",
}
SCRIPT_CLASSES = {"Script", "LocalScript", "ModuleScript"}


def named_child(parent, name):
    matches = [
        child
        for child in parent.findall("Item")
        if child.findtext("Properties/*[@name='Name']") == name
    ]
    assert len(matches) == 1, f"Expected one instance named {name}"
    return matches[0]


place = ElementTree.parse(sys.argv[1]).getroot()
script_count = 0
for destination, source_folder in SERVICE_FOLDERS.items():
    instance = place
    for name in destination:
        instance = named_child(instance, name)
    expected = Counter(
        source.read_text(encoding="utf8")
        for source in (ROBLOX_ROOT / "src" / source_folder).rglob("*.lua")
    )
    actual = Counter(
        child.findtext("Properties/*[@name='Source']")
        for child in instance.iter("Item")
        if child.get("class") in SCRIPT_CLASSES
    )
    assert actual == expected, f"Source mismatch in {'/'.join(destination)}"
    script_count += actual.total()

server = named_child(named_child(place, "ServerScriptService"), "CleanServer")
client = named_child(named_child(named_child(place, "StarterPlayer"), "StarterPlayerScripts"), "CleanClient")
assert named_child(server, "Main").get("class") == "Script"
assert named_child(client, "Main").get("class") == "LocalScript"
print(f"Built place contains all {script_count} source scripts and both entry points")
