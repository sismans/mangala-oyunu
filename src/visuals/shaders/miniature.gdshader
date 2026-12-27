shader_type spatial;
render_mode cull_disabled;
uniform sampler2D patina : repeat_enable, filter_linear_mipmap;
varying vec3 loc;
varying vec3 obj;

void vertex(){
	loc=VERTEX;
	obj=vec3(UV.x,VERTEX.y,UV.y);
	if(UV2.x>3.5 && UV2.x<4.5) {
		float weight=clamp((obj.x+.21)/.44,0.,1.);
		VERTEX.z+=sin(12.*obj.x-3.1*TIME+obj.y*2.)*.11*weight;
		VERTEX.y+=cos(9.*obj.x-3.1*TIME)*.035*weight;
	}
}
float cell(vec2 p) {
	return fract(52.982*fract(dot(p,vec2(.06711,.005837))));
}

void fragment(){
	vec2 p=loc.xz+loc.y*vec2(.65,-.37);
	float grain=texture(patina,p*1.95).r;
	float fine=texture(patina,p*5.45).r;
	float type=UV2.x;
	vec3 base=pow(COLOR.rgb,vec3(OUTPUT_IS_SRGB ? 1.04 : 2.25));
	float metal=UV2.y;
	float shade=.76+.31*grain+.13*fine;
	float polish=.6+.27*(fine-.5);
	float ao=1.;
	float glow=0.;
	if(type>.5 && type<1.5){
		// Courtyard paving, staggered joints and worn bevels.
		vec2 grid=obj.xz*vec2(3.8,5.3);
		grid.x+=mod(floor(grid.y),2.)*.5;
		vec2 edge=abs(fract(grid)-.5);
		float height=1.-smoothstep(.38,.5,max(edge.x,edge.y));
		shade*=mix(.31,1.13,height)*(.62+.55*cell(floor(grid)));
		ao=1.-.6*smoothstep(.35,.61,abs(obj.x));
		polish=.34+.3*grain;
	}else if(type>1.5 && type<2.5){
		// Dyed felt floor, stepped decorative border.
		float r=length(obj.xz);
		float trim=1.-smoothstep(.008,.024,abs(r-.568));
		float arc=cos(atan(obj.z,obj.x)*24.);
		float embroidery=1.-smoothstep(.002,.015,abs(r-.49-.037*arc));
		base=mix(base,vec3(.59,.285,.073),.69*trim+.39*embroidery);
		ao=1.-.71*smoothstep(.355,.7,r);
		shade*=.81+.14*grain;
	}else if(type>2.5 && type<3.5){
		glow=1.;
	}else if(type>4.5 && type<5.5){
		// Dressed stone walls and courses on the drum towers.
		float layer=fract(obj.y*8.6);
		float joint=1.-smoothstep(.03,.09,min(layer,1.-layer));
		shade*=(.6+.55*grain+.18*fine)*(1.-joint*.32);
		ao=.54+.46*smoothstep(.01,.32,loc.y);
		polish=.76;
	}else if(type>5.5 && type<6.5){
		vec2 weave=sin(p*vec2(150.,180.));
		shade*=.82+.12*weave.x*weave.y;
		polish=.88;
	}else if(type>6.5){
		float band=fract(loc.y*21.);
		shade*=.65+.4*smoothstep(.06,.53,band);
		polish=.39;
	}
	AO=ao;
	ALBEDO=base*shade*ao*(OUTPUT_IS_SRGB ? 1.04 : .88);
	METALLIC=metal*.81;
	ROUGHNESS=mix(polish,.22+.21*fine,metal);
	float scatter=sin(TIME*3.5+loc.x)*.06+sin(TIME*11.3+loc.z)*.024;
	EMISSION=vec3(1.,.48,.12)*(2.5+scatter)*glow;
	vec3 bump=vec3(grain-.5,fine-.5,grain-fine);
	NORMAL=normalize(NORMAL+bump*(.045+.17*step(4.5,type)));
}
