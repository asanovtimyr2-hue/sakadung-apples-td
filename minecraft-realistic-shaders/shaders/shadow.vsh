#version 330
in vec3 vaPosition;
in vec2 vaUV0;

uniform mat4 modelViewMatrix;
uniform mat4 projectionMatrix;

out vec2 texCoord;

void main() {
    vec4 viewPosition = modelViewMatrix * vec4(vaPosition, 1.0);
    gl_Position = projectionMatrix * viewPosition;
    texCoord = vaUV0;
}
