"""Inspect experimental editable skin weights with Blender 5.1 / bpy."""
import bpy, math
from pathlib import Path
p=Path(__file__).resolve().parents[1]/'tools/humanoid_tailored_study.blend.source'
bpy.ops.wm.open_mainfile(filepath=str(p))
arm=bpy.data.objects['AshenRig']
assert len(arm.data.bones)==15
for obj in bpy.data.objects:
 if obj.type!='MESH': continue
 mods=[m for m in obj.modifiers if m.type=='ARMATURE' and m.object==arm]
 assert mods, obj.name
 groups={g.index:g.name for g in obj.vertex_groups}
 for vertex in obj.data.vertices:
  total=sum(x.weight for x in vertex.groups if groups[x.group] in arm.data.bones)
  assert math.isfinite(total) and abs(total-1)<1e-5,(obj.name,vertex.index,total)
 print(obj.name, len(obj.data.vertices),'weighted')
print('PASS all experimental mesh vertices have normalized rig weights')
