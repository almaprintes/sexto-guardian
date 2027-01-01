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
 for side in [-1,1]:
  w.piece(0,inn+Vector3(-3.2,1.22,side*.88),Vector3(.19,2.4,.15),"523038")
 w.piece(0,inn+Vector3(-3.24,1.72,0),Vector3(.14,.11,1.83),"90613d")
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
  for z in [-3.,-1.,1.,3.]:w.blocks.append([inn+Vector3(x,0,z),1.18,true])
 register(w)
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

# Local facade coordinates. Horizontal distances follow the four walls.
var holds=[]
var current=-1
var target=-1
var clock=0.
var start=Vector3.ZERO
var start_angle=0.
var topping=false
func register(w):
 for face in 4:
  var frame=Basis(Vector3.UP,face*PI*.5)
  var span=4. if face%2 else 3.
  for y in [1.32,3.26]:
   var beam=inn+Vector3.UP*y+frame.z*(7.-span+.015)
   w.piece(0,beam,Vector3(span*2.,.062,.05),"aa795d",Vector3(0,face*PI*.5,0))
  for side in [-1,1]:
   for high in [1.46,3.32]:
    var glass_center=inn+frame*Vector3(side*(2.57 if face%2 else 1.6),high,7.-span+.088)
    for edge in [-1,1]:
     w.piece(0,glass_center+Vector3.UP*edge*.535,Vector3(1.46 if face%2 else 1.21,.082,.14),"583637",Vector3(0,face*PI*.5,0))
     w.piece(0,glass_center+frame.x*edge*(.68 if face%2 else .56),Vector3(.08,1.11,.12),"583637")
  var depth=7.-span
  for i in range(-int(span*2),int(span*2)+1):
   var x=i*.5
   var door=face==3 and absf(x)<=1.4
   var sill=absf(absf(x)-(2.57 if face%2 else 1.6))<.7
   var levels=[.49,1.32,2.34,3.26,4.24]
   if sill:levels.append_array([.94,1.46,2.,2.8,3.32,3.85])
   if door:levels=[2.46,3.38,4.24]
   if not face%2:
    var gable=6.22-.65*absf(x)
    for j in 3:
     if 4.65+j*.48<gable-.2:levels.append(4.65+j*.48)
    levels.append(gable)
   for y in levels:
    var lip=.12
    if door and y<=2.46:lip=1.22
    if y>=4.23:lip=.57
    var grip=inn+frame*Vector3(x,y,depth+lip)
    holds.append([grip,frame,face,y>=4.23 and (face%2 or y>6.21-.65*absf(x))])
  for side in [-1,1]:
   var pos=inn+frame*Vector3(side*(span-.55),1.85,depth+.31)
   w.piece(0,pos+frame.z*.01,Vector3(.32,.44,.32),"674130")
   w.part(w,0,pos,Vector3(.36,.34,.36),"ffc563").material_override=glass
   w.piece(0,pos+Vector3.UP*.27,Vector3(.46,.13,.46),"533440")
   w.piece(0,pos-frame.z*.18,Vector3(.2,.14,.2)+frame.z.abs()*.35,"593038")
   holds.append([pos+Vector3.UP*.33+frame.z*.2,frame,face,false])

func roof(x):
 return 6.22-.65*absf(x)

func floor_level(p,feet,y):
 var d=p-inn
 if absf(d.z)>4.6 or absf(d.x)>4.4:return y
 var h=inn.y+roof(d.x)
 if absf(d.x)<=3.69 and feet>=h-.18:return maxf(y,h)
 var awning=inn.y+2.60+.203*(d.x+3.52)
 if absf(d.z)<=1.36 and d.x>=-4.25 and d.x< -3. and feet>=awning-.075:return maxf(y,awning)
 return y

func collide(w,p,feet):
 var d=p-inn
 if absf(d.z)>5. or absf(d.x)>5.:return p
 var y=feet-inn.y
 var cap=roof(d.x)
 if y>=cap-.18 and y>=3.62 and absf(d.x)<=3.94:
  if absf(d.x-1.72)<.64 and absf(d.z+2.14)<.69 and y<7.2:
   d=w.box_out(d-Vector3(1.72,0,-2.14),.64,.69)+Vector3(1.72,0,-2.14)
 else:
  d=w.box_out(d,3.41,4.4)
  if y+1.85>4. and y<cap-.18:d=w.box_out(d,3.94,4.84)
  if y<2.6+.203*(d.x+3.52)-.075 and y+1.85>2.36:
   d=w.box_out(d+Vector3(3.52,0,0),.99,1.63)-Vector3(3.52,0,0)
 p.x=inn.x+d.x
 p.z=inn.z+d.z
 return p

func nearest(p):
 if p.distance_squared_to(inn)>90.:return -1
 var best=.61
 var found=-1
 for i in holds.size():
  var h=holds[i]
  var delta=p+Vector3.UP*1.49-h[0]
  if delta.dot(h[1].z)<-.08:continue
  var error=(delta-h[1].z*.36).length_squared()
  if error<best:
   best=error
   found=i
 return found

func choose(axis,leap):
 var h=holds[current]
 var best=INF
 var found=-1
 for i in holds.size():
  var q=holds[i]
  var delta=q[0]-h[0]
  var along=delta.dot(h[1].x)
  var dist=delta.length()
  if dist>(1.73 if leap else 1.12):continue
  var cost=dist
  if absf(axis.y)>=.94 or leap:
   if delta.y*(-signf(axis.y) if not leap else 1.)<(.72 if leap else .18):continue
   cost=absf(delta.y-1.28)+.45*absf(along) if leap else dist+.6*absf(along)
  else:
   if along*signf(axis.x)<.16 or absf(delta.y)>.48:continue
   cost+=absf(delta.y)*2.
  if cost<best:
   best=cost
   found=i
 return found

func begin(w,i):
 current=i
 target=i
 clock=0.
 start=w.hero.position
 start_angle=w.hero.rotation.y
 topping=false

func climb(w,axis,dt):
 if clock>=1.:
  current=target
  if absf(axis.y)>=.94 or absf(axis.x)>.36:
   var dest=choose(axis,false)
   if axis.y<=-.94 and holds[current][3]:
    begin(w,current)
    topping=true
   elif dest>=0:
    begin(w,current)
    target=dest
   elif axis.y>=.94:w.release_grip(false);return
 var h=holds[target]
 var frame=h[1]
 clock=minf(1.,clock+dt/(.77 if topping else .32 if target==current else .55))
 var u=smoothstep(0.,1.,clock)
 var angle=lerp_angle(start_angle,h[2]*PI*.5,u)
 var goal=h[0]+frame.z*.36-Vector3.UP*w.HANG
 if topping:
  goal=h[0]-frame.z*.42
  goal.y=inn.y+roof(goal.x-inn.x)
 var p=start.lerp(goal,u)
 if topping:p.y=lerpf(start.y,goal.y,smoothstep(0.,.65,clock))
 else:p.y-=.055*sin(PI*u)
 p.y=maxf(p.y,w.height(p.x,p.z))
 w.hero.position=p
 w.hero.rotation.y=angle
 w.feet_y=p.y
 w.support_y=w.surface(p)
 w.lift=maxf(0.,p.y-w.support_y)
 w.torso.rotation=Vector3(-.14,.11*sin(TAU*u),0)
 for j in 2:
  var limb=w.limbs[j]
  var side=limb[3]
  for k in 2:
   var a=smoothstep(0.,1.,clock*4.-[0,3,2,1][2*j+k])
   var grip=holds[current][0].lerp(h[0],a)
   var point=grip+Basis(Vector3.UP,angle)*Vector3(side*(.18 if k else .24),-1.36 if k else 0.,(.19 if k else .045)+.09*sin(PI*a))
   if k:point.y=maxf(point.y,p.y+.08)
   w.solve_pair(limb[0 if k else 2],limb[1 if k else 5],point,frame*Vector3(side,-.2 if k else -1.,-.7 if k else .8),k==1)
  limb[4].global_basis=Basis(Vector3.UP,angle)
 if topping and clock>=1.:
  w.release_grip(false)
  w.lift=0.
  w.vertical=0.
  w.velocity=Vector3.ZERO
