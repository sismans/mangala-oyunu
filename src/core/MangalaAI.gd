extends RefCounted
const Rules = preload("RuleEngine.gd")
var deadline: int
var side: int
var timed_out := false
var depth_reached := 0

func choose(board, level: int, budget_ms=650) -> int:
	side = board.turn
	var moves = board.moves()
	if moves.is_empty():
		return -1
	if level==0 and randf()<.68:
		return moves.pick_random()
	var options=ordered(board)
	var best=options[0].source
	if level<2:
		return best
	deadline=Time.get_ticks_msec()+budget_ms
	timed_out=false
	for depth in range(1,30):
		var score=-INF
		var pick=best
		for r in options:
			var value=search(r.board,depth-1,score,INF)
			if timed_out:
				return best
			if value>score:
				score=value
				pick=r.source
		best=pick
		depth_reached=depth
		for i in options.size():
			if options[i].source==best:
				options.push_front(options.pop_at(i))
				break
		if score>=10000:
			break
	return best

func priority(r):
	if r.board.ended:
		return 1000 if r.board.winner()==r.player else (0 if r.board.winner()==-1 else -1000)
	return r.gain*3 + (8 if r.again else 0) + r.path.count(6+r.player*7)

func ordered(b):
	var out=[]
	for i in b.moves():
		out.append(Rules.play(b,i))
	out.sort_custom(func(a,c): return priority(a)>priority(c))
	return out

func search(b,depth,alpha,beta) -> float:
	if Time.get_ticks_msec()>=deadline:
		timed_out=true
		return 0
	var diff=(b.pits[6]-b.pits[13])*(1 if side==0 else -1)
	if b.ended:
		return sign(diff)*10000+diff
	if depth==0:
		var mobility=0
		for i in 6:
			mobility+=int(b.pits[side*7+i]>0)-int(b.pits[(1-side)*7+i]>0)
		return diff*10+mobility+(3 if b.turn==side else -3)
	# Extra moves retain the same player, so depth parity is not a turn indicator.
	var maximize=b.turn==side
	var value=-INF if maximize else INF
	for r in ordered(b):
		var v=search(r.board,depth-1,alpha,beta)
		if maximize:
			value=maxf(value,v)
			alpha=maxf(alpha,value)
		else:
			value=minf(value,v)
			beta=minf(beta,value)
		if beta<=alpha or timed_out:
			break
	return value
