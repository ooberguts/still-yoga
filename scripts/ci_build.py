"""Bootstrap a clean Windows or macOS runner from verified Godot releases."""
import hashlib
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import zipfile

ROOT = Path(__file__).resolve().parents[1]
VERSION = "4.7.2-stable"
BASE = f"https://github.com/godotengine/godot-builds/releases/download/{VERSION}/Godot_v{VERSION}_"
DIGESTS = {
    "macos.universal.zip": "c58a24e31d720be9d62f60cb5627c4e695fb72f21b0cfe1bc9ccaa9a3b3ba63e",
    "win64.exe.zip": "731980f9608d61333e5baf54a2ef17210acc7a538446c0cb9969f002aca1e953",
    "export_templates.tpz": "f298490b8d44d934be425a5a65a51bf15f422428b229a06a6e11d9ffea248011",
}


def download(name, temp):
    dest = temp / name
    print(f"Downloading Godot {VERSION} {name}")
    subprocess.run(["curl", "--fail", "--location", "--silent", "--show-error",
                    "--retry", "3", "--output", dest, BASE + name], check=True)
    with dest.open("rb") as stream:
        if hashlib.file_digest(stream, "sha256").hexdigest() != DIGESTS[name]:
            raise RuntimeError(f"Unexpected checksum for {name}")
    return dest


def unpack(archive, directory, mac):
    if mac:
        subprocess.run(["ditto", "-x", "-k", archive, directory], check=True)
    else:
        with zipfile.ZipFile(archive) as z:
            z.extractall(directory)


def build(temp):
    if sys.platform not in ("darwin", "win32"):
        raise SystemExit("Use a macOS or Windows runner.")
    mac = sys.platform == "darwin"
    editor = download("macos.universal.zip" if mac else "win64.exe.zip", temp)
    unpack(editor, temp, mac)
    engine = temp / ("Godot.app/Contents/MacOS/Godot" if mac else
                     f"Godot_v{VERSION}_win64_console.exe")
    templates = ROOT / ".runtime" / "templates"
    templates.mkdir(parents=True, exist_ok=True)
    (templates.parent / ".gdignore").touch()
    template = "macos.zip" if mac else "windows_release_x86_64.exe"
    with zipfile.ZipFile(download("export_templates.tpz", temp)) as z:
        with z.open("templates/" + template) as source, (templates / template).open("wb") as out:
            shutil.copyfileobj(source, out)
    subprocess.run([sys.executable, "-u", "scripts/build.py", "mac" if mac else "windows"],
                   cwd=ROOT, env=dict(os.environ, STILL_GODOT_BIN=str(engine)), check=True)
    archive = ROOT / "releases" / ("Still-macOS.zip" if mac else "Still-Windows-x64.zip")
    folder = temp / "launch"
    unpack(archive, folder, mac)
    if mac:
        subprocess.run(["codesign", "--verify", "--deep", "--strict", folder / "Still.app"], check=True)
    binary = folder / ("Still.app/Contents/MacOS/Still" if mac else "Still.exe")
    log = temp / "startup.log"
    subprocess.run([binary, "--headless", "--audio-driver", "Dummy", "--quit-after", "12",
                    "--log-file", log], cwd=folder, timeout=60, check=True)
    output = log.read_text(encoding="utf-8", errors="replace")
    print(output)
    if "ERROR:" in output or "Godot Engine" not in output:
        raise SystemExit("Unexpected startup log from exported app")
    print(f"Verified startup from {archive.name}")


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as directory:
        build(Path(directory))
