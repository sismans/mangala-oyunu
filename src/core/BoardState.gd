extends RefCounted

# Artan indeksler her iki oyuncu için de saat yönünün tersine gider.
var pits := PackedInt32Array([4,4,4,4,4,4,0, 4,4,4,4,4,4,0])
var turn := 0
var ended := false

func copy():
	var b = get_script().new()
	b.pits = pits.duplicate()
	b.turn = turn
	b.ended = ended
	return b

func empty(side: int) -> bool:
	for i in range(side * 7, side * 7 + 6):
		if pits[i] > 0:
			return false
	return true

func moves() -> Array[int]:
	var out: Array[int] = []
	if not ended:
		for i in range(turn * 7, turn * 7 + 6):
			if pits[i] > 0:
				out.append(i)
	return out

func winner() -> int:
	if not ended or pits[6] == pits[13]:
		return -1
	return 0 if pits[6] > pits[13] else 1
