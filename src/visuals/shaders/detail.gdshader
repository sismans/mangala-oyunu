shader_type spatial;
render_mode cull_disabled;
uniform vec3 tint : source_color;
uniform sampler2D noise_tex : repeat_enable,filter_linear_mipmap;
uniform int surface_type;
varying vec3 pos;
void vertex(){pos = VERTEX;}
void fragment(){
	vec2 p=vec2(pos.x+pos.y*.42,pos.z+pos.y*.65);
	float n = texture(noise_tex,p*.54).r;
	float fine = texture(noise_tex,p*vec2(1.2,12.)).r;
	float v = texture(noise_tex,p*1.8+vec2(n)*.14).r;
	if(surface_type==0){
		float vein = sin(32.*n+18.*v+pos.y*29.);
		float band = smoothstep(.75,1.,vein);
		ALBEDO = mix(tint*(.4+n+.36*v),vec3(.92,.76,.52),band*.25);
		ROUGHNESS = .18+.12*fine;
		CLEARCOAT = .86;
		CLEARCOAT_ROUGHNESS = .14;
	}else if(surface_type==1){
		float cut=pow(abs(fine-.5)*2.,4.);
		ALBEDO = tint*(.55+.64*n+.21*v);
		METALLIC=.91;
		ROUGHNESS=.21+.2*cut+.13*v;
		NORMAL_MAP=vec3(.49+.05*cut,.48+.06*fine,1.);
	}else{
		vec2 weave=sin(p*430.);
		float nap=weave.x*weave.y;
		vec2 tile=abs(fract(p*vec2(.78,.78))-.5);
		float motif=abs(tile.x+tile.y-.38);
		float embroidery=1.-smoothstep(.008,.03,motif);
		ALBEDO=mix(tint,vec3(.36,.16,.046),embroidery*.28)*(.7+.54*v+.12*nap);
		ROUGHNESS=.91;
		RIM=.19;
		RIM_TINT=.86;
		NORMAL_MAP=vec3(.5+.09*weave.x,.5+.09*weave.y,1.);
	}
	if (OUTPUT_IS_SRGB) { ALBEDO *= .65; }
}
