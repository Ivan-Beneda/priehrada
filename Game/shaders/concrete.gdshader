shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
uniform bool fine = true;
uniform bool wet = false;
varying vec3 site;
varying vec3 flat_normal;

float grit(vec2 p) {
	vec3 v = fract(vec3(p.xyx)*vec3(0.1031,0.1030,0.0973));
	v += dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}

void vertex() {
	site = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
	flat_normal = abs((MODEL_MATRIX * vec4(NORMAL,0.0)).xyz);
}

void fragment() {
	vec2 w = flat_normal.y > 0.7 ? site.xz : vec2(flat_normal.x > 0.7 ? site.z : site.x,site.y);
	vec2 spacing = flat_normal.y > 0.7 ? vec2(3.55,3.55) : vec2(3.6,2.4);
	vec2 coordinate = w / spacing + vec2(0.5,0.27);
	vec2 form = fract(coordinate);
	vec2 edge = min(form,1.0-form)*spacing;
	float hairline = min(edge.x,edge.y);
	float pixel = min(0.1,max(0.001,fwidth(hairline)));
	float chip = 0.92+0.078*grit(floor(coordinate));
	chip -= 0.22*(1.0-smoothstep(0.004-pixel,0.012+pixel,hairline));
	chip += 0.033*(1.0-smoothstep(0.016-pixel,0.036+pixel,abs(hairline-0.032)));
	if (fine) {
		float near = clamp(1.26-length(VERTEX)*0.041,0.0,1.0);
		float grain = grit(floor(w*126.0)) - 0.5;
		float forms = grit(floor(w*vec2(4.0,0.64))) - 0.5;
		float hole = length(edge-vec2(0.27,0.23));
		chip += near*(0.047*grain+0.029*forms);
		chip -= 0.26 * (1.0-smoothstep(0.017-pixel,0.026+pixel,hole));
		if (flat_normal.y < 0.5) {
			float stain = grit(vec2(floor(w.x*18.0),floor(coordinate.y)));
			chip -= stain*stain*pow(max(form.y,0.0),6.0)*0.103;
		}
	}
	ALBEDO = COLOR.rgb * chip;
	ROUGHNESS = 0.94;
	if (wet && flat_normal.y > 0.84 && site.y > -0.02) {
		// Damp patches and pools under the lamps along the two quays.
		float along = site.z + ((site.z < -27.0) ? 34.8 : 0.0);
		float falloff = mod(along-0.7+4.335,8.67)-4.335;
		vec2 local = vec2(abs(site.x)-12.78, falloff);
		float lamp = pow(max(0.0,1.0-length(local*vec2(0.19,0.22))),2.0);
		float ripple = sin(site.x*1.6+sin(site.z*1.37))+0.55*sin(site.x*3.1-site.z);
		float wet_patch = smoothstep(0.42,0.62,ripple+chip*0.19);
		ALBEDO *= mix(vec3(0.91,0.93,0.97),vec3(0.51,0.62,0.74), wet_patch);
		EMISSION = vec3(0.68,0.365,0.139)*lamp*chip + vec3(0.019,0.039,0.059)*wet_patch;
		ROUGHNESS = mix(0.68,0.21,wet_patch);
	}
}
