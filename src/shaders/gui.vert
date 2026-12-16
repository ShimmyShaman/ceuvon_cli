#version 450

layout(location = 0) in vec2 a_position;
layout(location = 1) in vec4 a_color;

layout(location = 0) out vec4 v_color;

layout(set = 1, binding = 0) uniform GuiUniforms {
	vec4 screen;
};

void main() {
	vec2 ndc = vec2(
		(a_position.x / screen.x) * 2.0 - 1.0,
		1.0 - (a_position.y / screen.y) * 2.0
	);
	gl_Position = vec4(ndc, 0.0, 1.0);
	v_color = a_color;
}
