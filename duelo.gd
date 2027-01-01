extends RefCounted

const RADIUS=4.0
const NAMES=["Centinela del Alba","Colmillo de Ónice"]
var w
var c
var dummy
var enemy
var ring
var active=false
var round_id=0
var life=100
var recovery=0.
var state="idle"
var timer=0.
var direction=1.
var count=0
var heavy=false
var aim=Vector3.ZERO
var defending=false
var held=0.
var note=""
var notice=0.
var hurt=0.
var saved=[]
var duration=.6

func setup(world):
 w=world
 c=w.combat
 dummy=c.target
 arena=Habitat.new(w,Vector3.ZERO,"",0,100,0,14,false,false)
 actor=arena
 enemy=arena.enemy
 rivals=[
  Habitat.new(w,POST,"Centinela",1,100,50,14,false,false),
  Habitat.new(w,Vector3(-2.4,0,-38),"Ala de niebla",3,125,75,16,false,true),
  Habitat.new(w,Vector3(-.94,0,-57),"Rey de brasa",7,230,180,22,true,false),
  Habitat.new(w,Vector3(.69,0,32),"Reina astral",5,175,130,18,true,true)
 ]
 ring=MeshInstance3D.new()
 var mesh=ImmediateMesh.new()
 var mat=StandardMaterial3D.new()
 mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 mat.albedo_color=Color("ffe388")
 mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP,mat)
 for i in 161:
  for radius in [RADIUS+.12,RADIUS+.165]:
   var p=Vector3(sin(TAU*i/160.),0,cos(TAU*i/160.))*radius
   p.y=w.sole_surface(p)+.044
   mesh.surface_add_vertex(p)
 mesh.surface_end()
 ring.mesh=mesh
 ring.visible=false
 w.add_child(ring)

const POST=Vector3(1.,0.,-26.)
var field=false
var prizes=[]
var arena
var rivals=[]
var actor
var nearby_enemy

func patrol(dt):
 nearby_enemy=null
 var player=Vector3(w.hero.position.x,0,w.hero.position.z)
 for unit in rivals:
  if active and unit==actor:continue
  var distance=player.distance_to(unit.post)
  if distance>5.2:unit.alert=true
  if unit.rest>0.:
   unit.enemy.visible=false
   if distance>10.:unit.rest=maxf(0.,unit.rest-dt)
   continue
  unit.enemy.visible=distance<w.dist+2.
  if not unit.enemy.visible:continue
  var flat=Vector3(unit.enemy.position.x,0,unit.enemy.position.z)
  unit.angle+=dt*(.86 if unit.wings else .64)
  var goal=unit.post+Vector3(cos(unit.angle),0,2.*sin(unit.angle))
  var p=flat.move_toward(goal,dt*1.8)
  if distance<5.2:
   nearby_enemy=unit.enemy
   if not unit.alert and player.distance_to(p)<.88:p=flat
  var facing=goal-flat
  if facing.length_squared()>.000001:
   unit.enemy.rotation.y=lerp_angle(unit.enemy.rotation.y,atan2(-facing.x,-facing.z),1.-exp(-7.*dt))
  unit.stride+=flat.distance_to(p)*5.8
  p.y=w.sole_surface(p)
  unit.enemy.position=p
  unit.enemy.rotation.x=0.
  unit.pose(0. if p.x==flat.x and p.z==flat.z else .62,0.,"idle",0,false,0.,w.t)
  if not active and unit.alert and distance<4.2 and player.distance_to(flat)<4. and w.route<0 and absf(w.hero.position.y-p.y)<2.2:
   engage(unit)

func engage(unit):
 actor=unit
 enemy=actor.enemy
 saved=[c.hp,c.respawn]
 field=true
 active=true
 if c.stage<0 and c.queued.is_empty():c.cancel()
 c.target=enemy
 c.hp=actor.health
 c.flash=0.
 c.respawn=0.
 c.result_time=0.
 c.locked=true
 count=0
 heavy=false
 hurt=0.
 round_id=1 if actor.wings else 0
 direction=1.
 change("approach",.95)
 message("¡Jefe de zona!" if actor.boss else "¡En guardia!")

func start():
 if active or w.route>=0 or w.lift>0.:return
 actor=arena
 enemy=actor.enemy
 saved=[w.hero.position,w.hero.rotation.y,w.yaw,w.pitch,w.feet_y,c.hp,c.respawn]
 active=true
 enemy.visible=true
 ring.visible=true
 c.target=enemy
 begin_round(0)

func begin_round(index):
 round_id=index
 w.reset_motion()
 w.hero.position=w.floor_at(Vector3(0,0,1.65))
 w.feet_y=w.hero.position.y
 w.hero.rotation.y=0.
 w.yaw=0.
 w.pitch=.2
 enemy.position=w.floor_at(Vector3(0,0,-1.7))
 enemy.rotation.y=PI
 enemy.rotation.x=0.
 enemy.scale=Vector3.ONE*(1. if index==0 else .96)
 actor.trim.albedo_color=Color("b83849" if index==0 else "7356bc")
 c.hp=100
 c.respawn=0.
 c.flash=0.
 c.locked=true
 count=0
 hurt=0.
 notice=0.
 direction=1.
 change("approach",.9)
 actor.pose(0.,0.,state,count,heavy,c.flash,w.t)

func leave():
 if not active:return
 active=false
 if life==0:life=ceili(w.growth.max_life()*.25)
 enemy.visible=false
 ring.visible=false
 c.target=dummy
 if field:
  field=false
  block(false)
  c.cancel()
  c.hp=saved[0]
  c.respawn=saved[1]
  c.flash=0.
  c.result_time=0.
  actor.alert=false
  if state=="won":actor.rest=60. if actor.boss else 30.
  state="idle"
  patrol(0.)
  return
 w.reset_motion()
 w.hero.position=saved[0]
 for index in prizes:w.drop_chest(w.hero.position+Vector3((index*2-1)*.86,0,-1.45).rotated(Vector3.UP,saved[2]),index==1,false)
 prizes.clear()
 w.hero.rotation.y=saved[1]
 w.yaw=saved[2]
 w.pitch=saved[3]
 w.feet_y=saved[4]
 c.hp=saved[5]
 c.respawn=saved[6]
 c.flash=0.
 state="idle"

func change(next,time):
 state=next
 timer=time
 duration=time

func over():
 return state=="won" or state=="lost"

func block(down):
 if not down:
  defending=false
  return
 if w.route>=0 or defending or (active and over()) or w.lift>0. or w.dash_time>0. or c.stage>=0:return
 defending=true
 held=0.
 c.queued.clear()
 c.window=0.

func message(text):
 notice=.66
 note=text

func strike():
 var v=-c.offset()
 if v.length()>1.48 or aim.dot(v.normalized())<.68 or w.lift>.76 or w.dash_time>0.:
  message("Esquivado")
 elif defending and -w.hero.basis.z.dot(-v.normalized())>.35:
  if held<=.22:
   message("¡Parada perfecta!")
   change("stunned",1.3)
   return
  message("Bloqueado")
 else:
  var loss=(actor.power if field else 14)+(10 if heavy else 0)
  loss=mini(loss,life)
  life-=loss
  w.hud.show_incoming(loss,heavy)
  hurt=.28
  message("−%d de vida"%loss)
  if life==0:
   change("lost",2.)
   c.cancel()
   return
 change("recover",.86 if round_id==0 else .56)

func on_hit():
 if not active or over():return
 if c.hp==0:
  change("won",2.)
  if field:w.drop_chest(enemy.position,actor.wings,actor.boss)
  else:prizes.append(round_id)
  w.growth.victory(actor.reward if field else 40 if round_id==0 else 60)
  block(false)
  c.queued.clear()
 elif c.finisher:
  change("stunned",.63)

func limit_position(p):
 var contact=enemy if active else nearby_enemy
 var flat=Vector3(contact.position.x,0,contact.position.z)
 var d=p-flat
 if d.length()<.78:p=flat+.78*(d.normalized() if not d.is_zero_approx() else Vector3.RIGHT)
 return p if field or not active else p.limit_length(RADIUS)

func tick(dt):
 patrol(dt)
 if defending:
  held+=dt
  if w.dash_requested or w.jump_requested or w.route>=0:block(false)
 life=mini(life,w.growth.max_life())
 if active or life>=w.growth.max_life():recovery=0.
 else:
  recovery+=dt
  if recovery>=3.:
   recovery-=3.
   life+=1
 if not active:return
 if field and not over() and Vector3(w.hero.position.x,0,w.hero.position.z).distance_to(actor.post)>4.4:
  leave()
  return
 timer=maxf(0.,timer-dt)
 notice=maxf(0.,notice-dt)
 hurt=maxf(0.,hurt-dt)
 if over():
  if state=="won":enemy.rotation.x=-1.42*smoothstep(0.,.6,2.-timer)
  if timer<=0.:
   if not field and state=="won" and round_id==0:begin_round(1)
   else:leave()
  return
 var delta=-c.offset()
 var d=delta.length()
 var face=delta.normalized()
 var before=enemy.position
 if state=="approach":
  enemy.rotation.y=lerp_angle(enemy.rotation.y,atan2(-face.x,-face.z),1.-exp(-12.*dt))
  var tangent=Vector3(face.z,0,-face.x)*direction
  var speed=2.25 if round_id==0 else 3.15
  if field and actor.boss and c.hp*2<=actor.health:speed*=1.35
  var advance=clampf((d-1.)*4.,-1.,speed)
  var lateral=(.63 if round_id==0 else 1.18)*smoothstep(.0,.45,timer)
  if round_id==1 and timer>.20 and count>0 and d<1.6:advance=-1.85
  var p=enemy.position+(face*advance+tangent*lateral)*dt
  var center=actor.post if field else Vector3.ZERO
  var flat=center+(Vector3(p.x,0,p.z)-center).limit_length(RADIUS-.08)
  if flat.distance_to(Vector3(w.hero.position.x,0,w.hero.position.z))>=.78:
   enemy.position=w.floor_at(flat)
   enemy.position.y=w.sole_surface(flat)
  if timer<=0. and d<1.23:
   aim=face
   enemy.rotation.y=atan2(-face.x,-face.z)
   count+=1
   heavy=count%(2 if field and actor.boss else 3)==0
   direction*=-1.
   change("windup",(.72 if round_id==0 else .49)+(.18 if heavy else 0.))
 elif state=="windup" and timer<=0.:strike()
 elif timer<=0.:change("approach",.57 if round_id==0 else .36)
 var distance=enemy.position.distance_to(before)
 actor.stride+=distance*5.8
 actor.pose(minf(1.,distance/maxf(.001,dt)*.5),1.-timer/maxf(.001,duration),state,count,heavy,c.flash,w.t)

class Habitat:
 var post
 var title
 var level
 var health
 var reward
 var power
 var boss
 var wings
 var rest=0.
 var alert=true
 var angle=0.
 var stride=0.
 var enemy
 var body
 var arms=[]
 var legs=[]
 var visor
 var trim

 func _init(w,center,name,rank,hp,xp,hit,chief,flying):
  post=center
  title=name
  level=rank
  health=hp
  reward=xp
  power=hit
  boss=chief
  wings=flying
  if wings:build_wings(w)
  else:build_guard(w)
  enemy.position=post+Vector3.RIGHT
  if boss:enemy.scale=Vector3.ONE*1.22
  if not wings:trim.albedo_color=Color("df5938" if boss else "279c99")

 func build_wings(w):
  enemy=w.joint(w,Vector3.ZERO)
  enemy.visible=false
  body=w.joint(enemy,Vector3.UP)
  var glow="ffc453" if boss else "82fffb"
  w.part(body,2,Vector3.ZERO,Vector3(.68,.83,.62),"382557")
  visor=w.part(body,0,Vector3(0,0,-.31),Vector3(.24,.24,.055),glow,Vector3(0,0,PI/4))
  visor.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  for s in [-1,1]:
   var wing=w.joint(body,Vector3(.24*s,.05,0))
   arms.append([wing,s])
   for j in 3:
    w.part(wing,3,Vector3(s*(.29-.05*j),.28-.22*j,.08*j),Vector3(.26,.97-.13*j,.15),glow if j==0 else "9754ea",Vector3(0,0,-s*(.78+.48*j)))
   w.part(body,3,Vector3(.17*s,.39,0),Vector3(.12,.38,.14),glow,Vector3(0,0,-s*.43))
  if boss:
   for j in 8:
    var a=j*TAU/8.
    w.part(body,0,Vector3(.52*sin(a),.52*cos(a),.23),Vector3(.14,.14,.12),glow,Vector3(0,0,a+PI/4))

 func build_guard(w):
  enemy=w.joint(w,Vector3.ZERO)
  enemy.visible=false
  body=w.joint(enemy,Vector3(0,.82,0))
  var steel="64243c" if boss else "373155"
  var edge="efac52"
  w.tapered(body,Vector3(0,.22,0),Vector3(.58,.54,.43),steel,.56,.37)
  w.part(body,1,Vector3(0,.01,0),Vector3(.51,.095,.42),edge)
  trim=w.part(body,1,Vector3(0,.48,0),Vector3(.62,.15,.49),"ad3040").material_override
  w.part(body,2,Vector3(0,.72,0),Vector3(.53,.57,.53),"282341")
  w.part(body,0,Vector3(0,.72,-.207),Vector3(.4,.25,.088),steel)
  visor=w.part(body,0,Vector3(0,.74,-.259),Vector3(.33,.054,.03),"ffbd55")
  visor.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  w.part(body,0,Vector3(0,.26,-.226),Vector3(.15,.15,.044),edge,Vector3(0,0,PI/4))
  if boss:
   for j in 5:
    w.part(body,3,Vector3((j-2)*.116,1.04,-.09),Vector3(.145,.53-.09*abs(j-2),.15),edge,Vector3(0,0,(2-j)*.16))
  for s in [-1,1]:
   w.part(body,3,Vector3(s*.23,.99,0),Vector3(.13,.41,.13),edge,Vector3(.32,0,-s*.55))
   var leg=w.joint(enemy,Vector3(.15*s,.82,0))
   var knee=w.joint(leg,Vector3(0,-.37,0))
   legs.append([leg,knee,s])
   w.part(leg,1,Vector3(0,-.18,0),Vector3(.24,.42,.25),"292443")
   w.tapered(knee,Vector3(0,-.16,0),Vector3(.24,.41,.27),steel,.56,.39)
   w.part(knee,0,Vector3(0,-.37,-.05),Vector3(.24,.16,.35),"241e33")
   var shoulder=w.joint(body,Vector3(.36*s,.4,0))
   var elbow=w.joint(shoulder,Vector3(0,-.34,0))
   arms.append([shoulder,elbow,s])
   w.part(shoulder,2,Vector3.ZERO,Vector3(.37,.32,.38),steel)
   w.part(shoulder,1,Vector3(0,-.125,0),Vector3(.29,.06,.32),edge)
   w.part(shoulder,1,Vector3(0,-.23,0),Vector3(.19,.28,.21),"242038")
   w.tapered(elbow,Vector3(0,-.16,0),Vector3(.27,.34,.27),steel,.45,.58)
   w.part(elbow,1,Vector3(0,-.30,0),Vector3(.30,.055,.30),edge)
   w.part(elbow,2,Vector3(0,-.39,0),Vector3(.29,.3,.3),"994155").material_override=trim

 func pose(motion,phase,state,count,heavy,flash,time):
  var wind=smoothstep(.0,.7,phase) if state=="windup" else 0.
  var punch=smoothstep(.76,1.,phase) if state=="windup" else 1.-smoothstep(.06,.48,phase) if state=="recover" else 0.
  if wings:
   body.position=Vector3(0,1.18+.09*sin(time*4.),.2*wind-.55*punch)
   body.rotation.x=.45*wind-.4*punch
   visor.material_override.albedo_color=Color("ff341e") if wind>0 else Color("ffc453" if boss else "82fffb")
   for arm in arms:
    arm[0].rotation.y=arm[1]*(.53*sin(time*12.)+punch)
    arm[0].rotation.z=arm[1]*(.22*sin(time*8.)-.6*wind)
   return
  var stunned=state=="stunned"
  var side=1 if count%2 else -1
  body.position.y=.82+.025*motion*absf(sin(stride))-.08*wind
  body.rotation=Vector3(.26*wind-.39*punch-.16*motion+(.42 if stunned else 0.)+.19*sin(PI*flash*4.),side*(.74*punch-.46*wind),0)
  visor.material_override.albedo_color=Color("ff3019") if wind>0 else Color("ffed87")
  for leg in legs:
   var swing=motion*leg[2]*sin(stride)
   leg[0].rotation.x=.6*swing
   leg[1].rotation.x=-.46*maxf(0.,swing)
  for arm in arms:
   var use=1. if heavy or side==arm[2] else 0.
   arm[0].rotation=Vector3(.35+use*(1.37*punch-.84*wind)-.24*motion*arm[2]*sin(stride),0.,arm[2]*(.19+.45*wind))
   arm[1].rotation.x=.42 if stunned else 1.96-use*(1.74*punch+.62*wind)
