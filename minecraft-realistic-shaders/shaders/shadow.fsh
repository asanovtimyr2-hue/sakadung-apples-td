#version 330
/* DRAWBUFFERS:0 */
in vec2 texCoord;

uniform sampler2D gtexture;

out vec4 fragColor;

void main() {
    vec4 tex = texture(gtexture, texCoord);
    if (tex.a < 0.5) {
        discard;
    }
    fragColor = vec4(1.0);
}
