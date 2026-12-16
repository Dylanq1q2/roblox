"""Build the two private-test places locally, without credentials or network access."""
import argparse
import base64
import json
from pathlib import Path
import struct
import subprocess
import tempfile
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]


def configure(node, root):
    if not isinstance(node, dict):
        return
    if "$path" in node:
        node["$path"] = str((root / node["$path"]).resolve(strict=True))
    for value in node.values():
        configure(value, root)


def check_place(file, attributes):
    tree = ET.parse(file)
    server = tree.find("./Item[@class='ServerScriptService']")
    encoded = server.findtext("Properties/BinaryString[@name='AttributesSerialize']")
    if not encoded:
        raise ValueError(f"{file.name} sin configuración de servidor")
    raw = base64.b64decode(encoded)
    for name, value in attributes.items():
        # Rojo encodes numeric attributes as a length-prefixed key and a float64.
        field = struct.pack("<I", len(name)) + name.encode() + struct.pack("<Bd", 6, value)
        if field not in raw:
            raise ValueError(f"Identificador incorrecto en {file.name} ({name})")
    scripts = {node.text for node in tree.findall(".//*[@name='Source']")}
    for name in ("Deployment", "Crossing", "Progress"):
        if (ROOT / "src/survival" / f"{name}.luau").read_text(encoding="utf-8") not in scripts:
            raise ValueError(f"Falta {name} en {file.name}")
    if any("QAStorage" in code or "RoundCheck" in code for code in scripts if code):
        raise ValueError("El paquete contiene una prueba de Studio")


def build(ids, verify):
    universe, lobby, island = ids
    if lobby == island or not all(0 < n <= 2**53-1 for n in ids):
        raise ValueError("Revisa los tres identificadores numéricos y usa dos lugares distintos.")
    attributes = {"BetaUniverseId": universe, "LobbyPlaceId": lobby, "SurvivalPlaceId": island}
    with tempfile.TemporaryDirectory(prefix="WildlandsBeta-") as directory:
        outputs = []
        for source, label in (("lobby", "Puerto"), ("survival", "Isla")):
            project = source + ".project.json"
            data = json.loads((ROOT / project).read_text(encoding="utf-8-sig"))
            configure(data["tree"], ROOT)
            data["tree"]["ServerScriptService"]["$attributes"] = attributes
            config = Path(directory) / project
            config.write_text(json.dumps(data), encoding="utf-8")
            output = config.with_name(f"Beta-{universe}-{label}.rbxlx")
            subprocess.run(["rojo", "build", str(config), "-o", str(output)], check=True)
            check_place(output, attributes)
            outputs.append(output)
        if verify:
            print("Configuración comprobada con ID ficticios. Se descartan las dos copias.")
            return
        for output in outputs:
            target = ROOT / output.name
            if target.exists():
                raise FileExistsError(f"Conserva o mueve primero la versión existente de {target.name}.")
        for output in outputs:
            with (ROOT / output.name).open("xb") as file:
                file.write(output.read_bytes())
            print(ROOT / output.name)
        print("Dos archivos locales para pruebas privadas. No se ha publicado nada.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    group = parser.add_mutually_exclusive_group(required=True)
    group.add_argument("--verificar", action="store_true")
    group.add_argument("--ids", nargs=3, type=int, metavar=("UNIVERSO", "PUERTO", "ISLA"))
    args = parser.parse_args()
    build((123456789, 123456789012345, 123456789012346) if args.verificar else args.ids, args.verificar)
