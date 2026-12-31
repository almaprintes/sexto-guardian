extends Node3D

# Practice opponent. Strike times are independent of frame rate and of the HUD.
const LENGTHS=[.34,.38,.54]
const POWER=[12,16,32]
const KICK_LENGTHS=[.45,.49,.78]
const KICK_POWER=[14,18,36]
const RANGE=1.27
var w
var target:Node3D
var pivot:Node3D
var pad:MeshInstance3D
var locked=false
var queued:Array[bool]=[]
var kicking=false
var finisher=false
var impact_point=Vector3.ZERO
var knock_axis=Vector3.RIGHT
var stage=-1
var elapsed=0.
var window=0.
var combo=0
var damage=0
var last_hit=0
var result_time=0.
var flash=0.
var connected=false
var guard=0.
var hp=100
var respawn=0.

func setup(world):
 w=world
 target=w.joint(self,w.floor_at(Vector3(3.55,0,-6.5)))
 w.blocks.append([target.position,.43])
 w.part(target,1,Vector3(0,.06,0),Vector3(1.05,.24,1.05),"433350")
 w.part(target,1,Vector3(0,.19,0),Vector3(.88,.06,.88),"ffc55b")
 pivot=w.joint(target,Vector3(0,.21,0))
 w.part(pivot,1,Vector3(0,.68,0),Vector3(.23,1.35,.23),"885031")
 w.part(pivot,0,Vector3(0,1.04,0),Vector3(1.32,.16,.17),"b97546")
 for side in [-1,1]:
  w.part(pivot,0,Vector3(side*.58,1.04,0),Vector3(.15,.24,.25),"5e3640")
 pad=w.part(pivot,1,Vector3(0,.85,0),Vector3(.79,.72,.79),"bb4535")
 for y in [.55,1.14]:
  w.part(pivot,1,Vector3(0,y,0),Vector3(.82,.085,.82),"ffd379")
 for i in 8:
  var angle=i*PI/4.
  w.part(pivot,0,Vector3(sin(angle)*.37,.85,cos(angle)*.37),Vector3(.18,.18,.035),"fff3ab",Vector3(0,angle,PI/4))
 w.part(pivot,2,Vector3(0,1.49,0),Vector3(.52,.51,.52),"f2be71")
 w.part(pivot,1,Vector3(0,1.5,0),Vector3(.54,.13,.54),"383056")
 w.part(pivot,3,Vector3(0,1.77,0),Vector3(.91,.32,.91),"cd843f")

func offset():
 var v=target.position-w.hero.position
 return Vector3(v.x,0,v.z)

func nearby():
 return w.route<0 and offset().length_squared()<36. and absf(w.hero.position.y-target.position.y)<2.5

func toggle_lock():
 locked=not locked and nearby()

func attack(kick=false):
 if nearby() and w.lift==0. and w.dash_time<=0. and respawn<=0. and (stage<2 or elapsed>(.65 if kicking else .42)):
  if queued.size()<maxi(1,2-stage):queued.append(kick)

func cancel():
 queued.clear()
 stage=-1
 window=0.
 guard=0.
 combo=0
 damage=0
 locked=false

func prepare(dt):
 result_time=maxf(0.,result_time-dt)
 flash=maxf(0.,flash-dt)
 if respawn>0.:
  respawn=maxf(0.,respawn-dt)
  if respawn==0.:
   hp=100
   combo=0
   damage=0
 var recoil=(.64 if finisher else .21)*sin(PI*pow(1.-flash/.25,.62))
 pivot.basis=Basis(knock_axis,recoil+.72*sin(PI*respawn/1.5))
 pad.material_override.albedo_color=Color("bb4535").lerp(Color("fff3a7"),flash*4.)
 if not nearby():
  cancel()
  return
 if w.jump_requested or w.vertical>0. or w.dash_time>0. or w.lift>0.:
  queued.clear()
  stage=-1
  guard=0.
  window=0.
 if locked and w.orbit<0:
  var v=offset()
  w.yaw=lerp_angle(w.yaw,atan2(-v.x,-v.z),1.-exp(-9.*dt))
  w.pitch=lerpf(w.pitch,.15,1.-exp(-6.*dt))
 if stage<0:
  window=maxf(0.,window-dt)
  if not queued.is_empty() and respawn==0.:
   var next=queued.pop_front()
   if window==0. or kicking!=next:
    window=0.
    combo=0
    damage=0
   stage=combo if window>0. and combo<3 else 0
   kicking=next
   elapsed=0.
   connected=false
  elif window==0. and result_time==0. and respawn==0.:
   combo=0
   damage=0
 guard=move_toward(guard,1. if stage>=0 or window>0. else 0.,dt*10.)

func impact():
 var v=offset()
 if v.length()>RANGE or -w.hero.basis.z.dot(v.normalized())<=.75 or absf(w.hero.position.y-target.position.y)>=.58:
  combo=0
  damage=0
  return
 finisher=stage==2
 knock_axis=Vector3.UP.cross(v.normalized())
 impact_point=target.position+Vector3.UP*(.99 if kicking else 1.21)-v.normalized()*.4
 last_hit=KICK_POWER[stage] if kicking else POWER[stage]
 hp=maxi(0,hp-last_hit)
 damage+=last_hit
 combo+=1
 flash=.25
 result_time=.88
 if hp==0:
  respawn=1.5
  queued.clear()

func animate(dt):
 if guard<=0.:return
 var heavy=stage==2
 var side=-1. if stage==0 else 1.
 var phase=0.
 var strike=0.
 var windup=0.
 if stage>=0:
  elapsed+=dt
  phase=clampf(elapsed/(KICK_LENGTHS[stage] if kicking else LENGTHS[stage]),0.,1.)
  var hit=.57 if kicking and heavy else .47 if kicking else .43
  strike=smoothstep(hit-(.14 if heavy else .23),hit,phase)*(1.-smoothstep(hit+.09,.91,phase))
  windup=sin(PI*smoothstep(0.,hit,phase))
  if not connected and phase>=hit:
   connected=true
   impact()
 if kicking and stage>=0:
  kick_pose(phase,strike,heavy)
 else:
  var load=windup*(1.55 if heavy else 1.)
  w.torso.rotation.y+=side*(strike*(.96 if heavy else .53)-.41*load)
  w.torso.rotation.x+=.16*load-(.29 if heavy else .19)*strike
  w.head.rotation.y=-w.torso.rotation.y*.75
  for l in w.limbs:
   var active=l[3]==side
   var reach=strike if active else 0.
   var bend=load if active else 0.
   l[2].rotation.x=lerpf(l[2].rotation.x,.44+reach*(1.43 if heavy else 1.03)-.58*bend,guard)
   l[5].rotation.x=lerpf(l[5].rotation.x,2.13-1.98*reach-.61*bend,guard)
 if phase>=1.:
  window=.52 if stage<2 and combo>0 and respawn==0. else 0.
  stage=-1

func kick_pose(phase,strike,heavy):
 # Pivot around the planted leg. Camera and targeting keep their own heading.
 var side=1. if stage==1 else -1.
 var chamber=smoothstep(.02,.31,phase)*(1.-smoothstep(.76,1.,phase))
 var spin=smoothstep(.08,.54,phase)*(1.-smoothstep(.66,1.,phase)) if heavy else 0.
 var angle=PI*spin if heavy else side*.13*strike
 var turn=Basis(Vector3.UP,angle)
 var support=Vector3(-side*.124,0,0)
 var hips=support+turn*(-support)*(1.-.55*chamber)
 w.torso.position+=hips
 w.torso.rotation.y+=angle
 w.torso.rotation.x+=(.22*chamber+.15*strike)*(1.-2.*spin)
 w.head.rotation.y=-.83*spin-angle*.16
 for l in w.limbs:
  var active=l[3]==side
  l[2].rotation.x=lerpf(l[2].rotation.x,.44+(-.87 if active else .35)*chamber,guard)
  l[5].rotation.x=lerpf(l[5].rotation.x,2.13-(1.4 if active else .67)*chamber,guard)
  if not active:
   l[4].rotation.y=angle*.8
   continue
  var hip=hips+turn*Vector3(side*.124,0,0)
  l[0].position.x=hip.x
  l[0].position.z=hip.z
  var thigh=lerpf(1.43+.56*strike,.49-2.16*strike,spin)
  var knee=lerpf(-1.85+1.69*strike,-1.28+1.14*strike,spin)
  var flex=lerpf(l[0].rotation.x,thigh,chamber)
  l[0].basis=turn*Basis(Vector3.UP,.38*spin*strike)*Basis(Vector3.BACK,side*.24*chamber*(1.-strike))*Basis(Vector3.RIGHT,flex)
  l[1].rotation.x=lerpf(l[1].rotation.x,knee,chamber)
  l[4].rotation.x=lerpf(l[4].rotation.x,-.52+.72*spin,chamber)
