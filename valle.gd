extends Node3D
var wardrobe=preload("res://guardianes.gd").new()
var route_art=preload("res://ruta.gd").new()
var pet=preload("res://companero.gd").new()
var groups={}
var tiles=[]
var blocks=[]
var rocks=[]
var nearby=[]
var camera_rise=0.
var feet_y=0.
var support_y=0.
var meshes=[]
var rng=RandomNumberGenerator.new()
var hero=Node3D.new()
var cam=Camera3D.new()
var limbs=[]
var scarf=[]
var t=0.0
var reach=4.35
var zoom_distance=4.35
var yaw=0.0
var pitch=0.118
var travel=0.0
var speed=0.0
var stick=Vector2.ZERO
var joystick=-1
var orbit=-1
var hud
var photo
var growth=preload("res://progresion.gd").new()
var duel=preload("res://duelo.gd").new()
var combat=preload("res://combate.gd").new()
var auto_mode=true
var dist=64
var timer=0.0
var frames=0
var fps=0
var high=0
var low=0
var check_time=0.0
var columns=[]
var rock_planes=[]
var path_tiles={}
const BOOT_HEIGHT=.0805
var leg_segment=.37
const BODY_RADIUS=.28
func rnd(a,b):
 return rng.randf_range(a,b)
func height(x,z):
 return 0.64*sin(z*.135)+0.5*sin(x*.21+z*.074)+2.2*sin(x*.086)*sin(z*.093)
func floor_at(p):
 return Vector3(p.x,height(p.x,p.z),p.z)
func road(z):
 return 3.2*sin(-z*.105)
var detail_map:ImageTexture
func make_detail():
 # One shared tile with mip levels, independent of the landscape RNG.
 var noise=FastNoiseLite.new()
 noise.seed=217
 noise.frequency=.034
 noise.fractal_octaves=5
 var tile=noise.get_seamless_image(256,256,false,false,.2)
 # Separate fine grain and elongated fibres from the cloud/terrain channel.
 noise.seed=725
 noise.frequency=.156
 noise.fractal_octaves=3
 var grains=noise.get_seamless_image(256,256,false,false,.2)
 var rgb=Image.create_empty(256,256,false,Image.FORMAT_RGB8)
 for y in 256:
  for x in 256:
   rgb.set_pixel(x,y,Color(tile.get_pixel(x,y).r,grains.get_pixel(x,y).r,grains.get_pixel(y,(x+y)%256).r))
 tile=rgb
 tile.generate_mipmaps()
 detail_map=ImageTexture.create_from_image(tile)
func mat(wind=0.,grain=false):
 var m=ShaderMaterial.new()
 m.shader=preload("res://world.gdshader")
 m.set_shader_parameter("detail_map",detail_map)
 m.set_shader_parameter("wind",wind)
 m.set_shader_parameter("grain",grain)
 return m
func piece(k,p,s,c,r=Vector3.ZERO,kind=0):
 if kind==3 and s.y>1.:
  register_crown(p,s)
  route_art.sources.append(p-Vector3.UP*s.y*.23)
 var cell=Vector2i(floor(p.x/16),floor(p.z/16)) if kind>0 else Vector2i.ZERO
 var key=Vector4i(k,kind,cell.x,cell.y)
 if not groups.has(key):groups[key]=[]
 groups[key].append([Transform3D(Basis.from_euler(r).scaled_local(s),p),Color(c)])
const EXTRA_BLADES=12
func meadow_mesh(dense=false):
 # Three tapered leaves sharing a buried root. Keep the existing wind pivot.
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for j in 3:
  var direction=Vector3(cos(j*2.4),0,sin(j*2.4))
  var side=direction.cross(Vector3.UP)*.25
  var root=Vector3.DOWN*.5+direction*.13
  var bend=Vector3.UP*[.04,-.10,-.18][j]+direction*.31
  var tip=Vector3.UP*[.5,.32,.21][j]+direction*[.61,1.04,1.29][j]
  var normal=(Vector3.UP+direction*.14).normalized()
  for point in [root-side,root+side,bend-side*.64,bend-side*.64,root+side,bend+side*.64,bend-side*.64,bend+side*.64,tip]:
   st.set_normal(normal)
   st.add_vertex(point)
 if dense:
  # Scatter light single-triangle blades between the three curved centre leaves.
  for j in EXTRA_BLADES:
   var angle=j*2.39996
   var axis=Vector3(cos(angle),0,sin(angle))
   var root=Vector3.DOWN*.5+axis*sqrt(float(j+1)/EXTRA_BLADES)*3.05
   var side=axis.cross(Vector3.UP)*(.16+.075*cos(angle*4.))
   var tip=root+Vector3.UP*(.88+.29*sin(angle*3.))+axis*(.75+.37*cos(angle))
   for vertex in [root-side,root+side,tip]:
    st.set_normal((Vector3.UP+axis*.22).normalized())
    st.add_vertex(vertex)
 return st.commit()

func batch():
 finish_wood()
 var meadow=meadow_mesh()
 meadow_detail=meadow_mesh(true)
 meadow_material=mat(.66)
 meadow_material.set_shader_parameter("local_grass",true)
 var crown=preload("res://follaje.gd").mesh()
 var leaves=preload("res://follaje.gd").atlas()
 var shade=ShaderMaterial.new()
 shade.shader=preload("res://hojas.gdshader")
 shade.set_shader_parameter("leaves",leaves)
 shade.set_shader_parameter("shadow_mask",true)
 shade.set_shader_parameter("gaps",detail_map)
 var bloom=SphereMesh.new()
 bloom.radial_segments=5
 bloom.rings=1
 for key in groups:
  var items=groups[key]
  var mm=MultiMesh.new()
  mm.transform_format=MultiMesh.TRANSFORM_3D
  mm.use_colors=true
  mm.mesh=bloom if key.y==2 and key.x==2 else meshes[key.x]
  if key.y==2 and key.x==4:mm.mesh=meadow
  if key.y==3:mm.mesh=crown
  mm.instance_count=items.size()
  for i in items.size():
   mm.set_instance_transform(i,items[i][0])
   mm.set_instance_color(i,items[i][1])
  var node=MultiMeshInstance3D.new()
  node.multimesh=mm
  if key.y==2:node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  node.material_override=mat(.31 if key.y==2 else .045 if key.y==3 else 0.,key.y!=2)
  if key.y==3:
   node.material_override.shader=preload("res://hojas.gdshader")
   node.material_override.set_shader_parameter("leaves",leaves)
   node.extra_cull_margin=.45
   node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   var caster=MultiMeshInstance3D.new()
   caster.multimesh=mm
   caster.extra_cull_margin=.45
   caster.material_override=shade
   caster.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
   node.add_child(caster)
  if key.y==1:node.material_override.set_shader_parameter("finish",2 if key.x==1 else 3)
  if key.y==4:node.material_override.set_shader_parameter("cliff",true)
  add_child(node)
  if key.y>0:tiles.append([node,Vector3(key.z*16+8,0,key.w*16+8),key.y])
 groups.clear()
func ground():
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var colors=["83b039","90ba42","89b638","97bd44","749f36"]
 for x in range(-90,90,2):
  for z in range(-90,90,2):
   var u=sin(x*.39+z*.23)*cos(z*.56)
   var col=Color(colors[rng.randi_range(0,4)]).lerp(Color("d3c743"),.42*max(u,0.))
   for q in [Vector3(0,0,0),Vector3(1,0,0),Vector3(0,0,1),Vector3(1,0,1),Vector3(0,0,1),Vector3(1,0,0)]:
    var p=floor_at(Vector3(x,0,z)+q*2)
    st.set_color(col)
    st.set_normal(Vector3(height(p.x-.5,p.z)-height(p.x+.5,p.z),1,height(p.x,p.z-.5)-height(p.x,p.z+.5)).normalized())
    st.add_vertex(p)
 var a=MeshInstance3D.new()
 a.mesh=st.commit()
 a.material_override=mat(0.,true)
 a.material_override.set_shader_parameter("finish",1)
 add_child(a)
 for i in range(-145,146):
  var z=i*.52
  for j in range(-3,4):
   if abs(j)==3 and rnd(0,1)<.47:continue
   var x=road(z)+(j+(i%2)*.22)*.69
   var rot=Vector3(height(x,z-.5)-height(x,z+.5),rnd(-.05,.05),height(x+.5,z)-height(x-.5,z))
   var tile=floor_at(Vector3(x,0,z))-Vector3(0,.046,0)
   var tile_basis=Basis.from_euler(rot)
   if not path_tiles.has(i):path_tiles[i]=[]
   path_tiles[i].append([tile,tile_basis.y,tile_basis.transposed()])
   piece(0,tile,Vector3(.68,.16,.51),["d1b995","bea888","e2c6a2","c7a982","ead3ae"].pick_random(),rot,1)
const GROVES=[
 ["a75a28","d58926","eab638","f6d565"],
 ["635f26","848631","adb844","d4cf64"],
 ["80302a","ac4326","ca642e","e99541"],
 ["355331","527434","809644","acbb60"]]
# One indexed surface per forest cell, including the forks and tapered tips.
var wood_cells={}
func wood_path(cell,path,radii,tone,sides,phase):
 if not wood_cells.has(cell):
  var surface=SurfaceTool.new()
  surface.begin(Mesh.PRIMITIVE_TRIANGLES)
  wood_cells[cell]=[surface,0]
 var entry=wood_cells[cell]
 var st=entry[0]
 var frame=Vector3.RIGHT
 var length=0.
 for k in path.size():
  if k>0:length+=path[k].distance_to(path[k-1])
  var axis=(path[mini(k+1,path.size()-1)]-path[maxi(k-1,0)]).normalized()
  if absf(frame.dot(axis))>.96:frame=Vector3.BACK
  frame=frame.slide(axis).normalized()
  var across=axis.cross(frame)
  var start=entry[1]
  for j in sides+1:
   var u=float(j)/sides
   var angle=u*TAU
   var radial=frame*cos(angle)+across*sin(angle)
   var rib=1.+(.16 if k==0 else .058)*cos(angle*3.+phase+k*.28)
   st.set_uv(Vector2(u,length*.29+phase))
   st.set_color(tone)
   st.set_normal(radial)
   st.add_vertex(path[k]+radial*radii[k]*rib)
   if k>0 and j<sides:
    var a=start+j
    var b=a-sides-1
    for index in [b,a,b+1,b+1,a,a+1]:st.add_index(index)
  entry[1]+=sides+1

func finish_wood():
 for cell in wood_cells:
  var wood=MeshInstance3D.new()
  wood.mesh=wood_cells[cell][0].commit()
  wood.material_override=mat(0.,true)
  wood.material_override.set_shader_parameter("finish",2)
  add_child(wood)
  tiles.append([wood,Vector3(cell.x*16+8,0,cell.y*16+8),1])
 wood_cells.clear()

var canopy_field=Image.create_empty(512,512,false,Image.FORMAT_RG8)
func register_crown(center,span):
 # World-space canopy occupancy and altitude. No bushes or artificial lights.
 var uv=Vector2(center.x,center.z)*2.56+Vector2(256,256)
 var size=Vector2(span.x,span.z)*1.24
 for x in range(maxi(0,floori(uv.x-size.x)),mini(512,ceili(uv.x+size.x))):
  for y in range(maxi(0,floori(uv.y-size.y)),mini(512,ceili(uv.y+size.y))):
   var density=1.-smoothstep(.42,1.,((Vector2(x+.5,y+.5)-uv)/size).length())
   if density>canopy_field.get_pixel(x,y).r:
    canopy_field.set_pixel(x,y,Color(density,clampf((center.y+5.)/20.,0.,1.),0.))

func tree(x,z,h):
 if z< -68 and absf(x-road(-77)-8.)<7.:x+=15.
 var p=floor_at(Vector3(x,0,z))
 # Separate stream so the locations of rocks, enemies and paths remain stable.
 var g=RandomNumberGenerator.new()
 g.seed=hash(Vector2(x,z))
 var family=g.randi_range(0,3)
 var width=[1.,.62,1.22,.84][family]*g.randf_range(.91,1.08)
 var tall=[1.,1.32,.81,1.12][family]*g.randf_range(.93,1.09)
 var radius=[.36,.26,.49,.33][family]*h*g.randf_range(.85,1.15)
 var heading=g.randf_range(0,TAU)
 var tilt=g.randf_range(-.17,.17)
 var axis=Basis.from_euler(Vector3(tilt,heading,0)).y
 var trunk=axis*tall*h
 blocks.append([p+Vector3(axis.x,0,axis.z)*.78,radius+.035])
 var cell=Vector2i(floori(x/16.),floori(z/16.))
 var lateral=Vector3(cos(heading),0,-sin(heading))
 var bend=lateral*h*[.56,.19,.82,.12][family]*g.randf_range(-1.,1.)
 var fork=p+trunk*[1.78,2.1,1.58,2.25][family]+bend*.24
 var shoulder=p+trunk*3.12+bend
 var crown=p+trunk*[5.1,5.55,4.52,5.96][family]+bend*.48
 var bark=Color(["865139","b39674","613225","594738"][family]).darkened(g.randf_range(0.,.16))
 var phase=g.randf()*TAU
 wood_path(cell,[p-trunk*.34,p+trunk*.14,p+trunk*.82-bend*.07,fork,shoulder,crown],
  [radius*1.72,radius*1.3,radius,radius*.82,radius*.54,.003],bark,8,phase)
 var count=[4,3,5,6][family]+g.randi_range(0,1)
 var hue=g.randf_range(-.032,.032)
 # Preserve the shared terrain random stream (15 old sprays, four draws each).
 for i in 60:rng.randf()
 for i in count:
  var f=float(i)/count
  var b=heading+i*2.39996+g.randf_range(-.34,.34)
  var q=Vector3(sin(b),0,cos(b))
  var side=Vector3(q.z,0,-q.x)
  var spread=width*h*g.randf_range(1.48,2.45)*[1.,.8,1.15,1.-f*.67][family]
  var joint_at=fork.lerp(shoulder,f)
  var reach=q*spread
  var end_y=[3.68+f,3.8+f*1.55,3.22+f*.79,3.05+f*2.26][family]+g.randf_range(-.29,.29)
  var tip=p+trunk*end_y+bend*.7+reach
  var elbow=joint_at.lerp(tip,.53)+side*g.randf_range(-.28,.28)*h+trunk*[.08,-.24,.24,-.31][family]
  var girth=radius*g.randf_range(.43,.64)*(1.-f*.39)
  var knuckle=elbow.lerp(tip,.59)+q*.16*h
  wood_path(cell,[joint_at,elbow,knuckle,tip],[girth,girth*.66,girth*.32,.002],bark,5,b)
  var tone=Color(GROVES[family][clampi(int(f*3.),0,2)])
  tone.h=fposmod(tone.h+hue,1.)
  var scale_leaf=Vector3(width,tall,width)*h
  piece(2,tip,Vector3(2.85,1.92,2.61)*scale_leaf*g.randf_range(.85,1.22),tone,Vector3(.1,b,0),3)
  var twig=tip.lerp(elbow,.22)+side*h*width*g.randf_range(.58,1.18)+trunk*.49
  wood_path(cell,[elbow,twig.lerp(elbow,.42)+trunk*.14,twig],[girth*.52,girth*.27,.002],bark,4,b)
  piece(2,twig,Vector3(2.22,1.54,2.15)*scale_leaf,tone.lightened(.11),Vector3(-.14,b+.72,0),3)
 piece(2,crown,Vector3(3.35*width,2.28*tall,3.18*width)*h,GROVES[family][3],Vector3(0,heading,0),3)
 if g.randf()<.58:
  var patch=p+Vector3(cos(heading),0,sin(heading))*2.2
  for i in g.randi_range(3,6):
   var base=floor_at(patch+Vector3(g.randf_range(-1.,1.),0,g.randf_range(-.65,.65)))
   if absf(base.x-road(base.z))<3.6:continue
   var size=g.randf_range(.48,1.15)
   piece(2,base+Vector3.UP*.26*size,Vector3(1.34,.9,1.18)*size,["46632c","658038","819540"][i%3],Vector3(0,i,0),3)

# A rolling grid of seeded plots. Refill only strips entering the outer margin.
var plots={}
var pending_plots=[]
var meadow_material
var meadow_detail
func update_meadow():
 var cell=Vector2i(floori(hero.position.x/5.),floori(hero.position.z/5.))
 var spare=[]
 for key in plots.keys():
  if absi(key.x-cell.x)>2 or absi(key.y-cell.y)>2:
   spare.append(plots[key])
   plots.erase(key)
 for x in range(cell.x-2,cell.x+3):
  for z in range(cell.y-2,cell.y+3):
   var key=Vector2i(x,z)
   if plots.has(key):continue
   var node
   if spare.is_empty():
    node=MultiMeshInstance3D.new()
    node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    node.material_override=meadow_material
    node.multimesh=MultiMesh.new()
    node.multimesh.transform_format=MultiMesh.TRANSFORM_3D
    node.multimesh.use_colors=true
    node.multimesh.mesh=meadow_detail
    node.multimesh.instance_count=400
    add_child(node)
   else:node=spare.pop_back()
   plots[key]=node
   node.visible=false
   if hud==null or t==0.:fill_plot(key,node)
   else:pending_plots.append([key,node])
 for key in plots:
  var plot=plots[key]
  if plot.visible:plot_density(plot)

func plot_density(node):
 var amount=int(node.get_meta("tufts"))
 var radius=clampf(dist*.12,4.,8.)
 var closest=Vector2(clampf(hero.position.x,node.get_meta("px"),node.get_meta("px")+5.),clampf(hero.position.z,node.get_meta("pz"),node.get_meta("pz")+5.))
 var delta=closest-Vector2(hero.position.x,hero.position.z)
 node.multimesh.visible_instance_count=roundi(amount*clampf(dist/80.,.4,1.)) if delta.length()<radius+2. else 0

func fill_plot(key,node):
 var x=key.x
 var z=key.y
 var g=RandomNumberGenerator.new()
 g.seed=hash(key)
 var n=0
 for k in 400:
  var i=(k*137)%400
  var px=x*5.+(i%20+g.randf())*.25
  var pz=z*5.+(floorf(i/20.)+g.randf())*.25
  if absf(px-road(pz))<g.randf_range(1.85,2.32):continue
  var h=g.randf_range(.145,.29)*(.87+.13*sin(px*1.5+pz))
  var basis=Basis(Vector3.UP,g.randf()*TAU).scaled_local(Vector3(.047,h,.047))
  node.multimesh.set_instance_transform(n,Transform3D(basis,Vector3(px,height(px,pz)+h*.5-.024,pz)))
  node.multimesh.set_instance_color(n,Color("738e34").lerp(Color("bec85e"),g.randf()))
  n+=1
 node.set_meta("px",x*5.)
 node.set_meta("pz",z*5.)
 node.set_meta("tufts",n)
 plot_density(node)
 node.visible=true

func castle(p,s):
 for i in 24:
  var a=i*TAU/24
  var q=Vector3(sin(a),0,cos(a))
  var h=rnd(6,15)
  piece(1,p+(q*8-Vector3(0,h*.5,0))*s,Vector3(5,h,5)*s,"59648d")
  piece(1,p+(q*8+Vector3(0,.1,0))*s,Vector3(5.2,.65,5.2)*s,"96bb54")
  if i%6==1:
   for j in 4:
    piece(0,p+(q*(10.3+j*.18)-Vector3(0,12,j*.21))*s,Vector3(.95,24,.75)*s,["77c7f5","a7edff","efffff","59adee"][j])
 piece(1,p,Vector3(18,2,18)*s,"e8d7b6")
 for i in 18:
  var x=rnd(-6,6)
  var z=rnd(-5,5)
  var h=13-abs(x)-abs(z)*.7+rnd(-2,3)
  var q=p+Vector3(x,0,z)*s
  for d in [[h*.5,2.,h,"ffeed0"],[h,2.4,.6,"f2b34e"],[h*.7,2.04,.45,"b88755"]]:
   piece(1,q+Vector3(0,d[0],0)*s,Vector3(d[1],d[2],d[1])*s,d[3])
  piece(3,q+Vector3(0,h+1.9,0)*s,Vector3(2.55,3.7,2.55)*s,"4255aa")
  piece(1,q+Vector3(0,h+4,0)*s,Vector3(.13,1.7,.13)*s,"ffda54")
func add_rock(center:Vector3,s:float,angle:float):
 var scale3=Vector3(1.5,s,1.3)*s
 piece(2,center,scale3,"838298",Vector3(0,angle,0),1)
 # Store the inverse ellipsoid transform shared by contact and support.
 rocks.append([center,Basis(Vector3.UP,angle).scaled_local(scale3*.5).inverse(),scale3.y*.5])

func local_rocks(p:Vector3):
 nearby.clear()
 for rock in rocks:
  var c:Vector3=rock[0]
  if absf(p.x-c.x)<2.5 and absf(p.z-c.z)<2.5:nearby.append(rock)

func build_rock_planes():
 # The convex upper hull shares the actual facets used by the renderer.
 var faces=meshes[2].get_faces()
 for i in range(0,faces.size(),3):
  var a=faces[i]*2.
  var n=(faces[i+1]*2.-a).cross(faces[i+2]*2.-a).normalized()
  if n.dot(a)<0.:n=-n
  if n.y>.0001:rock_planes.append(Vector3(-n.x/n.y,-n.z/n.y,n.dot(a)/n.y))

func rock_surface(p:Vector3,y:float):
 for rock in nearby:
  var q:Vector3=rock[1]*(p-rock[0])
  var r2=q.x*q.x+q.z*q.z
  if r2>=1.:continue
  var top=1.
  for plane in rock_planes:
   top=minf(top,plane.x*q.x+plane.y*q.z+plane.z)
  if top>0.:y=maxf(y,rock[0].y+rock[2]*top)
 return y

func surface(p:Vector3):
 var y=rock_surface(p,height(p.x,p.z))
 for c in columns:
  if maxf(absf(p.x-c.x),absf(p.z-c.z))<=1.:y=maxf(y,c.y+.49)
 return deck(p,y)

func sole_surface(p:Vector3):
 # Same diagonal and two-metre grid as ground().
 var x=floorf(p.x*.5)*2.
 var z=floorf(p.z*.5)*2.
 var u=(p.x-x)*.5
 var v=(p.z-z)*.5
 var a=height(x+2.,z)
 var b=height(x,z+2.)
 var y=height(x,z)*(1.-u-v)+a*u+b*v if u+v<=1. else height(x+2.,z+2.)*(u+v-1.)+a*(1.-v)+b*(1.-u)
 if absf(p.x-road(p.z))<3.:
  var row=roundi(p.z/.52)
  for i in range(row-1,row+2):
   for tile in path_tiles.get(i,[]):
    var d=p-tile[0]
    var n:Vector3=tile[1]
    d.y=(.08-d.x*n.x-d.z*n.z)/n.y
    var q:Vector3=tile[2]*d
    if absf(q.x)<=.34 and absf(q.z)<=.255:y=maxf(y,tile[0].y+d.y)
 for c in columns:
  if maxf(absf(p.x-c.x),absf(p.z-c.z))<=1.:y=maxf(y,c.y+.49)
 return deck(p,rock_surface(p,y))

func resolve_column(p:Vector3,c:Vector3,feet:float):
 if feet>=c.y+5.489:
  return p
 if feet+1.9>c.y+5.35:
  var side=-1. if columns.find(c)%2==0 else 1.
  var shift=c+Vector3(.18*side,0,0)
  return shift+box_out(p-shift,1.18+BODY_RADIUS,1.16+BODY_RADIUS)
 var half_width=1. if feet<c.y+.49-.001 or feet+1.9>c.y+4.51 else .72
 var d=Vector2(p.x-c.x,p.z-c.z)
 var limit=Vector2.ONE*half_width
 var off=d-d.clamp(-limit,limit)
 if off.length_squared()>=BODY_RADIUS*BODY_RADIUS:return p
 if off.is_zero_approx():
  if absf(d.x)>absf(d.y):d.x=(half_width+BODY_RADIUS)*(1. if d.x>=0 else -1.)
  else:d.y=(half_width+BODY_RADIUS)*(1. if d.y>=0 else -1.)
 else:d+=off.normalized()*(BODY_RADIUS-off.length())
 return Vector3(c.x+d.x,p.y,c.z+d.y)

func resolve_rocks(p:Vector3,feet:float):
 for rock in nearby:
  var c:Vector3=rock[0]
  var radius:float=rock[2]
  # Test the horizontal slice at boot height. A high jump clears it.
  var level=(feet+.12-c.y)/radius
  if level>=1.:continue
  var q:Vector3=rock[1]*(p-c)
  q.y=0.
  var r=q.length()
  if r<.0001:continue
  var delta=Vector3(p.x-c.x,0,p.z-c.z)
  var reach=delta.length()/r
  # Compare the summit with the terrain on THIS side, including the first
  # boot-length of the curved lip. The same stone can have a steep far side.
  if lift==0. and vertical==0.:
   var rim=c+delta/r
   var ground=height(rim.x,rim.z)
   var rise=c.y+radius-ground
   var lip=c.y+radius*sqrt(1.-maxf(0.,1.-.14/reach)**2)-ground
   if c.y+radius-feet<=STEP_HEIGHT or rise<=STEP_HEIGHT or (rise<=reach*.68 and lip<=.23):
    continue
  var edge=sqrt(1.-maxf(0.,level)**2)*reach
  var skin=.16*(1.-smoothstep(.15,.83,level))
  if delta.length()<edge+skin:
   p+=delta.normalized()*(edge+skin-delta.length())
 return p

func landscape():
 ground()
 castle(Vector3(-19,12,-112),1.25)
 castle(Vector3(-62,14,-129),.52)
 castle(Vector3(103,14,61),.94)
 tree(-4.9,-4,1.3)
 tree(6,-13,1.)
 for i in 155:
  var x=rnd(-74,74)
  var z=rnd(-74,74)
  if abs(x-road(z))>5 and Vector2(x,z).length()>13:tree(x,z,rnd(.65,1.52))
 for i in 10500:
  var x=rnd(-65,65)
  var z=rnd(-65,65)
  if i<3200:
   x*=.32
   z*=.32
  if abs(x-road(z))<rnd(1.7,2.4):continue
  var p=floor_at(Vector3(x,0,z))
  if i%67==0:
   var s=rnd(.32,1.4)
   add_rock(p,s,x)
   continue
  var h=rnd(.18,.5)
  for j in 3:
   var angle=x*3.7+z*2.3+j*2.4
   var offset=Vector3(cos(angle),0,sin(angle))*(.095 if j!=1 else 0.)
   var length=h*(1. if j==1 else .63+.19*sin(angle))
   var root=floor_at(p+offset)
   piece(4,root+Vector3.UP*(length*.5-.026),Vector3(.066,length,.066),["77913d","a1b950","b9c762","8ea741"].pick_random(),Vector3(0,angle,0),2)
  if i%5==1:
   piece(2,p+Vector3(0,h,0),Vector3(.19,.13,.19),["fbf8dc","8297ff","ffd042","7163ed"].pick_random(),Vector3.ZERO,2)
 for z in [-17,22,-49]:
  var base=Vector3(road(z)+1.2,height(road(z),z),z)
  for side in [-1,1]:
   var p=base+Vector3(3.75*side,0,0)
   columns.append(p)
   piece(0,p+Vector3.UP*5.42,Vector3(2.,.14,2.32),"c3b4ab",Vector3.ZERO,1)
   piece(0,p+Vector3(side*1.09,5.42,0),Vector3(.54,.14,2.32),"c3b4ab",Vector3.ZERO,1)
   blocks.append([p,1.,true])
   var bed=[-1.5,-.5,0.,.5,.96,1.5,2.03,2.5,2.94,3.5,4.02,4.5,4.97,5.5]
   for j in bed.size()-1:
    var width=2. if bed[j]<.5 or bed[j]>=4.5 else 1.44
    var center=p+Vector3.UP*(bed[j]+bed[j+1])*.5
    piece(0,center,Vector3(width,bed[j+1]-bed[j]-.018,width),"c3b4ab" if j%2 else "b7afad",Vector3.ZERO,1)
   piece(0,p+Vector3(0,3.8,-.721),Vector3(1.12,2.9,.008),"57378c",Vector3.ZERO,1)
   piece(0,p+Vector3(0,4,-.729),Vector3(.47,.47,.008),"ffdd54",Vector3(0,0,.785),1)
  # Gold keystone and inlaid star on each side of the arch.
  for face in [-1,1]:
   var keystone=base+Vector3(0,9.4,.813*face)
   piece(0,keystone,Vector3(.78,.78,.055),"4c417c",Vector3(0,0,PI/4),1)
   for arm in 4:
    piece(0,keystone+Vector3(0,0,.038*face),Vector3(.087,.71 if arm%2==0 else .44,.022),"ffcf56",Vector3(0,0,arm*PI/4),1)
  for j in 17:
   var a=j*PI/16.
   stones.append([base+Vector3(3.75*cos(a),5.65+3.75*sin(a),0),[Vector3(cos(a),sin(a),.54),Vector3(-sin(a),cos(a),.375)],.54*absf(cos(a))+.375*absf(sin(a)),.375*absf(cos(a))+.54*absf(sin(a))])
   piece(0,base+Vector3(3.75*cos(a),5.65+3.75*sin(a),0),Vector3(1.08,.75,1.6),"e3d4c3" if j%2 else "c5b5b3",Vector3(0,0,a),1)
 build_wall()
 for i in 28:
  var v=Vector3(sin(i*2.4),0,cos(i*2.4))*(76.+(i%7))
  if absf(v.x)>17:tree(v.x,v.z,.8+(i%4)*.13)
 route_art.build(self)
 batch()
 lens.material_override.set_shader_parameter("canopy",ImageTexture.create_from_image(canopy_field))
 lens.material_override.set_shader_parameter("gaps",detail_map)
func joint(parent,p):
 var n=Node3D.new()
 parent.add_child(n)
 n.position=p
 return n
func part(parent,k,p,s,c,r=Vector3.ZERO):
 var a=MeshInstance3D.new()
 a.mesh=meshes[k]
 parent.add_child(a)
 a.position=p
 a.scale=s
 a.rotation=r
 var m=StandardMaterial3D.new()
 m.specular_mode=BaseMaterial3D.SPECULAR_DISABLED
 m.albedo_color=Color(c)
 m.roughness=1.
 a.material_override=m
 return a
# Reuse the eight-sided profile for the jacket, sleeves and boots.
func tapered(parent,at,scale3,tint,top,bottom):
 var item=part(parent,1,at,scale3,tint)
 var shape=meshes[1].duplicate()
 shape.top_radius=top
 shape.bottom_radius=bottom
 item.mesh=shape
 return item

const Tailor=preload("res://sastre.gd")
func avatar():
 add_child(hero)

 var gold="ffbf42"
 var skin="efaa79"
 var white="e2ecff"
 torso=joint(hero,Vector3(0,.82,0))
 var chest=joint(torso,Vector3(0,-.82,0))
 Tailor.coat(self,chest)
 part(chest,0,Vector3(0,.92,-.19),Vector3(.092,.092,.032),gold,Vector3(0,0,.785))
 for side in [-1,1]:
  part(chest,0,Vector3(side*.088,1.175,-.17),Vector3(.043,.29,.03),"4574bb",Vector3(0,0,-side*.61))
 wardrobe.original.append(Tailor.fuse(chest,"RosaAstral"))
 setup_cloth(chest)
 head=joint(chest,Vector3(0,1.36,0))
 head.scale=Vector3(.83,.86,.84)
 head.position.y=1.396
 tapered(chest,Vector3(0,1.377,0),Vector3(.187,.147,.178),skin,.51,.6)
 var face_root=joint(head,Vector3(0,-1.36,0))
 Tailor.garment(face_root,[[1.355,.042,.055,skin,-.05],[1.405,.126,.159,skin,-.028],[1.49,.195,.214,skin],[1.56,.216,.213,skin],[1.64,.218,.209,skin],[1.76,.17,.17,skin]])
 wardrobe.original.append(part(face_root,2,Vector3(0,1.67,.04),Vector3(.536,.42,.53),white))
 for i in 17:
  var a=i*TAU/17
  add_lock(face_root,Vector3(.209*sin(a),1.662-.071*maxf(0.,cos(a))+.069*maxf(0.,-cos(a))+rnd(-.05,.05),.213*cos(a)+.045),Vector3(.175,rnd(.31,.44),.17),white if i%3 else "adbde4",Vector3(2.69,a,.63))
 for i in 8:
  add_lock(face_root,Vector3(rnd(-.15,.15),1.83+.024*(i%3),rnd(-.09,.18)),Vector3(.21,.25,.19),white,Vector3(.62,.1,.74))
 portrait_rig.build(self,face_root)
 for s in [-1,1]:
  part(face_root,2,Vector3(.208*s,1.51,-.008),Vector3(.066,.103,.057),skin)
  part(face_root,2,Vector3(.222*s,1.462,-.016),Vector3.ONE*.029,gold)
  var leg=joint(hero,Vector3(.124*s,.82,0))
  var knee=joint(leg,Vector3(0,-.37,0))
  var arm=joint(chest,Vector3(.275*s,1.227,0))
  arm.rotation.z=s*.15
  var elbow=joint(arm,Vector3(0,-.29,0))
  elbow.rotation.x=.44
  var ankle=joint(knee,Vector3(0,-.37,0))
  limbs.append([leg,knee,arm,s,ankle,elbow,0.])
  Tailor.pants(leg)
  part(knee,2,Vector3(0,-.007,-.021),Vector3(.18,.19,.19),"303770")
  Tailor.garment(knee,[[-.327,.071,.074,"232444"],[-.225,.083,.086,"242746"],[-.132,.093,.104,"393d68",.012],[-.062,.088,.09,"30355e"],[.008,.086,.092,"2d3059"]])
  starter[1].append(Tailor.garment(knee,[[-.415,.101,.108,"231727"],[-.39,.109,.114,"392336"],[-.373,.108,.112,"d89142"],[-.33,.092,.097,"6d3941"],[-.302,.104,.11,"392136"],[-.28,.101,.104,"c58347"],[-.2,.106,.114,"64343a"],[-.168,.109,.112,"23172c"]]))
  starter[1].append(part(knee,1,Vector3(0,-.214,0),Vector3(.22,.045,.225),gold))
  starter[1].append(Tailor.shoe(self,ankle))
  Tailor.sleeve(arm)
  part(arm,0,Vector3(.119*s,-.03,0),Vector3(.018,.056,.056),gold,Vector3(.785,0,0))
  Tailor.garment(arm,[[-.318,.064,.061,skin],[-.266,.071,.072,skin,-.005],[-.219,.074,.081,skin],[-.174,.081,.086,"e7a174"],[-.139,.072,.08,"c4805e"]])
  wardrobe.original.append(Tailor.fuse(arm,"Manga"))
  starter[0].append(Tailor.garment(elbow,[[-.245,.067,.067,"1a1936"],[-.217,.073,.075,"452644"],[-.168,.078,.082,"393262"],[-.155,.079,.083,"ecad47"],[-.087,.085,.087,"302540"],[-.064,.088,.09,"ffcc60"],[-.059,.064,.067,"241937"]]))
  part(elbow,2,Vector3(0,0,0),Vector3(.147,.151,.152),skin)
  starter[0].append(part(elbow,1,Vector3(0,-.219,0),Vector3(.153,.022,.154),"66f6ff"))
  starter[0].append(Tailor.fist(self,elbow,s))
 wardrobe.bind(self,chest,face_root)
var torso:Node3D
var velocity=Vector3.ZERO
var bank=0.
var lift=0.
var vertical=0.
var landing=0.
var impact=0.
var air_pose=0.
var dash_time=0.
var cooldown=0.
var dash_flash=0.
var air_jump=false
var boost_time=0.
const BOOST_SPEED=4.2
const STEP_HEIGHT=.30
var dash_dir=Vector3.ZERO
var jump_requested=false
var dash_requested=false

var head:Node3D
var locks=[]
var portrait_rig=preload("res://retrato.gd").new()
var hair_bend=Vector2.ZERO
var hair_rate=Vector2.ZERO
var last_velocity=Vector3.ZERO
var acceleration=Vector3.ZERO
var cloth=ImmediateMesh.new()
var fabric=StandardMaterial3D.new()
var previous=[]
var collar:Node3D
const LINKS=10
const LENGTH=.083

func setup_cloth(chest):
 collar=joint(chest,Vector3(-.132,1.32,.206))
 var ribbon=MeshInstance3D.new()
 ribbon.mesh=cloth
 wardrobe.original.append(ribbon)
 fabric.vertex_color_use_as_albedo=true
 fabric.cull_mode=BaseMaterial3D.CULL_DISABLED
 fabric.roughness=1.
 fabric.specular_mode=BaseMaterial3D.SPECULAR_DISABLED
 add_child(ribbon)

func add_lock(parent,pos,scale3,color,angles):
 # Pivot each tuft at its root instead of spinning around its centre.
 var axis=Basis.from_euler(angles).y
 var arm=axis*scale3.y*.34
 var pivot=joint(parent,pos-arm)
 Tailor.lock_mesh(pivot,arm,scale3,angles,color)
 locks.append(pivot)

func secondary(step,motion,turn):
 wardrobe.animate(t,speed)
 portrait_rig.pose(t,step,1. if combat.stage>=0 or duel.defending else .64 if route>=0 or duel.active else speed*.27,clampf(duel.hurt/.21,0.,1.),speed)
 var a=(motion-last_velocity)/step
 acceleration=acceleration.lerp(a.limit_length(55.),1.-exp(-16.*step))
 last_velocity=motion
 var local=hero.basis.transposed()*acceleration
 var target=Vector2(-local.z*.006-speed*.13,local.x*.006+turn*.12).limit_length(.38)
 var count=ceili(step*90.)
 var dt=step/count
 for j in count:
  hair_rate+=((target-hair_bend)*235.-hair_rate*19.)*dt
  hair_bend+=hair_rate*dt
 var breeze=.023+.048*speed
 for i in locks.size():
  var phase=t*(4.1+(i%5)*.37)+i*2.4
  var response=.68+(i%7)*.078
  locks[i].rotation=Vector3(hair_bend.x*response+sin(phase)*breeze,0,hair_bend.y*response+cos(phase*.93)*breeze)
 var anchor=collar.global_position
 var rear=torso.global_basis.z if combat.stage>=0 else hero.basis.z
 var right=hero.basis.x
 if scarf.is_empty() or scarf[0].distance_to(anchor)>1.3:
  scarf.clear()
  previous.clear()
  for i in LINKS+1:
   var point=anchor+(Vector3.DOWN*.94+rear*.34)*i*LENGTH
   scarf.append(point)
   previous.append(point)
 # World-space Verlet chain. Interpolate the moving attachment between substeps.
 var start:Vector3=scarf[0]
 var wind=right*(sin(t*2.4)*.52-.64-speed*.86)+rear*(.48+speed*speed*1.8)
 for j in count:
  scarf[0]=start.lerp(anchor,float(j+1)/count)
  for i in range(1,LINKS+1):
   var point:Vector3=scarf[i]
   var drift=(point-previous[i])/maxf(.001,cloth_dt)
   previous[i]=point
   var force=Vector3.DOWN*9.81+wind*3.4+right*sin(t*7.-i*.63)*speed*2.7
   scarf[i]=point+drift.limit_length(17.)*exp(-4.6*dt)*dt+force*dt*dt
  cloth_dt=dt
  for pass_id in 5:
   for i in range(1,LINKS+1):
    var gap:Vector3=scarf[i]-scarf[i-1]
    var correction=gap-gap.normalized()*LENGTH
    if i>1:
     scarf[i-1]+=correction*.5
     correction*=.5
    scarf[i]-=correction
    # Keep the cloth clear of the back and the hair.
    var offset:Vector3=scarf[i]-scarf[0]
    var clearance=minf(.064,i*.023)+maxf(0.,offset.y)*.65
    scarf[i]+=rear*maxf(0.,clearance-offset.dot(rear))
  for i in range(1,LINKS+1):
   scarf[i]=scarf[i-1]+(scarf[i]-scarf[i-1]).normalized()*LENGTH
 draw_cloth(right)

const FABRIC_TONES=[Color("88142e"),Color("da2037"),Color("f33237"),Color("a51931")]
var cloth_dt=1./90.
func draw_cloth(right:Vector3):
 cloth.clear_surfaces()
 cloth.surface_begin(Mesh.PRIMITIVE_TRIANGLES,fabric)
 var last_edge=right
 var prev_normal=Vector3.BACK
 for i in LINKS+1:
  var tangent:Vector3=(scarf[mini(i+1,LINKS)]-scarf[maxi(i-1,0)]).normalized()
  var edge=right.slide(tangent).normalized()
  if edge.length_squared()<.5:edge=last_edge
  edge=edge.rotated(tangent,.16*sin(i*.49-t*3.)*i/LINKS)
  var normal=edge.cross(tangent).normalized()
  if i>0:
   for strip in 2:
    if strip and i>8:continue
    var prev=last_edge*(.032 if strip else .041)
    var next=edge*(.032 if strip else .041)
    var a=scarf[i-1]-prev*2.
    var b=scarf[i]-next*2.
    if strip:
     var u=i*.1
     a+=Vector3.UP*(u-.1)*(.13+.057*sin(t*5.-(u-.1)*3.))-last_edge*(.051+(u-.1)*.16)
     b+=Vector3.UP*u*(.13+.057*sin(t*5.-u*3.))-edge*(.051+u*.16)
    for lane in 4:
     var pattern=i>=7-strip*2 and (i+lane)%2==0
     cloth.surface_set_color(Color("ffbd51") if pattern else FABRIC_TONES[lane])
     cloth.surface_set_normal(prev_normal)
     cloth.surface_add_vertex(a)
     a+=prev
     cloth.surface_add_vertex(a)
     cloth.surface_set_normal(normal)
     cloth.surface_add_vertex(b)
     cloth.surface_add_vertex(b)
     cloth.surface_set_normal(prev_normal)
     cloth.surface_add_vertex(a)
     cloth.surface_set_normal(normal)
     b+=next
     cloth.surface_add_vertex(b)
  prev_normal=normal
  last_edge=edge
 cloth.surface_end()

# The +Z faces carry real, finite ledges. Other faces remain solid.
var routes=[]
var wall=Vector3.ZERO
var route=-1
var grip_requested=false
var grip_row=0
var next_row=0
var progress=1.
var grab_start=Vector3.ZERO
var grab_yaw=0.
var crossing=0.
var mantle=false
var follow_height=0.
var departure=0.
const HANG=1.49
const GAP=.365

var contacts=[]
var dust=SurfaceTool.new()
var stone=SurfaceTool.new()
var marks=RandomNumberGenerator.new()
var targets=[]
var planted=[]


func triangle(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,color:Color):
 st.set_color(color)
 st.set_normal(Vector3.BACK)
 st.add_vertex(a)
 st.add_vertex(b)
 st.add_vertex(c)

func quad(st,a,b,c,d,color):
 triangle(st,a,b,c,color)
 triangle(st,a,c,d,color)

func finish_faces(st,transparent):
 var mesh=MeshInstance3D.new()
 mesh.mesh=st.commit()
 var mat3=StandardMaterial3D.new()
 mat3.vertex_color_use_as_albedo=true
 mat3.cull_mode=BaseMaterial3D.CULL_DISABLED
 mat3.roughness=1.
 if transparent:
  mat3.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  mat3.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 mesh.material_override=mat3 if transparent else mat(0.,true)
 if not transparent:mesh.material_override.set_shader_parameter("cliff",true)
 add_child(mesh)

func chalk(point:Vector3,angle:float):
 # Feathered, broken fingertip prints on the face immediately below the lip.
 for i in 12:
  var cx=marks.randf_range(-.047,.047)
  var at=point+Vector3(cx,angle*cx-marks.randf_range(.017,.046),.003)
  var rx=marks.randf_range(.005,.016)
  var ry=marks.randf_range(.005,.021)
  var opacity=marks.randf_range(.045,.15)
  for k in 6:
   for j in [k,k+1,-1]:
    var a=j*TAU/6.
    dust.set_color(Color(1.,.99,.96,opacity if j<0 else 0.))
    dust.add_vertex(at if j<0 else at+Vector3(rx*cos(a),ry*sin(a),0))

func fissure(p:Vector3,x0:float,x1:float,low:float,high:float,tone:Color):
 # Cut a tapered recess through the front face. The backing is 4 cm deeper.
 var slope=marks.randf_range(-.25,.25)
 var radius=marks.randf_range(.044,.059)
 var prior=[]
 for j in 9:
  var t=(j-1)/6.
  var x=x0 if j==0 else x1 if j==8 else p.x+radius*(2*t-1)
  var y=p.y if j==0 or j==8 else p.y+(x-p.x)*slope+marks.randf_range(-.004,.004)
  var depth=0. if j<=1 or j>=7 else marks.randf_range(.013,.025)
  var col=[Vector3(x,low,p.z),Vector3(x,y-depth,p.z),Vector3(x,y,p.z),Vector3(x,high,p.z)]
  if j>0:
   for k in [0,2]:quad(stone,prior[k],col[k],col[k+1],prior[k+1],tone)
   if j>=2 and j<=7:
    for k in [1,2]:
     quad(stone,prior[k],col[k],col[k]+Vector3.FORWARD*.04,prior[k]+Vector3.FORWARD*.04,Color("74677b"))
  prior=col
 chalk(p,slope)

func add_route(origin:Vector3,is_wall:bool):
 var pairs=[]
 var rows=[]
 var start=height(origin.x,origin.z+1.32)
 var levels=[]
 if is_wall:
  for y in [.55,1.02,1.46,1.83,2.24,2.63,3.04,3.43,3.78,4.19,4.6]:
   levels.append(start+y)
  levels.append(origin.y+5.)
 else:
  # Only actual bed joints, including the narrower courses of the shaft.
  for y in [-.5,0.,.5,.96,1.5,2.03,2.5,2.94,3.5,4.02,4.5,4.97,5.49]:
   levels.append(origin.y+y)
 var face=origin.z+(.90 if is_wall else 1.)
 for i in levels.size():
  var pair=[]
  var last=i==levels.size()-1
  var drift=[-.22,-.13,.02,.26,.43,.31,.05,-.21,-.34,-.16,.09,.21][i] if is_wall else .026*sin(i*1.51)
  for s in [-1,1]:
   var y=levels[i]
   var x=origin.x+drift+s*(marks.randf_range(.18,.32) if is_wall else marks.randf_range(.205,.26))
   var z=face
   if is_wall:
    if not last:y+=marks.randf_range(-.115,.115)
   elif y>origin.y+.51 and y<origin.y+4.49:z=origin.z+.72
   var pt=Vector3(x,y,z)
   pair.append(pt)
   if is_wall and not last:
    var left=origin.x-2.40 if s<0 else origin.x+drift
    var right=origin.x+drift if s<0 else origin.x+2.4
    var low=origin.y-1. if i==0 else (levels[i-1]+levels[i])*.5
    var high=levels[-1] if i==levels.size()-2 else (levels[i]+levels[i+1])*.5
    fissure(pt,left,right,low,high,Color("978da1"))
   elif y>start-.05:chalk(pt,0.)
  pairs.append(pair)
  if i>=2:
   rows.append(Vector3(origin.x+(drift if is_wall else 0.),levels[i],face))
 var poses=[]
 for i in range(levels.size()-rows.size(),levels.size()):
  var pose=[]
  for j in 2:
   var toe:Vector3=pairs[maxi(0,i-3)][j]
   if i==2:toe=Vector3(toe.x, start if is_wall else origin.y-1.,face)
   pose.append(pairs[i][j])
   pose.append(toe)
  poses.append(pose)
 contacts.append(poses)
 routes.append([rows,.17,is_wall])

func build_wall():
 marks.seed=8602
 stone.begin(Mesh.PRIMITIVE_TRIANGLES)
 dust.begin(Mesh.PRIMITIVE_TRIANGLES)
 wall=Vector3(-3.3,height(-3.3,-9.),-9.)
 piece(0,wall+Vector3(0,2.,-.02),Vector3(4.8,6.,1.76),"796f82",Vector3.ZERO,4)
 piece(0,wall+Vector3(0,4.977,0),Vector3(4.8,.046,1.8),"978da1",Vector3.ZERO,4)
 add_route(wall,true)
 for c in columns:add_route(c,false)
 finish_faces(stone,false)
 finish_faces(dust,true)

func deck(p:Vector3,y:float):
 if feet_y>=wall.y+4.99 and absf(p.x-wall.x)<=2.4 and absf(p.z-wall.z)<=.90:
  y=maxf(y,wall.y+5.)
 for c in columns:
  if feet_y>=c.y+5.48 and absf(p.x-c.x)<=1.36 and absf(p.z-c.z)<=1.16:y=maxf(y,c.y+5.49)
 if feet_y>2. and absf(p.x)<10.:y=maxf(y,arch_floor(p,feet_y))
 return route_art.floor_level(p,feet_y,y)

func wall_collision(p:Vector3,feet:float):
 if feet>=wall.y+4.999:return p
 var d=p-wall
 if absf(d.x)<2.68 and absf(d.z)<1.18:
  if 2.68-absf(d.x)<1.18-absf(d.z):p.x=wall.x+signf(d.x)*2.68
  else:p.z=wall.z+signf(d.z)*1.18
 return p

# Perimeter coordinate, two units per face. Keep it continuous through corners.
var ring=0.
var traverse=0.
func rim(u:float):
 var face=floorf((u+1.)*.5)
 return Vector3(u-face*2.,0,1).rotated(Vector3.UP,face*PI*.5)

func heading(u:float):
 var sector=floorf(u*.5)
 return (sector+smoothstep(.59,1.41,u-sector*2.))*PI*.5

func perimeter(d:Vector3):
 var face=roundf(atan2(d.x,d.z)/(PI*.5))
 var local=d.rotated(Vector3.UP,-face*PI*.5)
 return face*2.+clampf(local.x/maxf(.01,local.z),-1.,1.)

func available_grip():
 if duel.active:return -1
 if route>=0 or departure>0. or dash_time>0.:return -1
 if arch_entry()>=0:return routes.size()+1
 if route_art.nearest(hero.position)>=0:return routes.size()
 for i in routes.size():
  var rows=routes[i][0]
  if i>0:
   var d=hero.position-columns[i-1]
   var radius=maxf(absf(d.x),absf(d.z))
   if radius>=.715 and radius<=1.64 and d.y<4.49 and d.y> -1.45:return i
   continue
  var dz=hero.position.z-rows[0].z
  if dz<-.025 or dz>.64 or feet_y>=rows[-1].y-1.:continue
  for rung in rows:
   if absf(hero.position.x-rung.x)<=routes[i][1]+.34 and absf(feet_y+HANG-rung.y)<.46:
    return i
 return -1

func grab(i):
 route=i
 stop_motion()
 vertical=0.
 air_jump=false
 boost_time=0.
 grab_start=hero.position
 grab_yaw=hero.rotation.y
 traverse=0.
 if i==routes.size()+1:
  arch_index=arch_entry()
  vault_until=0.
  arch_step=0.
  arch_lane=hero.position.z-columns[arch_index].z
  mantle=false
  return
 if i==routes.size():
  route_art.begin(self,route_art.nearest(hero.position))
  mantle=false
  return
 ring=perimeter(hero.position-columns[i-1]) if i else 0.
 var best=INF
 for j in routes[i][0].size():
  var hold=routes[i][0][j]
  var error=absf(hold.y-feet_y-HANG)
  if (i>0 or absf(hold.x-hero.position.x)<=routes[i][1]+.34) and error<best:
   best=error
   grip_row=j
 next_row=grip_row
 crossing=0.
 progress=0.
 mantle=false

func release_grip(push):
 if route==routes.size()+1:
  torso.position=Vector3.UP*.82
  torso.rotation=Vector3.ZERO
  for l in limbs:l[0].position=Vector3(.124*l[3],.08+2.*leg_segment,0.)
 leaping=false
 route=-1
 mantle=false
 departure=.35
 jump_requested=false
 dash_requested=false
 vertical=-.35
 velocity=hero.basis.z*.5
 air_jump=false
 lift=maxf(.01,feet_y-support_y)
 for limb in limbs:
  limb[0].rotation=Vector3.ZERO
  limb[2].rotation=Vector3(0.,0.,limb[3]*.15)
  limb[4].rotation=Vector3.ZERO

# Place the end of a two-bone chain on the contact, with the joint bending
# towards a pole outside the torso. Legs and arms hinge in opposite directions.
func solve_pair(root:Node3D,hinge:Node3D,end:Vector3,pole:Vector3,leg:bool):
 var delta=end-root.global_position
 var axis=delta.normalized()
 var first=leg_segment if leg else .29
 var second=leg_segment if leg else .295
 var span=clampf(delta.length(),.02,first+second-.00001)
 var cosine=clampf((span*span+first*first-second*second)/(2.*first*span),-1.,1.)
 var bend_dir=pole.slide(axis).normalized()
 var upper=axis*cosine+bend_dir*sqrt(maxf(0.,1.-cosine*cosine))
 var normal=axis.cross(bend_dir).normalized()*(1. if leg else -1.)
 var local_y=-upper
 root.global_basis=Basis(normal,local_y,normal.cross(local_y)).orthonormalized()
 hinge.rotation.x=(-1. if leg else 1.)*acos(clampf((span*span-first*first-second*second)/(2.*first*second),-1.,1.))

# Only the two vertical caps of the normalized stick can change holds.
const CLIMB_EDGE=.94
func climb(axis:Vector2,step:float):
 var vertical_intent=signf(axis.y) if absf(axis.y)>=CLIMB_EDGE else 0.
 if not mantle and dash_requested:
  release_grip(false)
  return
 if route==routes.size()+1:
  climb_arch(axis,step)
  return
 if leaping or (not mantle and jump_requested):
  wall_leap(step)
  return
 if route==routes.size():
  var origin=hero.position
  route_art.climb(self,axis,step)
  secondary(step,(hero.position-origin)/step,0.)
  return
 var rows=routes[route][0]
 var limit=routes[route][1]
 var prev=hero.position
 jump_requested=false
 dash_requested=false
 if progress>=1.:
  grip_row=next_row
  ring+=traverse
  traverse=0.
  if route==0:crossing=clampf(crossing+axis.x*step*1.14,-limit,limit)
  if route and absf(axis.x)>maxf(.36,absf(axis.y)):
   traverse=signf(axis.x)*(.28 if rows[grip_row].y-columns[route-1].y>4.4 else .36)
   progress=0.
  elif vertical_intent!=0.:
   next_row=grip_row-int(vertical_intent)
   if next_row<0 or (route and vertical_intent>0. and rows[next_row].y-HANG<height(prev.x,prev.z)-.23):
    release_grip(false)
    return
   mantle=next_row==rows.size()
   if mantle:next_row=grip_row
   progress=0.
 var lateral=traverse!=0.
 var mounting=grip_row==next_row and not mantle and not lateral
 if not mounting and not mantle and vertical_intent*(next_row-grip_row)>0.:
  var swap=next_row
  next_row=grip_row
  grip_row=swap
  progress=1.-progress
 if not mounting:crossing=move_toward(crossing,0.,step*.56)
 var prior_phase=progress
 var duration=.326 if lateral else .30 if mounting else .78 if mantle else .82
 progress=minf(1.,progress+step/duration)
 if progress>.99999:progress=1.
 var low=mini(grip_row,next_row)
 var high=maxi(grip_row,next_row)
 var phase=progress if next_row>=grip_row else 1.-progress
 var sign_side=1. if low%2==0 else -1.
 var lead=2 if sign_side>0 else 0
 var order=[3-lead,lead+1,lead,2-lead]
 if lateral:order=[2,3,0,1] if traverse>0. else [0,1,2,3]
 var shift=0. if mounting or mantle or lateral else sin(phase*PI)
 var transfer=smoothstep(.18,.82,phase)
 var a:Vector3=rows[low]
 var b:Vector3=rows[high]
 var top:Vector3=rows[-1]
 var mid=a.lerp(b,transfer)
 var stretch=smoothstep(.23,.48,phase)-smoothstep(.55,.79,phase)
 var tuck=sin(PI*smoothstep(.0,.42,phase))
 var effort=(.025*stretch-.060*tuck)*shift+.036*smoothstep(.22,.6,phase)*(1.-smoothstep(.76,1.,phase))
 if lateral:
  effort=-.026*sin(phase*PI)
  tuck=0.
  stretch=0.
 var travel=ring+traverse*phase
 var angle=heading(travel)
 var frame=Basis(Vector3.UP,angle)
 var center=columns[route-1] if route else wall
 var foot_arc=[0.,0.]
 var drift=0.
 targets.clear()
 planted.clear()
 for k in 4:
  var slot=order.find(k)
  var u=clampf(phase*4.-slot,0.,1.)
  var contact:Vector3=contacts[route][low][k].lerp(contacts[route][high][k],smoothstep(0.,1.,u))
  var changed=contacts[route][low][k]!=contacts[route][high][k]
  var arc=sin(PI*u) if changed or lateral else 0.
  drift+=contact.x*.25
  if route:
   var radius=contact.z-center.z
   var along=ring+traverse*smoothstep(0.,1.,u)+(contact.x-center.x)/radius
   contact=center+rim(along)*radius+Vector3.UP*(contact.y-center.y)
   var side_out=-1. if route%2 else 1.
   var lip_factor=smoothstep(4.05,4.52,mid.y-center.y)
   contact.x+=side_out*.36*lip_factor*smoothstep(.62,.95,side_out*rim(along).x)
   contact.z+=signf(contact.z-center.z)*.16*lip_factor*smoothstep(.62,.95,absf(rim(along).z))
   if k%2:contact.y=maxf(contact.y,height(contact.x,contact.z))
  if k%2:foot_arc[k/2]=arc
  contact+=frame*Vector3(signf(k-1.5)*.032*arc,0.,arc*(.069 if k%2 else .06))
  targets.append(contact)
  planted.append(arc<.0001)
 var side_push=-sign_side*sin(phase*TAU)*.082*shift
 var hip_x=drift+side_push+crossing
 var front=mid.z
 if not routes[route][2]:
  var c=columns[route-1]
  var lip=smoothstep(3.95,4.48,mid.y-c.y)
  front-=.27*smoothstep(.6,1.4,mid.y-c.y)*(1.-lip)+.09*lip*(1.-smoothstep(4.6,5.49,mid.y-c.y))
 var body=Vector3(hip_x,mid.y-HANG+effort,front+GAP+.015*tuck-.044*stretch)
 var stand=0.
 if mantle:
  stand=smoothstep(.36,1.,progress)
  body.y=top.y-HANG*(1.-smoothstep(0.,.78,progress))
  body.z=top.z+lerpf(GAP,-.13 if route!=0 else -.41,smoothstep(.76 if route else .57,1.,progress))
  body.x=lerpf(hip_x,top.x,stand)
 if route:
  var offset=body.z-front
  var corner=1.-absf(fposmod(travel,2.)-1.)
  body=center+rim(travel)*(front-center.z)+frame*Vector3(body.x-center.x,body.y-center.y,offset-.09*smoothstep(.6,1.,corner)*(1.-stand))
  if mantle:
   var side_z=1. if body.z>=center.z else -1.
   var outward=-1. if route%2 else 1.
   if (body.x-center.x)*outward>.72 and absf(body.z-center.z)<.84:
    body.x=lerpf(body.x,center.x+outward*1.08,smoothstep(.76,1.,progress))
   else:body.z=lerpf(body.z,center.z+side_z*1.085,smoothstep(.76,1.,progress))
  var edge=smoothstep(4.05,4.52,mid.y-center.y)*(1.-smoothstep(.76,1.,progress) if mantle else 1.)
  var outward_sign=-1. if route%2 else 1.
  body.x+=outward_sign*.36*edge*smoothstep(.62,.95,outward_sign*rim(travel).x)
  body.z+=signf(body.z-center.z)*.16*edge*smoothstep(.62,.95,absf(rim(travel).z))
  if lateral:yaw+=angle-heading(ring+traverse*prior_phase)
 if mounting:
  body=grab_start.lerp(body,smoothstep(0.,1.,progress))
 hero.position=body
 hero.rotation.y=lerp_angle(grab_yaw,angle,smoothstep(0.,1.,progress)) if mounting else angle
 feet_y=body.y
 local_rocks(body)
 support_y=surface(body)
 lift=maxf(0.,feet_y-support_y)
 var twist=sign_side*sin(phase*TAU)*shift
 torso.position.z=0.
 torso.position.y=.82
 torso.position.x=0.
 torso.rotation=Vector3(-.12-.12*tuck-.21*sin(PI*progress)*float(mantle),-.24*twist,-.12*twist)*(1.-stand)
 head.rotation=Vector3(.32-.09*tuck,.24*twist,.06*twist)*(1.-stand)
 # Fit the hips to the overlapping reach of both arms and both legs.
 if not mantle:
  # Each fixed point limits the pelvis to a sphere. Project back into
  # their intersection, including the depth change across a corner.
  var centers=[]
  for j in 2:
   centers.append(targets[2*j]+frame*Vector3(0.,-.012,.048)-(limbs[j][2].global_position-body))
   centers.append(targets[2*j+1]+frame*Vector3(-limbs[j][3]*.124,-(leg_segment*2.-.001),.203))
  var fit=body
  for iteration in 24:
   var before=fit
   for k in 4:
    var delta:Vector3=fit-centers[k]
    var reach=leg_segment*2.-.002 if k%2 else .583
    if delta.length_squared()>reach*reach:
     fit=centers[k]+delta.normalized()*reach
   if before.distance_squared_to(fit)<.00000001:break
  body=body.lerp(fit,smoothstep(0.,1.,progress) if mounting else 1.)
  hero.position=body
  feet_y=body.y
  lift=maxf(0.,feet_y-support_y)
 for j in 2:
  var limb=limbs[j]
  var side=limb[3]
  var arm=limb[2]
  var leg=limb[0]
  leg.position=Vector3(.124*side,.08+2.*leg_segment,0.)
  var palm=targets[2*j]+frame*Vector3(0.,-.012,.048)
  var ankle=targets[2*j+1]+frame*Vector3(0.,.081,.203)
  if mantle:
   var knee_up=smoothstep(.08 if j==0 else .30,.58 if j==0 else .84,progress)
   ankle=ankle.lerp(body+frame*Vector3(.19*side,top.y+.1-body.y,.22),knee_up)
  solve_pair(arm,limb[5],palm,frame*Vector3(side*.58,-1.34,.85),false)
  solve_pair(leg,limb[1],ankle,frame*Vector3(side*.99,-.16,-.71),true)
  limb[4].global_basis=frame*Basis(Vector3.RIGHT,-.31*foot_arc[j])
  if mantle:
   arm.quaternion=arm.quaternion.slerp(Quaternion.from_euler(Vector3(-.14,0.,side*.15)),stand)
   limb[5].rotation.x=lerpf(limb[5].rotation.x,.34,stand)
   leg.quaternion=leg.quaternion.slerp(Quaternion(Vector3.RIGHT,.14),stand)
   limb[1].rotation.x=lerpf(limb[1].rotation.x,-.28,stand)
   limb[4].global_basis=frame*Basis(Vector3.RIGHT,-.31*foot_arc[j])
 secondary(step,(body-prev)/step,0.)
 RenderingServer.global_shader_parameter_set("contact_center",Vector4(body.x,support_y,body.z,0.))
 if mantle and progress>=1.:
  release_grip(false)
  lift=0.
  vertical=0.
  velocity=Vector3.ZERO
  landing=.5
  impact=.5

func stop_motion():
 pet.flying=false
 duel.block(false)
 combat.cancel()
 grip_requested=false
 velocity=Vector3.ZERO
 speed=0.
 dash_time=0.
 jump_requested=false
 dash_requested=false

func reset_motion():
 traces.clear()
 if ribbons.get_surface_count():ribbons.clear_surfaces()
 for i in sparks.size():
  spark_age[i]=1.
  sparks[i].visible=false
 if route>=0:release_grip(false)
 departure=0.
 follow_height=0.
 stop_motion()
 scarf.clear()
 last_velocity=Vector3.ZERO
 acceleration=Vector3.ZERO
 hair_bend=Vector2.ZERO
 hair_rate=Vector2.ZERO
 camera_rise=0.
 bank=0.
 lift=0.
 vertical=0.
 landing=0.
 impact=0.
 air_pose=0.
 travel=0.
 cooldown=0.
 dash_flash=0.
 air_jump=false
 boost_time=0.

func dash_ready():
 return cooldown==0. and lift==0. and vertical==0.

func locomotion(move:Vector3,dt:float):
 var step=minf(dt,.05)
 if step<=0:return
 if move.length()<.05:move=Vector3.ZERO
 dash_flash=maxf(0.,dash_flash-step)
 boost_time=maxf(0.,boost_time-step)
 if cooldown>0.:
  cooldown=maxf(0.,cooldown-step)
  if cooldown<.00001:
   cooldown=0.
   dash_flash=.24
 departure=maxf(0.,departure-step)
 if pet.flying and (not pet.allowed() or grip_requested or jump_requested or dash_requested):pet.flying=false
 if grip_requested:
  grip_requested=false
  var candidate=available_grip()
  if candidate>=0:grab(candidate)
 if route>=0:
  climb(Vector2(move.x,move.z).rotated(yaw),step)
  return
 if jump_requested and dash_time<=0:
  if lift==0.:
   vertical=6.5
   air_jump=true
  elif air_jump:
   # Add the same extra height on ascent, or catch a fall with a short hop.
   var rising=maxf(0.,vertical)
   vertical=sqrt(rising*rising+BOOST_SPEED*BOOST_SPEED)
   air_jump=false
   boost_time=.24
 if dash_requested and dash_ready():
  dash_flash=0.
  dash_dir=move.normalized() if move!=Vector3.ZERO else -hero.basis.z
  dash_time=.2
  cooldown=1.
 jump_requested=false
 dash_requested=false
 var prev=hero.position
 var face=move
 combat.prepare(step)
 if combat.nearby() and dash_time<=0. and (combat.locked or combat.stage>=0 or duel.defending):face=combat.offset().normalized()
 var displacement=Vector3.ZERO
 if dash_time>0:
  face=dash_dir
  dash_time=maxf(0.,dash_time-step)
  velocity=dash_dir*(5.+9.*sin(PI*dash_time/.2))
  displacement=velocity*step
 else:
  var rate=52. if move==Vector3.ZERO or move.dot(velocity)<0 else 34.
  if departure>.12 and vertical>0.:rate=7.
  var goal=move*5.
  if pet.form>0 and pet.allowed():goal*=pet.SPEED[pet.form]
  if combat.stage>=0:goal*=.26
  if duel.defending:goal*=.32
  var ramp=minf(step,velocity.distance_to(goal)/rate)
  var initial=velocity
  velocity=velocity.move_toward(goal,rate*step)
  displacement=(initial+velocity)*(.5*ramp)+velocity*(step-ramp)
 var turn=0.
 if face!=Vector3.ZERO:
  turn=angle_difference(hero.rotation.y,atan2(-face.x,-face.z))
  hero.rotation.y+=clampf(turn*(1.-exp(-18.*step)),-16.*step,16.*step)
 bank=lerpf(bank,clampf(turn,-.9,.9)*.18,1.-exp(-11.*step))
 # Short substeps keep fast dodges outside tree trunks.
 var p=Vector3(prev.x,0,prev.z)
 local_rocks(p)
 support_y=surface(p)
 if lift==0.:feet_y=support_y
 impact*=exp(-12.*step)
 var count=maxi(1,ceili(displacement.length()/.095))
 if absf(p.z-route_art.inn.z)<6.:count=maxi(count,ceili((absf(vertical)+18.*step)*step/.05))
 var sub=step/count
 for i in count:
  if pet.flying:
   pet.altitude=clampf(pet.altitude+pet.thrust*6.*sub,sole_surface(p)+.45,24.)
   vertical=clampf((pet.altitude-feet_y)*5.,-6.,6.)+9.*sub
  var airborne=pet.flying or lift>0. or vertical>0.
  if airborne:
   feet_y+=vertical*sub-9.*sub*sub
   vertical-=18.*sub
  if displacement!=Vector3.ZERO:
   p=resolve_rocks(p+displacement/count,feet_y)
   for row in blocks:
    if row.size()>2:continue
    var off=p-Vector3(row[0].x,0,row[0].z)
    if off.length()<row[1]+.28:p+=off.normalized()*(row[1]+.28-off.length())
   for c in columns:p=resolve_column(p,c,feet_y)
   p=wall_collision(p,feet_y).limit_length(84)
  p=route_art.collide(self,p,feet_y)
  if feet_y>1. and absf(p.x)<10.:
   var landing_y=arch_floor(p,feet_y+maxf(.0,-vertical*sub))
   if landing_y>feet_y:feet_y=landing_y
   p=arch_collision(p,feet_y)
  if duel.active or (duel.nearby_enemy!=null and absf(feet_y-duel.nearby_enemy.position.y)<1.9):p=duel.limit_position(p)
  support_y=surface(p)
  if feet_y<=support_y or (not airborne and feet_y-support_y<.065):
   if vertical< -1.:impact=clampf(-vertical/6.5,0.,1.)
   feet_y=support_y
   air_jump=false
   boost_time=0.
   vertical=0.
  lift=maxf(0.,feet_y-support_y)
 var distance=Vector2(p.x-prev.x,p.z-prev.z).length()
 speed=lerpf(speed,minf(1.,distance/(step*5.)),1.-exp(-22.*step))
 # Compress over several frames, then let the legs recover.
 landing=lerpf(landing,impact,1.-exp(-30.*step))
 air_pose=lerpf(air_pose,smoothstep(0.,.32,lift),1.-exp(-26.*step))
 var air=air_pose
 var kick=sin(PI*boost_time/.24)
 var run=smoothstep(.34,.78,speed)
 var moving=smoothstep(0.,.21,speed)
 # One cycle spans two steps. The loaded foot travels backwards at ground speed.
 var cycle=lerpf(lerpf(.52,1.22,smoothstep(0.,.36,speed)),2.65,run)
 var stance=lerpf(.60,.265,run)
 travel=fposmod(travel+minf(distance,5.*step)/cycle*(1.-air),1.)
 var h=support_y
 var rhythm=TAU*(travel-stance*.5)
 var shift=cos(rhythm)
 var weight=moving*(1.-air)
 var bounce=cos(2.*TAU*(travel-stance*.5))
 var bob=lerpf(.015*bounce,-.036*bounce,run)
 var base_y=h+.049+lift+.029*(1.-moving)*(1.-air)+weight*(bob-.029-.03*run)-landing*.105
 # Lower the hips with the soles so neither leg is forced beyond its reach.
 var low=minf(sole_surface(p+hero.basis.x*.124),sole_surface(p-hero.basis.x*.124))
 var correction=clampf(low-h,-.115,.045)*(1.-moving)
 hero.position=Vector3(p.x,base_y+(BOOT_HEIGHT-.164+correction)*(1.-air),p.z)
 RenderingServer.global_shader_parameter_set("contact_center",Vector4(p.x,h,p.z,1.-.6*clampf(lift/1.7,0.,1.)))
 var swing_wave=-sin(rhythm-.09)*weight
 var sprint=run*weight
 var drive=clampf(-acceleration.dot(hero.basis.z)*.0028,-.095,.095)
 var sway=shift*weight*lerpf(.028,.012,run)
 var rest=(1.-moving)*(1.-air)*(1.-combat.guard) if dash_time<=0. and not duel.active else 0.
 var breath=sin(t*2.35+.24*sin(t*.71))*rest
 var lean=rest*tanh(1.7*sin(t*1.12+.32*sin(t*.54)))
 torso.position.z=0.
 torso.position.y=.82
 torso.position.x=sway
 torso.rotation=Vector3(-.255*run-drive+.024*sprint*sin(2.*rhythm)-.28*landing-.23*sin(PI*dash_time/.2)+.012*sin(t*3.),-.218*swing_wave,bank-sway*.85-.036*sprint*shift)
 head.rotation=Vector3(-torso.rotation.x*.64,-torso.rotation.y*.74+clampf(turn*.12,-.19,.19),-torso.rotation.z*.48)
 torso.position+=Vector3(.034*lean,0.,.009*rest+.008*breath)
 torso.rotation+=Vector3(-.043*rest+.022*breath,.103*lean,-.047*lean)
 head.rotation+=Vector3(-.014*breath,.19*rest*sin(t*.85)-.065*lean,.032*lean)
 for l in limbs:
  var side=l[3]
  var phase=fposmod(travel+(.5 if side<0 else 0.),1.)
  var u=clampf((phase-stance)/(1.-stance),0.,1.)
  var arc=sin(PI*u)
  var extent=cycle*stance*.5
  var reach_foot=extent-phase*cycle
  if phase>stance:
   # Match the velocity at toe-off and heel strike.
   reach_foot=lerpf(-extent,extent,smoothstep(0.,1.,u))-cycle*(1.-stance)*u*(1.-u)*(1.-2.*u)*exp(-9.*u*(1.-u))
  var forward=lerpf(reach_foot*moving,side*(.19-.33*kick),air)
  # Bring the heel under the hip before driving the knee forward.
  var recovery=arc*arc*sprint
  forward+=recovery*(.058-.127*cos(PI*u))
  var rise=arc*arc*lerpf(.115,.335,run)*(1.+.44*cos(PI*u))*moving
  var foot=p+hero.basis*Vector3(.124*side,0,-forward)
  var under=sole_surface(foot)
  var toe=sole_surface(foot-hero.basis.z*.19)
  var heel=sole_surface(foot+hero.basis.z*.10)
  var slope=clampf(atan2(toe-heel,.29),-.48,.48)
  var tilt=slope*(1.-air)*(1.-arc*moving)
  l[6]=lerpf(l[6],tilt,1.-exp(-22.*step))
  var contact=maxf(under,maxf(toe-.19*sin(l[6]),heel+.10*sin(l[6])))
  var ankle_floor=contact+BOOT_HEIGHT*cos(l[6])
  if not nearby.is_empty() and air<.95:
   # Place the whole sole against the slope, including its inside edge.
   var pitch_basis=hero.basis*Basis(Vector3.RIGHT,l[6])
   for x in [-.1015,.1015]:
    for z in [-.2055,0.,.1135]:
     var edge=pitch_basis*Vector3(x,-BOOT_HEIGHT,z)
     ankle_floor=maxf(ankle_floor,sole_surface(foot+edge)-edge.y)
  var ankle_y=lerpf(clampf(ankle_floor,h-.14+BOOT_HEIGHT,h+.18+BOOT_HEIGHT)+rise,h+lift+.31+.074*side,air)
  l[0].position.x=.124*side+sway*.5
  l[0].position.y=.08+2.*leg_segment+side*sway*.38
  var down=hero.position.y+l[0].position.y-ankle_y
  var bend=acos(clampf(Vector2(down,forward).length()/(leg_segment*2.),0.,1.))
  var hip=atan2(forward,down)+bend
  l[0].position.z=0.
  l[0].rotation=Vector3(hip,0,0)
  l[1].rotation.x=-2.*bend
  var roll=arc*(.26*cos(PI*(1.-u))-.17)*weight-.43*recovery*(1.-u)
  l[4].rotation=Vector3(2.*bend-hip+roll-.28*air+l[6],0,0)
  l[2].rotation=Vector3(0.,0.,side*(.11+.15*run+.065*sprint*side*swing_wave))
  l[2].rotation.x=-side*swing_wave*lerpf(.32,.85,run)-.14-.35*air*side-.20*landing+.46*kick*side
  l[5].rotation.x=.28+.88*run+.24*air-.22*side*swing_wave+.08*side*shift*sprint
  if wardrobe.index>0:
   # Compensate for trunk lean and let the elbow open on the backswing.
   l[2].rotation.x+=sprint*(.115+.19*side*swing_wave)
   l[2].rotation.z-=side*.085*sprint
   l[5].rotation.x+=sprint*(.205+.09*side*swing_wave-.035*side*shift)
  l[2].rotation.x+=side*(.14*rest+.074*lean)-.034*breath
  l[2].rotation.z+=side*(.051*rest+.024*breath)-.042*lean
  l[5].rotation.x+=.12*rest+.085*side*lean+.03*breath
 combat.animate(step)
 secondary(step,Vector3(p.x-prev.x,0,p.z-prev.z)/step+Vector3.UP*vertical,turn)

func _ready():
 seed(42)
 make_detail()
 rng.seed=1234
 var sphere=SphereMesh.new()
 sphere.radial_segments=8
 sphere.rings=4
 meshes=[BoxMesh.new(),CylinderMesh.new(),sphere,CylinderMesh.new(),QuadMesh.new()]
 for j in [1,3]:
  meshes[j].height=1.
  meshes[j].radial_segments=8 if j==1 else 5
 meshes[3].top_radius=0.
 get_viewport().scaling_3d_scale=clampf(720.0/maxf(1,DisplayServer.window_get_size().y),.48,1.)
 native_scale=get_viewport().scaling_3d_scale
 var sky=Sky.new()
 sky.radiance_size=Sky.RADIANCE_SIZE_32
 var sky_mat=ShaderMaterial.new()
 sky_mat.shader=preload("res://firmamento.gdshader")
 sky_mat.set_shader_parameter("clouds",detail_map)
 sky_mat.set_shader_parameter("solar",Vector3(.32,.44,-.84).normalized())
 sky.sky_material=sky_mat
 var env=Environment.new()
 env.background_mode=Environment.BG_SKY
 env.sky=sky
 env.sky_rotation=Vector3.ZERO
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("e1e6ff")
 env.ambient_light_energy=.79
 cam.environment=env
 cam.fov=57
 cam.far=350
 setup_lens()
 add_child(cam)
 sun=DirectionalLight3D.new()
 sun.rotation_degrees=Vector3(-50,-37,0)
 sun.light_color=Color("ffedcc")
 sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
 sun.shadow_bias=.045
 sun.shadow_normal_bias=.7
 add_child(sun)
 daylight=sky_mat
 heavens.shader=preload("res://firmamento.gdshader")
 heavens.set_shader_parameter("clouds",detail_map)
 build_rock_planes()
 landscape()
 avatar()
 build_pact()
 add_child(combat)
 combat.setup(self)
 duel.setup(self)
 growth.restore(pact_file.get_basename()+"-progreso.cfg")
 pet.w=self
 add_child(pet)
 pet.follow(0.,0.)
 sync_gear()
 duel.life=growth.max_life()
 build_loot()
 drop_rng.randomize()
 var cfg=ConfigFile.new()
 if cfg.load("user://vista.cfg")==OK:
  wardrobe.select(clampi(cfg.get_value("video","aspecto",1),0,5))
  auto_mode=cfg.get_value("video","auto",true)
  dist=clampi(cfg.get_value("video","metros",64),24,120)
 if OS.has_feature("web"):
  if JavaScriptBridge.eval("typeof window.parent.guardianReady === 'function'",true):
   process_mode=Node.PROCESS_MODE_DISABLED
   RenderingServer.frame_post_draw.connect(announce_first_frame,CONNECT_ONE_SHOT)
 hud=preload("res://hud.gd").new()
 add_child(hud)
 photo=preload("res://foto.gd").new()
 add_child(photo)
 update_tiles()
func update_tiles():
 update_meadow()
 meadow_material.set_shader_parameter("cutoff",clampf(dist*.12,4.,8.))
 sun.shadow_enabled=dist>=56
 sun.directional_shadow_max_distance=22. if dist>=112 else 13.
 for row in tiles:
  var d=minf(dist*.42,24.) if row[2]==2 else dist
  row[0].visible=row[1].distance_to(hero.position)<d+11
  row[0].material_override.set_shader_parameter("cutoff",d+11)
func save():
 var cfg=ConfigFile.new()
 cfg.set_value("video","auto",auto_mode)
 cfg.set_value("video","metros",dist)
 cfg.set_value("video","aspecto",wardrobe.index)
 cfg.save("user://vista.cfg")
 high=0
 low=0
 update_tiles()
func benchmark(rate):
 adapt_scale(rate)
 if not auto_mode:return
 low=low+1 if rate<29 or (rate<54 and scale_step==3) else 0
 high=high+1 if rate>=59 else 0
 if low>=3 or high>=7:
  dist=clampi(dist+(-8 if low>=3 else 8),24,120)
  high=0
  low=0
  update_tiles()
func _process(dt):
 if photo.active:return
 if hud.portrait():return
 frames+=1
 timer+=dt
 if timer>=1:
  fps=roundi(frames/timer)
  if not hud.open and t>3:benchmark(fps)
  frames=0
  timer=0
 if hud.open:return
 if not pending_plots.is_empty():
  var job=pending_plots.pop_front()
  if plots.get(job[0])==job[1]:fill_plot(job[0],job[1])
 t+=dt
 update_sky(dt)
 route_art.tick(self,minf(dt,.05))
 glow_gear()
 duel.tick(minf(dt,.05))
 gather(dt)
 var input=(stick+Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))).limit_length()
 var move=Vector3(input.x,0,input.y).rotated(Vector3.UP,yaw)
 if duel.active and duel.over():
  move=Vector3.ZERO
  jump_requested=false
  dash_requested=false
 var travel_start=hero.position
 locomotion(move,dt)
 var journey=hero.position-travel_start
 pet.follow(minf(dt,.05),Vector2(journey.x,journey.z).length() if move!=Vector3.ZERO and dash_time<=0. else 0.)
 if duel.active:
  torso.rotation.x+=.22*sin(PI*duel.hurt/.28)
  if duel.state=="lost":torso.rotation.x-=.72*smoothstep(0.,.4,2.-duel.timer)
 if wardrobe.index>0:wardrobe.hugo.sync(self)
 if duel.active and not duel.field:
  for star in stars:star.visible=false
  if collected==FULL_PACT:update_ribbons(dt)
 else:update_pact(dt)
 var h=height(hero.position.x,hero.position.z)
 # Do not let a rock passing under an airborne player jolt the camera.
 camera_rise=lerpf(camera_rise,feet_y-h,1.-exp(-12.*minf(dt,.05)))
 follow_height=lerpf(follow_height,maxf(0.,feet_y-h-1.25)*.46,1.-exp(-14.*minf(dt,.05)))
 var focus=Vector3(hero.position.x,h+1.36+camera_rise*.62+follow_height,hero.position.z)
 RenderingServer.global_shader_parameter_set("guardian_focus",Vector4(hero.position.x,hero.position.y+.9,hero.position.z,1.))
 if pet.flying:focus.y=maxf(focus.y,hero.position.y+.9)
 if duel.active and combat.locked:
  focus+=combat.offset().limit_length(2.)*.38
  focus.y-=.21
 var back=Vector3(0,sin(pitch),cos(pitch)).rotated(Vector3.UP,yaw)
 # Ease into the obstacle margin before the view is blocked.
 var target=zoom_distance
 var axis=Vector2(back.x,back.z).normalized()
 for row in blocks:
  var rel=Vector2(row[0].x-focus.x,row[0].z-focus.z)
  var along=rel.dot(axis)
  var radius=float(row[1])+.25
  if along<=0 or along>target+radius:continue
  var side=absf(rel.cross(axis))
  if side>=radius+.85:continue
  var entry=(along-sqrt(maxf(0.,radius*radius-side*side)))/cos(pitch)
  var ceiling=row[0].y+(5.5 if row.size()>2 else 2.85 if row[1]<.2 else row[1]*10.)
  if row.size()>2 and row[1]>1.:
   var hit_point=focus+back*maxf(0.,entry)
   ceiling=route_art.inn.y+route_art.roof(hit_point.x-route_art.inn.x)
   if focus.y>route_art.inn.y+route_art.roof(focus.x-route_art.inn.x) and absf(focus.x-route_art.inn.x)<3.8 and absf(focus.z-route_art.inn.z)<4.7:continue
  if focus.y+back.y*maxf(0.,entry)>ceiling+.12:continue
  var weight=(1.-smoothstep(radius,radius+.85,side))*smoothstep(0.,.45,along)
  target=minf(target,lerpf(zoom_distance,clampf(entry,.72,zoom_distance),weight))
 # Follow inward faster than outward, with a speed cap even on a long frame.
 var step=minf(dt,.05)
 if absf(back.z)>.001:
  var face=wall.z-signf(back.z)*1.04
  var hit=(face-focus.z)/back.z
  if hit>0 and hit<target and absf(focus.x+back.x*hit-wall.x)<2.54 and focus.y+back.y*hit<wall.y+5.:
   target=maxf(.72,hit)
 var inward=target<reach
 var zooming=hud.pinch_id>=0 or hud.web_pinching
 var eased=lerpf(reach,target,1.-exp(-step*(28. if zooming else 22. if inward else 7.)))
 reach=move_toward(reach,eased,step*(23. if zooming else 10. if inward else 5.))
 cam.position=focus+back*reach
 local_rocks(cam.position)
 cam.position.y=maxf(cam.position.y,surface(cam.position)+.38)
 cam.look_at(focus)
 update_lens()
 check_time+=dt
 if check_time>.2:
  check_time=0
  update_tiles()

# Optional exploration challenge. Bit positions stay stable across saves.
var pact_file="user://pacto.cfg"
var collected=0
var sites=[]
var stars=[]
var nearest_star=-1
var pact_notice=""
var notice_left=0.
var sparks=[]
var spark_age=[]
var spark_index=0
var spark_clock=0.
const FULL_PACT=31
const SITE_NAMES=["Camino","Muro","Arco cercano","Arco del sur","Arco del norte"]

func load_pact():
 var data=ConfigFile.new()
 collected=0
 if data.load(pact_file)==OK:
  var value=data.get_value("pacto","estrellas",0)
  if value is int and value>=0 and value<=FULL_PACT:collected=value

func star_mesh():
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in 10:
  var a=Vector2.UP.rotated(i*PI/5.)*(.44 if i%2 else 1.)
  var b=Vector2.UP.rotated((i+1)*PI/5.)*(1. if i%2 else .44)
  for side in [-1,1]:
   st.set_color(Color("fff7a4") if i%2 else Color("ffac2d"))
   st.add_vertex(Vector3(a.x,-a.y,0))
   st.add_vertex(Vector3(b.x,-b.y,0))
   st.set_color(Color.WHITE)
   st.add_vertex(Vector3(0,0,.36*side))
 var mesh=st.commit()
 var material=StandardMaterial3D.new()
 material.vertex_color_use_as_albedo=true
 material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 material.cull_mode=BaseMaterial3D.CULL_DISABLED
 mesh.surface_set_material(0,material)
 return mesh

func add_star(mesh):
 var star=MeshInstance3D.new()
 star.mesh=mesh
 star.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 star.visible=false
 add_child(star)
 return star

func build_pact():
 load_pact()
 sites=[floor_at(Vector3(road(-5.),0,-5.)),wall+Vector3(0,5.,.43)]
 for i in [0,3,4]:sites.append(columns[i]+Vector3(0,5.49,.89))
 var mesh=star_mesh()
 for site in sites:stars.append(add_star(mesh))
 setup_ribbons()
 for i in 32:
  sparks.append(add_star(mesh))
  spark_age.append(1.)

func earn_star(i):
 collected|=1<<i
 var data=ConfigFile.new()
 data.set_value("pacto","estrellas",collected)
 var saved=data.save(pact_file)==OK
 notice_left=3.5
 pact_notice="Estrella del "+SITE_NAMES[i]
 if collected==FULL_PACT:pact_notice="¡Pacto sellado! Esquiva con estela dorada"
 if not saved:pact_notice="Estrella obtenida · Sin guardar"

func update_pact(dt):
 notice_left=maxf(0.,notice_left-dt)
 var closest=INF
 nearest_star=-1
 for i in sites.size():
  var star=stars[i]
  if collected & (1<<i):
   star.visible=false
   continue
  var delta:Vector3=sites[i]-hero.position
  var d=delta.length()
  if route<0 and absf(delta.y)<.65 and Vector2(delta.x,delta.z).length()<1.05:
   earn_star(i)
   star.visible=false
   continue
  if d<closest:
   closest=d
   nearest_star=i
  star.visible=d<=dist
  if star.visible:
   star.position=sites[i]+Vector3.UP*(1.12+.09*sin(2.6*t+i))
   star.rotation=Vector3(0,yaw+.48*sin(2.*t+i),.08*sin(t*3.))
   star.scale=Vector3.ONE*(.31+.023*sin(3.*t+i))
 if collected!=FULL_PACT:return
 update_ribbons(dt)

var ribbons=ImmediateMesh.new()
var ribbon_material=StandardMaterial3D.new()
var traces=[]
func setup_ribbons():
 var trail=MeshInstance3D.new()
 trail.mesh=ribbons
 trail.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(trail)
 ribbon_material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 ribbon_material.vertex_color_use_as_albedo=true
 ribbon_material.cull_mode=BaseMaterial3D.CULL_DISABLED
 ribbon_material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 ribbon_material.depth_draw_mode=BaseMaterial3D.DEPTH_DRAW_DISABLED

func update_ribbons(dt):
 for row in traces:row[2]+=dt
 while traces.size()>0 and traces[0][2]>=.46:traces.pop_front()
 spark_clock-=dt
 if dash_time>0.:
  var back=torso.to_global(Vector3(0,.29,.23))
  var right=hero.basis.x
  traces.append([back,right,0.])
  if spark_clock<=0.:
   spark_clock=.019
   for side in [-1,1]:
    spark_index=(spark_index+1)%sparks.size()
    spark_age[spark_index]=0.
    sparks[spark_index].position=back+right*side*(.18+.34*absf(sin(spark_index*2.1)))+Vector3.UP*.39*cos(spark_index*1.7)
 if ribbons.get_surface_count():ribbons.clear_surfaces()
 if traces.size()>1:
  ribbons.surface_begin(Mesh.PRIMITIVE_TRIANGLES,ribbon_material)
  for lane in range(-2,3):
   var prior=[]
   var tint=Color("fff9b0") if lane==0 else Color("ffbf30") if abs(lane)==1 else Color("ff8432")
   for row in traces:
    var age=row[2]/.46
    var fan=sin(age*PI*.86)
    var center=row[0]+row[1]*lane*(.095+fan*.32)+Vector3.UP*(lane*.12+fan*.17*sin(lane+age*7.))
    var width=(.11+.13*fan)*(1.-age)
    var normal=(Vector3.UP+row[1]*.45*lane).normalized()
    var edge=[center-normal*width,center,center+normal*width,1.-age]
    if prior:
     for band in 2:
      for index in [0,1,2,2,1,3]:
       var point=prior if index<2 else edge
       var k=band+index%2
       ribbons.surface_set_color(Color(tint,point[3]*(.96 if k==1 else .04)))
       ribbons.surface_add_vertex(point[k])
    prior=edge
  ribbons.surface_end()
 for i in sparks.size():
  if spark_age[i]>=1.:continue
  spark_age[i]=minf(1.,spark_age[i]+dt/.42)
  var spark=sparks[i]
  spark.visible=spark_age[i]<1.
  spark.position+=dt*(Vector3.UP*.55+hero.basis.x*(1. if i%2 else -1.)*.95)
  spark.rotation=Vector3(0,yaw,spark_age[i]*3.+i)
  spark.scale=Vector3.ONE*maxf(.001,(.13+.09*absf(cos(i)))*(1.-spark_age[i]))

var loot=[]
var loot_text=""
var loot_time=0.

func build_loot():
 for i in 20:
  var gem=i%2==0
  var z=[-4,-7,-13,-20,-22,-29,-32,-34,-43,-46,-53,-60,5,10,16,19,26,29,38,44][i]
  var p=Vector3(road(z)+(.78 if gem else -.78),0,z)
  p.y=sole_surface(p)
  var root=joint(self,p)
  var bit=1<<(i>>1) if gem else 0
  if gem:
   for s in [-1,1]:
    var tip=part(root,3,Vector3(0,.35+s*.14,0),Vector3(.38,.29,.38),"39eaff" if s>0 else "337bea",Vector3(0,0,PI if s<0 else 0.))
    tip.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  else:
   for s in [-1,1]:
    part(root,2,Vector3(.095*s,.14,0),Vector3(.25,.28,.25),"f12950")
    part(root,2,Vector3(.09*s,.31,0),Vector3(.28,.11,.14),"43ac50",Vector3(0,0,s*.49))
  root.visible=false
  loot.append({"node":root,"bit":bit,"ready":0.})

func gather(dt):
 loot_time=maxf(0.,loot_time-dt)
 for item in loot:
  var obj=item.node
  var d=obj.position.distance_squared_to(hero.position)
  obj.visible=d<dist*dist and t>=item.ready and (growth.gems & item.bit)==0
  if not obj.visible:continue
  if item.has("items"):continue
  if item.bit:
   obj.rotation.y=t*1.7
   continue
  if d>1.44 or route>=0 or lift>.1 or (duel.active and (not duel.field or duel.over())):continue
  var heal=mini(12,growth.max_life()-duel.life)
  if heal<=0 or duel.life<=0:continue
  duel.life+=heal
  item.ready=t+90.
  obj.visible=false
  loot_time=2.
  loot_text="Bayas  ·  +%d de vida"%heal

func loot_at(item):
 if (not item.bit and not item.has("items")) or not item.node.visible or route>=0 or lift>.1 or (duel.active and (not duel.field or duel.over())):return null
 var point=item.node.position+Vector3.UP*(.35 if item.bit else .32)
 if point.distance_squared_to(hero.position)>(36. if item.has("items") else 9.) or cam.is_position_behind(point):return null
 return cam.unproject_position(point)

func collect_at(p):
 var selected=null
 var best=52.
 for item in loot:
  var at=loot_at(item)
  if at!=null and p.distance_to(at)<best:
   selected=item
   best=p.distance_to(at)
 if selected==null:return false
 loot_time=2.
 if selected.has("items"):
  growth.deposit(selected.items)
  loot_text=growth.TYPES[selected.items[0]/5]+" · "+growth.GRADES[selected.grade]
  if selected.items.size()>1:loot_text+=" + "+growth.TYPES[selected.items[1]/5]
  loot.erase(selected)
  selected.node.queue_free()
  return true
 growth.gems|=selected.bit
 growth.persist()
 loot_text="Cristal  ·  Crítico %d%%"%growth.chance()
 selected.node.visible=false
 return true

var drop_rng=RandomNumberGenerator.new()

func rarity(roll,boss):
 if boss:return 4 if roll<12 else 3 if roll<45 else 2
 return 4 if roll<1 else 3 if roll<6 else 2 if roll<21 else 1 if roll<51 else 0

func drop_chest(pos,flying,boss):
 var grade=rarity(drop_rng.randi_range(0,99),boss)
 var items=[grade+(5 if flying else 0)]
 if boss or drop_rng.randf()<.35:
  items.append(grade+(10 if drop_rng.randf()<.5 else 15))
 var root=joint(self,Vector3(pos.x,sole_surface(pos),pos.z))
 var tint=growth.TONES[grade]
 part(root,0,Vector3(0,.19,0),Vector3(.65,.38,.46),"422844")
 part(root,0,Vector3(0,.43,0),Vector3(.68,.14,.49),tint)
 for s in [-1,1]:
  part(root,0,Vector3(.23*s,.26,0),Vector3(.062,.52,.51),"f3c477")
  part(root,0,Vector3(0,.31,.248*s),Vector3(.13,.13,.04),tint,Vector3(0,0,PI/4))
 part(root,0,Vector3(0,.77,0),Vector3(.16,.16,.16),tint,Vector3(.61,0,.78)).material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 loot.append({"node":root,"bit":0,"ready":0.,"items":items,"grade":grade})
 loot_text="Botín · "+growth.GRADES[grade]
 loot_time=3.

# Original meshes stay attached, so removing gear restores the exact starter outfit.
var boots=preload("res://botas.gd").new()
var forge=preload("res://forja.gd").new()
var starter=[[],[]]
var armor=[[],[]]
var runes=[[],[]]
var fitted=[-1,-1]

func sync_gear():
 for slot in 2:
  var id=growth.worn[slot]
  if fitted[slot]==id:continue
  fitted[slot]=id
  for mesh in starter[slot]:mesh.visible=id<0
  for root in armor[slot]:
   root.visible=false
   root.queue_free()
  armor[slot].clear()
  runes[slot].clear()
  if id<0:continue
  var grade=id%5
  var tint=growth.TONES[grade]
  for limb in limbs:
   var side=limb[3]
   var socket=joint(limb[5 if slot==0 else 1],Vector3.ZERO)
   armor[slot].append(socket)
   var anchor=socket
   var center=Vector3(0,-.29,0)
   if slot==0:
    var surface_mat=forge.attach(socket,side,grade)
    if grade>=2:runes[0].append(surface_mat)
    if grade>=3:gear_sparks(socket,center,grade,tint)
    continue
   anchor=joint(limb[4],Vector3.ZERO)
   armor[slot].append(anchor)
   var boot_mat=boots.attach(socket,anchor,side,grade)
   if grade>=2:runes[1].append(boot_mat)
   if grade>=3:gear_sparks(anchor,Vector3(0,0,-.046),grade,tint)

func gear_sparks(parent,center,grade,tint):
 var fx=CPUParticles3D.new()
 fx.emitting=false
 fx.amount=24 if grade==4 else 10
 fx.lifetime=.44 if grade==4 else .29
 fx.local_coords=false
 fx.direction=Vector3.UP
 fx.spread=75.
 fx.initial_velocity_min=.19
 fx.initial_velocity_max=.72 if grade==4 else .45
 fx.gravity=Vector3(0,.32,0)
 fx.mesh=meshes[0]
 fx.scale_amount_min=.018
 fx.scale_amount_max=.052 if grade==4 else .037
 fx.scale_amount_curve=Curve.new()
 fx.scale_amount_curve.add_point(Vector2(0,1))
 fx.scale_amount_curve.add_point(Vector2(1,0))
 fx.color_ramp=Gradient.new()
 fx.color_ramp.colors=PackedColorArray([Color.WHITE,Color(tint),Color("ff682e" if grade==4 else "7731ef")])
 fx.color_ramp.offsets=PackedFloat32Array([0.,.48,1.])
 var mat_fx=StandardMaterial3D.new()
 mat_fx.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mat_fx.vertex_color_use_as_albedo=true
 fx.material_override=mat_fx
 fx.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(fx)
 fx.position=center
 fx.emitting=true

func glow_gear():
 for slot in 2:
  if runes[slot].is_empty():continue
  var grade=fitted[slot]%5
  var pulse=(.5+.5*sin(t*(3.+grade)))*.34
  if combat.stage>=0 and combat.kicking==(slot==1):pulse+=.42
  var color=Color(1.+pulse*.42,1.+pulse*.42,1.+pulse*.42,1.)
  for mat_rune in runes[slot]:mat_rune.albedo_color=color

var sun:DirectionalLight3D
var daylight:ShaderMaterial
var heavens=ShaderMaterial.new()
var cycle=0.
var cinematic=false

func update_sky(dt):
 var env=cam.environment
 if auto_mode or dist!=120:
  if cinematic:
   env.sky.sky_material=daylight
   env.sky_rotation=Vector3.ZERO
   env.ambient_light_color=Color("e1e6ff")
   env.ambient_light_energy=.79
   sun.rotation_degrees=Vector3(-50,-37,0)
   sun.light_color=Color("ffedcc")
   sun.light_energy=1.
   RenderingServer.global_shader_parameter_set("solar_path",Vector4.ZERO)
   cinematic=false
  return
 if not cinematic:
  cinematic=true
  env.sky_rotation=Vector3.ZERO
  env.sky.sky_material=heavens
 cycle=fposmod(cycle+dt,1440.)
 var angle=cycle*TAU/1440.+PI*.25
 var dir=Vector3(.32*sin(angle),.9474175*sin(angle),cos(angle)).normalized()
 var day=smoothstep(-.19,.25,dir.y)
 var dusk=1.-smoothstep(0.,.32,absf(dir.y))
 heavens.set_shader_parameter("solar",dir)
 heavens.set_shader_parameter("clock_phase",angle)
 RenderingServer.global_shader_parameter_set("solar_path",Vector4(dir.x,dir.y,dir.z,1.))
 sun.basis=Basis.looking_at(-dir if dir.y>=0. else dir,Vector3.UP)
 sun.light_color=Color("9fbfff").lerp(Color("ffedcf"),day).lerp(Color("ff9652"),dusk)
 sun.light_energy=(.47+.7*day)*smoothstep(0.,.12,absf(dir.y))
 env.ambient_light_color=Color("99acff").lerp(Color("e1e6ff"),day)
 env.ambient_light_energy=.43+.36*day

var native_scale=1.
var scale_step=0
var slow_frames=0
var fast_frames=0

func adapt_scale(rate):
 slow_frames=slow_frames+1 if rate<57 else 0
 fast_frames=fast_frames+1 if rate>=59 else 0
 if slow_frames<2 and fast_frames<10:return
 var target=clampi(scale_step+(1 if slow_frames>=2 else -1),0,3)
 slow_frames=0
 fast_frames=0
 if target==scale_step:return
 scale_step=target
 get_viewport().scaling_3d_scale=native_scale*(1.-scale_step*.06)

func box_out(d:Vector3,x:float,z:float):
 if absf(d.x)<x and absf(d.z)<z:
  if x-absf(d.x)<z-absf(d.z):d.x=x if d.x>=0 else -x
  else:d.z=z if d.z>=0 else -z
 return d

# Slice the rotated masonry blocks with the player's vertical span.
var stones=[]
func arch_collision(p,feet):
 for stone in stones:
  var d=p-stone[0]
  if absf(d.z)>=1.08 or absf(d.x)>1.1:continue
  if absf(d.x)<=stone[2] and feet>=stone_top(stone,d.x)-.003:continue
  var y=feet-stone[0].y
  if y>stone[3] or y+1.87< -stone[3]:continue
  var lo=-stone[2]
  var hi=stone[2]
  for axis in stone[1]:
   if absf(axis.x)<.0001:continue
   var a=axis.y*y
   var b=axis.y*(y+1.87)
   var m=(-axis.z-maxf(a,b))/axis.x
   var n=(axis.z-minf(a,b))/axis.x
   lo=maxf(lo,minf(m,n))
   hi=minf(hi,maxf(m,n))
  var mid=(lo+hi)*.5
  var q=box_out(Vector3(d.x-mid,0,d.z),(hi-lo)*.5+BODY_RADIUS,1.08)
  p.x=stone[0].x+mid+q.x
  p.z=stone[0].z+q.z
 return p

var leaping=false
var launch=Vector3.ZERO
var catch_id=-1
var leap_time=0.
func wall_leap(step):
 if not leaping:
  launch=hero.position
  leap_time=0.
  leaping=true
  catch_id=-1
  if route==routes.size():catch_id=route_art.choose(Vector2.UP,true)
  else:
   var rows=routes[route][0]
   for j in range(grip_row+1,rows.size()):
    var delta=rows[j].y-launch.y-HANG
    if delta>=.68 and delta<=1.39 and (route>0 or absf(rows[j].x-launch.x)<.68):catch_id=j
 jump_requested=false
 dash_requested=false
 leap_time+=step
 var u=minf(1.,leap_time/.39)
 var goal=launch
 if catch_id>=0:
  if route==routes.size():
   var h=route_art.holds[catch_id]
   goal=h[0]+h[1].z*GAP-Vector3.UP*HANG
  else:
   var hold=routes[route][0][catch_id]
   goal.y=hold.y-HANG
   if route==0:goal.x=hold.x
 else:goal.y+=1.29
 hero.position=launch.lerp(goal,smoothstep(0.,1.,u))
 hero.position.y=lerpf(launch.y,goal.y,u*(2.-u))
 feet_y=hero.position.y
 support_y=surface(hero.position)
 lift=maxf(0.,feet_y-support_y)
 for limb in limbs:
  limb[2].rotation=Vector3(2.77,0.,limb[3]*.28)
  limb[5].rotation=Vector3(.25,0.,0.)
  limb[0].rotation=Vector3(.55*sin(PI*u),0.,limb[3]*.19)
  limb[1].rotation=Vector3(-.84*sin(PI*u),0.,0.)
 if u>=1.:
  leaping=false
  if catch_id<0:
   release_grip(false)
   velocity=Vector3.ZERO
   departure=1.
  elif route==routes.size():route_art.begin(self,catch_id)
  else:
   grip_row=catch_id
   next_row=catch_id
   grab_start=hero.position
   grab_yaw=hero.rotation.y
   traverse=0.
   progress=0.

func stone_top(stone,x):
 var top=stone[3]
 for axis in stone[1]:
  if absf(axis.y)>.0001:top=minf(top,(axis.z-signf(axis.y)*axis.x*x)/absf(axis.y))
 return stone[0].y+top

func arch_floor(p,feet):
 var result=-INF
 for stone in stones:
  var d=p-stone[0]
  if absf(d.z)>.8 or absf(d.x)>stone[2]:continue
  var h=stone_top(stone,d.x)
  if feet>=h-.11:result=maxf(result,h)
 return result

var arch_index=0
var arch_step=0.
var arch_lane=0.
var vault_until=0.
func arch_entry():
 for i in columns.size():
  var d=hero.position-columns[i]
  var outside=d.x*(-1. if i%2==0 else 1.)
  if absf(d.y-5.49)<.15 and outside>.78 and outside<1.38 and absf(d.z)<.79:return i
 return -1

func climb_arch(axis,dt):
 var side=-1. if arch_index%2==0 else 1.
 if jump_requested:vault_until=minf(8.,arch_step+2.)
 jump_requested=false
 var vault=vault_until>arch_step
 if axis.y>=CLIMB_EDGE and arch_step<=0.:
  release_grip(false)
  return
 var old=hero.position
 var pace=5. if vault else -signf(axis.y)*1.62 if absf(axis.y)>=CLIMB_EDGE else 0.
 arch_step=clampf(arch_step+dt*pace,0.,8.)
 if arch_step>=vault_until:vault_until=0.
 arch_lane=clampf(arch_lane+axis.x*side*dt,-.49,.49)
 var a=arch_step*PI/16.
 var angle=side*PI*.5
 var mount=smoothstep(0.,.45,arch_step)
 hero.rotation.y=lerp_angle(grab_yaw,angle,mount)
 var up=smoothstep(4.65,7.25,arch_step)
 var yaw_frame=Basis(Vector3.UP,angle)
 var slope=yaw_frame*Basis(Vector3.RIGHT,-a)
 # The pelvis follows the continuous envelope, not the gaps between blocks.
 var base=columns[arch_index]+Vector3(-side*3.75,5.65,arch_lane)+slope.z*4.29
 var p=grab_start.lerp(base+slope.z*.24*(1.-up),mount)
 hero.position=p
 feet_y=p.y
 support_y=surface(p)
 lift=maxf(0.,feet_y-support_y)
 var height_hip=.08+2.*leg_segment
 var pivot=base+slope.y*.64+slope.z*.44
 pivot=pivot.lerp(base+Vector3.UP*height_hip,up)
 var pitch=-(a+.24)*(1.-up)
 torso.rotation=Vector3(pitch,0,0)
 head.rotation=Vector3(.32*(1.-up),0,0)
 var arch_targets=[]
 for j in 2:
  var s=limbs[j][3]
  # Offset each pair by half a stride. The opposite pair stays planted.
  var hand=arch_stride(arch_step,j)
  var foot=arch_stride(arch_step,1-j)
  var palm=arch_contact(hand.x+1.69,s*.226,.048+.089*hand.y)
  var roll=up*PI*.5
  var ankle=arch_contact(foot.x,s*.152,.196*cos(roll)+BOOT_HEIGHT*sin(roll)+.086*foot.y)
  ankle+=slope.y*(.08*(1.-up))
  ankle=ankle.lerp(base+yaw_frame.x*s*.124+Vector3.UP*(BOOT_HEIGHT+.08*foot.y),smoothstep(6.6,8.,arch_step))
  arch_targets.append(palm)
  arch_targets.append(ankle)
 # Fit both shoulders and hips without moving the planted contacts.
 var chest_offset=torso.basis.y*(.82-height_hip)
 var offset=[]
 for j in 2:
  offset.append(yaw_frame*(chest_offset+torso.basis*(limbs[j][2].position+wardrobe.chest.position)))
  offset.append(yaw_frame.x*limbs[j][3]*.124)
 for iteration in 8:
  for k in 4:
   var delta:Vector3=arch_targets[k]-offset[k]-pivot
   var limit=.582 if k%2==0 else leg_segment*2.-.002
   var correction=delta-delta.limit_length(limit)
   pivot+=correction*(1.-up if k%2==0 else 1.)
 var local=hero.to_local(pivot)
 torso.position=local+chest_offset
 for j in 2:
  var l=limbs[j]
  var s=l[3]
  l[0].position=local+Vector3.RIGHT*.124*s
  solve_pair(l[2],l[5],arch_targets[2*j],slope*Vector3(s*.7,-1.,.85),false)
  solve_pair(l[0],l[1],arch_targets[2*j+1],slope*Vector3(s*.95,-.16,-.71),true)
  l[4].global_basis=slope*Basis(Vector3.RIGHT,roll_for_arch(a,up))
  l[2].quaternion=l[2].quaternion.slerp(Quaternion.from_euler(Vector3(-.14,0.,s*.13)),up)
  l[5].rotation.x=lerpf(l[5].rotation.x,.34,up)
 secondary(dt,(p-old)/dt,0.)
 if arch_step>=8.:
  release_grip(false)
  velocity=Vector3.ZERO
  vertical=0.
  feet_y=arch_floor(p,p.y+.1)
  hero.position.y=feet_y
  support_y=feet_y
  lift=0.

func roll_for_arch(a,up):
 return lerpf(up*PI*.5,a,smoothstep(6.6,8.,arch_step))

func arch_stride(progress,j):
 var u=progress*1.5+j*.5
 var f=fposmod(u,1.)
 var t=clampf((f-.25)*2.,0.,1.)
 var advance=(floor(u)+smoothstep(0.,1.,t)-j*.5)/1.5
 return Vector2(clampf(advance,0.,8.),sin(PI*t)*smoothstep(0.,.35,progress)*smoothstep(0.,.35,8.-progress))

func arch_contact(progress,lateral,clearance):
 # Bridge the joint only during the free swing. Planted steps are outside this interval.
 var u=fposmod(progress,1.)
 var k=floori(progress)
 if u>.40 and u<.60:
  var left=arch_face(k+.40,k,lateral,clearance)
  var right=arch_face(k+.60,k+1,lateral,clearance)
  return left.lerp(right,(u-.40)*5.)
 return arch_face(progress,roundi(progress),lateral,clearance)

func arch_face(progress,index,lateral,clearance):
 var side=-1. if arch_index%2==0 else 1.
 var stone=stones[17*int(arch_index/2)+(index if side>0. else 16-index)]
 var normal=Vector3(stone[1][0].x,stone[1][0].y,0.)
 var tangent=Vector3(-normal.y,normal.x,0.)*side
 var along=clampf(4.29*tan((progress-index)*PI/16.),-.375,.375)
 return stone[0]+normal*(.54+clearance)+tangent*along+Vector3.BACK*(arch_lane-side*lateral)

# Keep the focus plane on the player, even when scenery shortens the boom.
var lens=MeshInstance3D.new()
func setup_lens():
 var screen=QuadMesh.new()
 screen.size=Vector2(2,2)
 lens.mesh=screen
 lens.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 lens.extra_cull_margin=500.
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://distancia.gdshader")
 mat.render_priority=-120
 lens.material_override=mat
 cam.add_child(lens)
 lens.position.z=-1.
 update_lens()

func update_lens():
 var mat=lens.material_override
 mat.set_shader_parameter("rays",dist>=56)
 mat.set_shader_parameter("focus_m",reach)
 mat.set_shader_parameter("range_m",clampf(dist*.31,9.,31.))
 mat.set_shader_parameter("radius",3.9 if dist>=112 else 3.1 if dist>=48 else 2.4)

var start_callback
func announce_first_frame():
 start_callback=JavaScriptBridge.create_callback(request_guardian)
 var browser=JavaScriptBridge.get_interface("window")
 browser.startGuardian=start_callback
 JavaScriptBridge.eval("window.parent.guardianReady(%d)"%wardrobe.index,true)

func request_guardian(args):
 if args.size()==1:enter_guardian.call_deferred(int(args[0]))

func enter_guardian(id):
 if process_mode!=Node.PROCESS_MODE_DISABLED or id<1 or id>5:return
 if wardrobe.index!=id:wardrobe.select(id)
 wardrobe.hugo.sync(self)
 save()
 process_mode=Node.PROCESS_MODE_INHERIT
 if OS.has_feature("web"):
  RenderingServer.frame_post_draw.connect(entered_guardian,CONNECT_ONE_SHOT)

func entered_guardian():
 JavaScriptBridge.eval("window.parent.guardianEntered?.()",true)
