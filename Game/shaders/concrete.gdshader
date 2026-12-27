shader_type spatial;
render_mode specular_schlick_ggx;
uniform sampler2D field : repeat_enable, filter_linear_mipmap;
uniform sampler2D occlusion : repeat_disable, filter_linear_mipmap;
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
	float bore = texture(field,w*0.193).r;
	float vein = texture(field,w*0.067+bore*0.025).r;
	float scale = texture(field,w*0.723).r;
	float pockmark = smoothstep(0.58,0.85,scale+0.18*(vein-0.5));
	float leak = 1.0-smoothstep(0.19,0.51,0.46*vein+0.54*bore+0.09*(scale-0.5));
	float chip = 0.652+0.095*grit(floor(coordinate)) + 0.19*bore+0.12*vein;
	chip -= 0.067*leak+0.107*pockmark;
	chip -= 0.15*(1.0-smoothstep(0.0,0.12+0.15*scale,hairline));
	chip -= 0.22*(1.0-smoothstep(0.004-pixel,0.012+pixel,hairline));
	chip += 0.033*(1.0-smoothstep(0.016-pixel,0.036+pixel,abs(hairline-0.032)));
	if (fine) {
		float near = clamp(1.46-length(VERTEX)*0.037,0.0,1.0);
		float grain = grit(floor(w*126.0)) - 0.5;
		float forms = grit(floor(w*vec2(4.0,0.64))) - 0.5;
		float hole = length(edge-vec2(0.27,0.23));
		float sand = texture(field,w*2.15).r;
		chip += near*(0.063*grain+0.039*forms+0.139*(sand-0.5));
		NORMAL = normalize(NORMAL + near*vec3((sand-0.5)*0.212,(scale-0.5)*0.147,0.0));
		chip -= 0.26 * (1.0-smoothstep(0.017-pixel,0.026+pixel,hole));
		if (flat_normal.y < 0.5) {
			float stain = grit(vec2(floor(w.x*18.0),floor(coordinate.y)));
			float tracks = texture(field,w*vec2(0.84,0.061)).r;
			chip -= (stain*stain+tracks*tracks*1.98)*pow(max(form.y,0.0),3.0)*0.171;
			chip -= 0.22*(1.0-smoothstep(0.0,0.72,site.y+0.52*bore));
		}
	}
	float base = 1.0-smoothstep(-3.8,0.2,site.y+0.61*bore);
	float contact = flat_normal.y > 0.85 && abs(site.y)<0.015 ? texture(occlusion,(site.xz+vec2(16.0,58.0))/vec2(32.0,64.0)).r : 1.0;
	vec3 dust = mix(vec3(1.0,0.99,0.967),vec3(0.805,0.811,0.73),leak);
	dust = mix(dust,vec3(0.39,0.51,0.43),base);
	ALBEDO = COLOR.rgb * chip * dust * contact;
	ROUGHNESS = mix(0.93,0.58,leak);
	SPECULAR = 0.31;
	if (wet && flat_normal.y > 0.84 && site.y > -0.02) {
		// Damp patches and pools under the lamps along the two quays.
		float along = site.z + ((site.z < -27.0) ? 34.8 : 0.0);
		float falloff = mod(along-0.7+4.335,8.67)-4.335;
		vec2 local = vec2(abs(site.x)-12.78, falloff);
		float lamp = pow(max(0.0,1.0-length(local*vec2(0.19,0.22))),2.0);
		float ripple = sin(site.x*1.6+sin(site.z*1.37))+0.55*sin(site.x*3.1-site.z);
		float wet_patch = smoothstep(0.52,0.57,0.51*vein+0.43*bore+0.055*ripple+0.068*scale);
		ALBEDO *= mix(vec3(0.91,0.93,0.97),vec3(0.51,0.62,0.74), wet_patch);
		EMISSION = vec3(0.65,0.347,0.152)*lamp*chip + vec3(0.014,0.026,0.043)*wet_patch;
		ROUGHNESS = mix(0.68,0.21,wet_patch);
	}
}
