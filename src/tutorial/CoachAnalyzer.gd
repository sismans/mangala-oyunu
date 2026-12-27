extends RefCounted
const Rules=preload("../core/RuleEngine.gd")

static func describe(r):
	if r.board.ended:
		return "Set biter • %d taş %s" % [r.remaining,"alırsın" if r.sweeper==r.player else "rakibe gider"]
	if r.again:
		return "Tekrar oyna!"
	if r.captured.size()==2:
		return "Boş kuyu ve karşısı • +%d taş" % r.gain
	if r.gain:
		return "Çift yaparsın • +%d taş" % r.gain
	for i in r.board.moves():
		var reply=Rules.play(r.board,i)
		if reply.captured.size()==1:
			return "Dikkat, rakibe çift fırsatı!"
	return "Sıra rakibe geçer"
