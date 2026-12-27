extends RefCounted
const Data=preload("LessonData.gd")
const State=preload("../core/BoardState.gd")
const Rules=preload("../core/RuleEngine.gd")
var index := 0
var solved := false
var hint := false
var custom = []
var start
var easy=preload("FirstSteps.gd").new()
var result

func load_step(n):
	index=n
	hint=false
	solved=false
	easy.showing=false
	start=State.new()
	if step()[3].is_empty():
		start.pits=PackedInt32Array(Data.STEPS[n-1][3])
		start=Rules.play(start,Data.STEPS[n-1][4]).board
	else:
		start.pits=PackedInt32Array(step()[3])
	result=Rules.play(start,step()[4])
	return start.copy()

func step():
	return custom if index==-1 else Data.STEPS[index]

func target():
	return step()[4]

func prompt():
	return step()[2]

func why():
	return step()[6]

func final_step():
	return index==Data.STEPS.size()-1

func test():
	return step()[0]==7

func correct(i):
	if index==1:
		return i>=0 and i<6
	if not test():
		return i==target()
	var r=Rules.play(start,i)
	if not r:
		return false
	match index-Data.EXAM:
		0: return r.again
		1: return r.gain==6 and r.captured.size()==1
		2: return r.gain==8 and r.captured.size()==2
	return false

func explain(i):
	if index==0:
		return "Sağ uçtaki büyük göz senin. Soldaki rakibin."
	if i==6 or i==13:
		return "Hazineden taş alınmaz. Alt sıradan bir kuyu seç."
	if i>6:
		return "Üst sıra rakibin. Sen alttan oynuyorsun."
	var r=Rules.play(start,i)
	if not r:
		return "Bu kuyu boş. İçinde taş olan bir kuyu seç."
	if not test():
		return "Bu örnek için altın işaretli kuyuyu kullan."
	if index==Data.EXAM:
		return "Bu hamle hazinende bitmiyor. İlk taş seçtiğin kuyuda kalır."
	if index==Data.EXAM+1:
		return "Son taşını rakibin 5 taşlı kuyusuna ulaştırmayı dene."
	return "Son taşını karşısında 7 taş olan boş kuyuya ulaştır."
