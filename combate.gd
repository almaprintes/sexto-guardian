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
var critical_rng=RandomNumberGenerator.new()
var roll_critical=func():return critical_rng.randi_range(0,99)
var result_time=0.
var flash=0.
var connected=false
var guard=0.
var hp=100
var respawn=0.

func setup(world):
 w=world
 critical_rng.randomize()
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
 if w.duel.active:return not w.duel.over()
 return w.route<0 and offset().length_squared()<36. and absf(w.hero.position.y-target.position.y)<2.5

func can_fight():
 return w.route<0 and (not w.duel.active or not w.duel.over())

func toggle_lock():
 locked=not locked and nearby()

func attack(kick=false):

 if w.duel.defending:return
 if can_fight() and w.lift==0. and w.dash_time<=0. and respawn<=0. and (stage<2 or elapsed>(.65 if kicking else .42)):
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
 pivot.basis=Basis.IDENTITY if w.duel.active else Basis(knock_axis,recoil+.72*sin(PI*respawn/1.5))
 pad.material_override.albedo_color=Color("bb4535").lerp(Color("fff3a7"),0. if w.duel.active else flash*4.)
 if not can_fight():
  cancel()
  return
 if not nearby():locked=false
 if w.jump_requested or w.vertical>0. or w.dash_time>0. or w.lift>0.:
  queued.clear()
  stage=-1
  guard=0.
  window=0.
 if locked and w.orbit<0:
  var v=offset()
  var flank=.78*(1.-smoothstep(1.35,3.8,v.length())) if w.duel.active else 0.
  w.yaw=lerp_angle(w.yaw,atan2(-v.x,-v.z)+flank,1.-exp(-9.*dt))
  w.pitch=lerpf(w.pitch,.29 if w.duel.active else .15,1.-exp(-6.*dt))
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
 guard=move_toward(guard,1. if stage>=0 or window>0. or w.duel.defending else 0.,dt*10.)

func impact():
 if not w.duel.active:
  for unit in w.duel.rivals:
   var delta=unit.enemy.position-w.hero.position
   if unit.rest>0. or not unit.enemy.visible or absf(delta.y)>=.58:continue
   delta.y=0.
   if delta.length()<=RANGE and -w.hero.basis.z.dot(delta.normalized())>.75:
    w.duel.engage(unit)
    break
 var v=offset()
 if v.length()>RANGE or -w.hero.basis.z.dot(v.normalized())<=.75 or absf(w.hero.position.y-target.position.y)>=.58:
  combo=0
  damage=0
  return
 finisher=stage==2
 knock_axis=Vector3.UP.cross(v.normalized())
 impact_point=target.position+Vector3.UP*(.99 if kicking else 1.21)-v.normalized()*.4
 last_hit=KICK_POWER[stage] if kicking else POWER[stage]
 last_hit+=w.growth.ranks[1 if kicking else 0]
 last_hit+=w.growth.bonus(kicking)
 var critical=roll_critical.call()<w.growth.chance()
 if critical:last_hit*=2
 w.hud.show_damage(impact_point,last_hit,kicking,finisher,critical)
 hp=maxi(0,hp-last_hit)
 damage+=last_hit
 combo+=1
 flash=.25
 result_time=.88
 if w.duel.active:
  w.duel.on_hit()
 elif hp==0:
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
 var kick=kicking and stage>=0
 var load=sin(PI*smoothstep(0.,.39,phase))
 var drive=smoothstep(.15,.48,phase)*(1.-smoothstep(.50,.96,phase))
 var spin=0.
 var leg_side=1. if stage==1 else -1.
 var raised=0.
 var hip_angle=side*(.43*drive-.19*load)
 var twist=side*((.87 if heavy else .67)*drive-.37*load)
 var shift=Vector3(-side*.047*drive,-.048-.056*load,-.07*drive)
 if kick:
  raised=smoothstep(.0,.32,phase)*(1.-smoothstep(.71,1.,phase))
  # Carry the turn through the strike rather than rewinding it.
  if heavy:
   # A left heel travelling from -X to +X in front of the hero needs negative yaw.
   # Pass through half a turn at contact, with no pause or reversal.
   var cycle=phase-.07*sin(PI*phase)/sin(.57*PI)
   spin=leg_side*TAU*smoothstep(0.,1.,cycle)
   raised=smoothstep(.08,.38,phase)*(1.-smoothstep(.76,1.,phase))
  hip_angle=spin if heavy else leg_side*(.84*drive-.27*load)
  twist=spin+leg_side*.14*sin(phase*PI)*cos(phase*PI) if heavy else leg_side*(.51*drive-.35*load)
  shift=Vector3(-leg_side*.105*raised,-.048+.025*raised,-.042*strike)
  if heavy:
   shift=Vector3(-leg_side*.094*raised,-.048-.029*raised,-.044*strike)
 elif stage<0:
  twist=0.
  hip_angle=0.
 shift*=guard
 w.torso.position+=shift
 w.torso.rotation.y+=twist*guard
 w.torso.rotation.x+=(-.10+(.31*raised*cos(spin) if kick else -.05*drive))*guard
 w.torso.rotation.z+=(-leg_side*.26*raised if kick else side*.11*load)
 if kick and heavy:
  w.torso.rotation.x-=.045*strike
  w.head.rotation.y=leg_side*.85*sin(phase*PI)
 else:
  w.head.rotation.y=-.82*twist*guard
 var pelvis=Basis(Vector3.UP,hip_angle)
 for l in w.limbs:
  var s=l[3]
  var foot=l[4].global_position
  var sole=l[4].global_basis
  var stance=guard*(1.-w.speed)
  foot+=w.hero.basis*Vector3(.059*s,0.,.103*s)*stance
  var hip=Vector3(.124*s,0,0)
  l[0].position+=shift+pelvis*hip-hip
  var active=kick and s==leg_side
  if active:
   round_kick(l,phase,heavy,foot,sole,raised,spin)
  else:
   var swivel=hip_angle*.65
   if kick:swivel=spin if heavy else leg_side*1.25*raised
   w.solve_pair(l[0],l[1],foot,w.hero.basis*Vector3(.37*s,0,-1).rotated(Vector3.UP,swivel),true)
   l[4].global_basis=Basis(Vector3.UP,swivel)*sole
  var punching=not kick and stage>=0 and s==side
  pose_arm(l,phase,punching,heavy,kick,raised)
 if phase>=1.:
  window=.52 if stage<2 and combo>0 and respawn==0. else 0.
  stage=-1

func pose_arm(l,phase,punching,heavy,kick,raised):
 var s=l[3]
 var rest=l[5].to_global(Vector3(0,-.295,0))
 var fist=w.torso.to_global(Vector3(s*.207,.55,-.32))
 var pole=w.torso.global_basis*Vector3(s*.32,-1,.18)
 if punching:
  var open=smoothstep(0.,.24,phase)*(1.-smoothstep(.27,.53,phase))
  var hit=smoothstep(.17,.43,phase)*(1.-smoothstep(.52,.92,phase))
  var sweep=sin(PI*smoothstep(.015,.49,phase))
  var depth=clampf(offset().length()-.44,.36,.755)
  var height=1.31 if heavy else 1.15 if stage==1 else 1.25
  # The fist sweeps across the pad while the elbow stays outside the wrist.
  var arc=Vector3(s*(.21+.27*sweep-.25*hit),1.33-(.31 if heavy else .11)*open+(height-1.33)*hit,-.32+.14*open-(depth-.32)*hit)
  fist=w.hero.to_global(arc)
  pole=w.hero.basis*Vector3(s*(.46+1.1*hit+.42*sweep),-.97+.94*hit,.18-.14*hit)
 elif w.duel.defending:
  fist=w.hero.to_global(Vector3(s*.105,1.51,-.39))
  pole=w.hero.basis*Vector3(s*.32,-1.,-.25)
 elif not kick:
  fist=w.hero.to_global(Vector3(s*.23,1.37,-.31))
  pole=w.hero.basis*Vector3(s*.4,-1.,.04)
 elif kick and s==(1 if stage==1 else -1):
  fist=w.torso.to_global(Vector3(s*(.207+.39*raised),.55-.42*raised,-.32+.36*raised))
  pole=w.torso.global_basis*Vector3(s*.25,-1.,.72)
 w.solve_pair(l[2],l[5],rest.lerp(fist,guard),pole,false)

func round_kick(l,phase,heavy,foot,sole,raised,spin):
 var side=l[3]
 var contact=.57 if heavy else .47
 var open=smoothstep(.02,contact-.17,phase)
 var sweep=smoothstep(contact-.20,contact+.025,phase)
 var fold=smoothstep(contact+.075,.91,phase)
 var extension=sweep*(1.-fold)
 var width=side*(.12+.40*open-.52*sweep-.24*fold)
 var lift=(.41 if heavy else .52)*open+(.52 if heavy else .45)*extension
 var depth=clampf(offset().length()-.42,.48,.78)
 var ankle=Vector3(width,.085+lift,-.07-.09*open-(depth-.16)*extension)
 var aim=foot.lerp(w.hero.to_global(ankle),raised)
 var pole=Vector3(side*(.99-.67*extension),.35+.64*open,-.78)
 if heavy:
  var chamber=smoothstep(.10,.40,phase)
  var release=smoothstep(.365,.57,phase)
  var through=smoothstep(.57,.775,phase)
  var recover=smoothstep(.77,1.,phase)
  var reach=release*(1.-through)
  # Lift the bent knee outside first. Swing the heel through the pad and
  # keep it moving across the front until the leg can fold under the hips.
  var x=side*(.14+.31*chamber-.98*smoothstep(.376,.786,phase))
  var z=-.08-.16*chamber-(depth-.18)*release+.53*through
  var y=.12+.48*chamber+.48*release-.31*through
  aim=foot.lerp(w.hero.to_global(Vector3(x,y,z)),raised)
  pole=Vector3(side*(.76-.56*release-.85*through),.46+.64*chamber,-.85+1.35*release-.85*recover)
  extension=reach
 w.solve_pair(l[0],l[1],aim,w.hero.basis*pole,true)
 var toe_angle=spin if heavy else -side*.74*raised
 l[4].global_basis=sole*Basis(Vector3.UP,toe_angle)*Basis(Vector3.BACK,side*1.24*raised)*Basis(Vector3.RIGHT,-.31*extension)
