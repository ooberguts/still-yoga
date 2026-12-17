#!/usr/bin/env python3
"""Build the native app with Godot 4.7.2. Set STILL_GODOT_BIN if it is not on PATH."""
import argparse, os, shutil, subprocess, sys, zipfile, re
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser();parser.add_argument('target',choices=['mac','windows','all'],default='all',nargs='?');args=parser.parse_args()
engine=os.environ.get('STILL_GODOT_BIN') or shutil.which('godot')
if not engine:
    for candidate in [ROOT/'.runtime/Godot.app/Contents/MacOS/Godot',Path('/Applications/Godot.app/Contents/MacOS/Godot')]:
        if candidate.exists():engine=str(candidate);break
if not engine:sys.exit('Godot was not found. Set STILL_GODOT_BIN to the Godot executable.')
version=subprocess.check_output([engine,'--version'],text=True).strip()
if not version.startswith('4.7.2.'):sys.exit('This project is pinned to Godot 4.7.2; found '+version)
release=ROOT/'releases';release.mkdir(exist_ok=True)
(release/'.gdignore').touch()
(ROOT/'.runtime').mkdir(exist_ok=True)
(ROOT/'.runtime/.gdignore').touch()
subprocess.run([sys.executable,'scripts/avatar_tool.py','validate'],cwd=ROOT,check=True)
subprocess.run([sys.executable,'scripts/avatar_tool.py','validate','templates/avatar.example.json'],cwd=ROOT,check=True)
subprocess.run([sys.executable,'-m','unittest','discover','-s','tests','-p','test_avatar_tool.py'],cwd=ROOT,check=True)
documentation=['BUILD-NOTES.md','CONTENT.md','INTERFACE.md','AVATARS.md','AI_AVATAR_GUIDE.md','AVATAR_PROMPTS.md','MOTION-REVIEW.md','avatar-catalog.png','pose-animation-preview.gif']
documentation.extend(str(p.relative_to(ROOT/'docs')) for p in (ROOT/'docs/motion-review').rglob('*') if p.is_file())
def run(*options):
    result=subprocess.run([engine,'--headless','--path',str(ROOT),*options],cwd=ROOT,text=True,encoding="utf-8",errors="replace",stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=180)
    print(result.stdout,end='')
    if result.returncode or re.search(r'^ERROR:|SCRIPT ERROR:',result.stdout,re.M):
        raise SystemExit('Godot check/export failed: '+' '.join(options))
run('--editor','--import','--quit','--log-file',str(ROOT/'.runtime/build-import.log'))
run('--script','tests/test_runner.gd','--log-file',str(ROOT/'.runtime/build-tests.log'))
run('--script','tests/avatar_smoke.gd','--log-file',str(ROOT/'.runtime/build-avatars.log'))
run('--script','tests/motion_smoke.gd','--log-file',str(ROOT/'.runtime/build-motion.log'))
run('--script','tests/motion_semantics.gd','--log-file',str(ROOT/'.runtime/build-motion-semantics.log'))
run('--script','tests/ui_smoke.gd','--log-file',str(ROOT/'.runtime/build-ui.log'))
run('--script','tests/studio_smoke.gd','--log-file',str(ROOT/'.runtime/build-studio.log'))
run('--script','tests/creator_smoke.gd','--log-file',str(ROOT/'.runtime/build-creator.log'))
if args.target in ['mac','all']:
    run('--export-release','macOS',str(release/'Still-macOS.zip'),'--log-file',str(ROOT/'.runtime/build-mac.log'))
    with zipfile.ZipFile(release/'Still-macOS.zip','a',compression=zipfile.ZIP_DEFLATED) as archive:
        for name in documentation:
            if (ROOT/'docs'/name).exists():archive.write(ROOT/'docs'/name,name)
if args.target in ['windows','all']:
    folder=release/'Windows';folder.mkdir(exist_ok=True)
    run('--export-release','Windows',str(folder/'Still.exe'),'--log-file',str(ROOT/'.runtime/build-windows.log'))
    for name in documentation:
        if (ROOT/'docs'/name).exists():
            (folder/name).parent.mkdir(parents=True,exist_ok=True);shutil.copy2(ROOT/'docs'/name,folder/name)
    with zipfile.ZipFile(release/'Still-Windows-x64.zip','w',compression=zipfile.ZIP_DEFLATED) as archive:
        for name in ['Still.exe', *documentation]:
            if (folder/name).is_file():archive.write(folder/name,name)
subprocess.run([sys.executable,'scripts/build_authoring_kit.py'],cwd=ROOT,check=True)
print('Native build complete:',release)
