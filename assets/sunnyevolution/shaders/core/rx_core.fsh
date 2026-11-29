#version 330
#extension GL_ARB_separate_shader_objects : require

// Sunny Evolution: the stellar reactor's core surface (14-visuals "Core surface (star)"). Opaque, full-bright.
//
// Per vertex: texCoord0 = (longitude, latitude), both 0..1 over the sphere (latitude 0 and 1 are the poles).
// vertexColor.r = intensity / 2 (intensity 0 .. 2: the heat curve of 14-visuals); vertexColor.g and .b = the noise's
// drift in its time dimension (0.01 noise units per animation second), 16 bits over 0..256 (the noise is periodic
// there, so the wrap does not show).
// Brightness b = (1.4 + 1.2 p c) max(-0.4, I) + 7 octaves of noise at base frequency 10 (each octave clamped to at
// least -1); colour (b, 0.4 b^2 c, 0.15 b^3 c), c = clamp(I, 0, 1), p = the pole glow.
// The noise is sampled on the unit sphere (no seam at the date line): 10 cells around the equator at the base octave.

layout(location = 0) in vec2 texCoord0;
layout(location = 1) in vec4 vertexColor;

layout(location = 0) out vec4 fragColor;

const float PI = 3.14159265;
const float W_PERIOD = 256.0;

float hash14(vec4 p4) {
    p4 = fract(p4 * vec4(0.1031, 0.1030, 0.0973, 0.1099));
    p4 += dot(p4, p4.wzxy + 33.33);
    return fract((p4.x + p4.y) * (p4.z + p4.w));
}

// Smooth value noise in -1..1; periodic in w with period `pw` (whole lattice cells).
float vnoise(vec4 p, float pw) {
    vec4 i = floor(p);
    vec4 f = fract(p);
    vec4 u = f * f * (3.0 - 2.0 * f);
    float w0 = mod(i.w, pw);
    float w1 = mod(i.w + 1.0, pw);
    float r = 0.0;
    for (int c = 0; c < 16; c++) {
        vec4 o = vec4(float(c & 1), float((c >> 1) & 1), float((c >> 2) & 1), float((c >> 3) & 1));
        vec4 q = vec4(i.xyz + o.xyz, o.w > 0.5 ? w1 : w0);
        vec4 wt = mix(1.0 - u, u, o);
        r += hash14(q) * wt.x * wt.y * wt.z * wt.w;
    }
    return r * 2.0 - 1.0;
}

void main() {
    float lon = texCoord0.x;
    float lat = clamp(texCoord0.y, 0.0, 1.0);
    float intensity = vertexColor.r * 2.0;
    float c = clamp(intensity, 0.0, 1.0);
    float drift = (floor(vertexColor.g * 255.0 + 0.5) * 256.0 + floor(vertexColor.b * 255.0 + 0.5)) / 65536.0 * W_PERIOD;

    // Pole glow: 1 at a pole, 0 at 20 % of the way to the equator.
    float dp = min(lat, 1.0 - lat);
    float pole = max(0.0, 1.0 - dp / 0.1);

    vec3 s = vec3(cos(2.0 * PI * lon) * sin(PI * lat), cos(PI * lat), sin(2.0 * PI * lon) * sin(PI * lat));
    float n = 0.0;
    for (int k = 1; k <= 7; k++) {
        float m = exp2(float(k));
        n += (1.5 / m) * max(vnoise(vec4(s * (10.0 / (2.0 * PI)) * m, drift * m), W_PERIOD * m), -1.0);
    }
    float b = (1.4 + 1.2 * pole * c) * max(-0.4, intensity) + n;
    vec3 colour = vec3(b, 0.4 * b * b * c, 0.15 * b * b * b * c);
    fragColor = vec4(clamp(colour, 0.0, 1.0), 1.0);
}
