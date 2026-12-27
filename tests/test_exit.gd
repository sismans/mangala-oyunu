extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var game=preload("../src/Main.gd").new()
	game.persist=false
	root.add_child(game)
	game.sound.apply(true,true,.4)
	game.sound.play("pour")
	await create_timer(.5).timeout
	for b in game.ui.root.find_children("*","Button",true,false):
		if b.text=="Çıkış":
			print("Çıkış testi")
			b.pressed.emit()
			return
	quit(1)
