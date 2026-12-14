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
for directory in ("client", "shared", "survival", "server"):
    for file in Path("src", directory).glob("*.luau"):
        assert file.read_text(encoding="utf-8") in scripts.values() or any(
            file.read_text(encoding="utf-8") == s.text for s in tree.findall(".//*[@name='Source']")
        ), file
lobby = ET.parse("lobby.rbxlx")
sources = {node.text for node in lobby.findall(".//*[@name='Source']")}
for directory in ("client", "shared", "lobby", "server"):
    for file in Path("src", directory).glob("*.luau"):
        assert file.read_text(encoding="utf-8") in sources, file
for module in ("Roles", "Progress"):
    assert Path("src/survival", module + ".luau").read_text(encoding="utf-8") in sources
assert main not in sources
print("Scripts de ambos lugares y orden de inicio verificados")
