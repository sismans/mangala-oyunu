shader_type canvas_item;
render_mode unshaded;
uniform vec2 center;
uniform vec2 radius;
void fragment(){
	float distance_to_focus=length((UV-center)/max(radius,vec2(.001)));
	float shade=smoothstep(.87,1.58,distance_to_focus);
	COLOR=vec4(.008,.023,.025,shade*.55);
}
