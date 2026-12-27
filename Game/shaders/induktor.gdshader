shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
uniform float heat = 0.0;
uniform float return_power = 0.0;
uniform float spark = 0.0;
uniform float snug = 1.0;
uniform int kit = -1;
varying vec3 normal_view;

void vertex() {
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX,1.0);
	normal_view = (MODELVIEW_MATRIX * vec4(NORMAL,0.0)).xyz;
	vec4 clip = PROJECTION_MATRIX * view;
	// Fixed lens on the tool. A user FOV change affects only the world.
	clip.xy *= 1.46 / abs(PROJECTION_MATRIX[1][1]) * snug;
	clip.z = mix(clip.z,clip.w,0.982);
	POSITION = clip;
}

void fragment() {
	vec3 paint = COLOR.rgb;
	if (OUTPUT_IS_SRGB) {
		paint = pow(max(paint,vec3(0.0)),vec3(0.45455));
	}
	if (kit >= 0) {
		float orange = smoothstep(0.61,0.85,paint.r) * (1.0-step(0.6,paint.g));
		vec3 trim = kit == 0 ? vec3(0.112,0.543,0.673) : vec3(0.939,0.556,0.108);
		paint = mix(paint,trim,orange);
	}
	vec3 n = normalize(normal_view);
	vec3 key = normalize(vec3(-0.68,0.86,0.45));
	float light = max(0.0,dot(n,key));
	float edge = pow(1.0-clamp(dot(n,VIEW),0.0,1.0),3.0);
	vec3 sun = vec3(1.0,0.914,0.762)*light*0.67;
	vec3 fill = vec3(0.46,0.562,0.645)+vec3(0.148,0.18,0.183)*max(n.y,0.0);
	float ceramic = 1.0 - smoothstep(0.6,0.89,paint.r);
	float sheen = pow(max(0.0,dot(n,normalize(key+VIEW))),18.0);
	vec3 finish = paint*(fill+sun) + vec3(0.96,0.895,0.847)*sheen*0.26;
	finish += edge * mix(vec3(0.105,0.162,0.154),vec3(0.23,0.88,0.812),return_power);
	finish += vec3(0.035,0.045,0.083) * ceramic;
	float filament = step(0.55,paint.g) * step(paint.r + 0.17,paint.g);
	finish = mix(finish,mix(vec3(0.24,0.965,0.888),vec3(1.0,0.33,0.074),smoothstep(0.68,1.0,heat)),filament);
	finish += vec3(0.28,0.876,0.764)*spark*0.19;
	if (kit >= 0) {
		finish *= vec3(0.68,0.74,0.9);
		finish += vec3(0.10,0.09,0.05)*max(0.0,n.y);
		finish += vec3(0.1,0.31,0.31)*edge*0.64;
	}
	ALBEDO = finish;
}
