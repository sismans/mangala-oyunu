extends SceneTree
const State = preload("../src/core/BoardState.gd")
const Rules = preload("../src/core/RuleEngine.gd")
const Series = preload("../src/core/Series.gd")
var failed := 0
var checks := 0

func check(ok: bool, label: String):
	checks += 1
	if not ok:
		failed += 1
		printerr(label)

func move(pits, i, side=0):
	var b = State.new()
	b.pits = PackedInt32Array(pits)
	b.turn = side
	return Rules.play(b, i)

func _init():
	var b = State.new()
	check(b.moves().size()==6 and Array(b.pits).reduce(add)==48, "açılış")
	check(Rules.play(b,-1)==null and Rules.play(b,7)==null and Rules.play(b,6)==null, "geçersiz")
	var r = Rules.play(b,3)
	check(r.path==[3,4,5,6] and r.again and r.board.turn==0 and b.pits[3]==4,"ilk hamle")
	r = move([1,0,1,0,0,0,20, 1,0,0,0,4,0,21],0)
	check(r.gain==5 and r.captured==[1,11] and r.board.pits[6]==25 and not r.board.ended,"tek ve karşı")
	check(Rules.play(r.board,8)==null,"boş")
	r = move([1,0,1,0,0,0,20, 5,0,0,0,0,0,21],0)
	check(r.gain==0 and r.board.pits[1]==1 and r.board.turn==1,"boş karşı")
	r = move([0,2,0,0,0,1,20, 4,0,0,0,0,0,21],5)
	check(r.again and r.path==[6],"tek hazine")
	r = move([0,2,0,0,0,3,20, 3,1,0,0,0,0,19],5)
	check(r.gain==4 and r.board.pits[6]==25 and r.captured==[7],"çift")
	r = move([0,2,0,0,0,3,20, 2,2,0,0,0,0,19],5)
	check(r.gain==0 and r.board.pits[7]==3,"tek toplam")
	r = move([0,2,0,0,0,3,20, 3,0,0,0,0,0,20],5)
	check(r.sweeper==1 and r.remaining==3 and r.board.pits[13]==23,"rakip bitti")
	r = move([0,0,0,0,0,1,19, 4,0,0,0,0,0,24],5)
	check(r.board.ended and not r.again and r.board.winner()==-1 and r.remaining==4 and Rules.play(r.board,0)==null,"24–24")
	for p in 2:
		for n in [13,14,27,46]:
			b = State.new()
			b.pits.fill(0)
			b.turn = p
			b.pits[7*p+5] = n
			b.pits[7*(1-p)] = 48-n
			r = Rules.play(b,7*p+5)
			check(r.path.size()==n and (13-7*p) not in r.path and r.path[8]==7*p and r.path[12]==7*p+4,"tam tur")
	var series = Series.new(3,1)
	series.record(1)
	check(series.starter()==0 and not series.done,"B")
	series.record(0)
	check(series.starter()==1,"A")
	series.record(-1)
	check(series.done and series.points==[0.5,0.5],"tur beraberlik")
	series = Series.new(3,0)
	series.record(1)
	series.record(1)
	check(series.done and series.points==[0.0,1.0],"erken bitiş")
	series = Series.new(5,0)
	for x in [0,1,1,-1,1]:
		series.record(x)
	check(series.done and series.points==[1.5,3.5],"beşli")
	seed(2031)
	for game in 250:
		b = State.new()
		b.turn = game % 2
		for i in 500:
			if b.ended:
				break
			r = Rules.play(b,b.moves().pick_random())
			check(Array(r.board.pits).reduce(add)==48 and Array(r.board.pits).min()>=0 and r.path.size()==b.pits[r.source] and not r.path.has(13-7*b.turn),"taş korunumu")
			b = r.board
		check(b.ended and b.pits[6]+b.pits[13]==48,"tam set")
	print(checks, " kontrol, ", failed, " hata")
	quit(int(failed>0))

func add(a,b):
	return a+b
