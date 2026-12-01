"""Install the pinned official Windows Copilot CLI locally, verifying npm SHA512."""
import base64
import hashlib
import io
import json
from pathlib import Path
import tarfile
import urllib.request

VERSION = "1.0.117"
ROOT = Path(__file__).resolve().parents[1]


def install(opener=None):
    opener = opener or urllib.request.build_opener()
    url = f"https://registry.npmjs.org/@github/copilot-win32-x64/{VERSION}"
    with opener.open(url, timeout=30) as response:
        metadata = json.load(response)
    with opener.open(metadata["dist"]["tarball"], timeout=120) as response:
        data = response.read()
    expected = metadata["dist"]["integrity"].removeprefix("sha512-")
    if base64.b64encode(hashlib.sha512(data).digest()).decode() != expected:
        raise RuntimeError("Copilot package integrity mismatch")
    folder = ROOT / f".godot/agent-tools/copilot-{VERSION}"
    folder.mkdir(parents=True, exist_ok=True)
    with tarfile.open(fileobj=io.BytesIO(data), mode="r:gz") as archive:
        for member in archive.getmembers():
            if not member.isfile():
                continue
            relative = Path(*Path(member.name).parts[1:])
            target = (folder / relative).resolve()
            if not target.is_relative_to(folder.resolve()):
                raise RuntimeError("Invalid package path")
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes(archive.extractfile(member).read())
    print(f"Copilot {VERSION} installed locally; SHA512 verified: {folder}")


if __name__ == "__main__":
    import argparse
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--direct", action="store_true", help="Direct HTTPS connection if the environment's proxy is unavailable.")
    args = parser.parse_args()
    install(urllib.request.build_opener(urllib.request.ProxyHandler({})) if args.direct else None)
