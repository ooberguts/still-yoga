class_name StillClock
extends RefCounted
var timeline: Array
var index: int = 0
var elapsed: float = 0.0
var running: bool = false
var complete: bool = false
var interrupted: bool = false
var active_seconds: float = 0.0
var last_tick: int = 0

func _init(segments: Array) -> void:
	timeline = segments

func segment() -> Dictionary:
	return timeline[index]

func remaining() -> float:
	return maxf(0.0, float(segment().duration) - elapsed)

func total_remaining() -> float:
	var seconds: float = remaining()
	for i in range(index+1,timeline.size()): seconds += float(timeline[i].duration)
	return seconds

func start(now: int) -> void:
	if complete: return
	last_tick = now
	running = true
	interrupted = false

func pause(now: int) -> void:
	if running: tick(now)
	running = false

func tick(now: int) -> String:
	if not running or complete: return ""
	var delta: float = maxf(0.0, (now-last_tick)/1000.0)
	last_tick = now
	if delta > 5.0:
		running = false
		interrupted = true
		return "interrupted"
	elapsed += delta
	active_seconds += delta
	var changed: bool = false
	while elapsed >= float(segment().duration):
		elapsed -= float(segment().duration)
		if index == timeline.size()-1:
			elapsed = float(segment().duration)
			complete = true
			running = false
			return "complete"
		index += 1
		changed = true
	return "changed" if changed else ""

func seek_step(step: int, now: int) -> void:
	for i in timeline.size():
		if int(timeline[i].stepIndex) != step: continue
		index = i
		elapsed = 0.0
		complete = false
		last_tick = now
		return

func next(now: int) -> void:
	var target: int = int(segment().stepIndex)+1
	if target > int(timeline[-1].stepIndex):
		index = timeline.size()-1
		elapsed = float(segment().duration)
		complete = true
		running = false
	else: seek_step(target, now)

func previous(now: int) -> void:
	seek_step(maxi(0,int(segment().stepIndex)-1),now)
