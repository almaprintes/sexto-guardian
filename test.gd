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
 w.hud._input(drag)
 assert(w.yaw<-.3 and w.pitch>.2)
 print("PASS 8 checks. Near / far batches: ",near," / ",far)
 quit()
