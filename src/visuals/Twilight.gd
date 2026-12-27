extends Node3D

const Fire=preload("shaders/firefly.gdshader")
var lamps=[]
var dust

static func halo(size,power,ambient=false):
	var m=ShaderMaterial.new()
	m.shader=Fire
	m.set_shader_parameter("radius",size)
	m.set_shader_parameter("strength",power)
	m.set_shader_parameter("air",ambient)
	var q=QuadMesh.new()
	q.material=m
	return q

static func glow(parent,point,size,power):
	var disc=MeshInstance3D.new()
	disc.mesh=halo(size,power)
	disc.position=point
	disc.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	disc.extra_cull_margin=size
	parent.add_child(disc)

func build(board,theme):
	var lit=StandardMaterial3D.new()
	lit.albedo_color=Color("fca457")
	lit.emission_enabled=true
	lit.emission=Color("ffae4d")
	lit.emission_energy_multiplier=3.1
	for side in [-1,1]:
		var foot=Vector3(side*5.55,-.69,-3.68)
		board.lathe(foot,[[0,.03],[.45,.03],[.454,.09],[.36,.14],[.28,.16],[.17,.23],[.21,.32],[.31,.36],[.348,.414],[.34,.44]],theme.brass,10)
		board.lathe(foot,[[.284,.44],[.265,1.01]],lit,10)
		board.lathe(foot,[[.38,1],[.377,1.05],[.244,1.134],[.205,1.24],[.045,1.37],[.084,1.44],[0,1.58]],theme.brass,10)
		for j in 10:
			var post=foot+Vector3.RIGHT.rotated(Vector3.UP,TAU*j/10)*.29
			board.lathe(post,[[.022,.415],[.022,1.03]],theme.dark,6)
		for h in [.486,.56,.874,.95]:
			board.lathe(foot,[[.315,h],[.316,h+.029]],theme.brass,10)
		var p=foot+Vector3.UP*.74
		glow(self,p+Vector3(0,.22,.34),3.24,1.48)
		var light=OmniLight3D.new()
		light.position=p+Vector3(0,.57,.46)
		light.light_color=Color("ff9e45")
		light.omni_range=5.55
		light.light_energy=4.
		light.light_specular=.52
		add_child(light)
		lamps.append(light)
	board.flush()
	var rand=RandomNumberGenerator.new()
	rand.seed=1433
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=halo(.26,1.05,true)
	mm.instance_count=202
	for j in mm.instance_count:
		var z=rand.randf_range(-5.6,-1.45) if j<145 else rand.randf_range(-2.,3.45)
		var p=Vector3(rand.randf_range(-7.5,7.5),rand.randf_range(.13,1.53),z)
		mm.set_instance_transform(j,Transform3D(Basis.IDENTITY,p))
	dust=MultiMeshInstance3D.new()
	dust.multimesh=mm
	dust.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dust.extra_cull_margin=3.
	add_child(dust)
	var layer=CanvasLayer.new()
	layer.layer=0
	add_child(layer)
	var film=ColorRect.new()
	film.mouse_filter=Control.MOUSE_FILTER_IGNORE
	film.material=ShaderMaterial.new()
	film.material.shader=preload("shaders/dusk.gdshader")
	layer.add_child(film)
	film.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _process(_delta):
	var t=Time.get_ticks_msec()*.001
	for i in lamps.size():
		lamps[i].light_energy=4.28+.18*sin(t*6.7+i*2.1)+.14*cos(t*10.11-i)
