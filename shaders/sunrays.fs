#version 330

#include "projection.glsl"
#include "frame.glsl"
#include "view_depth.glsl"
in vec2 fragTexCoord;
out vec4 finalColor;
uniform sampler2D depthMap;
// A world ray through the picture, one metre deep. The last words pack the depth scale.
uniform vec3 rayRight;
uniform float depthNear;
uniform vec3 rayUp;
uniform float depthShift;
uniform vec3 rayForward;
vec3 position, offset;

#include "light.glsl"
#include "daylight.glsl"
#include "shadows.glsl"
#include "air.glsl"

const int steps = 8;
const float longest = 260.0;    // metres, a little less than the widest layer of shadows covers

// Sixteen neighbours start at different places. The blur of bounce_blur.fs brings them together again.
float stagger() {
    ivec2 place = ivec2(gl_FragCoord.xy);
    return (float((((place.x + place.y) & 3) << 2) + (place.x & 3)) + 0.5) / 16.0;
}

// The view as a ray through every layer of shadows.
vec3 start[3], along[3];

void enterLayers(vec3 ray) {
    for (int i = 0; i < 3; ++i) {
        start[i] = (shadowMatrix[i] * vec4(eye - origin, 1.0)).xyz;
        along[i] = mat3(shadowMatrix[i]) * ray;
    }
}

// One lookup in the finest layer this far along the view is enough, the steps smooth the edge.
float sunAfter(float way) {
    for (int i = 0; i < 3; ++i) {
        if (cascade[i].w == 0.0) continue;
        vec3 q = start[i] + along[i] * way;
        vec2 border = abs(q.xy - 0.5);
        if (max(border.x, border.y) < 0.49) return texture(shadowMap, vec4(renderUV(q.xy), float(i), q.z));
    }
    return 1.0;
}

// Air scatters most light onwards, so rays are brightest around the sun.
float onwards(float toward) {
    return 0.03 + 0.35 * pow(toward, 5.0) + 1.3 * pow(toward, 14.0);
}

// Share of the sun below the clouds at this place. Above a bank of fog they blur into one.
float sunBelowClouds(vec3 place) {
    position = place;
    return mix(cloudLight(), 1.0, weather.z);
}

// Follow the view and count how much of the air the sun reaches. Every step stands for the same share of what the eye
// sees of the air. Shadows of clouds are wide enough for two lookups. Gaps in the shade stand out more than in nature.
// Return light to add as a share of the sun, the share of the picture to take away, and the depth.
void main() {
    float depth = viewDepth(textureLod(depthMap, renderUV(fragTexCoord), 0.0).r, depthNear, depthShift);
    vec2 screen = fragTexCoord * 2.0 - 1.0;
    vec3 ray = rayForward + screen.x * rayRight + screen.y * rayUp;
    float scale = length(ray);
    ray /= scale;
    float density = 0.0002 + airDensity(weather);
    float seen = 1.0 - exp(-density * min(depth * scale, longest));
    float near = sunBelowClouds(eye), far = sunBelowClouds(eye + ray * min(depth * scale, longest));
    float shift = stagger(), lit = 0.0;
    enterLayers(ray);
    for (int i = 0; i < steps; ++i) {
        float share = (float(i) + shift) / float(steps);
        float way = -log(1.0 - seen * share) / density;
        lit += sunAfter(way) * mix(near, far, share);
    }
    lit /= float(steps);
    float toward = max(dot(ray, sun), 0.0);
    finalColor = vec4(seen * lit * lit * lit * onwards(toward), seen * (1.0 - lit), 0.0, depth);
}
