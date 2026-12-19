#version 330
in vec3 vaPosition;
in vec2 vaUV0;

uniform mat4 modelViewMatrix;
uniform mat4 projectionMatrix;
uniform vec3 modelOffset;

out vec2 texCoord;

void main() {
    vec3 localPosition = vaPosition + modelOffset;
    vec4 viewPosition = modelViewMatrix * vec4(localPosition, 1.0);
    gl_Position = projectionMatrix * viewPosition;
    texCoord = vaUV0;
}
