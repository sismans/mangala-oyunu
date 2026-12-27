extends Node
const TRACKS=["serenler","safranbolu","karahisar","kahta"]
const NAMES=["Serenler Zeybeği","Safranbolu Yolları","Karahisar Kalesi","Kâhta Çayı"]
var voices=[]
var clips={}
var music=AudioStreamPlayer.new()
var ambience=AudioStreamPlayer.new()
var index=0
var enabled=true
var ptr=0
var volume=.38

func _ready():
	for key in TRACKS+["hand","pour","bell","air","tap0","tap1","tap2","tap3","tap4","tap5"]:
		clips[key]=load("res://assets/ses/"+key+".wav")
	for i in 12:
		var voice=AudioStreamPlayer.new()
		voices.append(voice)
		add_child(voice)
	add_child(music)
	add_child(ambience)
	music.finished.connect(next)
	ambience.stream=clips.air
	ambience.volume_db=-39
	ambience.finished.connect(ambience.play)
	song()

func apply(effects,air,amount):
	enabled=effects
	if air!=ambience.playing:
		ambience.playing=air
	volume=amount
	music.volume_db=linear_to_db(maxf(.0001,volume))-10.
	music.stream_paused=volume<=0.

func next():
	index=(index+1)%TRACKS.size()
	song()

func song():
	music.stream=clips[TRACKS[index]]
	if DisplayServer.get_name()!="headless":
		music.play()
	music.stream_paused=volume<=0.

func play(key):
	if DisplayServer.get_name()=="headless":
		return
	if not enabled:
		return
	var voice=voices[ptr]
	ptr=(ptr+1)%voices.size()
	voice.stream=clips[("tap"+str(randi()%6)) if key=="tap" else key]
	voice.pitch_scale=randf_range(.90,1.11)
	voice.volume_db=randf_range(-11,-7)
	voice.play()

func shutdown():
	enabled=false
	music.finished.disconnect(next)
	ambience.finished.disconnect(ambience.play)
	for voice in voices+[music,ambience]:
		voice.stop()
		voice.stream=null
