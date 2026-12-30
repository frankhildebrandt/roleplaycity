#version 330

#include "frame.glsl"
out vec4 finalColor;        // light of the clouds already weighted by their cover, and that cover
uniform vec2 corner;        // first pixel of this part of the picture
uniform float size;         // pixels along each side of the whole picture
vec3 position;

#include "light.glsl"
#include "daylight.glsl"
#include "clouds.glsl"
#include "dome.glsl"

// Heights are measured in the units of the cloud map, 830 metres each. Clouds start at 1.55 of them.
const int steps = 64;
const float thickness = 0.62, thick = 14.0;
float edge;                 // clouds begin at this density, see cloudEdge()
float coarse;               // width of one step, in the units of the map

// A random place inside of a cell, a third around its middle.
vec3 scattered(ivec3 cell) {
    uvec3 h = uvec3(cell) * uvec3(0x8da6b343u, 0xd8163841u, 0xcb1ab31fu);
    uint mixed = h.x ^ h.y ^ h.z;
    mixed = (mixed ^ (mixed >> 13)) * 0x5bd1e995u;
    mixed = (mixed ^ (mixed >> 15)) * 0x27d4eb2du;
    return 0.15 + 0.7 * vec3(mixed & 1023u, (mixed >> 10) & 1023u, (mixed >> 20) & 1023u) / 1023.0;
}

// Round heads that touch each other: one in the middle of a head, zero in the folds between them. The eight nearest
// cells are enough, as every head ends before it could reach out of a farther one.
float heads(vec3 p) {
    vec3 grid = floor(p - 0.5), way = p - grid;
    float nearest = 0.4225;
    for (int i = 0; i < 8; ++i) {
        ivec3 cell = ivec3(i & 1, (i >> 1) & 1, i >> 2);
        vec3 gap = vec3(cell) + scattered(ivec3(grid) + cell) - way;
        nearest = min(nearest, dot(gap, gap));
    }
    return 1.0 - nearest / 0.4225;
}

// Smaller heads sit on the broad ones. Each grid is turned against the last, so no row of heads lines up with the
// horizon. Whatever is finer than a step fades into its mean.
float folds(vec3 p) {
    const mat3 turned = mat3(0.36, 0.48, -0.80, -0.80, 0.60, 0.00, 0.48, 0.64, 0.60);
    float sum = 0.0, scale = 3.6, share = 0.58;
    for (int i = 0; i < 3; ++i) {
        p = turned * p;
        float fine = 1.0 - smoothstep(0.35, 0.85, coarse * scale);
        sum += share * (fine > 0.0 ? mix(0.35, heads(p * scale), fine) : 0.35);
        scale *= 2.3;
        share *= 0.52;
    }
    return sum;
}

// The flat map says how much cloud stands over a place. Dense spots tower up, thin ones stay near the level base.
float heap(vec2 p, float height, out vec2 drift) {
    float rise = height / thickness;
    return cloudBody(p, 3.5, drift) + 0.06 - edge - rise * (0.12 + 0.12 * rise) - 0.06 * smoothstep(0.10, 0.0, rise);
}

// Heads swell the sides of a cloud. Its thin rim dissolves instead of breaking into pieces.
float matter(vec2 p, float height) {
    vec2 drift;
    float broad = heap(p, height, drift);
    if (broad < -0.03) return 0.0;
    if (broad > 0.20) return 1.0;
    float swollen = broad + 0.15 * (folds(vec3(drift, height)) - 0.33);
    return clamp(swollen * 9.0, 0.0, 1.0) * smoothstep(-0.03, 0.09, broad);
}

// Broad cloud that the light of the sun or the moon crosses on its way to a point inside.
float crossed(vec2 p, float height) {
    vec3 stride = sun * (0.10 / max(sun.y, 0.25));
    float sum = 0.0;
    for (int i = 0; i < 2; ++i) {
        vec3 way = stride * (0.6 + 1.8 * float(i));
        float level = height + way.y;
        vec2 drift;
        sum += clamp(heap(p + way.xz, level, drift) * 8.0, 0.0, 1.0) * step(level, thickness) * (1.2 + 2.0 * float(i));
    }
    return sum;
}

// Walk through the layer from its base to its top and collect light until the cloud is opaque.
void main() {
    vec3 ray = domeRay((gl_FragCoord.xy + corner) / size);
    if (ray.y <= 0.0) {
        finalColor = vec4(0.0);
        return;
    }
    setDaylight(cloudsAbove(ray, eye.xz));
    float toward = dot(ray, sun);
    float low = max(dot(ray, skySun.xyz), 0.0);
    float glow = 0.55 + 1.6 * pow(max(toward, 0.0), 8.0);
    vec2 above = cloudDrift(eye.xz, time), reach = cloudsAlong(ray, eye.xz) - above;
    float stride = thickness / float(steps), slant = min(1.0 / (ray.y + 0.10), 4.0);
    vec3 light = vec3(0.0);
    float clear = 1.0;
    float closed = closedSky();
    edge = cloudEdge() - 0.15 * closed;
    coarse = length(reach) * stride / 1.55;
    for (int i = 0; i < steps && clear > 0.02; ++i) {
        float height = (float(i) + 0.5) * stride;
        vec2 p = above + reach * (1.0 + height / 1.55);
        float density = matter(p, height);
        float absorbed = 1.0 - exp(-density * thick * stride * slant);
        if (absorbed <= 0.0) continue;
        float open = exp(-0.9 * crossed(p, height));
        vec3 direct = sunLight * (0.76 * open * glow + 0.04);
        vec3 around = cloudDome() * mix(0.36, 1.05, height / thickness) + 0.22 * airLight;
        vec3 below = lateLight * mix(1.5, 0.35, height / thickness) * (0.4 + 0.9 * low * low);
        vec3 lit = (direct + below + around) * mix(0.55, 1.0, daylight());
        vec3 grey = overcastLight(2.2 * cloudAt(p) - 0.62 + 0.5 * height / thickness);
        light += clear * absorbed * mix(lit, grey, closed);
        clear *= 1.0 - absorbed;
    }
    finalColor = vec4(light, 1.0 - clear);
}
