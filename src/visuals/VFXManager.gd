extends Node3D

const Board = preload("BoardBuilder3D.gd")
const Glow = preload("shaders/light.gdshader")
const GOLD = Color("ffae30")
const EMERALD = Color("35ffbc")
var guide := Node3D.new()
var lamp := OmniLight3D.new()
var compat := false
var camp := false

func _ready():
	add_child(guide)
	add_child(lamp)
	lamp.light_color=Color("ffb448")
	lamp.omni_range=1.64
	clear()

func clear():
	for child in guide.get_children():
		child.queue_free()
	lamp.hide()

func light(color,arc=false):
	var mat=ShaderMaterial.new()
	mat.shader=Glow
	mat.set_shader_parameter("hue",color)
	mat.set_shader_parameter("arc",float(arc))
	return mat

func ring(i,color,parent):
	var node=MeshInstance3D.new()
	var plane=PlaneMesh.new()
	plane.size=Vector2(1.54,3.64 if i%7==6 else 1.61)
	node.mesh=plane
	node.material_override=light(color)
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.position=Board.center(i)+Vector3.UP*(.42 if camp else .034)
	parent.add_child(node)
	return node

func arc(a,b,parent,color=GOLD,width=.036):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for j in 37:
		var f=j/36.0
		var p=Board.center(a).lerp(Board.center(b),f)+Vector3.UP*((.68 if camp else .15)+sin(PI*f)*(.54 if parent==guide else 1.1))
		var w=(Board.center(b)-Board.center(a)).cross(Vector3.UP).normalized()
		for k in 2:
			st.set_uv(Vector2(f,k))
			st.add_vertex(p+(w+Vector3.UP)*width*(k-.5))
	var mesh=MeshInstance3D.new()
	mesh.mesh=st.commit()
	mesh.material_override=light(color,true)
	mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mesh)
	return mesh

func preview(i,path):
	lamp.position=Board.center(i)+Vector3.UP*.65
	lamp.show()
	ring(i,GOLD,guide)
	var prev=i
	for j in path:
		if prev!=j:
			arc(prev,j,guide)
		prev=j
	if not path.is_empty():
		ring(prev,EMERALD,guide)

func spark(i,color):
	var node=ring(i,color,self)
	var t=create_tween()
	t.tween_property(node,"scale",Vector3.ONE*1.29,.52).from(Vector3.ONE*.55)
	t.parallel().tween_property(node.material_override,"shader_parameter/hue",Color(color,0),.53)
	t.tween_callback(node.queue_free)
	if compat:
		return
	var fx=GPUParticles3D.new()
	fx.amount=42
	fx.lifetime=.87
	fx.one_shot=true
	var pm=ParticleProcessMaterial.new()
	pm.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius=.52
	pm.direction=Vector3.UP
	pm.spread=29
	pm.initial_velocity_min=.74
	pm.initial_velocity_max=2.5
	pm.gravity=Vector3(0,-1,0)
	pm.scale_min=.45
	fx.process_material=pm
	var dot=SphereMesh.new()
	dot.radius=.021
	dot.height=.048
	dot.material=light(color,true)
	fx.draw_pass_1=dot
	fx.position=Board.center(i)+Vector3.UP*.31
	add_child(fx)
	fx.finished.connect(fx.queue_free)

func trail(stone,color):
	if compat:
		return
	var fx=GPUParticles3D.new()
	var ribbon=RibbonTrailMesh.new()
	ribbon.size=.068
	ribbon.sections=6
	ribbon.material=light(color,true)
	fx.draw_pass_1=ribbon
	fx.amount=3
	fx.lifetime=.39
	fx.trail_enabled=true
	fx.trail_lifetime=.24
	var pm=ParticleProcessMaterial.new()
	pm.gravity=Vector3.ZERO
	fx.process_material=pm
	stone.add_child(fx)
	var t=fx.create_tween()
	t.tween_interval(.6)
	t.tween_property(fx,"emitting",false,0)
	t.tween_interval(.6)
	t.tween_callback(fx.queue_free)

func announce(i,words):
	var label=Label3D.new()
	label.text=words
	label.font=load("res://assets/GenBkBasB.ttf")
	label.font_size=55
	label.pixel_size=.009
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate=Color("ffda81")
	label.position=Board.center(i)+Vector3.UP*.6
	add_child(label)
	var t=create_tween()
	t.tween_property(label,"position:y",1.7,1.)
	t.parallel().tween_property(label,"modulate:a",0.,.42).set_delay(.58)
	t.tween_callback(label.queue_free)
