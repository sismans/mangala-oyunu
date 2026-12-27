extends RefCounted

const Wood = preload("shaders/wood.gdshader")
const Detail = preload("shaders/detail.gdshader")
var noise: Texture2D
var brass: Material
var dark: Material
var wood: Material
var table: Material
var fabric: Material
var stones := []
var high := false
var compat := false
var env := Environment.new()
var attributes := CameraAttributesPractical.new()
var sun := DirectionalLight3D.new()
var dust := GPUParticles3D.new()

func _init():
	compat = RenderingServer.get_current_rendering_method() == "gl_compatibility"
	var f := FastNoiseLite.new()
	f.frequency = 0.045
	var im := f.get_seamless_image(512,512)
	im.generate_mipmaps()
	noise = ImageTexture.create_from_image(im)
	wood = lumber(Vector3(1.41,1.63,1.64))
	table = lumber(Vector3(.46,.48,.61))
	table.set_shader_parameter("desk",true)
	dark = detail("341c10",1)
	brass = detail("e3a453",1)
	fabric = detail("114346",2)

func lumber(stain: Vector3):
	var m = ShaderMaterial.new()
	m.shader = Wood
	m.set_shader_parameter("stain",stain)
	m.set_shader_parameter("noise_tex",noise)
	var maps = {"grain":"diff","bumps":"nor_gl","rough":"rough","occlusion":"ao"}
	for key in maps:
		var path = "res://assets/wood_"+maps[key]+".jpg"
		if ResourceLoader.exists(path):
			m.set_shader_parameter(key,load(path))
			if key=="grain":
				m.set_shader_parameter("scanned",true)
	return m

func detail(color: Color, kind: int):
	var m = ShaderMaterial.new()
	m.shader = Detail
	m.set_shader_parameter("noise_tex",noise)
	m.set_shader_parameter("surface_type",kind)
	m.set_shader_parameter("tint",color)
	return m

func glass(color: Color):
	var m = StandardMaterial3D.new()
	m.albedo_color = Color(color,.78)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = .105
	m.rim_enabled = true
	m.clearcoat_enabled = true
	m.clearcoat = .9
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = .19
	if not compat:
		m.refraction_enabled = true
		m.refraction_scale = .052
	return m

func select(index: int):
	stones.clear()
	var colors = [["ecd9af","23968b","cc7233","faf2ce","39736a","a6d1bb"],
		["ed2947","16cadd","10bf78","f35232","20b4ed","00ae89"],
		["f9c363","d58b45","eab15f","cf7844","ffdc88","c79851"]]
	for c in colors[index]:
		stones.append(glass(Color(c)) if index==1 else detail(Color(c),int(index==2)))

func lighting(root: Node3D):
	root.add_child(dust)
	dust.emitting=false
	var world := WorldEnvironment.new()
	root.add_child(world)
	world.environment = env
	world.camera_attributes = attributes
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	if ResourceLoader.exists("res://assets/studio.hdr"):
		var panorama := PanoramaSkyMaterial.new()
		panorama.panorama = load("res://assets/studio.hdr")
		env.sky.sky_material = panorama
	else:
		var sky := ProceduralSkyMaterial.new()
		sky.sky_horizon_color = Color("ffe0ad")
		sky.ground_horizon_color = Color("ac7652")
		env.sky.sky_material = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = .87 if compat else .77
	env.background_energy_multiplier = .39 if compat else .29
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = .93
	root.add_child(sun)
	sun.rotation_degrees = Vector3(-38,-132,0)
	sun.light_color = Color("ffcd91")
	sun.light_energy = 1.34
	sun.shadow_enabled = true
	sun.shadow_bias = .018
	sun.shadow_normal_bias = .65
	sun.light_specular = .56
	sun.directional_shadow_max_distance = 28
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-43,34,0)
	rim.light_color = Color("99c5ff")
	rim.light_energy = .87 if compat else .56
	rim.light_specular = .34
	root.add_child(rim)
	var bounce=OmniLight3D.new()
	bounce.position=Vector3(-.35,3.78,3.2)
	bounce.light_color=Color("ffdaba")
	bounce.omni_range=10.8
	bounce.light_energy=2.02 if compat else 1.1
	bounce.omni_attenuation=.72
	bounce.light_specular=.14
	root.add_child(bounce)
	if not compat:
		dust.amount = 170
		dust.lifetime = 12
		dust.preprocess = 5
		dust.position = Vector3(0,1,-3)
		var pm := ParticleProcessMaterial.new()
		pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		pm.emission_box_extents = Vector3(10,2,6)
		pm.gravity = Vector3(.008,.021,0)
		dust.process_material = pm
		var dot := SphereMesh.new()
		dot.radius = .008
		dot.height = .016
		dot.radial_segments = 6
		dot.rings = 3
		dust.draw_pass_1 = dot

func profile(enable: bool):
	high = enable and not compat
	sun.light_angular_distance = 1.75 if high else 0.0
	sun.shadow_blur = 2.8
	if compat:
		return
	dust.emitting = high
	env.ssao_enabled = true
	env.ssao_radius = .68
	env.ssao_intensity = 2.65
	env.sdfgi_enabled = high
	env.sdfgi_min_cell_size = .1
	env.ssil_enabled = high
	env.ssr_enabled = high
	env.volumetric_fog_enabled = high
	env.volumetric_fog_density = .004
	env.volumetric_fog_length = 26
	env.glow_enabled = true
	env.glow_intensity = .62
	env.glow_hdr_threshold = 1.27
	attributes.dof_blur_far_enabled = high
	attributes.dof_blur_far_transition = 4
	attributes.dof_blur_amount = .08
