shader_type canvas_item;
render_mode unshaded, blend_add;
varying vec4 glow_tint;
void vertex() {
 glow_tint = COLOR;
}
void fragment() {
 COLOR = vec4(glow_tint.rgb, glow_tint.a * texture(TEXTURE, UV).a);
}
