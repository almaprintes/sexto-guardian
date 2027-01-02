extends Control
var open=false
var last_orbit=Vector2.ZERO
var pinch_id=-1
var pinch_point=Vector2.ZERO
var joystick_can_pinch=false
var pinch_span=0.
var pinch_zoom=0.

var web_pinch_callback
var web_pinching=false
var zoom_badge=0.
var press_times={}

func web_pinch(args):
 var mode=int(args[0])
 if is_instance_valid(w.photo) and w.photo.active:
  web_pinching=mode!=0
  if mode==1:w.photo.drag_id=-1
  if mode==2:w.photo.zoom(float(args[1]))
  return
 if mode==0 or open or portrait():
  web_pinching=false
  return
 if mode==1:
  if w.joystick>=0 and w.stick.length()>.14:return
  web_pinching=true
  pinch_id=-1
  w.orbit=-1
  if joystick_can_pinch:
   w.joystick=-1
   w.stick=Vector2.ZERO
   joystick_can_pinch=false
 elif web_pinching and mode==2 and args[1]>0.:
  w.zoom_distance=clampf(w.zoom_distance/float(args[1]),1.65,10.)
  zoom_badge=.85

func begin_pinch(id,point):
 pinch_point=point
 pinch_id=id
 pinch_span=maxf(20.,last_orbit.distance_to(point))
 pinch_zoom=w.zoom_distance

var touch_start=Vector2.ZERO
var origin=Vector2.ZERO
var slider=-1
var blocking_id=-1
var gold=Color("ffd477")
var dark=Color("14203de6")
@onready var w=get_parent()
var left_pad=0.
var right_pad=0.
var bottom_pad=0.
var refresh_insets=0.
func portrait():
 return size.x<=size.y
func update_layout():
 numbers.clear()
 if is_instance_valid(w.photo) and w.photo.active:
  w.photo.drag_id=-1
  web_pinching=false
 else:reset()
 refresh_insets=.9
 read_insets()
func read_insets():
 if OS.has_feature("web"):
  var values=JavaScriptBridge.eval("window.guardianInsets && window.guardianInsets.join(',')")
  if values is String:
   var parts=values.split_floats(",")
   if parts.size()==3:
    left_pad=parts[0]*size.x
    right_pad=parts[1]*size.x
    bottom_pad=parts[2]*size.y
func _ready():
 if OS.has_feature("web"):
  web_pinch_callback=JavaScriptBridge.create_callback(web_pinch)
  var browser=JavaScriptBridge.get_interface("window")
  browser.guardianPinch=web_pinch_callback
 damage_font.base_font=ThemeDB.fallback_font
 damage_font.variation_embolden=.7
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 resized.connect(update_layout)
 update_layout()
func _process(_dt):
 zoom_badge=maxf(0.,zoom_badge-_dt)
 if refresh_insets>0:
  refresh_insets-=_dt
  read_insets()
 queue_redraw()
func label(s,p,px=23,c=Color.WHITE):
 draw_string(ThemeDB.fallback_font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,c)
func facet(p,sz,top,base,edge,cut=9.):
 var x=sz.x
 var y=sz.y
 var k=minf(cut,minf(x,y)*.4)
 var pts=PackedVector2Array([p+Vector2(k,0),p+Vector2(x-k,0),p+Vector2(x,k),p+Vector2(x,y-k),p+Vector2(x-k,y),p+Vector2(k,y),p+Vector2(0,y-k),p+Vector2(0,k)])
 draw_polygon(pts,PackedColorArray([top,top,top,base,base,base,base,top]))
 pts.append(pts[0])
 draw_polyline(pts,edge,1.4,true)
 draw_line(p+Vector2(k+2,2),p+Vector2(x-k-2,2),Color(1,1,1,.12),1,true)

func box(p,sz,c):
 var bright=c.v>.79 and c.a>.94
 var top=c.lightened(.23) if bright else c.lerp(Color("334881"),.28)
 var base=c.darkened(.14 if bright else .39)
 facet(p,sz,top,base,Color("fff1bf") if bright else Color("8295be88"))

func celestial(a):
 facet(a-Vector2(6,6),Vector2(650,502),Color("674b36"),Color("201937"),gold,23)
 facet(a,Vector2(638,490),Color("233663"),Color("0b1027"),Color("dda566"),19)
 var mid=a+Vector2(319,0)
 for s in [-1,1]:
  draw_line(mid+Vector2(62*s,0),mid+Vector2(237*s,0),Color("ffe7ac"),2,true)
  for y in [0,490]:
   var corner=mid+Vector2(298*s,y)
   loot_spark(corner,9,gold)
 for i in range(-2,3):
  var at=mid+Vector2(i*24,-4-abs(i)*2)
  loot_spark(at,22 if not i else 12,Color("101733"))
  loot_spark(at,16 if not i else 8,gold if not i else Color("ffe6bc"))
  loot_spark(at,6 if not i else 3,Color.WHITE)
 for i in 34:
  var at=a+Vector2(15+(i*137)%608,18+(i*83)%450)
  draw_circle(at,1.+i%2,Color(.84,.9,1.,.16))

const SIGILS=[
 ["....xx...","...x##x..","..x#+##x.",".x##+###x","x###+##xx","xx##+#xx.",".xx#+xx..","..xxxx..."],
 [".....####","....#+##.","...#+###.","..#+#....",".#+####..",".+##.....","+#.......","x........"],
 ["..##.#...",".#######.",".#++####.","x######x.","xx#xxx#x.",".xx###x..","..++++x..","..xxxxx.."],
 ["...#####.","...+++++.","...x###x.","...x###x.","..xx###x.",".##++##x.","#######x.","xxxxxxxx."],
 [".##...##.","####.####","#+#######","#########",".#######.","..#####..","...###...","....#...."]]

func sigil(at,index,tone):
 var icon=SIGILS[index]
 facet(at-Vector2(23,23),Vector2(46,46),tone.darkened(.66),Color("0c1228"),tone,10)
 for y in icon.size():
  for x in icon[y].length():
   var ch=icon[y][x]
   if ch==".":continue
   var ink=Color("ffefc0") if ch=="+" else tone.darkened(.36) if ch=="x" else tone
   draw_rect(Rect2(at+Vector2(x*4-18,y*4-16),Vector2(4,4)),ink)

func action_center(i):
 return size-Vector2(right_pad,bottom_pad)-(Vector2(123,142) if i==0 else Vector2(280,105))
func centered(text,at,px,color):
 var font=ThemeDB.fallback_font
 var width=font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
 label(text,at+Vector2(-width*.5,px*.34),px,color)

var glass_disc:Texture2D
func glass_texture():
 if glass_disc:return glass_disc
 var img=Image.create_empty(192,192,false,Image.FORMAT_RGBA8)
 for y in 192:
  for x in 192:
   var uv=(Vector2(x,y)-Vector2(95.5,95.5))/95.5
   var r=uv.length()
   if r>1.:continue
   var arc=uv.y+.38-.26*uv.x+.38*uv.x*uv.x
   var sheen=(1.-smoothstep(-.05,.03,arc))*(.09+.25*maxf(0.,-uv.y))
   var glow=exp(-14.*uv.distance_squared_to(Vector2(.25,.91)))
   var base=Color("081631").lerp(Color("386286"),.35*(1.-uv.y))
   base=base.lerp(Color("c5eeff"),sheen).lerp(Color("72dffa"),.34*glow)
   base.a=(.62+.19*smoothstep(.55,.98,r))*(1.-smoothstep(.98,1.,r))
   img.set_pixel(x,y,base)
 img.generate_mipmaps()
 glass_disc=ImageTexture.create_from_image(img)
 return glass_disc

func medallion(p,r,tone,active=false):
 var feedback=clampf((press_times.get(p,-1.)-w.t)*7.,0.,1.)
 draw_arc(p+Vector2(0,3),r,0,TAU,80,Color("06081b65"),5,true)
 draw_texture_rect(glass_texture(),Rect2(p-Vector2.ONE*r,Vector2.ONE*r*2.),false)
 if feedback>0.:draw_arc(p,r-4,0,TAU,64,Color(1.,1.,1.,feedback*.88),4.,true)
 if active:draw_circle(p,r-3,Color(tone,.23),true,-1,true)
 draw_arc(p,r-2,0,TAU,80,Color(tone,.32 if active else .14),10,true)
 draw_arc(p,r-2,0,TAU,80,tone,3.8 if active else 2.,true)
 draw_arc(p,r-6,0,TAU,80,Color(tone,.43),1.,true)
 draw_arc(p,r-7,3.69,4.76,32,Color("ffffffae"),2.2,true)
 draw_arc(p,r-2,3.98,4.45,18,Color.WHITE,2.1,true)
 draw_arc(p,r-7,.63,1.63,28,Color(tone,.74),1.6,true)

func glyph(p,points,tone):
 var poly=PackedVector2Array()
 for i in range(0,points.size(),2):poly.append(p+Vector2(points[i],points[i+1]))
 draw_colored_polygon(poly,tone)
 poly.append(poly[0])
 draw_polyline(poly,tone,1.3,true)

func mark(p,kind,tone):
 var ink=Color("18213a")
 match kind:
  "Golpe":
   glyph(p,[-19,-3,-12,-6,-10,0,4,-3,6,2,-3,7,0,12,10,5,16,2,14,12,8,17,-8,17,-17,9],tone)
   for i in 4:
    var k=p+Vector2(-13+8*i,-13+abs(i-1)*2)
    draw_line(k,k+Vector2(2,8),tone,6,true)
   draw_line(p+Vector2(-7,21),p+Vector2(9,21),tone,4,true)
  "Patada":
   glyph(p,[-18,15,-9,-9,3,-7,7,-16,18,-16,22,-11,11,-4,4,3,-2,4,-8,20],tone)
   for i in 3:draw_arc(p+Vector2(-12,10),26+i*5,4.36,5.04,12,tone,2,true)
  "Guardia":
   glyph(p,[-17,-13,0,-18,17,-13,15,4,9,13,0,20,-9,13,-15,4],tone)
   glyph(p,[-12,-10,0,-14,12,-10,10,3,6,10,0,15,-6,10,-10,3],ink)
   glyph(p,[0,-11,9,-8,7,3,0,12],tone)
  "Esquiva":
   for x in [-12,6]:glyph(p+Vector2(x,0),[-9,-13,0,-13,13,0,0,13,-9,13,3,0],tone)
  "Salto":
   glyph(p,[-20,4,0,-17,20,4,8,1,0,12,-8,1],tone)
   draw_arc(p,20,.82,2.32,14,tone,3,true)

func draw_dash(at):
 var ready=w.dash_ready()
 var fill=1.-w.cooldown
 var pulse=w.dash_flash/.24 if ready else 0.
 var rim=Color("ffcc55") if ready else Color("50eaff")
 medallion(at,65,rim,pulse>.01)
 if not ready:
  draw_arc(at,59,0,TAU,96,Color("0a1427b8"),10,true)
 if not ready and w.cooldown>0.:
  var end=TAU*fill-PI/2
  if fill>0.:
   draw_arc(at,60,-PI/2,end,96,rim.lerp(Color.WHITE,pulse),12,true)
  if not ready:
   draw_circle(at+Vector2.from_angle(end)*60,6,Color.WHITE)
 if ready:
  if pulse>0.:draw_arc(at,69+(1.-pulse)*12,0,TAU,80,Color(1.,.91,.54,pulse),4,true)
  mark(at-Vector2(0,9),"Esquiva",rim)
  centered("Esquiva",at+Vector2(0,21),16,Color.WHITE)
 else:
  var caption=("%.1f s"%(ceilf(w.cooldown*10.)/10.)).replace(".",",") if w.cooldown>0. else "Aire"
  centered(caption,at-Vector2(0,10),26,Color.WHITE)
  centered("Esquiva",at+Vector2(0,18),16,Color("b3c9df"))

func draw_jump(at):
 var second=w.lift>0. and w.air_jump
 var enabled=second or (w.lift==0. and w.dash_time<=0.)
 var rim=Color("5af4ff") if second else gold
 medallion(at,65,rim if enabled else Color("73849e"),second)
 mark(at-Vector2(0,16),"Salto",rim if enabled else Color("92a6bd"))
 centered("Impulso" if second else "Salto",at+Vector2(0,19),16,Color.WHITE if enabled else Color("92a6bd"))
 for i in 2:
  var lit=enabled and (not second or i==1)
  draw_circle(at+Vector2(i*18-9,38),4,rim if lit else Color("566481"))

func grip_center():
 return action_center(0)-Vector2(12,150)
func grip_button(p,caption):
 medallion(p,65,Color("74fbe9"))
 centered(caption,p,21,Color.WHITE)
var pack_icon=preload("res://morral.gd").icon()
var bag_open=false
var category=0

func bag_rect():
 return Rect2(left_pad+190,132,153,54)

func bag_scale():
 return minf(1.,minf((size.x-left_pad-right_pad-28.)/1010.,(size.y-bottom_pad-50.)/490.))

func bag_origin():
 return (size+Vector2(left_pad-right_pad,-bottom_pad))*.5-Vector2(133,245)*bag_scale()

func gear_slot(i):
 return Vector2(-186+(-124 if i%2==0 else 124),103+130*(i/2))

func outfit():
 var g=w.growth
 var a=Vector2(-186,0)
 facet(a-Vector2(170,5),Vector2(340,500),Color("503428"),Color("20161b"),gold,18)
 centered("Guardián   ·   Nv. %d"%g.level,a+Vector2(0,34),24,gold)
 var c=a+Vector2(0,232)
 draw_circle(c,121,Color("543931"))
 for r in [115,121]:draw_arc(c,r,0,TAU,64,Color("ba915b"),1,true)
 for i in 12:loot_spark(c+Vector2.UP.rotated(i*TAU/12)*115,5,gold)
 var ink=Color("111934")
 var rim=Color("90aede")
 var hands=g.worn[0]
 var feet=g.worn[1]
 var glove=Color(g.TONES[hands%5]) if hands>=0 else ink
 var boot=Color(g.TONES[feet%5]) if feet>=0 else ink
 for s in [-1,1]:
  var shoulder=c+Vector2(33*s,-59)
  var wrist=c+Vector2(60*s,18)
  var hip=c+Vector2(15*s,25)
  var ankle=c+Vector2(26*s,126)
  for layer in 2:
   draw_line(shoulder,wrist,rim if layer==0 else ink,25-4*layer,true)
   draw_line(hip,ankle,rim if layer==0 else ink,31-4*layer,true)
  draw_line(wrist,wrist+Vector2(-6*s,-26),glove,24,true)
  draw_circle(wrist,14,glove,true,-1,true)
  draw_line(ankle,ankle+Vector2(-4*s,-37),boot,31,true)
  draw_line(ankle+Vector2(-14*s,4),ankle+Vector2(25*s,4),boot,19,true)
  if hands>=0:loot_spark(wrist,9,Color.WHITE)
  if feet>=0:loot_spark(ankle+Vector2(0,-24),9,Color.WHITE)
 facet(c-Vector2(35,76),Vector2(70,107),ink,Color("243059"),rim,15)
 draw_line(c+Vector2(-32,6),c+Vector2(32,6),gold,7)
 loot_spark(c-Vector2(0,36),18,gold)
 draw_circle(c-Vector2(0,100),31,ink,true,-1,true)
 for i in 7:
  var tip=c+Vector2(i*9-27,-116+abs(i-3)*3)
  draw_colored_polygon(PackedVector2Array([tip+Vector2(-8,8),tip+Vector2(-7+i*2,-25+i%2*9),tip+Vector2(10,8)]),ink)
 draw_line(c+Vector2(-30,-75),c+Vector2(30,-75),Color("ed4158"),14)
 draw_colored_polygon(PackedVector2Array([c+Vector2(21,-80),c+Vector2(87,-53),c+Vector2(66,-45),c+Vector2(21,-67)]),Color("ed4158"))
 for i in 6:
  var p=gear_slot(i)
  var active=i==2 or i==5
  var id=hands if i==2 else feet
  var tone=Color(g.TONES[id%5]) if active and id>=0 else mint if active else Color("8293b7")
  facet(p-Vector2(32,32),Vector2(64,64),Color("513423"),ink,tone)
  if active:
   if id>=0 and i==2:gear_icon(p,id%5)
   elif id>=0:gear_icon(p,id%5,true)
   else:centered("+",p,32,tone)
  else:
   draw_arc(p-Vector2(0,4),8,PI,TAU,14,tone,3,true)
   draw_rect(Rect2(p-Vector2(11,4),Vector2(22,16)),tone)
  centered(["Casco","Amuleto","Guantes","Coraza","Anillo","Botas"][i],p+Vector2(0,47),16,tone)
 centered("Toca guantes o botas para elegir",a+Vector2(0,453),18,Color.WHITE)

var minerals=preload("res://minerales.gd").new()
var boots_ui=preload("res://botas_ui.gd").new()
var gloves=preload("res://guantes.gd").new()
var preview=-1

func gear_icon(at,grade,boot=false):
 var tex=(boots_ui if boot else gloves).art[grade+5]
 draw_texture_rect(tex,Rect2(at-Vector2(36,36),Vector2(72,72)),false)

func gear_detail():
 var p=Vector2(-186,226)
 var tone=Color(w.growth.TONES[preview])
 facet(p-Vector2(170,231),Vector2(340,500),tone.darkened(.68),Color("0b1129"),tone,20)
 centered(w.growth.TYPES[category] if category<2 else gloves.NAMES[preview],p-Vector2(0,181),27,Color.WHITE)
 centered(w.growth.GRADES[preview],p-Vector2(0,143),20,tone)
 var tex=(minerals if category==0 else boots_ui if category==3 else gloves).art[preview]
 var dims=tex.get_size()
 if preview>=3:
  draw_texture_rect(gloves.art[12+preview-3],Rect2(p-Vector2(150,75),Vector2(300,150)),false)
 if category==1:sigil(p,1,tone)
 else:draw_texture_rect(tex,Rect2(p-dims*.5,dims),false)
 if preview>=3:
  draw_texture_rect(gloves.art[10+preview-3],Rect2(p+Vector2(18,-102),Vector2(74,74)),false)
 centered("Guardianes aéreos" if category==1 else "Guardianes terrestres" if category==0 else ("+%d de daño por patada" if category==3 else "+%d de daño por puñetazo")%(preview+1),p+Vector2(0,143),20,tone)
 centered("En mochila × %d"%w.growth.bag.get(category*5+preview,0),p+Vector2(0,177),18,Color.WHITE)
 box(p+Vector2(-123,202),Vector2(246,50),gold)
 centered(("Quitar" if category*5+preview in w.growth.worn else "Equipar") if category>=2 and w.growth.bag.get(category*5+preview,0)>0 else "Ver guardián",p+Vector2(0,227),20,dark)

var lining=preload("res://morral.gd").lining()
var pocket=0
func owned():
 var ids=[]
 for id in w.growth.bag:
  if w.growth.bag[id]>0:ids.append(id)
 ids.sort()
 return ids

func cell(id):
 var ids=owned()
 var index=ids.find(id)
 if index<0 or index/6!=pocket:return Vector2(-2000,-2000)
 var count=mini(6,ids.size()-6*pocket)
 var j=index%6
 if count<=3:return Vector2(319+(j-(count-1)*.5)*155,233+sin(j*3.8)*20)
 return [Vector2(151,173),Vector2(302,157),Vector2(470,182),Vector2(176,316),Vector2(343,297),Vector2(480,323)][j]

func draw_bag(a):
 var g=w.growth
 draw_texture_rect(lining,Rect2(a,Vector2(638,490)),false)
 draw_texture_rect(pack_icon,Rect2(53,38,61,67),false)
 label("Alforja del búho",Vector2(117,87),23,gold)
 centered("Volver",Vector2(556,45),20,Color.WHITE)
 centered("Puños +%d   Patadas +%d"%[g.bonus(false),g.bonus(true)],Vector2(432,80),17,Color("ffe7bd"))
 var ids=owned()
 if ids.is_empty():
  loot_spark(Vector2(319,209),16,gold)
  centered("La mochila está vacía",Vector2(319,253),24,gold)
  centered("Toca un cofre para guardar el botín",Vector2(319,289),18,Color.WHITE)
 if ids.size()>6:
  centered("‹",Vector2(49,244),52,gold)
  centered("›",Vector2(589,244),52,gold)
  centered("Bolsillo %d de %d"%[pocket+1,ceili(ids.size()/6.)],Vector2(319,402),17,gold)
 for id in ids.slice(pocket*6,pocket*6+6):
  var kind=id/5
  var i=id%5
  var c=cell(id)
  var tone=Color(g.TONES[i])
  var selected=category==kind and preview==i
  draw_circle(c+Vector2(3,8),48,Color("09030e77"),true,-1,true)
  for r in range(58,8,-6):draw_circle(c,r,Color(tone,.095 if selected else .033),true,-1,true)
  if kind==1:sigil(c,1,tone)
  else:
   var tex=(minerals if kind==0 else boots_ui if kind==3 else gloves).art[i]
   var dims=tex.get_size()*minf(108./tex.get_width(),88./tex.get_height())
   draw_texture_rect(tex,Rect2(c-dims*.5,dims),false)
  for j in i+1:loot_spark(c+Vector2((j-i*.5)*12,49),5,tone)
  if g.bag[id]>1:label("×%d"%g.bag[id],c+Vector2(31,-26),18,Color.WHITE)
  if id in g.worn:loot_spark(c-Vector2(41,34),12,gold)
 centered("Cristales %d / 10   ·   Crítico %d%%"%[g.chance()-10,g.chance()] if g.saved else "Sin guardar",Vector2(319,434),18,gold)

func bag_input(q):
 if preview>=0 and q.x<0:
  var id=category*5+preview
  if category>=2 and w.growth.bag.get(id,0)>0 and Rect2(-309,428,246,50).has_point(q):
   w.growth.equip(id)
   w.sync_gear()
  else:preview=-1
  return
 preview=-1
 var ids=owned()
 if ids.size()>6 and absf(q.y-244)<55 and (q.x<85 or q.x>553):
  pocket=posmod(pocket+(1 if q.x>553 else -1),ceili(ids.size()/6.))
  return
 for slot in [2,5]:
  if q.distance_to(gear_slot(slot))<43:
   category=2 if slot==2 else 3
   for item in ids:
    if item/5==category:
     pocket=ids.find(item)/6
     break
   return
 if Rect2(504,12,110,49).has_point(q):
  bag_open=false
  open=false
 for id in ids.slice(pocket*6,pocket*6+6):
  if cell(id).distance_to(q)<62:
   category=id/5
   preview=id%5
   return

var skills_open=false
var mint=Color("74fbe9")

func level_rect():
 return Rect2(left_pad+40,20,308,104)

const portraits=preload("res://guardianes.png")

func draw_level():
 var g=w.growth
 var accent=mint if g.available()>0 else gold
 var p=level_rect().position
 var center=p+Vector2(50,51)
 var ink=Color("0c1530f5")
 facet(p+Vector2(48,4),Vector2(258,96),Color("202e50ee"),ink,Color("d4ba82aa"),14)
 draw_circle(center,54,Color("050b19be"),true,-1,true)
 draw_circle(center,50,ink,true,-1,true)
 var id=w.wardrobe.index
 if id:
  draw_texture_rect_region(portraits,Rect2(center-Vector2(46,46),Vector2(92,92)),Rect2(160*(id-1),0,160,160))
 else:loot_spark(center,32,gold)
 draw_arc(center,47,0,TAU,72,gold,2,true)
 draw_arc(center,52,-PI/2,-PI/2+TAU*clampf(float(g.xp)/maxi(1,g.needed()),0.,1.),72,accent,4,true)
 var name_text=w.wardrobe.names[id] if id else "Aetheria"
 label(name_text if g.saved else "Sin guardar",p+Vector2(110,29),19,Color("fff1d2") if g.saved else Color("ff9980"))
 centered("Nv. %d"%g.level+(" +" if g.available()>0 else ""),p+Vector2(262,22),18,accent)
 var ratio=clampf(float(w.duel.life)/g.max_life(),0.,1.)
 var bar=p+Vector2(108,36)
 var tone=Color("249d84") if ratio>.3 else Color("c23b52")
 facet(bar,Vector2(184,21),Color("542c43"),Color("361d39"),Color("ddc494"),6)
 if ratio>.01:facet(bar+Vector2(2,2),Vector2(180*ratio,17),tone,tone.darkened(.48),Color(1,1,1,.18),4)
 centered("%d / %d"%[w.duel.life,g.max_life()],bar+Vector2(92,10),15,Color.WHITE)
 centered("Crít. %d%%"%g.chance(),p+Vector2(251,70),15,gold)
 var pet=w.pet.NAMES[w.pet.form]+" · "+("%d / 250 m"%int(fmod(g.meters,250.)) if w.pet.form<10 else "Vínculo pleno")
 centered(pet,p+Vector2(199,88),15,Color("ceedfa"))

func draw_skills(a):
 var g=w.growth
 var points=g.available()
 label("Guardián   ·   Nivel %d"%g.level,a+Vector2(32,52),30,gold)
 centered("%d punto%s libre%s"%[points,"" if points==1 else "s","" if points==1 else "s"],a+Vector2(506,41),22,mint)
 label("%d / %d XP"%[g.xp,g.needed()],a+Vector2(34,91),20)
 var bar=a+Vector2(213,84)
 draw_line(bar,bar+Vector2(389,0),Color("435477"),10)
 draw_line(bar,bar+Vector2(389.*g.xp/g.needed(),0),mint,10)
 loot_spark(bar+Vector2(389.*g.xp/g.needed(),0),12,gold)
 for i in 3:
  var row=a+Vector2(32,116+83*i)
  var tone=[gold,mint,Color("ff8b99")][i]
  facet(row,Vector2(574,74),Color("27395c"),Color("131b36"),Color(tone,.44))
  sigil(row+Vector2(36,37),2+i,tone)
  label(["Puños","Patadas","Vitalidad"][i],row+Vector2(75,31),23,tone)
  label(["+1 de daño por puñetazo","+1 de daño por patada","+5 de vida máxima"][i],row+Vector2(75,58),17,Color("c4d2ec"))
  centered("Rango %d"%g.ranks[i],row+Vector2(374,37),19,gold)
  box(row+Vector2(456,7),Vector2(110,60),mint if points else Color("405274"))
  centered("+ 1",row+Vector2(511,37),25,dark if points else Color("a6b1c8"))
 centered("Gana duelos o derrota enemigos para conseguir XP." if g.saved else "No se ha podido guardar el progreso local.",a+Vector2(319,383),19,Color.WHITE if g.saved else Color("ff9980"))
 box(a+Vector2(32,407),Vector2(274,59),Color("34466a"))
 centered("Recuperar puntos",a+Vector2(169,436),21,Color.WHITE)
 box(a+Vector2(320,407),Vector2(286,59),gold)
 centered("Volver",a+Vector2(463,436),23,dark)

func skills_input(q):
 for i in 3:
  if Rect2(488,123+83*i,110,60).has_point(q):w.growth.improve(i)
 if Rect2(32,407,274,59).has_point(q):w.growth.refund()
 if Rect2(320,407,286,59).has_point(q):
  skills_open=false
  open=false

func loot_spark(p,r,tint):
 var points=PackedVector2Array()
 for i in 8:
  var ray=Vector2.UP.rotated(i*PI/4.)*Vector2(.72,1.)
  points.append(p+ray*r*(.26 if i%2 else 1.))
 draw_colored_polygon(points,tint)

func loot_marker(at,gem):
 var edge=Color("ffe2a0")
 var light=Color("76faff") if gem else Color("ff969a")
 var pulse=.5+.5*sin(w.t*3.)
 var ink=Color("100f29")
 # Keep the projected item and its touch centre fixed while the ornament breathes.
 draw_set_transform(at)
 for side in [-1,1]:
  var x=side*(39.+3.*pulse)
  var notch=PackedVector2Array([Vector2(x+side*7,-10),Vector2(x,0),Vector2(x+side*7,10)])
  draw_polyline(notch,ink,5,true)
  draw_polyline(notch,edge,2,true)
  var p=Vector2(side*29,-18+side*7+4*sin(w.t*3.+side))
  loot_spark(p,10,Color(ink,.55))
  loot_spark(p,6.+side*2.*pulse,light)
 var y=-66.-4.*pulse
 draw_set_transform(at+Vector2(0,y))
 var rim=PackedVector2Array([Vector2(-77,0),Vector2(-57,-18),Vector2(54,-18),Vector2(73,0),Vector2(54,18),Vector2(-57,18),Vector2(-77,0)])
 draw_polyline(rim,Color(ink,.8),5,true)
 draw_colored_polygon(rim.slice(0,6),Color("151831f5"))
 draw_polyline(rim,edge,1.5,true)
 draw_line(Vector2(-36,15),Vector2(36,15),Color(light,.65),2,true)
 centered("Cristal" if gem else "Bayas",Vector2(10,-1),19,Color("fff5df"))
 loot_spark(Vector2(53,0),6,edge)
 var badge=PackedVector2Array([Vector2(-76,0),Vector2(-51,-25),Vector2(-26,0),Vector2(-51,25)])
 draw_colored_polygon(badge,ink)
 badge.append(badge[0])
 draw_polyline(badge,edge,2,true)
 if gem:
  var tip=Vector2(-51,-15)
  var end=Vector2(-51,15)
  for side in [-1,1]:
   var corner=Vector2(-51+side*10,-3)
   draw_colored_polygon(PackedVector2Array([tip,corner,end]),light if side<0 else Color("4986ee"))
   draw_line(tip,corner,Color.WHITE,1.5,true)
  draw_line(tip,end,Color("dcffff"),1.4,true)
 else:
  draw_line(Vector2(-57,2),Vector2(-48,-10),Color("b1ec88"),2,true)
  draw_line(Vector2(-45,2),Vector2(-48,-10),Color("b1ec88"),2,true)
  draw_colored_polygon(PackedVector2Array([Vector2(-49,-9),Vector2(-43,-14),Vector2(-38,-12),Vector2(-43,-8)]),Color("92efa0"))
  for side in [-1,1]:
   var berry=Vector2(-51+side*6,5-side*2)
   draw_circle(berry,6.6,Color("ee395e"),true,-1,true)
   draw_circle(berry+Vector2(-2,-2),2,Color("ffeae2"))
 loot_spark(Vector2(-51,-24),4.+5.*pulse,Color.WHITE)
 draw_colored_polygon(PackedVector2Array([Vector2(-7,21),Vector2(7,21),Vector2(0,30)]),edge)
 draw_set_transform(Vector2.ZERO)

func photo_center():
 return Vector2(size.x-right_pad-99,137)

func _draw():
 if portrait():
  box(Vector2(32,40),Vector2(620,72),dark)
  label("Gira el móvil para explorar Aetheria",Vector2(60,86),29,gold)
  return
 var m=size/2
 if not open:
  for item in w.loot:
   var at=w.loot_at(item)
   if at==null:continue
   if item.has("items"):
    var tint=Color(w.growth.TONES[item.grade])
    box(at-Vector2(83,101),Vector2(166,40),dark)
    var mineral=item.items[0]<5 and w.growth.bag.has(item.items[0])
    if mineral:draw_texture_rect(minerals.art[5+item.grade],Rect2(at-Vector2(85,106),Vector2(50,50)),false)
    centered(w.growth.GRADES[item.grade],at+Vector2(18 if mineral else 0,-81),19,tint)
    loot_spark(at-Vector2(0,52),10+2*sin(w.t*4.),tint)
   else:loot_marker(at,true)
 draw_level()
 var hp_at=Vector2(left_pad+44,86)
 if w.loot_time>0.:
  box(hp_at+Vector2(0,116),Vector2(275,40),dark)
  centered(w.loot_text,hp_at+Vector2(137,136),16,gold)
 if not open:
  if not w.duel.active:draw_pact()
  if w.route<0:draw_duel()
 var settings=Vector2(size.x-right_pad-99,56)
 medallion(settings,34,gold)
 draw_arc(settings,12,0,TAU,24,gold,4,true)
 for i in 8:
  var dir=Vector2.from_angle(i*PI/4.)
  draw_line(settings+dir*13,settings+dir*19,gold,5,true)
 facet(settings-Vector2(141,24),Vector2(103,48),Color("142446cb"),Color("10162cca"),Color("c4d2ec70"))
 if not open:
  var pc=photo_center()
  medallion(pc,26,gold)
  draw_rect(Rect2(pc-Vector2(13,9),Vector2(26,18)),gold,false,2.,true)
  draw_rect(Rect2(pc-Vector2(6,13),Vector2(12,4)),gold,true)
  draw_arc(pc,5,0,TAU,24,gold,2.,true)
 centered("%d FPS"%w.fps,settings-Vector2(90,9),16,Color.WHITE)
 centered(("Auto " if w.auto_mode else "")+str(w.dist)+" m",settings-Vector2(90,-10),14,gold)
 var center=origin if w.joystick!=-1 else Vector2(left_pad+165,size.y-bottom_pad-135)
 draw_circle(center,86,Color("11203861"))
 for j in 4:
  var arrow=Vector2.from_angle(j*PI*.5)
  draw_line(center+arrow*73,center+arrow*84,Color("ffe2a1cf"),3,true)
 draw_arc(center,86,0,TAU,64,Color("fff0bdbb"),3,true)
 if w.route>=0:
  var cap=acos(w.CLIMB_EDGE)
  for direction in [-1,1]:
   var angle=direction*PI*.5
   var active=direction*w.stick.y>=w.CLIMB_EDGE
   draw_arc(center,86,angle-cap,angle+cap,24,Color("69fff1") if active else gold,6 if active else 3,true)
 var thumb=center+w.stick*(49 if w.route>=0 else 65)
 draw_circle(thumb,34,Color("ffefbc73"),true,-1,true)
 draw_arc(thumb,34,0,TAU,44,Color("ffefbcc5"),2,true)
 if not open:
  if w.route>=0:
   grip_button(action_center(0),"Saltar")
   grip_button(action_center(1),"Soltar")
   box(Vector2(m.x-184,22),Vector2(368,56),dark)
   centered("Sube o baja hasta el borde",Vector2(m.x,50),21,gold)
  elif w.pet.flying:
   grip_button(action_center(0),"Subir")
   grip_button(action_center(1),"Bajar")
  else:
   draw_jump(action_center(0))
   draw_dash(action_center(1))
   if w.available_grip()>=0:grip_button(lock_center(),"Agarrar")
 if not w.duel.active and w.t<8 and w.route<0 and not open and size.x-left_pad-right_pad>1170:
  box(Vector2(m.x-229,size.y-bottom_pad-76),Vector2(458,49),dark)
  label("Izquierda para andar   /   Derecha para mirar",Vector2(m.x-208,size.y-bottom_pad-44),19)
 if not open and w.combat.can_fight():draw_combat()
 if not open:
  draw_damage()
  draw_incoming()
  if zoom_badge>0.:
   var badge=Vector2(m.x,size.y-bottom_pad-114)
   facet(badge-Vector2(50,18),Vector2(100,36),Color("182749ed"),Color("081126ed"),gold)
   centered(("%.1f×"%(4.35/w.zoom_distance)).replace(".",","),badge,18,Color.WHITE)
 if not open:return
 draw_rect(Rect2(Vector2.ZERO,size),Color("06091cbb"))
 var a=m-Vector2(319,245)
 if bag_open:
  draw_set_transform(bag_origin(),0.,Vector2.ONE*bag_scale())
  if preview>=0:gear_detail()
  else:outfit()
  facet(Vector2.ZERO,Vector2(638,490),Color("513328"),Color("211619"),Color("c69e68"),15)
  draw_bag(Vector2.ZERO)
  draw_set_transform(Vector2.ZERO)
  return
 celestial(a)
 if skills_open:
  draw_skills(a)
  return
 label("Gráficos",a+Vector2(38,55),32,gold)
 for i in 12:
  var summit=a+Vector2(190+26*i,64)
  var h=15+(i*37)%33
  draw_colored_polygon(PackedVector2Array([summit+Vector2(-30,0),summit+Vector2(0,-h),summit+Vector2(31,0)]),Color("425883") if i%2 else Color("364973"))
  draw_colored_polygon(PackedVector2Array([summit+Vector2(-8,-h*.73),summit+Vector2(0,-h),summit+Vector2(8,-h*.73)]),Color("adc4e4"))
 loot_spark(a+Vector2(381,23),8,gold)
 box(a+Vector2(185,19),Vector2(310,52),Color("34466a"))
 centered("Personaje  ·  "+w.wardrobe.names[w.wardrobe.index]+"  ›",a+Vector2(340,45),20,gold)
 label("v"+str(ProjectSettings.get_setting("application/config/version")),a+Vector2(517,54),19)
 for i in 5:
  var active=w.auto_mode if i==0 else not w.auto_mode and w.dist==[0,32,64,112,120][i]
  var p=a+Vector2(32+116*i,92)
  box(p,Vector2(111,68),gold if active else Color("34466a"))
  centered(["Auto","Bajo","Medio","Alto","Ultra"][i],p+Vector2(55,34),20,dark if active else Color.WHITE)
  if active:loot_spark(p+Vector2(15,34),7,dark)
 label("Distancia de visión",a+Vector2(38,217),25)
 label(str(w.dist)+" m",a+Vector2(498,217),25,gold)
 var l=a+Vector2(52,266)
 draw_line(l,l+Vector2(534,0),Color("627596"),9)
 var end=l+Vector2(534*(w.dist-24)/96.,0)
 draw_line(l,end,gold,9)
 draw_circle(end,19,Color("101832"))
 loot_spark(end,22,gold)
 loot_spark(end,10,Color.WHITE)
 label("24 m",l+Vector2(-16,47),19)
 label("120 m",l+Vector2(488,47),19)
 label("Auto ajusta la distancia según los FPS." if w.auto_mode else "Ultra · Día y noche en 24 minutos" if w.dist==120 else "Ajuste manual. La ciudad sigue visible.",a+Vector2(38,359),22)
 box(a+Vector2(35,392),Vector2(235,68),Color("34466a"))
 label("Volver al inicio",a+Vector2(61,435),22)
 box(a+Vector2(291,392),Vector2(310,68),gold)
 label("Guardar y volver",a+Vector2(345,436),23,dark)
var altitude_id=-1
func reset():
 press_times.clear()
 web_pinching=false
 joystick_can_pinch=false
 pinch_id=-1
 altitude_id=-1
 w.pet.thrust=0.
 blocking_id=-1
 w.stop_motion()
 w.joystick=-1
 w.orbit=-1
 w.stick=Vector2.ZERO
 slider=-1
func _notification(what):
 if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready():
  if is_instance_valid(w.photo) and w.photo.active:
   w.photo.drag_id=-1
   web_pinching=false
  else:reset()
func _input(e):
 if is_instance_valid(w.photo) and w.photo.active:return
 if not open and e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_P:
  w.photo.enter()
  get_viewport().set_input_as_handled()
  return
 if w.pet.flying and e is InputEventKey and e.keycode in [KEY_SPACE,KEY_SHIFT]:
  w.pet.thrust=(1. if e.keycode==KEY_SPACE else -1.) if e.pressed else 0.
  return
 if portrait():return
 if e is InputEventKey and e.keycode==KEY_B and not e.echo and not open:w.duel.block(e.pressed)
 if e is InputEventKey and e.pressed and not e.echo and not open:
  if e.keycode==KEY_G:w.combat.attack(true)
  if e.keycode==KEY_F:w.combat.attack()
  if e.keycode==KEY_Q:w.combat.toggle_lock()
  if e.keycode==KEY_E:w.grip_requested=true
  if e.keycode==KEY_SPACE:w.jump_requested=true
  if e.keycode==KEY_SHIFT:w.dash_requested=true
 if web_pinching and e is InputEventMagnifyGesture:return
 if e is InputEventMagnifyGesture and not open and pinch_id<0 and e.factor>0.:
  w.zoom_distance=clampf(w.zoom_distance/e.factor,1.65,10.)
  return
 if not (e is InputEventScreenTouch or e is InputEventScreenDrag or e is InputEventMouseButton or e is InputEventMouseMotion):return
 var p=e.position
 var id=e.index if e is InputEventScreenTouch or e is InputEventScreenDrag else 100
 var drag=e is InputEventMouseMotion or e is InputEventScreenDrag
 if not drag and not e.pressed:
  if id==pinch_id:
   pinch_id=-1
   return
  if id==w.orbit and pinch_id>=0:
   w.orbit=pinch_id
   last_orbit=pinch_point
   pinch_id=-1
   return
  if id==altitude_id:
   altitude_id=-1
   w.pet.thrust=0.
  if id==blocking_id:
   blocking_id=-1
   w.duel.block(false)
  if id==w.joystick:
   joystick_can_pinch=false
   w.stick=Vector2.ZERO
   w.joystick=-1
  if id==w.orbit:w.orbit=-1
  if id==slider:slider=-1
  return
 if open:
  var q=p-size/2+Vector2(319,245)
  if bag_open:
   if not drag:bag_input((p-bag_origin())/bag_scale())
   return
  if skills_open:
   if not drag:skills_input(q)
   return
  if not drag and q.x>30 and q.x<610:
   if Rect2(185,19,310,52).has_point(q):
    w.wardrobe.select((w.wardrobe.index+1)%6)
    return
   if q.y>=92 and q.y<=160:
    var i=clampi(int((q.x-32)/116.),0,4)
    w.auto_mode=i==0
    w.dist=[64,32,64,112,120][i]
    w.update_tiles()
   if abs(q.y-266)<38:slider=id
   if q.y>=392 and q.y<=462:
    if q.x<271:
     w.duel.leave()
     w.reset_motion()
     w.hero.position=Vector3.ZERO
     w.yaw=0.
     w.pitch=.118
     w.reach=4.35
     w.hero.rotation.y=0.
    w.save()
    reset()
    open=false
  if slider==id:
   w.auto_mode=false
   w.dist=24+4*clampi(roundi((q.x-52)*24./534),0,24)
   w.update_tiles()
  return
 if not drag:
  if p.distance_to(photo_center())<=30.:
   w.photo.enter()
   get_viewport().set_input_as_handled()
   return
  for center in [action_center(0),action_center(1),grip_center(),kick_center(),block_center(),lock_center()]:
   if p.distance_to(center)<=68.:
    press_times[center]=w.t+.145
    break
  if p.y<106 and p.x>size.x-right_pad-249:
   reset()
   open=true
  elif level_rect().has_point(p) and not w.duel.active and w.route<0 and w.lift==0.:
   reset()
   skills_open=true
   open=true
  elif not w.duel.active and w.route<0 and w.lift==0. and bag_rect().has_point(p):
   reset()
   open=true
   bag_open=true
   pocket=0
   preview=-1
  elif w.pet.form>=4 and w.pet.allowed() and flight_rect().has_point(p):w.pet.toggle()
  elif w.route<0 and duel_rect().has_point(p):
   if w.duel.active:
    reset()
    w.duel.leave()
   elif w.lift==0.:
    reset()
    w.duel.start()
  elif w.combat.can_fight() and p.distance_to(block_center())<=59:
   blocking_id=id
   w.duel.block(true)
  elif p.distance_to(lock_center())<=60 and w.available_grip()>=0:w.grip_requested=true
  elif w.combat.can_fight() and p.distance_to(grip_center())<=68:w.combat.attack()
  elif w.combat.can_fight() and p.distance_to(kick_center())<=65:w.combat.attack(true)
  elif w.combat.nearby() and p.distance_to(lock_center())<=52:w.combat.toggle_lock()
  elif w.pet.flying and (p.distance_to(action_center(0))<=68 or p.distance_to(action_center(1))<=68):
   altitude_id=id
   w.pet.thrust=1. if p.distance_to(action_center(0))<=68 else -1.
  elif p.distance_to(action_center(0))<=68:w.jump_requested=true
  elif p.distance_to(action_center(1))<=68:w.dash_requested=true
  elif web_pinching:return
  elif e is InputEventScreenTouch and pinch_id<0 and w.orbit>=0 and id!=w.orbit and (w.joystick>=0 or p.distance_to(Vector2(left_pad+165,size.y-bottom_pad-135))>92.):
   begin_pinch(id,p)
  elif e is InputEventScreenTouch and joystick_can_pinch and w.joystick>=0 and w.orbit<0 and id!=w.joystick and w.stick.length()<.14:
   w.orbit=w.joystick
   last_orbit=touch_start+w.stick*73.
   w.joystick=-1
   w.stick=Vector2.ZERO
   joystick_can_pinch=false
   begin_pinch(id,p)
  elif w.collect_at(p):return
  elif e is InputEventScreenTouch and w.orbit<0 and p.x>size.x*.26 and p.y<size.y*.6:
   w.orbit=id
   last_orbit=p
  elif p.x<size.x*.45 and w.joystick==-1:
   w.joystick=id
   joystick_can_pinch=e is InputEventScreenTouch and p.distance_to(Vector2(left_pad+165,size.y-bottom_pad-135))>92.
   origin=p
   origin.x=clampf(p.x,left_pad+88,size.x*.45)
   origin.y=clampf(p.y,88,size.y-bottom_pad-88)
   touch_start=p
  elif p.x>=size.x*.45 and w.orbit==-1:
   w.orbit=id
   last_orbit=p
 elif web_pinching and id!=w.joystick:return
 elif pinch_id>=0 and (id==pinch_id or id==w.orbit):
  if id==pinch_id:pinch_point=p
  else:last_orbit=p
  var span=maxf(20.,last_orbit.distance_to(pinch_point))
  zoom_badge=.85
  var desired=pinch_zoom*pinch_span/span
  w.zoom_distance=clampf(desired,1.65,10.)
  if desired!=w.zoom_distance:
   pinch_zoom=w.zoom_distance
   pinch_span=span
 elif id==w.joystick:
  w.stick=((p-touch_start)/73).limit_length()
  if w.stick.length()>=.14:joystick_can_pinch=false
 elif id==w.orbit:
  # Track only the captured finger, even across the screen midpoint.
  var motion=p-last_orbit
  last_orbit=p
  w.yaw-=motion.x*.005
  w.pitch=clampf(w.pitch+motion.y*.004,-.18,1.08)

func draw_pact():
 for i in 5:
  var shape=PackedVector2Array()
  for k in 10:
   shape.append(Vector2(left_pad+159+i*17,90)+Vector2.UP.rotated(k*PI/5.)*(4. if k%2 else 8.5))
  draw_colored_polygon(shape,gold if w.collected & (1<<i) else Color("667499"))
 if w.route>=0:return
 var center=Vector2((size.x+left_pad-right_pad)*.5,111)
 draw_compass(center-Vector2(0,69))
 if w.notice_left>0. or (w.t<3. and w.collected==0):
  var caption=w.pact_notice if w.notice_left>0. else "El pacto de las cinco estrellas"
  box(center-Vector2(216,26),Vector2(432,52),dark)
  centered(caption,center,19,gold)
 elif w.nearest_star>=0:
  var i=w.nearest_star
  var delta=w.sites[i]-w.hero.position
  var rel=delta.rotated(Vector3.UP,-w.yaw)
  var arrow=Vector2(rel.x,rel.z).normalized()
  if arrow.is_zero_approx():arrow=Vector2.UP
  var at=center-Vector2(115,0)
  var side=arrow.orthogonal()*9.
  box(center-Vector2(145,24),Vector2(290,48),dark)
  draw_colored_polygon(PackedVector2Array([at+arrow*14.,at-arrow*10.+side,at-arrow*6.,at-arrow*10.-side]),gold)
  centered("%s · %d m"%[w.SITE_NAMES[i],ceili(delta.length())],center+Vector2(17,0),19,Color.WHITE)

func kick_center():
 return grip_center()-Vector2(145,-42)

func lock_center():
 return kick_center()-Vector2(30,132)

func attack_button(center,caption,kick):
 var c=w.combat
 var lit=c.kicking==kick and c.stage>=0
 var rim=Color("74fbe9") if kick else gold
 medallion(center,65,rim,lit)
 mark(center-Vector2(0,16),caption,rim)
 centered(caption,center+Vector2(0,18),16,Color.WHITE)
 for i in 3:
  var filled=c.kicking==kick and i<c.combo
  draw_circle(center+Vector2((i-1)*18,37),6 if i==2 else 4,rim if filled else Color("807484"))

func impact_burst(c):
 if c.flash<=0. or w.cam.is_position_behind(c.impact_point):return
 var point=w.cam.unproject_position(c.impact_point)
 var age=1.-c.flash*4.
 var radius=(112. if c.finisher else 39.)*sqrt(age+.035)
 var tint=Color("76faff") if c.kicking else gold
 tint.a=1.-age
 if c.finisher:
  draw_arc(point,radius,0,TAU,48,tint,6.*(1.-age)+1.,true)
  draw_arc(point,radius*.78,0,TAU,48,Color(1,1,1,tint.a),2.,true)
 for i in (12 if c.finisher else 6):
  var d=Vector2.from_angle(i*2.4)
  draw_line(point+d*radius*.55,point+d*radius*(1.+.38*(i%2)),tint,5. if c.finisher else 3.,true)


func draw_combat():
 var c=w.combat
 var at=grip_center()
 var lock=lock_center()
 attack_button(at,"Golpe",false)
 attack_button(kick_center(),"Patada",true)
 impact_burst(c)
 var shield=block_center()
 var guard_tone=mint if w.duel.defending else gold
 medallion(shield,57,guard_tone,w.duel.defending)
 mark(shield-Vector2(0,10),"Guardia",guard_tone)
 centered("Guardia",shield+Vector2(0,23),16,Color.WHITE)
 if not c.nearby() or w.available_grip()>=0:return
 medallion(lock,49,mint if c.locked else gold,c.locked)
 centered("Liberar" if c.locked else "Fijar",lock,19,Color.WHITE)
 if w.duel.active:return
 var p=c.target.position+Vector3.UP*2.42
 if w.cam.is_position_behind(p):return
 var screen=w.cam.unproject_position(p)
 if screen.x<left_pad+106 or screen.x>size.x-right_pad-106:return
 screen.y=maxf(131,screen.y)
 box(screen-Vector2(101,27),Vector2(202,54),dark)
 var title="Entrenamiento" if c.offset().length()>c.RANGE else "¡En alcance!"
 if c.combo:title="%d golpes · %d daño"%[c.combo,c.damage] if c.combo>1 else "Golpe · %d daño"%c.damage
 if c.combo==3:title=("Media vuelta" if c.kicking else "Remate")+" · %d"%c.damage
 if c.respawn>0.:title="¡Derribado!"
 centered(title,screen-Vector2(0,7),17,gold if c.locked else Color.WHITE)
 draw_rect(Rect2(screen+Vector2(-84,10),Vector2(168,7)),Color("533248"))
 draw_rect(Rect2(screen+Vector2(-84,10),Vector2(c.hp*1.68,7)),Color("ff7963") if c.flash>0. else Color("54ead2"))

func draw_rivals():
 for unit in w.duel.rivals:
  if not unit.enemy.visible or unit.enemy.position.distance_to(w.hero.position)>15.:continue
  var top=unit.enemy.position+Vector3.UP*(2.94 if unit.boss else 2.37)
  if w.cam.is_position_behind(top):continue
  var at=w.cam.unproject_position(top)
  if at.x<left_pad+120 or at.x>size.x-right_pad-120 or at.y>size.y-64:continue
  at.y=maxf(181.,at.y)
  var caption=("JEFE  ·  " if unit.boss else "")+unit.title+"  Nv. %d"%unit.level
  box(at-Vector2(119,19),Vector2(238,38),Color("531c35ef") if unit.boss else dark)
  centered(caption,at,17,gold if unit.boss else Color.WHITE)

func flight_rect():
 return Rect2(left_pad+351,132,126,54)

func duel_rect():
 return Rect2(left_pad+40,132,142,54)

func block_center():
 return action_center(1)-Vector2(142,0)

func draw_duel():
 var d=w.duel
 var r=duel_rect()
 if not d.active:draw_rivals()
 if w.pet.form>=4 and w.pet.allowed() and (w.pet.flying or w.lift==0.):
  box(flight_rect().position,flight_rect().size,dark)
  centered("Aterrizar" if w.pet.flying else "Volar",flight_rect().get_center(),20,mint)
 if not d.active and w.lift>0.:return
 if not d.active:
  facet(bag_rect().position,bag_rect().size,Color("46304a"),Color("211624"),gold)
  draw_texture_rect(pack_icon,Rect2(bag_rect().position+Vector2(-7,-3),Vector2(55,60)),false)
  centered("Mochila",bag_rect().get_center()+Vector2(22,0),19,gold)
 box(r.position,r.size,dark)
 centered("Retirarse" if d.field else "Salir del duelo" if d.active else "Duelos",r.get_center(),20,gold)
 if not d.active:return
 var pos=Vector2((size.x+left_pad-right_pad)*.5,53)
 box(pos-Vector2(218,32),Vector2(436,73),dark)
 for i in 2:
  var hp=d.life if i==0 else w.combat.hp
  var left=pos+Vector2(-203+i*212,10)
  var title=d.actor.title+" Nv.%d"%d.actor.level if d.field else d.NAMES[d.round_id]
  centered(("Tú" if i==0 else title)+"  "+str(hp),left+Vector2(96,-19),15,gold if i==1 and d.field and d.actor.boss else Color.WHITE)
  draw_rect(Rect2(left,Vector2(194,11)),Color("533248"))
  draw_rect(Rect2(left,Vector2(194.*hp/(w.growth.max_life() if i==0 else d.actor.health),11)),Color("48e5ce") if i==0 else Color("ff7558"))
 var text=""
 var tone=gold
 if d.over():
  text=("¡Victoria!" if d.round_id==1 else "¡Victoria! Segundo duelo") if d.state=="won" else "Derrota · Fin del duelo"
  if d.field:text="¡Camino despejado!" if d.state=="won" else "Derrota · Fin del combate"
 elif d.state=="windup":
  text="¡Ataque fuerte!" if d.heavy else "¡Ataque!"
  tone=Color("ffab86")
 elif d.notice>0.:text=d.note
 elif d.defending:text="Guardia"
 elif w.combat.combo>0:text="%d golpes · %d daño"%[w.combat.combo,w.combat.damage]
 elif d.count==0:text="Mantén Guardia para bloquear"
 if text!="":
  box(pos+Vector2(-163,51),Vector2(326,47),dark)
  centered(text,pos+Vector2(0,73),19,tone)
 if d.state=="won":
  box(pos+Vector2(-186,104),Vector2(372,47),dark)
  centered(w.growth.reward,pos+Vector2(0,127),21,mint)
 if d.state=="windup":
  draw_rect(Rect2(pos+Vector2(-142,92),Vector2(284*(1.-d.timer/d.duration),4)),tone)
 if d.hurt>0.:draw_rect(Rect2(Vector2.ZERO,size),Color(1,.17,.08,d.hurt*.62),false,19.)
 if d.over():return

# Screen-space numbers survive the hit flash, camera rotation and a knockout.
var damage_font=FontVariation.new()
var numbers=[]
const RISE=144.

func expire_damage():
 while not numbers.is_empty() and w.t>=numbers[0].start+numbers[0].life:
  numbers.pop_front()

func show_damage(point,amount,kick,heavy,critical=false):
 expire_damage()
 if numbers.size()>=4:numbers.pop_front()
 var anchor=size*.5
 if not w.cam.is_position_behind(point):anchor=w.cam.unproject_position(point)
 var middle=clampf(anchor.x,left_pad+250.,maxf(left_pad+250.,size.x-right_pad-545.))
 var side=1 if numbers.is_empty() else -numbers.back().side
 var at=Vector2(middle+side*123.,clampf(anchor.y-28.,349.,maxf(349.,size.y-bottom_pad-220.)))
 # Reserve space for earlier hits even when the target moves across the view.
 for old in numbers:
  var prev=old.at+Vector2.UP*RISE*(w.t-old.start)
  if absf(prev.x-at.x)<194. and absf(prev.y-at.y)<99.:
   at.y=prev.y+99.
 var px=72 if heavy or critical else 54
 var caption="−%d"%amount
 var width=damage_font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
 numbers.append({"critical":critical,"at":at,"side":side,"start":w.t,"life":1.25 if heavy else 1.,
  "caption":caption,"px":px,"kick":kick,"heavy":heavy,"width":width})

var incoming=[]
func show_incoming(loss,strong):
 incoming.append({"start":w.t,"caption":"−%d"%loss,"px":80 if strong else 68})
 if incoming.size()>3:incoming.pop_front()

func draw_incoming():
 while not incoming.is_empty() and w.t-incoming[0].start>=1.35:incoming.pop_front()
 if incoming.is_empty():return
 var point=w.hero.position+Vector3.UP*1.9
 var base=size*.5 if w.cam.is_position_behind(point) else w.cam.unproject_position(point)
 base.x=clampf(base.x,size.x*.38,size.x*.62)
 base.y=clampf(base.y+35.,310.,size.y-150.)
 for i in incoming.size():
  var hit=incoming[i]
  var age=w.t-hit.start
  var opacity=1.-smoothstep(.96,1.35,age)
  var pop=1.+.27*(1.-smoothstep(0.,.17,age))
  var at=base+Vector2(0,92*(i+1-incoming.size())-94*smoothstep(0.,1.35,age))
  var width=damage_font.get_string_size(hit.caption,HORIZONTAL_ALIGNMENT_LEFT,-1,hit.px).x
  var pos=Vector2(-width*.5,hit.px*.34)
  draw_set_transform(at,0.,Vector2.ONE*pop)
  draw_string_outline(damage_font,pos+Vector2(0,4),hit.caption,HORIZONTAL_ALIGNMENT_LEFT,-1,hit.px,13,Color(.12,.01,.05,opacity))
  draw_string_outline(damage_font,pos,hit.caption,HORIZONTAL_ALIGNMENT_LEFT,-1,hit.px,4,Color(1.,.94,.88,opacity))
  draw_string(damage_font,pos,hit.caption,HORIZONTAL_ALIGNMENT_LEFT,-1,hit.px,Color(1.,.08,.17,opacity))
  draw_set_transform(Vector2.ZERO)

func draw_damage():
 expire_damage()
 for hit in numbers:
  var age=w.t-hit.start
  if age>=hit.life:continue
  var opacity=1.-smoothstep(hit.life-.22,hit.life,age)
  var pop=1.+(.23 if hit.heavy else .16)*(1.-smoothstep(0.,.17,age))
  var at=hit.at+Vector2.UP*RISE*age
  var ink=Color("69fff6") if hit.kick else Color("ffdb42")
  if hit.critical:ink=Color("ff7043")
  ink=ink.lerp(Color.WHITE,.8*(1.-smoothstep(.0,.13,age)))
  ink.a=opacity
  var origin=Vector2(-hit.width*.5,hit.px*.34)
  var outline=10 if hit.heavy else 8
  draw_set_transform(at,0.,Vector2.ONE*pop)
  if hit.critical:
   box(Vector2(-57,-57),Vector2(114,29),Color("741738",opacity))
   centered("¡CRÍTICO!",Vector2(0,-43),19,Color(1.,.92,.52,opacity))
  draw_string_outline(damage_font,origin+Vector2(1,5),hit.caption,HORIZONTAL_ALIGNMENT_LEFT,-1,hit.px,outline+2,Color(.02,.015,.07,.72*opacity))
  draw_string_outline(damage_font,origin,hit.caption,HORIZONTAL_ALIGNMENT_LEFT,-1,hit.px,outline,Color(.055,.042,.14,opacity))
  draw_string(damage_font,origin,hit.caption,HORIZONTAL_ALIGNMENT_LEFT,-1,hit.px,ink)
  draw_set_transform(Vector2.ZERO)

func draw_compass(c):
 var span=clampf((size.x-left_pad-right_pad-685)*.5,102.,260.)
 box(c-Vector2(span+10,29),Vector2(span*2+20,42),Color(.04,.06,.17,.48))
 draw_line(c-Vector2(span,0),c+Vector2(span,0),Color.WHITE,1.5)
 for i in 24:
  var offset=wrapf(i*PI/12.+w.yaw,-PI,PI)/2.04
  if absf(offset)>1.:continue
  var tick=c+Vector2(offset*span,0)
  draw_line(tick-Vector2(0,3),tick+Vector2(0,8 if i%6==0 else 4),Color.WHITE,2.)
  if i%6==0:centered(["N","E","S","O"][i/6],tick-Vector2(0,15),18,Color.WHITE)
 draw_colored_polygon(PackedVector2Array([c+Vector2(-6,11),c+Vector2(6,11),c]),Color.WHITE)
 var rel=(w.route_art.inn-w.hero.position).rotated(Vector3.UP,-w.yaw)
 var bearing=atan2(rel.x,-rel.z)/2.04
 var p=c+Vector2(clampf(bearing,-1.,1.)*span,0)
 var diamond=PackedVector2Array([p+Vector2.UP*11,p+Vector2.RIGHT*10,p+Vector2.DOWN*11,p+Vector2.LEFT*10,p+Vector2.UP*11])
 draw_colored_polygon(diamond,dark)
 draw_polyline(diamond,gold,3.)
 draw_circle(p,4,gold)
 box(p+Vector2(-67,13),Vector2(134,25),dark)
 centered("Posada · %d m"%ceili(rel.length()),p+Vector2(0,25),16,gold)
