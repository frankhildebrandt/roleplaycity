#version 330

out vec4 finalColor;
uniform sampler2D texture0; // open share of the surroundings, depth and contact shadow, half size

// The distance to the plane stays constant across a slope. Allow 0.4% for the reconstructed
// normal and half floats. Also bound the change in inverse depth across four full-resolution
// pixels per axis in case two unrelated planes are equally distant.
void main() {
    ivec2 place = ivec2(gl_FragCoord.xy), size = textureSize(texture0, 0);
    vec4 center = texelFetch(texture0, place, 0);
    if (center.a == 0.0) {
        finalColor = vec4(center.rgb, 1.0);
        return;
    }
    vec2 surface = abs(center.ga);
    vec2 scale = 1.0 / (0.004 * surface);
    float radius = 4.0 * sqrt(2.0) * scale.y / float(size.y);
    vec3 sum = vec3(0.0);
    for (int y = -2; y < 2; ++y) {
        for (int x = -2; x < 2; ++x) {
            ivec2 at = clamp(place + ivec2(x, y), ivec2(0), size - 1);
            vec4 near = texelFetch(texture0, at, 0);
            vec2 gap = abs(abs(near.ga) - surface) * scale;
            float weight = 1.0 - smoothstep(1.0, 1.5, max(gap.y, gap.x - radius * near.g));
            sum += vec3(near.rb, 1.0) * weight;
        }
    }
    finalColor = vec4(sum.x / sum.z, center.g, center.a > 0.0 ? sum.y / sum.z : 0.0, 1.0);
}
