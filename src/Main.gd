extends Node3D
const State=preload("core/BoardState.gd")
const Rules=preload("core/RuleEngine.gd")
const Series=preload("core/Series.gd")
const AI=preload("core/MangalaAI.gd")
const Coach=preload("tutorial/CoachAnalyzer.gd")
var tutor=preload("tutorial/TutorialManager.gd").new()
var mat=preload("visuals/ThemeManager.gd").new()
var table=preload("visuals/BoardBuilder3D.gd").new()
var cam=preload("visuals/CameraDirector.gd").new()
var stones=preload("visuals/StoneManager3D.gd").new()
var fx=preload("visuals/VFXManager.gd").new()
var sound=preload("audio/AudioManager.gd").new()
var ui=preload("ui/HUD.gd").new()
var cfg={"camp":false,"theme":0,"high":false,"cinema":true,"coach":true,"effects":true,"air":false,"music":.38,"progress":0,"quick":0}
var board=State.new()
var series
var local_duel=false
var level=0
var length=1
var mode="menu"
var busy=false
var thread=Thread.new()
var ai=AI.new()
var ai_delay=0.
var review=-1
var saved_case=[]
var missed=0
var hovered=-1
var file=ConfigFile.new()
var persist=true

func _ready():
	get_tree().auto_accept_quit=false
	get_window().close_requested.connect(close)
	if persist and file.load("user://ayarlar.cfg")==OK:
		for k in cfg:
			cfg[k]=file.get_value("oyun",k,cfg[k])
	if "--osmanli" in OS.get_cmdline_user_args():
		cfg.camp=true
	add_child(table)
	mat.lighting(self)
	mat.profile(cfg.high)
	table.build(mat)
	var room=preload("visuals/Twilight.gd").new()
	add_child(room)
	room.build(table,mat)
	add_child(cam)
	cam.attributes_ref=mat.attributes
	cam.cinema=cfg.cinema
	add_child(sound)
	sound.apply(cfg.effects,cfg.air,cfg.music)
	add_child(fx)
	fx.compat=mat.compat
	add_child(stones)
	stones.setup(mat,fx,cam,sound)
	stones.dropping.connect(show_drop)
	apply_theme()
	ui.game=self
	add_child(ui)
	home()

func apply_theme():
	cam.camp=cfg.camp
	fx.camp=cfg.camp
	stones.select(cfg.theme,cfg.camp)

func option(k,v):
	cfg[k]=v
	file.set_value("oyun",k,v)
	if persist:
		file.save("user://ayarlar.cfg")
	match k:
		"theme","camp":
			apply_theme()
			stones.reset(board)
		"high": mat.profile(v)
		"cinema": cam.cinema=v
		"effects","air","music": sound.apply(cfg.effects,cfg.air,cfg.music)

func fullscreen():
	var m=DisplayServer.window_get_mode()
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if m==DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)

var closing=false

func close():
	if closing:
		return
	closing=true
	get_tree().paused=true
	sound.shutdown()
	# Let the audio thread release its playbacks before the scene tree is destroyed.
	await get_tree().create_timer(.18,true,false,true).timeout
	get_tree().quit()

func _exit_tree():
	if thread.is_started():
		thread.wait_to_finish()

func home():
	if busy:
		return
	if thread.is_started():
		thread.wait_to_finish()
	mode="menu"
	tutor.easy.step=-1
	board=State.new()
	stones.reset(board)
	clear_preview()
	cam.menu=true
	cam.guided=false
	cam.intro=0
	cam.view(0)
	ui.home()

func start_learning():
	quick_lesson(0,true)

func quick_lesson(n,demonstrate=false):
	if busy:
		return
	lesson(tutor.easy.LESSONS[n],n)
	if demonstrate:
		watch()

func watch():
	if busy or not tutor.easy.active():
		return
	busy=true
	tutor.easy.showing=true
	tutor.solved=false
	board=tutor.start.copy()
	stones.reset(board)
	refresh()
	await get_tree().create_timer(1.65).timeout
	clear_preview()
	await stones.perform(tutor.result,true,true)
	board=tutor.result.board
	if tutor.index==4:
		await opponent_demo()
	fx.clear()
	ui.demonstrate_end()
	await get_tree().create_timer(1.95).timeout
	busy=false
	quick_lesson(tutor.easy.step)

func show_drop(i,number,total):
	fx.clear()
	fx.ring(i,fx.GOLD,fx.guide)
	ui.drop_caption(i,number,total)

func quick_action():
	if busy or not tutor.easy.active():
		return
	if tutor.solved:
		advance()
	else:
		study_click(tutor.target())

func academy():
	if busy:
		return
	home()
	ui.syllabus()

func camera_next():
	if busy:
		return
	cam.view((cam.mode+1)%3)
	refresh()

func aids():
	return length==1 and (local_duel or level!=2)

func toggle_coach():
	if not busy:
		option("coach",not cfg.coach)
		refresh()

func clear_preview():
	fx.clear()
	stones.hover(-1)
	hovered=-1
	if is_instance_valid(ui.tooltip):
		ui.tooltip.hide()

func refresh():
	clear_preview()
	ui.play_ui()
	draw_focus()

func draw_focus():
	if mode!="study" or tutor.solved or tutor.test():
		return
	if tutor.index==1:
		for j in 6:
			fx.ring(j,fx.GOLD,fx.guide)
		return
	var i=tutor.target()
	if tutor.hint and tutor.result:
		fx.preview(tutor.step()[4],tutor.result.path)
	else:
		fx.ring(i,fx.GOLD,fx.guide)

func lesson(n,quick_step=-1):
	if busy:
		return
	tutor.easy.step=quick_step
	mode="study"
	local_duel=false
	cam.menu=false
	cam.guided=true
	cam.view(0)
	cam.intro=0
	board=tutor.load_step(n)
	stones.reset(board)
	refresh()

func hint():
	if busy or tutor.solved or tutor.test():
		return
	tutor.hint=true
	refresh()
	if tutor.index==1:
		ui.tell("Alttaki altı gözden herhangi birine tıkla.")
	elif tutor.index==0:
		ui.tell("Sağ uçta adın yazan büyük göze tıkla.")
	else:
		ui.tell("Soldan %d. kuyuyu seç. " % (tutor.target()+1)+Coach.describe(tutor.result))

func undo():
	if not busy:
		lesson(tutor.index,tutor.easy.step)

func replay():
	if busy:
		return
	var solved=tutor.solved
	lesson(tutor.index)
	if tutor.index in [0,1]:
		hint()
		return
	busy=true
	clear_preview()
	ui.tell("İlk ve son taş nereye gidiyor? İzle.")
	await stones.perform(tutor.result,true)
	board=tutor.result.board
	if tutor.index==4:
		await opponent_demo()
	busy=false
	if solved:
		tutor.solved=true
		refresh()
	else:
		lesson(tutor.index)

func advance():
	if busy or not tutor.solved:
		return
	if tutor.easy.active():
		if tutor.easy.last():
			level=0
			length=1
			match_start()
		else:
			quick_lesson(tutor.easy.step+1)
	elif tutor.index==-1:
		match_start()
	elif tutor.final_step():
		level=0
		local_duel=false
		length=1
		match_start()
	else:
		lesson(tutor.index+1)

func setup_match(two):
	local_duel=two
	ui.setup()

func player(p):
	if local_duel:
		return "%d. oyuncu" % (p+1)
	return "Sen" if p==0 else "Bilgisayar"

func match_start():
	if busy:
		return
	review=-1
	missed=0
	series=Series.new(length,0 if length==1 else randi_range(0,1))
	new_set(series.first)

func new_set(starter):
	mode="match"
	tutor.easy.step=-1
	cam.guided=local_duel
	cam.menu=false
	cam.intro=0
	cam.view(0)
	board=State.new()
	board.turn=starter
	stones.reset(board)
	refresh()
	if starter==1 and not local_duel:
		think()

func think():
	ai_delay=.73
	thread.start(ai.choose.bind(board.copy(),level))

func _process(delta):
	if thread.is_started():
		ai_delay-=delta
		if not thread.is_alive() and ai_delay<=0:
			var choice=thread.wait_to_finish()
			if mode=="match" and board.turn==1 and not busy:
				move(choice)

func study_click(i):
	if busy or tutor.solved:
		return
	if not tutor.correct(i):
		if tutor.easy.active():
			ui.tell("Altın halkaya tıkla veya alttaki Oyna düğmesine bas.")
		else:
			ui.tell(tutor.explain(i))
		if not tutor.test():
			fx.spark(tutor.target(),fx.GOLD)
		return
	if tutor.index in [0,1]:
		fx.spark(i,fx.GOLD)
		sound.play("bell")
		finish_step()
	else:
		move(i)

func finish_step():
	tutor.solved=true
	if tutor.easy.active():
		option("quick",maxi(cfg.quick,tutor.easy.step+1))
	elif tutor.index>=0:
		option("progress",maxi(cfg.progress,tutor.index+1))
	refresh()

func revisit():
	tutor.custom=saved_case
	lesson(-1)

func note_missed(r):
	if r.board.ended and r.board.winner()==0:
		return
	var used=r.gain+(3 if r.again else 0)
	for k in board.moves():
		var alt=Rules.play(board,k)
		if alt.board.ended:
			continue
		var gap=alt.gain+(3 if alt.again else 0)-used
		if gap>missed:
			missed=gap
			review=3 if alt.again else (7 if alt.captured.size()==2 else 6)
			var prompt="Maçındaki bu konumda bir kez daha oynayabilirdin."
			if alt.gain:
				prompt="Maçındaki bu konumda %d taş alabilirdin." % alt.gain
			saved_case=[8,"Maçtan bir an",prompt+" Parlayan kuyuyu dene.",Array(board.pits),k,Coach.describe(alt),"Bu konum az önce oynadığın maçtan."]

func opponent_demo():
	if tutor.easy.active():
		ui.status.text="Şimdi rakip oynuyor"
	ui.tell("Üst sırayı izle. Rakip sola doğru oynar.")
	var response=Rules.play(board,7)
	await get_tree().create_timer(.65).timeout
	await stones.perform(response,true)
	board=response.board

func move(i):
	if busy:
		return
	var r=Rules.play(board,i)
	if not r:
		ui.tell("Üst sıradan dolu bir kuyu seç." if board.turn else "Alt sıradan dolu bir kuyu seç.")
		return
	busy=true
	clear_preview()
	if mode=="match" and board.turn==0 and not local_duel:
		note_missed(r)
	ui.tell("Son taşın düştüğü yeri izle." if mode=="study" else player(board.turn)+" oynuyor…")
	var guided=mode=="study" and tutor.easy.active()
	if guided:
		ui.moving()
	await stones.perform(r,mode=="study" and r.path.size()<8,guided)
	if guided:
		fx.clear()
	board=r.board
	if mode=="study" and tutor.index==4:
		await opponent_demo()
	busy=false
	if mode=="study":
		finish_step()
	elif board.ended:
		mode="result"
		series.record(board.winner())
		ui.result()
	else:
		refresh()
		if board.turn==1 and not local_duel:
			think()

func preview(i,pos):
	if mode=="study" and tutor.easy.active():
		return
	if i!=hovered:
		fx.clear()
		hovered=i
		stones.hover(-1)
		ui.tooltip.hide()
		if mode=="study":
			draw_focus()
			if not tutor.solved and i>=0 and i<6 and board.pits[i] and tutor.index!=0:
				stones.hover(i)
			return
		var r=Rules.play(board,i)
		if r:
			var help=aids() and cfg.coach and not local_duel
			stones.hover(i)
			fx.preview(i,r.path if help else [])
			if help:
				ui.tooltip.text=ui.say(Coach.describe(r))
				ui.tooltip.reset_size()
				ui.tooltip.show()
	if ui.tooltip.visible:
		ui.tooltip.position=(pos+Vector2(17,-69)).clamp(Vector2.ZERO,ui.root.size-ui.tooltip.size)

func _input(event):
	if mode=="study" and tutor.easy.active() and event is InputEventKey:
		if event.pressed and event.keycode in [KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]:
			get_viewport().set_input_as_handled()
			if not event.echo:
				quick_action()

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		if mode=="menu":
			ui.home()
		else:
			home()
		return
	if event is InputEventKey and event.pressed and event.keycode==KEY_F11:
		fullscreen()
		return
	if busy or mode not in ["study","match"]:
		return
	if not cam.guided and event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_RIGHT:
		cam.orbit(event.relative)
		return
	if not cam.guided and event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_WHEEL_UP or event.button_index==MOUSE_BUTTON_WHEEL_DOWN:
			cam.zoom=clampf(cam.zoom+(-.075 if event.button_index==MOUSE_BUTTON_WHEEL_UP else .075),.58,1.46)
			return
	if (board.turn!=0 and not local_duel) or (mode=="study" and tutor.solved):
		return
	if event is InputEventMouseMotion:
		preview(cam.hit(event.position),event.position)
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		var i=ui.pit_at(event.position)
		if i<0:
			i=cam.hit(event.position)
		if i<0 and not (mode=="study" and tutor.easy.active()):
			return
		if mode=="study":
			study_click(i)
		else:
			move(i)
