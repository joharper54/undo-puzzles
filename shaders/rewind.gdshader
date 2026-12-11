shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear;
uniform float strength : hint_range(0.0, 1.0) = 0.0;
uniform float time = 0.0;

void fragment() {
	vec2 uv = SCREEN_UV;
	float wobble = sin(uv.y * 120.0 + time * 16.0) * 0.0032 * strength;
	float tear = smoothstep(0.992, 1.0, fract(sin(floor(uv.y * 180.0) + time) * 43758.5)) * 0.012 * strength;
	vec2 shift = vec2(wobble + tear, 0.0);
	vec2 split = vec2(0.0024 * strength, 0.0);
	float r = texture(screen_texture, uv + shift + split).r;
	float g = texture(screen_texture, uv + shift).g;
	float b = texture(screen_texture, uv + shift - split).b;
	float scan = mix(1.0, 0.88 + 0.12 * sin(uv.y * 540.0 + time * 2.0), strength);
	vec3 col = vec3(r, g, b) * scan;
	float band = smoothstep(0.045, 0.0, abs(fract(uv.y - time * 0.11) - 0.5) - 0.455);
	col += vec3(0.72, 0.95, 0.88) * band * strength * 0.22;
	float vig = smoothstep(0.35, 1.2, length((UV - vec2(0.5)) * vec2(1.15, 1.35)));
	col = mix(col, col * vec3(0.62, 0.72, 0.68), vig * strength * 0.55);
	COLOR = vec4(col, 1.0);
}
