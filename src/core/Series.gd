extends RefCounted

var length: int
var first: int
var played := 0
var wins := [0,0]
var points := [0.0,0.0]
var done := false

func _init(n: int, starter: int):
	length = n
	first = starter

func record(winner: int):
	if done:
		return
	played += 1
	if winner >= 0:
		wins[winner] += 1
	done = played == length or (length == 3 and wins.max() >= 2)
	if length == 3:
		if not done:
			return
		winner = -1 if wins[0] == wins[1] else int(wins[1] > wins[0])
	if winner == -1:
		points[0] += 0.5
		points[1] += 0.5
	else:
		points[winner] += 1.0

func starter() -> int:
	if length == 5 and played > 0:
		return -1
	return (first + played) % 2
