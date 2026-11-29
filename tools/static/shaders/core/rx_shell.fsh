#version 330
#extension GL_ARB_separate_shader_objects : require

// Sunny Evolution: the stellar reactor's containment field shell (14-visuals "Containment field shell"). Translucent.
//
// Per vertex: texCoord0 = (longitude, latitude) 0..1. vertexColor.r = (q + 1) / 1.7, where the field value
// q = 0.7 f - (1 - speed) (f the field fraction, speed the core's animation speed); vertexColor.g and .b = the animation
// clock in seconds, 16 bits over 0..4096 (it wraps once every 68 minutes).
// The texture coordinates scroll and shear (across += a / 10, down += a / 5, across -= down / 6, down x 0.2), then
// b = 1.2 - 2 p2 + 1 - min(1, 3q) + 7 octaves of noise at base frequency 31 with a slow third-dimension drift
// (0.006 per second); with bb = max(b, 0.8): colour (bb (0.5 - 2q), bb^2 (q + 0.5 p2), bb^3 (2q + 0.5 p2)),
// alpha max(0.1, 2 - b). p2: 1 at a pole, 0 at 10 % of the way to the equator.

layout(location = 0) in vec2 texCoord0;
layout(location = 1) in vec4 vertexColor;

layout(location = 0) out vec4 fragColor;

float hash13(vec3 p3) {
    p3 = fract(p3 * 0.1031);
    p3 += dot(p3, p3.zyx + 31.32);
    return fract((p3.x + p3.y) * p3.z);
}

// Smooth value noise in -1..1, periodic in x with period `px` (the longitude wraps without a seam).
float vnoise(vec3 p, float px) {
    vec3 i = floor(p);
    vec3 f = fract(p);
    vec3 u = f * f * (3.0 - 2.0 * f);
    float x0 = mod(i.x, px);
    float x1 = mod(i.x + 1.0, px);
    float r = 0.0;
    for (int c = 0; c < 8; c++) {
        vec3 o = vec3(float(c & 1), float((c >> 1) & 1), float((c >> 2) & 1));
        vec3 q = vec3(o.x > 0.5 ? x1 : x0, i.y + o.y, i.z + o.z);
        vec3 wt = mix(1.0 - u, u, o);
        r += hash13(q) * wt.x * wt.y * wt.z;
    }
    return r * 2.0 - 1.0;
}

void main() {
    float lat = clamp(texCoord0.y, 0.0, 1.0);
    float q = vertexColor.r * 1.7 - 1.0;
    float a = (floor(vertexColor.g * 255.0 + 0.5) * 256.0 + floor(vertexColor.b * 255.0 + 0.5)) / 65536.0 * 4096.0;

    float dp = min(lat, 1.0 - lat);
    float p2 = max(0.0, 1.0 - dp / 0.05);

    float across = texCoord0.x + a / 10.0;
    float down = lat + a / 5.0;
    across -= down / 6.0;
    down *= 0.2;
    float n = 0.0;
    for (int k = 1; k <= 7; k++) {
        float m = exp2(float(k));
        float f = 31.0 * m;
        n += (1.5 / m) * max(vnoise(vec3(fract(across) * f, down * f, 0.006 * a * m), f), -1.0);
    }
    float b = 1.2 - 2.0 * p2 + 1.0 - min(1.0, 3.0 * q) + n;
    float bb = max(b, 0.8);
    vec3 colour = vec3(bb * (0.5 - 2.0 * q), bb * bb * (q + 0.5 * p2), bb * bb * bb * (2.0 * q + 0.5 * p2));
    float alpha = clamp(max(0.1, 2.0 - b), 0.0, 1.0);
    fragColor = vec4(clamp(colour, 0.0, 1.0), alpha);
}
