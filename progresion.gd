extends RefCounted

var path=""
var level=1
var xp=0
var ranks=[0,0,0]
var saved=true
var reward=""
var gems=0
var meters=0.

func chance():
 var rate=10
 for i in 10:rate+=(gems>>i)&1
 return rate

func needed():
 return 100+20*(level-1)

func available():
 return level-1-ranks[0]-ranks[1]-ranks[2]

func max_life():
 return 100+5*ranks[2]

func restore(file):
 path=file
 var cfg=ConfigFile.new()
 if not FileAccess.file_exists(path):return
 if cfg.load(path)!=OK:
  saved=false
  return
 bag.clear()
 meters=clampf(float(cfg.get_value("pet","meters",0.)),0.,2500.)
 for id in 20:
  var qty=int(cfg.get_value("bag",str(id),0))
  if qty>0:bag[id]=qty
 for i in 2:
  var gear=int(cfg.get_value("gear",str(i),-1))
  worn[i]=gear if gear>=10+5*i and gear<15+5*i and bag.has(gear) else -1
 gems=int(cfg.get_value("hero","gems",0))&1023
 level=maxi(1,int(cfg.get_value("hero","level",1)))
 xp=clampi(int(cfg.get_value("hero","xp",0)),0,needed()-1)
 ranks=[0,0,0]
 for i in 3:
  ranks[i]=clampi(int(cfg.get_value("skills",str(i),0)),0,available())

func persist():
 var cfg=ConfigFile.new()
 cfg.set_value("pet","meters",meters)
 for id in bag:cfg.set_value("bag",str(id),bag[id])
 for i in 2:cfg.set_value("gear",str(i),worn[i])
 cfg.set_value("hero","level",level)
 cfg.set_value("hero","gems",gems)
 cfg.set_value("hero","xp",xp)
 for i in 3:cfg.set_value("skills",str(i),ranks[i])
 saved=cfg.save(path)==OK and (not OS.has_feature("web") or OS.is_userfs_persistent())

func victory(amount):
 var before=level
 xp+=amount
 while xp>=needed():
  xp-=needed()
  level+=1
 persist()
 reward="+%d XP"%amount
 if level>before:reward+="   ·   ¡Nivel %d!   +1 punto"%level
 else:reward+="   ·   %d / %d XP"%[xp,needed()]

func improve(i):
 if i<0 or i>=3 or available()<=0:return
 ranks[i]+=1
 persist()

func refund():
 ranks=[0,0,0]
 persist()

const TYPES=["Mineral","Pluma","Guantes","Botas"]
const GRADES=["Común","Inusual","Raro","Épico","Legendario"]
const TONES=["d0dae8","73efa1","69c8ff","d699ff","ffcb58"]
var bag={}
var worn=[-1,-1]

func equip(id):
 if id<10 or id>=20 or not bag.has(id):return
 var slot=0 if id<15 else 1
 worn[slot]=-1 if worn[slot]==id else id
 persist()

func bonus(kick):
 var id=worn[1 if kick else 0]
 return 0 if id<0 else id%5+1

func deposit(items):
 for id in items:bag[id]=bag.get(id,0)+1
 persist()
