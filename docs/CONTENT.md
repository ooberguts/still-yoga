# Content and timing notes

Still 0.4.0 · source selection checked October 23, 2026.

## Music-only source selection

The following ten videos were selected in order from [Mady Morrison’s channel, Popular](https://www.youtube.com/@madymorrison/videos?view=0&sort=p), filtering to music-only stretching practices. Spoken German yoga and strength workouts were excluded. View counts are the rounded values displayed by YouTube on that date; this is a dated selection, not a live ranking. Names below are Still’s companion labels.

| Rank | Companion / original source | Displayed views | Source section | App duration |
|---|---|---|---|---|
| 1 | [The daily full-body stretch](https://www.youtube.com/watch?v=g_tea8ZNk5A) | 105M | 0:11–16:01 | 15:50 |
| 2 | [Back stretch & recovery](https://www.youtube.com/watch?v=2eA2Koq6pTI) | 24M | 0:10–11:15 | 11:05 |
| 3 | [Neck, shoulders & a little ease](https://www.youtube.com/watch?v=s-7lyvblFNI) | 23M | 0:00–10:03 | 10:03 |
| 4 | [Gentle full-body stretch · longer practice](https://www.youtube.com/watch?v=CY6QP4ofwx4) | 20M | 0:13–27:33 | 27:20 |
| 5 | [Ten-minute morning stretch](https://www.youtube.com/watch?v=ihba9Lw0tv4) | 19M | 0:11–11:06 | 10:55 |
| 6 | [Daily posture stretch](https://www.youtube.com/watch?v=BPlCatqZRPI) | 14M | 0:11–10:41 | 10:30 |
| 7 | [Hips & lower-back stretch](https://www.youtube.com/watch?v=HzXkMnvqojE) | 10M | 0:11–14:51 | 14:40 |
| 8 | [Five-minute morning stretch](https://www.youtube.com/watch?v=sAf67xFS-qE) | 9.1M | 0:10–5:34 | 5:24 |
| 9 | [Stretch & unwind](https://www.youtube.com/watch?v=yqeirBfn2j4) | 7.6M | 0:11–14:11 | 14:00 |
| 10 | [Fifteen-minute morning stretch](https://www.youtube.com/watch?v=4snu7NxD4nM) | 6.8M | 0:11–13:41 | 13:30 |

## What is matched

Movement order, indicated sides, hold lengths, and the gaps between exercises were manually transcribed from the on-screen timers and exercise previews. The app retains up to ten seconds of setup immediately before the first hold and ends when the last hold ends. Earlier introductions and later outros are omitted. Consequently, the app duration can differ from a video’s title or total playback length.

Most gaps are ten seconds. The five-minute morning practice has two twelve-second gaps; the fifteen-minute morning practice has a fifteen-second gap before sphinx. These are explicit per-step values. Each app segment stores its original source timestamp, and automated checks verify that the timeline is continuous and ends at the recorded source endpoint. Visual transcription is approximately accurate to the displayed one-second timer; it is not a frame-accurate synchronization service.

Some source exercises include changes within a continuous hold. Neck sequences, paired seated bends/twists, squat twists, and the eighty-second cross-legged fold retain their internal subdivisions, with a new diagram, label, and cue at each change. All 76 movement entries have original interpolated vector demonstrations. Dynamic exercises loop; held stretches settle into a stable target shape during practice with a breathing ring. These simplified path animations do not model anatomy or show every transition needed to enter a position. Original written guidance simplifies the source movements and includes gentler alternatives. Learn unfamiliar or difficult techniques from the linked original source or a qualified instructor before following the timer alone.

Still includes no downloaded video, music, video frames, or Mady Morrison branding. It is an independent companion, with original illustrations, synthesized sounds, and instructions. Mady Morrison has not reviewed or endorsed it.

## Custom practices

The builder assembles predefined movement blocks by focus and available time. It is a deterministic local planner with seeded variations, not an AI model or a medical assessment. Blocks preserve both sides and their durations; rounds preserve a gradual posture sequence. Every session includes settling and closing rest. Eight-second setup periods count toward the selected total time. Holds in the selected blocks range from thirty to sixty seconds. Longer sessions repeat blocks in rounds.

The optional five-minute walking warm-up counts toward the selected budget, with a minimum eight-minute session. With it disabled, warm muscles before stretching. “Gentle” chooses the more accessible subset of custom blocks; it does not modify the source-matched presets or certify that a practice suits a particular person.

The specific generated combinations and diagrams have not been reviewed by a qualified yoga instructor or clinically validated. The MVP does not screen for injuries, pregnancy, conditions, or contraindications.

## Information sources

- [Mayo Clinic · Stretching essentials](https://www.mayoclinic.org/healthy-lifestyle/fitness/in-depth/stretching/art-20047931): Warm muscles first; use smooth movement, normal breathing, roughly 30-second holds and equal attention to both sides.
- [NHS · Flexibility exercises](https://www.nhs.uk/live-well/exercise/flexibility-exercises/): Gentle neck and whole-body mobility; build gradually within a comfortable range.
- [NHS · Stretching after exercise](https://www.nhs.uk/live-well/exercise/how-to-stretch-after-exercising/): Technique references for reclining hamstring and figure-four stretches.
- [Yoga Journal · Beginner pose library](https://www.yogajournal.com/poses/poses-by-level/beginners-poses/): Pose references for seated, kneeling and reclining yoga movements. Written cues and diagrams in Still are original.
- [NCCIH · Yoga effectiveness and safety](https://www.nccih.nih.gov/health/yoga-effectiveness-and-safety): General yoga evidence and limitations. The routine builder is a sequencing tool, not a clinically validated program or treatment.

Pose-level references are stored in `content/library.json` and linked from the Movement guide. These sources support general movement and stretching principles; they do not validate every generated sequence or every simplified illustration.

## Implementation and content QA

The native test suite checks every supported minute budget from 5 to 45, focus combinations, warm-up and gentle settings, bilateral timing, all ten preset timelines, internal subdivisions, required diagrams, and timer pause/interruption behavior. The UI smoke test renders all preset phases and checks internal labels. Passing these checks establishes software consistency, not professional movement approval.
