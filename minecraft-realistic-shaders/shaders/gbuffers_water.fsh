#version 330
/* DRAWBUFFERS:0 */
#include "lib/common.fsh"

out vec4 fragColor;

void main() {
    vec4 waterTexture = texture(gtexture, texCoord) * vertexColor;
    if (waterTexture.a < 0.05) {
        discard;
    }

    vec2 p = worldPosition.xz * 0.45;
    float t = frameTimeCounter * 0.55;
    float n1 = valueNoise(p + vec2(t, -t * 0.7));
    float n2 = valueNoise(p * 1.7 + vec2(-t * 0.4, t));

    vec3 N = normalize(viewNormal + vec3(n1 - 0.5, 0.0, n2 - 0.5) * 0.35);
    vec3 V = normalize(-viewPosition);
    vec3 L = normalize(shadowLightPosition);
    float fresnel = pow(1.0 - max(dot(N, V), 0.0), 3.0);
    float shadow = shadowFactor(N, L);

    vec3 deepColor = vec3(0.015, 0.09, 0.12);
    vec3 reflectedSky = skyColor * mix(0.55, 0.85, shadow);
    vec3 color = mix(deepColor, reflectedSky, clamp(fresnel * 0.85 + 0.15, 0.0, 1.0));

    float specular = pow(max(dot(reflect(-L, N), V), 0.0), 96.0);
    color += vec3(1.0, 0.88, 0.65) * specular * shadow * 1.4;

    float foam = smoothstep(0.75, 1.0, valueNoise(p * 3.0 + t)) * 0.08;
    color += foam;

    float alpha = mix(0.48, 0.88, fresnel) * waterTexture.a;
    color = applyFog(color);
    fragColor = vec4(color, alpha);
}
