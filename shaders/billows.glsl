// Clouds with height. Two pictures of the whole sky, a little older than this frame, blend into each other.
#ifdef RPC_GPU
#include "dome.glsl"
uniform sampler2D billowOld;    // light and cover, see billows.fs
uniform sampler2D billowNew;

// The direction in which the older picture shows the cloud that has meanwhile drifted to this ray.
vec3 beforeDrift(vec3 ray, vec4 view) {
    vec2 moved = (cloudDrift(eye.xz, time) - cloudDrift(view.xy, view.z)) / 1.55;
    vec2 place = ray.xz / (ray.y + 0.10) + moved;
    float square = dot(place, place);
    float height = (sqrt(1.0 + 0.99 * square) - 0.10 * square) / (1.0 + square);
    return vec3(place.x * (height + 0.10), height, place.y * (height + 0.10));
}

vec4 billows(vec3 ray) {
    return billowView[0].w * textureLod(billowOld, domePlace(beforeDrift(ray, billowView[0])), 0.0) +
           billowView[1].w * textureLod(billowNew, domePlace(beforeDrift(ray, billowView[1])), 0.0);
}
#else
vec4 billows(vec3 ray) { return vec4(0.0); }
#endif
