#version 330
#extension GL_ARB_separate_shader_objects : require

// Sunny Evolution: the shield ripple (14-visuals "Shield ripple effect"), drawn as a second pass of the warden's, a
// warden crystal's or the eclipse crystal's own mesh (inflated 1 %: the engine has no "equal" depth test). Translucent.
//
// Per vertex: texCoord0 = the mesh's own texture coordinates (0..1 across its texture). vertexColor.r = 1 for cyan
// (immune), 0 for red; vertexColor.g and .b = the animation clock in seconds, 16 bits over 0..4096; vertexColor.a =
// the colour alpha / 2 (the warden's immune layer has alpha 2).
// Distance r from (0.5, 0.34) times 5; three rings at (s mod 6) - 1, (s + 2) mod 6 - 1, (s + 4) mod 6 - 1, wobbled by
// 5 octaves of noise (base frequency 8, half strength, slowly drifting); alpha = max(0.1, 1 - d^0.3) x colour alpha.

layout(location = 0) in vec2 texCoord0;
layout(location = 1) in vec4 vertexColor;

layout(location = 0) out vec4 fragColor;

float hash12(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

float vnoise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    float a = hash12(i);
    float b = hash12(i + vec2(1.0, 0.0));
    float c = hash12(i + vec2(0.0, 1.0));
    float d = hash12(i + vec2(1.0, 1.0));
    return mix(mix(a, b, u.x), mix(c, d, u.x), u.y) * 2.0 - 1.0;
}

void main() {
    float s = (floor(vertexColor.g * 255.0 + 0.5) * 256.0 + floor(vertexColor.b * 255.0 + 0.5)) / 65536.0 * 4096.0;
    float alpha = vertexColor.a * 2.0;
    vec2 drift = vec2(s * 0.05, s * 0.031);
    float n = 0.0;
    for (int k = 1; k <= 5; k++) {
        float m = exp2(float(k));
        n += (1.5 / m) * vnoise(texCoord0 * 8.0 * m + drift);
    }
    float r = length(texCoord0 - vec2(0.5, 0.34)) * 5.0 + 0.5 * n;
    float d = 100.0;
    for (int k = 0; k < 3; k++) {
        float ring = mod(s + 2.0 * float(k), 6.0) - 1.0;
        d = min(d, abs(r - ring));
    }
    float a = max(0.1, 1.0 - pow(d, 0.3)) * alpha;
    vec3 colour = vertexColor.r > 0.5 ? vec3(0.0, 1.0, 1.0) : vec3(1.0, 0.0, 0.0);
    a = clamp(a, 0.0, 1.0);
    if (a <= 0.004) {
        discard;
    }
    fragColor = vec4(colour, a);
}
