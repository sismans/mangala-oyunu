extends RefCounted

var board: RefCounted
var source: int
var player: int
var path: Array[int] = []
var last: int
var again := false
var captured: Array[int] = []
var gain := 0
var sweeper := -1
var swept: Array[int] = []
var remaining := 0
