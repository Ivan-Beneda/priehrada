shader_type spatial;
render_mode specular_schlick_ggx;
uniform sampler2D field : repeat_enable, filter_linear_mipmap;
uniform int grain = 0; // 0 riveted steel, 1 bonded brick, 2 traction plate, 3 lime, 4 oak
uniform bool fine = true;
varying vec3 local;
varying vec3 axis;
varying float height;

void vertex() {
	local = VERTEX;
	axis = abs(NORMAL);
	height = (MODEL_MATRIX*vec4(VERTEX,1.0)).y;
}

float brick_noise(vec2 tile) {
	vec2 cell = fract(tile * vec2(0.1967,0.317));
	return fract(dot(cell,cell.yx+0.279)*13.01);
}

void fragment() {
	vec2 p = axis.y>0.67?local.xz:vec2(axis.x>0.63?local.z:local.x,local.y);
	vec3 pigment = COLOR.rgb;
	float mass = texture(field, p*0.152 + 0.27).r;
	float drip = texture(field, p*vec2(0.483,0.053)).r;
	float grit = texture(field, p*1.44).r;
	float tide = mix(-3.172,30.72,step(23.0,height));
	float soaked = 1.0-smoothstep(tide-0.89,tide+1.01,height+0.58*drip);
	float age = smoothstep(0.524,0.966,drip*0.513+mass*0.474+grit*0.199);
	float polish = 0.0;
	float rough = 0.55;
	float ridge = 0.0;
	float bevel = 0.0;
	vec3 stain = vec3(0.157,0.082,0.046);
	vec3 stamped = pigment;
	if (fine) {
		vec2 pixel = max(fwidth(UV),vec2(0.00001));
		vec2 border = min(UV,1.0-UV)/pixel;
		bevel = (1.0-smoothstep(0.0,1.1,min(border.x,border.y))) * step(0.01,dot(UV,UV));
	}
	if (grain==1) {
		vec2 v = p/vec2(0.615,0.256);
		v.x += 0.5*mod(floor(v.y),2.0);
		v += (grit-0.5)*0.026;
		vec2 edge = abs(fract(v)-0.5);
		float joint = 1.0-smoothstep(0.018,0.057,min((0.5-edge.x)*2.34,0.5-edge.y));
		joint *= 1.0-smoothstep(0.058,0.22,length(fwidth(v)));
		float band = brick_noise(floor(v));
		stamped = pigment*(0.829+0.187*band)+vec3(0.036,0.026,0.017);
		stamped = mix(stamped,vec3(0.538,0.481,0.384),joint*0.69);
		ridge = -joint*0.31;
		rough = 0.798;
	} else if (grain==4) {
		float plank = texture(field,p*vec2(0.098,1.58)).r;
		float fibre = cos(p.y*146.4 + (mass+plank)*8.57);
		stamped = pigment * (0.636+plank*0.45+fibre*0.049+grit*0.224);
		rough = 0.568;
		ridge = 0.087*fibre;
	} else if (grain!=3) {
		float scratch = smoothstep(0.578,0.874,texture(field,p*vec2(0.698,4.981)).r+bevel*0.23);
		float patina = smoothstep(0.568,0.894,age+soaked*0.49);
		stamped = mix(pigment,vec3(0.32,0.371,0.363),scratch*0.572);
		stamped = mix(stamped,stain*1.54,patina*0.39);
		polish = clamp(0.13+scratch*0.578+bevel*0.267-patina*0.217,0.0,0.84);
		rough = 0.37+0.286*age-0.164*bevel;
		if (grain==2 && axis.y>0.67 && fine) {
			vec2 knot = p*5.73;
			float parity = mod(floor(knot.x)+floor(knot.y),2.0);
			vec2 a = fract(knot)-0.5;
			vec2 v = vec2(a.x+a.y,a.x-a.y);
			vec2 mark = mix(v.xy,v.yx,parity);
			float edge = 1.0-smoothstep(0.104,0.174,length(mark*vec2(0.259,1.0)));
			ridge = edge * (1.0-smoothstep(0.054,0.313,length(fwidth(knot))));
			float pooling = smoothstep(0.628,0.767,mass+drip*0.22);
			stamped += vec3(0.123,0.119,0.089)*ridge;
			rough = mix(rough,0.212+0.26*grit,pooling);
			stamped *= 1.0-0.307*pooling;
		}
	} else {
		rough = 0.697;
		stamped += vec3(0.081,0.10,0.103)*smoothstep(0.48,0.79,drip);
	}
	float heightmap = ridge*0.36+grit*0.217+mass*0.095;
	if (fine) {
		NORMAL = normalize(NORMAL + vec3(-dFdx(heightmap),dFdy(heightmap),0.0));
	}
	ALBEDO = stamped*(0.812+0.25*grit-0.221*age-0.162*soaked) + vec3(0.094,0.077,0.059)*bevel;
	ROUGHNESS = clamp(rough,0.18,0.96);
	METALLIC = polish;
	SPECULAR = 0.413;
}
