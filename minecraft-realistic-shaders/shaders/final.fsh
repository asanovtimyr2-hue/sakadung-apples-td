#version 330
in vec2 texCoord;

uniform sampler2D colortex0;
uniform float viewWidth;
uniform float viewHeight;
uniform int isEyeInWater;

out vec4 fragColor;

void main() {
    vec2 pixel = 1.0 / vec2(viewWidth, viewHeight);
    vec3 color = texture(colortex0, texCoord).rgb;

    vec3 bloom = vec3(0.0);
    for (int i = 0; i < 8; i++) {
        float angle = float(i) * 0.785398;
        vec2 offset = vec2(cos(angle), sin(angle)) * pixel * 4.0;
        vec3 sampleColor = texture(colortex0, texCoord + offset).rgb;
        bloom += max(sampleColor - vec3(0.75), vec3(0.0));
    }
    color += bloom * 0.035;

    color *= 1.15;
    color = (color * (2.51 * color + 0.03)) / (color * (2.43 * color + 0.59) + 0.14);
    color = pow(max(color, vec3(0.0)), vec3(0.95));

    vec2 uv = texCoord - 0.5;
    float vignette = 1.0 - smoothstep(0.25, 0.85, length(uv));
    color *= mix(0.88, 1.0, vignette);

    if (isEyeInWater == 1) {
        color = mix(color, vec3(0.02, 0.18, 0.22), 0.28);
    }

    fragColor = vec4(color, 1.0);
}
