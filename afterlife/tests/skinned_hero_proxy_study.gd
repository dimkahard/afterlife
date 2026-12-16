extends Node3D
## Isolated candidate adapter, not wired into gameplay and not an original
## final hero. Uses System G6 CC0 art/animations, see source manifest.
## It follows the authoritative player; it never changes damage or input.
const MODEL = preload("res://assets/models/cc0_modular_hero_study.glb")
var rigged: Node3D
var skeleton: Skeleton3D
var animator: AnimationPlayer
var hand_attachment: BoneAttachment3D
var sword: Node3D
var animation_state := ""
var elapsed := 0.0
var _last := ""
var _weapon_basis := Basis.IDENTITY
var _socket := -1

func _ready() -> void:
 rigged = MODEL.instantiate()
 add_child(rigged)
 skeleton = rigged.find_child("Skeleton3D",true,false)
 animator = rigged.find_child("AnimationPlayer",true,false)
 _socket = skeleton.find_bone("wep_pos_R")
 hand_attachment = BoneAttachment3D.new()
 hand_attachment.bone_name = "wep_pos_R"
 skeleton.add_child(hand_attachment)
 sword = preload("res://scripts/experimental/rare_weapon_25d.gd").build("grave_sabre")
 hand_attachment.add_child(sword)
 animator.play("human_male_idle_combat_main_hand_melee")
 animator.seek(.22,true)
 _weapon_basis = skeleton.get_bone_global_pose(_socket).basis.inverse()
 sword.basis = _weapon_basis

func sync(source, pos: Vector3, dt: float) -> void:
 if not is_instance_valid(source): return
 position = pos
 var facing: Vector2 = source.dodge_dir if source.dodging and source.dodge_dir.length_squared() > .001 else Vector2.from_angle(source.parry_angle if source.state == source.S.PARRY else source.aim_angle)
 rotation.y = atan2(facing.x,facing.y)
 var clip := "human_male_idle_combat_main_hand_melee"
 var next := "idle"
 if source.dead:
  next = "death"
  clip = "human_male_death"
 elif source.dodging: next = "unsupported_dodge"
 elif source.state == source.S.PARRY: next = "unsupported_parry"
 elif source.attacking:
  clip = "human_male_cast_main_hand_melee"
  next = "attack_" + source.attack_phase
 elif source.state == source.S.CAST: next = "unsupported_cast"
 elif source.velocity.length() > 8.0:
  clip = "human_male_run"
  next = "run"
 if next != _last: elapsed = 0.0
 else: elapsed += maxf(0.0,dt)
 _last = next
 animation_state = next
 if animator.assigned_animation != clip: animator.play(clip)
 var length: float = animator.get_animation(clip).length
 var at := fposmod(elapsed,length) if length > 0.0 else 0.0
 if source.dead: at = minf(elapsed,length)
 if source.attacking and not source.dead:
  var weapon: Dictionary = source._wpn()
  var duration := 0.001
  if source.attack_phase == "windup": duration = (float(weapon.windup) + (0.22 if source.heavy_pending else 0.0))/maxf(float(source.stats.get("atk_speed_mult",1.0)),.001)
  elif source.attack_phase == "active": duration = float(weapon.active)
  elif source.attack_phase == "recover": duration = float(weapon.recover)
  var t: float = 1.0-clampf(source.attack_timer/maxf(duration,.001),0.0,1.0)
  var progress := 0.0
  if source.attack_phase == "windup": progress = .40*t
  elif source.attack_phase == "active": progress = .40+.25*t
  elif source.attack_phase == "recover": progress = .65+.35*t
  at = clampf(progress,0.0,1.0)*length
 animator.seek(at,true)
 animator.pause()
 # The original source animation does not necessarily lead toward the actual
 # hit. Blend its sword axis toward the real aim at the instant _do_hit runs.
 # This changes only the held prop, never the simulation or the hand skeleton.
 var weight := 0.0
 if source.attacking and not source.dead:
  var weapon: Dictionary = source._wpn()
  var d := 0.001
  if source.attack_phase == "windup":
   d = (float(weapon.windup)+(0.22 if source.heavy_pending else 0.0))/maxf(float(source.stats.get("atk_speed_mult",1.0)),.001)
  elif source.attack_phase == "active": d = float(weapon.active)
  var progress: float = 1.0-clampf(source.attack_timer/maxf(d,.001),0.0,1.0)
  if source.attack_phase == "windup": weight = smoothstep(.55,1.0,progress)
  elif source.attack_phase == "active": weight = 1.0-smoothstep(0.0,.45,progress)
 var socket_transform: Transform3D = skeleton.global_transform * skeleton.get_bone_global_pose(_socket)
 var original: Basis = (socket_transform.basis * _weapon_basis).orthonormalized()
 var result := original
 if weight > 0.0:
  var aim := Vector2.from_angle(source.aim_angle)
  var target := global_position + Vector3(aim.x,0,aim.y)*(45.0/64.0)
  var to_target := target-socket_transform.origin
  to_target.y = 0.0
  if to_target.length_squared() > .0001:
   var correction := Quaternion(original.y.normalized(),to_target.normalized())
   result = original.slerp(Basis(correction)*original,weight).orthonormalized()
 sword.basis = socket_transform.basis.inverse()*result
 # This study supports one single-handed sword only. Never show the wrong
 # weapon for other gameplay loadouts or pretend unsupported motions are done.
 sword.visible = source.weapon_id == "grave_sabre" and not source.dead
