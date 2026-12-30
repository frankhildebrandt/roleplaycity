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
float blur;                 // level of the noise whose pixels are as wide as one step at a scale of one

// Noise with height out of a flat texture: neighbouring levels read distant places and blend into each other.
// Whatever is finer than a step would only turn into stripes.
float puffs(vec2 p, float scale, float level) {
    float below = floor(level), way = smoothstep(0.0, 1.0, level - below), smoothed = blur + log2(scale);
    float lower = textureLod(noiseMap, p * scale + below * vec2(0.37, 0.71), smoothed).a;
    float upper = textureLod(noiseMap, p * scale + (below + 1.0) * vec2(0.37, 0.71), smoothed).a;
    return mix(lower, upper, way);
}

// Small folds sit on the broad ones.
float folds(vec2 p, float height) {
    return 0.65 * puffs(p, 0.39, height * 10.0) + 0.35 * puffs(p + 0.4, 0.93, height * 22.0);
}

// The flat map says how much cloud stands over a place. Dense spots tower up, thin ones stay near the level base.
float heap(vec2 p, float height, out vec2 drift) {
    float rise = height / thickness;
    return cloudBody(p, drift) + 0.05 - edge - rise * (0.12 + 0.12 * rise) - 0.06 * smoothstep(0.10, 0.0, rise);
}

// Folds eat into the sides. The empty air and the middle of a cloud do without them.
float matter(vec2 p, float height) {
    vec2 drift;
    float broad = heap(p, height, drift);
    if (abs(broad - 0.03) > 0.17) return step(0.0, broad);
    return clamp((broad + 0.20 * (folds(drift, height) - 0.5)) * 8.0, 0.0, 1.0);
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
    edge = cloudEdge() - 0.12 * closed;
    blur = log2(length(reach) * stride / 1.55 * float(textureSize(noiseMap, 0).x));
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
