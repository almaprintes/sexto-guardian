# Offline asset builder. Run godot --headless -s tallar.gd after importing the four sheets.
extends SceneTree
const NAMES=["Saray","Mia","Juanfran","Uxia"]
# Front, profile, rear axes, height, chest, waist, legs, jaw and depth.
const FIT=[
 [194,441,714,646,.966,.87,.94,.96,1.],
 [199,452,714,646,.89,.81,.87,.99,.94],
 [155,420,710,571,1.29,1.23,1.12,1.13,1.24],
 [181,441,704,636,.93,.84,.92,.92,.96]]
func _initialize():
 for i in 4:
  var actor=load("res://hugo.scn").instantiate()
  actor.name=NAMES[i]
  var sheet=load("res://skin%d.webp"%(i+2))
  var fit=FIT[i]
  actor.get_node("Hair").free()
  for part in actor.get_children():
   if not part is MeshInstance3D:continue
   var mesh=ArrayMesh.new()
   for surf in part.mesh.get_surface_count():
    var a=part.mesh.surface_get_arrays(surf)
    var pos=a[0]
    var uv=a[4]
    for k in pos.size():
     var p=pos[k]
     var src=uv[k]*Vector2(800,690)
     var side=0 if src.x<270 else 1 if src.x<510 else 2
     var dx=src.x-[143.,399.,638.][side]
     var px=fit[side]+dx*([.87,.82,1.,.86][i] if side!=1 else .79)
     var py=src.y*fit[3]/680.
     if part.name=="Body":
      var bone=a[10][4*k]
      if surf==0:
       var waist=1.-smoothstep(.0,.235,absf(p.y-.99))
       var width=lerpf(fit[4],fit[5],waist)
       if bone==0:
        p.x*=width
        p.z*=fit[8]*(1.+.037*sin(p.y*36.+p.x*18.))
        if p.y<.85:p.y-=[.085,.024,.11,.06][i]*(1.-smoothstep(.55,.85,p.y))
       else:
        p.x=signf(p.x)*.124+(p.x-signf(p.x)*.124)*fit[6]
        p.z*=fit[6]
       if side==1:px=fit[1]+clampf(dx,-36.,36.)*.75
      elif bone==1:
       p.x*=lerpf(fit[7],1.,smoothstep(1.46,1.63,p.y))
       p.z*=1.+[.015,-.026,.041,-.015][i]*smoothstep(1.4,1.48,p.y)
       px=fit[0]+(src.x-143.)*.38
       py=[81.,81.,60.,75.][i]+(src.y-102.)*.21
      else:
       var axis=signf(p.x)*.192
       p.x=axis+(p.x-axis)*fit[4]
       p.z*=fit[4]
       px=fit[0]+[76,58,98,70][i]
       py=[225,224,190,228][i]
     elif part.name.begins_with("Hand") or part.name.begins_with("Thumb"):
      px=fit[0]
      py=[84,83,57,79][i]
     elif part.name.begins_with("Cuff"):
      px=fit[0]+25.
      py=fit[3]*.37
     elif side!=1:
      px=fit[side]+signf(dx)*[44.,46.,58.,45.][i]+(absf(dx)-62.)*.48
     pos[k]=p
     uv[k]=Vector2(px/880.,py/680.)
    a[0]=pos
    a[4]=uv
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
    var material=part.mesh.surface_get_material(surf).duplicate()
    material.set_shader_parameter("paint",sheet)
    mesh.surface_set_material(surf,material)
   part.mesh=mesh
  var result=PackedScene.new()
  if result.pack(actor)!=OK:quit(1);return
  var err=ResourceSaver.save(result,"res://"+NAMES[i]+".scn",ResourceSaver.FLAG_COMPRESS)
  print(NAMES[i]," ",err)
  actor.free()
 quit()
