extends RefCounted

# A shared cutout. Red stores painted light, green the leaf phase, blue the midrib.
static func atlas():
 var img=Image.create(256,256,false,Image.FORMAT_RGBA8)
 var rng=RandomNumberGenerator.new()
 rng.seed=6719
 for i in 560:
  var a=rng.randf()*TAU
  var r=sqrt(rng.randf())*(.87+.075*cos(7.*a)+.045*sin(11.*a))
  var center=Vector2(128,128)+Vector2(cos(a),sin(a))*r*117.
  var axis=Vector2.from_angle(a+rng.randf_range(-1.,1.))
  var across=axis.orthogonal()
  var length=rng.randf_range(8.,16.)
  var width=length*rng.randf_range(.41,.69)
  var shade=clampf(.55+rng.randf_range(-.27,.27)+(.5-center.y/256.)*.36,.16,.89)
  var phase=rng.randf()
  for row in range(-int(length),int(length)+1):
   var u=row/length
   var span=roundi(width*(1.-absf(u)*(.58+.42*absf(u))))
   for col in range(-span,span+1):
    var p=Vector2i(center+axis*row+across*(col+u*u*1.7))
    if p.x<1 or p.x>=255 or p.y<1 or p.y>=255:continue
    var value=shade+(.10 if col<0 else -.08)
    if abs(col)==span:value*=.81
    img.set_pixelv(p,Color(value,phase,1. if col==0 and u<.56 else 0.,1.))
 img.fix_alpha_edges()
 img.generate_mipmaps()
 return ImageTexture.create_from_image(img)

# Three bowed sprays per branch. The third fills the underside.
static func mesh():
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for side in 3:
  var rot=[Basis(Vector3.RIGHT,.29),Basis(Vector3.UP,PI*.5)*Basis(Vector3.RIGHT,-.31),Basis(Vector3.RIGHT,1.39)][side]
  for x in 2:
   for y in 2:
    for pt in [Vector2(0,0),Vector2(1,0),Vector2(0,1),Vector2(0,1),Vector2(1,0),Vector2(1,1)]:
     var q=Vector2(x,y)+pt-Vector2.ONE
     st.set_uv((q+Vector2.ONE)*.5)
     st.set_normal(rot*Vector3.BACK)
     st.add_vertex(rot*Vector3(q.x*.62,-q.y*.63,.16-.12*q.length_squared()))
 return st.commit()
