#version 330
/* DRAWBUFFERS:0 */
in vec4 vertexColor;
in vec2 texCoord;
in vec3 viewPosition;

uniform sampler2D gtexture;
uniform vec3 skyColor;
uniform vec3 fogColor;
uniform float fogDensity;
uniform float frameTimeCounter;

out vec4 fragColor;

void main() {
    vec2 uv = texCoord + vec2(frameTimeCounter * 0.003, 0.0);
    vec4 cloud = texture(gtexture, uv) * vertexColor;
    if (cloud.a < 0.05) {
        discard;
    }

    float daylight = clamp(skyColor.g * 1.5, 0.0, 1.0);
    vec3 tint = mix(vec3(0.25, 0.28, 0.35), vec3(1.0), daylight);
    vec3 color = cloud.rgb * tint;

    float fog = 1.0 - exp(-length(viewPosition) * fogDensity * 0.01);
    color = mix(color, fogColor, clamp(fog, 0.0, 1.0));
    fragColor = vec4(color, cloud.a * 0.75);
}
