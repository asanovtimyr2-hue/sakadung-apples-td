#version 330
in vec3 vaPosition;
in vec4 vaColor;
in vec2 vaUV0;

uniform mat4 modelViewMatrix;
uniform mat4 projectionMatrix;
uniform mat4 textureMatrix;

out vec4 vertexColor;
out vec2 texCoord;
out vec3 viewPosition;

void main() {
    vec4 viewPosition4 = modelViewMatrix * vec4(vaPosition, 1.0);
    viewPosition = viewPosition4.xyz;
    vertexColor = vaColor;
    texCoord = (textureMatrix * vec4(vaUV0, 0.0, 1.0)).xy;
    gl_Position = projectionMatrix * viewPosition4;
}
