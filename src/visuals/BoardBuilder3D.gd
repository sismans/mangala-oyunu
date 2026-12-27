extends Node3D

var theme
var batches := {}
const GOLD = Color(1,0,0)
const N = 96

static func center(i: int) -> Vector3:
	if i%7==6:
		return Vector3(5.6 if i==6 else -5.6,0,0)
	return Vector3((i-2.5)*1.6,0,.92) if i<6 else Vector3((9.5-i)*1.6,0,-.92)

func vertex(st, p, color):
	st.set_color(color)
	st.set_uv(Vector2(p.z+p.y*.7,p.x)*.095+Vector2(.47,.42))
	st.add_vertex(p)

func quad(m,a,b,c,d,col=GOLD,col2=GOLD):
	if not batches.has(m):
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		batches[m] = tool
	var st = batches[m]
	vertex(st,a,col)
	vertex(st,b,col2)
	vertex(st,c,col2)
	vertex(st,a,col)
	vertex(st,c,col2)
	vertex(st,d,col)

func flush():
	for m in batches:
		var st = batches[m]
		st.index()
		st.generate_normals()
		st.generate_tangents()
		var inst := MeshInstance3D.new()
		inst.mesh = st.commit()
		inst.material_override = m
		add_child(inst)
	batches.clear()

func stroke(a: Vector3,b: Vector3,w,m):
	var normal = (b-a).cross(Vector3.UP).normalized()*w*.5
	quad(m,a-normal,b-normal,b+normal,a+normal)

func star(p,r,m):
	for i in 16:
		var a = Vector3.RIGHT.rotated(Vector3.UP,TAU*i/16)
		var b = Vector3.RIGHT.rotated(Vector3.UP,TAU*(i+1)/16)
		stroke(p+a*r*(1 if i%2 else .58),p+b*r*(.58 if i%2 else 1),.017,m)
		if i%2==0:
			stroke(p+a*r*.34,p+b*r*.34,.021,m)

func polar(a,rx,rz):
	return Vector3(cos(a)*rx,0,sin(a)*rz)

# Concentric radial strips, ending on the exact rectangular cell boundary.
func well(i):
	var p = center(i)
	var big = i%7==6
	var depth = .53 if big else .415
	var z = 1.64 if big else .735
	var profile = [[0,-1,.51,0],[.36,-.99,.57,0],[.62,-.94,.64,0],[.76,-.84,.73,0],
		[.84,-.69,.8,0],[.90,-.48,.85,0],[.93,-.23,.90,.18],[.95,-.08,.97,.74],
		[.98,-.015,1,.93],[1,0,1,.8],[1.038,0,1,.4],[1.055,-.032,.46,0],
		[1.072,0,.96,.12],[1.091,0,1,.08],[2,0,1,0]]
	for j in N:
		var dirs = []
		for step in [j,j+1]:
			var corner=atan2((1.84 if big else .92)*.69,.8*z)
			var angles=[0,corner,PI/2,PI-corner,PI,PI+corner,PI*1.5,TAU-corner,TAU]
			var sector=int(step/12)%8
			var a=lerpf(angles[sector],angles[sector+1],(step%12)/12.0)
			dirs.append(polar(a,.69,z))
		var old = []
		var previous
		for k in profile.size():
			var row = profile[k]
			var ring = []
			for u in dirs:
				var s = row[0]
				if k==profile.size()-1:
					s = 1.0/maxf(absf(u.x)/.8,absf(u.z)/(1.84 if big else .92))
				ring.append(p+u*s+Vector3.UP*depth*row[1])
			var col = Color(row[2],row[3],0)
			if k>0:
				quad(theme.brass if k==13 else theme.wood,old[0],ring[0],ring[1],old[1],previous,col)
			old = ring
			previous = col

# Rounded perimeter, with a rolled lip, stepped base and two inlay lines.
func edge(x,z,r,j):
	var a = j%12 * PI/22
	var side = int(j/12)%4
	return Vector3((x-r)*(1 if side==0 or side==3 else -1),0,(z-r)*(1 if side<=1 else -1))+polar(a+side*PI/2,r,r)

func rim(x,z,y,h,m,board=false):
	var last=[]
	for row in [[-.105,0],[0,0],[.068,-.023],[.111,-.081],[.112,-h*.50],[.112,-h*.555],[.091,-h*.59],[.091,-h*.86],[.11,-h*.90],[.09,-h*.97],[.028,-h]]:
		var ring=[]
		for j in 48:
			var p=edge(x+row[0],z+row[0],.23,j)+Vector3.UP*(y+row[1])
			ring.append(p)
		for j in 48:
			var k=(j+1)%48
			if last.is_empty():
				if not board:
					quad(m,Vector3.UP*y,ring[j],ring[k],Vector3.UP*y)
			else:
				var metal = board and (row[1]==-h*.555 or (j%12!=11 and row[1]>=-h*.86))
				quad(theme.brass if metal else m,last[j],ring[j],ring[k],last[k])
		last=ring

func lathe(p,profile,m,n=40):
	for i in n:
		var a=polar(TAU*i/n,1,1)
		var b=polar(TAU*(i+1)/n,1,1)
		for k in range(1,profile.size()):
			var l=profile[k-1]
			var u=profile[k]
			quad(m,p+a*l[0]+Vector3.UP*l[1],p+a*u[0]+Vector3.UP*u[1],p+b*u[0]+Vector3.UP*u[1],p+b*l[0]+Vector3.UP*l[1])

func box(p,size,m):
	var inst=MeshInstance3D.new()
	var mesh=BoxMesh.new()
	mesh.size=size
	inst.mesh=mesh
	inst.position=p
	inst.material_override=m
	add_child(inst)
	return inst

func room():
	rim(15,10,-.82,1,theme.table)
	rim(7.96,3.48,-.692,.128,theme.fabric)
	for side in [-1,1]:
		for i in 136:
			var a = Vector3(-7.75+i*.114,-.682,3.31*side)
			stroke(a,a+Vector3(.072,0,.013),.016,theme.brass)
		for j in 56:
			var a=Vector3(side*7.77,-.682,-3.2+j*.114)
			stroke(a,a+Vector3(.013,0,.072),.016,theme.brass)
		for j in 32:
			star(Vector3((j-15.5)*.48,-.681,side*3.04),.165,theme.brass)
	for side in [-1,1]:
		box(Vector3(0,4,side*11),Vector3(36,14,.3),theme.table)
		box(Vector3(side*16,4,0),Vector3(.3,14,24),theme.table)
		for i in 14:
			box(Vector3(i*2-13,2,side*10.6),Vector3(.14,9,.28),theme.brass)
		for j in 5:
			box(Vector3(0,j*1.6,side*10.35),Vector3(31,.18,1),theme.wood)

func build(t):
	theme=t
	room()
	for i in 14:
		well(i)
	rim(6.51,1.95,0,.69,theme.wood,true)
	for s in [-1,1]:
		stroke(Vector3(-6.4,.002,1.89*s),Vector3(6.4,.002,1.89*s),.019,theme.brass)
		stroke(Vector3(6.45*s,.002,-1.84),Vector3(6.45*s,.002,1.84),.019,theme.brass)
		stroke(Vector3(-4.8,.004,.066*s),Vector3(4.8,.004,.066*s),.018,theme.brass)
		for i in 6:
			star(Vector3((i-2.5)*1.6,.008,s*1.756),.08,theme.brass)
		for side in [-1,1]:
			var c=Vector3(6.17*s,.005,1.62*side)
			star(c,.215,theme.brass)
			lathe(c,[[0,.036],[.041,.027],[.066,0]],theme.brass,16)
		var hinge=Vector3(3.22*s,.016,0)
		box(hinge,Vector3(.31,.027,.45),theme.brass)
		for j in 3:
			var pin=MeshInstance3D.new()
			var mesh=CylinderMesh.new()
			mesh.top_radius=.057
			mesh.bottom_radius=.057
			mesh.height=.115
			pin.mesh=mesh
			pin.material_override=theme.brass
			pin.position=hinge+Vector3((j-1)*.126,.038,0)
			pin.rotation.z=PI/2
			add_child(pin)
	stroke(Vector3(-4.8,.002,0),Vector3(4.8,.002,0),.035,theme.dark)
	for i in 7:
		star(Vector3((i-3)*1.6,.008,0),.22,theme.brass)
	flush()
