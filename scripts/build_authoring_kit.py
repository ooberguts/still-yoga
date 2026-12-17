#!/usr/bin/env python3
"""Package the native source and AI authoring handoff; never include runtimes or user data."""
from pathlib import Path
import zipfile
ROOT=Path(__file__).resolve().parents[1]
output=ROOT/'releases/Still-Avatar-Authoring-Kit.zip'
folders=['.github','native','content','assets','scripts','schemas','templates','tests','docs']
files=[ROOT/p for p in ['.gitignore','.gitattributes','project.godot','export_presets.cfg','README.md','package.json']]
for folder in folders:
    files.extend(p for p in (ROOT/folder).rglob('*') if p.is_file() and '__pycache__' not in p.parts and not p.name.endswith(('.import','.pyc')) and p.name!='.DS_Store')
output.parent.mkdir(exist_ok=True)
with zipfile.ZipFile(output,'w',zipfile.ZIP_DEFLATED) as archive:
    for path in sorted(files):archive.write(path,Path('Still-Avatar-Authoring-Kit')/path.relative_to(ROOT))
print('Created',output)
