in vec4 vertexColor;
in vec2 texCoord;
in vec2 lightCoord;
in vec3 viewPosition;
in vec3 viewNormal;
in vec3 worldPosition;
in vec4 shadowCoord;

uniform sampler2D gtexture;
uniform sampler2D lightmap;
uniform sampler2D shadowtex0;
uniform vec3 shadowLightPosition;
uniform vec3 fogColor;
uniform float fogDensity;
uniform vec3 skyColor;
uniform float frameTimeCounter;
uniform int worldTime;

float hash12(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

float valueNoise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = hash12(i);
    float b = hash12(i + vec2(1.0, 0.0));
    float c = hash12(i + vec2(0.0, 1.0));
    float d = hash12(i + vec2(1.0, 1.0));
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float shadowFactor(vec3 N, vec3 L) {
    if (shadowCoord.w <= 0.0) {
        return 1.0;
    }

    vec3 proj = shadowCoord.xyz / shadowCoord.w;
    proj = proj * 0.5 + 0.5;

    if (proj.z > 1.0 || proj.x < 0.0 || proj.x > 1.0 || proj.y < 0.0 || proj.y > 1.0) {
        return 1.0;
    }

    float bias = max(0.003 * (1.0 - dot(N, L)), 0.0008);
    vec2 texel = 1.0 / vec2(textureSize(shadowtex0, 0));
    float shadow = 0.0;

    for (int x = -1; x <= 1; x++) {
        for (int y = -1; y <= 1; y++) {
            float depth = texture(shadowtex0, proj.xy + vec2(x, y) * texel).r;
            shadow += (proj.z - bias <= depth) ? 1.0 : 0.0;
        }
    }

    return shadow / 9.0;
}

vec3 applyFog(vec3 color) {
    float dist = length(viewPosition);
    float fog = 1.0 - exp(-dist * fogDensity * 0.015);
    return mix(color, fogColor, clamp(fog, 0.0, 1.0));
}

vec3 shadeSurface(vec4 albedo) {
    vec3 N = normalize(viewNormal);
    vec3 L = normalize(shadowLightPosition);
    float NdotL = max(dot(N, L), 0.0);
    float shadow = shadowFactor(N, L);
    vec3 lightmapColor = texture(lightmap, lightCoord).rgb;
    float skyLight = lightmapColor.g;
    float blockLight = lightmapColor.r;

    vec3 ambient = albedo.rgb * mix(vec3(0.06, 0.08, 0.12), vec3(0.32, 0.36, 0.42), skyLight);
    vec3 sun = albedo.rgb * vec3(1.0, 0.92, 0.78) * NdotL * shadow * (0.35 + 0.65 * skyLight);
    vec3 torch = albedo.rgb * vec3(1.0, 0.55, 0.22) * blockLight * 0.45;

    return applyFog(ambient + sun + torch);
}
