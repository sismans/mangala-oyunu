shader_type canvas_item;
render_mode unshaded;
void fragment(){
	vec2 p=UV-.5;
	float edge=smoothstep(.21,.74,length(p*vec2(1.,1.13)));
	float top=1.-smoothstep(.0,.34,UV.y);
	vec3 shade=mix(vec3(.031,.016,.043),vec3(.26,.118,.067),top*max(.0,1.-UV.x*2.));
	COLOR=vec4(shade,.51*edge+.06*top);
}
