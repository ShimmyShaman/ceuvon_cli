#version 450

#include "phong.glsl"

layout(location = 0) in vec3 v_color;
layout(location = 1) in vec3 v_normal;
layout(location = 2) in vec3 v_world_pos;

layout(location = 0) out vec4 out_color;

layout(set = 3, binding = 0) uniform FragUniforms {
	vec4 camera_pos;
	vec4 light_dir;
	vec4 light_color;
	float ambient;
	float shininess;
	float specular;
	float pad;
	vec4 tint;
};

void main() {
	vec3 albedo = v_color * tint.rgb;
	vec3 color = phong(albedo, v_normal, v_world_pos, camera_pos.xyz, light_dir.xyz, light_color.xyz, ambient, shininess, specular);
	out_color = vec4(color, 1.0);
}
