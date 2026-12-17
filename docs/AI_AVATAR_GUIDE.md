# Creating avatars and pose animations for Still

Still is a native Godot 4.7.2 yoga and stretching app for macOS and Windows. Avatars are interchangeable appearances applied to shared pose geometry and motion clips. A new character should keep every existing routine, side instruction, timer, and cue sound working.

Start with a profile using an existing visual style. This usually requires one JSON file and no renderer changes. A new silhouette needs a renderer extension and visual checks across the complete pose library. The prompt collection in [AVATAR_PROMPTS.md](AVATAR_PROMPTS.md) provides separate briefs for both paths, animation work, and review.

Give another AI this guide, the prompt collection, and either the repository or the **Still Avatar Authoring Kit** archive. A description or reference image alone does not contain the code needed to produce a compatible character.

## What the current app supports

The included collection has twelve original characters:

| Character | Category | Visual identity |
|---|---|---|
| Sage | People | Sage clothing and a dark hair bun |
| Ari | People | Deep brown skin and short dark hair |
| June | People | A bob haircut, spectacles, and lavender clothing |
| Pip | Simple | Warm terracotta stick figure |
| Dot | Simple | Chalk-colored face and round spectacles |
| Moss | Robots | Rounded green robot and antenna |
| Nova | Robots | Lavender robot with a dark visor |
| Finch | Creatures | Fox ears and a cream muzzle |
| Clover | Creatures | Long rabbit ears |
| Olive | Creatures | Round bear ears and a softer body outline |
| Luna | Creatures | Cat ears, muzzle, and whiskers |
| Fern | Garden | A leafy crown and green palette |

Each character can breathe gently at rest, blink when its expression has open eyes, show a calm or happy expression, and give a short wave. These idle behaviors have per-character timing. Pose guidance has a separate animation setting. The avatar chooser filters by category and preserves the chosen character on this device.

All 76 pose entries have demonstrations: 45 held-stretch clips, 25 dynamic clips, and six clips with internal side or position changes. A guide preview loops its demonstration and provides Pause and Replay. During practice, dynamic movements cycle and held stretches keep their target shape with a breathing ring. Setup phases show the target reference unless a specific small approach has been authored. Session pause freezes the animation. The ring suggests an easy rhythm; it does not require a particular breath length.

The current motion system interpolates authored vector paths. It is a simplified visual demonstration rather than an anatomical simulation or a complete fixed-length skeletal rig. Most held-stretch previews show a steady pose reference with a breathing ring. Only explicitly authored small approaches animate; complete floor entry and exit transitions are not depicted. Keep written setup guidance visible. Character artwork does not replace instruction from a qualified yoga teacher.

## Files to read before making changes

| File | Responsibility |
|---|---|
| `content/avatars.json` | Installed character IDs, appearance, category, and idle personality |
| `schemas/avatar.schema.json` | Machine-readable schema for one proposed character file |
| `templates/avatar.example.json` | Valid starter file using the supported human style |
| `native/avatar_view.gd` | Appearance rendering, facial expression, idle behavior, greeting, and animated view |
| `native/pose_motion.gd` | Sampling and interpolating shared pose clips |
| `content/library.json` | Pose instructions and source-timed routines |
| `scripts/art.mjs` | Joint coordinates for the shared pose shapes |
| `scripts/build_assets.mjs` | Generates `content/pose_geometry.json` |
| `scripts/build_motion.py` | Samples joint paths and generates `content/pose_motion.json` |
| `scripts/reviewed_motion.py` | Movement-specific keys, support anchors, preview stages, and setup policies |
| `native/main.gd` | Avatar chooser, movement guide, player, and saved preferences |
| `scripts/avatar_tool.py` | Validates proposed profiles and adds them to the catalog |
| `tests/avatar_smoke.gd` | Character rendering and idle behavior checks |
| `tests/motion_smoke.gd` | Clip coverage, bounds, character compatibility, pause, and replay checks |
| `tests/ui_smoke.gd` | Native layout and animation-control integration |

`pose_geometry.json` and `pose_motion.json` are generated files. Edit their authoring sources and regenerate them. Routine timing lives separately in `library.json`, `routines.gd`, and `player_clock.gd`; appearance work should not change those timings.

## Add a character using an existing style

1. Copy `templates/avatar.example.json` to a new file, such as `templates/rowan.avatar.json`.
2. Choose a stable ID, name, description, category, supported style, colors, and optional details.
3. Validate the file with the command below.
4. Add it to the installed catalog. Existing IDs are protected unless `--replace` is supplied explicitly.
5. Run the native rendering and motion checks. Inspect the character in the app before packaging it.

```sh
python3 scripts/avatar_tool.py validate templates/rowan.avatar.json
python3 scripts/avatar_tool.py add templates/rowan.avatar.json
python3 scripts/avatar_tool.py validate
```

The proposed file has exactly two top-level keys: `id` and `profile`. The installed catalog is a dictionary keyed by ID; the add command performs that conversion. Do not paste the proposal wrapper directly into the installed catalog.

```json
{
  "id": "rowan",
  "profile": {
    "name": "Rowan",
    "description": "An easygoing guide in muted ocean colors.",
    "style": "human",
    "category": "people",
    "expression": "calm",
    "skin": "#8e5b43",
    "hair": "#292d30",
    "shirt": "#748f9b",
    "pants": "#405966",
    "accent": "#8e5b43",
    "mat": "#b9b3a2",
    "hair_style": "crop",
    "accessory": "none",
    "personality": {
      "breath_period": 5.5,
      "breath_amount": 0.007,
      "blink_interval": 5.0,
      "wave_speed": 3.0,
      "greeting_seconds": 2.4
    }
  }
}
```

The chooser reads the catalog automatically and displays its current count. Supported-style profiles do not require another button, another routine, or separate art for each pose. Preserve existing IDs because saved settings refer to them.

Restart after editing bundled catalog or generated motion files, which are cached during a run. Characters saved through the in-app creator refresh immediately.

## The in-app character creator

Choose **Your avatar → Create avatar**, or **Customize a copy** on a built-in character. The live editor offers neutral, feminine, and masculine silhouette presets; body, arm, leg, and head-size sliders; skin, shirt, pants, hair, and mat colors; hair style; eyes; mouth; freckles, blush, or brows; glasses; and resting expression. Presets are editable starting points and do not restrict color or face choices. Proportion controls change widths and head size, preserving the shared motion anchors and floor contacts rather than stretching limb lengths.

Preview standing, sitting, Cat–cow, lunge, and fold shapes. **Save & use avatar** selects the result and stores it locally. **Mine** filters saved custom characters. **Edit character** updates a custom profile; **Save as new** keeps the original. Cancel discards the isolated draft. Built-in characters always create a copy. The face is assembled from vector features; photo upload and arbitrary SVG face import are not implemented.

Custom profiles are stored under `custom_avatars` in the existing `user://still.json` alongside settings, practices, and history. Their IDs start with `custom_`. `native/avatar_profile.gd` validates loaded data and protects bundled IDs. `native/avatar_creator.gd` builds the editor. `Avatar.install_custom` installs profiles and clears cached textures; draft previews use a per-view profile override so unsaved edits never alter the catalog. The runtime profile fields use the same data contract as AI-authored proposals.

| Additional optional field | Allowed values | Purpose |
|---|---|---|
| `body_shape` | `neutral`, `feminine`, `masculine` | Shared torso silhouette; preset buttons also set starting limb widths |
| `head_scale` | 0.8–1.2 | Scales head, hair, and face around the head anchor |
| `eye_style` | `dots`, `oval`, `soft` | Open-eye shape or soft closed eyes; expressions can override eye closure |
| `mouth_style` | `soft`, `smile`, `neutral` | Mouth curve |
| `face_detail` | `none`, `freckles`, `blush`, `brows` | Simple vector face decoration |

Tapered torso silhouettes use the resampled center path and its local normals. Decorations move with the head anchor. Update the Python validator, JSON schema, GDScript profile contract, creator controls, and documentation together when adding a field. Run `tests/creator_smoke.gd` for creation, editing, persistence across relaunch, invalid data rejection, layout at short window sizes, and all three body presets across every pose and side. It uses an isolated test state file and removes that file afterward.

## Profile field reference

| Field | Required | Accepted values and behavior |
|---|---|---|
| `id` | Yes | 2–32 lowercase ASCII characters; starts with a letter; remaining characters may include digits, `_`, or `-` |
| `name` | Yes | 1–32 plain-text characters |
| `description` | Yes | 1–100 plain-text characters; short enough for two or three lines in a card |
| `style` | Yes | `human`, `stick`, `robot`, `fox`, `rabbit`, `bear`, `cat`, or `plant` |
| `category` | Yes | `people`, `simple`, `robots`, `creatures`, or `garden` |
| `expression` | Yes | `focused`, `calm`, `curious`, or `happy` |
| `skin` | Yes | Head and neck color |
| `hair` | Yes | Hair, facial linework, ear outlines, or robot face detail color |
| `shirt` | Yes | Torso color |
| `pants` | Yes | Leg color |
| `accent` | Yes | Arm color; usually skin for people and a body color for other characters |
| `mat` | Yes | Mat color |
| `hair_style` | No | `bun`, `crop`, `bob`, or `none`; human style only |
| `accessory` | No | `none` or `glasses` |
| `head_shape` | No | `round` or `visor`; robot style uses the visor variant |
| `body_width` | No | 9–40, in the shared vector coordinate system |
| `arm_width` | No | 6–16 |
| `leg_width` | No | 8–24 |
| `personality` | No | Optional timing fields described below |

All colors use six-digit hexadecimal form, such as `#748f9b`. The validator rejects unknown fields and markup characters in names/descriptions. A friendly concept name such as `dragon` is not a supported style until the renderer and validation rules implement it.

| Personality field | Range | Meaning |
|---|---|---|
| `breath_period` | 3.5–8.0 | Seconds per idle breathing cycle |
| `breath_amount` | 0–0.012 | Fractional idle size variation; keep it subtle |
| `blink_interval` | 3.0–8.0 | Seconds between idle blinks; closed-eye expressions remain closed |
| `wave_speed` | 2.0–5.0 | Alternating greeting-arm frames per second |
| `greeting_seconds` | 1.5–3.5 | Duration of an explicit greeting |

These personality values affect idle character behavior, not exercise speed, session duration, source timing, or required breathing. A slower personality must not lengthen a yoga hold.

## Design requirements for a new silhouette

Use an original, friendly character with readable limbs and a restrained palette. Keep elbows, knees, head direction, hands, and feet easy to distinguish from the background. Avoid large props, capes, tails, hair, or leaves that cover the pose. Assess facial detail at thumbnail size as well as player size.

The vector canvas is 400 by 280, with positive y pointing downward. Runtime textures are 800 by 560. The mat spans y=222 to 254. Each pose supplies a head center, one torso path, two arm paths, and two leg paths. Decorations belong to the head or body they follow. They must not stay behind when that body part moves, and must mirror with the character on the left side.

The seated head center is `(200, 104)` with a radius around 16. Standing and reclining poses use different centers. Never hard-code a new head at the seated coordinates. Build head details relative to the supplied `(x, y)`, as `_head()` does. Current decoration bounds allow tall rabbit ears or leaves to remain within the view box in the standing pose. Inspect every pose for clipping rather than approving a design from its seated portrait.

To add a renderer style:

1. Extend the supported style set in `avatar_tool.py` and `avatar.schema.json`.
2. Add head and accessory drawing in `avatar_view.gd`, using the profile and supplied head center.
3. Preserve the shared arm, torso, and leg path inputs. Change stroke widths within deliberate bounds; do not replace the poses with a seated-only illustration.
4. Add a catalog example and a valid proposed profile file.
5. Render every pose, both sides, several expressions, and several animation times.
6. Update the field reference and prompt context if the authoring contract changes.

A generated PNG or concept sheet is useful reference art. It is not automatically an interchangeable character for this renderer. Integrate the design as vector drawing code and a profile, or deliberately implement and document a separate sprite-based adapter.

## Author or improve a pose animation

Schema 3 uses four pairs of coordinates per limb. `build_motion.py` bakes them at sample indices 0, 10, 20 and 23. The three pairs in the torso are the start, quadratic control point and end. `native/figure.gd` draws the limbs, torso, mat and human face. `scripts/export_poses.gd` generates the standalone SVG set using the same renderer. It produces the reusable shapes and a clip for every pose ID in `library.json`. Head centers interpolate with the paths. The appearance renderer applies the selected character afterward, so the same clip works with every avatar.

A generated clip contains `kind`, `duration`, and `keyframes`, with optional `setup` and `half_switch` behavior. Each keyframe carries its own `cue`. Kinds are `hold`, `dynamic`, and `sequence`. A keyframe has a normalized `at` time from zero to one and a `shape` reference, with an optional side. The preview loops a clip; the session samples setup or hold behavior using the actual practice clock.

Improve motion in the authoring source. Keep floor contacts and supported joints stable where the movement requires them. Avoid a jump at the loop boundary, backwards neck circles, invented range increases, or elastic limbs caused by an unsuitable pair of shapes. A dynamic clip needs meaningful motion keyframes; moving the entire picture up and down is not enough. A held stretch should not repeatedly deepen during its timed hold. Use a steady reference rather than inventing an approach for a complex floor position.

Arm circles use 16 angular intervals. Free arms interpolate direction and projected segment length. Planted hands and head contacts use anchored paths. Do not describe the whole system as full-body IK or claim that passing software tests establishes anatomical correctness. Have a qualified movement professional review new exercise demonstrations before treating them as instruction-grade content.

```sh
node scripts/build_assets.mjs
python3 scripts/build_motion.py
godot --headless --path . --script scripts/export_poses.gd
```

StykAnimate can separately author richer motion or transparent image sequences. Direct `.piv`, `.stk`, or StykAnimate project loading is not implemented. Importing arbitrary SVG frames as a reusable rig is also not automatic: a future adapter must map anchors, pose IDs, timing, side mirroring, and appearance ownership. Use the [StykAnimate project](https://github.com/filippocalippo/StykAnimate-App) as an authoring reference without assuming its editor is a Godot runtime component.

## Validation and review

Run these commands from the project root, using Godot 4.7.2 on PATH. If it is installed elsewhere, substitute its executable path. The export script also supports `STILL_GODOT_BIN`.

```sh
python3 scripts/avatar_tool.py validate
node scripts/build_assets.mjs
python3 scripts/build_motion.py
godot --headless --path . --script scripts/export_poses.gd
godot --headless --path . --editor --import --quit
godot --headless --path . --script tests/avatar_smoke.gd
godot --headless --path . --script tests/motion_smoke.gd
godot --headless --path . --script tests/motion_semantics.gd
godot --headless --path . --script tests/ui_smoke.gd
godot --headless --path . --script tests/studio_smoke.gd
godot --headless --path . --script tests/creator_smoke.gd
godot --headless --path . --script tests/test_runner.gd
```

Review the native app at its supported minimum size and at a larger desktop size. Check the seated portrait, standing warm-up, cat–cow, low lunge, forward fold, reclining twist, bridge, left-side mirroring, greeting, and calm/happy expressions. Watch an entire preview loop, pause mid-movement, replay it, and pause a practice session. Check the motion-off state and a relaunch with the selected character saved.

Automated checks cover data validity, renderability, pose/clip coverage, sampled bounds, both sides, control wiring, pause/replay, and routine timing. They do not determine anatomical correctness, aesthetic quality, or platform acceptance on hardware that was not used. Exporting a Windows executable on a Mac is not a Windows runtime test.

Package tested builds with `python3 scripts/build.py all`. Public distribution signing and notarization are separate from a local development export. The authoring kit intentionally omits the large Godot engine and export templates; install the pinned editor/templates before building binaries on another machine.

## What another AI should hand back

A completed character task should include the stable ID, valid profile file, renderer changes if any, a catalog preview, a summary of checks actually run, and any untested platform or motion limitation. It should identify the source of any imported art and keep the app usable offline. For an animation task, include the modified authoring source, regenerated clip data, and a short loop preview.

Preserve local user settings and existing character IDs. Keep yoga timers and cue sounds unchanged unless the task explicitly asks to change them. Use the prompt matching the requested scope, then return a concrete, reviewable result instead of a description of how someone else could implement it.


## Movement review contract · 0.4.0

Read [MOTION-REVIEW.md](MOTION-REVIEW.md) before changing animations. Schema version 2 adds per-shape `head_angle`, `face_yaw`, `face_pitch`, `front_arms`, and `top_view`. These describe pose geometry, not avatar identity. `svg_shape()` and `blend()` preserve them. The head connects to the first torso point; decorations and expressions follow the transformed head. Arm layering must keep crossing limbs visible.

Alternate seated sides using stable leg identities and an explicit center. Never interpolate between a whole-body mirror and its original: the legs collapse through each other. Keep anatomical arm identities consistent when making an opposite-side upper body. Side-wave uses an explicitly labeled top view because side-view spine flexion would show the wrong plane of movement.

`setup: reference` shows a target diagram during setup without inventing an entry choreography. `setup: approach` is reserved for authored small movements. The timed hold remains stable for held poses. Sequence previews are compressed and labeled Preview; the actual player's internal subdivisions keep their source durations and labels.

`half_switch: side` changes self-massage hands at half the actual hold duration with a short transition. `half_switch: reverse` reverses chest circles continuously at half the actual duration. The sampler needs absolute elapsed segment time; do not replace it with a short loop clock. Texture keys include the half-state, transition progress, and duration to avoid replaying a hand switch or returning stale direction frames.

Run `tests/motion_semantics.gd` in addition to rendering tests. It checks stable lower bodies, grounded endpoints, neck-only movement, angel-wing direction, arm lowering in dynamic twists, stable bridge support, held poses, loop continuity, and actual half-session behavior through the renderer cache. Render all poses with `scripts/render_motion_audit.gd`, then run `python3 scripts/compose_motion_audit.py` to inspect contact sheets. Passing tests does not certify anatomy or replace instructor review.

Timed sequence clips also contain `practice_parts` and `center`. During a source hold, sample those actual part durations; use the first second inside each new part to return through center and reach its target. Do not add time to the routine. The sampled shape already contains the part side, so the renderer suppresses its separate outer side mirror for animated sequence holds. Absolute time distinguishes transition frames in the texture cache.
