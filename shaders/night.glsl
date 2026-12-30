// The night sky behind the clouds. Stars, moon and sun turn around one pole, see games/linden/environment/calendar.lua.
const vec3 POLE = vec3(-0.4, 0.6, -0.6928203);
const float MOON = 0.0215;      // radius of its disc, larger than in nature like the one of the sun

// A direction as seen from a sky that turns with the day. The third axis is the pole, the first one points to the sun.
vec3 celestial(vec3 ray) {
    vec3 noon = normalize(skySun.xyz - POLE * dot(skySun.xyz, POLE));
    return vec3(dot(ray, noon), dot(ray, cross(POLE, noon)), dot(ray, POLE));
}

// The Milky Way: lit clouds of stars along a great circle, split by lanes of dust. Both patterns close after a full turn.
vec3 milkyWay(vec3 c) {
    const vec3 across = vec3(0.30, 0.866, 0.40), along = vec3(-0.80, 0.0, 0.60);
    float aside = dot(c, across), ahead = dot(c, along);
    if (milky <= 0.0 || abs(aside) > 0.55) return vec3(0.0);
    vec2 place = vec2(atan(dot(c, cross(across, along)), ahead), aside) / 6.2831853;
    vec4 broad = textureLod(noiseMap, place * 4.0, 1.0), fine = textureLod(noiseMap, place * 11.0 + 0.3, 1.0);
    float knots = smoothstep(0.25, 0.80, 0.55 * broad.r + 0.45 * fine.a);
    float middle = (aside + 0.16 * (broad.a - 0.5)) / (0.13 + 0.05 * ahead);
    float lane = (aside + 0.13 * (fine.r - 0.5)) / 0.040;
    float glow = exp(-middle * middle) * (0.55 + 0.75 * knots) * (1.0 + 0.4 * ahead);
    glow *= 1.0 - 0.75 * exp(-lane * lane) * smoothstep(0.35, 0.60, broad.a + 0.15 * ahead);
    return milky * glow * mix(vec3(0.013, 0.018, 0.030), vec3(0.030, 0.031, 0.036), knots);
}

// Stars sit in the cells of a cube around the viewer. All are round spots a little wider than a pixel, so they do not
// flicker when the view turns. Few are bright, and hot ones are blue, cool ones orange.
vec3 stars(vec3 c) {
    const float cells = 56.0 / 0.78539816;     // per radian, 56 from the middle of a face to its edge
    vec3 size = abs(c);
    float face = size.x > max(size.y, size.z) ? 0.0 : size.y > size.z ? 1.0 : 2.0;
    vec3 q = face == 0.0 ? c.yzx : face == 1.0 ? c.zxy : c;
    vec2 cell = floor(atan(q.xy / abs(q.z)) * cells);
    vec2 seed = cell + 151.0 * (face + 3.0 * step(0.0, q.z)) + 0.5;
    float rank = grain(seed) / 0.075;
    if (rank >= 1.0) return vec3(0.0);
    vec2 place = tan((cell + 0.3 + 0.4 * vec2(grain(seed + 71.9), grain(seed + 17.3))) / cells);
    vec3 from = q - normalize(vec3(place, sign(q.z)));
    float power = pow(1.0 - rank, 7.0), wide = 0.00085 + 0.00055 * power;
    vec3 color = mix(vec3(1.10, 0.76, 0.50), vec3(0.72, 0.86, 1.12), smoothstep(0.10, 0.60, grain(seed + 39.2)));
    return color * (0.13 + 1.9 * power) * exp(-dot(from, from) / (wide * wide));
}

// The dark plains of the near side with their places and radii on the disc, north up.
const vec3 plains[11] = vec3[11](
    vec3(-0.25, 0.52, 0.30), vec3(0.28, 0.47, 0.18), vec3(0.46, 0.14, 0.23), vec3(0.79, 0.29, 0.11),
    vec3(0.73, -0.10, 0.16), vec3(0.54, -0.27, 0.10), vec3(-0.25, -0.36, 0.20), vec3(-0.58, -0.40, 0.12),
    vec3(-0.66, 0.18, 0.32), vec3(0.05, 0.21, 0.11), vec3(-0.40, -0.16, 0.15));
const vec3 craters[4] = vec3[4](
    vec3(-0.14, -0.68, 0.060), vec3(-0.33, 0.16, 0.045), vec3(-0.60, 0.14, 0.032), vec3(-0.68, 0.40, 0.030));

// How bright the ground of the moon is. Young craters are light and throw rays, most of all the one in the south.
float moonGround(vec2 p, vec4 rough) {
    float bright = 1.0, light = 0.0;
    vec2 frayed = p + 0.34 * (rough.ra - 0.5) + 0.16 * (rough.gb - 0.5);
    for (int i = 0; i < 11; ++i)
        bright *= 1.0 - 0.52 * (1.0 - smoothstep(0.45 * plains[i].z, 1.45 * plains[i].z, length(frayed - plains[i].xy)));
    for (int i = 0; i < 4; ++i) light += exp(-length(p - craters[i].xy) / craters[i].z);
    vec2 south = p - craters[0].xy;
    float angle = atan(south.y, south.x), ray = 0.5 + 0.5 * sin(9.0 * angle + 2.0 * sin(4.0 * angle));
    light += 0.45 * ray * exp(-2.2 * length(south));
    return max(bright, 0.42) + 0.32 * light + 0.36 * (rough.a - 0.5);
}

// The moon as a ball in the light of the sun, so its phase follows from where both stand. Its own night still gets a
// little light from the earth. Return the light and how much of the sky it hides.
vec4 moonDisc(vec3 ray) {
    if (dot(ray, moon.xyz) < 0.9996) return vec4(0.0);
    vec3 side = normalize(cross(moon.xyz, POLE)), up = cross(side, moon.xyz);
    vec2 p = vec2(dot(ray, side), dot(ray, up)) / MOON;
    float square = dot(p, p);
    if (square >= 1.0) return vec4(0.0);
    vec4 rough = textureLod(noiseMap, 0.21 * p + 0.37, 0.0), dents = textureLod(noiseMap, 0.33 * p + 0.11, 0.0);
    vec2 slope = p + 0.22 * (dents.ra - 0.5);
    vec3 normal = normalize(slope.x * side + slope.y * up - sqrt(1.0 - square) * moon.xyz);
    float lit = smoothstep(-0.03, 0.30, dot(normal, normalize(skySun.xyz)));
    vec3 light = moonGround(p, rough) * (vec3(0.98, 1.00, 1.00) * lit * mix(1.0, 0.4, daylight()) + vec3(0.006, 0.009, 0.015));
    float cover = 1.0 - smoothstep(0.90, 1.0, sqrt(square));
    return vec4(light, 1.0) * cover;
}

// Stars and the moon together, without the glow around it. A curtain of rain blurs the disc away.
vec3 nightSky(vec3 ray, float sharp) {
    vec4 disc = sharp * moonDisc(ray);
    float dark = 1.0 - 2.0 * daylight();
    if (dark <= 0.0) return disc.rgb;
    vec3 c = celestial(ray);
    return disc.rgb + (1.0 - disc.a) * dark * smoothstep(0.03, 0.30, ray.y) * (stars(c) + milkyWay(c));
}
