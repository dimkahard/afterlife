extends RefCounted
## Visual curves only. Hit is resolved by the real simulation at active t=0.
## Windup reaches the contact pose at t=1; active begins at that same pose.
static func _mix(a: Dictionary, b: Dictionary, t: float) -> Dictionary:
 var result := {}
 var s := smoothstep(0.0,1.0,clampf(t,0.0,1.0))
 for k in a: result[k] = lerpf(float(a[k]),float(b[k]),s)
 return result

static func sample(weapon: String, phase: String, progress: float, combo: int, heavy: bool) -> Dictionary:
 var rest := {"right":-0.22,"left":0.0,"lean":0.0,"twist":0.0,"right_z":-0.10,"left_z":0.10}
 var prepare := rest.duplicate()
 var contact := rest.duplicate()
 var follow := rest.duplicate()
 var strength := 1.18 if heavy else 1.0
 match weapon:
  "grave_sabre":
   var side := -1.0 if combo % 2 == 1 and not heavy else 1.0
   prepare.merge({"right":-1.48*strength,"left":-0.32,"lean":-0.18,"twist":-0.38*side,"right_z":-0.25*side,"left_z":0.12},true)
   contact.merge({"right":0.82,"left":0.22,"lean":0.24,"twist":0.32*side,"right_z":0.16*side},true)
   follow.merge({"right":1.10,"left":0.32,"lean":0.14,"twist":0.42*side,"right_z":0.22*side},true)
  "hunter_fang":
   # A short, aggressive driving cut rather than a longsword sweep.
   prepare.merge({"right":-0.98*strength,"left":-0.22,"lean":-0.22,"twist":-0.17,"right_z":-0.14,"left_z":0.16},true)
   contact.merge({"right":0.43,"left":0.36,"lean":0.30,"twist":0.12,"right_z":0.04,"left_z":-0.15},true)
   follow.merge({"right":0.66,"left":0.43,"lean":0.18,"twist":0.19,"right_z":0.08,"left_z":-0.18},true)
  "scythe":
   prepare.merge({"right":-1.50*strength,"left":-0.55,"lean":-0.20,"twist":-0.42,"right_z":-0.30,"left_z":0.22},true)
   contact.merge({"right":0.72,"left":0.35,"lean":0.22,"twist":0.34,"right_z":0.18,"left_z":-0.12},true)
   follow.merge({"right":1.05,"left":0.48,"lean":0.15,"twist":0.48,"right_z":0.26,"left_z":-0.16},true)
  "daggers":
   if combo % 2 == 0 or heavy:
    prepare.merge({"right":-1.25*strength,"left":0.25,"lean":-0.12,"twist":-0.27,"right_z":-0.22},true)
    contact.merge({"right":0.82,"left":-0.22,"lean":0.20,"twist":0.28,"right_z":0.10},true)
    follow.merge({"right":1.03,"left":-0.34,"lean":0.10,"twist":0.33,"right_z":0.16},true)
   else:
    prepare.merge({"right":0.12,"left":-1.25*strength,"lean":-0.12,"twist":0.27,"left_z":0.22},true)
    contact.merge({"right":-0.30,"left":0.82,"lean":0.20,"twist":-0.28,"left_z":-0.10},true)
    follow.merge({"right":-0.40,"left":1.03,"lean":0.10,"twist":-0.33,"left_z":-0.16},true)
  "staff":
   prepare.merge({"right":-0.82*strength,"left":-0.38,"lean":-0.12,"twist":-0.12,"right_z":-0.18},true)
   contact.merge({"right":0.05,"left":-0.92,"lean":0.12,"twist":0.12,"left_z":0.18},true)
   follow.merge({"right":0.22,"left":-0.65,"lean":0.06,"twist":0.16,"left_z":0.16},true)
  _:
   var direction := -1.0 if combo % 2 == 1 and not heavy else 1.0
   prepare.merge({"right":-1.25*strength,"left":-0.20,"lean":-0.16,"twist":-0.27*direction,"right_z":-0.20*direction},true)
   contact.merge({"right":0.72,"left":0.20,"lean":0.20,"twist":0.25*direction,"right_z":0.13*direction},true)
   follow.merge({"right":1.00,"left":0.28,"lean":0.12,"twist":0.34*direction,"right_z":0.20*direction},true)
 var t := clampf(progress,0.0,1.0)
 match phase:
  "windup":
   if t < 0.48: return _mix(rest,prepare,t/0.48)
   return _mix(prepare,contact,(t-0.48)/0.52)
  "active": return _mix(contact,follow,t)
  "recover": return _mix(follow,rest,t)
 return rest
