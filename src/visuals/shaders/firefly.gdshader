shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never;
uniform float radius=1.;
uniform float strength=1.;
uniform bool air=false;
uniform vec3 hue : source_color = vec3(1.,.72,.25);
varying float phase;
void vertex(){
	vec3 center=MODEL_MATRIX[3].xyz;
	float t=center.x*17.1+center.y*23.5+center.z*9.77;
	phase=.83+.08*sin(t+TIME*6.7)+.09*sin(t+TIME*4.13);
	if(air){
		center.x+=.22*cos(t+TIME*.6);
		center.y+=.31*sin(2.*t+TIME*.55)+.48*sin(t+TIME*.3);
		center.z+=.24*sin(t+TIME*.51);
		phase=pow(.5+.5*cos(t+TIME*1.1),3.);
	}
	vec4 v=VIEW_MATRIX*vec4(center,1.);
	v.xy+=VERTEX.xy*radius*(air ? (.68+.48*sin(t)) : 1.);
	POSITION=PROJECTION_MATRIX*v;
}
void fragment(){
	float r=length(UV-.5)*2.;
	float halo=exp(-5.5*r)*.48+pow(max(0.,1.-r),3.)*.09;
	float core=1.-smoothstep(.01,.12,r);
	ALBEDO=hue*strength*(halo+core*2.);
	ALPHA=phase;
}
