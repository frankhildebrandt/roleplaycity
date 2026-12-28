#version 330

#include "projection.glsl"
in vec2 fragTexCoord;
out vec4 finalColor;
uniform sampler2D source;
uniform float spread;       // share of the wider glow in the next finer level

vec3 lightAt(vec2 uv) {
    return textureLod(source, renderUV(uv), 0.0).rgb;
}

// Enlarge a level with a tent of three by three taps, which hides its pixels.
void main() {
    vec2 pixel = 1.0 / vec2(textureSize(source, 0));
    vec3 sum = 4.0 * lightAt(fragTexCoord);
    for (int side = -1; side <= 1; side += 2) {
        float s = float(side);
        sum += 2.0 * (lightAt(fragTexCoord + vec2(s * pixel.x, 0.0)) + lightAt(fragTexCoord + vec2(0.0, s * pixel.y)));
        sum += lightAt(fragTexCoord + s * pixel) + lightAt(fragTexCoord + s * vec2(pixel.x, -pixel.y));
    }
    finalColor = vec4(sum * (spread / 16.0), 1.0);
}
