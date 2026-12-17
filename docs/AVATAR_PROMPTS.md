# Reusable AI prompts for Still avatars

Use these prompts with the repository or the Still Avatar Authoring Kit and [AI_AVATAR_GUIDE.md](AI_AVATAR_GUIDE.md). Replace text in square brackets with your character brief. The prompts distinguish a concept, a compatible data file, a new renderer style, and a pose animation so an AI can produce the correct artifact.

## Start any coding session with this context

```text
You are working on Still, a native Godot 4.7.2 yoga/stretching app for
macOS and Windows. Read docs/AI_AVATAR_GUIDE.md, content/avatars.json,
schemas/avatar.schema.json, templates/avatar.example.json,
native/avatar_view.gd, native/pose_motion.gd, and the relevant tests.

Character appearance, idle personality, shared pose geometry, animation
clips, and session timing are separate systems. Preserve that separation.
The app must work offline and continue to support every installed pose
and both sides when a character changes. Use original artwork.

First inspect the actual current files; this brief may outlive the code.
Implement the requested scope, run meaningful checks, and provide a
concrete result with changed files, preview, checks run, and limitations.
Do not claim platform or anatomy validation that was not performed.
```

## Add a character without changing the renderer

```text
Create a compatible Still avatar from this brief:
[NAME, PERSONALITY, PALETTE, HAIR OR ACCESSORY, EXISTING SUPPORTED STYLE].

Use an existing supported style. Produce a valid standalone proposal
with exactly {"id": "...", "profile": {...}}. Start from the provided
example and obey the schema and avatar_tool.py validation rules.
Use a new stable lowercase ID and a concise plain-text description.
Give it a distinct silhouette using supported hair/accessory/width
options, a readable palette, and restrained idle timing.

Validate the proposal, add it through scripts/avatar_tool.py, and run
the Godot avatar and motion checks. Do not edit pose geometry, routine
timing, beep behavior, or existing character IDs. Include a seated,
standing, and reclining preview. If the brief cannot be represented by
supported styles, explain the required renderer extension and use the
new-style task instead of inventing an unsupported style name.
```

## Implement an original new silhouette

```text
Build an original Still character with this silhouette:
[CHARACTER TYPE AND VISUAL BRIEF].

Read the current avatar contract first. Extend the renderer deliberately
if the existing styles cannot represent the design. Attach head details
to the supplied head center and keep all body paths and side mirroring
shared with existing poses. Preserve readable hands, feet, elbows,
knees, and floor contacts. Keep decorations within the 400×280 canvas
across every pose. Avoid accessories that hide instructional geometry.

Update the style enum, profile validator, JSON schema, authoring guide,
and example profile together. Add the character to the catalog with a
stable ID. Render every pose and side, inspect several animation times,
and check expressions and greeting behavior. Return implementation,
profile, catalog preview, actual test results, and any visual issues.
```

## Create concept art for a future character

```text
Design an original, friendly yoga companion named [NAME]. Its personality
is [PERSONALITY] and its visual theme is [THEME]. Use a restrained palette
that fits warm paper, sage, muted clay, and the existing Still collection.

Create a clear reference sheet with a front-facing seated portrait,
standing pose, side reach, reclining pose, neutral face, calm face,
happy face, and a greeting gesture. Keep limbs readable, hands and feet
unobscured, proportions consistent, and head decorations modest.
Include a small palette with color values. Avoid text-heavy decoration,
large props, dramatic lighting, perspective distortion, and scenery.

This sheet is visual reference, not a finished runtime asset. The intended
integration is the supplied shared-pose Godot renderer. Do not claim that
a raster image automatically satisfies the interchangeable avatar format.
```

## Convert approved concept art into a compatible avatar

```text
Use the attached approved concept as visual reference and the Still
repository as the implementation contract. Identify which details map
to profile fields and which need new vector drawing code.

Implement a faithful simplified version using the supplied head center,
shared pose paths, supported canvas, and existing mirroring. Keep the
same character identity in standing, seated, kneeling, and reclining
poses. A seated-only image is insufficient. If any feature cannot fit
without hiding the pose, simplify it and explain that choice.

Provide a valid proposal file, renderer/schema changes if necessary,
regenerated previews, all-pose rendering checks, and a short animation
preview. Preserve routine timing and native Godot operation.
```

## Give a character a personality without changing yoga motion

```text
Refine [CHARACTER_ID] so its personality feels [CALM / CURIOUS / PLAYFUL /
STEADY, WITH A SPECIFIC BRIEF]. Inspect the current per-profile personality
fields and their enforced limits.

Use small idle breathing changes, blink timing, expression, and greeting
rhythm. Respect idle-motion-off behavior and explicit pause. Do not make
the character bob, blink distractingly, or wave during exercise guidance.
Do not change a stretch duration, required breathing cadence, source
sequence, or dynamic pose speed to express character personality.

Prefer data-only changes. If a new behavior genuinely needs code, keep
it separate from pose sampling and add a regression check. Show the
idle and greeting before/after with the exact field changes.
```

## Author or improve one animated pose

```text
Improve the shared animation for pose [POSE_ID] in Still.
Read its written instructions and source reference, its geometry in
scripts/art.mjs, the authoring definitions in scripts/build_motion.py,
and native/pose_motion.gd before changing anything.

Distinguish the preview demonstration, setup phase, and timed hold.
For a dynamic movement, author a continuous comfortable cycle. For a
held stretch, show a conservative approach and release in preview, then
keep the target steady during the hold. Preserve named sides, supported
joints, hands/feet on the floor where required, and loop continuity.
Do not replace meaningful movement with a whole-image bounce.

Keep the clip independent of appearance. Regenerate the motion data and
check it with every avatar and both sides. Pause and replay it in the
native guide and pause it in a practice. Provide a short preview and
identify any movement detail that still needs professional review.
```

## Prepare StykAnimate authored motion for integration

```text
Plan and implement a scoped adapter for original motion authored in
StykAnimate, using the current Still source as the integration target.
Inspect the actual export format and current repository first.

The current app does not directly import .piv/.stk/StykAnimate projects.
Choose an explicit interchange format such as transparent frame sequences
or a documented shared-joint format. Define pose IDs, joint/anchor names,
canvas size, frame rate, duration, mirroring, loop boundaries, and the
separation of character style from motion. Use one test clip first.

Preserve Godot as the runtime and keep exported assets available offline.
Do not silently bundle an editor or assume arbitrary SVG frames are a
skinnable skeleton. Document asset provenance and any third-party code
actually used. Test the adapter on a dynamic pose, a held stretch,
multiple avatar appearances, pause/replay, and left-side mirroring.
Return the implemented adapter and test assets, not just a proposed plan.
```

## Review a proposed avatar or clip

```text
Review [CHANGED_FILES] for compatibility with the current Still app.
Read the avatar guide, schema, validator, renderer, motion sampler,
and tests. Inspect the actual generated previews.

Check stable IDs, required fields, valid colors, supported style values,
head-relative decorations, all-pose coverage, both sides, clipping,
limb readability, bounded animation, motion-off behavior, pause/replay,
cache bounds, saved selection, and unaffected routine timing.

Separate data errors, implementation defects, aesthetic observations,
and movement details needing professional review. Prioritize concrete
failures. For each actionable issue, identify the file and smallest useful
fix. Run available checks and state exactly what was tested. Do not
approve an avatar solely because one seated portrait looks good.
```

## Repair an integration that renders incorrectly

```text
Diagnose [CHARACTER_OR_POSE_ID] in the supplied Still repository.
Observed behavior: [SYMPTOM AND REPRODUCTION]. Expected behavior: [RESULT].

Reproduce the smallest failing pose, side, appearance, and animation time.
Determine whether the cause is profile data, generated geometry, clip
authoring, pose sampling, appearance drawing, caching, or UI integration.
Fix the authoring source when a generated file is involved, regenerate,
and add a targeted regression check. Preserve unrelated poses and timers.

Return a working fix, a corrected preview, the cause, and the verification
performed. If a platform-specific problem cannot be reproduced here,
leave a precise reproduction procedure rather than claiming it is solved.
```

## Finish and hand off the work

```text
Prepare the completed Still avatar/animation change for another person
or AI to continue. Update the authoring guide only where the actual
contract changed. Include the valid profile, necessary renderer or motion
source changes, generated data, and previews. Run validation, the avatar
check, motion check, native UI check, and routine tests.

Report stable IDs added, controls affected, exact checks and results,
preview paths, untested platforms, and remaining anatomical/animation
limitations. Package a source handoff without engine binaries, caches,
credentials, local settings, or unrelated files. Keep the instructions
portable; use project-relative paths and the documented Godot version.
```


## Extend the in-app character creator

```text
Extend Still's simple character creator with [REQUESTED_FEATURE].
Read native/avatar_creator.gd, avatar_profile.gd, avatar_view.gd,
main.gd persistence, the schema, Python validator, and creator tests.

Keep the live preview visible while controls scroll. Preserve explicit
Save & use, Cancel, editing stable custom IDs, and Save as new. Built-in
characters must remain intact. Draft changes must not mutate the saved
catalog. Save custom profiles locally under custom_avatars and validate
loaded data before rendering it.

Current body presets are neutral, feminine, and masculine; all are
editable. Current proportions change body/arm/leg widths and head size,
while motion anchors and floor contacts remain shared. Faces use vector
eyes, mouth, freckles/blush/brows, and glasses. Preserve character choice
across all 76 animated poses, both sides, and app relaunch.

Update the GDScript profile contract, JSON schema, Python validator, UI,
renderer, tests, and guide together for new fields. Test invalid input,
Cancel, Save, Edit, Save as new, isolated persistence across relaunch,
minimum window layout, and every pose with the new feature. If adding
image faces later, specify image format, dimensions, local copying,
transparency, head-relative anchoring, and import failure behavior;
do not pretend the current version already supports image upload.
```
