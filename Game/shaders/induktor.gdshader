shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
uniform sampler2D field : repeat_enable, filter_linear_mipmap;
varying vec3 local;
varying vec3 axis;
uniform float heat = 0.0;
uniform float return_power = 0.0;
uniform float spark = 0.0;
uniform float snug = 1.0;
uniform int kit = -1;
uniform bool spool = false;
uniform float line_status = 0.0;
varying vec3 normal_view;

void vertex() {
	local = VERTEX;
	axis = abs(NORMAL);
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX,1.0);
	normal_view = (MODELVIEW_MATRIX * vec4(NORMAL,0.0)).xyz;
	vec4 clip = PROJECTION_MATRIX * view;
	// Fixed lens on the tool. A user FOV change affects only the world.
	clip.xy *= 1.46 / abs(PROJECTION_MATRIX[1][1]) * snug;
	clip.z = mix(clip.z,clip.w,0.982);
	POSITION = clip;
}

void fragment() {
	vec3 paint = COLOR.rgb;
	if (OUTPUT_IS_SRGB) {
		paint = pow(max(paint,vec3(0.0)),vec3(0.45455));
	}
	if (kit >= 0) {
		float orange = smoothstep(0.61,0.85,paint.r) * (1.0-step(0.6,paint.g));
		vec3 trim = kit == 0 ? vec3(0.112,0.543,0.673) : vec3(0.939,0.556,0.108);
		paint = mix(paint,trim,orange);
	}
	vec2 p = axis.y > 0.66 ? local.xz : vec2(axis.x > 0.66 ? local.z : local.x,local.y);
	float age = texture(field,p*1.72).r;
	float polish = texture(field,p*vec2(3.21,12.23)).r;
	float abrasion = texture(field,p*13.4).r;
	float chip = smoothstep(0.71,0.93,polish*0.53 + age*0.37 + abrasion*0.41);
	float steel = 1.0-smoothstep(0.31,0.68,paint.r);
	float cloth = smoothstep(0.12,0.27,abs(local.x));
	float weave = sin(p.x*2217.0 + sin(p.y*1840.0))*sin(p.y*1786.0);
	vec3 n = normalize(normal_view+vec3((polish-0.5)*0.141,(abrasion-0.5)*0.109,0.0));
	vec3 key = normalize(vec3(-0.68,0.86,0.45));
	float light = max(0.0,dot(n,key));
	float edge = pow(1.0-clamp(dot(n,VIEW),0.0,1.0),3.0);
	vec3 sun = vec3(1.0,0.914,0.762)*light*0.67;
	vec3 fill = vec3(0.46,0.562,0.645)+vec3(0.148,0.18,0.183)*max(n.y,0.0);
	float ceramic = 1.0 - smoothstep(0.6,0.89,paint.r);
	float sheen = pow(max(0.0,dot(n,normalize(key+VIEW))),18.0);
	vec3 dirt = paint*(0.59+age*0.31+abrasion*0.19+cloth*weave*0.094);
	dirt = mix(dirt,vec3(0.241,0.211,0.18),chip*(0.81-0.5*cloth));
	vec3 finish = dirt*(fill+sun)+vec3(0.86,0.79,0.75)*sheen*(0.24+0.29*steel);
	finish += vec3(0.116,0.086,0.063) * smoothstep(0.58,0.95,dot(n,normalize(vec3(0.37,0.86,0.17)))) * polish;
	finish += edge * mix(vec3(0.105,0.162,0.154),vec3(0.23,0.88,0.812),return_power);
	finish += vec3(0.018,0.032,0.047) * ceramic;
	float filament = step(0.55,paint.g) * step(paint.r + 0.17,paint.g);
	finish += vec3(0.047,0.028,0.009)*pow(max(0.0,dot(n,normalize(vec3(-0.15,0.947,0.56)))),31.0);
	finish = mix(finish,mix(vec3(0.24,0.965,0.888),vec3(1.0,0.33,0.074),smoothstep(0.68,1.0,heat)),filament);
	finish += vec3(0.28,0.876,0.764)*spark*0.19;
	if (kit >= 0) {
		finish *= vec3(0.68,0.74,0.9);
		finish += vec3(0.10,0.09,0.05)*max(0.0,n.y);
		finish += vec3(0.1,0.31,0.31)*edge*0.64;
	}
	// Static stops on the receiver live at the -287 mm section. The needle
	// sweeps clockwise from the left stop to the right as the rifle heats.
	float radius = length(vec2(local.x,local.y+0.012));
	if (local.z > -0.289 && local.z < -0.285 && radius > 0.041 && radius < 0.061) {
		finish = vec3(0.625,0.934,0.826);
		if (local.x>0.0 && local.y<0.014) {
			finish = local.y < -0.015 ? vec3(1.0,0.273,0.087) : vec3(1.0,0.739,0.198);
		}
	}
	// The V-9 uses oiled brass, petrol enamel and worn leather. Its line
	// indicator is optically separate from the mechanical temperature dial.
	if (spool) {
		float gold = smoothstep(0.13,0.36,paint.r-paint.b)*smoothstep(0.31,0.64,paint.g);
		float enamel = smoothstep(0.10,0.24,paint.g-paint.r);
		vec3 rim = reflect(-VIEW,n);
		vec3 cut = vec3(1.0,0.74,0.41)*pow(max(0.0,dot(n,normalize(vec3(-0.15,0.91,0.43)))),24.0);
		float slit = pow(max(0.0,dot(rim,normalize(vec3(0.62,0.18,-0.73)))),17.0);
		vec3 sky = vec3(0.66,0.86,0.98)*slit;
		finish += (gold*0.57+enamel*0.31)*(cut+sky);
		finish += vec3(0.06,0.049,0.035)*smoothstep(0.37,0.92,n.y);
		// A separate return window under the main dial counts up to five.
		if (local.z > -0.285 && local.y < -0.106 && local.y > -0.128 && abs(local.x)<0.059 && filament>0.5) {
			float shutter = clamp(floor(2.5+local.x/0.023),0.0,4.0);
			float ready = 1.0-step(0.006 + 0.145*(4.0-shutter),line_status);
			vec3 flag = line_status>0.0 ? vec3(1.0,0.541,0.089) : vec3(0.323,0.911,0.853);
			finish = mix(vec3(0.192,0.166,0.113),flag,ready);
		}
		if (local.z > -0.472 && local.z < -0.382 && local.y>0.076 && filament>0.5) {
			finish = line_status>0.03 ? vec3(1.0,0.51,0.08):vec3(0.34,1.0,0.882);
		}
		if (local.z < -0.289 && local.z > -0.296 && local.y < 0.067 && abs(local.x)<0.075) {
			finish = mix(paint*1.04,vec3(0.67,1.0,0.86),filament);
		}
	}
	ALBEDO = finish;
}
