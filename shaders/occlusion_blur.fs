#version 330

out vec4 finalColor;
uniform sampler2D texture0; // open share of the surroundings, depth and contact shadow, half size

// Average all sixteen directions within the receiver's depth span. A back face cannot receive sun shadows.
void main() {
    ivec2 place = ivec2(gl_FragCoord.xy), last = textureSize(texture0, 0) - 1;
    vec4 center = texelFetch(texture0, place, 0);
    if (center.a == 0.0) {
        finalColor = vec4(center.rgb, 1.0);
        return;
    }
    float scale = 1.0 / abs(center.a);
    vec3 sum = vec3(0.0);
    for (int y = -2; y < 2; ++y) {
        for (int x = -2; x < 2; ++x) {
            ivec2 at = clamp(place + ivec2(x, y), ivec2(0), last);
            vec3 near = texelFetch(texture0, at, 0).rgb;
            float gap = abs(near.g - center.g) * scale;
            float weight = 1.0 - smoothstep(0.25, 1.0, gap);
            sum += vec3(near.rb, 1.0) * weight;
        }
    }
    finalColor = vec4(sum.x / sum.z, center.g, center.a > 0.0 ? sum.y / sum.z : 0.0, 1.0);
}
