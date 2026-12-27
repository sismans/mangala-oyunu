extends Camera3D

var mode := 0
var yaw := 0.0
var angle := 61.0
var zoom := 1.0
var menu := true
var camp := false
var guided := false
var cinema := true
var focus := Vector3.ZERO
var push := 0.0
var intro := 0.0
var shake := 0.0
var tween: Tween
var attributes_ref

func view(next: int):
	mode=next
	angle=89.95 if mode==1 else (46.0 if camp else 61.0)
	zoom=1.0
	yaw=0.0

func orbit(delta: Vector2):
	mode=2
	yaw-=delta.x*.006
	angle=clampf(angle+delta.y*.21,24,89.95)

func accent(p: Vector3, duration=.95):
	if not cinema or guided:
		return
	if tween:
		tween.kill()
	tween=create_tween().set_trans(Tween.TRANS_SINE)
	tween.tween_property(self,"focus",p*.135,duration*.28)
	tween.parallel().tween_property(self,"push",.11,duration*.28)
	tween.tween_interval(duration*.31)
	tween.tween_property(self,"focus",Vector3.ZERO,duration*.41)
	tween.parallel().tween_property(self,"push",0.,duration*.41)

func _process(delta):
	var size=get_viewport().get_visible_rect().size
	var aspect=size.x/size.y
	fov=34
	var dist=maxf(10.6,23.96/aspect)*zoom*(1.0-push)
	if camp: dist*=1.065
	if guided: dist=maxf(12.7,dist)
	var a=deg_to_rad(angle)
	var rot=yaw
	var target=focus
	if menu:
		dist=maxf(13.5,25/aspect)
		a=deg_to_rad(44)
		rot=.74+sin(Time.get_ticks_msec()*.00021)*.042
		target=Vector3(-2.45,-.35,2.26)
	elif intro>0:
		intro=maxf(0,intro-delta*.34)
		rot+=intro*intro*.72
	position=target+Vector3(0,sin(a),cos(a)).rotated(Vector3.UP,rot)*dist
	look_at(target)
	if attributes_ref:
		attributes_ref.dof_blur_far_distance=dist+2.4
	shake=maxf(0,shake-delta*.18)
	v_offset=shake*sin(Time.get_ticks_msec()*.18) if cinema else 0.0

func hit(mouse: Vector2) -> int:
	var p=Plane(Vector3.UP,.34 if camp else 0).intersects_ray(project_ray_origin(mouse),project_ray_normal(mouse))
	if p==null:
		return -1
	for i in 14:
		var d=p-preload("BoardBuilder3D.gd").center(i)
		if Vector2(d.x,d.z/(2.15 if i%7==6 else 1.0)).length()<.795:
			return i
	return -1
