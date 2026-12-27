shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
void fragment(){
	float r=length(UV-.5)*2.;
	ALBEDO=vec3(.012,.005,.003);
	ALPHA=.57*(1.-smoothstep(.19,.94,r));
}
