extends Control
# Photo controls do not move the character or advance the world simulation.
var active=false
var taking=false
var branded=true
var panning=false
var guide=true
var actor_visible=true
var original_transform:Transform3D
var original_fov:float
var original_visible:bool
var focus:Vector3
var initial_focus:Vector3
var distance=4.35
var angle=0.
var elevation=.118
var drag_id=-1
var last_point=Vector2.ZERO
var status=""
var preview:ImageTexture
var image:Image
var saved_path=""
var original_scale=1.
var gold=Color("f4d18c")
const BRAND=preload("res://foto-logo.svg")
@onready var w=get_parent()

func _ready():
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 hide()
 resized.connect(queue_redraw)

func enter():
 if active:return
 original_transform=w.cam.global_transform
 original_fov=w.cam.fov
 original_visible=w.hero.visible
 actor_visible=original_visible
 distance=clampf(w.reach,.72,18.)
 var back=w.cam.global_basis.z.normalized()
 focus=w.cam.global_position-back*distance
 initial_focus=focus
 angle=atan2(back.x,back.z)
 elevation=asin(clampf(back.y,-1.,1.))
 active=true
 preview=null
 status=""
 drag_id=-1
 w.hud.press_times.clear()
 w.hud.pinch_id=-1
 w.hud.web_pinching=false
 w.hud.altitude_id=-1
 w.hud.blocking_id=-1
 w.hud.joystick_can_pinch=false
 w.joystick=-1
 w.orbit=-1
 w.stick=Vector2.ZERO
 w.pet.thrust=0.
 w.duel.block(false)
 w.hud.hide()
 show()
 queue_redraw()

func leave():
 if not active or taking:return
 w.cam.global_transform=original_transform
 w.cam.fov=original_fov
 w.hero.visible=original_visible
 w.update_lens()
 active=false
 w.hud.web_pinching=false
 drag_id=-1
 image=null
 preview=null
 hide()
 w.hud.show()
 w.hud.queue_redraw()

func frame_camera():
 var back=Vector3(sin(angle)*cos(elevation),sin(elevation),cos(angle)*cos(elevation))
 var target=focus+back*distance
 target.y=maxf(target.y,w.surface(target)+.24)
 w.cam.global_position=target
 if target.distance_squared_to(focus)>.001:w.cam.look_at(focus)
 w.lens.material_override.set_shader_parameter("focus_m",target.distance_to(focus))
 queue_redraw()

func zoom(factor:float):
 if not active or taking or preview!=null or factor<=0.:return
 w.cam.fov=clampf(w.cam.fov/factor,24.,90.)
 queue_redraw()

func reset_frame():
 w.cam.global_transform=original_transform
 w.cam.fov=original_fov
 focus=initial_focus
 distance=clampf(w.reach,.72,18.)
 var back=w.cam.global_basis.z.normalized()
 angle=atan2(back.x,back.z)
 elevation=asin(clampf(back.y,-1.,1.))
 w.update_lens()
 queue_redraw()

func button_rect(i:int)->Rect2:
 var width=minf(142.,(size.x-w.hud.left_pad-w.hud.right_pad-44.)/8.)
 var start=w.hud.left_pad+(size.x-w.hud.left_pad-w.hud.right_pad-width*8.)*.5
 return Rect2(start+width*i,size.y-w.hud.bottom_pad-76,width-5,52)

func exit_rect()->Rect2:
 return Rect2(w.hud.left_pad+24,22,126,48)

func label_at(s:String,pos:Vector2,px:int,color:Color):
 var f=ThemeDB.fallback_font
 var length=f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
 draw_string(f,pos-Vector2(length*.5,-px*.32)+Vector2(1,2),s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,Color(0,0,0,.7))
 draw_string(f,pos-Vector2(length*.5,-px*.32),s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,color)

func button(r:Rect2,s:String,selected=false):
 var box=StyleBoxFlat.new()
 box.bg_color=Color("14233acb") if not selected else Color("624f31df")
 box.border_color=gold if selected else Color("ded6ba88")
 box.set_border_width_all(1)
 box.set_corner_radius_all(13)
 draw_style_box(box,r)
 label_at(s,r.get_center(),18,Color("fff3d4"))

func _draw():
 if not active:return
 if taking:
  if branded:
   # Only this small mark, not a single control, is in the captured frame.
   var px=clampf(size.y*.055,28.,48.)
   var fs=roundi(px*.38)
   var text_name="AETHERIA"
   var sub="EL SEXTO GUARDIÁN"
   var width=maxf(ThemeDB.fallback_font.get_string_size(sub,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x,ThemeDB.fallback_font.get_string_size(text_name,HORIZONTAL_ALIGNMENT_LEFT,-1,fs+3).x)
   var pos=size-Vector2(px+width+38,px+24)
   draw_texture_rect(BRAND,Rect2(pos,Vector2.ONE*px),false,Color(1,1,1,.78))
   var p=pos+Vector2(px+10,px*.4)
   draw_string(ThemeDB.fallback_font,p+Vector2(1,2),text_name,HORIZONTAL_ALIGNMENT_LEFT,-1,fs+3,Color(0,0,0,.55))
   draw_string(ThemeDB.fallback_font,p+Vector2(1,fs+6),sub,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,Color(0,0,0,.55))
   draw_string(ThemeDB.fallback_font,p,text_name,HORIZONTAL_ALIGNMENT_LEFT,-1,fs+3,Color(1,.95,.83,.9))
   draw_string(ThemeDB.fallback_font,p+Vector2(0,fs+4),sub,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,Color(1,.95,.83,.85))
  return
 if preview!=null:
  draw_rect(Rect2(Vector2.ZERO,size),Color("081020f2"))
  var r=Rect2(Vector2(155,20),size-Vector2(310,110))
  var s=preview.get_size()*minf(r.size.x/preview.get_width(),r.size.y/preview.get_height())
  draw_texture_rect(preview,Rect2(r.get_center()-s*.5,s),false)
  button(exit_rect(),"Volver")
  button(button_rect(3),"Guardar",true)
  label_at(status,Vector2(size.x*.5,size.y-102),18,Color.WHITE)
  return
 button(exit_rect(),"Salir")
 label_at("MODO FOTO",Vector2(size.x*.5,42),22,gold)
 label_at("Arrastra para "+("desplazar" if panning else "girar")+" · Pellizca o usa +/−",Vector2(size.x*.5,70),16,Color.WHITE)
 if guide:
  var c=Color(1,1,1,.24)
  for i in [1,2]:
   var x=size.x*i/3.
   var y=size.y*i/3.
   draw_line(Vector2(x,90),Vector2(x,size.y-90),c,1.)
   draw_line(Vector2(0,y),Vector2(size.x,y),c,1.)
 for i in 8:
  var labels=["−","+","Mover" if not panning else "Girar","Personaje","Guía","Marca","Reiniciar","Capturar"]
  button(button_rect(i),labels[i],i==7 or (i==2 and panning) or (i==3 and actor_visible) or (i==4 and guide) or (i==5 and branded))
 if not status.is_empty():label_at(status,Vector2(size.x*.5,size.y-w.hud.bottom_pad-96),17,Color.WHITE)

func _input(e):
 if not active or taking:return
 if e is InputEventKey and e.pressed and not e.echo:
  if e.keycode==KEY_ESCAPE:
   if preview!=null:preview=null;queue_redraw()
   else:leave()
  elif e.keycode==KEY_P and preview==null:capture()
  return
 if e is InputEventMagnifyGesture and not w.hud.web_pinching:
  zoom(e.factor)
  return
 if not (e is InputEventScreenTouch or e is InputEventMouseButton or e is InputEventScreenDrag or e is InputEventMouseMotion):return
 var p=e.position
 var id=e.index if e is InputEventScreenTouch or e is InputEventScreenDrag else 100
 var drag=e is InputEventScreenDrag or e is InputEventMouseMotion
 if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
  zoom(1.13 if e.button_index==MOUSE_BUTTON_WHEEL_UP else .885)
  return
 if not drag:
  if not e.pressed:
   if drag_id==id:drag_id=-1
   return
  if exit_rect().has_point(p):
   if preview!=null:preview=null;queue_redraw()
   else:leave()
   get_viewport().set_input_as_handled()
   return
  if preview!=null:
   if button_rect(3).has_point(p):save_native()
   return
  for i in 8:
   if button_rect(i).has_point(p):
    match i:
     0:zoom(.85)
     1:zoom(1.18)
     2:panning=not panning
     3:
      actor_visible=not actor_visible
      w.hero.visible=actor_visible
     4:guide=not guide
     5:branded=not branded
     6:reset_frame()
     7:capture()
    queue_redraw()
    get_viewport().set_input_as_handled()
    return
  if drag_id<0:
   drag_id=id
   last_point=p
 elif id==drag_id and not w.hud.web_pinching and preview==null:
  var motion=p-last_point
  last_point=p
  if panning:
   focus+=(-w.cam.global_basis.x*motion.x+w.cam.global_basis.y*motion.y)*.009*distance
   focus=initial_focus+(focus-initial_focus).limit_length(10.)
  else:
   angle-=motion.x*.005
   elevation=clampf(elevation+motion.y*.004,-.55,1.22)
  frame_camera()

func capture():
 if not active or taking:return
 taking=true
 drag_id=-1
 status=""
 original_scale=get_viewport().scaling_3d_scale
 get_viewport().scaling_3d_scale=1.
 queue_redraw()
 await get_tree().process_frame
 await RenderingServer.frame_post_draw
 image=get_viewport().get_texture().get_image()
 get_viewport().scaling_3d_scale=original_scale
 taking=false
 if image==null or image.is_empty():
  status="No se pudo capturar. Prueba otra vez."
  queue_redraw()
  return
 image.convert(Image.FORMAT_RGB8)
 var stamp=Time.get_datetime_string_from_system().replace(":","-")
 var filename="Aetheria-"+stamp+".png"
 if OS.has_feature("web"):
  var payload=Marshalls.raw_to_base64(image.save_png_to_buffer())
  var browser=JavaScriptBridge.get_interface("window")
  if JavaScriptBridge.eval("typeof window.guardianShowPhoto === 'function'"):
   browser.guardianShowPhoto(payload,filename)
   status="Foto lista para compartir"
  else:status="No se pudo abrir la vista previa"
 else:
  preview=ImageTexture.create_from_image(image)
  saved_path="user://"+filename
  status="Foto lista"
 queue_redraw()

func save_native():
 if image==null:return
 if image.save_png(saved_path)==OK:
  status="Guardada: "+saved_path.get_file()
  OS.shell_open(ProjectSettings.globalize_path(saved_path).get_base_dir())
 else:status="No se pudo guardar"
 queue_redraw()
