extends RefCounted
var hidden=[]
var default_gear=[]
var neck
var boot_laces=[]
var tails=[]
var rounded=[]
var neck_original
var swing=0.
var rate=0.
var last_time=0.

func prepare(g,on):
 var w=g.w
 if hidden.is_empty():
  for obj in g.chest.get_children():
   if obj is MeshInstance3D and absf(obj.position.y-1.377)<.001:neck=obj
  for l in w.limbs:
   for bone in [l[0],l[1],l[5]]:
    for obj in bone.get_children():
     if obj is MeshInstance3D and not obj in w.starter[0] and not obj in w.starter[1]:hidden.append(obj)
  for n in g.face.get_children():
   if n is MeshInstance3D and is_equal_approx(absf(n.position.x),.222):hidden.append(n)
   if n is MeshInstance3D and n.material_override is ShaderMaterial:hidden.append(n)
  default_gear=w.starter.duplicate(true)
 w.starter=default_gear.duplicate(true)
 for slot in 2:
  for n in w.starter[slot]:n.visible=not on and w.fitted[slot]<0
 for n in hidden:n.visible=not on
 neck.visible=not on
 neck.scale=Vector3(.121,.148,.135) if on else Vector3(.187,.147,.178)
 boot_laces.clear()
 tails.clear()
 drivers.clear()
 skeleton=null
 swing=0.
 rate=0.
 w.leg_segment=.407 if on else .37
 g.chest.position.y=-.775 if on else -.82
 for l in w.limbs:
  l[1].position.y=-w.leg_segment
  l[4].position.y=-w.leg_segment
  l[0].position.y=.08+2.*w.leg_segment
 var rig=w.portrait_rig
 if rounded.is_empty():
  neck_original=neck.mesh
  for part in g.face.get_children():
   if part is MeshInstance3D and is_equal_approx(absf(part.position.x),.208):rounded.append([part,part.mesh])
  for eye in rig.eyes:
   for part in eye.get_children():rounded.append([part,part.mesh])
  for part in rig.mouth+rig.brows:rounded.append([part,part.mesh])
 neck.mesh=neck_original.duplicate() if on else neck_original
 if on:neck.mesh.radial_segments=32
 var oval=SphereMesh.new()
 oval.radius=.5
 oval.height=1.
 oval.radial_segments=24
 oval.rings=12
 for pair in rounded:pair[0].mesh=oval if on else pair[1]
 for b in rig.brows:
  b.scale=Vector3(.104,.014,.013) if on else Vector3(.136,.022,.021)
  b.position.z=-.177 if on else -.206
 w.portrait_rig.soft=on
 w.portrait_rig.nose.visible=not on
 for eye in w.portrait_rig.eyes:
  eye.position.z=-.17 if on else -.204
  eye.position.y=1.603 if on else 1.548
 for pair in rounded:
  if pair[0].get_parent()==g.face and absf(pair[0].position.x)>.19:pair[0].visible=not on
 for lip in rig.mouth:
  lip.position.z=-.18 if on else -.211
  lip.position.y=1.485 if on else 1.457
 for l in w.limbs:l[2].position.x=l[3]*(.182 if on else .275)
 for eye in w.portrait_rig.eyes:eye.scale.x=.76 if on else 1.
 if on:w.head.scale=Vector3(.513,.529,.534)

const MODEL=preload("res://hugo.scn")
var skeleton:Skeleton3D
var drivers=[]
var poses=[]

func build(g):
 var w=g.w
 var source=[MODEL,MODEL,preload("res://Saray.scn"),preload("res://Mia.scn"),preload("res://Juanfran.scn"),preload("res://Uxia.scn")][g.index]
 skeleton=source.instantiate()
 g.node(w.hero).add_child(skeleton)
 if g.index==1:
  g.curls=g.node(g.face)
  var locks=skeleton.get_node("Hair")
  locks.material_override=locks.mesh.surface_get_material(0)
  locks.reparent(g.curls,false)
 w.starter=[[],[]]
 for i in 2:
  var hem=g.node(g.chest)
  hem.position.y=.956
  tails.append(hem)
  for key in ["Hand","Cuff","Thumb","Lace","Foot","Sole"]:
   var piece=skeleton.get_node(key+("L" if i==0 else "R"))
   var slot=0 if key in ["Hand","Cuff","Thumb"] else 1
   var joint=5 if slot==0 else 1 if key=="Lace" else 4
   piece.reparent(g.node(w.limbs[i][joint]),false)
   piece.visible=w.fitted[slot]<0
   w.starter[slot].append(piece)
   if key=="Lace":boot_laces.append(piece)
 g.fall=g.node(g.chest)
 g.fall.position.y=.98
 drivers=[w.torso,w.head,tails[0],tails[1],w.joint(g.fall,Vector3.ZERO)]
 for limb in w.limbs:drivers.append_array([limb[0],limb[1],limb[2],limb[5]])
 poses.resize(drivers.size())
 sync(w)

# Read the final IK and combat transforms after all gameplay corrections.
func sync(w):
 var inv=w.hero.global_transform.affine_inverse()
 for i in drivers.size():
  var pose=(inv*drivers[i].global_transform).orthonormalized()
  poses[i]=pose
  var parent=skeleton.get_bone_parent(i)
  if parent>=0:pose=poses[parent].inverse()*pose
  skeleton.set_bone_pose(i,pose)

func move(g,t,speed):
 var dt=clampf(t-last_time,0.,.05)
 last_time=t
 var target=clampf(speed*.29-g.w.acceleration.z*.003,-.12,.41)
 rate+=dt*(target-swing)*74.
 rate*=exp(-10.*dt)
 swing+=rate*dt
 for i in tails.size():
  var stride=g.w.limbs[i][0].rotation.x-g.w.torso.rotation.x
  tails[i].rotation.x=-swing*.21+clampf(stride*.76,-.88,.84)
  var flare=clampf(absf(stride)*.8,0.,1.)
  tails[i].position=Vector3((2*i-1)*.012*flare,.956,.027*flare+.009*speed)
  tails[i].rotation.z=(2*i-1)*(.012+.044*speed)+.012*sin(t*3.+i)
 g.fall.rotation.x=clampf(g.w.limbs[0][0].rotation.x*.38,0.,.49)-swing*.19
 g.fall.rotation.z=.035*sin(t*2.3)-.19*swing
 g.curls.position.y=.003*sin(t*2.6)+.012*speed*sin(t*15.)
 g.curls.rotation.x=clampf(g.w.hair_bend.x*.024,-.008,.008)
 for lace in boot_laces:lace.visible=g.w.fitted[1]<0
