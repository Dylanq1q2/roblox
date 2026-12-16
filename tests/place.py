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
for module in ("Roles", "Progress", "Dock", "Scenery", "Appearance", "Crossing"):
    assert Path("src/survival", module + ".luau").read_text(encoding="utf-8") in sources
assert main not in sources
def child(parent, name):
    matches = [
        item for item in parent.findall("Item")
        if item.findtext("Properties/*[@name='Name']") == name
    ]
    assert len(matches) == 1, (name, len(matches))
    return matches[0]


def assert_cframe(item, x=None, y=None, z=None):
    props = item.find("Properties")
    assert props is not None
    name = item.findtext("Properties/*[@name='Name']")
    assert props.find("Vector3[@name='Position']") is None, name
    cf = props.find("CoordinateFrame[@name='CFrame']")
    assert cf is not None, name
    if x is not None:
        assert cf.findtext("X") == x, (name, "X", cf.findtext("X"), x)
    if y is not None:
        assert cf.findtext("Y") == y, (name, "Y", cf.findtext("Y"), y)
    if z is not None:
        assert cf.findtext("Z") == z, (name, "Z", cf.findtext("Z"), z)


for place in (tree, lobby):
    server = child(place, "ServerScriptService")
    folder = child(server, "Main")
    assert child(folder, "Main").get("class") == "Script"
    dock = child(folder if place is tree else server, "Dock")
    assert dock.get("class") == "ModuleScript"
    assert 'remote.Name = "Board"' in dock.findtext("Properties/*[@name='Source']")
    appearance = child(folder if place is tree else server, "Appearance")
    assert appearance.get("class") == "ModuleScript"

    shared = child(child(place, "ReplicatedStorage"), "Shared")
    for name in ("FirstSteps", "HandItems", "IslandLayout", "Outfits", "RailLayout", "StorageView", "Voyage"):
        assert child(shared, name).get("class") == "ModuleScript"

    workspace = child(place, "Workspace")
    spawn = child(workspace, "Spawn")
    assert spawn.get("class") == "SpawnLocation"
    assert_cframe(spawn, y="3", z="568")
    preview = child(workspace, "VistaPreviaPuerto")
    assert preview.get("class") == "Model"
    expected_preview = {
        "PlataformaPuerto": {"z": "568"},
        "MostradorJugar": {"z": "558"},
        "PlazaIzquierda": {"x": "-31"},
        "PlazaDerecha": {"x": "31"},
    }
    for part, coords in expected_preview.items():
        node = child(preview, part)
        assert node.get("class") == "Part"
        assert_cframe(node, **coords)
    if place is tree:
        centro = child(preview, "CentroIslaProcedural")
        assert centro.get("class") == "Part"
        assert_cframe(centro, x="0", y="1", z="0")

    starter = child(place, "StarterPlayer")
    client = child(child(starter, "StarterPlayerScripts"), "Client")
    assert child(client, "Boarding").get("class") == "ModuleScript"
    assert child(client, "Hud").get("class") == "LocalScript"
    assert child(client, "Storage").get("class") == "LocalScript"
    for name in ("FirstPerson", "Tutorial"):
        assert child(client, name).get("class") == "ModuleScript"
    if place is tree:
        char_scripts = child(starter, "StarterCharacterScripts")
        assert child(char_scripts, "Health").get("class") == "Script"
assert "require(script.Parent.Dock)" in scripts["Port"]
print("Rutas de arranque, muelle, interfaz y scripts de ambos lugares verificados")
