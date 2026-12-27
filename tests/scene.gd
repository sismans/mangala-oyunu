extends SceneTree
var g
func _initialize():
	run.call_deferred()

func shot(name):
	for j in 4:
		await process_frame
	if DisplayServer.get_name()!="headless":
		root.get_texture().get_image().save_png("user://test_"+name+".png")

func run():
	g=preload("../src/Main.gd").new()
	g.persist=false
	root.add_child(g)
	g.cam.cinema=false
	Engine.time_scale=1
	g.option("camp",true)
	g.home()
	await shot("ordu")
	g.setup_match(true)
	g.match_start()
	await shot("iki")
	g.home()
	g.lesson(0)
	await shot("kale")
	g.quick_lesson(0)
	while g.busy:
		await process_frame
	await shot("yurt")
	g.lesson(12)
	await shot("savunma")
	g.home()
	g.option("camp",false)
	g.home()
	await shot("menu")
	g.quick_lesson(0)
	while g.busy:
		await process_frame
	await shot("el")
	g.quick_action()
	while g.busy:
		await process_frame
	await shot("kolay_sonuc")
	g.lesson(6)
	Engine.time_scale=4
	g.preview(5,Vector2(1070,537))
	await shot("ders")
	g.study_click(5)
	while g.busy:
		await process_frame
	await shot("sonuc")
	g.match_start()
	await shot("mac")
	g.home()
	g.ui.settings()
	await shot("ayar")
	g.stones.select(1)
	g.mat.profile(true)
	g.lesson(7)
	await shot("cam")
	g.stones.select(2)
	g.mat.profile(false)
	g.lesson(3)
	await shot("sikke")
	g.sound.music.stop()
	await create_timer(.3).timeout
	quit()
