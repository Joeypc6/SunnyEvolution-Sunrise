#version 330
#extension GL_ARB_separate_shader_objects : require

// Sunny Evolution: the eclipse crystal's void starfield (14-visuals "Eclipse crystal block", layer 1). Opaque. The
// pattern is fixed to world directions: each pixel's view direction from the camera, in 16 parallax layers.
//
// Per vertex: texCoord0 = the world view direction to the vertex as (longitude, latitude) in radians (the longitude
// continuous across the crystal; every layer tiles a whole number of times round, so it wraps without a seam).
// vertexColor.r = how much detail shows (1 up close, fading to the background with distance); vertexColor.g and .b =
// the animation clock in seconds, 16 bits over 0..4096; vertexColor.a = the world light multiplier.
// Each layer L (16 down to 1): the direction turned by a fixed random rotation, in sphere coordinates, tiled at
// round(L x 0.5 + 2.75) round and x 0.6 up, drifting up 0.00006 per tick x scale, samples `fx/chaos_shader`: opacity =
// red x (0.05 + 0.65 / L), fading out near the poles; colour red 0.5..1, green and blue 0.05..0.15. Three bursts per
// layer, one new spot every 30 ticks each: an expanding dim orange-red circle after a yellow flash, radius up to
// 0.003 L. Background #0C0910.

#include <sunrise:pipeline_sprite.glsl>

layout(location = 0) in vec2 texCoord0;
layout(location = 1) in vec4 vertexColor;

layout(location = 0) out vec4 fragColor;

const float PI = 3.14159265;

float hash11(float p) {
    p = fract(p * 0.1031);
    p *= p + 33.33;
    p *= p + p;
    return fract(p);
}

vec3 dir_of(float lon, float lat) {
    return vec3(cos(lat) * cos(lon), sin(lat), cos(lat) * sin(lon));
}

// Rodrigues rotation of v about unit axis k by angle a.
vec3 rotate(vec3 v, vec3 k, float a) {
    float c = cos(a);
    float s = sin(a);
    return v * c + cross(k, v) * s + k * dot(k, v) * (1.0 - c);
}

void main() {
    float secs = (floor(vertexColor.g * 255.0 + 0.5) * 256.0 + floor(vertexColor.b * 255.0 + 0.5)) / 65536.0 * 4096.0;
    float ticks = secs * 20.0;
    vec3 d = normalize(dir_of(texCoord0.x, texCoord0.y));
    vec3 bg = vec3(0.047, 0.035, 0.063);
    vec3 col = bg;
    for (int i = 16; i >= 1; i--) {
        float l = float(i);
        vec3 axis = normalize(vec3(hash11(l * 7.1) - 0.5, hash11(l * 3.3) - 0.5, hash11(l * 5.7) - 0.5) + vec3(0.001));
        vec3 r = rotate(d, axis, hash11(l * 1.9) * 2.0 * PI);
        float lon = atan(r.z, r.x);
        float lat = asin(clamp(r.y, -1.0, 1.0));
        float scale = l * 0.5 + 2.75;
        float u = lon / (2.0 * PI) * floor(scale + 0.5);
        float v = (lat / PI + 0.5) * scale * 0.6 + 0.00006 * ticks * scale;
        vec4 tex = sampleSprite(fract(vec2(u, v)));
        float pole = 1.0 - abs(lat) / (0.5 * PI);
        float fade = smoothstep(0.15, 0.48, pole);
        float opacity = tex.r * (0.05 + 0.65 / l) * fade;
        vec3 lc = vec3(0.5 + 0.5 * hash11(l * 11.3), 0.05 + 0.1 * hash11(l * 13.7), 0.05 + 0.1 * hash11(l * 17.9));
        col = mix(col, lc, clamp(opacity, 0.0, 1.0));
        // Bursts.
        for (int k = 0; k < 3; k++) {
            float t = ticks + float(k) * 10.0;
            float cycle = floor(t / 30.0);
            float phase = fract(t / 30.0);
            float slon = (hash11(l * 3.1 + float(k) * 7.7 + cycle * 1.37) * 2.0 - 1.0) * PI;
            float slat = (hash11(l * 5.3 + float(k) * 3.9 + cycle * 2.11) - 0.5) * 1.4;
            float ang = acos(clamp(dot(r, dir_of(slon, slat)), -1.0, 1.0));
            float radius = 0.003 * l * phase;
            if (ang < radius) {
                vec3 flash = mix(vec3(1.0, 0.84, 0.23), vec3(0.45, 0.05, 0.02), smoothstep(0.0, 0.25, phase));
                float glow = (1.0 - phase) * (1.0 + 3.0 / l);
                col += flash * glow * (1.0 - ang / max(radius, 1e-5));
            }
        }
    }
    col = mix(bg, col, clamp(vertexColor.r, 0.0, 1.0));
    fragColor = vec4(col * vertexColor.a, 1.0);
}
