extends RefCounted

var inn=Vector3.ZERO
var lamps=[]
var sources=[]
var pool=[]
var timer=.65
var random=RandomNumberGenerator.new()
var glass=StandardMaterial3D.new()

func build(w):
 random.seed=518
 glass.albedo_color=Color("ffcf74")
 glass.emission_enabled=true
 glass.emission=Color("ffb44d")
 for z in range(-71,70,20):
  for side in [-1,1]:
   var p=w.floor_at(Vector3(w.road(z)+side*2.83,0,z))
   lamps.append(p)
   w.blocks.append([p,.17])
   w.piece(1,p+Vector3.UP*1.14,Vector3(.16,2.95,.16),"462941")
   w.piece(1,p+Vector3.UP*.15,Vector3(.37,.73,.37),"61536a")
   w.piece(0,p+Vector3(-side*.29,2.6,0),Vector3(.86,.12,.13),"53313d")
   var bulb=p+Vector3(-side*.55,2.22,0)
   w.piece(3,bulb+Vector3.UP*.29,Vector3(.68,.27,.68),"33416a")
   w.piece(1,bulb-Vector3.UP*.26,Vector3(.44,.082,.44),"865030")
   w.part(w,1,bulb,Vector3(.34,.48,.34),"ffca78").material_override=glass
 inn=w.floor_at(Vector3(w.road(-77)+8.,0,-77))
 # Fachada orientada hacia el sendero.
 w.piece(0,inn+Vector3.UP*1.4,Vector3(6,5.8,8),"edc996")
 w.piece(0,inn-Vector3.UP*.65,Vector3(6.23,2.2,8.2),"716681")
 for y in [.49,2.34,4.24]:
  w.piece(0,inn+Vector3.UP*y,Vector3(6.25,.18,8.21),"512d38")
 for s in [-1,1]:
  for z in [-4.,-1.18,1.18,4.]:
   w.piece(0,inn+Vector3(3*s,2.21,z),Vector3(.23,4.2,.23),"62323a")
  for y in [1.46,3.32]:
   for z in [-2.57,2.57]:
    var p=inn+Vector3(3.03*s,y,z)
    w.part(w,0,p,Vector3(.09,1.08,1.34),"ffc563").material_override=glass
    w.piece(0,p,Vector3(.16,1.25,.09),"543143")
    w.piece(0,p,Vector3(.16,.09,1.47),"543143")
  for y in [1.46,3.32]:
   for x in [-1.6,1.6]:
    var p=inn+Vector3(x,y,4.02*s)
    w.part(w,0,p,Vector3(1.11,1.05,.08),"ffc563").material_override=glass
    w.piece(0,p,Vector3(.09,1.14,.16),"543143")
  for i in 6:
   w.piece(0,inn+Vector3(s*(.29+i*.6),6.1-.39*i,0),Vector3(.85,.21,9.1),"a23935" if i%2 else "c65739",Vector3(0,0,-s*.574))
 for i in 9:
  w.piece(0,inn+Vector3.UP*(4.38+i*.19),Vector3(5.82-i*.61,.21,8.),"6b3736")
 w.piece(0,inn+Vector3(1.72,5.8,-2.14),Vector3(.73,2.8,.82),"746078")
 w.piece(0,inn+Vector3(-3.13,1.,0),Vector3(.18,2.65,1.63),"703622")
 w.piece(0,inn+Vector3(-3.52,2.5,0),Vector3(1.42,.19,2.7),"953d39",Vector3(0,0,.2))
 w.piece(0,inn+Vector3(-3.18,3.38,0),Vector3(.14,.7,.7),"ffbf48",Vector3(.785,0,0))
 for x in [-2.,0.,2.]:
  for z in [-3.,-1.,1.,3.]:w.blocks.append([inn+Vector3(x,0,z),1.18])
 for i in 14:
  var leaf=w.part(w,2,Vector3.ZERO,Vector3.ONE,"ffbf38" if i%3 else "ff812a")
  leaf.visible=false
  leaf.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  pool.append([leaf,0.,0.,0.])

func tick(w,dt):
 glass.emission_energy_multiplier=2.3-2.*smoothstep(-.15,.22,w.heavens.get_shader_parameter("solar").y) if w.cinematic else .24
 timer-=dt
 if timer<=0.:
  timer=random.randf_range(.59,1.62)
  var near=[]
  for p in sources:
   if p.distance_squared_to(w.hero.position)<225.:near.append(p)
  if not near.is_empty():
   for item in pool:
    if item[0].visible:continue
    item[0].position=near[random.randi_range(0,near.size()-1)]
    item[0].visible=true
    item[1]=random.randf_range(0.,TAU)
    item[2]=0.
    item[3]=0.
    break
 for item in pool:
  var leaf=item[0]
  if not leaf.visible:continue
  var phase=item[1]+w.t*3.
  var p=leaf.position
  if item[3]==0.:
   item[2]=minf(1.24,item[2]+dt*1.9)
   var gust=sin(w.t*1.46-p.x*.52-p.z*.29)
   p+=Vector3(.63+.52*gust+.59*sin(phase),-item[2]+.18*cos(phase),.32+.51*cos(phase*.83))*dt
   var floor_y=w.sole_surface(p)+.015
   leaf.rotation=Vector3(.68*sin(phase),phase*.61,.77*cos(phase*.82))
   if p.y<=floor_y:
    p.y=floor_y
    item[3]=.001
    leaf.rotation=Vector3(0,phase,0)
   leaf.position=p
  else:
   item[3]+=dt
   if item[3]>=3.:leaf.visible=false
  leaf.scale=Vector3(.108,.018,.225)*maxf(.01,1.-smoothstep(2.,3.,item[3]))
