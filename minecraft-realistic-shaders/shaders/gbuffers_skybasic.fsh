#version 330
/* DRAWBUFFERS:0 */
in vec3 viewDirection;

uniform vec3 sunPosition;
uniform vec3 skyColor;
uniform int worldTime;

out vec4 fragColor;

float hash31(vec3 p) {
    p = fract(p * 0.1031);
    p += dot(p, p.yzx + 33.33);
    return fract((p.x + p.y) * p.z);
}

void main() {
    vec3 dir = normalize(viewDirection);
    float height = clamp(dir.y * 0.5 + 0.5, 0.0, 1.0);
    float sunHeight = sin((float(worldTime % 24000) / 24000.0) * 6.2831853);
    float day = smoothstep(-0.15, 0.25, sunHeight);

    vec3 dayHorizon = vec3(0.62, 0.76, 0.95);
    vec3 dayZenith = vec3(0.16, 0.38, 0.82);
    vec3 nightHorizon = vec3(0.025, 0.035, 0.08);
    vec3 nightZenith = vec3(0.004, 0.008, 0.025);

    vec3 horizon = mix(nightHorizon, dayHorizon, day);
    vec3 zenith = mix(nightZenith, dayZenith, day);
    vec3 color = mix(horizon, zenith, pow(height, 0.65));

    float sunDot = max(dot(dir, normalize(sunPosition)), 0.0);
    color += vec3(1.0, 0.85, 0.55) * pow(sunDot, 900.0) * day * 3.0;
    color += vec3(1.0, 0.75, 0.4) * pow(sunDot, 12.0) * day * 0.18;

    float stars = step(0.997, hash31(floor(dir * 450.0))) * (1.0 - day);
    color += vec3(stars) * 0.8;
    color = mix(color, skyColor, 0.15);

    fragColor = vec4(color, 1.0);
}
