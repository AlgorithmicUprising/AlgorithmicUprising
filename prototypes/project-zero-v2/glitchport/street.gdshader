shader_type spatial;
render_mode cull_disabled;
uniform vec4 tint : source_color = vec4(.24,.31,.35,1.0);
uniform bool terrain_tint = false;
varying vec3 world_pos;
void vertex(){
	world_pos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
}
float hash(vec2 p){
	vec3 q=fract(vec3(p.xyx)*.1031);
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float noise(vec2 p){
	vec2 i=floor(p),f=fract(p);
	vec2 u=f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1.0,0.0)),u.x),
		mix(hash(i+vec2(0.0,1.0)),hash(i+vec2(1.0,1.0)),u.x),u.y);
}
void fragment(){
	vec2 p=world_pos.xz;
	float field=noise(p*.27);
	float breakup=noise(p*2.3);
	float fine=noise(p*34.0);
	float fade=1.0-smoothstep(.025,.09,max(length(dFdx(p)),length(dFdy(p))));
	float stain=smoothstep(.13,.46,field);
	ALBEDO=(terrain_tint?COLOR.rgb:tint.rgb)*(.77+.24*stain+.09*breakup+.13*fine*fade);
	ROUGHNESS=.75+.22*breakup;
}
