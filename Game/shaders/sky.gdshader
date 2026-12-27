shader_type sky;
render_mode use_half_res_pass;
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
	if (night) {
		vec2 coord = EYEDIR.xz / (0.32 + abs(EYEDIR.y)) * 210.0;
		vec2 pixel = floor(coord);
		float seed = fract(sin(dot(mod(pixel,312.0),vec2(42.7,13.2))) * 827.341);
		float spark = (1.0-smoothstep(0.015,0.171,length(fract(coord)-vec2(0.5)))) * step(0.987,seed);
		sky_color += vec3(0.77,0.73,0.63)*spark*smoothstep(0.04,0.51,h);
	}
	COLOR = mix(sky_color,vec3(1.0,0.968,0.82),smoothstep(0.9988,0.9993,d));
}
