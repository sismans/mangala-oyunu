extends RefCounted

const State = preload("BoardState.gd")
const Result = preload("MoveResult.gd")

static func play(state: State, pit: int) -> Result:
	if state.ended or pit < state.turn * 7 or pit >= state.turn * 7 + 6 or state.pits[pit] <= 0:
		return null
	var r := Result.new()
	var b: State = state.copy()
	r.board = b
	r.source = pit
	r.player = b.turn
	var home := 6 + 7 * b.turn
	var count := b.pits[pit]
	b.pits[pit] = 0
	var at := pit
	for i in count:
		if i > 0 or count == 1:
			at = (at + 1) % 14
			if at == 19 - home:
				at = (at + 1) % 14
		r.path.append(at)
		b.pits[at] += 1
	r.last = at
	if at == home:
		r.again = true
	elif (at < home - 6 or at > home):
		if b.pits[at] % 2 == 0:
			r.captured.append(at)
	elif b.pits[at] == 1 and b.pits[12 - at] > 0:
		r.captured.assign([at, 12 - at])
	for k in r.captured:
		r.gain += b.pits[k]
		b.pits[home] += b.pits[k]
		b.pits[k] = 0
	if b.empty(0) or b.empty(1):
		b.ended = true
		r.again = false
		r.sweeper = 0 if b.empty(0) else 1
		if b.empty(0) and b.empty(1):
			r.sweeper = r.player
		var other := (1 - r.sweeper) * 7
		for k in range(other, other + 6):
			if b.pits[k]:
				r.swept.append(k)
				r.remaining += b.pits[k]
				b.pits[6 + 7 * r.sweeper] += b.pits[k]
				b.pits[k] = 0
	elif not r.again:
		b.turn = 1 - b.turn
	return r
