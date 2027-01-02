extends RefCounted
const cloth="ffebc5"
const shade="cfaa84"
const gold="e4aa4a"
const dark="19172c"
const blue="253c97"
const ice="24d5fc"
const skin="efa675"
var st
var hidden=[]
var saved=[]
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
   if n is MeshInstance3D and n.material_override is ShaderMaterial:hidden.append(n)
  for slot in w.starter:
   for n in slot:saved.append([n,n.scale])
 for n in hidden:n.visible=not on
 neck.scale=Vector3(.121,.148,.135) if on else Vector3(.187,.147,.178)
 boot_laces.clear()
 tails.clear()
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
  b.scale=Vector3(.119,.017,.013) if on else Vector3(.136,.022,.021)
  b.position.z=-.199 if on else -.206
 w.portrait_rig.soft=on
 w.portrait_rig.nose.visible=not on
 for eye in w.portrait_rig.eyes:eye.position.z=-.19 if on else -.204
 for pair in saved:pair[0].scale=pair[1]*(Vector3(.695,.96,.695) if on and pair[0] in w.starter[0] else Vector3(.8,1.,.92) if on else Vector3.ONE)
 for l in w.limbs:l[2].position.x=l[3]*(.182 if on else .275)
 for eye in w.portrait_rig.eyes:eye.scale.x=.85 if on else 1.
 if on:w.head.scale=Vector3(.513,.529,.534)

func begin():
 st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)

func finish(parent,title):
 st.generate_normals()
 st.index()
 var mesh=MeshInstance3D.new()
 mesh.name=title
 mesh.mesh=st.commit()
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://hugo_surface.gdshader")
 mat.set_shader_parameter("surface_kind",1 if title in ["Mandíbula","Antebrazo"] else 2 if title=="Rizos" else 0)
 mesh.material_override=mat
 parent.add_child(mesh)
 return mesh

func tri(a,b,c,col):
 st.set_color(col)
 st.add_vertex(a)
 st.add_vertex(b)
 st.add_vertex(c)

func quad(a,b,c,d,col):
 tri(a,b,c,col)
 tri(c,d,a,col)

# Rings with independent diagonal pleats. The final field shifts the centre in depth.
func profile(rows,fold=.0,count=20):
 var prev=[]
 var sections=[]
 for i in rows.size():
  if i and fold>.035:
   var a=rows[maxi(0,i-2)]
   var b=rows[i-1]
   var c=rows[i]
   var d=rows[mini(i+1,rows.size()-1)]
   for t in [.333,.667]:
    var mid=[lerpf(b[0],c[0],t),0.,0.,c[3]]
    for axis in [1,2]:mid[axis]=maxf(.001,cubic_interpolate(b[axis],c[axis],a[axis],d[axis],t))
    sections.append(mid)
  sections.append(rows[i])
 rows=sections
 if fold>.035:count=32
 for j in rows.size():
  var row=rows[j]
  var ring=[]
  for k in count:
   var a=TAU*k/count
   var phase=j/3. if fold>.035 else float(j)
   var ripple=sin(5.*a+phase*.84)*.55+.45*cos(a*8.-phase*.59)
   var amp=fold if j>0 and j<rows.size()-1 else 0.
   var f=1.+amp*ripple
   ring.append(Vector3(sin(a)*row[1]*f,row[0]+amp*.12*sin(2.*a+phase*1.7),cos(a)*row[2]*f+(row[4] if row.size()>4 else 0.)))
  if j:
   for k in count:
    var m=(k+1)%count
    var col=Color(row[3])
    quad(prev[k],ring[k],ring[m],prev[m],col)
  prev=ring

func tube(pts,r,col,n=6,taper=false):
 var old=[]
 var u=Vector3.BACK
 for j in pts.size():
  var tangent=(pts[mini(j+1,pts.size()-1)]-pts[maxi(0,j-1)]).normalized()
  u=u.slide(tangent)
  if u.length()<.001:u=Vector3.UP.slide(tangent)
  u=u.normalized()
  var v=tangent.cross(u)
  var ring=[]
  for k in n:
   var a=k*TAU/n
   var size=r*(1.-.94*pow(float(j)/(pts.size()-1),2.)) if taper else r
   ring.append(pts[j]+size*(u*cos(a)+v*sin(a)))
  if j:
   for k in n:
    var b=(k+1)%n
    quad(old[k],ring[k],ring[b],old[b],Color(col))
  old=ring

func line(a,b,r,c):tube([a,b],r,c,5)
func patch(x,y,z,dx,dy,c):
 quad(Vector3(x-dx,y-dy,z),Vector3(x+dx,y-dy,z),Vector3(x+dx,y+dy,z),Vector3(x-dx,y+dy,z),Color(c))

func bump(x,y,dx,dy):
 return exp(-x*x/(dx*dx)-y*y/(dy*dy))

# Cross sections from chin to crown: width, anterior depth and posterior depth.
func sculpt(g):
 var rows=[Vector4(1.351,.014,.134,.103),Vector4(1.364,.069,.17,.07),Vector4(1.398,.131,.188,-.033),Vector4(1.449,.173,.198,-.124),Vector4(1.506,.197,.202,-.182),Vector4(1.553,.205,.211,-.206),Vector4(1.607,.21,.217,-.221),Vector4(1.698,.204,.201,-.22),Vector4(1.774,.145,.143,-.163),Vector4(1.81,.004,.004,-.004)]
 var prev=[]
 var old_colors=[]
 for j in 55:
  var i=mini(j/6,rows.size()-2)
  var p=rows[i].cubic_interpolate(rows[i+1],rows[maxi(i-1,0)],rows[mini(i+2,rows.size()-1)],j/6.-i)
  var ring=[]
  var colors=[]
  for k in 72:
   var a=PI*(k-36)/36.
   var x=p.y*sin(a)
   var y=p.x
   var z=-(p.z+p.w)*.5-(p.z-p.w)*.5*cos(a)
   var u=absf(x)
   var c=Color(skin)
   if cos(a)>0.:
    var cheek=bump(u-.115,y-1.507,.057,.032)
    var socket=bump(u-.087,y-1.547,.06,.021)
    var lip=bump(x,y-1.454,.046,.013)
    var bridge=bump(x,y-1.535,.023,.058)
    var tip=bump(x,y-1.501,.027,.018)
    var wing=bump(u-.022,y-1.495,.014,.01)
    z-=.023*bridge+.034*tip+.014*wing+.015*cheek+.012*lip+.012*bump(x,y-1.407,.053,.024)+.011*bump(u-.084,y-1.591,.068,.018)-.008*socket
    c=c.lerp(Color("da795e"),.42*cheek+.23*tip).lerp(Color("ac5849"),.44*socket+.54*lip+.65*bump(u-.017,y-1.489,.009,.005))
    c=c.lerp(Color("ac654a"),.29*smoothstep(1.604,1.672,y)+.24*(1.-cos(a)))
   ring.append(Vector3(x,y,z))
   colors.append(c)
  if j:
   for k in 72:
    var m=(k+1)%72
    for v in [k,m+72,k+72,m+72,k,m]:
     st.set_color(colors[v-72] if v>=72 else old_colors[v])
     st.add_vertex(ring[v-72] if v>=72 else prev[v])
  prev=ring
  old_colors=colors
 for s in [-1,1]:
  tube([Vector3(s*.013,1.491,-.236),Vector3(s*.02,1.492,-.233),Vector3(s*.026,1.493,-.227)],.0026,"8c4837",6,true)
  tube([Vector3(s*.002,1.447,-.211),Vector3(s*.018,1.448,-.209),Vector3(s*.036,1.453,-.201)],.0027,"ffb18b",6,true)
 line(Vector3(-.018,1.421,-.207),Vector3(-.014,1.421,-.207),.004,"593435")
 finish(g.node(g.face),"Mandíbula")

func build(g):
 var w=g.w
 begin()
 sculpt(g)
 g.curls=g.node(g.face)
 begin()
 profile([[1.42,.106,.08,"22151b",.107],[1.49,.182,.123,"1e131c",.092],[1.574,.211,.178,"271820",.066],[1.67,.224,.24,"24151e",.008],[1.754,.219,.225,"251419"],[1.818,.153,.177,"1d121a"],[1.86,.003,.003,"271820"]],.018)
 var rng=RandomNumberGenerator.new()
 rng.seed=724
 for j in 59:
  var a=j*2.39996
  var radius=sqrt((j+.4)/59.)

  var origin=Vector3(.204*radius*sin(a),1.828-.138*radius*radius+.034*sin(3.*a)+rng.randf_range(-.012,.013),.229*radius*cos(a))
  var across=Vector3(cos(a),0,-sin(a))
  var outside=Vector3(sin(a),0,cos(a))
  var pts=[]
  var light=[]
  var span=rng.randf_range(.034,.074)
  var winding=rng.randf_range(3.6,5.9)
  var tilt=rng.randf_range(-.48,.48)
  for k in 13:
   var f=k/12.
   var b=f*winding-.95+tilt
   var point=origin+across*(cos(b)*span+.058*(f-.5))+Vector3.UP*(sin(b)*span-.019*f)+outside*(.048*f+.011*sin(b*1.6))
   pts.append(point)
   if k>=2 and k<=8:light.append(point+(.024-.016*f*f)*(outside*.77+Vector3.UP*.66))
  tube(pts,.021 if j%3 else .029,["241620","321d22","1c131c","41262a"][j%4],7,true)
  if j%3:tube(light,.0028,"9f6245" if j%5==1 else "623832",4,true)
 for j in 8:
  var x=(j-3.5)*.047
  var path=[]
  for k in 15:
   var a=k*.35
   path.append(Vector3(x+.034*sin(a+j*.7),1.701+.049*cos(a)-.029*sin(j*1.7),-.229+x*x*2.+.018*cos(a)))
  tube(path,.017,"2c1919",6,true)
 finish(g.curls,"Rizos")
 jacket(g)
 for l in w.limbs:limb(g,l)

func jacket(g):
 var root=g.node(g.chest)
 begin()
 profile([[.857,.183,.124,dark],[.941,.184,.131,dark],[1.002,.156,.121,shade],[1.045,.19,.138,cloth],[1.082,.17,.126,"e3c39f"],[1.165,.196,.146,cloth],[1.247,.201,.137,cloth],[1.277,.174,.126,cloth],[1.338,.093,.091,cloth]],.056)
 for s in [-1,1]:
  var edge=[Vector3(.045*s,.994,-.145),Vector3(.053*s,1.174,-.157),Vector3(.056*s,1.268,-.142),Vector3(.099*s,1.353,-.071)]
  tube(edge,.011,dark)
  for k in 3:
   var a=edge[k]
   var b=edge[k+1]
   quad(Vector3(0,a.y,a.z),a,b,Vector3(0,b.y,b.z),Color(dark))
  tri(Vector3(.087*s,1.043,-.119),Vector3(.153*s,1.094,-.095),Vector3(.129*s,1.064,-.12),Color("ae8367"))
  tube([Vector3(.178*s,1.29,-.06),Vector3(.122*s,1.349,-.099),Vector3(.058*s,1.26,-.148)],.019,cloth)
  # Flared coat tails, split at the spine and open over the thighs.
  var coat=st
  begin()
  var last=[]
  for j in 8:
   var f=[0.,.18,.36,.55,.71,.89,.95,1.][j]
   var row=[]
   for k in 15:
    var a=.04+k*.176
    var hem=.574+.171*exp(-k*.86)+.09*sin(a)+.022*cos(4.*a)
    var x=s*(sin(a)*(.167+.091*f)+.035*f*exp(-k*.7))
    var z=cos(a)*(.151+.07*f)+.017*sin(a*6.+f)*f+.009*sin(PI*f)*cos(3.*a)
    row.append(Vector3(x,lerpf(.956,hem,f)-.956,z))
    if k and j:quad(last[k-1],row[k-1],row[k],last[k],Color([cloth,cloth,cloth,cloth,cloth,ice if k in [3,5,10,11] else cloth,gold,dark][j]))
   last=row
  var panel=finish(g.node(g.chest),"Faldón")
  panel.position.y=.956
  tails.append(panel)
  st=coat
 profile([[.88,.18,.145,dark],[.897,.191,.15,"663c2d"],[.937,.194,.154,"532f2a"],[.948,.195,.156,gold],[.96,.205,.157,dark],[.984,.204,.163,blue],[1.009,.187,.15,"18205c"],[1.031,.197,.159,"354bb2"],[1.042,.174,.14,blue]],.033)
 var strap=[]
 for j in 15:
  var f=j/14.
  strap.append(Vector3(.172-.358*f,1.322-.293*f,-.087-.097*sin(f*PI)))
 for j in 14:
  var edge=Vector3(.021,-.025,0.)
  quad(strap[j]-edge,strap[j]+edge,strap[j+1]+edge,strap[j+1]-edge,Color("4b2a25"))
  line(strap[j]+edge,strap[j+1]+edge,.004,"af7950")
 var lock=strap[7]-Vector3.BACK*.008
 for k in 4:
  line(lock+Vector3(.048,0,0).rotated(Vector3.BACK,k*PI*.5),lock+Vector3(.048,0,0).rotated(Vector3.BACK,(k+1)*PI*.5),.008,gold)
 # Hood folded back over the shoulders.
 profile([[1.187,.018,.02,shade,.164],[1.233,.131,.079,cloth,.126],[1.31,.226,.122,cloth,.091],[1.337,.217,.128,dark,.084],[1.365,.197,.121,cloth,.082],[1.37,.102,.069,shade,.083]],.032)
 for s in [-1,1]:line(Vector3(0,1.209,.196),Vector3(s*.18,1.314,.159),.008,"947358")
 for j in 18:
  var a=TAU*j/18.
  if j%9==2:continue
  patch(.071*cos(a),1.117+.071*sin(a),.144+.009*sin(a)-.01*pow(cos(a),2.),.009,.009,gold)
 for s in [-1,1]:line(Vector3(0,1.114,.146),Vector3(s*.074,1.114+s*.092,.136+s*.009),.009,gold)
 finish(root,"Chaqueta").scale.x=.878
 g.fall=g.node(g.chest)
 begin()
 for k in 2:
  var a=Vector3(-.086,.0,-.165)
  var b=Vector3(-.138+.084*k,-.416+.09*k,-.203)
  var e=Vector3(.048,.019,0)
  var m=a.lerp(b,.6)-Vector3.BACK*.008
  quad(a-e,a+e,m+e,m-e,Color(blue if k==0 else "1a275e"))
  quad(m-e,m+e,b+e,b-e,Color(blue if k==0 else "1a275e"))
  line(m-e,b-e,.004,dark)
  for j in 4:patch(b.x-.031+.018*j,b.y+.019*j+.008,b.z-.004,.01,.01,ice)
 finish(g.fall,"Faja")
 g.fall.position=Vector3(0,.98,0)
 begin()
 var h=Vector3(.202,.947,-.091)
 var end=h+Vector3(.038,-.413,.222)
 line(h,end,.036,dark)
 line(end,end+Vector3(0,-.024,.012),.038,gold)
 line(h,h+Vector3(-.017,.143,-.06),.022,"382439")
 line(h-Vector3(.063,0,0),h+Vector3(.063,0,0),.014,gold)
 for j in 4:patch(.21,1.+j*.027,-.139-j*.009,.008,.009,gold)
 finish(g.node(g.chest),"Sable")

func limb(g,l):
 var s=l[3]
 begin()
 profile([[-.316,.047,.05,skin],[-.278,.056,.055,skin],[-.185,.061,.061,skin],[-.153,.086,.091,dark],[-.139,.093,.097,gold],[-.11,.087,.089,cloth],[-.039,.078,.091,cloth],[.018,.081,.082,cloth],[.053,.052,.056,cloth],[.067,.002,.001,cloth]],.048)
 for j in 4:
  var x=s*(.038+.011*(j%2))
  for side in [-1,1]:patch(x,-.119+.021*j,side*.084,.011,.011,ice)
 line(Vector3(s*.069,.013,-.042),Vector3(s*.083,-.044,-.042),.009,dark)
 finish(g.node(l[2]),"Manga corta").scale.x=.895
 begin()
 profile([[-.215,.041,.045,skin],[-.131,.046,.048,skin],[-.079,.057,.058,skin],[-.011,.053,.05,skin],[.024,.044,.042,skin]])
 finish(g.node(l[5]),"Antebrazo")
 begin()
 profile([[-.405,.074,.079,dark],[-.377,.094,.1,"26243b"],[-.343,.101,.117,"343148"],[-.29,.097,.097,dark],[-.187,.105,.118,"302d45"],[-.106,.113,.132,"222238"],[.022,.123,.123,"29293e"],[.069,.095,.101,dark]],.108)
 line(Vector3(.101*s,-.239,0),Vector3(.113*s,-.094,0),.005,ice)
 finish(g.node(l[0]),"Bombacho").scale=Vector3(.937,1.1,.96)
 begin()
 profile([[-.24,.072,.077,dark],[-.196,.081,.084,"242134"],[-.169,.099,.098,"363048"],[-.143,.085,.081,dark],[-.11,.107,.099,"302c45"],[-.056,.089,.092,"211f34"],[.009,.093,.099,"302e49"],[.044,.076,.084,"242036"]],.123)
 finish(g.node(l[1]),"Pliegues").scale=Vector3(.94,1.24,.97)
 begin()
 for j in 4:
  for sign_x in [-1,1]:
   line(Vector3(.041*sign_x,-.277-j*.024,-.081),Vector3(-.041*sign_x,-.304-j*.024,-.091),.0045,"daa054")
 boot_laces.append(finish(g.node(l[1]),"Cordones"))

func move(g,t,speed):
 var dt=clampf(t-last_time,0.,.05)
 last_time=t
 var target=clampf(speed*.29-g.w.acceleration.z*.003,-.12,.41)
 rate+=dt*(target-swing)*74.
 rate*=exp(-10.*dt)
 swing+=rate*dt
 for i in tails.size():
  var stride=g.w.limbs[i][0].rotation.x
  tails[i].rotation.x=-swing*.52+clampf(stride*.17,-.14,.2)
  tails[i].rotation.z=(2*i-1)*(.012+.048*speed)+.012*sin(t*3.+i)
 g.fall.rotation.x=clampf(g.w.limbs[0][0].rotation.x*.38,0.,.49)-swing*.19
 g.fall.rotation.z=.035*sin(t*2.3)-.19*swing
 g.curls.position.y=.003*sin(t*2.6)+.012*speed*sin(t*15.)
 g.curls.rotation.x=clampf(g.w.hair_bend.x*.024,-.008,.008)
 for lace in boot_laces:lace.visible=g.w.fitted[1]<0
