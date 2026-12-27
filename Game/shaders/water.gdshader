shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D field : repeat_enable, filter_linear_mipmap;
uniform vec3 sky_tint : source_color;
uniform vec3 deep : source_color = vec3(0.04,0.162,0.22);
uniform vec3 shallow : source_color = vec3(0.158,0.415,0.396);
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
		float rails = texture(field,vec2(x*0.147,y*0.017)).r;
		float spray = texture(field,vec2((x+run*0.01)*0.49,y*0.068)).r;
		float plume = smoothstep(0.24,1.42,run)*0.31 + rails*rails*1.23;
		float froth = smoothstep(0.69,1.0,UV.y)+1.0-smoothstep(0.03,0.25,UV.y+run*0.053);
		base = mix(deep,shallow,0.44+plume*0.49);
		float bubble = salt(floor(vec2(x*19.0,y*1.25)));
		if (fine) {
			plume += 0.33*step(0.86,bubble)*smoothstep(0.3,1.56,run);
			froth += step(0.88,salt(floor(vec2(x*7.0,y*0.34))))*0.17;
		}
		base = mix(base,wash,clamp(froth*0.65+plume*0.46+spray*0.318,0.0,1.0));
	} else {
		vec2 uv = site.xz;
		float roll = sin(uv.y*1.73 - t*1.82 + 0.75*sin(uv.x*1.68 + uv.y*0.49+t));
		float a = sin(uv.x*1.2 + uv.y*4.48 + 1.6*sin(uv.y+uv.x*0.76-t*1.13) - t*2.0);
		float b = sin(uv.y*9.38 + a*1.2 - t*2.45 + uv.x*0.6);
		float wave = roll*0.55 + a*0.27 + b*0.18;
		base = mix(deep,shallow,0.42 + wave*0.43 + 0.12*step(0.23,wave));
		float r1 = texture(field,uv*vec2(0.037,0.36)+t*vec2(0.015,-0.071)).r;
		float r2 = texture(field,uv*vec2(0.203,0.63)-t*vec2(0.043,-0.049)).r;
		float r3 = texture(field,uv*vec2(0.054,0.151)+t*vec2(0.006,0.018)).r;
		float ridge = 0.28*wave + r1*0.44+r2*0.32+r3*0.24;
		float fresnel = pow(1.0-max(0.0,dot(VIEW,NORMAL)),4.2);
		float horizon = smoothstep(0.48,0.93,ridge+fresnel*0.44);
		base = mix(base,mix(deep,shallow,ridge),0.73);
		base = mix(base,sky_tint,horizon*(0.58+0.39*fresnel));
		float sparkle = smoothstep(0.97,1.14,ridge+r2*0.16);
		if (fine) {
			float wake = texture(field,uv*vec2(0.37,1.17)+vec2(0.017*t,-0.071*t)).r;
			sparkle += 0.63*smoothstep(0.61,0.79,wake)*smoothstep(0.53,0.91,ridge);
		}
		base = mix(base,wash,clamp(sparkle,0.0,1.0));
	}
	ALBEDO = base;
}
