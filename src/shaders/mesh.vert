#version 450

layout(location = 0) in vec3 a_position;
layout(location = 1) in vec3 a_normal;
layout(location = 2) in vec3 a_color;

layout(location = 0) out vec3 v_color;
layout(location = 1) out vec3 v_normal;
layout(location = 2) out vec3 v_world_pos;

layout(set = 1, binding = 0) uniform VertUniforms {
	mat4 view_proj;
	mat4 model;
};

void main() {
	vec4 world_pos = model * vec4(a_position, 1.0);
	gl_Position = view_proj * world_pos;
	v_world_pos = world_pos.xyz;
	// Primitives are scaled non-uniformly (flat pyramid, thin pillar, squat enemy).
	// The inverse-transpose keeps those normals perpendicular to the faces.
	v_normal = transpose(inverse(mat3(model))) * a_normal;
	v_color = a_color;
}
