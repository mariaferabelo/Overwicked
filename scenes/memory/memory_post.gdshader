shader_type canvas_item;
// Pós-processamento das memórias: brilho (bloom leve), tom de cor, vinheta e granulação de filme.
uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform vec3 tint = vec3(1.0);
uniform float vignette : hint_range(0.0, 1.0) = 0.55;
uniform float grain : hint_range(0.0, 0.2) = 0.05;
uniform float bloom : hint_range(0.0, 1.0) = 0.35;
uniform float time = 0.0;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec3 c = texture(screen_texture, uv).rgb;
	vec3 b = textureLod(screen_texture, uv, 3.0).rgb;
	c += max(b - 0.5, 0.0) * bloom * 1.8;
	c *= tint;
	float d = distance(uv, vec2(0.5, 0.5));
	c *= 1.0 - smoothstep(0.3, 0.85, d) * vignette;
	float n = fract(sin(dot(uv * vec2(1920.0, 1080.0) + vec2(time * 37.0, time * 11.0), vec2(12.9898, 78.233))) * 43758.5453);
	c += (n - 0.5) * grain;
	COLOR = vec4(c, 1.0);
}
