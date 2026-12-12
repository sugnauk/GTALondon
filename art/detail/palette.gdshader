shader_type spatial;
render_mode specular_schlick_ggx;
uniform vec4 dye : source_color = vec4(1.);
uniform vec4 complexion : source_color = vec4(1.);
uniform vec4 hair : source_color = vec4(1.);
uniform vec4 accent : source_color = vec4(1.);
uniform float window_light = 1.0;
uniform float finish = 0.78;

// Blender writes the palette channel once per flat face, in tenths of U.
void fragment() {
	int tag = int(round(UV.x * 10.0));
	vec3 surface = COLOR.rgb;
	if (OUTPUT_IS_SRGB) {
		surface = pow(max(surface,vec3(0.0)),vec3(0.454545));
	}
	if (tag == 1) surface *= dye.rgb;
	if (tag == 2) surface *= complexion.rgb;
	if (tag == 3) surface *= hair.rgb;
	if (tag == 4) surface *= accent.rgb;
	if (tag == 5) EMISSION = surface * 0.68;
	if (tag == 6) surface *= window_light;
	ROUGHNESS = tag == 6 ? 0.16 : finish;
	ALBEDO = surface;
}
