extends RefCounted
const T=preload("res://sastre.gd")
const names=["Original","Hugo","Saray","Mía","Juanfran","Uxía"]
const gold="ffc766"
const ink="211932"
const ivory="fff0c8"
var original=[]
var layers=[]
var hugo=preload("res://hugo.gd").new()
var index=0
var w
var chest
var face
var fall
var curls
var accent
var main
var trim
var hair

func bind(world,body,root):
 w=world
 chest=body
 face=root
 original.append_array(w.locks)
 select(1)

func node(parent):
 var n=w.joint(parent,Vector3.ZERO)
 layers.append(n)
 return n

func shape(n,p,size,color,rotation=0.,kind=2):
 return w.part(n,kind,p,size,color,Vector3(0,0,rotation))

func stripe(n,x,y,z,width,height,color,tilt=0.):
 shape(n,Vector3(x,y,z),Vector3(width,height,.014),color,tilt,0)

func select(i):
 for n in layers:
  n.get_parent().remove_child(n)
  n.free()
 layers.clear()
 fall=null
 curls=null
 index=i
 for n in original:n.visible=i==0
 w.head.scale=Vector3(.83,.86,.84) if i==0 else Vector3(.69,.72,.69) if i!=4 else Vector3(.76,.77,.76)
 hugo.prepare(self,i>0)
 var nose=w.portrait_rig.nose
 nose.visible=i!=1
 nose.position.z=-.194 if i>0 else -.216
 nose.scale=Vector3(.026,.036,.027) if i>0 else Vector3(.036,.054,.04)
 mantle=null
 if i==1:
  hugo.build(self)
  return
 if not i:return
 main=[ink,ivory,"222151","124537","831b32","392543"][i]
 accent=[ink,"273994","523186","985ca8","461e30","76439b"][i]
 trim=[gold,"27cfff","a3bfff","65db97","ff7522","ce96ff"][i]
 hair=[ink,"251824","5c3025","311c22","88818a","623527"][i]
 hugo.build(self)
 var driver=fall
 cape(i)
 mantle=fall
 fall=driver
 hairstyle(i)
 var body=node(chest)
 var pin=Vector3(0,1.28,-.163)
 shape(body,pin,Vector3(.081,.081,.027),gold)
 shape(body,pin-Vector3(0,0,.016),Vector3(.055,.055,.018),trim)
 if i in [2,3]:
  stripe(body,-.185,.847,-.14,.122,.17,gold,-.15)
  stripe(body,-.185,.847,-.152,.107,.153,"4b2b35",-.15)
  stripe(body,-.185,.847,-.162,.041,.041,gold,.785)
 if i==4:
  var sheath=w.joint(body,Vector3(-.257,.938,.041))
  sheath.rotation.x=-.45
  shape(sheath,Vector3(0,-.256,0),Vector3(.059,.498,.063),ink,0.,1)
  for y in [-.5,-.05,.01,.17]:shape(sheath,Vector3(0,y,0),Vector3(.145 if y==.01 else .069,.022,.077),gold,0.,1)
  shape(sheath,Vector3(0,.09,0),Vector3(.046,.16,.05),"57352f",0.,1)
  T.fuse(sheath,"Vaina")
 if i==5:
  stripe(body,.221,.951,.171,.098,.31,"58352b",-.29)
  for j in 3:
   stripe(body,.22+j*.026,1.145,.17,.011,.233,gold,-.29)
   shape(body,Vector3(.254+j*.026,1.253,.17),Vector3(.03,.095,.03),trim,-.29)
 T.fuse(body,"Insignia")
 for l in w.limbs:
  var arm=node(l[2])
  var tone="363043" if i==4 else main
  var fabric=ivory if i in [2,3] else ink
  T.garment(arm,[[-.32,.048,.052,ink],[-.29,.061,.063,gold],[-.266,.071,.074,fabric],[-.218,.078,.079,fabric],[-.15,.095,.09,fabric],[-.138,.102,.107,gold],[-.12,.105,.104,trim],[-.101,.106,.106,tone],[.024,.103,.101,tone],[.07,.062,.06,tone]])
  if i==4:T.garment(arm,[[-.089,.134,.127,gold],[-.07,.137,.129,ink],[.032,.121,.113,"49394e"],[.089,.023,.024,gold]])
  T.fuse(arm,"Hombrera")

var mantle
func cape(i):
 fall=node(chest)
 var length=[0.,.39,1.07,.42,.92,.6][i]
 var width=[0.,.235,.397,.33,.365,.325][i]
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for j in 20:
  for k in 20:
   var col=main
   if k in [0,19] or j==19:col=gold
   elif j in [16,17,18] and (j+k)%3==0:col=trim
   elif k%4==0:col=Color(main).darkened(.23).to_html(false)
   for v in [Vector2(0,0),Vector2(1,0),Vector2(0,1),Vector2(1,0),Vector2(1,1),Vector2(0,1)]:
    var x=(k+v.x)*.1-1.
    var y=(j+v.y)*.05
    st.set_color(Color(col))
    st.add_vertex(Vector3(x*lerpf(.255,width,y),-length*y*(1.-.24*absf(x)),.08*y+.017*cos(13.*x)-.089*x*x))
 st.generate_normals()
 var cloth=MeshInstance3D.new()
 cloth.mesh=st.commit()
 fall.add_child(cloth)
 var z=.078
 var y=-length*.55
 var hue="c08226" if i==1 else gold
 for side in [-1,1]:
  if i==5:
   for j in 18:
    var a=j*TAU/18.
    shape(fall,Vector3(side*.053+.054*cos(a),y+.041*sin(a),z),Vector3.ONE*.02,hue)
  elif i==3:
   for j in 2:shape(fall,Vector3(side*.047,y+.063*j,z),Vector3(.043,.106,.017),hue,-side*.87)
  elif i==1:stripe(fall,side*.018,y+side*.04,z,.037,.111,hue,-.64)
  elif i==4:shape(fall,Vector3(side*.038,y,z),Vector3(.066,.171,.025),gold,side*.42)
 if i==2:
  shape(fall,Vector3(0,y,z),Vector3(.207,.214,.018),gold)
  shape(fall,Vector3(.039,y+.024,z+.013),Vector3(.175,.185,.017),main)
 if i in [2,4]:
  for j in 5:
   var x=(j-2)*.069
   for a in [0.,PI*.5]:stripe(fall,x,y+.152+.038*(j%2),z,.015,.059,gold,a)
 T.fuse(fall,"Manto")
 fall.position=Vector3(0,1.32,.225)

func hairstyle(i):
 curls=node(face)
 var n=curls
 var highlight=["","","925133","603338","b5a8a2","bb7845"][i]
 var scalp=shape(n,Vector3(0,1.72,.035),Vector3(.445,.35,.463),"e7a575" if i==4 else hair)
 var oval=SphereMesh.new()
 oval.radial_segments=24
 oval.rings=14
 scalp.mesh=oval
 if i==4:
  for j in 25:
   var a=(j-12)*.107
   var strand=T.garment(n,[[-.095,.004,.006,hair],[-.043,.038,.033,highlight],[.024,.039,.037,hair],[.084,.019,.016,"534958"]],false,7)
   strand.position=Vector3(.181*sin(a),1.417+.056*absf(a),-.169*cos(a))
   strand.rotation.z=a*.36
  for s in [-1,1]:
   shape(n,Vector3(s*.056,1.479,-.211),Vector3(.137,.043,.039),"514654",-s*.24)
   shape(n,Vector3(s*.199,1.619,.061),Vector3(.053,.184,.198),hair)
 else:
  var length=.98 if i==5 else .68
  for j in 19:
   var x=(j-9)/9.
   var width=.071 if i==3 else .207
   var rows=[]
   for k in 13:
    var t=k/12.
    var radius=.004+.061*pow(sin(t*PI),.45)
    var z=.23+.17*t-.107*x*x+.027*sin(t*11.+x*3.)*(.25 if i==5 else 1.)
    rows.append([1.859-t*length*(1.-.24*x*x),radius,radius*1.21,highlight if (j%5==1 and k in [3,4,8,9]) else hair,z])
   var strand=T.garment(n,rows,false,7)
   strand.position.x=x*width
   strand.rotation.y=.17*x
  for s in [-1,1]:
   var lock=T.garment(n,[[1.27,.006,.007,hair,-.081],[1.49,.044,.061,hair,-.115],[1.68,.052,.098,highlight,-.086],[1.79,.042,.063,hair,-.063],[1.84,.01,.01,hair]],false,10)
   lock.position.x=s*.185
   if i==3:
    shape(n,Vector3(s*.064,1.592,.31),Vector3(.127,.182,.073),accent,-s*.77)
    shape(n,Vector3(s*.055,1.69,.303),Vector3(.038,.124,.032),gold,-s*.64)
   if i==5:shape(n,Vector3(s*.204,1.53,-.075),Vector3.ONE*.045,ivory)
 if i in [2,3]:
  for s in [-1,1]:
   for k in 24:
    var a=TAU*k/24.
    shape(n,Vector3(.092*s+.081*cos(a),1.607+.061*sin(a),-.214+.024*s*cos(a)),Vector3(.027,.011,.012),ink if i==2 else "ac763d",a+PI*.5)
  stripe(n,0,1.61,-.238,.034,.009,gold)
 T.fuse(n,"Cabello")

func animate(time,speed):
 if index>0:hugo.move(self,time,speed)
 if mantle:
  mantle.rotation.x=-.1-speed*.42-.044*sin(time*3.)
  mantle.rotation.z=.034*sin(time*2.7)
