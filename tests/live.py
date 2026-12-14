"""Compare local sources against a running Rojo 7.7 survival session."""
from pathlib import Path
import re
from urllib.request import ProxyHandler, build_opener

client = build_opener(ProxyHandler({}))


def read(endpoint):
    with client.open("http://127.0.0.1:34872/api/" + endpoint, timeout=5) as response:
        return response.read()


# Rojo protocol 5 sends MessagePack. Inspect only the root ID and literal source
# bytes so this optional check does not need a third-party decoder.
info = read("rojo")
assert b"WildlandsSurvival" in info, "Rojo sirve otro proyecto"
root = re.search(rb"rootInstanceId.{1,2}([0-9a-f]{32})", info)
assert root, "Formato de Rojo incompatible con la prueba de sincronización"
body = read("read/" + root.group(1).decode()).replace(b"\r\n", b"\n")
files = [file for folder in ("client", "shared", "survival")
         for file in Path("src", folder).glob("*.luau")]
missing = [str(file) for file in files if file.read_bytes().replace(b"\r\n", b"\n") not in body]
assert not missing, f"Reinicia rojo serve survival.project.json. Faltan cambios en {missing}"
print(f"Rojo activo entrega {len(files)} scripts actualizados")
