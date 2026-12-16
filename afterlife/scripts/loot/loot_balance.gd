extends RefCounted
## Developer-facing balance knobs. Chances are probabilities, thresholds are
## cumulative and ordered legendary <= rare <= magic. No gameplay RNG is used.
## This is not a player setting; tuning it changes future deterministic rolls.
const DEFAULTS := {
 "relic_drop": 0.38,
 "chest_gear_drop": 0.12,
 "normal_thresholds": [0.025, 0.14, 0.46],
 "boss_thresholds": [0.08, 0.45],
 "hunter_weapon_drop": 0.25,
 "hunter_armor_drop": 0.22,
 "brute_armor_drop": 0.30,
}
# Distribution only; probabilities of an item or a specific guaranteed weapon
# do not change. The standard profile preserves all pre-existing thresholds.
static func profile(index: int) -> Dictionary:
 match index:
  0: return {"normal_thresholds":[0.015,0.085,0.32],"boss_thresholds":[0.045,0.30]}
  2: return {"normal_thresholds":[0.05,0.28,0.68],"boss_thresholds":[0.14,0.64]}
  _: return {}
static func probability(value, fallback: float) -> float:
 if not (value is int or value is float) or not is_finite(float(value)): return fallback
 return clampf(float(value),0.0,1.0)
static func chance(config: Dictionary, key: String) -> float:
 return probability(config.get(key,DEFAULTS[key]),float(DEFAULTS[key]))
static func thresholds(config: Dictionary, boss: bool) -> Array:
 var key := "boss_thresholds" if boss else "normal_thresholds"
 var defaults: Array = DEFAULTS[key]
 var raw = config.get(key,defaults)
 if not raw is Array or raw.size() != defaults.size(): return defaults.duplicate()
 var out: Array = []
 var prev := 0.0
 for i in defaults.size():
  var v := probability(raw[i],float(defaults[i]))
  prev = maxf(prev,v)
  out.append(prev)
 return out
static func rarity(value: float, boss: bool, config: Dictionary) -> String:
 var t := thresholds(config,boss)
 if value < t[0]: return "legendary"
 if value < t[1]: return "rare"
 if boss or value < t[2]: return "magic"
 return "common"
