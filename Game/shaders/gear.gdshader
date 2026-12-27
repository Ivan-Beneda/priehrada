shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;
uniform sampler2D field : repeat_enable, filter_linear_mipmap;
varying vec3 local;
varying vec3 axis;
uniform float struck = 0.0;
uniform float charge = 0.0;
uniform float active = 0.0;
uniform float locked = 0.0;
uniform bool lamp = false;
uniform bool mirror = false;

void vertex() {
	local = VERTEX;
	axis = abs(NORMAL);
}

void fragment() {
	vec3 paint = COLOR.rgb;
	if (OUTPUT_IS_SRGB) {
		paint = pow(max(paint,vec3(0.0)),vec3(0.45455));
	}
	vec2 p = axis.y > 0.6 ? local.xz : vec2(axis.x > 0.6 ? local.z : local.x,local.y);
	float age = texture(field,p*0.57).r;
	float dust = texture(field,p*vec2(2.84,0.65)).r;
	float crease = smoothstep(0.65,0.81,age*0.58+dust*0.58);
	float trim = step(0.6,paint.r) * (1.0-step(0.55,paint.g));
	if (mirror) {
		paint = mix(paint,vec3(0.88,0.53,0.13),trim*0.22);
	}
	paint = mix(paint,vec3(0.26,0.88,0.72),active*trim);
	vec3 plate = mix(paint*(0.66+age*0.51),vec3(0.272,0.23,0.185),0.47*crease);
	ALBEDO = mix(plate,vec3(0.99,0.91,0.65),struck*0.44);
	vec3 lens = mix(vec3(0.38,0.025,0.0),vec3(1.2,0.75,0.24),charge);
	EMISSION = paint*0.085 + vec3(0.53,0.36,0.21)*struck;
	if (lamp) {
		EMISSION += lens*0.86 + paint*0.44;
	} else {
		EMISSION += trim * (0.051+charge*0.19) * vec3(0.92,0.2,0.084);
	}
	ROUGHNESS = 0.28 + 0.27*age + 0.15*crease;
	METALLIC = 0.14 + locked*0.26 + 0.21*(1.0-age);
}
