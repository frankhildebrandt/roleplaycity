#version 330

out vec4 finalColor;
uniform sampler2D texture0; // open share of the surroundings, depth and contact shadow, half size

// Clamp the half-resolution window at the edge of the picture.
vec4 neighbour(ivec2 offset) {
    ivec2 at = ivec2(gl_FragCoord.xy) + offset;
    return texelFetch(texture0, clamp(at, ivec2(0), textureSize(texture0, 0) - 1), 0);
}

// Allow for curvature and half precision. A wall facing away from the sun contributes
// to ambient light but cannot dilute the direct contact shadow on the floor.
vec4 weighted(vec4 tap, float expected, float depth) {
    float gap = abs(abs(tap.a) - expected) * depth;
    float weight = tap.a == 0.0 ? 0.0 : 1.0 - smoothstep(0.004, 0.006, gap);
    float lit = float(tap.a > 0.0);
    return vec4(tap.r, tap.b * lit, 1.0, lit) * weight;
}

// The median of three slopes rejects a small step even when it cancels the incline.
// Fade out an outer depth jump to favour the flatter side at a silhouette.
float slopeAlong(vec4 center, ivec2 direction, inout vec4 sum) {
    vec4 outer = neighbour(-2 * direction), lo = neighbour(-direction), hi = neighbour(direction);
    float invDepth = abs(center.a);
    float left = invDepth - abs(lo.a), right = abs(hi.a) - invDepth;
    float previous = abs(lo.a) - abs(outer.a);
    previous *= 1.0 - smoothstep(0.08, 0.12, abs(previous) * lo.g);
    float slope = clamp(previous, min(left, right), max(left, right));
    sum += weighted(outer, invDepth - 2.0 * slope, center.g);
    sum += weighted(lo, invDepth - slope, center.g) + weighted(hi, invDepth + slope, center.g);
    return slope;
}

// The centre and both axes cover seven directions. Add the nine remaining taps.
void main() {
    vec4 center = texelFetch(texture0, ivec2(gl_FragCoord.xy), 0);
    if (center.a == 0.0) {
        finalColor = vec4(center.rgb, 1.0);
        return;
    }
    vec4 sum = vec4(center.rb, 1.0, 1.0);
    float dx = slopeAlong(center, ivec2(1, 0), sum);
    float dy = slopeAlong(center, ivec2(0, 1), sum);
    for (int y = -2; y < 2; ++y) {
        for (int x = -2; x < 2; ++x) {
            if (x == 0 || y == 0) continue;
            float expected = abs(center.a) + float(x) * dx + float(y) * dy;
            sum += weighted(neighbour(ivec2(x, y)), expected, center.g);
        }
    }
    finalColor = vec4(sum.x / sum.z, center.g, center.a > 0.0 ? sum.y / sum.w : 0.0, 1.0);
}
