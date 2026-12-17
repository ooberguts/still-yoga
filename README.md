# Still

[![Desktop builds](https://github.com/ooberguts/still-yoga/actions/workflows/desktop.yml/badge.svg)](https://github.com/ooberguts/still-yoga/actions/workflows/desktop.yml)

A native **Godot 4.7.2** desktop yoga and stretching companion for macOS and Windows. Bring your own music; Still plays only its movement cues.

Built with the [MIT-licensed Godot Engine](https://godotengine.org/license/).

Version **0.4.0** redraws the movement library for all twelve avatars and saved custom characters. Open any step in a routine preview to study it at half speed or drag the slider to a specific position. Press **L** during practice for a larger view from the mat.

![Still showing a low lunge](docs/interface-player.png)

[Practice builder](docs/interface-home.png) · [Character collection](docs/avatar-catalog.png) · [Cat–cow animation](docs/pose-animation-preview.gif) · [All 76 movements](docs/motion-review/index.html)

## Download

Get the [latest release](https://github.com/ooberguts/still-yoga/releases/latest) for macOS or Windows x64. These are local development builds. The Mac app has an ad hoc signature and the Windows app is unsigned.

Each push to main and each pull request runs [Desktop builds](https://github.com/ooberguts/still-yoga/actions/workflows/desktop.yml) on macOS and Windows. The workflow verifies Godot and the templates by SHA-256, runs the tests, packages each platform and checks that the extracted app starts headlessly. To build on demand, select **Run workflow** on the Actions page. Each successful job publishes a ZIP under Artifacts.

## Use the app

Open **Still.app** from the Mac archive, or extract the Windows archive and open **Still.exe**. No Godot editor, JavaScript runtime, internet connection, account or API key is needed to practice. Source links open in your browser.

- Choose 5–45 minutes and one or two focus areas. Optional five-minute walking warm-up counts within the time you choose (minimum eight-minute session with warm-up).
- Preview the exact sequence before starting. Save your own practices to the library.
- Open a movement to play, pause, or replay its demonstration. Practice animations follow the session clock; written setup instructions, gentler alternatives, next-move previews, beeps, and optional installed English speech remain available.
- Choose from twelve people, creatures, robots, and simple characters under Your avatar. Or create your own: adjust body presets and proportions, clothing and skin colors, hair, eyes, mouth, and face details. Saved characters work with every pose. See [avatar notes](docs/AVATARS.md).
- Adjust cue volume and choose Soft bell, Clear beep or Warm tone. Test over the music already playing in your music app.
- Space pauses/resumes, left/right arrows change movement, F toggles fullscreen. Settings pause the session. A long sleep or runtime interruption pauses the timer instead of skipping ahead.
- Settings, saved practices and finished-session history live in Godot’s local `user://still.json`. There is no telemetry, microphone access or background network traffic.

## Content

The [movement review](docs/MOTION-REVIEW.md) records the animation corrections, pose-by-pose checks, and remaining 2D limitations.

The custom builder uses fixed movement blocks with source references in the app. It preserves both sides, posture order, settling/rest periods and the requested total duration. Longer sessions repeat blocks in rounds. Its specific routines have not been reviewed by a qualified yoga instructor or clinically validated.

Mady Morrison presets are independent companions for her most popular **music-only stretching** videos. See [the content notes](docs/CONTENT.md) for the dated popularity selection, original links and timing conventions. Still supplies original diagrams and sound cues; no creator video, music or branding is bundled. Simplified diagrams are not an exact reproduction of her technique.

Use a comfortable range, breathe naturally and stop for pain. For injuries, pregnancy or medical conditions, get individual guidance. Learn unfamiliar movements with a qualified instructor.

## Open the project

Import `project.godot` into Godot **4.7.2** and press Run. The runtime is entirely GDScript and Godot UI/audio. There is no Electron or webview dependency.

```
godot --headless --path . --editor --import --quit
godot --headless --path . --script tests/test_runner.gd
godot --headless --path . --script tests/avatar_smoke.gd
godot --headless --path . --script tests/motion_smoke.gd
godot --headless --path . --script tests/motion_semantics.gd
godot --headless --path . --script tests/ui_smoke.gd
godot --headless --path . --script tests/studio_smoke.gd
godot --headless --path . --script tests/creator_smoke.gd
```

## Export

Place the official 4.7.2 export-template files `macos.zip` and `windows_release_x86_64.exe` in `.runtime/templates/`. These are official Godot templates, not part of the application source. Then:

```
python3 scripts/build.py all
```

Set `STILL_GODOT_BIN` to your Godot executable if it is not on PATH. Mac exports are universal (Apple Silicon and Intel). Windows exports target x64. Builds are local development distributions; public release signing/notarization and testing on Windows remain separate release work.

## Edit or extend

For compatible new characters, give another AI the [avatar creation guide](docs/AI_AVATAR_GUIDE.md), [copy-ready prompts](docs/AVATAR_PROMPTS.md), and source project. `releases/Still-Avatar-Authoring-Kit.zip` contains a portable source handoff with the schema, starter profile, validator, tests, and preview assets. It excludes the Godot engine and export templates.

- `native/main.gd`: native screens, player, audio, local persistence.
- `native/avatar_view.gd` and `native/figure.gd` draw and animate the character on shared pose geometry.
- `native/avatar_creator.gd`: live character editor; `native/avatar_profile.gd`: local profile validation.
- `native/pose_motion.gd`: shared animated demonstrations, separate from routine timing.
- `content/avatars.json`: installed character profiles; validate or add with `scripts/avatar_tool.py`.
- `native/routines.gd`: duration budgeting, paired blocks and source-timed presets.
- `native/player_clock.gd`: monotonic timer, pause and interruption handling.
- `content/library.json`: original movement instructions, sources, sequencing blocks and manually transcribed source timelines.
- `assets/poses/`: original vector illustrations. After editing `scripts/art.mjs`, run `node scripts/build_assets.mjs`, then `python3 scripts/build_motion.py` and `godot --headless --path . --script scripts/export_poses.gd` (Node is optional developer tooling only).
- `assets/audio/`: original synthesized cue sounds.
- `tests/`: exhaustive duration/bilateral checks, source-timeline continuity, asset coverage, timer boundaries and native UI smoke coverage.
