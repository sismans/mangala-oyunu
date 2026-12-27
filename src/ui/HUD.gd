extends CanvasLayer
const SERIF=preload("res://assets/GenBkBasB.ttf")
const SANS=preload("res://assets/Lato-Regular.ttf")
const GOLD=Color("f2cc86")
const IVORY=Color("fff0d6")
const MUTED=Color("b7cbc5")
const INK=Color("0b2122f7")
const SOFT=Color("163433ec")
var game
var terms=preload("Terms.gd").new()

func say(message):
	return terms.translate(message) if game.cfg.camp else message

func tell(message):
	feedback.text=say(message)

var root=Control.new()
var tooltip
var feedback
var status
var subtitle
var now

func _ready():
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var theme=Theme.new()
	theme.default_font=SANS
	theme.default_font_size=21
	root.theme=theme

func clear():
	shade_focus=null
	landing=null
	home_tag=null
	primary=null
	action_row=null
	chips.clear()
	lines.clear()
	pointer=null
	point_id=-1
	for c in root.get_children():
		root.remove_child(c)
		c.queue_free()
	tooltip=null
	feedback=null
	now=null

func box(color,border=Color.TRANSPARENT,pad=16):
	var s=StyleBoxFlat.new()
	s.bg_color=color
	s.border_color=border
	s.set_border_width_all(1)
	s.set_corner_radius_all(11)
	s.content_margin_left=pad
	s.content_margin_right=pad
	s.content_margin_top=pad*.65
	s.content_margin_bottom=pad*.65
	return s

func label(parent,words,size=22,color=IVORY,serif=false):
	var l=Label.new()
	l.text=words
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",color)
	if serif:
		l.add_theme_font_override("font",SERIF)
	l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	parent.add_child(l)
	return l

func para(parent,words,size=21):
	var l=label(parent,words,size,MUTED)
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	return l

func button(parent,words,fn,primary=false,small=false):
	var b=Button.new()
	parent.add_child(b)
	b.text=words
	b.add_theme_font_size_override("font_size",19 if small else 23)
	b.add_theme_color_override("font_color",INK if primary else IVORY)
	b.add_theme_color_override("font_hover_color",INK if primary else GOLD)
	b.add_theme_color_override("font_pressed_color",IVORY)
	b.add_theme_stylebox_override("normal",box(GOLD if primary else SOFT,Color("c3975155"),11 if small else 18))
	b.add_theme_stylebox_override("hover",box(Color("ffe4a9") if primary else Color("28514b"),GOLD,11 if small else 18))
	b.add_theme_stylebox_override("pressed",box(Color("40736a"),GOLD,11 if small else 18))
	b.custom_minimum_size.y=44 if small else 59
	b.pressed.connect(fn)
	b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	return b

func stack(parent,horizontal=false,gap=12):
	var n=HBoxContainer.new() if horizontal else VBoxContainer.new()
	n.add_theme_constant_override("separation",gap)
	parent.add_child(n)
	return n

func space(parent,h=0):
	var c=Control.new()
	c.mouse_filter=Control.MOUSE_FILTER_IGNORE
	c.custom_minimum_size.y=h
	c.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	parent.add_child(c)

func panel(preset,w=0,pad=18):
	var p=PanelContainer.new()
	root.add_child(p)
	p.add_theme_stylebox_override("panel",box(INK,Color("cca86566"),pad))
	p.custom_minimum_size.x=w
	p.set_anchors_and_offsets_preset(preset)
	p.grow_horizontal=Control.GROW_DIRECTION_BOTH
	p.grow_vertical=Control.GROW_DIRECTION_BEGIN if preset==Control.PRESET_CENTER_BOTTOM else (Control.GROW_DIRECTION_BOTH if preset==Control.PRESET_CENTER else Control.GROW_DIRECTION_END)
	return p

func shade():
	var fade=TextureRect.new()
	var g=GradientTexture2D.new()
	g.gradient=Gradient.new()
	g.gradient.offsets=PackedFloat32Array([0,.29,.64,1])
	g.gradient.colors=PackedColorArray([Color("061b1aff"),Color("0b201ff6"),Color("0c1d1d36"),Color("060e0e0a")])
	fade.texture=g
	fade.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	root.add_child(fade)
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func left(width=480):
	clear()
	shade()
	var align=CenterContainer.new()
	root.add_child(align)
	align.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	align.offset_left=79
	align.offset_right=79+width
	var p=stack(align,false,14)
	p.custom_minimum_size.x=width
	return p

func home():
	var p=left(482)
	label(p,"◆     T Ü R K    Z E K Â    O Y U N U",17,GOLD)
	label(p,"Mangala",94,IVORY,true)
	label(p,"Yeniçerileri sağdaki kalende topla." if game.cfg.camp else "Sağdaki hazinende en çok taşı topla.",24,MUTED,true)
	space(p,9)
	button(p,"Adım adım öğren",game.start_learning,true)
	button(p,"Bilgisayara karşı oyna",game.setup_match.bind(false))
	button(p,"İki kişi  ·  Aynı cihazda oyna",game.setup_match.bind(true))
	space(p,4)
	label(p,"Tahta görünümü",19,GOLD)
	var row=stack(p,true,10)
	for i in 2:
		var b=button(row,["Klasik","Osmanlı  ·  Yeniçeriler"][i],func(): game.option("camp",i==1); home(),game.cfg.camp==(i==1),true)
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	if game.cfg.camp:
		label(p,"Yeniçeri = taş    •    Yurt = kuyu    •    Kale = hazine",18,MUTED)
	row=stack(p,true,10)
	button(row,"Ayarlar",settings,false,true)
	button(row,"Kurallar",func(): guide(0),false,true)
	button(row,"Dersler",game.academy,false,true)
	button(row,"Çıkış",game.close,false,true)
	now=label(p,"",17,MUTED)

func setup():
	var p=left(555)
	label(p,"M A Ç   A Y A R L A R I",17,GOLD)
	var row
	if game.local_duel:
		label(p,"İki kişilik maç",54,IVORY,true)
		label(p,say("1. oyuncu    •    Alt sıra    →    Sağ hazine"),26,Color("8de4cf"))
		label(p,say("2. oyuncu    •    Üst sıra    ←    Sol hazine"),26,Color("ffad96"))
		para(p,say("Aynı ekranda sırayla oynayın. Son taş kendi hazinene düşerse sıra sende kalır."))
	else:
		label(p,"Rakibini seç",57,IVORY,true)
		row=stack(p,true)
		for i in 3:
			button(row,["Çırak","Kalfa","Usta"][i],func(): game.level=i; setup(),game.level==i)
		para(p,["İlk maçın için iyi bir rakip. İpuçları açıksa bir kuyuya gelince hamlenin sonucu görünür.","Taş kazanmayı ve yeniden oynamayı önceler.","İlerideki hamleleri hesaplar. Yardımlar kapalıdır."][game.level])
	space(p,8)
	label(p,"Maç uzunluğu",28,GOLD,true)
	row=stack(p,true)
	for n in [1,3,5]:
		button(row,("%d set" % n),func(): game.length=n; setup(),game.length==n)
	para(p,say({1:"Alt sıra başlar. En çok taşı toplayan kazanır.",3:"Kura ve dönüşümlü başlangıç. İki galibiyet turu bitirir. Yardımlar kapalı.",5:"İlk set kura, sonraki başlangıçları siz seçersiniz. Yardımlar kapalı."}[game.length]))
	space(p,12)
	button(p,"Maça başla",game.match_start,true)
	button(p,"Geri",home,false,true)

func settings():
	var p=left(630)
	label(p,"Ayarlar ve temalar",46,IVORY,true)
	label(p,"Tahta ve taşlar",19,GOLD)
	var row=stack(p,true)
	for i in 3:
		button(row,["Doğal akik","Renkli cam","Bronz sikke"][i],func(): game.option("camp",false); game.option("theme",i); settings(),not game.cfg.camp and game.cfg.theme==i,true)
	button(row,"Osmanlı",func(): game.option("camp",true); settings(),game.cfg.camp,true)
	label(p,"Görüntü   /   "+("Compatibility" if game.mat.compat else "Forward+"),19,GOLD)
	row=stack(p,true)
	button(row,"Dengeli",func(): game.option("high",false); settings(),not game.mat.high,true)
	if not game.mat.compat:
		button(row,"Yüksek  •  GI ve sis",func(): game.option("high",true); settings(),game.mat.high,true)
	button(row,"Pencere / Tam ekran",game.fullscreen,false,true)
	for group in [["coach","cinema"],["effects","air"]]:
		row=stack(p,true)
		for k in group:
			var name_tr={"coach":"Oynama ipuçları","cinema":"Sinema kamerası","effects":"Taş sesleri","air":"Ortam sesi"}[k]
			button(row,name_tr+("   Açık" if game.cfg[k] else "   Kapalı"),func(): game.option(k,not game.cfg[k]); settings(),game.cfg[k],true)
	para(p,"İpuçları açıkken bilgisayara karşı tek setlik maçta hamlenin sonucu gösterilir. Usta seviyesinde her zaman kapalıdır.",18)
	label(p,"Müzik",19,GOLD)
	row=stack(p,true)
	var slider=HSlider.new()
	slider.custom_minimum_size.x=239
	slider.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	slider.value=game.cfg.music*100
	slider.value_changed.connect(func(v): game.option("music",v*.01))
	row.add_child(slider)
	button(row,"Sonraki ezgi",game.sound.next,false,true)
	button(row,"Sessiz",func(): game.option("music",0.); settings(),false,true)
	now=label(p,"",18,MUTED)
	para(p,"F11 ile ekranı değiştir. Oyun sırasında sağ tuşla döndür, tekerlekle yakınlaş.",18)
	button(p,"Ana menü",home,true,true)

func guide(n):
	var p=left(518)
	var pages=[
		["Tahta ve amaç","Altı kuyu senin, altısı rakibinin. Her birinde dört taş var. Sağındaki büyük hazinede rakibinden çok taş topla."],
		["Dağıtım","Dolu bir kuyunu seç. Bir taşı aldığın yerde bırak, sağa doğru birer dağıt. Hazinenden sonra üst sırayı sola doğru izle. Rakip hazinesini atla."],
		["Tek taş ve ek hamle","Tek taşını bir ileri taşı. Son taş hazinene düşer ve set devam ederse yine sen oynarsın."],
		["Çift yapma","Son taş rakip kuyusundaki sayıyı çift yaparsa o kuyunun tamamını al."],
		["Boş kuyu","Son taşın kendi boş kuyuna düşerse karşıya bak. Taş varsa kendi son taşınla birlikte al. Yoksa son taşın orada kalır."],
		["Set sonu","Hangi taraf önce boşalırsa kalanları o alır. 24–24 beraberliktir. Beşli seride kazanmak 1, beraberlik 0,5, kaybetmek 0 puan getirir."],
		["Üç setlik tur","Başlangıç sırası A–B–A. İki galibiyetle veya üç set sonunda daha fazla galibiyetle tur kazanılır. Tur puanı 1, eşitlikte 0,5. Uzatma yok."]]
	label(p,"K U R A L L A R     /     %d  –  7" % (n+1),18,GOLD)
	label(p,say(pages[n][0]),45,IVORY,true)
	para(p,say(pages[n][1]),25)
	var row=stack(p,true)
	if n>0:
		button(row,"Önceki",func(): guide(n-1))
	if n<6:
		button(row,"Sonraki",func(): guide(n+1),true)
	button(row,"Ana menü",home)

func syllabus():
	var p=left(510)
	label(p,"Mangala Akademisi",48,IVORY,true)
	if game.cfg.quick>0 and game.cfg.quick<5:
		button(p,"Kolay eğitime devam et",game.quick_lesson.bind(game.cfg.quick),true,true)
	var index=game.cfg.progress
	if index>0:
		button(p,"Kaldığın yerden devam et" if index<game.tutor.Data.STEPS.size() else "Mezuniyet testini tekrarla",game.lesson.bind(index if index<game.tutor.Data.STEPS.size() else game.tutor.Data.EXAM),true)
	for n in [0,2,3,5,7,9,12,game.tutor.Data.EXAM]:
		var s=game.tutor.Data.STEPS[n]
		var words=("%d    ·    " % (s[0]+1))+s[1] if s[0]!=7 else "Mezuniyet testi    ·    3 bulmaca"
		button(p,say(words),game.lesson.bind(n),index==0 and n==0,true)
	button(p,"Ana menü",game.home,false,true)

var shade_focus
var action_row
var primary
var landing
var home_tag

func easy_ui():
	var l=game.tutor
	var course=l.easy
	var n=course.step
	var top=panel(Control.PRESET_CENTER_TOP,1150,16)
	top.offset_top=22
	var bar=stack(top,true,22)
	button(bar,"Menü",game.home,false,true)
	space(bar)
	status=label(bar,say(course.TITLES[n]),34,IVORY,true)
	space(bar)
	subtitle=label(bar,"%d / %d" % [n+1,course.LESSONS.size()],23,GOLD)
	var bottom=panel(Control.PRESET_CENTER_BOTTOM,1150,19)
	bottom.offset_bottom=-28
	var col=stack(bottom,false,11)
	feedback=label(col,"",26)
	feedback.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	feedback.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	feedback.custom_minimum_size.x=1090
	action_row=stack(col,true,16)
	action_row.alignment=BoxContainer.ALIGNMENT_CENTER
	if l.solved:
		tell(course.AFTER[n])
		button(action_row,"Tekrar dene",game.undo,false,true)
		primary=button(action_row,"İlk maçımı oyna" if course.last() else "Devam et  →",game.quick_action,true)
		primary.custom_minimum_size.x=290
		status.text="Maça hazırsın!" if course.last() else "Güzel hamle!"
	elif course.showing:
		tell("Önce izle. Alt sıradaki 4 taşı sağa doğru dağıtıyorum." if n==0 else "Önce izle. Sonra aynı hamleyi sen yapacaksın.")
		status.text="Örnek hamle"
	else:
		tell(course.BEFORE[n])
		button(action_row,"Göster",game.watch,false,true)
		primary=button(action_row,"Oyna",game.quick_action,true)
		primary.custom_minimum_size.x=290
		primary.tooltip_text="Boşluk veya Enter tuşuna da basabilirsin."
	if not l.solved:
		point_id=l.target()
		shade_focus=ColorRect.new()
		shade_focus.mouse_filter=Control.MOUSE_FILTER_IGNORE
		shade_focus.material=ShaderMaterial.new()
		shade_focus.material.shader=preload("../visuals/shaders/spotlight.gdshader")
		root.add_child(shade_focus)
		root.move_child(shade_focus,0)
		shade_focus.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		if not course.showing:
			pointer=tag("Buraya tıkla  ▼",GOLD,true)
			pointer.add_theme_font_size_override("font_size",25)
			pointer.reset_size()
	landing=tag("",GOLD,true)
	landing.hide()
	var home_word="Kalen" if game.cfg.camp else "Hazinen"
	home_tag=tag(home_word+"   "+str(game.board.pits[6]),sides[0],l.solved)
	if l.solved:
		home_tag.text=home_word+"   %d → %d" % [l.start.pits[6],game.board.pits[6]]
		home_tag.reset_size()
	if n in [2,3] and not l.solved:
		var opposite=7 if n==2 else 9
		chips[opposite]=tag(say("3 taş"),sides[1])

func moving():
	if is_instance_valid(shade_focus):
		shade_focus.hide()
	if is_instance_valid(pointer):
		pointer.hide()
	action_row.hide()
	status.text="Hamleni izle"
	for chip in chips.values():
		chip.hide()

func drop_caption(i,n,total):
	if is_instance_valid(shade_focus):
		shade_focus.hide()
	status.text="Örnek hamle" if game.tutor.easy.showing else "Hamleni izle"
	landing.text=str(n)
	landing.reset_size()
	landing.show()
	point_id=i
	if total==1:
		tell("Tek taş doğrudan bir sağa gider.")
	elif n==1:
		tell("İlk taş aldığın yerde kalır.")
	elif n==total:
		tell("Son taş hazinene düştü!" if i==6 else "Son taşın düştüğü yere bak.")
	else:
		tell("Sıradaki taşı bir sağa bırakıyoruz.")

func demonstrate_end():
	landing.hide()
	status.text="Şimdi aynı hamleyi sen dene"
	tell(game.tutor.easy.AFTER[game.tutor.easy.step])
	home_tag.text=("Kalen" if game.cfg.camp else "Hazinen")+"   "+str(game.board.pits[6])
	home_tag.reset_size()

func arrange_easy():
	var camera=game.cam
	put(home_tag,camera.unproject_position(Vector3(5.6,0,2.27)))
	for i in chips:
		put(chips[i],camera.unproject_position(game.table.center(i)+Vector3(0,0,-1.72)))
	if point_id<0:
		return
	var pos=game.table.center(point_id)
	var projection=camera.unproject_position(pos+Vector3.UP*(.28 if game.cfg.camp else 0.))
	var unit=projection.distance_to(camera.unproject_position(pos+Vector3.RIGHT))
	if is_instance_valid(shade_focus) and shade_focus.visible:
		shade_focus.material.set_shader_parameter("center",projection/root.size)
		shade_focus.material.set_shader_parameter("radius",Vector2(unit,unit)*.85/root.size)
	if is_instance_valid(pointer) and pointer.visible:
		put(pointer,projection-Vector2(0,.77*unit+sin(Time.get_ticks_msec()*.004)*5))
	if landing.visible:
		put(landing,projection-Vector2(0,unit*.59))

func play_ui():
	clear()
	if game.mode=="study" and game.tutor.easy.active():
		easy_ui()
		return
	var study=game.mode=="study"
	var bar=panel(Control.PRESET_CENTER_TOP,1170,12)
	bar.offset_top=14
	var header=stack(bar,false,1)
	var row=stack(header,true,12)
	button(row,"Menü",game.home,false,true)
	status=label(row,"",26,GOLD,true)
	space(row)
	subtitle=label(row,"",20,MUTED)
	space(row)
	if study:
		button(row,"Dersler",game.academy,false,true)
	else:
		if not game.local_duel:
			button(row,["Üstten bak","Serbest açı","Oyuncu açısı"][game.cam.mode],game.camera_next,false,true)
			if game.aids():
				button(row,"İpuçları "+("açık" if game.cfg.coach else "kapalı"),game.toggle_coach,false,true)
	var bottom=panel(Control.PRESET_CENTER_BOTTOM,1170,13)
	bottom.offset_bottom=-15
	var column=stack(bottom,false,8)
	feedback=label(column,"",24,IVORY)
	feedback.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	feedback.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	feedback.custom_minimum_size.x=1110
	if study:
		var l=game.tutor
		var step=l.step()
		status.text=say(step[1])
		subtitle.text="Adım %d / %d" % [l.index+1,l.Data.STEPS.size()] if l.index>=0 else "Maç tekrarı"
		if l.solved and l.index not in [0,1]:
			subtitle.text=("Kalen" if game.cfg.camp else "Hazinen")+"   %d → %d" % [l.start.pits[6],game.board.pits[6]]
		if l.index in [3,5,6,7,8,9,10,11,12,13] and not l.solved:
			subtitle.text="Yeni örnek     •     "+subtitle.text
		var task=label(header,"",32,IVORY,true)
		task.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		task.text=say(l.prompt()) if not l.solved else ("Başardın!" if not l.final_step() else "Üç bulmacayı da çözdün!")
		tell(step[5] if l.solved else l.why())
		row=stack(column,true,12)
		row.alignment=BoxContainer.ALIGNMENT_CENTER
		if l.index>0:
			button(row,"Önceki adım",game.lesson.bind(l.index-1),false,true)
		if not l.solved and not l.test():
			button(row,"İpucu",game.hint,false,true)
		if l.solved:
			button(row,"Yeniden dene",game.undo,false,true)
		if l.index not in [0,1] and (l.solved or not l.test()):
			button(row,"Yavaş göster",game.replay,false,true)
		if l.solved:
			button(row,"Yeni maç" if l.index==-1 else ("İlk maç" if l.final_step() else "Devam et  →"),game.advance,true,true)
	else:
		score()
	badges()
	tooltip=label(root,"",21,GOLD)
	tooltip.add_theme_stylebox_override("normal",box(INK,Color("c79851"),10))
	tooltip.hide()

func score():
	var s=game.series
	var b=game.board
	status.text="%s   %d     ·     %d   %s" % [game.player(0),b.pits[6],b.pits[13],game.player(1)]
	subtitle.text=("İki kişi" if game.local_duel else ["Çırak","Kalfa","Usta"][game.level])+"     /     Set %d – %d" % [s.played+1,s.length]
	if s.length>1:
		var values=s.wins if s.length==3 else s.points
		subtitle.text+="     /     %s – %s" % [number(values[0]),number(values[1])]
	if game.local_duel:
		tell("1. oyuncu   •   Alt sıradan bir kuyu seç. Sağa doğru oyna.   →" if b.turn==0 else "←   2. oyuncu   •   Üst sıradan bir kuyu seç. Sola doğru oyna.")
		feedback.add_theme_color_override("font_color",sides[b.turn])
	else:
		tell("Bilgisayar düşünüyor…" if b.turn==1 else "Sıra sende. Alt sıradan bir kuyu seç.")

const sides=[Color("80efcf"),Color("ffaf92")]
var chips={}
var lines=[]
var pointer
var point_id=-1

func tag(words,tint,selected=false):
	var chip=label(root,words,20,INK if selected else tint)
	chip.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	chip.mouse_filter=Control.MOUSE_FILTER_IGNORE
	chip.add_theme_stylebox_override("normal",box(tint if selected else INK,tint,7))
	chip.custom_minimum_size.x=42
	chip.reset_size()
	return chip

func badges():
	var study=game.mode=="study"
	var l=game.tutor
	var guided=study and not l.solved and not l.test()
	var active=0 if study else game.board.turn
	for i in 14:
		var big=i%7==6
		var side=0 if i<=6 else 1
		if not study and not game.aids() and not big:
			continue
		var selected=guided and ((i==l.target()) or (l.index==1 and i<6))
		var count=game.stones.bins[i].size()
		var words=str(count)
		if big:
			var who="Senin" if side==0 else "Rakibin"
			if game.local_duel:
				who=game.player(side)
			var obj="kale" if game.cfg.camp else "hazine"
			if game.local_duel:
				words="%s  •  %d" % [who,count]
			else:
				words=who+" "+obj+("n" if side==0 else "si")+"  "+str(count)
		if study and l.solved and l.index not in [0,1] and count!=l.start.pits[i]:
			selected=true
			if not big:
				words="%d → %d" % [l.start.pits[i],count]
		chips[i]=tag(words,GOLD if selected else sides[side],selected)
	for side in 2:
		var title=say(["Kuyuların  →","←  Rakibin kuyuları"][side])
		if game.local_duel:
			title=["1. oyuncu  →","←  2. oyuncu"][side]
		var item=tag(title,sides[side],side==active and not study)
		lines.append(item)
	if guided and l.index!=1:
		point_id=l.target()
		pointer=tag("Buraya tıkla  ▼",GOLD,true)
	if study and game.cfg.camp and l.index<2:
		subtitle.text="Yeniçeri = taş     •     Yurt = kuyu     •     Kale = hazine"

func pit_at(pos):
	if is_instance_valid(home_tag) and point_id>=0 and not game.busy:
		var center=game.cam.unproject_position(game.table.center(point_id)+Vector3.UP*(.28 if game.cfg.camp else 0.))
		if center.distance_to(pos)<root.size.x*.061:
			return point_id
	if is_instance_valid(pointer) and pointer.visible and pointer.get_global_rect().has_point(pos):
		return point_id
	for i in chips:
		if chips[i].visible and chips[i].get_global_rect().has_point(pos):
			return i
	return -1

func put(chip,pos):
	chip.position=(pos-chip.size*.5).clamp(Vector2(6,4),root.size-chip.size-Vector2(6,4))

func arrange():
	if is_instance_valid(home_tag):
		arrange_easy()
		return
	if chips.is_empty():
		return
	var camera=game.cam
	var show_tags=camera.mode!=2 and camera.zoom>.94
	for i in chips:
		var chip=chips[i]
		var big=i%7==6
		var pos=game.table.center(i)
		var side=0 if i<=6 else 1
		chip.visible=show_tags
		if not show_tags:
			continue
		var z=2.22 if side==0 else -2.25
		if big:
			z=2.22
		if game.cfg.camp and z<0:
			z=-2.65
		var screen=camera.unproject_position(Vector3(pos.x,0,z))
		put(chip,screen)
	for side in 2:
		var line=lines[side]
		line.visible=show_tags
		var pos=camera.unproject_position(Vector3(0,0,2.22 if side==0 else (-2.65 if game.cfg.camp else -2.25)))
		put(line,pos+Vector2(0,42 if side==0 else -42))
	if is_instance_valid(pointer):
		pointer.visible=not game.busy
		var center=game.table.center(point_id)
		var screen=camera.unproject_position(center+Vector3.UP*(.53 if game.cfg.camp else .08))
		put(pointer,screen-Vector2(0,45+4*sin(Time.get_ticks_msec()*.004)))

func number(x):
	return str(float(x)).replace(".",",").trim_suffix(",0")

func result():
	clear()
	var b=game.board
	var s=game.series
	var p=stack(panel(Control.PRESET_CENTER,550,30),false,14)
	label(p,"S E T    %d   /   %d" % [s.played,s.length],17,GOLD)
	var names=["1. oyuncu kazandı","2. oyuncu kazandı","Berabere"] if game.local_duel else ["Seti kazandın","Set rakibinin","Berabere"]
	label(p,names[b.winner()]+"   %d – %d" % [b.pits[6],b.pits[13]],41,IVORY,true)
	if s.length>1:
		var v=s.wins if s.length==3 and not s.done else s.points
		label(p,("Galibiyetler" if s.length==3 and not s.done else "Puanlar")+"    %s – %s" % [number(v[0]),number(v[1])],23,MUTED)
	if s.done:
		if s.length>1:
			var summary="Maç berabere"
			if s.points[0]!=s.points[1]:
				var winner=int(s.points[1]>s.points[0])
				summary="Maçı "+game.player(winner)+" kazandı" if game.local_duel else ["Maçı kazandın!","Maçı bilgisayar kazandı"][winner]
			label(p,summary,27,GOLD)
		if game.review>=0 and game.cfg.coach and not game.local_duel:
			button(p,"Kaçan fırsatı çalış   ·   "+game.tutor.Data.STEPS[game.review][1],game.revisit)
		button(p,"Yeni maç",game.match_start,true)
	elif s.length==5:
		para(p,"Sonraki sete kim başlasın?")
		var row=stack(p,true)
		button(row,game.player(0),game.new_set.bind(0),true)
		button(row,game.player(1),game.new_set.bind(1))
	else:
		button(p,"Sonraki set",game.new_set.bind(s.starter()),true)
	button(p,"Ana menü",game.home)

func _process(_delta):
	arrange()
	if is_instance_valid(now):
		now.text="♫   "+game.sound.NAMES[game.sound.index] if game.cfg.music>0 else "Müzik kapalı"
