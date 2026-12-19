#version 330
in vec3 vaPosition;
in vec2 vaUV0;

uniform mat4 modelViewMatrix;
uniform mat4 projectionMatrix;
uniform mat4 textureMatrix;

out vec3 viewDirection;
out vec2 texCoord;

void main() {
    vec4 viewPosition = modelViewMatrix * vec4(vaPosition, 1.0);
    viewDirection = normalize(viewPosition.xyz);
    texCoord = (textureMatrix * vec4(vaUV0, 0.0, 1.0)).xy;
    gl_Position = projectionMatrix * viewPosition;
}
