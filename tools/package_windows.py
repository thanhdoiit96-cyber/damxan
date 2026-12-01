"""Package the standalone player build; QA executables stay outside the ZIP."""
import hashlib
import json
from pathlib import Path
import zipfile

root = Path(__file__).resolve().parents[1]
folder = root / "builds/windows"
names = ["DamXanPrototype.exe", "DamXanPrototype.pck", "DamXanPrototype.console.exe",
         "README.txt", "GODOT_LICENSE.txt", "GODOT_COPYRIGHT.txt"]
manifest = {"version": "0.1.0", "status": "DRAFT_UNAPPROVED", "engine": "4.7.2.stable", "files": {}}
for name in names:
    path = folder / name
    manifest["files"][name] = {"bytes": path.stat().st_size, "sha256": hashlib.sha256(path.read_bytes()).hexdigest()}
(folder / "manifest.json").write_text(json.dumps(manifest, indent=2), encoding="utf-8")
archive = root / "builds/DamXanPrototype-Windows-x64.zip"
with zipfile.ZipFile(archive, "w", zipfile.ZIP_DEFLATED, compresslevel=6) as package:
    for name in names + ["manifest.json"]:
        package.write(folder / name, "DamXanPrototype/" + name)
with zipfile.ZipFile(archive) as package:
    if package.testzip() is not None:
        raise RuntimeError("ZIP integrity check failed")
digest = hashlib.sha256(archive.read_bytes()).hexdigest()
archive.with_suffix(".zip.sha256").write_text(f"{digest}  {archive.name}\n", encoding="ascii")
print(f"Packaged {archive.name}: {archive.stat().st_size} bytes; ZIP CRC passed")
print(f"SHA256 {digest}")
