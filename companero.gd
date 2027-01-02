extends Node3D
var show_companion=false
const NAMES=["Pollito","Gatito","Perrito","Gallina","Halcón","Águila","Asno","Pony","Caballo","Elefante","Dragón"]
const SPEED=[1.,1.04,1.08,1.12,1.16,1.20,1.24,1.28,1.34,1.38,1.48]
const SIZE=[.48,.61,.65,.76,.76,.95,1.06,1.16,1.39,1.48,1.38]
const COLORS=["ffcf38","dc854c","bf7846","fff0cf","85554a","704328","948180","c37e4b","5d3540","788ba3","335880"]
var form=-1
var flying=false
var altitude=0.
var thrust=0.
var limbs=[]
var wings=[]
var stride=0.
var actor
var w

func piece(p,s,tint,k=2,r=Vector3.ZERO):
 return w.part(actor,k,p,s,tint,r)

func build(index):
 if actor:
  remove_child(actor)
  actor.queue_free()
 actor=Node3D.new()
 add_child(actor)
 form=index
 actor.scale=Vector3.ONE*SIZE[index]
 limbs.clear()
 wings.clear()
 var col=COLORS[index]
 var bird=index in [0,3,4,5]
 var horse=index in [6,7,8]
 var dragon=index==10
 var elephant=index==9
 var dark="281c38"
 var cream="ffebc5"
 var amber="ffaf31"
 var h=.97 if horse else .78
 var z=-.34 if bird else -.49
 piece(Vector3(0,.48,0),Vector3(.76,.71,.83) if bird else Vector3(.84,.77,1.19) if elephant else Vector3(.6,.55,1.),col)
 if horse or dragon:
  piece(Vector3(0,.73,-.37),Vector3(.32,.68,.38),col,2,Vector3(-.44,0,0))
  for j in 4:piece(Vector3(0,.99-j*.12,-.28+j*.06),Vector3(.17,.3,.2),amber if dragon else dark,3 if dragon else 2)
 piece(Vector3(0,h,z),Vector3(.46 if horse else .64,.58,.59),cream if index==5 else col)
 if bird:
  piece(Vector3(0,h-.06,z-.31),Vector3(.21,.26,.18),amber,3,Vector3(-PI/2,0,0))
  if index==3:
   for j in 3:piece(Vector3(0,h+.27,z-.1+j*.11),Vector3(.1,.24,.14),"d43548")
   piece(Vector3(0,h-.19,z-.24),Vector3(.12,.2,.11),"d43548")
 elif elephant:
  for j in 7:piece(Vector3(0,h-.084*j,z-.26-.006*j*j),Vector3.ONE*(.21-j*.013),col)
 else:
  piece(Vector3(0,h-.09,z-.27),Vector3(.35,.25,.48 if horse else .25),cream)
  piece(Vector3(0,h-.05,z-(.49 if horse else .39)),Vector3(.115,.082,.08),dark)
 for side in [-1,1]:
  var x=float(side)
  piece(Vector3(x*(.14 if horse else .165),h+.026,z-.247),Vector3.ONE*.099,dark)
  piece(Vector3(x*(.14 if horse else .165),h+.047,z-.287),Vector3.ONE*.034,"ffffff")
  if elephant:
   piece(Vector3(x*.36,h,z+.09),Vector3(.46,.61,.16),col)
   piece(Vector3(x*.17,h-.19,z-.34),Vector3(.09,.34,.09),cream,3,Vector3(-2.2,0,0))
  elif not bird:
   var floppy=index==2
   piece(Vector3(x*(.3 if floppy else .18),h+(.04 if floppy else .24),z+.04),Vector3(.18,.49 if index==6 else .32,.19),amber if dragon else dark,2 if floppy else 3,Vector3(.2,0,-x*.25))
  if bird or dragon:
   var wing=Node3D.new()
   actor.add_child(wing)
   wing.position=Vector3(.25*x,.59,0)
   wings.append(wing)
   for j in 4:
    var span=.19 if index in [0,3] else .79-j*.1
    w.part(wing,2,Vector3(x*span*.5,0,j*.138-.15),Vector3(span,.14,.26),"43d7d0" if dragon else cream if j==3 else col)
  for end in ([0] if bird else [-1,1]):
   var leg=Node3D.new()
   actor.add_child(leg)
   leg.position=Vector3(x*.17,.38,end*.31)
   limbs.append(leg)
   var width=.22 if elephant else .09 if bird else .137
   w.part(leg,1,Vector3(0,-.16,0),Vector3(width,.34,width),amber if bird else col)
   w.part(leg,2,Vector3(0,-.32,-.042),Vector3(width+.05,.12,width+.13),amber if bird else dark)
 if not bird:
  piece(Vector3(0,.54,.56),Vector3(.14,.66,.15),dark if horse else col,2,Vector3(-.52 if horse else .85,0,0))
  piece(Vector3(0,.6,-.42),Vector3(.49,.086,.45),"e13948",1)
  piece(Vector3(0,.56,-.65),Vector3.ONE*.11,amber)
  if dragon:
   for j in 4:piece(Vector3(0,.44-j*.04,.52+j*.16),Vector3.ONE*(.27-j*.045),col)

func allowed():
 return not w.duel.active and w.duel.nearby_enemy==null and not w.combat.nearby() and w.combat.stage<0 and w.combat.queued.is_empty() and not w.duel.defending and w.route<0

func toggle():
 thrust=0.
 if flying:flying=false
 elif form>=4 and allowed() and w.lift==0. and w.dash_time<=0.:
  flying=true
  altitude=minf(24.,w.feet_y+3.6)

func follow(dt,travel):
 var g=w.growth
 if travel>0. and travel<1. and allowed() and g.meters<2500.:
  var old=int(g.meters/25.)
  g.meters=minf(2500.,g.meters+travel)
  if int(g.meters/25.)!=old:g.persist()
 var next=int(g.meters/250.)
 if next!=form:
  if form>=0:
   w.loot_text="¡"+NAMES[next]+"!"
   w.loot_time=3.
  build(next)
 visible=show_companion and not w.duel.active and w.route<0
 if not visible:return
 var target=w.hero.position+w.hero.basis*Vector3(.82+.26*SIZE[form],0,.69)
 var air=flying or form in [4,5,10]
 target.y=w.sole_surface(target)
 if air:target.y=maxf(w.hero.position.y,target.y)+.93+.09*sin(w.t*3.)
 var gap=position.distance_to(target)
 position=target if gap>4. else position.lerp(target,1.-exp(-dt*8.))
 rotation.y=lerp_angle(rotation.y,w.hero.rotation.y,1.-exp(-dt*9.))
 stride+=dt*minf(15.,gap*25.)
 for j in limbs.size():limbs[j].rotation.x=sin(stride)*(.03 if air else minf(.55,gap))*(1 if j in [0,3] else -1)
 for j in wings.size():wings[j].rotation.z=(sin(w.t*8.)*.58 if air else -.7)*(1 if j else -1)
 actor.position.y=.045*absf(sin(stride))*minf(gap,1.)
