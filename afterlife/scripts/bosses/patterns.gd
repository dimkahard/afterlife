extends RefCounted
## Deterministic boss intent. Only selects advertised moves; execution lives in Fighter.
static func select(kind: String, phase: int, turn: int, distance: float, echoes: int, counter_ready: bool) -> String:
	match kind:
		"executioner":
			if phase >= 2 and echoes > 0 and turn % 3 == 0: return "sentence"
			if phase >= 2 and distance > 145.0 and distance < 430.0 and turn % 2 == 0: return "charge"
			if (phase >= 3 and turn % 2 == 1) or (phase == 1 and turn % 3 == 0): return "impact"
		"hollow_knight":
			if phase >= 3 and counter_ready and distance < 135.0: return "counter"
			if distance > 145.0 and distance < 370.0 and turn % 2 == 0: return "charge"
			if phase >= 2 and turn % 3 == 0: return "volley"
		"abyssal_beast":
			if phase >= 2 and echoes > 0 and turn % 3 == 1: return "rift"
			if distance > 145.0 and distance < 400.0 and turn % 2 == 0: return "leap"
			if phase >= 2 and (turn % 2 == 0 or echoes >= 3): return "impact"
			if phase >= 3 and turn % 3 == 0: return "volley"
		"hollow_king":
			# The final phase gains its own deliberate three-beat pattern.
			if phase >= 4 and turn % 4 == 0: return "requiem"
			if phase >= 2 and turn % 3 == 1: return "crown"
			if phase >= 3 and turn % 3 == 0: return "impact"
			if turn % 2 == 0: return "volley"
	return "melee"

static func initiation_range(pattern: String, melee_reach: float) -> float:
	match pattern:
		"charge", "leap": return 430.0
		"volley": return 390.0
		"impact", "sentence", "rift", "crown", "requiem": return 380.0
		# Counter uses the same melee hit geometry, so it must not start
		# outside that reach and whiff at a stationary nearby target.
		"counter": return melee_reach
		_: return melee_reach
