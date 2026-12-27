shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D field : repeat_enable, filter_linear_mipmap;
uniform bool spruce = false;
uniform vec3 tint : source_color = vec3(1.0);
varying vec3 ridge;

void vertex() {
	ridge = VERTEX;
}

void fragment() {
	vec3 base = COLOR.rgb * tint;
	vec2 p = vec2(ridge.x*0.95+ridge.z*0.73,ridge.y);
	float silt = texture(field,p*0.028).r;
	float seam = texture(field,p*vec2(0.013,0.003)+silt*0.065).r;
	if (spruce) {
		// Irregular, drooping boughs and a short trunk on intersecting cards.
		float x = abs(2.0*UV.x-1.0);
		float y = UV.y;
		float a = texture(field,p*0.147).r;
		float bough = sin(70.0*y-x*7.0+5.0*a);
		float canopy = (1.0-y)*(0.47+0.71*a-0.13*bough);
		if (x > canopy || (y < 0.12 + 0.053*a && x > 0.039)) {
			discard;
		}
		base = mix(base*vec3(0.33,0.42,0.45),base*vec3(0.88,0.83,0.76),a+0.21*y);
		base *= 0.82+y*0.22+0.17*bough;
	} else {
		float gouge = texture(field,p*vec2(0.083,0.031)+seam*0.03).r;
		float shelf = smoothstep(0.33,0.64,seam*0.6+0.27*silt+0.13*gouge);
		float woods = (1.0-smoothstep(4.0,46.0,ridge.y+seam*24.0-11.0))*shelf;
		base *= 0.59+0.28*silt+0.15*gouge+0.15*shelf;
		base = mix(base,vec3(0.112,0.225,0.177)*tint,woods*0.51);
	}
	ALBEDO = base;
}
