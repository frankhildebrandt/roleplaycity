#version 330

#include "projection.glsl"
#include "frame.glsl"
#include "view_depth.glsl"
in vec2 fragTexCoord;
out vec4 finalColor;
uniform sampler2D depthMap;
// A world ray through the picture, one metre deep. The last words pack the depth scale.
uniform vec3 rayRight;
uniform int beamCount;
uniform vec3 rayUp;
uniform float depthNear;
uniform vec3 rayForward;
uniform float depthShift;
uniform vec4 beams[48];     // position and range, direction and edge, light. See beams.hpp
uniform vec4 quarters[24];  // center and radius, light and number of lamps. See quarters.hpp

const int steps = 10;

// Part of a ray inside the cone in front of its tip. The far nappe of the double cone does not count.
vec2 insideCone(vec3 from, vec3 ray, vec3 axis, float edge, float range, float reach) {
    float along = dot(ray, axis), start = dot(from, axis), c2 = edge * edge;
    float a = along * along - c2;
    float b = along * start - c2 * dot(from, ray);
    float c = start * start - c2 * dot(from, from);
    float root = b * b - a * c;
    if (root <= 0.0 || abs(a) < 0.000001) return vec2(0.0);
    root = sqrt(root);
    vec2 hits = vec2(-b - root, -b + root) / a;
    vec2 part = a < 0.0 ? hits.yx : along > 0.0 ? vec2(max(hits.x, hits.y), reach) : vec2(0.0, min(hits.x, hits.y));
    if (start + along * 0.5 * (part.x + part.y) < 0.0) return vec2(0.0);
    // The beam ends in a plane at its range.
    float cap = (range - start) / (abs(along) < 0.0001 ? 0.0001 : along);
    if (along > 0.0) part.y = min(part.y, cap);
    else part.x = max(part.x, cap);
    return clamp(part, 0.0, reach);
}

// Air scatters most light onwards, so a beam that points at the viewer is the brightest.
float scatter(float towards) {
    return 0.55 + 1.5 * pow(max(towards, 0.0), 6.0);
}

vec3 beamLight(int i, vec3 ray, float reach) {
    vec4 place = beams[3 * i], aim = beams[3 * i + 1], glow = beams[3 * i + 2];
    vec3 from = eye - place.xyz;
    vec2 part = insideCone(from, ray, aim.xyz, aim.w, place.w, reach);
    float stride = (part.y - part.x) / float(steps);
    if (stride <= 0.0) return vec3(0.0);
    float sum = 0.0;
    for (int j = 0; j < steps; ++j) {
        vec3 point = from + ray * (part.x + (float(j) + 0.5) * stride);
        float far = length(point);
        vec3 away = point / max(far, 0.001);
        float core = smoothstep(aim.w, mix(aim.w, 1.0, 0.75), dot(away, aim.xyz));
        float end = 1.0 - far / (place.w / aim.w);
        sum += core * end * end / (1.0 + 24.0 * far / place.w) * scatter(-dot(away, ray));
    }
    // Fog also swallows the light on its way to the eye.
    float fade = exp(-(part.x + 0.3 * (part.y - part.x)) * (0.0002 + 0.0015 * weather.y + 0.018 * pow(weather.z, 3.0)));
    return glow.rgb * (sum * stride * fade * 12.0 / place.w);
}

// The light of a whole quarter in the air above it, along the ray up to the first surface. Moist air and low clouds
// return more of it.
vec3 townGlow(int i, vec3 ray, float reach) {
    vec4 place = quarters[2 * i];
    vec3 from = place.xyz - eye;
    float nearest = dot(from, ray);
    float h = sqrt(dot(from, from) - nearest * nearest + place.w * place.w);
    float crossed = (atan((reach - nearest) / h) + atan(nearest / h)) * place.w * place.w / (h * h);
    float moist = 0.25 + 0.5 * weather.x + 0.8 * weather.y + 1.3 * weather.z;
    float fade = exp(-length(from) * (0.0002 + 0.0005 * weather.y + 0.004 * pow(weather.z, 3.0)));
    return quarters[2 * i + 1].rgb * (0.0011 * moist * crossed * fade * skySun.w);
}

// Alpha keeps the depth that belongs to this light, so the film can enlarge the picture without halos at edges.
void main() {
    float depth = viewDepth(textureLod(depthMap, renderUV(fragTexCoord), 0.0).r, depthNear, depthShift);
    vec2 screen = fragTexCoord * 2.0 - 1.0;
    vec3 ray = rayForward + screen.x * rayRight + screen.y * rayUp;
    float scale = length(ray);
    vec3 light = vec3(0.0);
    for (int i = 0; i < beamCount; ++i) light += beamLight(i, ray / scale, depth * scale);
    for (int i = 0; i < 12 && quarters[2 * i + 1].w > 0.0; ++i) light += townGlow(i, ray / scale, depth * scale);
    finalColor = vec4(light, depth);
}
