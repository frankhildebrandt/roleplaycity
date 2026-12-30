float stars(vec3 ray) {
    vec2 p = ray.xz * (255.0 / (0.85 + ray.y));
    vec2 cell = floor(p);
    vec2 jitter = vec2(grain(cell), grain(cell + 71.9));
    float spot = 1.0 - smoothstep(0.006, 0.055, dot(fract(p) - jitter, fract(p) - jitter));
    return spot * smoothstep(0.977, 1.0, grain(cell + 39.2));
}

// A second sample toward the sun tells how much cloud the light has to cross.
vec4 cloudColor(vec3 ray, float toward) {
    vec2 p = cloudsAlong(ray, eye.xz);
    float density = cloudAt(p);
    float threshold = cloudEdge();
    float cover = smoothstep(threshold - 0.01, threshold + 0.13, density);
    cover = mix(cover, 1.0, closedSky());
    vec2 lit = normalize(skySun.xz + 0.0001) * 0.34;
    float shade = 1.0 - exp(-1.5 * max((cloudAt(p + lit) - threshold) * 5.2 + 0.45 * cover, 0.0));
    float rim = pow(toward, 9.0) * (1.0 - cover);
    vec3 body = domeLight * mix(1.05, 0.52, shade) + airLight * 0.30;
    vec3 direct = sunLight * (0.40 * (1.0 - 0.82 * shade) + 1.1 * rim);
    direct += lateLight * (0.6 + 1.2 * toward * toward) * (1.0 - 0.6 * shade);
    body = (body + direct) * mix(0.55, 1.0, daylight());
    return vec4(mix(body, overcastLight(density), closedSky()), cover);
}

#include "billows.glsl"
#include "wisps.glsl"

// A jagged line of straight pieces, between minus and plus one half.
float zigzag(float height, float seed) {
    float piece = floor(height);
    return mix(grain(vec2(piece, seed)), grain(vec2(piece + 1.0, seed)), height - piece) - 0.5;
}

// Every other bolt leaves the clouds. It stands on an upright plane that faces the viewer.
vec3 bolt(vec3 ray) {
    float seed = floor(storm.x) + 0.37 * floor(storm.y);
    vec2 way = storm.xy - eye.xz;
    float far = length(way), ahead = dot(ray.xz, way) / far;
    if (far < 300.0 || ahead < 0.05 || grain(vec2(seed, 3.0)) > 0.5) return vec3(0.0);
    vec2 place = vec2(dot(ray.xz, vec2(-way.y, way.x)) / far, ray.y) * far / ahead + vec2(0.0, eye.y);
    float height = place.y / 620.0;
    if (height < 0.0 || height > 1.0) return vec3(0.0);
    float path = 260.0 * zigzag(4.0 * height, seed) + 80.0 * zigzag(15.0 * height, seed + 1.0) +
                 24.0 * zigzag(47.0 * height, seed + 2.0);
    float split = 0.62 - height;
    float branch = path + (seed - 2.0 * floor(0.5 * seed) > 1.0 ? 260.0 : -260.0) * split +
                   70.0 * zigzag(17.0 * height, seed + 5.0) * smoothstep(0.0, 0.1, split);
    float width = 0.0011 * far;
    vec2 off = abs(place.x - vec2(path, branch)) / width;
    vec2 shine = exp(-off * off) + 0.05 / (1.0 + 0.02 * off * off);
    float light = shine.x + (split > 0.0 ? 0.35 * shine.y * smoothstep(0.55, 0.30, split) : 0.0);
    return vec3(5.0, 5.6, 7.5) * light * sqrt(storm.z) * exp(-far / 2600.0);
}

// Lightning shows the folds of the clouds around it.
vec3 flashSky(vec3 ray) {
    float folds = cloudAt(cloudsAlong(ray, eye.xz));
    return flashGlow(ray) * (0.35 + 1.3 * folds) + bolt(ray);
}

// The sky behind clouds, whose light is already weighted by their cover. A curtain of rain also blurs the discs of sun
// and moon away.
vec3 skyBehind(vec3 ray, vec4 cloud, vec3 air) {
    bool curtain = veilAlong(ray, 1.0e6) > 0.0;
    float sharp = curtain ? (1.0 - veil) * (1.0 - veil) : 1.0;
    float day = daylight();
    float toward = max(dot(ray, skySun.xyz), 0.0);
    float lunar = max(-dot(ray, skySun.xyz), 0.0);
    vec3 sky = mix(air, zenithLight, 1.0 - exp(-4.0 * ray.y));
    sky += duskGlow.rgb * dusk() * pow(toward, 3.0) * exp(-4.5 * ray.y);
    if (day < 0.5) sky += (1.0 - 2.0 * day) * 0.7 * stars(ray) * smoothstep(0.06, 0.38, ray.y);
    sky += lateSky(ray);
    sky += sunLight * day * (1.0 + 1.5 * duskGlow.a) * (0.05 * pow(toward, 24.0) + 0.42 * pow(toward, 420.0));
    sky += sharp * sunLight * day * 14.0 * smoothstep(0.99986, 0.99995, toward);
    sky += vec3(0.62, 0.72, 0.86) * (0.05 * pow(lunar, 90.0) + sharp * smoothstep(0.99972, 0.99984, lunar));
    if (afterglow.a > 0.0) sky = behindWisps(sky, ray, toward);
    cloud *= smoothstep(0.005, 0.11, ray.y);
    sky = sky * (1.0 - cloud.a) + cloud.rgb;
    sky = mix(sky, air, max(baseWeather.z * 0.85, exp(-32.0 * ray.y)));
    if (curtain) sky = mix(sky, veilLight, veil);
    return storm.z > 0.0 ? sky + flashSky(ray) : sky;
}

vec3 cloudySky(vec3 ray, vec3 air) {
    if (billowView[0].w + billowView[1].w > 0.0) return skyBehind(ray, billows(ray), air);
    vec4 cloud = cloudColor(ray, max(dot(ray, skySun.xyz), 0.0));
    return skyBehind(ray, vec4(cloud.rgb * cloud.a, cloud.a), air);
}

// The clouds along a ray have the weather of the place below them. Afterwards the light of this place is back.
vec3 skyColor(vec3 ray) {
    veil = 0.0;
    vec3 air = airColor(ray);
    if (ray.y <= 0.0) return veilAlong(ray, 1.0e6) > 0.0 ? airColor(ray) : air;
    if (frontCount == 0) return cloudySky(ray, air);
    vec4 local = weather;
    float loud = thunder;
    vec3 key = sunLight, dome = domeLight, zenith = zenithLight, cover = coverLight;
    setDaylight(cloudsAbove(ray, eye.xz));
    vec3 sky = cloudySky(ray, air);
    weather = local;
    thunder = loud;
    sunLight = key;
    domeLight = dome;
    zenithLight = zenith;
    coverLight = cover;
    return sky;
}
