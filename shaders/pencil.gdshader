// The pencil look. Every line is redrawn a few times a second and never lands in
// quite the same place. Guilt makes that worse: the lines double, then tear.
// With amp at 0 the drawing is completely still.
shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform float guilt : hint_range(0.0, 1.0) = 0.0;
uniform float numb : hint_range(0.0, 1.0) = 0.0;
uniform float cover : hint_range(0.0, 1.0) = 0.0;
uniform float blur : hint_range(0.0, 1.0) = 0.0;
uniform float seed = 1.0;      // a new number for every redraw
uniform float amp = 0.0;       // how far a line may land from its place
uniform float fray : hint_range(0.0, 1.0) = 0.0;    // double lines, then tearing

float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1.0, 0.0)), f.x), mix(h(i + vec2(0.0, 1.0)), h(i + vec2(1.0, 1.0)), f.x), f.y);
}
vec2 wob(vec2 uv, float s) {
	vec2 p = uv * vec2(26.0, 15.0) + s;
	return vec2(n(p) - 0.5, n(p + 17.3) - 0.5);
}
void fragment() {
	vec2 uv = SCREEN_UV;

	// Tearing: a few rows of the paper slip sideways.
	float row = floor(uv.y * 60.0);
	float tear = step(0.97, h(vec2(row, seed))) * smoothstep(0.6, 1.0, fray);
	uv.x += (h(vec2(seed, row)) - 0.5) * 0.04 * tear;

	// Line boil, and the ghost of the last drawing under this one.
	vec3 c = texture(screen_tex, uv + wob(uv, seed) * amp).rgb;
	float ghost = smoothstep(0.35, 1.0, fray);
	if (ghost > 0.0) {
		vec3 gh = texture(screen_tex, uv + wob(uv, seed + 5.1) * amp * 2.2 + vec2(0.003, -0.002) * fray).rgb;
		c = mix(c, max(c, gh), ghost * 0.55);
	}

	// The drug: a soft focus without moving the camera.
	// It comes in from the edges, and reaches the middle last.
	float from_middle = clamp(length((uv - 0.5) * vec2(1.3, 1.0)) / 0.8, 0.0, 1.0);
	float drug = clamp(blur * 1.5 - (1.0 - from_middle) * 0.5, 0.0, 1.0);
	if (drug > 0.004) {
		vec3 sum = c;
		for (int i = 1; i < 25; i++) {
			float a = float(i) * 2.39996;
			float r = sqrt(float(i) / 24.0) * 0.006 * drug;
			sum += texture(screen_tex, uv + vec2(cos(a), sin(a) * 1.78) * r).rgb;
		}
		c = mix(c, sum / 25.0 * (1.0 + 0.5 * drug), min(1.0, drug * 4.0));
	}

	// Graphite creeping in from the edges.
	float e = length((uv - 0.5) * vec2(1.3, 1.0));
	float creep = smoothstep(0.78 - guilt * 0.36, 0.98 - guilt * 0.27, e + (n(uv * 9.0) - 0.5) * 0.15 * guilt);
	c *= 1.0 - creep * 0.68 * guilt;

	// Static paper grain.
	float gr = h(SCREEN_UV * vec2(1280.0, 720.0));
	c *= 0.9 + 0.16 * gr;

	// Grey, then flat and lifeless when numb. The one warm colour is spared.
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	float warm = smoothstep(0.12, 0.34, max(c.r, max(c.g, c.b)) - min(c.r, min(c.g, c.b)));
	c = mix(c, vec3(l), mix(0.5, 0.0, warm) * (1.0 - numb) + numb);
	c = mix(c, vec3(l * 0.7 + 0.08), numb * 0.5);

	// Vignette.
	float vg = smoothstep(0.95, 0.35, length((uv - 0.5) * vec2(1.2, 1.0)));
	c *= 0.55 + 0.45 * vg;

	// Eye-cover blinkers (used in Brandon's part).
	float hw = 0.5 - (0.17 + (1.0 - cover) * 0.45);
	float side = smoothstep(hw, hw + 0.06, abs(uv.x - 0.5) + n(vec2(uv.y * 6.0, 1.0)) * 0.02);
	float top = smoothstep(0.36, 0.26, uv.y) * cover;
	c *= 1.0 - 0.94 * clamp(side * cover + top, 0.0, 1.0);

	COLOR = vec4(c, 1.0);
}
