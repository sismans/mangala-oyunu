extends Node3D

const Board = preload("BoardBuilder3D.gd")
var bins := []
var stones := []
var meshes := []
var theme
var fx
var cam
var sound
var hovered := -1
var speed := 1.0

func geometry(kind, coin):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows=[]
	var profile=[]
	if coin:
		profile=[[0,.047],[.18,.052],[.27,.07],[.33,.047],[.57,.046],[.63,.056],[.69,.045],[.82,.044],[.86,.063],[.96,.063],[1,.046],[1,-.05],[.93,-.06],[0,-.06]]
	else:
		for i in 21:
			profile.append([sin(PI*i/20),cos(PI*i/20)*(.115+kind*.004)])
	for k in profile.size():
		var row=[]
		for j in 40:
			var a=TAU*j/40
			var r=profile[k][0]*.181
			var y=profile[k][1]
			if coin:
				if k==4 or k==3:
					y+=pow(cos(a*(4+kind)),6)*.024
				if k==10 or k==11:
					r+=.003*cos(20*a)
			else:
				r*=1+.065*sin(a*3+kind)+.036*cos(5*a-kind*.3+k*.29)
				y+=r*.047*sin(4*a+kind)
			row.append(Vector3(cos(a)*r,y,sin(a)*r*(1. if coin else .84+kind*.018)))
		rows.append(row)
	for i in range(rows.size()-1):
		for j in 40:
			var k=(j+1)%40
			for p in [rows[i][j],rows[i+1][j],rows[i+1][k],rows[i][j],rows[i+1][k],rows[i][k]]:
				st.add_vertex(p)
	st.index()
	st.generate_normals()
	return st.commit()

func setup(t,v,c,s):
	theme=t
	create_shadows()
	fx=v
	cam=c
	sound=s
	for i in 14:
		bins.append([])
	for i in 12:
		meshes.append(geometry(i%6,i>=6))
	for i in 48:
		var stone=MeshInstance3D.new()
		stone.rotation.y=i*2.399
		stone.rotation.x=.092*sin(i*6.1)
		add_child(stone)
		stones.append(stone)

var coin := false
var camp
signal dropping(pit, number, total)
var contact=MultiMesh.new()

func create_shadows():
	var plane=PlaneMesh.new()
	plane.size=Vector2(.55,.55)
	var m=ShaderMaterial.new()
	m.shader=preload("shaders/shadow.gdshader")
	plane.material=m
	contact.transform_format=MultiMesh.TRANSFORM_3D
	contact.mesh=plane
	contact.instance_count=48
	var inst=MultiMeshInstance3D.new()
	inst.multimesh=contact
	inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(inst)

func contact_shadows():
	for i in stones.size():
		var node=stones[i]
		var pos=node.position
		var army=camp and camp.visible
		var big=abs(pos.x)>4.9
		var floor_y=(.031 if big else .045) if army else (-.463 if big else -.354)
		var reach=clampf(1.-(pos.y-floor_y-.11)*1.42,0.,1.)
		if army:
			reach*=node.scale.x
		pos.y=floor_y
		if abs(pos.z)>1.63:
			reach=0.
		contact.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*maxf(.001,reach)),pos))


func select(index,use_camp=false):
	if use_camp and not camp:
		camp=preload("OttomanSet.gd").new()
		add_child(camp)
		camp.build(theme.noise)
	if camp:
		camp.visible=use_camp
	theme.select(index)
	coin=index==2
	for i in 48:
		stones[i].rotation=Vector3(.092*sin(i*6.1),i*2.399,0)
		stones[i].scale=Vector3.ONE
		if use_camp:
			stones[i].material_override=null
			stones[i].mesh=camp.figure
			stones[i].rotation=Vector3(0,.15*sin(i*2.3),0)
			continue
		stones[i].mesh=meshes[i%6+(6 if coin else 0)]
		stones[i].material_override=theme.stones[(i*5+int(i/6))%6]

func slot(i,n):
	if camp and camp.visible:
		var base=Board.center(i)+Vector3.UP*.04
		if i%7==6:
			return base+Vector3((n%5-2)*.216,0,(int(n/5)-4.5)*.265)
		var places=[Vector2(-.32,.31),Vector2(.32,.31),Vector2(-.323,-.06),Vector2(.323,-.06),Vector2(0,.454),Vector2(0,.112),Vector2(0,-.223)]
		var v=places[n%7]
		return base+Vector3(v.x,.58*int(n/7),v.y)
	var big = i%7==6
	var layer = int(n/(15 if big else 7))
	var k = n%(15 if big else 7)
	var p=Board.center(i)
	p.y=(-.49 if big else -.386)+(.065 if coin else .121)+layer*(.138 if coin else .266)
	if big:
		p.x+=(k%3-1)*.395
		p.z+=(int(k/3)-2)*.443
		if abs(p.z)>.8 and abs(p.x)>.3:
			p.y+=.072
	elif k<6:
		var a=TAU*[0,3,1,4,2,5][k]/6+i*.752+layer*.45
		p+=Vector3(cos(a)*.407,.021,sin(a)*.407)
	p.x+=sin(n*13+i*2.87)*.008
	p.z+=cos(n*7+i)*.009
	return p

func military_scale(i):
	return Vector3.ONE*(.618 if i%7==6 else .91)

func reset(board):
	hovered=-1
	var idx=0
	for i in 14:
		bins[i].clear()
		for k in board.pits[i]:
			var stone=stones[idx]
			if camp and camp.visible:
				stone.scale=military_scale(i)
				stone.rotation.y=.16*sin(idx*2.3)
			stone.position=slot(i,k)
			bins[i].append(stone)
			idx+=1
	assert(idx==48)

func hover(i):
	if hovered>=0:
		for k in bins[hovered].size():
			bins[hovered][k].position=slot(hovered,k)
	hovered=i

func _process(_delta):
	contact_shadows()
	if hovered>=0:
		for k in bins[hovered].size():
			bins[hovered][k].position=slot(hovered,k)+Vector3.UP*(.034+.024*sin(Time.get_ticks_msec()*.007+k))

func fly(t,node,end,duration,delay,height,meet=null):
	var start=node.position
	var rot=node.rotation.y
	var size=node.scale
	var army=camp and camp.visible
	var destination=military_scale(6 if abs(end.x)>4.9 else 0)
	var animate=func(f):
		var p=start.lerp(end,f)
		if meet!=null:
			p=p.lerp(meet,sin(PI*f)*.82)
			p.z+=sin(TAU*f)*.35
		p.y+=4.*height*f*(1.-f)
		node.position=p
		if army:
			node.scale=size.lerp(destination,f)
			node.rotation.y=rot+.45*sin(f*PI)
		else:
			node.rotation.y=rot+f*1.47
	t.tween_method(animate,0.,1.,duration).set_delay(delay)
	t.tween_method(func(f): node.position=end+Vector3.UP*.06*sin(PI*f),0.,1.,.101).set_delay(delay+duration)
	t.tween_callback(impact).set_delay(delay+duration)

func impact():
	sound.play("tap")
	cam.shake=.009

func collect(indices,home,bridge,sweep):
	var t=create_tween().set_parallel()
	var j=0
	for i in indices:
		for node in bins[i]:
			var delay = j*.033 if sweep else j*.009
			var end=slot(home,bins[home].size())
			bins[home].append(node)
			fx.trail(node,fx.GOLD if sweep else fx.EMERALD)
			fly(t,node,end,.62,delay,1.52+j%4*.12,Vector3(Board.center(i).x,1,0) if bridge else null)
			j+=1
		bins[i].clear()
	await t.finished
	sound.play("pour")

func perform(r,slow=false,teach=false):
	hover(-1)
	var home=r.player*7+6
	var hand=bins[r.source].duplicate()
	bins[r.source].clear()
	var pace=(.84 if teach else (.48 if slow else .167))*speed
	sound.play("hand")
	var lift=create_tween().set_parallel()
	for j in hand.size():
		var node=hand[j]
		var target=node.position+Vector3.UP*1.23
		lift.tween_property(node,"position",target,.22*speed).set_trans(Tween.TRANS_SINE)
	await lift.finished
	var t=create_tween().set_parallel()
	for j in r.path.size():
		var i=r.path[j]
		var node=hand[j]
		var end=slot(i,bins[i].size())
		bins[i].append(node)
		if teach:
			t.tween_callback(dropping.emit.bind(i,j+1,r.path.size())).set_delay(pace*j)
		fly(t,node,end,(.49 if slow else .34)*speed,pace*j,.61)
	await t.finished
	if r.gain:
		var bridge=r.captured.size()==2
		cam.accent(Board.center(r.last))
		fx.spark(r.last,fx.EMERALD)
		var line
		if bridge:
			line=fx.arc(r.last,12-r.last,fx,fx.GOLD,.085)
			await get_tree().create_timer(.18).timeout
		await collect(r.captured,home,bridge,false)
		if bridge:
			line.queue_free()
			cam.shake=.034
			await get_tree().create_timer(.09).timeout
		fx.announce(home,("+%d yeniçeri" if fx.camp else "+%d taş") % r.gain)
	elif r.again:
		cam.accent(Board.center(home))
		fx.spark(home,fx.GOLD)
		sound.play("bell")
		fx.announce(home,"Tekrar oyna!")
		await get_tree().create_timer(.45).timeout
	if r.sweeper>=0:
		home=7*r.sweeper+6
		cam.accent(Board.center(home),1.7)
		for i in 6:
			fx.spark(home-6+i,fx.GOLD)
			await get_tree().create_timer(.052).timeout
		if not r.swept.is_empty():
			await collect(r.swept,home,false,true)
		fx.spark(home,fx.GOLD)
		sound.play("bell")
	for i in 14:
		assert(bins[i].size()==r.board.pits[i])
