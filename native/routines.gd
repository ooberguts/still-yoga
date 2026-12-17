class_name StillRoutines
extends RefCounted

static func load_library() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://content/library.json"))

static func materialize(steps: Array, transition: int, first: bool = true) -> Array:
	var timeline: Array = []
	for i in steps.size():
		var step: Dictionary = steps[i]
		if i > 0 or first:
			var move: Dictionary = step.duplicate(true)
			move.merge({"type":"move","duration":transition,"stepIndex":i}, true)
			timeline.append(move)
		var hold: Dictionary = step.duplicate(true)
		hold.merge({"type":"hold","stepIndex":i}, true)
		timeline.append(hold)
	return timeline

static func preset(library: Dictionary, id: String) -> Dictionary:
	for p in library.presets:
		if p.id != id: continue
		var r: Dictionary = p.duplicate(true)
		var steps: Array = []
		for s in r.sequence:
			steps.append({"poseId":s[0],"duration":int(s[1]),"side":s[2] if s.size() > 2 else ""})
		r.steps = steps
		r.transition = 10
		r.timeline = []
		for i in steps.size():
			var gap: int = int(r.transitions[i]) if r.has("transitions") else (int(r.get("initialSetup",0)) if i == 0 else 10)
			if gap > 0:
				var move: Dictionary = steps[i].duplicate(true)
				move.merge({"type":"move","duration":gap,"stepIndex":i}, true)
				r.timeline.append(move)
			var hold: Dictionary = steps[i].duplicate(true)
			hold.merge({"type":"hold","stepIndex":i}, true)
			r.timeline.append(hold)
		var at: int = int(r.sourceStart)
		for segment in r.timeline:
			segment.sourceTime = at
			at += int(segment.duration)
		return r
	return {}

static func duration(routine: Dictionary) -> int:
	var total: int = 0
	for s in routine.timeline: total += int(s.duration)
	return total

static func time_string(seconds: float) -> String:
	var value: int = maxi(0, int(ceil(seconds)))
	return "%d:%02d" % [value / 60, value % 60]

static func step_name(library: Dictionary, step: Dictionary) -> String:
	var result: String = library.poses[step.poseId].name
	if not step.get("side", "").is_empty(): result += " · " + step.side.capitalize()
	return result

static func generate(library: Dictionary, config: Dictionary) -> Dictionary:
	var minutes: int = clampi(int(config.get("minutes", 15)), 5, 45)
	var warmup: bool = config.get("warmup", false)
	if warmup: minutes = maxi(minutes, 8)
	var focus: Array = config.get("focus", ["full"])
	var gentle: bool = config.get("gentle", true)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(config.get("seed", 13))
	var ranked: Array = []
	for b in library.blocks:
		if gentle and not b.gentle: continue
		var score: float = 0
		for f in focus:
			if f in b.tags: score += 2.0
		if "full" not in focus and score == 0: continue
		var block: Dictionary = b.duplicate(true)
		block.score = score + rng.randf()
		ranked.append(block)
	if ranked.is_empty(): return generate(library, {"minutes":minutes,"focus":["full"],"gentle":gentle,"warmup":warmup})
	ranked.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.score > b.score)
	var available: int = minutes * 60 - (308 if warmup else 0) - 76
	var max_steps: int = int(floor(float(available) / 38.0))
	var min_steps: int = int(ceil(float(available) / 68.0))
	var selected: Array = []
	var count: int = 0
	for guard in 150:
		if count >= min_steps: break
		var b: Dictionary = ranked[guard % ranked.size()].duplicate(true)
		if count + b.poses.size() > max_steps: continue
		b.round = 1 + int(guard / ranked.size())
		selected.append(b)
		count += b.poses.size()
	for raw in ranked:
		var exists: bool = false
		for s in selected:
			if s.id == raw.id and s.round == 1: exists = true
		if exists or count + raw.poses.size() > max_steps: continue
		if float(available) / (count + raw.poses.size()) - 8 < 35: continue
		var b: Dictionary = raw.duplicate(true)
		b.round = 1
		selected.append(b)
		count += b.poses.size()
	selected.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if a.round != b.round: return a.round < b.round
		if a.stage != b.stage: return a.stage < b.stage
		return a.id < b.id)
	var steps: Array = []
	if warmup: steps.append({"poseId":"march","duration":300,"side":""})
	steps.append({"poseId":"breathe","duration":30,"side":""})
	var groups: Array = []
	for b in selected:
		var group: Array = []
		for p in b.poses:
			var step: Dictionary = {"poseId":p[0],"side":p[1] if p.size() > 1 else "","duration":30,"round":b.round}
			steps.append(step)
			group.append(step)
		groups.append(group)
	steps.append({"poseId":"rest","duration":30,"side":""})
	var used: int = 0
	for s in steps: used += int(s.duration) + 8
	var remainder: int = minutes * 60 - used
	for pass_number in 30:
		for group in groups:
			if int(group[0].duration) >= 60 or remainder < group.size(): continue
			for s in group: s.duration += 1
			remainder -= group.size()
	steps[-1].duration += remainder
	var names: Array[String] = []
	for f in library.focuses:
		if f.id in focus: names.append(f.name)
	return {"id":"generated","title":"A little of everything" if "full" in focus else " & ".join(names),"kind":"generated","steps":steps,"timeline":materialize(steps,8),"transition":8,"config":config.duplicate(true),"description":"An original practice, assembled from sourced movement blocks. Equal time on both sides, gradual posture changes, and a little time to settle."}
