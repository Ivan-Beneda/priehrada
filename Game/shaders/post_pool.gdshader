shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D field : repeat_enable, filter_linear_mipmap;
uniform bool fine = true;
uniform float seconds = 0.0;
uniform vec3 sun = vec3(-0.49,0.41,-0.75);
uniform vec3 bow = vec3(-999.0,0.0,0.0);
uniform vec3 tow = vec3(-999.0,0.0,0.0);
uniform vec2 motion = vec2(0.0);
uniform vec3 sky : source_color = vec3(0.78,0.866,0.89);
varying vec3 site;

// Analytic slopes at several frequencies. The near band pushes highlights
// without subdividing a mesh or depending on real-time screen reflections.
vec2 crest(vec2 pos, vec2 heading, float pitch, float speed, float weight) {
	float phase = dot(pos,heading)*pitch+seconds*speed;
	return weight*heading*cos(phase);
}

float trail(vec3 point, vec3 centre, float force) {
	vec3 d = point-centre;
	float fall = smoothstep(0.0,8.0,abs(d.z));
	float side = 1.31+max(d.z,0.0)*0.314;
	float stripe = 1.0-smoothstep(0.06,0.49+fall,abs(abs(d.x)-side));
	float fade = (1.0-smoothstep(3.2,12.0,abs(d.z)))*smoothstep(-2.87,-1.47,d.z);
	return stripe*fade*force*(1.0-step(2.4,abs(d.y)));
}

void vertex() {
	site = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
}

void fragment() {
	vec2 p = site.xz;
	float t = seconds;
	vec3 ray = normalize(CAMERA_POSITION_WORLD-site);
	float wind = texture(field,p*0.047+vec2(-0.0043,0.0015)*t).r;
	vec2 waves = crest(p,vec2(0.23,-0.973),1.81,-1.62,0.039);
	waves += crest(p,vec2(-0.941,0.339),3.49,1.14,0.023);
	waves += crest(p,vec2(0.418,0.91),6.23,1.81,0.026);
	float small = texture(field,p*vec2(0.371,0.922)+vec2(0.094,-0.17)*t+waves).r;
	float large = texture(field,p*vec2(0.166,0.409)+vec2(0.043,0.038)*t-waves).r;
	if (fine) {
		waves += crest(p,vec2(-0.21,0.978),13.1,-3.17,0.017);
		waves += crest(p,vec2(0.837,0.547),19.7,-3.73,0.011);
	}
	waves += vec2(small-0.5,large-0.5)*0.294;
	vec3 normal = normalize(vec3(waves.x,1.0,waves.y));
	vec3 reflected = reflect(-ray,normal);
	float fresnel = 0.047+0.953*pow(1.0-max(0.0,dot(normal,ray)),4.2);
	vec3 teal = mix(vec3(0.039,0.179,0.224),vec3(0.097,0.421,0.442),wind);
	teal += vec3(0.074,0.162,0.147)*large;
	vec3 clouds = mix(sky,vec3(0.149,0.405,0.553),smoothstep(0.03,0.86,reflected.y));
	clouds += vec3(0.31,0.157,0.053)*pow(max(0.0,dot(reflected,sun)),6.0);
	float crest_glow = pow(max(0.0,dot(reflected,sun)),247.0);
	float streak = pow(max(0.0,dot(reflected,sun)),34.0);
	vec3 pool = mix(teal,clouds,fresnel*0.91);
	pool += vec3(1.0,0.823,0.52)*(crest_glow*1.72+streak*0.274);
	float wake = max(trail(site,bow,motion.x),trail(site,tow,motion.y));
	// Foam along each concrete return, silhouettes at the twin hydraulic piers.
	float wall = min(abs(abs(site.x)-17.75),abs(site.z+96.62));
	float foam = 1.0-smoothstep(0.081,0.981,wall+small-0.49);
	float froth = smoothstep(0.501,0.744,small*0.77+large*0.48+wake*0.25);
	pool = mix(pool,vec3(0.76,0.926,0.871),max(foam,wake)*froth*0.86);
	float edge = smoothstep(0.24,0.91,small*large);
	ALBEDO = pool+edge*vec3(0.164,0.37,0.372);
}
