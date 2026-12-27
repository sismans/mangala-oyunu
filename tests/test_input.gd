extends SceneTree

var game
var errors=0

func _initialize():
	run.call_deferred()

func point(pos):
	for pressed in [true,false]:
		var event=InputEventMouseButton.new()
		event.button_index=MOUSE_BUTTON_LEFT
		event.position=pos
		event.pressed=pressed
		root.push_input(event,true)
		await process_frame
	await process_frame

func click(text):
	await process_frame
	await process_frame
	for item in game.ui.root.find_children("*","Button",true,false):
		if item.text==text:
			await point(item.get_global_rect().get_center())
			return
	errors+=1
	printerr("Bulunamadı ",text)

func run():
	game=preload("../src/Main.gd").new()
	game.persist=false
	root.add_child(game)
	game.cam.cinema=false
	Engine.time_scale=12
	await click("Adım adım öğren")
	while game.busy:
		await process_frame
	await click("Oyna")
	while game.busy:
		await process_frame
	await click("Devam et  →")
	await point(game.cam.unproject_position(game.table.center(1)))
	while game.busy:
		await process_frame
	if not game.tutor.solved or game.tutor.easy.step!=1:
		errors+=1
	var space_key=InputEventKey.new()
	space_key.keycode=KEY_SPACE
	space_key.pressed=true
	root.push_input(space_key,true)
	await process_frame
	if game.tutor.easy.step!=2:
		errors+=1
	await click("Menü")
	await click("Osmanlı  ·  Yeniçeriler")
	await click("İki kişi  ·  Aynı cihazda oyna")
	await click("Maça başla")
	Engine.time_scale=10
	for i in [0,7]:
		var side=game.board.turn
		await point(game.cam.unproject_position(game.table.center(i)))
		while game.busy:
			await process_frame
		if not game.local_duel or game.thread.is_started() or game.board.turn==side:
			errors+=1
	await click("Menü")
	await click("Klasik")
	await click("Bilgisayara karşı oyna")
	await click("Usta")
	await click("5 set")
	await click("Maça başla")
	if game.mode!="match" or game.length!=5 or game.level!=2 or game.aids():
		errors+=1
	await click("Menü")
	for on in [false,true]:
		await click("Ayarlar")
		await click("Oynama ipuçları   "+("Kapalı" if on else "Açık"))
		await click("Ana menü")
		game.level=0
		game.length=1
		game.local_duel=false
		game.match_start()
		game.preview(3,Vector2(500,500))
		if game.cfg.coach!=on or game.ui.tooltip.visible!=on:
			errors+=1
			printerr("İpucu ayarı ",on)
		game.review=6
		game.series.done=true
		game.mode="result"
		game.ui.result()
		var offered=game.ui.root.find_children("*","Button",true,false).any(func(b): return b.text.begins_with("Kaçan"))
		if offered!=on:
			errors+=1
			printerr("Maç sonu önerisi ",on)
		game.home()
	print("Fare testi • ",errors," hata")
	quit(int(errors>0))
