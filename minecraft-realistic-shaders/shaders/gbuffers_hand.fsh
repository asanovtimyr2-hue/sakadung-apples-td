#version 330
/* DRAWBUFFERS:0 */
#include "lib/common.fsh"

out vec4 fragColor;

void main() {
    vec4 albedo = texture(gtexture, texCoord) * vertexColor;
    if (albedo.a < 0.1) {
        discard;
    }
    fragColor = vec4(shadeSurface(albedo), albedo.a);
}
