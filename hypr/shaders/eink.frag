#version 300 es
// ~/.config/hypr/shaders/eink.frag — soft e-ink style greyscale (Super+Shift+D)
// Same cost class as mono.frag: one texture read + a few multiply-adds per pixel,
// no time uniform, so nothing animates and idle frames stay at zero.
precision mediump float;

in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

const float BLACK = 0.086;  // darkest output  ≈ #161616 (charcoal, not pure black)
const float WHITE = 0.847;  // brightest output ≈ #d8d8d8 (soft paper grey, not pure white)
const float CURVE = 0.35;   // 0 = linear; higher lifts shadows and rolls off highlights

void main() {
    vec4 c = texture(tex, v_texcoord);
    float y = dot(c.rgb, vec3(0.2126, 0.7152, 0.0722));  // luminance, as in mono.frag
    y = mix(y, y * (2.0 - y), CURVE);                      // gentle ease-out tone curve
    fragColor = vec4(vec3(mix(BLACK, WHITE, y)), c.a);     // squeeze into the soft range
}
