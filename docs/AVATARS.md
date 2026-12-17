# Interchangeable companions · 0.4.0

Still includes twelve original characters: Sage, Ari, June, Pip, Dot, Moss, Nova, Finch, Clover, Olive, Luna, and Fern. Choose **Your avatar** in the sidebar and filter by People, Simple, Robots, Creatures, or Garden. The choice is saved on this device and applies to the builder, library, movement guide, and player.

![The twelve included characters](avatar-catalog.png)

Each character has individual idle breathing, blink, and greeting timing. **Relax** previews calm eyes; **Say hello** plays a short wave and happy expression. Clicking the selected idle character also triggers the greeting. **Idle motion** controls automatic breathing and blinking. **Pose animation** independently controls movement demonstrations; turning it off keeps the original still diagrams.

## Make your own

Choose **Create avatar** or **Customize a copy**. Start with a neutral, feminine, or masculine silhouette, then adjust body width, arm width, leg width, and head size. Choose skin, shirt, pants, hair, and mat colors. Build a face with eyes, mouth, freckles, blush, brows, glasses, and a resting expression. Hair styles include bun, crop, bob, and none. A live preview shows several poses.

**Save & use avatar** saves locally and selects the character. Find your saved characters under **Mine**, edit them, or choose **Save as new** to keep another version. Cancel leaves saved characters unchanged. Built-in characters always create a copy. The face uses simple vector features; photo uploads and arbitrary SVG imports are not supported in this version.

## Animated pose guidance

All 76 movement entries have a shared motion clip. In **Movements**, select **View animation** to play, pause, or replay a demonstration with the selected character. The footer names the current stage.

During practice, setup phases show a reference position unless a specific small approach is authored. Dynamic exercises cycle gently; held stretches keep their target shape with a small breathing ring. Internal subdivisions retain their original labels, durations, and cues. Session pause freezes the motion. Next-move thumbnails stay still so the active movement has visual priority.

These are simplified, original path animations. They do not model anatomy, enforce fixed bone lengths, or show every floor transition required to enter a position. Of 45 held stretches, 26 have short setup demonstrations and 19 use a steady diagram with a breathing cue. Follow the written setup and learn unfamiliar techniques from the linked source or a qualified instructor.

![Three characters sharing the Cat–cow clip](pose-animation-preview.gif)

## Extend the system with another AI

The full [AI avatar guide](AI_AVATAR_GUIDE.md) documents the renderer, supported fields, schema, validator, creator, authoring workflow, motion system, and review checklist. [AVATAR_PROMPTS.md](AVATAR_PROMPTS.md) supplies copy-ready prompts for profiles, new silhouettes, concept art, personality, motion, debugging, and review.

The **Still Avatar Authoring Kit** archive contains a runnable Godot source project, both documents, a valid starter profile, schema, validator, tests, and preview assets. Install Godot 4.7.2 separately. No engine, export templates, user preferences, or cache directories are included.

Identity lives in `content/avatars.json`, shared shapes in `content/pose_geometry.json`, and shared clips in `content/pose_motion.json`. Local custom characters live in `user://still.json`. `native/avatar_view.gd` draws the chosen character on shared shapes; `native/pose_motion.gd` samples the clips. Routine clocks and cue timing remain independent of appearance.

## StykAnimate direction

[StykAnimate](https://github.com/filippocalippo/StykAnimate-App) inspired the reusable character and motion direction. Still uses its own native Godot renderer and original assets; no StykAnimate code or community characters are bundled. Direct StykAnimate project import is not implemented. The guide and prompts describe a future adapter, including the need to inspect a real export and preserve licensing, anchors, timing, and character independence.
