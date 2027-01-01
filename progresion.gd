extends RefCounted

var path=""
var level=1
var xp=0
var ranks=[0,0,0]
var saved=true
var reward=""
var gems=0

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
 gems=int(cfg.get_value("hero","gems",0))&1023
 level=maxi(1,int(cfg.get_value("hero","level",1)))
 xp=clampi(int(cfg.get_value("hero","xp",0)),0,needed()-1)
 ranks=[0,0,0]
 for i in 3:
  ranks[i]=clampi(int(cfg.get_value("skills",str(i),0)),0,available())

func persist():
 var cfg=ConfigFile.new()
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
