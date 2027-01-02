extends SceneTree
func _initialize():
 call_deferred("run")
func run():
 var w=preload("res://valle.tscn").instantiate()
 w.pact_file="user://test-pacto-"+str(Time.get_ticks_usec())+".cfg"
 root.add_child(w)
 var random_roll=w.combat.roll_critical
 w.combat.roll_critical=func():return 99
 w.hud.set_anchors_preset(Control.PRESET_TOP_LEFT)
 w.hud.size=Vector2(1280,640)
 # The photo mode must never change gameplay or leave a stale camera.
 var photo=w.photo
 photo.size=Vector2(1280,640)
 var old_camera=w.cam.global_transform
 var old_fov=w.cam.fov
 var old_pos=w.hero.position
 var old_t=w.t
 var old_life=w.duel.life
 photo.enter()
 assert(photo.active and not w.hud.visible and photo.visible)
 w._process(.1)
 assert(w.t==old_t and w.hero.position==old_pos and w.duel.life==old_life)
 photo.zoom(1.3)
 assert(w.cam.fov<old_fov)
 photo.angle+=.45
 photo.frame_camera()
 assert(not w.cam.global_transform.is_equal_approx(old_camera))
 photo.actor_visible=false
 w.hero.hide()
 photo.leave()
 assert(w.hud.visible and not photo.active and w.hero.visible)
 assert(w.cam.global_transform.is_equal_approx(old_camera) and is_equal_approx(w.cam.fov,old_fov))
 print("PASS photo mode")
 var merged=w.hero.find_child("RosaAstral",true,false)
 assert(merged.mesh.get_surface_count()==1 and merged.mesh.surface_get_array_len(0)>100)
 assert(w.hero.find_children("Borcegui","",true,false).size()==2)
 assert(w.hero.find_children("Nudillos","",true,false).size()==2)
 for i in 6:w.adapt_scale(48)
 assert(w.scale_step==3)
 for i in 30:w.adapt_scale(60)
 assert(w.scale_step==0)
 print("PASS body and scaling")
 for style in [1,2,3,4,5,0,1]:
  w.wardrobe.select(style)
  assert(w.portrait_rig.nose.visible==(style!=1))
  assert(w.wardrobe.original[0].visible==(style==0))
  if style:assert(w.wardrobe.fall.get_child_count()==1 and w.wardrobe.curls.get_child_count()==1)
  if style>1:
   var rigged=w.wardrobe.hugo.skeleton
   var torso_mesh=rigged.get_node("Body")
   assert(rigged.get_bone_count()==13 and torso_mesh.skin.get_bind_count()==13)
   assert(torso_mesh.mesh.surface_get_material(0).get_shader_parameter("paint").resource_path=="res://skin%d.webp"%style)
   w.wardrobe.animate(.02,.8)
   w.wardrobe.hugo.sync(w)
   assert(w.wardrobe.mantle.get_child_count()==1)
 print("PASS five guardians")
 assert(w.head.scale.y>.51 and w.head.scale.y<.59)
 assert(w.wardrobe.curls.get_child(0).mesh.surface_get_array_len(0)>2000)
 assert(w.wardrobe.hugo.boot_laces.size()==2)
 for limb in w.limbs:assert(absf(limb[2].position.x)<.22)
 assert(w.wardrobe.hugo.tails.size()==2 and is_equal_approx(w.leg_segment,.407))
 for limb in w.limbs:assert(absf(limb[2].position.x)<.19 and is_equal_approx(limb[4].position.y,-w.leg_segment))
 print("PASS Hugo proportions and tailoring")
 var actor=w.wardrobe.hugo
 var bones=actor.skeleton
 assert(bones.get_bone_count()==13 and actor.drivers.size()==13)
 var model=bones.get_node("Body")
 assert(model.skin.get_bind_count()==13 and model.mesh.get_surface_count()==2)
 var paint=model.mesh.surface_get_material(0).get_shader_parameter("paint")
 assert(paint.get_width()==800 and paint.get_height()==690)
 for slot in w.starter:
  for item in slot:assert(item.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV].size()>0)
 var blended=0
 for surface in 2:
  var data=model.mesh.surface_get_arrays(surface)
  var weights=data[Mesh.ARRAY_WEIGHTS]
  assert(weights.size()==4*data[0].size())
  for k in range(0,weights.size(),4):
   assert(absf(weights[k]+weights[k+1]-1.)<.0001)
   if weights[k+1]>.01 and weights[k]>.01:blended+=1
 assert(blended>200)
 var arms=model.mesh.surface_get_arrays(1)
 for forearm in [8,12]:
  var center=0
  for k in arms[0].size():
   if arms[Mesh.ARRAY_BONES][4*k]!=forearm-1:continue
   var local=model.skin.get_bind_pose(forearm)*arms[0][k]
   var influence=arms[Mesh.ARRAY_WEIGHTS][4*k]
   if absf(local.y)<.001:
    assert(absf(influence-.5)<.01)
    center+=1
   if local.y>.07:assert(influence>.99)
   if local.y<-.07:assert(influence<.01)
  assert(center>=28)
 print("PASS Hugo elbows")
 var knee=w.limbs[0][1]
 var saved_knee=knee.transform
 knee.rotate_x(-.83)
 actor.sync(w)
 assert(bones.get_bone_pose(6).is_equal_approx(knee.transform))
 knee.transform=saved_knee
 actor.sync(w)
 print("PASS Hugo skin ",blended," blended vertices")
 var rig=w.portrait_rig
 assert(not rig.nose.visible and rig.eyes[0].get_child(0).mesh is SphereMesh)
 assert(w.wardrobe.curls.get_child(0).material_override.get_shader_parameter("surface_kind")==2)
 assert(rig.eyes.size()==2 and w.head.scale.x<.9)
 rig.pose(3.1,.1,0.,0.,0.)
 assert(rig.eyes[0].scale.y<.1)
 rig.pose(4.,.2,1.,0.,1.)
 assert(rig.eyes[1].scale.y>.6 and rig.brows[1].rotation.z>.3)
 rig.pose(4.,.2,0.,1.,0.)
 assert(rig.mouth[0].scale.y>.025)
 w.dist=32
 w.update_tiles()
 assert(not w.sun.shadow_enabled)
 w.dist=120
 w.update_tiles()
 assert(w.sun.shadow_enabled)
 print("PASS portrait and shadows")
 assert(w.hud.portraits.get_size()==Vector2(800,160))
 assert(not w.hud.level_rect().intersects(w.hud.duel_rect()))
 assert(not w.hud.duel_rect().intersects(w.hud.bag_rect()))
 var saved_reach=w.reach
 for distance in [24,32,64,112,120]:
  w.dist=distance
  for zoom in [2.4,4.35,10.]:
   w.reach=zoom
   w.update_lens()
   assert(w.lens.visible)
   assert(w.lens.material_override.get_shader_parameter("range_m")<distance)
   if w.lens.visible:assert(is_equal_approx(w.lens.material_override.get_shader_parameter("focus_m"),zoom))
 w.reach=saved_reach
 w.update_lens()
 print("PASS focus and portraits")
 w.auto_mode=false
 w.dist=120
 w.update_sky(0.)
 assert(w.cinematic and w.heavens.get_shader_parameter("solar").y>0.)
 w.update_sky(900.)
 assert(w.heavens.get_shader_parameter("solar").y<-.8 and w.cam.environment.ambient_light_energy<.5)
 w.update_sky(540.)
 assert(w.cycle==0.)
 w.dist=112
 w.update_sky(0.)
 assert(not w.cinematic and w.cam.environment.sky.sky_material==w.daylight)
 print("PASS Ultra sky")
 assert(w.lens.material_override.get_shader_parameter("canopy").get_width()==512)
 assert(w.lens.material_override.get_shader_parameter("gaps")==w.detail_map)
 print("PASS canopy ray volume and four custom skins")
 assert(w.detail_map.get_width()==256 and w.detail_map.get_image().has_mipmaps())
 var crowns=w.tiles.filter(func(row):return row[2]==3)
 assert(not crowns.is_empty() and crowns[0][0].multimesh.mesh.get_faces().size()<w.meshes[2].get_faces().size())
 var leaves=crowns[0][0].material_override.get_shader_parameter("leaves")
 var sheet=leaves.get_image()
 assert(sheet.has_mipmaps() and sheet.get_pixel(0,0).a==0.)
 var leaf_coverage=0
 for y in range(0,256,4):
  for x in range(0,256,4):
   if sheet.get_pixel(x,y).a>.5:leaf_coverage+=1
 assert(leaf_coverage>1500 and leaf_coverage<3000)
 for row in crowns:
  var canopy=row[0]
  assert(canopy.material_override.get_shader_parameter("leaves")==leaves)
  assert(canopy.multimesh.mesh.get_faces().size()==72)
  assert(canopy.extra_cull_margin>=.4)
  var caster=canopy.get_child(0)
  assert(caster.multimesh==canopy.multimesh and caster.material_override.get_shader_parameter("shadow_mask"))
  assert(caster.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY)
 assert(w.meadow_detail.surface_get_array_len(0)==27+3*w.EXTRA_BLADES)
 print("PASS dense meadow and filtered canopy shadows")
 print("PASS wind foliage")
 var forest_probe=w
 var saved_stream=w.rng.state
 var old_sources=w.route_art.sources.size()
 var old_blocks=w.blocks.size()
 var forms={}
 for i in 20:
  forest_probe.tree(i*4.,-5.,1.)
  var tips=[]
  for key in forest_probe.groups:
   if key.y==3:
    for spray in forest_probe.groups[key]:tips.append(spray[0].origin)
  var surface=forest_probe.wood_cells.values()[0][0].commit()
  var verts=surface.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
  forms[verts.size()]=true
  var ends=0
  for v in verts:
   for anchor in tips:
    if v.distance_to(anchor)<.005:
     ends+=1
     break
  var branches=(verts.size()-54)/39
  assert(branches>=3 and branches<=7 and ends==9+branches*11)
  forest_probe.groups.clear()
  forest_probe.wood_cells.clear()
 assert(forms.size()>=4)
 w.rng.state=saved_stream
 w.blocks.resize(old_blocks)
 w.route_art.sources.resize(old_sources)
 print("PASS tapered trees, anchored tips and varied branching ",forms.size())
 assert(w.plots.size()==25)
 var initial_plots=w.plots.values()
 var saved_plot_pos=w.hero.position
 w.hero.position.x+=11.
 w.update_meadow()
 for plot in w.plots.values():assert(plot in initial_plots and plot.multimesh.visible_instance_count<=400)
 w.hero.position=saved_plot_pos
 w.update_meadow()
 print("PASS reusable meadow plots")
 assert(w.route_art.lamps.size()==16 and w.route_art.inn.length()<84.)
 assert(w.route_art.pool.size()==14 and not w.route_art.sources.is_empty())
 var sample=w.route_art.pool[0]
 sample[0].position=w.hero.position+Vector3.UP
 sample[0].visible=true
 for frame in 40:w.route_art.tick(w,.05)
 assert(sample[3]>0. and sample[0].position.x>w.hero.position.x)
 print("PASS route and drift")
 var house=w.route_art
 var porch=house.inn+Vector3(-4.,0,0)
 assert(absf(house.floor_level(porch,house.inn.y+2.55,-INF)-house.inn.y-2.50256)<.01)
 assert(house.collide(w,porch,house.inn.y+1.).x<porch.x)
 assert(w.stones.size()==51)
 for c in w.columns:
  var solid=w.arch_collision(c+Vector3.BACK*.9,c.y+5.49)
  assert(solid.z-c.z>1.07)
 for face in 4:
  w.reset_motion()
  var frame=Basis(Vector3.UP,face*PI*.5)
  w.hero.position=house.inn+frame*Vector3(2.5 if face%2 else 1.5,0.,3.51 if face%2 else 4.51)
  w.feet_y=w.height(w.hero.position.x,w.hero.position.z)
  w.hero.position.y=w.feet_y
  assert(w.available_grip()==w.routes.size())
  w.grab(w.available_grip())
  for n in 600:
   w.climb(Vector2.UP,.016)
   if w.route<0:break
  assert(w.route<0 and w.feet_y>house.inn.y+3.68)
 for point in [porch,house.inn+Vector3.BACK]:
  w.reset_motion()
  w.hero.position=point+Vector3.UP*9.
  w.feet_y=w.hero.position.y
  w.lift=9.
  w.vertical=-14.
  for n in 14:w.locomotion(Vector3.ZERO,.05)
  assert(absf(w.feet_y-house.floor_level(point,point.y+9.,-INF))<.01 and w.lift==0.)
 print("PASS inn and arches")
 w.zoom_distance=10.
 w.hero.position=house.inn+Vector3.UP*6.22
 w.feet_y=w.hero.position.y
 w.yaw=0.
 for frame in 130:w._process(.016)
 assert(w.reach>9.9)
 w.zoom_distance=4.35
 w.reach=4.35
 print("PASS roof zoom")
 for idx in 6:
  var outward=Vector3.LEFT if idx%2==0 else Vector3.RIGHT
  var base=w.columns[idx]
  w.reset_motion()
  w.hero.position=base+outward*1.35+Vector3.UP*3.98
  w.feet_y=w.hero.position.y
  w.grab(idx+1)
  for n in 180:
   w.climb(Vector2.UP,.016)
   if w.route<0:break
  for n in 30:w.locomotion(Vector3.ZERO,.016)
  assert(w.arch_entry()==idx and absf(w.hero.position.z-base.z)<.02)
  w.departure=0.
  w.grab(w.available_grip())
  for n in 400:
   var previous=w.hero.position
   w.climb(Vector2.UP,.016)
   if w.arch_step>.65 and w.arch_step<4.65:
    assert(w.hero.position.distance_to(previous)<.04)
    for j in 2:
     var stride=w.arch_stride(w.arch_step,j)
     if stride.y>.001:continue
     var hand=w.limbs[j][5].to_global(Vector3(0,-.295,0))
     var block=roundi(stride.x+1.69)
     var stone=w.stones[int(idx/2)*17+(block if idx%2 else 16-block)]
     var d=hand-stone[0]
     var normal=Vector3(stone[1][0].x,stone[1][0].y,0.)
     assert(absf(d.dot(normal)-.588)<.006 and absf(d.z)<.80)
     assert(absf(d.dot(Vector3(-normal.y,normal.x,0)))<.376)
   if w.arch_step>1. and w.arch_step<7.:assert(w.hero.basis.z.dot(outward)>.99)
   if w.route<0:break
  for n in 30:w.locomotion(Vector3.ZERO,.016)
  assert(w.route<0 and w.feet_y>base.y+9.85 and w.lift==0.)
 print("PASS six arch approaches")
 w.reset_motion()
 w.hero.position=Vector3.ZERO
 w.t=.7
 for settle in 40:w.locomotion(Vector3.ZERO,.016)
 var shoulder=w.limbs[1][2].global_position
 var heel_idle=w.limbs[1][4].global_position
 w.t=4.
 w.locomotion(Vector3.ZERO,.016)
 assert(shoulder.distance_to(w.limbs[1][2].global_position)>.03)
 assert(heel_idle.distance_to(w.limbs[1][4].global_position)<.002)
 print("PASS meadow and idle")
 w.t=0.
 w.reset_motion()
 w.auto_mode=true
 w.dist=64
 for i in 2:w.adapt_scale(55)
 assert(w.scale_step==1)
 for i in 10:w.adapt_scale(60)
 assert(w.scale_step==0)
 for i in 3:w.benchmark(22)
 assert(w.dist==56)
 for i in 7:w.benchmark(60)
 assert(w.dist==64)
 for i in 50:w.benchmark(18)
 assert(w.dist==24)
 w.update_tiles()
 var near=w.tiles.filter(func(a):return a[0].visible).size()
 for i in 100:w.benchmark(60)
 assert(w.dist==120)
 var far=w.tiles.filter(func(a):return a[0].visible).size()
 assert(far>near)
 w.auto_mode=false
 for i in 20:w.benchmark(15)
 assert(w.dist==120)
 var e=InputEventScreenTouch.new()
 e.index=0
 e.position=Vector2(120,500)
 e.pressed=true
 w.hud._input(e)
 var drag=InputEventScreenDrag.new()
 drag.index=0
 drag.position=Vector2(120,420)
 w.hud._input(drag)
 for i in 60:w._process(.016)
 assert(w.hero.position.z < -3)
 e.index=1
 e.position=Vector2(850,420)
 w.hud._input(e)
 drag.index=1
 drag.relative=Vector2(80,40)
 drag.position=e.position+drag.relative
 w.hud._input(drag)
 assert(w.yaw<-.3 and w.pitch>.2)
 assert(w.stick==Vector2.UP)
 e.pressed=false
 w.hud._input(e)
 assert(w.orbit==-1 and w.stick==Vector2.UP)
 e.index=0
 w.hud._input(e)
 assert(w.joystick==-1 and w.stick==Vector2.ZERO)
 var saved_yaw=w.yaw
 e.pressed=true
 for finger in [0,1]:
  e.index=finger
  e.position=Vector2(560+finger*170,250)
  w.hud._input(e)
 drag.index=1
 drag.position=Vector2(900,250)
 w.hud._input(drag)
 assert(w.zoom_distance<2.2 and w.yaw==saved_yaw)
 drag.position=Vector2(645,250)
 w.hud._input(drag)
 assert(w.zoom_distance>8. and w.yaw==saved_yaw)
 e.pressed=false
 for finger in [0,1]:
  e.index=finger
  w.hud._input(e)
 assert(w.orbit==-1 and w.hud.pinch_id==-1)
 w.zoom_distance=4.35
 print("PASS pinch zoom")
 for reverse in [false,true]:
  w.hud.reset()
  w.zoom_distance=4.35
  var points=[Vector2(470,441),Vector2(786,436)]
  if reverse:points.reverse()
  e.pressed=true
  for i in 2:
   e.index=i
   e.position=points[i]
   w.hud._input(e)
  assert(w.hud.pinch_id==1 and w.joystick==-1)
  drag.index=0
  drag.position=points[0]+Vector2(105 if reverse else -105,0)
  w.hud._input(drag)
  assert(w.zoom_distance<3.4 and w.yaw==saved_yaw)
  drag.position=points[0]+Vector2(-105 if reverse else 105,0)
  w.hud._input(drag)
  assert(w.zoom_distance>6. and w.yaw==saved_yaw)
  e.pressed=false
  for i in 2:
   e.index=i
   w.hud._input(e)
  assert(w.orbit==-1 and w.hud.pinch_id==-1 and w.stick==Vector2.ZERO)
 w.zoom_distance=4.35
 e.position=Vector2(730,250)
 print("PASS cross-screen pinch")
 w.hud.web_pinch([1,1.])
 w.hud.web_pinch([2,1.5])
 assert(is_equal_approx(w.zoom_distance,2.9) and w.hud.zoom_badge>0.)
 w.hud.web_pinch([2,.5])
 assert(is_equal_approx(w.zoom_distance,5.8))
 w.hud.web_pinch([0,1.])
 assert(not w.hud.web_pinching)
 w.zoom_distance=4.35
 print("PASS browser zoom bridge")
 w.hud.web_pinch([1,1.])
 e.index=7
 e.pressed=true
 e.position=w.hud.action_center(0)
 w.hud._input(e)
 assert(w.jump_requested)
 w.jump_requested=false
 e.position=w.hud.action_center(1)
 w.hud._input(e)
 assert(w.dash_requested)
 w.dash_requested=false
 for kick in [false,true]:
  e.position=w.hud.kick_center() if kick else w.hud.grip_center()
  w.hud._input(e)
  assert(w.combat.queued.back()==kick)
  w.combat.queued.clear()
 e.position=w.hud.block_center()
 w.hud._input(e)
 assert(w.duel.defending)
 e.pressed=false
 w.hud._input(e)
 assert(not w.duel.defending)
 w.hud.web_pinch([0,1.])
 e.position=Vector2(730,250)
 print("PASS action priority during browser pinch")
 e.index=8
 e.pressed=true
 w.hud._input(e)
 drag.index=8
 drag.position=e.position+Vector2(2,0)
 w.hud._input(drag)
 assert(is_equal_approx(w.yaw,-.41))
 w.hud.reset()
 w.hero.position=Vector3.ZERO
 w.speed=0.
 w.pitch=.118
 w.yaw=0.
 w.reach=4.35
 w.stick=Vector2.UP
 var peak=0.
 var nearest=4.35
 for i in 1800:
  var prev=w.cam.position
  w.yaw+=.012 if i%500<300 else -.018
  w._process(1./60)
  if i>0:peak=maxf(peak,prev.distance_to(w.cam.position))
  nearest=minf(nearest,w.reach)
 print("Camera peak step (m): ",peak," nearest: ",nearest)
 assert(peak<.30 and nearest<2.)
 for hz in [30,60,120]:
  var dt=1./hz
  w.reset_motion()
  w.yaw=0.
  w.hero.position=Vector3.ZERO
  w.stick=Vector2.UP
  w._process(dt)
  assert(w.hero.position.z<0)
  for i in hz/2:w._process(dt)
  assert(w.velocity.length()>4.99)
  w.stick=Vector2.RIGHT
  w._process(dt)
  assert(w.velocity.x>0 and w.velocity.z<0)
  for i in hz/2:w._process(dt)
  var start=w.hero.position.x
  w.stick=Vector2.ZERO
  for i in hz/4:w._process(dt)
  var brake=w.hero.position.x-start
  assert(brake>.239 and brake<.242 and w.velocity==Vector3.ZERO)
  w.jump_requested=true
  var top=0.
  for i in hz:
   w._process(dt)
   top=maxf(top,w.lift)
  assert(top>1.16 and top<1.18 and w.lift==0.)
  print(hz," Hz brake (m) ",brake," jump (m) ",top)
 w.reset_motion()
 w.hero.position=Vector3.ZERO
 e.index=0
 e.position=Vector2(120,500)
 w.hud._input(e)
 drag.index=0
 drag.position=Vector2(120,420)
 w.hud._input(drag)
 e.index=1
 e.position=Vector2(850,220)
 w.hud._input(e)
 e.index=2
 e.position=w.hud.action_center(1)
 w.hud._input(e)
 for i in 12:w._process(1./60)
 assert(w.hero.position.z < -2. and w.cooldown>0)
 e.pressed=false
 w.hud._input(e)
 e.pressed=true
 w.hud._input(e)
 w._process(1./60)
 assert(w.dash_time==0.)
 e.pressed=false
 w.hud._input(e)
 e.position=w.hud.action_center(0)
 e.pressed=true
 w.hud._input(e)
 w._process(1./60)
 assert(w.lift>0 and w.joystick==0 and w.orbit==1)
 w.hud.reset()
 assert(w.velocity==Vector3.ZERO and w.orbit==-1)
 var paused_at=w.hero.position
 var prev_size=w.hud.size
 w.hud.set_anchors_preset(Control.PRESET_TOP_LEFT)
 w.hud.size=Vector2(440,956)
 w.hud._input(e)
 w._process(.05)
 assert(w.hud.portrait() and w.hero.position==paused_at and w.joystick==-1 and w.orbit==-1)
 for screen in [Vector2(1390,640),Vector2(1280,640),Vector2(1280,960)]:
  w.hud.size=screen
  w.hud.left_pad=90
  w.hud.right_pad=90
  w.hud.bottom_pad=35
  assert(not w.hud.portrait())
  for i in 2:
   var center=w.hud.action_center(i)
   assert(center.x+64<=screen.x-90 and center.y+64<=screen.y-35)
 w.hud.size=prev_size
 print("PASS landscape")
 # A large, rotated boulder behind the starting point on the live map.
 var boulder=w.rocks.filter(func(r):return r[0].distance_to(Vector3(1.79,1.14,7.31))<.1)[0]
 var c=boulder[0]
 for hz in [30,60,120]:
  var dt=1./hz
  for mode in 3:
   w.reset_motion()
   w.hero.position=c+Vector3.BACK*2.4
   w.jump_requested=mode!=0
   for i in hz:
    var direction=Vector3.ZERO if mode==2 and i>=roundi(hz*.506) else Vector3.FORWARD
    w.locomotion(direction,dt)
    assert(w.feet_y>=w.support_y-.001)
   if mode==0:assert(w.hero.position.z>c.z+.9)
   if mode==1:assert(w.hero.position.z<c.z-2.)
   if mode==2:
    assert(w.lift==0 and absf(w.feet_y-c.y-boulder[2])<.01)
    var top=w.feet_y
    w.jump_requested=true
    for i in hz/4:w.locomotion(Vector3.ZERO,dt)
    assert(w.feet_y>top+.9)
    for i in hz:w.locomotion(Vector3.ZERO,dt)
    assert(absf(w.feet_y-top)<.01)
    var fell=false
    for i in hz:
     w.locomotion(Vector3.FORWARD,dt)
     if w.vertical<0:fell=true
    assert(fell and w.lift==0. and w.feet_y<c.y)
  w.reset_motion()
  w.hero.position=c+Vector3.BACK*2.4
  w.dash_requested=true
  for i in hz/2:w.locomotion(Vector3.FORWARD,dt)
  assert(w.hero.position.z>c.z+.9)
 print("PASS rock contacts")
 for hz in [30,60,120]:
  var dt=1./hz
  w.reset_motion()
  w.hero.position=Vector3.ZERO
  w.hero.rotation.y=0.
  var slip=0.
  var contacts=0
  for pace in [0.,.30,1.,0.]:
   for i in hz:
    var ankle=w.limbs[1][4]
    var before=ankle.global_position
    var prev=w.travel
    w.t+=dt
    w.locomotion(Vector3.FORWARD*pace,dt)
    assert(w.scarf[0].is_equal_approx(w.collar.global_position))
    for j in w.LINKS:
     assert(absf(w.scarf[j].distance_to(w.scarf[j+1])-w.LENGTH)<.001)
    if i>hz*.4 and prev<w.travel and w.travel<(.265 if pace==1. else .60) and pace>0:
     slip+=absf(ankle.global_position.z-before.z)
     contacts+=1
   var tail=w.scarf[-1]-w.scarf[0]
   if pace==0.:assert(tail.y<-.50)
   if pace==1.:
    assert(tail.z>.45 and w.hair_bend.x<-.08)
    assert(w.locks.size()==25 and not w.locks[0].rotation.is_equal_approx(w.locks[1].rotation))
  assert(contacts>0 and slip/contacts<.005)
  print(hz," Hz mean stance drift per sample: ",slip/contacts)
  w.jump_requested=true
  for i in hz:
   w.t+=dt
   w.locomotion(Vector3.RIGHT if i<hz*.5 else Vector3.LEFT,dt)
   assert(w.scarf[-1].is_finite() and w.hair_bend.length()<.6)
 assert(w.hero.find_child("RosaAstral",true,false)!=null)
 assert(w.cloth.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()==432)
 print("PASS gait and cloth")
 # Keep the original single jump height above, then exercise the extra press.
 var ramp=w.rocks.filter(func(r):return r[0].distance_to(Vector3(5.84,1.46,5.56))<.1)[0]
 for hz in [30,60,120]:
  var dt=1./hz
  w.reset_motion()
  w.hero.position=Vector3.ZERO
  w.hero.rotation.y=0.
  var highest=0.
  for i in range(hz+hz/3):
   w.jump_requested=i==0 or i==hz/3 or i==hz/2
   var prior=w.vertical
   w.locomotion(Vector3.ZERO,dt)
   if i==0:assert(w.air_jump)
   if i==hz/3:assert(not w.air_jump and w.vertical>3.)
   if i==hz/2:assert(w.vertical<prior)
   highest=maxf(highest,w.lift)
  assert(highest>1.65 and highest<1.67 and w.lift==0.)
  w.jump_requested=true
  for i in hz/2:w.locomotion(Vector3.ZERO,dt)
  assert(w.air_jump and w.vertical<0.)
  w.jump_requested=true
  w.locomotion(Vector3.ZERO,dt)
  assert(w.vertical>3. and not w.air_jump)
  w.reset_motion()
  w.hero.position=Vector3.ZERO
  w.dash_requested=true
  w.locomotion(Vector3.FORWARD,dt)
  assert(not w.dash_ready() and w.cooldown==1.)
  for i in hz-1:w.locomotion(Vector3.ZERO,dt)
  assert(not w.dash_ready())
  w.locomotion(Vector3.ZERO,dt)
  assert(w.dash_ready() and w.dash_flash>0.)
  for side in [Vector3.BACK,Vector3.FORWARD]:
   w.reset_motion()
   w.hero.position=ramp[0]+side*1.35
   var peak_y=-100.
   for i in 3*hz/4:
    w.locomotion(-side*.65,dt)
    peak_y=maxf(peak_y,w.feet_y)
   var end=(w.hero.position-ramp[0]).dot(side)
   if side==Vector3.BACK:
    assert(end<-.70 and absf(peak_y-ramp[0].y-ramp[2])<.01)
   else:assert(end>.6)
  print(hz," Hz double jump (m) ",highest)
 print("PASS boost, cooldown and ramp")
 assert(w.rock_planes.size()>0)
 var max_gap=0.
 var checked=0
 for stone in w.rocks:
  if stone[0].length()>15 or stone[2]<.16:continue
  w.reset_motion()
  w.hero.rotation.y=0.
  w.hero.position=stone[0]
  for i in 18:w.locomotion(Vector3.ZERO,1./60)
  for limb in w.limbs:
   var gap=10.
   for x in [-.10,0.,.10]:
    for z in [-.205,-.10,0.,.113]:
     var pt=limb[4].to_global(Vector3(x,-.0805,z))
     gap=minf(gap,pt.y-w.sole_surface(pt))
   max_gap=maxf(max_gap,absf(gap))
   checked+=1
 assert(checked>=20 and max_gap<.005)
 assert(w.columns.size()==6)
 for pillar in w.columns:
  for i in 8:
   var axis=Vector3.FORWARD.rotated(Vector3.UP,i*PI/4.)
   var pos=pillar+axis*2.4
   for j in 22:
    pos=w.resolve_column(pos-axis*.095,pillar,pillar.y)
    var d=Vector2(pos.x-pillar.x,pos.z-pillar.z)
    assert((d-d.clamp(-Vector2.ONE,Vector2.ONE)).length()>=w.BODY_RADIUS-.0001)
   assert(pos.distance_to(pillar)>1.27)
  var corner=pillar+Vector3(.96,0,.96)
  assert(w.resolve_column(corner,pillar,pillar.y+.50).is_equal_approx(corner))
  assert(w.surface(corner)>=pillar.y+.489)
 print("PASS sole and pillar contacts: ",checked," boots, max gap ",max_gap)
 assert(w.routes.size()==7)
 var reach_error=0.
 var moves=[0,0,0,0]
 var compression=0.
 for idx in w.routes.size():
  var rows=w.routes[idx][0]
  w.reset_motion()
  w.hero.position=rows[0]+Vector3(0,0,1.4)
  for i in 35:w.locomotion(Vector3.FORWARD,1./60)
  assert(w.available_grip()==idx)
  w.grip_requested=true
  for i in 22:w.locomotion(Vector3.ZERO,1./60)
  assert(w.route==idx)
  var anchor=w.hero.position
  for i in 8:w.locomotion(Vector3.RIGHT,1./60)
  assert(w.hero.position.x>anchor.x+.1)
  for i in 50:w.locomotion(Vector3.FORWARD,1./60)
  var high=w.hero.position.y
  for i in 23:w.locomotion(Vector3.BACK,1./60)
  assert(w.route==idx and w.hero.position.y<high)
  # Four sequential placements per pitch, plus the final mantle.
  for i in range(60*(rows.size()+1)):
   w.locomotion(Vector3.FORWARD,1./60)
   if w.route<0:break
   if w.mantle:continue
   assert(w.planted.count(true)>=3)
   for k in 4:
    if not w.planted[k]:
     moves[k]+=1
     continue
    var limb=w.limbs[k/2]
    var pt=limb[4].global_position-Vector3(0,.081,.203) if k%2 else limb[5].to_global(Vector3(0,-.295,0))-Vector3(0.,-.012,.048)
    reach_error=maxf(reach_error,pt.distance_to(w.targets[k]))
   compression=maxf(compression,absf(w.limbs[0][1].rotation.x-w.limbs[1][1].rotation.x))
  for i in 20:w.locomotion(Vector3.ZERO,1./60)
  assert(w.route==-1 and absf(w.feet_y-rows[-1].y)<.01 and w.lift==0.)
 for hz in [30,60,120]:
  var dt=1./hz
  for leap in [false,true]:
   w.reset_motion()
   w.hero.position=w.wall+Vector3.BACK*1.25
   w.jump_requested=true
   for i in hz/4:w.locomotion(Vector3.ZERO,dt)
   w.grip_requested=true
   for i in hz/2:w.locomotion(Vector3.ZERO,dt)
   assert(w.route==0)
   var hold=w.hero.position
   for i in hz/2:w.locomotion(Vector3.ZERO,dt)
   assert(w.hero.position.is_equal_approx(hold))
   w.jump_requested=leap
   w.dash_requested=not leap
   w.locomotion(Vector3.ZERO,dt)
   if leap:
    assert(w.leaping and w.route==0)
    for i in hz:w.locomotion(Vector3.ZERO,dt)
    assert(w.route==0 and w.feet_y>hold.y+.5 and absf(w.hero.position.z-hold.z)<.2)
    w.grip_row=w.routes[0][0].size()-1
    w.jump_requested=true
   else:assert(w.route==-1 and w.vertical<0.)
   for i in hz*2:w.locomotion(Vector3.ZERO,dt)
   assert(w.route==-1 and w.lift==0. and w.hero.position.z>w.wall.z+1.)
 w.reset_motion()
 w.hero.position=w.wall+Vector3.FORWARD*1.20
 w.locomotion(Vector3.ZERO,.016)
 assert(w.available_grip()==-1)
 print("Contact error ",reach_error," transfers ",moves," knee difference ",compression)
 assert(reach_error<.012 and moves.min()>50 and compression>.5)
 # Near misses must neither start nor reverse a vertical step.
 for idx in [0,1]:
  for direction in [-1,1]:
   w.reset_motion()
   w.hero.position=w.routes[idx][0][4]+Vector3.BACK*.35
   w.feet_y=w.routes[idx][0][4].y-w.HANG
   w.grab(idx)
   for tick in 22:w.climb(Vector2.ZERO,1./60)
   assert(w.grip_row==4)
   for y in [.01,.40,.80,.93]:
    for tick in 60:w.climb(Vector2(0,y*direction),1./60)
    assert(w.grip_row==4 and w.next_row==4 and w.progress==1.)
   for tick in 60:w.climb(Vector2(.8,.6*direction),1./60)
   assert(w.grip_row==4 and w.next_row==4)
   if idx:assert(w.ring>.5)
   for tick in 24:w.climb(Vector2.ZERO,1./60)
   for tick in 10:w.climb(Vector2(0,.96*direction),1./60)
   assert(w.next_row==4-direction)
   w.climb(Vector2(0,-.93*direction),1./60)
   assert(w.next_row==4-direction)
   w.climb(Vector2(0,-direction),1./60)
   assert(w.next_row==4)
 print("PASS climbing")
 var corner_error=0.
 for idx in range(1,7):
  var center=w.columns[idx-1]
  for face in 8:
   w.reset_motion()
   w.hero.position=center+w.rim(face)*1.25
   w.locomotion(Vector3.ZERO,1./60)
   assert(w.available_grip()==idx)
   w.grab(idx)
   for tick in 20:w.climb(Vector2.ZERO,1./60)
   assert(w.hero.basis.z.dot(w.rim(face).normalized())>.999)
  for direction in [-1,1]:
   w.reset_motion()
   w.yaw=0.
   w.hero.position=center+Vector3.BACK*1.1
   w.feet_y=w.routes[idx][0][5].y-w.HANG
   w.grab(idx)
   for tick in 20:w.climb(Vector2.ZERO,1./60)
   var last=w.targets.duplicate()
   var fixed=w.planted.duplicate()
   for tick in 500:
    var prev=w.hero.position
    w.locomotion(Vector3(direction,0,0).rotated(Vector3.UP,w.yaw),1./60)
    assert(w.route==idx and w.planted.count(true)>=3)
    assert(prev.distance_to(w.hero.position)<.105)
    for k in 4:
     if w.planted[k]:
      if fixed[k]:assert(last[k].distance_to(w.targets[k])<.001)
      var limb=w.limbs[k/2]
      var pos=limb[4].global_position-w.hero.basis*Vector3(0,.081,.203) if k%2 else limb[5].to_global(Vector3(0,-.295,0))-w.hero.basis*Vector3(0.,-.012,.048)
      corner_error=maxf(corner_error,pos.distance_to(w.targets[k]))
     last[k]=w.targets[k]
     fixed[k]=w.planted[k]
   assert(direction*w.yaw>=TAU and direction*w.ring>=8.)
   for tick in 24:w.climb(Vector2.ZERO,1./60)
   assert(w.planted.count(true)==4)
 print("PASS perimeter: 48 entries, 12 circuits. Max contact error ",corner_error)
 assert(corner_error<.012)
 w.reset_motion()
 w.yaw=0.

 print("PASS locomotion")
 w.collected=0
 w.reset_motion()
 w.hero.position=Vector3.ZERO
 w.update_pact(.016)
 assert(w.nearest_star==0 and w.collected==0)
 for i in [0,1,2,4,3]:
  var pos=w.sites[i]
  var before=w.collected
  w.hero.position=pos-Vector3.UP*4.
  w.update_pact(.016)
  assert(w.collected==before)
  if i>0:
   var idx=[-1,0,1,4,5][i]
   w.reset_motion()
   w.yaw=0.
   w.hero.position=w.routes[idx][0][0]+Vector3.BACK*1.4
   for tick in 35:w.locomotion(Vector3.FORWARD,1./60)
   w.grip_requested=true
   for tick in 800:
    w.locomotion(Vector3.FORWARD,1./60)
    w.update_pact(1./60)
    if w.route<0:break
  else:w.hero.position=pos
  w.update_pact(.016)
  assert(w.collected==(before|(1<<i)) and not w.stars[i].visible)
  w.collected=0
  w.load_pact()
  assert(w.collected==(before|(1<<i)))
 assert(w.nearest_star==-1 and w.collected==31)
 w.reset_motion()
 w.dash_requested=true
 w.locomotion(Vector3.RIGHT,.016)
 w.update_pact(.016)
 assert(w.sparks.any(func(s):return s.visible))
 for tick in 40:
  w.locomotion(Vector3.ZERO,.016)
  w.update_pact(.016)
 assert(w.sparks.all(func(s):return not s.visible))
 DirAccess.remove_absolute(ProjectSettings.globalize_path(w.pact_file))
 print("PASS pact")
 for hz in [30,60,120]:
  var dt=1./hz
  var sparring=w.combat
  w.reset_motion()
  w.yaw=0.
  w.hero.rotation.y=0.
  w.hero.position=sparring.target.position+Vector3.BACK*2.7
  w.locomotion(Vector3.ZERO,dt)
  sparring.attack()
  for tick in hz/2:w.locomotion(Vector3.ZERO,dt)
  assert(sparring.hp==100 and sparring.combo==0)
  w.hero.position=sparring.target.position+Vector3.BACK*.91
  w.locomotion(Vector3.ZERO,dt)
  var tap=InputEventScreenTouch.new()
  tap.pressed=true
  tap.position=w.hud.lock_center()
  w.hud._input(tap)
  assert(sparring.locked)
  tap.position=w.hud.grip_center()
  for count in 2:
   for hit in 3:
    w.hud._input(tap)
    for tick in roundi(hz*.31):w.locomotion(Vector3.ZERO,dt)
   for tick in roundi(hz*.39):w.locomotion(Vector3.ZERO,dt)
   assert(sparring.hp==(40 if count==0 else 0))
   if count==0:assert(sparring.damage==60)
  assert(sparring.respawn>0.)
  for tick in hz*2:w.locomotion(Vector3.ZERO,dt)
  assert(sparring.hp==100)
  sparring.attack()
  w.locomotion(Vector3.ZERO,dt)
  w.dash_requested=true
  for tick in hz/2:
   w.locomotion(Vector3.RIGHT,dt)
   w.update_pact(dt)
   if tick==3:assert(w.ribbons.get_surface_count()==1 and w.traces.size()>=2)
  assert(sparring.hp==100 and sparring.stage==-1)
  for tick in hz:w.update_pact(dt)
  assert(w.ribbons.get_surface_count()==0 and w.traces.is_empty())
  w.hero.position=Vector3.ZERO
  w.locomotion(Vector3.ZERO,dt)
  assert(not sparring.locked)
 print("PASS combat and ribbons")
 for hz in [30,60,120]:
  var dt=1./hz
  var fighter=w.combat
  w.reset_motion()
  w.yaw=0.
  w.hero.rotation.y=0.
  w.hero.position=fighter.target.position+Vector3.BACK*1.04
  w.locomotion(Vector3.ZERO,dt)
  var kick_tap=InputEventScreenTouch.new()
  kick_tap.position=w.hud.kick_center()
  kick_tap.pressed=true
  for i in 3:w.hud._input(kick_tap)
  assert(fighter.queued.size()==3)
  var sequence=[]
  var recoil=[0.,0.,0.]
  for tick in hz*2:
   w.locomotion(Vector3.ZERO,dt)
   if fighter.flash==.25:
    var n=sequence.size()
    assert(n<3 and fighter.kicking and fighter.stage==n)
    sequence.append(fighter.last_hit)
    var leg_idx=1 if n==1 else 0
    var boot=w.limbs[leg_idx][4].global_position-w.hero.position
    var support_boot=w.limbs[1-leg_idx][4].global_position-w.hero.position
    assert(boot.y>.84 and boot.z<-.58 and absf(boot.x)<.12)
    assert(support_boot.y<.15)
    if n==2:assert(w.torso.basis.z.z<-.8 and fighter.finisher)
   if fighter.flash>0.:
    var slot=sequence.size()-1
    recoil[slot]=maxf(recoil[slot],fighter.pivot.quaternion.get_angle())
  assert(sequence==[14,18,36] and fighter.hp==32)
  assert(recoil[2]>2.*recoil[1])
  fighter.attack()
  fighter.attack(true)
  for tick in roundi(hz*.75):w.locomotion(Vector3.ZERO,dt)
  assert(fighter.kicking and fighter.combo==1 and fighter.hp==6)
  fighter.attack(true)
  for tick in hz*2:w.locomotion(Vector3.ZERO,dt)
  assert(fighter.hp==100)
  fighter.attack(true)
  for tick in roundi(hz*.15):w.locomotion(Vector3.ZERO,dt)
  w.jump_requested=true
  w.locomotion(Vector3.ZERO,dt)
  assert(fighter.stage==-1 and fighter.queued.is_empty() and fighter.hp==100)
 print("PASS kick combos")
 # Check lateral wind-up, elbow bend, guard and kick recovery across frame rates.
 for hz in [30,60,120]:
  var dt=1./hz
  var opponent=w.combat
  for kicks in [false,true]:
   w.reset_motion()
   w.hero.rotation.y=0.
   w.hero.position=opponent.target.position+Vector3.BACK*1.04
   opponent.hp=100
   w.locomotion(Vector3.ZERO,dt)
   for i in 3:opponent.attack(kicks)
   var widths=[0.,0.,0.]
   var impacts=0
   for tick in hz*2:
    w.locomotion(Vector3.ZERO,dt)
    var index=opponent.stage
    if index<0:continue
    var which=1 if index==1 or (not kicks and index==2) else 0
    var limb=w.limbs[which]
    var tip=limb[4].global_position if kicks else limb[5].to_global(Vector3(0,-.295,0))
    var local=w.hero.to_local(tip)
    if not opponent.connected:widths[index]=maxf(widths[index],absf(local.x))
    if opponent.flash==.25:
     impacts+=1
     assert(widths[index]>(.35 if kicks else .295))
     assert(absf(local.x)<.12 and local.z<-.47)
     if not kicks:
      assert(limb[5].rotation.x>1.)
      var other=w.limbs[1-which][5].to_global(Vector3(0,-.295,0))
      assert(w.hero.to_local(other).y>1.24)
   assert(impacts==3)
   for tick in hz:w.locomotion(Vector3.ZERO,dt)
   assert(absf(w.torso.position.y-.82)<.001)
   assert(w.hero.basis.z.dot(Vector3.BACK)>.999)
   opponent.hp=100
 print("PASS hooks and lateral kicks")
 # In hero space a left heel crosses from -X to +X in front (-Z).
 # Require the torso and support shoe to turn with it, including at contact.
 for hz in [30,60,120]:
  var dt=1./hz
  var opponent=w.combat
  w.reset_motion()
  w.hero.rotation.y=.83
  w.hero.position=opponent.target.position+w.hero.basis.z*1.04
  for i in 3:opponent.attack(true)
  var start=Vector3.ZERO
  var previous_angle=0.
  var previous_heel=-INF
  var covered=0.
  var samples=0
  for tick in hz*2:
   w.locomotion(Vector3.ZERO,dt)
   if opponent.stage!=2:continue
   var phase=opponent.elapsed/opponent.KICK_LENGTHS[2]
   var heel=w.hero.to_local(w.limbs[0][4].global_position)
   var plant=w.limbs[1][4].global_position
   var angle=atan2(w.torso.basis.z.x,w.torso.basis.z.z)
   var delta=angle_difference(previous_angle,angle)
   if samples==0:start=plant
   assert(start.distance_to(plant)<.012)
   assert(delta<.003)
   if phase>.43 and phase<.71:
    assert(delta<-.025 and heel.x>previous_heel and heel.z<-.21)
    assert(w.limbs[1][4].global_basis.z.dot(w.torso.global_basis.z)>.72)
   previous_angle=angle
   previous_heel=heel.x
   covered+=delta
   samples+=1
  assert(samples>18 and absf(covered+TAU)<.09)
  opponent.hp=100
 print("PASS left spin")
 for hz in [30,60,120]:
  var dt=1./hz
  var duel=w.duel
  duel.life=100
  w.reset_motion()
  w.hero.position=Vector3.ZERO
  w.feet_y=0.
  var press=InputEventScreenTouch.new()
  press.index=3
  press.pressed=true
  press.position=w.hud.duel_rect().get_center()
  w.hud._input(press)
  assert(duel.active and w.combat.target==duel.enemy)
  var initial=duel.enemy.position
  for tick in hz*4:
   w._process(dt)
   if duel.life<100:break
  assert(w.hud.incoming.back().caption=="−14" and w.hud.incoming.back().px>=68)
  var hit_stamp=w.hud.incoming.back().start
  assert(duel.life==86 and initial.distance_to(duel.enemy.position)>1.)
  press.position=w.hud.block_center()
  w.hud._input(press)
  assert(duel.defending)
  for tick in hz*3:w._process(dt)
  assert(w.hud.incoming.is_empty() or w.hud.incoming.back().start==hit_stamp)
  assert(duel.life==86 and duel.count>=2)
  press.pressed=false
  w.hud._input(press)
  assert(not duel.defending)
  for tick in hz*4:
   w._process(dt)
   if duel.state=="windup" and duel.timer<.14:break
  press.pressed=true
  w.hud._input(press)
  for tick in hz/4:w._process(dt)
  assert(duel.state=="stunned" and duel.life==86)
  press.pressed=false
  w.hud._input(press)
  for enemy_index in 2:
   assert(duel.round_id==enemy_index)
   for tick in hz*12:
    if tick%roundi(hz*.31)==0:w.combat.attack()
    w._process(dt)
    if duel.state=="won":break
   assert(duel.state=="won" and w.combat.hp==0)
   for tick in hz*3:
    w._process(dt)
    if duel.state!="won":break
  assert(not duel.active and w.combat.target==duel.dummy and w.hero.position.length()<.1)
  duel.life=100
  duel.start()
  for tick in hz*4:
   w._process(dt)
   if duel.state=="windup" and duel.timer<.14:break
  w.dash_requested=true
  for tick in hz/4:w._process(dt)
  assert(duel.life==100 and duel.note=="Esquivado")
  for tick in hz*27:
   w._process(dt)
   if not duel.active:break
  assert(not duel.active and duel.life==25)
 print("PASS duels and defense")
 w.hud.numbers.clear()
 w.duel.life=100
 w.duel.start()
 w.hero.position=w.duel.enemy.position+Vector3.BACK*1.04
 w.combat.hp=60
 for i in 3:w.combat.attack()
 for tick in 75:
  w._process(1./60)
  if w.duel.state=="won":break
 var hits=w.hud.numbers
 assert(w.duel.state=="won" and hits.size()==3)
 assert(hits[0].caption=="−12" and hits[1].caption=="−16" and hits[2].caption=="−32")
 assert(hits[0].px>=54 and hits[2].px>=72)
 for i in hits.size():
  var a=hits[i].at+Vector2.UP*w.hud.RISE*(w.t-hits[i].start)
  for j in i:
   var b=hits[j].at+Vector2.UP*w.hud.RISE*(w.t-hits[j].start)
   assert(absf(a.x-b.x)>=194. or absf(a.y-b.y)>=98.)
 for tick in 50:w._process(1./60)
 w.hud.expire_damage()
 assert(hits.size()==1 and hits[0].heavy)
 for tick in 30:w._process(1./60)
 w.hud.expire_damage()
 assert(hits.is_empty())
 w.duel.leave()
 print("PASS floating damage")
 var guard=w.duel
 guard.life=100
 w.reset_motion()
 w.hero.position=w.floor_at(guard.POST+Vector3.BACK*6.)
 w.feet_y=w.hero.position.y
 guard.tick(.02)
 var sentry=guard.rivals[0]
 var post_start=sentry.enemy.position
 for i in 60:guard.tick(1./60)
 assert(sentry.enemy.visible and sentry.enemy.position.distance_to(post_start)>.5 and not guard.active)
 w.hero.position=w.floor_at(sentry.enemy.position+Vector3.RIGHT*1.1)
 w.feet_y=w.hero.position.y
 w.combat.hp=73
 var here=w.hero.position
 guard.tick(1./60)
 assert(guard.field and not guard.ring.visible and w.hero.position==here)
 for i in 150:w._process(1./60)
 assert(guard.life<100 and w.hero.position.distance_to(here)<.3)
 w.hero.position=w.floor_at(guard.POST+Vector3.BACK*5.)
 w.feet_y=w.hero.position.y
 guard.tick(.02)
 assert(not guard.active and w.combat.hp==73 and w.combat.target==guard.dummy)
 w.hero.position=w.floor_at(guard.enemy.position+Vector3.RIGHT)
 w.feet_y=w.hero.position.y
 guard.tick(.02)
 assert(not guard.active)
 w.hero.position=Vector3.ZERO
 guard.tick(.02)
 w.combat.attack(true)
 w.combat.prepare(.016)
 assert(w.combat.kicking and w.combat.stage==0 and not guard.active)
 w.hero.rotation.y=PI/2
 w.hero.position=w.floor_at(sentry.enemy.position+Vector3.RIGHT)
 w.feet_y=w.hero.position.y
 guard.tick(.02)
 assert(w.combat.stage==0)
 w.combat.animate(.23)
 assert(w.combat.hp<sentry.health)
 print("PASS free strike")
 w.combat.cancel()
 assert(guard.field)
 w.combat.hp=12
 w.combat.attack()
 for i in 150:w._process(1./60)
 assert(not guard.active and not guard.enemy.visible and sentry.rest>0. and w.combat.hp==73)
 w.hero.position=Vector3.ZERO
 for i in 601:guard.tick(.05)
 assert(sentry.rest==0.)
 print("PASS patrol")
 # Three full duel pairs, another Centinela and one patrol win.
 var growth=w.growth
 assert(growth.level==4 and growth.xp==30 and growth.available()==3 and growth.saved)
 var skill_touch=InputEventScreenTouch.new()
 skill_touch.index=7
 skill_touch.pressed=true
 skill_touch.position=w.hud.level_rect().get_center()
 w.hud._input(skill_touch)
 assert(w.hud.open and w.hud.skills_open)
 var panel=w.hud.size/2-Vector2(319,245)
 for i in [0,1,2,0]:
  skill_touch.position=panel+Vector2(543,153+83*i)
  w.hud._input(skill_touch)
 assert(growth.ranks==[1,1,1] and growth.available()==0)
 skill_touch.position=panel+Vector2(463,436)
 w.hud._input(skill_touch)
 assert(not w.hud.open)
 var reload_growth=preload("res://progresion.gd").new()
 reload_growth.restore(growth.path)
 assert(reload_growth.level==4 and reload_growth.xp==30 and reload_growth.ranks==[1,1,1])
 guard.start()
 assert(growth.max_life()==105 and guard.life<=105)
 w.hero.position=guard.enemy.position+Vector3.BACK
 for kick in [false,true]:
  w.combat.kicking=kick
  w.combat.stage=0
  w.combat.impact()
  assert(w.combat.last_hit==(15 if kick else 13))
 w.combat.hp=0
 guard.on_hit()
 guard.on_hit()
 assert(growth.xp==70)
 guard.leave()
 growth.refund()
 assert(growth.available()==3 and growth.max_life()==100)
 reload_growth.restore(growth.path)
 assert(reload_growth.available()==3 and reload_growth.xp==70)
 guard.start()
 assert(not guard.field and guard.ring.visible)
 guard.leave()
 for unit in guard.rivals:
  guard.life=100
  w.reset_motion()
  w.hero.position=w.floor_at(unit.post+Vector3.BACK*6.)
  w.feet_y=w.hero.position.y
  guard.tick(.02)
  assert(not guard.active and unit.enemy.visible)
  w.hero.position=w.floor_at(unit.enemy.position+Vector3.BACK*1.15)
  w.feet_y=w.hero.position.y
  w._process(.016)
  assert(guard.field and guard.actor==unit and w.combat.hp==unit.health)
  for step in 240:
   w._process(1./60)
   if guard.life<100:break
  assert(guard.life==100-unit.power)
  guard.leave()
  for step in 30:w._process(1./60)
  assert(not guard.active)
  w.hero.position=Vector3.ZERO
  guard.tick(.02)
  w.hero.position=w.floor_at(unit.enemy.position+Vector3.BACK)
  w.feet_y=w.hero.position.y
  guard.tick(.02)
  assert(guard.active)
  var xp_before=growth.xp
  var required=growth.needed()
  w.combat.hp=0
  guard.on_hit()
  var expected=xp_before+unit.reward
  assert(growth.xp==(expected-required if expected>=required else expected))
  guard.leave()
  assert(unit.rest>0. and not unit.enemy.visible)
  w.hero.position=Vector3.ZERO
  for step in 1202:guard.tick(.05)
  assert(unit.rest==0.)
 w.reset_motion()
 w.hero.position=w.floor_at(guard.POST+Vector3.BACK*6.)
 w.feet_y=w.hero.position.y
 w.yaw=0.
 w.stick=Vector2.UP
 for step in 120:
  w._process(1./60)
  if guard.active:break
 assert(guard.field and guard.actor==sentry and not guard.ring.visible)
 w.stick=Vector2.ZERO
 for step in 1800:
  w._process(1./60)
  if not guard.active:break
 assert(guard.life==25 and not guard.active)
 for step in 60:w._process(1./60)
 assert(not guard.active)
 print("PASS automatic encounters")
 guard.life=50
 guard.recovery=0.
 for j in 59:guard.tick(.05)
 assert(guard.life==50)
 guard.tick(.06)
 assert(guard.life==51)
 guard.start()
 assert(guard.life==51)
 guard.leave()
 assert(guard.life==51)
 growth.gems=0
 w.hero.position=w.loot[0].node.position+Vector3.BACK
 w.cam.position=w.hero.position+Vector3(0,2,4)
 w.cam.look_at(w.loot[0].node.position)
 w.gather(.01)
 w.gather(.01)
 assert(growth.chance()==10 and guard.life==51 and w.loot[0].node.visible)
 skill_touch.position=w.loot_at(w.loot[0])
 w.hud._input(skill_touch)
 assert(not w.collect_at(skill_touch.position))
 assert(growth.chance()==11 and not w.loot[0].node.visible)
 reload_growth.restore(growth.path)
 assert(reload_growth.gems==1)
 w.hero.position=w.loot[1].node.position+Vector3.BACK
 guard.life=100
 w.gather(.01)
 assert(w.loot[1].node.visible and w.loot_at(w.loot[1])==null)
 guard.life=51
 w.hero.position+=Vector3.BACK
 w.gather(.01)
 assert(guard.life==51 and w.loot[1].node.visible)
 w.hero.position-=Vector3.BACK
 w.gather(.01)
 w.gather(.01)
 assert(guard.life==63 and not w.loot[1].node.visible and growth.chance()==11)
 w.loot[1].ready=w.t
 guard.life=98
 w.gather(.01)
 assert(guard.life==100 and not w.loot[1].node.visible)
 print("PASS incoming and automatic healing")
 guard.start()
 w.hero.position=guard.enemy.position+Vector3.BACK
 w.combat.stage=0
 w.combat.kicking=false
 w.combat.roll_critical=func():return 10
 w.combat.impact()
 assert(w.combat.last_hit==24 and w.hud.numbers.back().critical)
 w.combat.roll_critical=func():return 11
 w.combat.impact()
 assert(w.combat.last_hit==12 and not w.hud.numbers.back().critical)
 w.combat.roll_critical=random_roll
 guard.leave()
 print("PASS critical loot recovery")
 assert(w.rarity(0,false)==4 and w.rarity(99,false)==0 and w.rarity(99,true)==2)
 assert(w.loot.any(func(it):return it.has("items") and it.items.size()==2 and it.grade>=2))
 w.reset_motion()
 w.hero.position=w.floor_at(Vector3(15,0,10))
 w.feet_y=w.hero.position.y
 w.drop_chest(w.hero.position+Vector3.FORWARD,true,true)
 var chest=w.loot.back()
 w.cam.position=w.hero.position+Vector3(0,2,4)
 w.cam.look_at(chest.node.position)
 w.gather(.01)
 assert(growth.bag.is_empty() and chest.items.size()==2)
 skill_touch.position=w.loot_at(chest)
 w.hud._input(skill_touch)
 assert(not w.loot.has(chest) and growth.bag.size()==2)
 var gear_id=chest.items[1]
 skill_touch.position=w.hud.bag_rect().get_center()
 w.hud._input(skill_touch)
 assert(w.hud.bag_open and w.hud.open)
 panel=w.hud.bag_origin()
 for slot_index in [5,2]:
  skill_touch.position=panel+w.hud.gear_slot(slot_index)*w.hud.bag_scale()
  w.hud._input(skill_touch)
  assert(w.hud.category==(3 if slot_index==5 else 2))
 skill_touch.position=panel+(w.hud.cell(gear_id))*w.hud.bag_scale()
 w.hud._input(skill_touch)
 skill_touch.position=panel+Vector2(-186,450)*w.hud.bag_scale()
 w.hud._input(skill_touch)
 assert(growth.bonus(gear_id>=15)==gear_id%5+1)
 assert(w.fitted==growth.worn)
 reload_growth.restore(growth.path)
 assert(reload_growth.worn==growth.worn and reload_growth.bag==growth.bag and reload_growth.gems==1)
 w.hud._input(skill_touch)
 assert(growth.bonus(gear_id>=15)==0)
 skill_touch.position=panel+Vector2(550,35)
 w.hud._input(skill_touch)
 assert(not w.hud.open)
 assert(w.hud.pack_icon.get_height()==180)
 assert(w.hud.owned().size()==2)
 w.hud.bag_input(Vector2(151,173))
 assert(w.hud.preview==-1)
 for item_id in 20:growth.bag[item_id]=1
 for grid_id in 20:
  w.hud.pocket=grid_id/6
  w.hud.bag_input(w.hud.cell(grid_id))
  assert(w.hud.category*5+w.hud.preview==grid_id)
 w.hud.bag_input(Vector2(-186,300))
 print("PASS backpack")
 for grade in 5:
  w.growth.worn=[10+grade,15+grade]
  w.sync_gear()
  w.glow_gear()
  assert(w.armor[0].size()==2 and w.armor[1].size()==4)
  var shin_mesh=w.armor[1][0].get_child(0)
  var shoe_mesh=w.armor[1][1].get_child(0)
  assert(shin_mesh.mesh==w.boots.build(grade,false) and shoe_mesh.mesh==w.boots.build(grade,true))
  assert(shin_mesh.material_override.albedo_texture.get_width()==800)
  assert(shoe_mesh.basis.determinant()*w.armor[1][3].get_child(0).basis.determinant()<0.)
  var bounds=shoe_mesh.mesh.get_aabb()
  assert(absf(bounds.position.y+.0805)<.00001 and absf(bounds.position.z+.205)<.001 and absf(bounds.end.z-.11)<.001)
  assert(w.hud.boots_ui.art[grade].get_height()==208 and w.hud.boots_ui.art[grade+5].get_width()==64)
  w.hud.category=3
  w.hud.pocket=(15+grade)/6
  w.hud.bag_input(w.hud.cell(15+grade))
  assert(w.hud.preview==grade)
  w.hud.bag_input(Vector2(-186,350))
  assert(w.hud.preview==-1)
  var left_glove=w.armor[0][0].get_child(0)
  var right_glove=w.armor[0][1].get_child(0)
  assert(left_glove.mesh==w.forge.build(grade) and left_glove.mesh==right_glove.mesh)
  assert(left_glove.basis.determinant()*right_glove.basis.determinant()<0.)
  assert(left_glove.material_override.albedo_texture.get_width()==800)
  assert(left_glove.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV].size()>200)
  assert(w.armor[0][0].get_child_count()==(2 if grade>=3 else 1))
  for slot in 2:
   assert(w.starter[slot].size()==6 and w.starter[slot].all(func(m):return not m.visible))
   assert(w.runes[slot].size()==(2 if grade>=2 else 0))
   var fx_count=0
   for socket in w.armor[slot]:
    for child in socket.get_children():
     if child is CPUParticles3D:fx_count+=child.amount
   assert(fx_count==(48 if grade==4 else 20 if grade==3 else 0))
  assert(w.armor[0][0].get_parent()==w.limbs[0][5] and w.armor[1][1].get_parent()==w.limbs[0][4])
 w.growth.worn=[-1,-1]
 w.sync_gear()
 for slot in 2:
  assert(w.armor[slot].is_empty() and w.starter[slot].all(func(m):return m.visible))
 print("PASS wearable gear")
 assert(w.boots.cache.size()==10)
 print("PASS Dots boots")
 assert(w.forge.cache.size()==5)
 print("PASS Dots 3D")
 assert(w.hud.gloves.art.size()==14)
 w.hud.category=2
 for i in 5:
  assert(w.hud.gloves.art[i].get_height()==208)
  assert(w.hud.gloves.art[5+i].get_width()==64)
  w.hud.pocket=(10+i)/6
  w.hud.bag_input(w.hud.cell(10+i))
  assert(w.hud.preview==i)
  w.hud.bag_input(Vector2(-186,350))
  assert(w.hud.preview==-1)
 print("PASS Dots gloves")
 assert(w.hud.minerals.art.size()==10)
 w.hud.category=0
 var worn_before=growth.worn.duplicate()
 for i in 5:
  var tex=w.hud.minerals.art[i]
  assert(tex.get_height()>=200 and tex.get_width()<=230)
  assert(w.hud.minerals.art[i+5].get_size()==Vector2(64,64))
  w.hud.pocket=i/6
  w.hud.bag_input(w.hud.cell(i))
  assert(w.hud.preview==i and growth.worn==worn_before)
  w.hud.bag_input(Vector2(-186,350))
  assert(w.hud.preview==-1)
 print("PASS Dots minerals")
 w.reset_motion()
 w.hero.position=w.floor_at(Vector3(15,0,10))
 w.feet_y=w.hero.position.y
 w.duel.tick(.01)
 for form in 11:
  growth.meters=250.*form
  w.pet.follow(.01,0.)
  assert(w.pet.form==form and w.pet.actor.get_child_count()>6)
  assert(not w.pet.is_visible_in_tree())
  w.pet.toggle()
  assert(w.pet.flying==(form>=4))
  w.pet.flying=false
 w.pet.toggle()
 for tick in 90:w.locomotion(Vector3.ZERO,1./60)
 assert(w.lift>2.)
 w.pet.thrust=1.
 for tick in 150:w.locomotion(Vector3.ZERO,1./60)
 w.pet.thrust=0.
 for tick in 90:w.locomotion(Vector3.ZERO,1./60)
 assert(w.lift>15. and absf(w.feet_y-w.pet.altitude)<.02)
 w.pet.thrust=-1.
 for tick in 150:w.locomotion(Vector3.ZERO,1./60)
 w.pet.thrust=0.
 assert(w.lift<6.)
 print("PASS free altitude")
 w.duel.nearby_enemy=sentry.enemy
 w.locomotion(Vector3.ZERO,.016)
 assert(not w.pet.flying and not w.pet.allowed())
 w.duel.nearby_enemy=null
 for tick in 90:w.locomotion(Vector3.ZERO,1./60)
 assert(w.lift==0.)
 growth.persist()
 reload_growth.restore(growth.path)
 assert(reload_growth.meters==2500.)
 print("PASS companion")
 DirAccess.remove_absolute(ProjectSettings.globalize_path(growth.path))
 print("PASS progression")
 print("PASS 8 checks. Near / far batches: ",near," / ",far)
 quit()
