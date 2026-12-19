shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;
uniform float struck = 0.0;
uniform float charge = 0.0;
uniform float active = 0.0;
uniform float locked = 0.0;
uniform bool lamp = false;
uniform bool mirror = false;

void fragment() {
	vec3 paint = COLOR.rgb;
	if (OUTPUT_IS_SRGB) {
		paint = pow(max(paint,vec3(0.0)),vec3(0.45455));
	}
	float trim = step(0.6,paint.r) * (1.0-step(0.55,paint.g));
	if (mirror) {
		paint = mix(paint,vec3(0.88,0.53,0.13),trim*0.22);
	}
	paint = mix(paint,vec3(0.26,0.88,0.72),active*trim);
	ALBEDO = mix(paint,vec3(0.99,0.91,0.65),struck*0.44);
	vec3 lens = mix(vec3(0.38,0.025,0.0),vec3(1.2,0.75,0.24),charge);
	EMISSION = paint*0.085 + vec3(0.53,0.36,0.21)*struck;
	if (lamp) {
		EMISSION += lens*0.86 + paint*0.44;
	} else {
		EMISSION += trim * (0.051+charge*0.19) * vec3(0.92,0.2,0.084);
	}
	ROUGHNESS = 0.55;
	METALLIC = 0.08 + locked*0.23;
}
