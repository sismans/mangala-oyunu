extends Node3D
# Tek bir örgüde renkli, boyalı masa minyatürleri.
const Board=preload("BoardBuilder3D.gd")
const RED=Color("b52425")
const JADE=Color("106668")
const GOLD=Color("f4b343")
const IVORY=Color("f7e7bb")
const INK=Color("2a1920")
const ROCK=Color("b39f83")
const SHADE=Color("806855")
var kind=0
var texture_noise
var st: SurfaceTool
var origin:=Vector3.ZERO
var figure: ArrayMesh
var set_mesh: ArrayMesh

func begin(p=Vector3.ZERO):
	origin=p
	st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

func finish():
	st.index()
	st.generate_normals()
	var mesh=st.commit()
	var mat=ShaderMaterial.new()
	mat.shader=preload("shaders/miniature.gdshader")
	mat.set_shader_parameter("patina",texture_noise)
	mesh.surface_set_material(0,mat)
	return mesh

func face(a,b,c,d,col):
	st.set_color(col)
	st.set_uv2(Vector2(kind,1. if col==GOLD else 0.))
	st.set_smooth_group(-1)
	for p in [a,b,c,a,c,d]:
		st.set_uv(Vector2(p.x,p.z))
		st.add_vertex(origin+p)

func block(p,x,y,z,col,angle=0.):
	var i=Vector3.RIGHT.rotated(Vector3.UP,angle)*x*.5
	var j=Vector3.UP*y*.5
	var k=Vector3.BACK.rotated(Vector3.UP,angle)*z*.5
	for v in [[i,j,k],[j,k,i],[k,i,j]]:
		var a=v[0]
		var b=v[1]
		var c=v[2]
		face(p+c-a-b,p+c-a+b,p+c+a+b,p+c+a-b,col)
		face(p-c-a-b,p-c+a-b,p-c+a+b,p-c-a+b,col)

func radial(a,r,h):
	return Vector3(cos(a)*r,h,sin(a)*r)

func cone(p,b,t,height,col,n=16,stretch=Vector3.ONE):
	for j in n:
		var a=TAU*j/n
		var u=TAU*(j+1)/n
		var l=p+radial(a,b,0)*stretch
		var r=p+radial(u,b,0)*stretch
		var x=p+radial(a,t,height)*stretch
		var y=p+radial(u,t,height)*stretch
		face(l,x,y,r,col)
		if t>0:
			face(p+Vector3.UP*height*stretch.y,x,y,p+Vector3.UP*height*stretch.y,col)

func janissary():
	begin()
	cone(Vector3.ZERO,.162,.16,.03,INK)
	cone(Vector3.UP*.026,.164,.147,.018,GOLD)
	for s in [-1,1]:
		block(Vector3(s*.048,.082,.014),.071,.099,.111,INK)
	cone(Vector3.UP*.105,.139,.081,.14,RED,12,Vector3(1,1,.77))
	cone(Vector3.UP*.11,.14,.138,.016,GOLD)
	cone(Vector3.UP*.235,.085,.115,.115,RED,12,Vector3(1,1,.72))
	cone(Vector3.UP*.224,.097,.091,.034,JADE)
	block(Vector3(0,.29,.079),.016,.118,.015,GOLD)
	for s in [-1,1]:
		cone(Vector3(s*.111,.215,0),.047,.041,.129,RED,8)
		cone(Vector3(s*.111,.207,0),.049,.05,.029,GOLD,8)
		cone(Vector3(s*.111,.182,.012),.034,.034,.042,Color("df9e6c"),8)
	# Yüz, bıyık, keçe börk, sırma kaşıklık ve arkaya sarkan kumaş.
	cone(Vector3.UP*.342,.063,.093,.133,Color("e9aa75"),14)
	for s in [-1,1]:
		block(Vector3(s*.032,.427,.082),.019,.017,.012,INK)
		block(Vector3(s*.034,.388,.077),.065,.018,.021,INK,s*.19)
		block(Vector3(s*.078,.403,-.018),.021,.091,.081,INK)
	cone(Vector3.UP*.454,.103,.093,.035,GOLD)
	cone(Vector3.UP*.489,.094,.075,.135,IVORY)
	block(Vector3(0,.501,-.078),.132,.229,.065,IVORY)
	block(Vector3(0,.537,.086),.022,.14,.016,GOLD)
	cone(Vector3(.112,.043,.064),.011,.01,.49,Color("7c461e"),7)
	cone(Vector3(.112,.531,.064),.022,0,.087,Color("dee8df"),6)
	figure=finish()

func yurt(i):
	var trim=JADE if i<6 else RED
	origin=Board.center(i)
	kind=2
	cone(Vector3.UP*-.022,.713,.706,.054,trim,40)
	cone(Vector3.UP*.032,.688,.688,.008,Color("754031"),40)
	kind=6
	# Açık ön yüz, geride keçe kubbe ve yanlarda kumaş kanatlar.
	for j in 48:
		var a=TAU*j/48
		var b=TAU*(j+1)/48
		if j in range(8,16):
			continue
		var h=.156 if j<24 else .259
		for strip in [[.716,.72,0,.065,trim],[.721,.722,.065,h,IVORY],[.724,.722,h,h+.035,trim],[.723,.724,h+.035,h+.052,GOLD]]:
			face(radial(a,strip[0],strip[2]),radial(a,strip[1],strip[3]),radial(b,strip[1],strip[3]),radial(b,strip[0],strip[2]),strip[4])
		if j%2==0:
			var p=radial(a,.729,.12)
			block(p,.045,.22,.022,trim,-a)
		if j>=24:
			var c=IVORY if j%4<2 else Color("e5c384")
			var top=Vector3(0,.618,-.45)
			face(radial(a,.76,.313),top+radial(a,.152,0),top+radial(b,.152,0),radial(b,.76,.313),c)
			if j%3==0:
				face(radial(a,.762,.321),top+radial(a,.16,.007),top+radial(a+.045,.16,.007),radial(a+.045,.762,.321),trim)
		if j in [7,16]:
			cone(radial(a,.714,0),.04,.04,.24,GOLD,8)
			cone(radial(a,.714,.24),.06,0,.13,trim,8)
	for s in [-1,1]:
		for k in 3:
			var a=PI*(.101+.084*k)
			if s<0:
				a=PI-a
			var x=radial(a,.728,.106)
			face(x+Vector3.UP*.057,radial(a+.08,.729,.102),x-Vector3.UP*.044,radial(a-.08,.729,.102),trim)
	kind=0
	cone(Vector3(0,.615,-.45),.17,.15,.04,trim)
	cone(Vector3(0,.655,-.45),.15,.038,.069,GOLD)
	cone(Vector3(0,.724,-.45),.028,0,.082,GOLD)

func banner(p,col):
	cone(p,.017,.014,.81,GOLD,8)
	cone(p+Vector3.UP*.81,.043,0,.11,GOLD,8)
	kind=4
	for k in 8:
		var x=k*.055
		var z=.054*sin(k*.82)
		var z2=.054*sin((k+1)*.82)
		face(p+Vector3(x,.5,z),p+Vector3(x,.795,z),p+Vector3(x+.055,.795,z2),p+Vector3(x+.055,.5,z2),col)
	for j in 18:
		var a=.68+j*.275
		var b=a+.275
		var mid=p+Vector3(.191,.644,.062)
		var inner=mid+Vector3.RIGHT*.034
		face(mid+Vector3(cos(a),sin(a),0)*.101,mid+Vector3(cos(b),sin(b),0)*.101,inner+Vector3(cos(b),sin(b),0)*.077,inner+Vector3(cos(a),sin(a),0)*.077,IVORY)

func castle(i):
	origin=Board.center(i)
	var col=JADE if i==6 else RED
	kind=1
	block(Vector3(0,.002,0),1.38,.042,3.19,Color("847064"))
	kind=5
	for side in [-1,1]:
		for k in 15:
			var z=(k-7)*.199
			var x=.648*side
			for j in 3:
				block(Vector3(x,.06+j*.115,z),.128,.11,.196,ROCK.darkened(.045*((j+2*k)%4)))
			if k%2==0:
				block(Vector3(x,.419,z),.145,.152,.163,ROCK)
			elif k%4==1:
				block(Vector3(x,.234,z),.136,.147,.041,INK)
		for k in 9:
			var x=(k-4)*.14
			var h=.63 if side<0 else .244
			var courses=5 if side<0 else 2
			for level in courses:
				var col_stone=ROCK.darkened(.046*((k*11+level*5)%5))
				block(Vector3(x,h*(level+.5)/courses,side*1.484),.139,h/courses-.008,.139,col_stone)
			if side<0 and k in [2,6]:
				kind=3
				block(Vector3(x,.435,-1.409),.087,.166,.015,IVORY)
				kind=5
				block(Vector3(x,.435,-1.393),.095,.016,.012,INK)
				block(Vector3(x,.345,-1.4),.101,.024,.026,GOLD)
			if side<0 and k==4:
				block(Vector3(x,.448,-1.405),.234,.369,.035,col)
				block(Vector3(x,.31,-1.385),.221,.021,.018,GOLD)
				cone(Vector3(x,.439,-1.383),.06,.037,.083,GOLD,8)
			if k%2==0:
				block(Vector3(x,h+.056,side*1.484),.127,.12,.15,ROCK)
		for z in [-1.46,1.46]:
			var p=Vector3(.644*side,0,z)
			var h=.883 if z<0 else .514
			cone(p,.191,.166,h,ROCK,12)
			for j in 3:
				cone(p+Vector3.UP*h*(.22+.33*j),.186,.19,.043,SHADE,12)
			kind=3
			for j in 6:
				block(p+radial(TAU*j/6,.172,h-.124),.032,.107,.051,IVORY,-TAU*j/6)
			kind=0
			preload("Twilight.gd").glow(self,origin+p+Vector3(0,h-.102,.197),.76,.98)
			cone(p+Vector3.UP*h,.215,.21,.037,GOLD,12)
			kind=7
			cone(p+Vector3.UP*(h+.034),.207,.033,.263,col,12)
			kind=5
			cone(p+Vector3.UP*(h+.294),.028,0,.102,GOLD,8)
	block(Vector3(0,.15,1.553),.396,.32,.085,SHADE)
	block(Vector3(0,.118,1.604),.298,.24,.04,INK)
	for k in 7:
		block(Vector3((k-3)*.039,.122,1.63),.012,.233,.018,GOLD)
	kind=0
	for s in [-1,1]:
		var lantern=Vector3(.285*s,.26,1.563)
		cone(lantern,.053,.048,.064,GOLD,8)
		kind=3
		cone(lantern+Vector3.UP*.064,.043,.042,.108,IVORY,8)
		kind=0
		cone(lantern+Vector3.UP*.172,.073,0,.085,GOLD,8)
		preload("Twilight.gd").glow(self,origin+lantern+Vector3(0,.14,.06),.81,1.47)
	var light=OmniLight3D.new()
	light.position=origin+Vector3(0,.64,1.73)
	light.light_color=Color("ffab44")
	light.omni_range=2.3
	light.light_energy=1.48
	add_child(light)
	banner(Vector3(-.21,.669,-1.48),col)

func build(noise):
	texture_noise=noise
	janissary()
	begin()
	for i in 14:
		if i%7==6:
			castle(i)
		else:
			yurt(i)
	set_mesh=finish()
	var node=MeshInstance3D.new()
	node.mesh=set_mesh
	add_child(node)
