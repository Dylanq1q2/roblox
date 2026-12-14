"""Check the Rojo artifact without launching Roblox Studio."""
import xml.etree.ElementTree as ET
from pathlib import Path

tree = ET.parse("survival.rbxlx")
scripts = {}
for item in tree.iter("Item"):
    props = item.find("Properties")
    if props is None:
        continue
    source = props.find("*[@name='Source']")
    if source is not None and source.text:
        name = props.findtext("*[@name='Name']")
        scripts[name] = source.text

main = scripts["Main"]
assert main.index("script.Parent.Session") < main.index("script.Parent.Progress")
assert "script.Parent.Roles" in main
for directory in ("client", "shared", "survival"):
    for file in Path("src", directory).glob("*.luau"):
        assert file.read_text(encoding="utf-8") in scripts.values() or any(
            file.read_text(encoding="utf-8") == s.text for s in tree.findall(".//*[@name='Source']")
        ), file
lobby = ET.parse("lobby.rbxlx")
sources = {node.text for node in lobby.findall(".//*[@name='Source']")}
for directory in ("client", "shared", "lobby"):
    for file in Path("src", directory).glob("*.luau"):
        assert file.read_text(encoding="utf-8") in sources, file
for module in ("Roles", "Progress", "Dock", "Scenery"):
    assert Path("src/survival", module + ".luau").read_text(encoding="utf-8") in sources
assert main not in sources
def child(parent, name):
    matches = [
        item for item in parent.findall("Item")
        if item.findtext("Properties/*[@name='Name']") == name
    ]
    assert len(matches) == 1, (name, len(matches))
    return matches[0]


for place in (tree, lobby):
    server = child(place, "ServerScriptService")
    folder = child(server, "Main")
    assert child(folder, "Main").get("class") == "Script"
    dock = child(folder if place is tree else server, "Dock")
    assert dock.get("class") == "ModuleScript"
    assert 'remote.Name = "Board"' in dock.findtext("Properties/*[@name='Source']")
    assert child(child(place, "Workspace"), "Spawn").get("class") == "SpawnLocation"
    client = child(child(child(place, "StarterPlayer"), "StarterPlayerScripts"), "Client")
    assert child(client, "Boarding").get("class") == "ModuleScript"
    assert child(client, "Hud").get("class") == "LocalScript"
assert "require(script.Parent.Dock)" in scripts["Port"]
print("Rutas de arranque, muelle, interfaz y scripts de ambos lugares verificados")
