extends SceneTree
# Kuralları motordan bağımsız, oyuncuya göre yazılmış ikinci bir uygulamayla karşılaştırır.
const State=preload("../src/core/BoardState.gd")
const Rules=preload("../src/core/RuleEngine.gd")

# own/opp: oyuncunun kendi yönünde 6 kuyu. Dönüş: [own, opp, hazine, rakip hazine, tekrar, bitti]
func reference(own: Array, opp: Array, mine: int, theirs: int, pit: int) -> Array:
	var hand: int=own[pit]
	own[pit]=0
	var lane=pit # 0-5 kendi kuyuları, 6 hazine, 7-12 rakip kuyuları
	if hand==1:
		lane+=1
	var last=lane
	var was_empty=false
	while hand>0:
		last=lane
		was_empty=false
		if lane<6:
			was_empty=own[lane]==0
			own[lane]+=1
		elif lane==6:
			mine+=1
		else:
			opp[lane-7]+=1
		hand-=1
		lane=(lane+1)%13
	if last>6 and opp[last-7]%2==0:
		mine+=opp[last-7]
		opp[last-7]=0
	elif last<6 and was_empty and last!=pit and opp[5-last]>0:
		mine+=opp[5-last]+own[last]
		opp[5-last]=0
		own[last]=0
	var a=own.reduce(func(x,y): return x+y)
	var b=opp.reduce(func(x,y): return x+y)
	if a==0:
		return [own,[0,0,0,0,0,0],mine+b,theirs,false,true]
	if b==0:
		return [[0,0,0,0,0,0],opp,mine,theirs+a,false,true]
	return [own,opp,mine,theirs,last==6,false]

func _init():
	seed(48)
	var moves=0
	var errors=0
	for game in 3000:
		var b=State.new()
		b.turn=game%2
		while not b.ended:
			var p=b.turn*7
			var q=7-p
			for i in b.moves():
				var want=reference(Array(b.pits.slice(p,p+6)),Array(b.pits.slice(q,q+6)),b.pits[p+6],b.pits[q+6],i-p)
				var r=Rules.play(b,i)
				var got=[Array(r.board.pits.slice(p,p+6)),Array(r.board.pits.slice(q,q+6)),r.board.pits[p+6],r.board.pits[q+6],r.again,r.board.ended]
				moves+=1
				var next_ok=r.board.ended or r.board.turn==(b.turn if r.again else 1-b.turn)
				if got!=want or not next_ok:
					errors+=1
					if errors<5:
						printerr(b.pits," ",i," ",want," ",got)
			b=Rules.play(b,b.moves().pick_random()).board
	print(moves," hamle karşılaştırıldı, ",errors," fark")
	quit(int(errors>0))
