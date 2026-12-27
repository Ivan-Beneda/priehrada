shader_type sky;
uniform sampler2D field : repeat_enable, filter_linear_mipmap;
uniform vec3 zenith : source_color = vec3(0.145,0.485,0.720);
uniform vec3 low : source_color = vec3(0.90,0.94,0.884);
uniform vec3 high : source_color = vec3(0.99,0.956,0.836);
uniform bool night = false;
uniform vec3 sun = vec3(-0.49,0.46,-0.74);

void sky() {
	float h = max(0.0, EYEDIR.y);
	float d = max(dot(EYEDIR,normalize(sun)),0.0);
	vec3 sky_color = mix(low,zenith,smoothstep(-0.07,0.72,h));
	sky_color = mix(sky_color,high,0.27*pow(d,6.0)+0.48*pow(d,88.0));
	// Height-projected stratus. Rebuild the sky radiance only on a sector
	// change, never every frame. Radiance also tints the rough steelwork.
	vec2 p = EYEDIR.xz / (0.117 + h);
	vec2 uv = p*0.151+vec2(sun.x*0.18, sun.z*0.11);
	float macro = texture(field,uv*vec2(0.44,0.87)).r;
	float billow = texture(field,uv+macro*0.13).r;
	float mist = texture(field,uv*3.7).r;
	float base = macro*0.58+billow*0.39+mist*0.17;
	float cloud = smoothstep(0.512,0.68,base)*smoothstep(0.0,0.22,h);
	float lit = clamp(billow*1.1 + 0.56*mist - 0.27*macro,0.0,1.0);
	vec3 overcast = mix(zenith*0.77+low*0.21, high*0.56+low*0.47,lit);
	if (night) {
		overcast = mix(zenith*0.72,low*0.61+zenith*0.23,lit);
	}
	sky_color = mix(sky_color,overcast,cloud*0.88);
	sky_color += high*pow(d,29.0)*0.14*(1.0-cloud);
	if (night) {
		vec2 coord = EYEDIR.xz / (0.32 + abs(EYEDIR.y)) * 210.0;
		vec2 pixel = floor(coord);
		float seed = fract(sin(dot(mod(pixel,312.0),vec2(42.7,13.2))) * 827.341);
		float spark = (1.0-smoothstep(0.015,0.171,length(fract(coord)-vec2(0.5)))) * step(0.987,seed);
		sky_color += vec3(0.77,0.73,0.63)*spark*smoothstep(0.04,0.51,h)*(1.0-cloud*0.78);
	}
	COLOR = mix(sky_color,vec3(1.0,0.968,0.82),smoothstep(0.9988,0.9993,d));
}
