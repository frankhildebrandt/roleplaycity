#version 330

#include "projection.glsl"
in vec2 fragTexCoord;
out vec4 finalColor;
uniform sampler2D source;
uniform float threshold;    // light below it does not spread, zero once the first pass has sorted it out

vec3 lightAt(vec2 uv) {
    return textureLod(source, renderUV(uv), 0.0).rgb;
}

// A single very bright pixel must not flicker through the whole chain, so it counts less than its neighbours.
vec4 weighted(vec2 uv) {
    vec3 light = min(lightAt(uv), vec3(60.0));
    float weight = 1.0 / (1.0 + max(light.r, max(light.g, light.b)));
    return vec4(light * weight, weight);
}

vec3 bright(vec3 light) {
    float peak = max(light.r, max(light.g, light.b));
    float knee = 0.25 * threshold;
    float soft = clamp(peak - threshold + knee, 0.0, 2.0 * knee);
    float extra = max(peak - threshold, soft * soft / (4.0 * knee));
    return light * (extra / max(peak, 0.0001));
}

// Average four source pixels per tap. The first pass goes straight to a quarter of the size.
void main() {
    vec2 pixel = 1.0 / vec2(textureSize(source, 0));
    vec2 flip = vec2(pixel.x, -pixel.y);
    if (threshold > 0.0) {
        vec4 sum = weighted(fragTexCoord - pixel) + weighted(fragTexCoord + pixel) +
                   weighted(fragTexCoord - flip) + weighted(fragTexCoord + flip);
        finalColor = vec4(bright(sum.rgb / sum.a), 1.0);
        return;
    }
    vec3 corners = lightAt(fragTexCoord - pixel) + lightAt(fragTexCoord + pixel) +
                   lightAt(fragTexCoord - flip) + lightAt(fragTexCoord + flip);
    finalColor = vec4(0.5 * lightAt(fragTexCoord) + 0.125 * corners, 1.0);
}
