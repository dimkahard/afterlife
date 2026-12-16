extends SceneTree
const Flow = preload("res://scripts/game/finale_flow.gd")
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 var d: Dictionary = save._default_data()
 assert(not Flow.prepare(d) and not Flow.choose(d,"release") and not Flow.dismiss(d))
 d.run = {"version":1,"room_index":10,"cleared":true,"pending_rewards":[]}
 assert(not Flow.prepare(d))
 d.run.room_index = 11
 d.run.cleared = false
 assert(not Flow.prepare(d))
 d.run.cleared = true
 d.run.pending_rewards = ["sharp_edge"]
 assert(not Flow.prepare(d))
 d.run.pending_rewards = []
 var before: Dictionary = d.duplicate(true)
 assert(Flow.prepare(d) and Flow.prepare(d))
 assert(d.run == before.run and not Flow.dismiss(d))
 assert(not Flow.choose(d,"origins"))
 assert(Flow.choose(d,"release") and d.run == null and d.meta.stats.wins == 1)
 assert(d.meta.endings == ["release"] and d.finale.phase == "epilogue")
 assert(Flow.choose(d,"release") and not Flow.choose(d,"throne") and d.meta.stats.wins == 1)
 assert(not Flow.prepare(d))
 assert(Flow.dismiss(d) and not Flow.dismiss(d) and not d.has("finale"))
 # Replay of a new eligible run with an already-unlocked ending still counts
 # a new victory without duplicating the ending in the collection.
 d.run = before.run.duplicate(true)
 assert(Flow.prepare(d) and Flow.choose(d,"release"))
 assert(d.meta.stats.wins == 2 and d.meta.endings == ["release"])
 print("PASS finale transitions: eligibility, reward gate, repeat-safe choice, both checkpoints and single victory")
 quit()
