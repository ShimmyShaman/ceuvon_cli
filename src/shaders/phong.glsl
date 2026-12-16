vec3 phong(vec3 albedo, vec3 normal, vec3 world_pos, vec3 camera_pos, vec3 light_dir, vec3 light_color, float ambient, float shininess, float specular_strength) {
	vec3 N = normalize(normal);
	vec3 L = normalize(light_dir);
	vec3 V = normalize(camera_pos - world_pos);
	float ndotl = max(dot(N, L), 0.0);
	float spec = 0.0;
	if (ndotl > 0.0) {
		vec3 R = reflect(-L, N);
		spec = pow(max(dot(R, V), 0.0), shininess);
	}
	return albedo * ambient + albedo * light_color * ndotl + light_color * spec * specular_strength;
}
