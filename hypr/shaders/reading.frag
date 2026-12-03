#version 300 es
// Reading mode (hypr/scripts/screen-mode.sh reading toggle): a "smart invert" for the whole screen.
// Brightness is inverted but colors keep their hue, so white pages turn dark and links stay blue.
// Pure black/white are avoided: white becomes ~#1c1f24, black text ~#d9dce1.
precision highp float;

in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

void main() {
    vec4 c = texture(tex, v_texcoord);
    float y = dot(c.rgb, vec3(0.299, 0.587, 0.114)); // brightness
    vec3 inv = c.rgb + (1.0 - 2.0 * y);              // brightness flipped, color (c - y) kept
    inv = clamp(inv, 0.0, 1.0);
    fragColor = vec4(mix(vec3(0.11, 0.12, 0.14), vec3(0.85, 0.86, 0.88), inv), c.a);
}
