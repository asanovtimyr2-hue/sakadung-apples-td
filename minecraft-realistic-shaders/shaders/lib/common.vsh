in vec3 vaPosition;
in vec4 vaColor;
in vec2 vaUV0;
in ivec2 vaUV2;
in vec3 vaNormal;

uniform mat4 modelViewMatrix;
uniform mat4 gbufferModelViewInverse;
uniform mat4 projectionMatrix;
uniform mat3 normalMatrix;
uniform mat4 textureMatrix;
uniform mat4 shadowProjection;
uniform mat4 shadowModelView;
uniform vec3 modelOffset;

out vec4 vertexColor;
out vec2 texCoord;
out vec2 lightCoord;
out vec3 viewPosition;
out vec3 viewNormal;
out vec3 worldPosition;
out vec4 shadowCoord;

const mat4 LIGHTMAP_MATRIX = mat4(
    vec4(0.00390625, 0.0, 0.0, 0.0),
    vec4(0.0, 0.00390625, 0.0, 0.0),
    vec4(0.0, 0.0, 0.00390625, 0.0),
    vec4(0.03125, 0.03125, 0.03125, 1.0)
);

void main() {
    vec3 localPosition = vaPosition;
    #ifdef TERRAIN
    localPosition += modelOffset;
    #endif

    vec4 viewPosition4 = modelViewMatrix * vec4(localPosition, 1.0);
    viewPosition = viewPosition4.xyz;
    viewNormal = normalize(normalMatrix * vaNormal);
    vertexColor = vaColor;
    texCoord = (textureMatrix * vec4(vaUV0, 0.0, 1.0)).xy;
    lightCoord = (LIGHTMAP_MATRIX * vec4(vec2(vaUV2), 0.0, 1.0)).xy;

    #ifndef SHADOW_PASS
    vec4 worldPosition4 = gbufferModelViewInverse * viewPosition4;
    worldPosition = worldPosition4.xyz;
    shadowCoord = shadowProjection * shadowModelView * vec4(worldPosition, 1.0);
    #endif

    gl_Position = projectionMatrix * viewPosition4;
}
