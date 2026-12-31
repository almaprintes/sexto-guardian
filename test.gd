extends SceneTree
func _initialize():
 call_deferred("run")
func run():
 var w=preload("res://valle.tscn").instantiate()
 root.add_child(w)
 w.auto_mode=true
 w.dist=64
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
 print("PASS 8 checks. Near / far batches: ",near," / ",far)
 quit()
