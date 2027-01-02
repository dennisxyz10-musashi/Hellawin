shader_type canvas_item;
render_mode blend_premul_alpha, unshaded;
#include "res://addons/reeboo_fx2d/shaders/fx2d_common.gdshaderinc"

void vertex(){ fx_modulate = COLOR; }

void fragment(){
	float h = 1.0 - UV.y;
	float t = fx_time * 2.3;
	float w = 0.12 + 0.78 * h * h;
	float x = (UV.x * 2.0 - 1.0 + 0.075 * sin(h * 5.0 + t * 2.0)) / w;
	float rim = 1.0 - smoothstep(0.82, 1.0, abs(x));
	float fade = smoothstep(0.0, 0.08, h) * (1.0 - smoothstep(0.87, 1.0, h));
	float phase = h * 5.2 - x*x * 0.22 + x * 0.26 - t;
	float strand = abs(fract(phase) - 0.5);
	float light = 1.0 - smoothstep(0.035, 0.18, strand);
	float glint = 1.0 - smoothstep(0.0, 0.038, abs(strand - 0.26));
	float vapor = fx_noise(vec2(x * 0.3 + t, h - t * 0.4));
	float power = 0.24 + light * 0.68 + glint * 0.42 + vapor * 0.14;
	COLOR = fx_out(fx_ramp(1.0 - min(power, 1.0)), rim * fade * min(power, 1.0), color_mid.rgb, rim * fade * 0.22);
}
