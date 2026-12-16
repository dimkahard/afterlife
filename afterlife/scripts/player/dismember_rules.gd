extends RefCounted
## A narrow first pass: only heavy melee cuts can sever eligible enemies.
## Other damage types must explicitly opt in and never infer cuts from `heavy`.
static func heavy_cut(weapon: String, heavy: bool) -> bool:
 return heavy and weapon in ["broken_blade", "reaper", "grave_sabre"]
