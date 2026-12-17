# Movement review · Still 0.4.0

December 17, 2026. The new joint drawings replace the earlier constant-width paths in all 76 movements. Separate shoulder, elbow, wrist and fingertip anchors define each arm. Hip, knee, ankle and toe points define each leg. Facing, head angle, near and far colors, and occlusion order convey depth. Sweeping arms interpolate projected lengths and angles. Planted hands retain their anchors.

The [current contact sheets](motion-review/index.html) sample every preview at five points. This release adds short approaches for low lunge, runner’s stretch, forward bends, shoulder bridge and other holds. During a practice, the approach runs once within the existing setup time. The chime marks the beginning of the steady target. There are 26 approaches, 19 static reference holds, 25 dynamic clips and six timed sequences.

The studio test checks hand bounds and head contact, setup endpoints, side selection, scrubbing, slow playback, return navigation and the large player. These are graphical and software checks. The 2D rig still uses projected lengths and approximates rotations, pressure, grip and depth. No clinical or teacher review was performed.

## Previous review · 0.3.1

The following ledger describes the earlier review and its references. The current artwork and approach count are described above.

Reviewed October 23, 2026. The previous checks established that clips rendered; they did not establish that the movement matched its cues. This pass examined every one of the 76 pose entries against its written movement, compared native-rendered samples before and after corrections, and added movement-specific regression checks.

## Findings and changes

The review found whole-body mirrors that collapsed seated legs during interpolation; angel wings moving overhead instead of closing forward; dynamic twists keeping both arms raised; generic held-pose rotations that moved supports; nearly motionless camel variations; hidden crossing arms; and neck stubs disconnected from the torso in floor positions. These are implementation defects, not stylistic preferences. The revised keys fix these mismatches while retaining routine durations and cue timing.

Static held stretches now use a steady reference and breathing ring unless a small, specific approach is authored. This avoids suggesting a complete entry choreography that the clip does not contain. Internal source subdivisions remain timed by the player; their compressed guide previews are labeled Preview and return through center. In practice, a short transition inside the first second of each new part replaces abrupt shape changes, retaining the exact part and session durations.

Self-massage switches hands and chest circles reverse direction at half the actual segment duration. Cache keys preserve that timing instead of repeating the switch every short cycle. Support/continuity checks cover those boundaries.

## Reference scope

Primary technique references checked in this pass include [NHS flexibility exercises](https://www.nhs.uk/live-well/exercise/flexibility-exercises/) for relaxed-shoulder neck movement, [ACE Cat–Cow](https://www.acefitness.org/resources/everyone/exercise-library/15/cat-cow/) for the quadruped support base and opposing spinal phases, [Cambridge University Hospitals thoracic exercises](https://www.cuh.nhs.uk/patient-information/thoracic-spine-exercises/) for upper-back rotation, and [Oxford University Hospitals seated exercise programme](https://www.ouh.nhs.uk/redirecthandler/?id=106308exercise&type=patientleaflet) for shoulder-roll stages. These references support movement principles, not every artistic choice or the source-video choreography. Yoga Journal pose pages were inaccessible during this pass; no verification is claimed from those pages.

All 76 entries were checked against the app's cues. This pass did not compare every animation frame with all ten original Mady videos, and it is not a yoga-teacher or clinical sign-off. The original video links remain available for technique review.

## Remaining limits

The renderer is a stylized 2D path system. It does not enforce fixed bone lengths, model joint loading, or reconstruct depth. Twists, crossed limbs, 90/90 rotations, hand/finger positions, and advanced transitions remain schematic. The asterisk in the ledger marks entries where depth or complex movement particularly limits interpretation. Those entries need a qualified teacher's review before they should be treated as complete teaching demonstrations. Other entries also remain unreviewed professionally.

Head decorations and faces follow the pose's head transform. Side-wave deliberately uses a labeled overhead view, with the face hidden. Standing/reclining references retain their established projection. A breathing ring is an optional pacing reminder, not a required breathing prescription.

## Pose-by-pose ledger

Each row records a cue/visual review, not anatomical certification. “Steady reference” means that the target pose holds with a breathing cue; it does not claim an animated entry or exit.

| Pose ID | Displayed behavior | Review result / correction |
|---|---|---|
| `breathe` | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `march` | Movement cycle | Added a feet-down passing position between steps. |
| `side` | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `dynamicSide` | Movement cycle | Fixed the seated base; arms change through an upright center. |
| `neck` | Steady reference / small authored approach | Actual head tilt; torso and arms remain neutral. |
| `neckSequence` | Timed parts / compressed preview | Kept the support base fixed and returned through center between named parts. |
| `neckForward` | Steady reference / small authored approach | Separated gentle nod from the hands-behind-head variant. |
| `cat` | Movement cycle | Kept hand/knee supports; added head inclination and shoulder connection. |
| `seatedCat` | Movement cycle | Hands stay on the knees while the chest rounds and opens. |
| `seatedTwist` * | Steady reference / small authored approach | Kept crossed arm visible; small authored upper-body approach. |
| `diagonal` | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `eagle` | Steady reference / small authored approach | Crossing forearms now render in front of the shirt. |
| `claspDynamic` | Movement cycle | Specific light-hand neck-nod keys; torso fixed. |
| `claspHold` | Steady reference / small authored approach | Own clasped-arm shape; timed hold stays steady. |
| `spineCircle` | Movement cycle | Small chest circle with fixed hands/base; continuous reversal halfway through the actual segment. |
| `chest` | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `massage` | Movement cycle | Opposite-shoulder hand is visible; smooth hand change halfway through the actual segment. |
| `thread` * | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `wrist` | Movement cycle | Small weight shift with grounded hand and knee supports. |
| `dog` | Movement cycle | Each toe retains its own anchor; alternate knee bends no longer exchange leg paths. |
| `lunge` | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `runner` | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `lizard` | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `sphinx` | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `proneTwist` * | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `puppy` | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `butterfly` | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `fold` | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `straddle` | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `twist` * | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `figure` * | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `hamstring` | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `child` | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `rest` | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `threadLeg` * | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `standingFold` | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `squat` | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `seatedCrossTwist` * | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `kneeHug` | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `bridge` | Movement cycle | Stable head, shoulder and foot supports through the hip lift. |
| `supineReach` | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `shoulderCircles` | Movement cycle | Four stages: relaxed, lifted, back, lowered. |
| `angel` | Movement cycle | Elbows close toward each other rather than rising overhead; forearms visible. |
| `thoracic` | Movement cycle | Bent elbow opens/closes while the supporting hand and knees stay fixed; arm layer corrected. |
| `locust` | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `heartTwist` * | Movement cycle | Gentle turn through center, replacing whole-body side tilts. |
| `camelShake` | Movement cycle | Hands behind hips, supported small lift, controlled lowering, then a leg release. |
| `bridgeHold` | Steady reference / small authored approach | Removed repeated-lift wording from the held variation. |
| `seatedTwistBoth` | Timed parts / compressed preview | Kept the support base fixed and returned through center between named parts. |
| `twistedLunge` | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `camelKneeling` * | Movement cycle | Seat-to-tall-kneel stages and alternating overhead reaches; feet retained. |
| `twistDynamic` * | Movement cycle | Reach up, lower hands while turning, return to center; stable seated base. |
| `sideBoth` | Timed parts / compressed preview | Kept the support base fixed and returned through center between named parts. |
| `calfKneeling` | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `wristSeated` | Movement cycle | Small wrist-direction keys plus light opposite-hand palm stretches; finger articulation remains schematic. |
| `squatTwist` | Timed parts / compressed preview | Kept the support base fixed and returned through center between named parts. |
| `seatedForward` | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `childTwist` * | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `sideWave` * | Movement cycle | Labeled top view shows side-to-side ribs; supports stay fixed; face hidden in overhead view. |
| `lungeCircle` * | Movement cycle | Supporting hand/base fixed; the sweeping arm uses bent-elbow keys above the mat. |
| `miniWild` * | Movement cycle | Added upright/support-hand stage before a small hip lift and controlled return. |
| `sideLeg` | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `hipRotation` * | Movement cycle | Legs move through raised-knee center; upper body, supporting hands and feet do not mirror. |
| `hipOpener` | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `pigeon` | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `downDog` | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `singleKnee` | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `happyBaby` * | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `halfNeck` | Movement cycle | Head follows a front half-circle; torso/arms/base do not mirror or rotate. |
| `childRoll` | Movement cycle | Hands and knee/foot supports retained while hips roll forward and back. |
| `crossFold` * | Timed parts / compressed preview | Kept the support base fixed and returned through center between named parts. |
| `chestFloor` | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `crossFoldStatic` * | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `neckSequenceLong` | Timed parts / compressed preview | Kept the support base fixed and returned through center between named parts. |
| `lungeQuad` | Steady reference / small authored approach | Checked target silhouette against written setup; removed generic approach motion. |
| `dogWaves` | Movement cycle | Retained hand/toe anchors while the heels rise and knees soften. |

## Verification and reproducibility

- Native-rendered contact sheets cover five normalized points in each preview, before and after the changes. Intermediate geometry and contact tests sample more densely; the visual sheets do not represent frame-by-frame video review.
- `tests/motion_semantics.gd` adds 2,720 assertions for support anchors, stable lower bodies, neck isolation, arm direction, actual halfway changes, cache state, steady holds, and seamless preview loops.
- Existing avatar, motion, UI, creator, source-timing, and routine tests are retained. The build scans Godot logs for script errors as well as process exit status.
- Author motion in `scripts/reviewed_motion.py` and static landmarks in `scripts/art.mjs`. Regenerate with `node scripts/build_assets.mjs` then `python3 scripts/build_motion.py` and `godot --headless --script scripts/export_poses.gd`.
- To recreate the visual review: run Godot headlessly with `--script scripts/render_motion_audit.gd`, then `python3 scripts/compose_motion_audit.py`. Results go to `.runtime/motion-audit/`. Optional Pillow is needed only to compose sheets.

See [the review sheets](motion-review/index.html) for the final rendered samples, and [the avatar guide](AI_AVATAR_GUIDE.md) for the shared character and motion contract. Windows execution and qualified movement review remain separate validation steps.
