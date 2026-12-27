shader_type spatial;
render_mode cull_disabled;
uniform sampler2D grain : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D bumps : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D rough : hint_default_white, repeat_enable, filter_linear_mipmap;
uniform sampler2D occlusion : hint_default_white, repeat_enable, filter_linear_mipmap;
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
uniform bool desk;
uniform bool scanned;
uniform vec3 stain = vec3(1.0);

void fragment(){
	vec2 p = UV;
	float grain_line = texture(noise_tex,p*vec2(7.,1.)).r;
	vec3 base = scanned ? texture(grain,p).rgb : vec3(.145,.05,.018)*(.42+grain_line);
	float wear = COLOR.g;
	float variance = texture(rough,p).r;
	ALBEDO = base * stain * (.94 + .28*grain_line + .65*wear) * COLOR.r;
	if (OUTPUT_IS_SRGB) { ALBEDO *= vec3(.55,.7,.79); }
	NORMAL_MAP = texture(bumps,p).rgb;
	NORMAL_MAP_DEPTH = .45;
	ROUGHNESS = clamp(.19 + .39*variance - wear*.13, .16,.62);
	AO = texture(occlusion,p).r * COLOR.r;
	CLEARCOAT = .28 + .34*wear + .15*grain_line;
	CLEARCOAT_ROUGHNESS = .26 + variance*.21;
	if (desk) {
		CLEARCOAT=.06;
		ROUGHNESS=.58+.15*variance;
		SPECULAR=.21;
		ALBEDO*=.7;
	}
}
