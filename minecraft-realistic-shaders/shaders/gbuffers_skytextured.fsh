#version 330
/* DRAWBUFFERS:0 */
in vec3 viewDirection;
in vec2 texCoord;

uniform sampler2D gtexture;
uniform vec3 sunPosition;
uniform vec3 skyColor;
uniform int worldTime;

out vec4 fragColor;

void main() {
    vec4 skyTexture = texture(gtexture, texCoord);
    float sunHeight = sin((float(worldTime % 24000) / 24000.0) * 6.2831853);
    float day = smoothstep(-0.15, 0.25, sunHeight);
    vec3 tint = mix(vec3(0.08, 0.10, 0.20), vec3(1.0), day);
    vec3 color = skyTexture.rgb * tint * mix(skyColor, vec3(1.0), 0.35);

    float sunGlow = pow(max(dot(normalize(viewDirection), normalize(sunPosition)), 0.0), 16.0) * day;
    color += vec3(1.0, 0.8, 0.5) * sunGlow * 0.2;

    fragColor = vec4(color, skyTexture.a);
}
