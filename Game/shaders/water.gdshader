shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec3 deep : source_color = vec3(0.038,0.46,0.518);
uniform vec3 shallow : source_color = vec3(0.132,0.766,0.712);
uniform vec3 wash : source_color = vec3(0.834,0.995,0.912);
uniform float seconds = 0.0;
uniform bool cascade = false;
uniform bool fine = true;
varying vec3 site;

float salt(vec2 p) {
	vec3 v = fract(vec3(p.xyx)*vec3(0.1031,0.1030,0.0973));
	v += dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}

void vertex() {
	site = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
}

void fragment() {
	float t = seconds;
	vec3 base = deep;
	if (cascade) {
		float x = (site.x+site.z)*1.6;
		float y = site.y + t*8.6;
		float run = sin(x*2.7+sin(y*0.82)) + 0.66*sin(x*5.2-y*0.34);
		float plume = smoothstep(0.24,1.42,run);
		float froth = smoothstep(0.69,1.0,UV.y)+1.0-smoothstep(0.03,0.25,UV.y+run*0.053);
		base = mix(deep,shallow,0.44+plume*0.49);
		float bubble = salt(floor(vec2(x*19.0,y*1.25)));
		if (fine) {
			plume += 0.33*step(0.86,bubble)*smoothstep(0.3,1.56,run);
			froth += step(0.88,salt(floor(vec2(x*7.0,y*0.34))))*0.17;
		}
		base = mix(base,wash,clamp(froth+plume*0.44,0.0,1.0));
	} else {
		vec2 uv = site.xz;
		float roll = sin(uv.y*1.73 - t*1.82 + 0.75*sin(uv.x*1.68 + uv.y*0.49+t));
		float a = sin(uv.x*1.2 + uv.y*4.48 + 1.6*sin(uv.y+uv.x*0.76-t*1.13) - t*2.0);
		float b = sin(uv.y*9.38 + a*1.2 - t*2.45 + uv.x*0.6);
		float wave = roll*0.55 + a*0.27 + b*0.18;
		base = mix(deep,shallow,0.42 + wave*0.43 + 0.12*step(0.23,wave));
		float sparkle = smoothstep(0.78,0.92,wave);
		if (fine) {
			sparkle += 0.51*step(0.874,salt(floor(uv*vec2(1.9,10.45)+t)))*step(0.4,wave);
		}
		base = mix(base,wash,clamp(sparkle,0.0,1.0));
	}
	ALBEDO = base;
}
