// Joints between slabs and boards, see Geometry::joint. They are thinner than a pixel after a few metres, where solid
// strips would fall apart into dots. The vertex shader widens each one to the pixel, and the cover shrinks to match.

const float JOINT = -5.0;       // marks their vertices in the second texture coordinate
const float widestJoint = 0.30; // the reach to either side in metres

bool isJoint(vec2 mark) {
    return mark.y == JOINT;
}

#ifndef RPC_PANE
// Metres from the middle of a joint to its border here. The pixels of level ground grow with the square of the way.
float jointReach(float thin, vec3 fromEye) {
    float pixel = 0.0020 * dot(fromEye, fromEye) / max(abs(fromEye.y), 0.2);
    return min(thin + pixel, widestJoint);
}
#else
// The share of this pixel that lies in the joint, which fades out before it is as wide as the strip.
vec4 jointShade(float across, float thin, float darkness, vec2 pixels) {
    float pixel = max(length(pixels), 0.0005);
    float from = clamp(across - 0.5 * pixel, -thin, thin), to = clamp(across + 0.5 * pixel, -thin, thin);
    float lost = smoothstep(0.35 * widestJoint, 0.9 * widestJoint, pixel);
    float cover = (to - from) / pixel * darkness * (1.0 - lost);
    if (cover < 0.002) discard;
    return vec4(vec3(0.0), cover);
}
#endif
