#version 330
#extension GL_ARB_separate_shader_objects : require

// Sunny Evolution: plain vertex colour, no texture (the warden's death rays, additive).

layout(location = 0) in vec2 texCoord0;
layout(location = 1) in vec4 vertexColor;

layout(location = 0) out vec4 fragColor;

void main() {
    if (vertexColor.a <= 0.0) {
        discard;
    }
    fragColor = vertexColor;
}
