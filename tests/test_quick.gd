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
	g.quick_lesson(0)
	await shot("kolay")
	g.option("camp",true)
	g.quick_lesson(0)
	await shot("yurt")
	Engine.time_scale=5
	g.quick_action()
	while g.busy:
		await process_frame
	await shot("kolay_sonuc")
	g.quick_lesson(2)
	await shot("kolay_cift")
	g.quick_lesson(4)
	await shot("kolay_son")
	g.close()
