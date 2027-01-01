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
 hugo.prepare(self,i==1)
 if i==1:
  hugo.build(self)
  return
 if not i:return
 main=[ink,ivory,"222151","124537","831b32","392543"][i]
 accent=[ink,"273994","523186","985ca8","461e30","76439b"][i]
 trim=[gold,"27cfff","a3bfff","65db97","ff7522","ce96ff"][i]
 hair=[ink,"251824","5c3025","311c22","88818a","623527"][i]
 var tunic=ink if i==5 else ivory
 var body=node(chest)
 T.garment(body,[[.59,.316,.232,ink],[.61,.315,.23,gold],[.65,.305,.224,main],[.846,.238,.176,tunic],[.88,.234,.182,accent],[.94,.238,.185,"52302a"],[.98,.224,.183,accent],[1.04,.21,.157,accent],[1.18,.248,.18,tunic],[1.28,.26,.17,tunic],[1.34,.116,.116,ivory]],true)
 stripe(body,0,.922,-.197,.115,.084,gold)
 stripe(body,0,.922,-.207,.085,.055,ink)
 stripe(body,-.024,1.16,-.191,.069,.49,"55342b",-.84)
 stripe(body,-.024,1.16,-.202,.081,.082,gold,-.84)
 stripe(body,-.024,1.16,-.214,.052,.054,ink,-.84)
 stripe(body,.105,.74,-.225,.083,.32,accent,-.14)
 for j in 3:stripe(body,.12+j*.019,.61+j*.021,-.24,.021,.021,trim)
 if i in [2,3,5]:
  stripe(body,-.224,.827,-.173,.157,.206,"62382a",-.17)
  stripe(body,-.224,.827,-.185,.127,.177,gold,-.17)
  stripe(body,-.224,.827,-.195,.11,.157,"472339",-.17)
  stripe(body,-.224,.827,-.208,.047,.047,gold,.785)
 T.garment(body,[[1.17,.304,.212,ink],[1.19,.309,.217,gold],[1.29,.306,.205,main],[1.36,.205,.17,main],[1.4,.155,.14,accent]],false)
 shape(body,Vector3(0,1.31,-.207),Vector3(.101,.104,.04),gold)
 shape(body,Vector3(0,1.31,-.23),Vector3(.066,.07,.021),trim)
 shape(body,Vector3(0,1.29,.15),Vector3(.436,.238,.223),main)
 if i in [1,4]:
  var sheath=w.joint(body,Vector3(-.263,.917,.028))
  sheath.rotation.x=-.48
  shape(sheath,Vector3(0,-.256,0),Vector3(.059,.498,.063),ink,0.,1)
  for y in [-.5,-.05,.01,.17]:shape(sheath,Vector3(0,y,0),Vector3(.145 if y==.01 else .069,.022,.077),gold,0.,1)
  shape(sheath,Vector3(0,.09,0),Vector3(.046,.16,.05),"57352f",0.,1)
  T.fuse(sheath,"Vaina")
 if i==5:
  stripe(body,.259,.96,.167,.117,.37,"52302a",-.29)
  for j in 3:
   stripe(body,.26+j*.037,1.165,.17,.011,.233,gold,-.29)
   shape(body,Vector3(.294+j*.037,1.268,.17),Vector3(.03,.095,.03),trim,-.29)
 if i==4:
  stripe(body,0,.674,-.26,.158,.393,ivory)
  stripe(body,0,.485,-.27,.161,.027,gold)
  for j in 3:stripe(body,(j-1)*.039,.545+.036*(j%2),-.276,.036,.036,main)
 T.fuse(body,"Jubón")
 for l in w.limbs:
  var arm=node(l[2])
  var tone="363043" if i==4 else main
  T.garment(arm,[[-.32,.066,.069,"edaa78"],[-.183,.074,.08,"edaa78" if i==1 else tunic],[-.18,.116,.119,ink],[-.163,.118,.121,gold],[-.086,.126,.132,tone],[-.065,.125,.129,trim],[.014,.127,.123,tone],[.077,.074,.083,tone],[.085,.001,.001,gold]])
  if i==4:
   T.garment(arm,[[-.11,.144,.146,gold],[-.084,.15,.15,ink],[.03,.139,.14,"49394e"],[.092,.024,.024,gold]])
  T.fuse(arm,"Hombrera")
 cape(i)
 hairstyle(i)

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
 shape(n,Vector3(0,1.678,.014),Vector3(.449,.33,.443),"edaa78" if i==4 else hair)
 if i==1:
  for j in 35:
   var a=j*2.4
   var r=sqrt((j+.5)/35.)
   shape(n,Vector3(.207*r*sin(a),1.826-.128*r*r,.219*r*cos(a)),Vector3(.134,.127,.155),hair if j%3 else "493033",a)
 elif i==4:
  for j in 21:
   var a=(j-10)*.128
   shape(n,Vector3(.18*sin(a),1.42+.043*absf(a),-.19*cos(a)),Vector3(.081,.18,.094),hair if j%3 else "534958",a*.42)
  for s in [-1,1]:
   shape(n,Vector3(s*.056,1.475,-.217),Vector3(.137,.048,.045),"514654",-s*.34)
   shape(n,Vector3(s*.205,1.61,.046),Vector3(.058,.171,.218),hair)
 else:
  var length=.92 if i==5 else .63
  for j in 13:
   var x=(j-6)/6.
   var width=.081 if i==3 else .224
   shape(n,Vector3(x*width,1.65-length*.4,.233-.114*x*x+.06),Vector3(.109,length*(1.-.22*x*x),.169),hair if j%3 else "8b5130",.062*x)
  for s in [-1,1]:
   shape(n,Vector3(s*.199,1.646,-.082),Vector3(.085,.294,.141),hair,s*.23)
   if i==3:shape(n,Vector3(s*.063,1.525,.37),Vector3(.111,.16,.07),accent,-s*.77)
 if i in [2,3]:
  for s in [-1,1]:
   for k in 20:
    var a=TAU*k/20.
    shape(n,Vector3(.102*s+.091*cos(a),1.548+.073*sin(a),-.242+.031*s*cos(a)),Vector3(.034,.014,.013),ink if i==2 else "ac763d",a+PI*.5)
  stripe(n,0,1.55,-.261,.045,.009,gold)
 T.fuse(n,"Cabello")

func animate(time,speed):
 if index==1:
  hugo.move(self,time,speed)
  return
 if fall:
  fall.rotation.x=-.1-speed*.42-.044*sin(time*3.)
  fall.rotation.z=.034*sin(time*2.7)
 if curls:curls.rotation.x=.007*sin(time*3.1)
