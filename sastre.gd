extends RefCounted

# A profile row gives height, two radii, cloth colour and optional depth offset.
static func garment(parent,rows,flare=false,segments=16):
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var prev=[]
 for j in rows.size():
  var row=rows[j]
  var ring=[]
  for i in segments:
   var a=TAU*i/float(segments)
   var fold=1.+(.05 if i%2 else -.014)
   var hem=(.062*absf(sin(a))-.069*cos(a)+.034*sin(3.*a)) if flare and j<3 else 0.
   if flare and j in [3,4,5,6,7]:hem+=.043*sin(a+.45)
   ring.append(Vector3(sin(a)*row[1]*fold,row[0]+hem,cos(a)*row[2]*fold+(row[4] if row.size()>4 else 0.)))
  if j:
   for i in segments:
    var k=(i+1)%segments
    var tone=Color(row[3])
    if flare and j==2 and i%2==0:tone=Color("89c6ed")
    if flare and j==3 and i%4==1:tone=Color("373462")
    if i%4==2:tone=tone.darkened(.13)
    for pt in [prev[i],ring[i],prev[k],prev[k],ring[i],ring[k]]:
     st.set_color(tone)
     st.add_vertex(pt)
  prev=ring
 st.generate_normals()
 var node=MeshInstance3D.new()
 node.mesh=st.commit()
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://tinta.gdshader")
 node.material_override=mat
 parent.add_child(node)
 return node

static func coat(w,chest):
 garment(chest,[
  [.681,.336,.232,"15132e"],[.702,.333,.231,"f4ba52"],[.745,.297,.22,"4265ae"],
  [.844,.236,.171,"242446"],[.875,.229,.173,"53528a"],[.89,.234,.182,"d78c43"],
  [.944,.233,.185,"653632"],[.955,.234,.185,"efb557"],[.979,.217,.165,"485380"],
  [1.025,.195,.145,"1a1735"],[1.16,.259,.188,"262445"],[1.254,.276,.177,"30305b"],
  [1.3,.189,.144,"5a5380"]],true)
 # Compass rose in relief, long vertical rays and alternating short points.
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in 16:
  var v=[Vector3(0,1.119,.231)]
  for k in [i,i+1]:
   var a=k*PI/8.
   var r=.036 if k%2 else .081 if k%4 else .132
   v.append(Vector3(sin(a)*r,1.119+cos(a)*r,.209-.013*absf(sin(a))))
  for p in v:
   st.set_color(Color("ffeb94" if i%2 else "ef993c"))
   st.add_vertex(p)
 st.generate_normals()
 var badge=MeshInstance3D.new()
 badge.mesh=st.commit()
 badge.material_override=chest.get_child(0).material_override
 badge.name="RosaAstral"
 chest.add_child(badge)
 for s in [-1,1]:
  w.part(chest,0,Vector3(.158*s,1.207,.155),Vector3(.017,.197,.025),"ffca60",Vector3(0,s*.44,-s*.75))
  if s>0:continue
  w.part(chest,0,Vector3(.226*s,.829,.096),Vector3(.129,.133,.122),"562a29",Vector3(.05,s*.37,s*.22))
  w.part(chest,0,Vector3(.225*s,.87,.131),Vector3(.139,.061,.084),"a65432",Vector3(.08,s*.37,s*.22))
  w.part(chest,2,Vector3(.21*s,.858,.177),Vector3.ONE*.039,"ffd16b")
 garment(chest,[[1.258,.235,.215,"571931"],[1.29,.257,.226,"881932"],[1.35,.248,.232,"de2639"],[1.37,.199,.206,"ff6146"]])

static func sleeve(arm):
 garment(arm,[[-.182,.104,.116,"1e1937"],[-.17,.117,.141,"ffcb65"],[-.143,.111,.123,"5674bf"],[-.123,.105,.118,"1d1938"],[-.091,.122,.133,"34305f"],[-.076,.125,.139,"e9a546"],[.008,.104,.119,"393764"],[.057,.069,.081,"54517c"],[.07,.008,.01,"f5bc5c"]])

static func pants(leg):
 garment(leg,[[-.394,.082,.096,"24203c"],[-.355,.111,.115,"252039"],[-.326,.115,.118,"556bb1"],[-.31,.119,.122,"85bcdf"],[-.277,.129,.145,"353056"],[-.231,.123,.146,"484065"],[-.212,.117,.141,"211d3a"],[-.139,.124,.158,"333052"],[.04,.111,.103,"231f3c"]])

static func lock_mesh(pivot,arm,scale3,angles,tint):
 var sweep=-1. if angles.x>2. else 1.
 var node=garment(pivot,[[-.42,.19,.19,tint],[-.18,.48,.42,tint],[.06,.47,.36,"eff4ff",.05*sweep],[.21,.34,.27,tint,.14*sweep],[.5,.005,.006,"c2c7ed",.52*sweep]],false,8)
 node.position=arm
 node.rotation=angles
 node.scale=scale3
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# Bake only pieces attached rigidly to the same bone. Preserve independent sockets.
static func fuse(parent,title):
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://tinta.gdshader")
 for node in parent.get_children():
  if not node is MeshInstance3D:continue
  var data=node.mesh.surface_get_arrays(0)
  var indices=data[Mesh.ARRAY_INDEX]
  var normal_basis=node.basis.inverse().transposed()
  var colors=data[Mesh.ARRAY_COLOR]
  var tint=Color.WHITE if colors!=null else node.material_override.albedo_color
  for i in range(indices.size() if indices!=null else data[0].size()):
   var k=indices[i] if indices!=null else i
   st.set_color(colors[k] if colors!=null else tint)
   st.set_normal((normal_basis*data[1][k]).normalized())
   st.add_vertex(node.transform*data[0][k])
  parent.remove_child(node)
  node.free()
 st.index()
 var result=MeshInstance3D.new()
 result.name=title
 result.mesh=st.commit()
 result.material_override=mat
 parent.add_child(result)
 return result

static func shoe(w,ankle):
 var root=w.joint(ankle,Vector3.ZERO)
 garment(root,[[-.0805,.001,.001,"261928",-.045],[-.0805,.092,.15,"24182b",-.045],[-.056,.098,.155,"342239",-.046],[-.047,.098,.156,"d68a43",-.046],[-.014,.096,.151,"593039",-.046],[.006,.089,.129,"79413c",-.029],[.034,.083,.093,"432336"],[.064,.079,.084,"382138"]])
 for j in 3:
  w.part(root,0,Vector3(0,.023-j*.015,-.083-j*.024),Vector3(.128,.012,.018),"efb459",Vector3(-.5,0,.08))
 return fuse(root,"Borcegui")

static func fist(w,elbow,side):
 var root=w.joint(elbow,Vector3.ZERO)
 garment(root,[[-.375,.036,.042,"221831"],[-.351,.072,.076,"241937"],[-.313,.079,.081,"383460"],[-.277,.072,.075,"302748"],[-.235,.06,.061,"231831"]])
 for j in 4:
  w.part(root,2,Vector3(-side*.009,-.349,-.063+j*.041),Vector3(.125,.068,.046),"332443" if j%2 else "493451")
 w.part(root,2,Vector3(-side*.058,-.304,-.06),Vector3(.061,.098,.057),"583857",Vector3(.48,0,side*.25))
 w.part(root,0,Vector3(side*.078,-.304,0),Vector3(.013,.058,.058),"ffcb61",Vector3(.78,0,0))
 return fuse(root,"Nudillos")
