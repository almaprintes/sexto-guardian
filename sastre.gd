extends RefCounted

# A profile row gives height, two radii, cloth colour and optional depth offset.
static func garment(parent,rows,flare=false):
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var prev=[]
 for j in rows.size():
  var row=rows[j]
  var ring=[]
  for i in 16:
   var a=TAU*i/16.
   var fold=1.+(.05 if i%2 else -.014)
   var hem=(.071*absf(sin(a))+.024*cos(a*3.)) if flare and j<3 else 0.
   ring.append(Vector3(sin(a)*row[1]*fold,row[0]+hem,cos(a)*row[2]*fold+(row[4] if row.size()>4 else 0.)))
  if j:
   for i in 16:
    var k=(i+1)%16
    var tone=Color(row[3])
    if i%4==2:tone=tone.darkened(.13)
    for pt in [prev[i],ring[i],prev[k],prev[k],ring[i],ring[k]]:
     st.set_color(tone)
     st.add_vertex(pt)
  prev=ring
 st.generate_normals()
 var node=MeshInstance3D.new()
 node.mesh=st.commit()
 var mat=StandardMaterial3D.new()
 mat.vertex_color_use_as_albedo=true
 mat.diffuse_mode=BaseMaterial3D.DIFFUSE_TOON
 mat.roughness=.46
 mat.specular_mode=BaseMaterial3D.SPECULAR_DISABLED
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 node.material_override=mat
 parent.add_child(node)
 return node

static func coat(w,chest):
 garment(chest,[
  [.622,.29,.221,"15132e"],[.644,.297,.226,"f4ba52"],[.694,.288,.215,"4265ae"],
  [.823,.242,.181,"242446"],[.854,.249,.193,"53528a"],[.863,.257,.198,"d78c43"],
  [.925,.252,.199,"653632"],[.94,.253,.194,"efb557"],[.975,.239,.176,"485380"],
  [1.01,.227,.162,"1a1735"],[1.16,.272,.19,"262445"],[1.254,.306,.179,"30305b"],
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
  w.part(chest,0,Vector3(.226*s,.858,.096),Vector3(.129,.133,.122),"562a29",Vector3(.05,s*.37,s*.22))
  w.part(chest,0,Vector3(.225*s,.895,.131),Vector3(.139,.061,.084),"a65432",Vector3(.08,s*.37,s*.22))
  w.part(chest,2,Vector3(.21*s,.883,.177),Vector3.ONE*.039,"ffd16b")
 garment(chest,[[1.258,.235,.215,"571931"],[1.29,.257,.226,"881932"],[1.35,.248,.232,"de2639"],[1.37,.199,.206,"ff6146"]])

static func sleeve(arm):
 garment(arm,[[-.223,.111,.123,"1e1937"],[-.208,.128,.136,"ffcb65"],[-.176,.126,.133,"5674bf"],[-.152,.113,.126,"1d1938"],[-.091,.122,.133,"34305f"],[-.076,.125,.139,"e9a546"],[.008,.111,.126,"393764"],[.057,.069,.081,"54517c"],[.07,.008,.01,"f5bc5c"]])

static func pants(leg):
 garment(leg,[[-.394,.082,.096,"24203c"],[-.355,.111,.115,"252039"],[-.326,.115,.118,"556bb1"],[-.31,.119,.122,"85bcdf"],[-.277,.129,.135,"353056"],[-.231,.124,.13,"484065"],[-.212,.114,.125,"211d3a"],[-.139,.127,.146,"333052"],[.04,.111,.103,"231f3c"]])

static func lock_mesh(pivot,arm,scale3,angles,tint):
 var sweep=-1. if angles.x>2. else 1.
 var node=garment(pivot,[[-.42,.19,.19,tint],[-.18,.48,.42,tint],[.06,.47,.36,"eff4ff",.05*sweep],[.21,.34,.27,tint,.14*sweep],[.5,.005,.006,"c2c7ed",.52*sweep]])
 node.position=arm
 node.rotation=angles
 node.scale=scale3
