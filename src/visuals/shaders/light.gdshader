shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
uniform vec4 hue : source_color;
uniform float arc=0.0;
void fragment(){
	float r=length((UV-.5)*2.);
	float wave=fract(UV.x-TIME*.95);
	float line=1.-smoothstep(.0,.058,abs(r-.90));
	float halo=exp(-abs(r-.91)*12.)*.55;
	float pulse=.81+.19*sin(TIME*5.);
	ALBEDO=hue.rgb*2.6;
	ALPHA=hue.a*pulse*mix(line+halo,.28+pow(wave,2.),arc);
}
