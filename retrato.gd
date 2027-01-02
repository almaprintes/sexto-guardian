extends RefCounted

var nose
var soft=false
var eyes=[]
var brows=[]
var mouth=[]
var tension=0.
var flinch=0.
var breath=0.

func build(w,root):
 for s in [-1,1]:
  var eye=w.joint(root,Vector3(.088*s,1.548,-.204))
  eye.rotation.y=-s*.39
  eyes.append(eye)
  w.part(eye,2,Vector3.ZERO,Vector3(.119,.067,.027),"fff4df")
  w.part(eye,2,Vector3(-.004*s,0,-.013),Vector3(.058,.067,.013),"271c38")
  w.part(eye,2,Vector3(-.004*s,-.013,-.02),Vector3(.044,.033,.009),"ba672e")
  w.part(eye,2,Vector3(-.004*s,0,-.025),Vector3(.024,.043,.007),"281633")
  w.part(eye,2,Vector3(-.014,.012,-.03),Vector3(.016,.017,.007),"fffef3")
  w.part(eye,2,Vector3(.004*s,.026,-.019),Vector3(.139,.021,.015),"1d162c",Vector3(0,0,s*.12))
  brows.append(w.part(root,2,Vector3(.091*s,1.607,-.206),Vector3(.136,.022,.021),"34243d",Vector3(0,-s*.4,.09*s)))
  mouth.append(w.part(root,2,Vector3(.021*s,1.457,-.211),Vector3(.051,.009,.012),"75333a"))
 nose=w.part(root,2,Vector3(0,1.502,-.216),Vector3(.036,.054,.04),"f1ac80")

func pose(time,dt,effort,hurt,running):
 var blend=1.-exp(-16.*dt)
 tension=lerpf(tension,effort,blend)
 flinch=lerpf(flinch,hurt,blend)
 breath=lerpf(breath,running,blend)
 var phase=fposmod(time,8.7)
 var blink=1.-smoothstep(.012,.091,minf(absf(phase-3.1),absf(phase-7.94)))
 for i in 2:
  var s=2*i-1
  eyes[i].scale.y=maxf(.065,(1.-blink)*(1.-.24*tension-.84*flinch))
  if soft:eyes[i].scale.y*=.8
  brows[i].rotation.z=s*((.006 if soft else .07)+.32*tension-.45*flinch)
  brows[i].position.y=(1.647 if soft else 1.61)-.017*tension+.012*flinch
  mouth[i].rotation.z=s*((.035 if soft else .15)-.26*tension-.28*flinch)
  mouth[i].scale.y=.009+.022*flinch+.012*breath*(.6+.4*sin(time*8.))
