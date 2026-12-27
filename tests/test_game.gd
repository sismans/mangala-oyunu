extends SceneTree
const AI=preload("../src/core/MangalaAI.gd")
const State=preload("../src/core/BoardState.gd")
const Rules=preload("../src/core/RuleEngine.gd")
var g
var fails=0

func _initialize():
	run.call_deferred()

func check(condition,msg):
	if not condition:
		printerr(msg)
		fails+=1

func run():
	var board=State.new()
	for level in 3:
		var ai=AI.new()
		var selected=ai.choose(board,level,120)
		check(selected in board.moves(),"geçersiz seçim")
		if level==2:
			check(ai.depth_reached>=2,"eksik derinlik")
	board.pits=PackedInt32Array([1,0,0,0,0,1,23, 0,0,0,0,0,2,21])
	var ai=AI.new()
	check(ai.choose(board,2)==5,"ek tur araması")
	g=preload("../src/Main.gd").new()
	g.persist=false
	root.add_child(g)
	var prev=g.cfg.progress
	g.stones.speed=.04
	Engine.time_scale=24
	g.start_learning()
	while g.busy:
		await process_frame
	for n in 5:
		check(g.tutor.easy.step==n and not g.tutor.solved,"kolay ders")
		var snapshot=g.board.pits.duplicate()
		g.study_click(13)
		check(not g.busy and g.board.pits==snapshot,"yanlış dokunuş")
		if n==1:
			g.watch()
			while g.busy:
				await process_frame
			check(g.board.pits==snapshot,"gösterim sıfırlanır")
		g.quick_action()
		while g.busy:
			await process_frame
		check(g.tutor.solved,"tek tıkla çözüm")
		g.quick_action()
	check(g.mode=="match" and not g.tutor.easy.active(),"kolay eğitim sonu")
	g.home()
	g.ui.settings()
	g.ui.setup()
	g.academy()
	g.lesson(0)
	for i in g.tutor.Data.STEPS.size():
		print("Adım ",i)
		check(g.tutor.index==i,"geçiş")
		check(Array(g.board.pits).reduce(func(a,b):return a+b)==48,"taşlar")
		var target=g.tutor.step()[4]
		check(g.tutor.correct(target),"yanlış hedef")
		g.hint()
		g.preview(target,Vector2(200,300))
		g.study_click(target)
		while g.busy:
			await process_frame
		check(g.tutor.solved,"çözüm")
		match i:
			2: check(g.board.pits[0]==1,"ilk dağıtım")
			3: check(g.board.turn==0,"tekrar")
			4: check(g.board.turn==0 and g.board.pits[7]==1,"rakip oynadı")
			5: check(g.board.pits[7]==3,"tek")
			6: check(g.board.pits[7]==0,"çift")
			7: check(g.board.pits[6]==8,"karşı")
			8: check(g.board.pits[3]==1,"boş")
			9: check(g.board.pits[6]==11,"tek taş")
			10: check(g.board.turn==0,"tek taşla tekrar")
			11: check(g.board.pits[5]==2 and g.board.pits[13]==0,"tam tur")
			12: check(g.board.pits[6]==26,"bitiş")
			13: check(g.board.pits[13]==23,"rakip süpürür")
		if i==7:
			g.replay()
			while g.busy:
				await process_frame
			g.undo()
			check(g.board.pits[6]==4,"geri al")
			g.study_click(target)
			while g.busy:
				await process_frame
		g.advance()
	check(g.mode=="match","ilk maç")
	g.option("progress",prev)
	seed(177)
	for i in 300:
		if g.mode=="result":
			break
		if g.board.turn==0 and not g.busy:
			g.move(g.board.moves().pick_random())
		while g.busy or g.thread.is_started():
			await process_frame
	check(g.mode=="result","maç sonu")
	if g.review>=0:
		g.revisit()
		check(Array(g.board.pits)==g.saved_case[3],"aynı maç konumu")
		g.study_click(g.saved_case[4])
		while g.busy:
			await process_frame
		check(g.tutor.solved,"maç tekrarı")
	g.home()
	g.option("camp",true)
	g.setup_match(true)
	g.length=1
	g.match_start()
	check(g.stones.camp.visible and g.stones.stones[0].mesh==g.stones.camp.figure,"ordu")
	for i in [3,1,10,7]:
		var expected=Rules.play(g.board,i)
		check(expected!=null,"yasal yerel hamle")
		g.move(i)
		while g.busy:
			await process_frame
		check(g.board.turn==expected.board.turn and not g.thread.is_started(),"yerel sıra")
	for i in 250:
		if g.mode=="result":
			break
		g.move(g.board.moves().pick_random())
		while g.busy:
			await process_frame
		check(not g.thread.is_started(),"yapay zekâ kapalı")
	check(g.mode=="result" and g.board.pits[6]+g.board.pits[13]==48,"yerel oyun sonu")
	g.home()
	g.option("camp",false)
	check(not g.stones.camp.visible,"klasik")
	g.sound.music.stop()
	Engine.time_scale=1
	for player in g.sound.voices:
		player.stop()
	await create_timer(.6).timeout
	print("Dersler ve maç tamamlandı. Hata sayısı ",fails)
	quit(int(fails>0))
