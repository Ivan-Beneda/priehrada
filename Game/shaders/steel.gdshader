shader_type spatial;
render_mode specular_schlick_ggx;

// Separate scales for oxide along the waterline, rain tracks, worn arrises,
// abrasion and oil. Local coordinates stay attached to lifts and bridge decks.
uniform sampler2D field : repeat_enable, filter_linear_mipmap;
uniform bool fine = true;
uniform bool wet = false;
varying vec3 local;
varying vec3 axis;
varying float height;

void vertex() {
	local = VERTEX;
	axis = abs(NORMAL);
	height = (MODEL_MATRIX * vec4(VERTEX,1.0)).y;
}

void fragment() {
	vec2 plane = axis.y > 0.58 ? local.xz : vec2(axis.x > 0.58 ? local.z : local.x,local.y);
	vec3 base = COLOR.rgb;
	float grain = texture(field,plane*0.19).r;
	float streak = texture(field,plane*vec2(0.52,0.043)).r;
	float age = smoothstep(0.46,0.78,grain*0.53+streak*0.55);
	float damp = 1.0-smoothstep(-3.2,0.24,height+grain*0.31);
	float bright = max(base.g,max(base.r,base.b));
	float dull = 1.0-smoothstep(0.12,0.51,bright);
	float glint = 0.0;
	float scratch = 0.0;
	if (fine) {
		vec2 pixel = max(fwidth(UV),vec2(0.00001));
		vec2 edge = min(UV,1.0-UV) / pixel;
		float detail = texture(field,plane*1.78).r;
		float scuff = texture(field,plane*vec2(2.93,0.46)).r;
		glint = (1.0-smoothstep(0.0,1.4,min(edge.x,edge.y))) * step(0.01,dot(UV,UV));
		scratch = smoothstep(0.63,0.84,detail+glint*0.14);
		age = clamp(age+0.74*(scuff-0.5)+0.4*scratch,0.0,1.0);
		NORMAL = normalize(NORMAL + vec3(0.042*(detail-0.5),0.065*(scuff-0.5),0.0));
	}
	float rust = smoothstep(0.64,0.96,age+damp*0.35);
	vec3 patina = mix(vec3(0.156,0.091,0.063),vec3(0.529,0.283,0.153),grain);
	vec3 exposed = mix(base,vec3(0.405,0.427,0.40),scratch*0.68);
	exposed = mix(exposed,patina,rust*0.64);
	exposed *= 0.73 + grain*0.27 - 0.20*age - 0.14*damp;
	ALBEDO = exposed + glint*vec3(0.094,0.083,0.069);
	ROUGHNESS = clamp(0.38 + age*0.39 + grain*0.13 - glint*0.26 - (wet ? 0.16 : 0.0),0.21,0.94);
	METALLIC = clamp(0.11+0.21*dull+0.17*glint+0.31*scratch-0.24*rust,0.0,0.69);
	SPECULAR = 0.36;
}
