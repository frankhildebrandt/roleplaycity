// What the tailor made of the main cloth, the trim, the accents, the fittings and the four applique places. The dye is followed by the
// number of the material from games/linden/character/cloths.lua. Zero keeps the cut as its maker drew it.
const int zoneWeaves[17] = int[17](1, 1, 81, 82, 83, 84, 85, 86, 87, 88, 73, 74, 75, 76, 1, 1, 33);

int zoneOf(int role) {
    if (role >= 14) return role - 10;
    if (role == 1) return 1;
    if (role == 4) return 3;
    return role == 2 || role == 3 || role == 5 || (role >= 10 && role <= 13) ? 2 : 0;
}

// Leather, lacquer and metal mirror the same soft light strip, only sharper or wider.
vec3 zoneShine(vec3 body, vec3 light, float sharpness, float strength) {
    vec3 n = normalize(normal), v = -normalize(offset);
    if (!gl_FrontFacing) n = -n;
    float band = dot(reflect(-v, n), vec3(0.82, 0.18, 0.54));
    float edge = 1.0 - clamp(dot(n, v), 0.0, 1.0);
    return mix(body, light, strength * (1.0 / (1.0 + sharpness * band * band) + 0.6 * edge * edge));
}

vec3 zoneMetal(vec3 dye, bool polished) {
    vec3 ray = reflect(normalize(offset), normalize(normal));
    float sky = smoothstep(-0.35, 0.65, ray.y);
    if (!polished) return zoneShine(dye * (0.62 + 0.24 * sky), mix(dye, vec3(1.0), 0.45), 5.0, 0.42);
    return zoneShine(dye * (0.30 + 0.66 * sky), mix(dye, vec3(1.0), 0.82), 34.0, 0.88);
}

// Growth lines run along the rest pose and fade before they get smaller than a pixel.
vec3 zoneGrain(vec3 dye, float period, float depth) {
    float wander = 0.004 * sin(rest.y * 61.0 + 9.0 * rest.x);
    float line = layerRib(rest.x + rest.z + wander, period) + 0.5 * layerRib(rest.x - rest.z + 1.7 * wander, 0.37 * period);
    return dye * (0.92 + depth * line);
}

vec3 zoneSolid(int cloth, vec3 dye) {
    float facing = clamp(abs(dot(normalize(normal), normalize(offset))), 0.0, 1.0);
    if (cloth == 18) return zoneShine(0.90 * dye, vec3(0.90, 0.92, 0.96), 16.0, 0.17);
    if (cloth == 19) return mix(dye, velvetFinish(dye, facing), 0.45);
    if (cloth == 20) return zoneShine(0.80 * dye, vec3(0.95, 0.97, 1.0), 70.0, 0.52);
    if (cloth == 21 || cloth == 22) return zoneMetal(dye, cloth == 21);
    if (cloth == 23) {
        vec3 play = 0.5 + 0.5 * cos(7.0 * facing + 90.0 * rest.y - vec3(0.0, 2.0944, 4.1888));
        return zoneShine(mix(dye, vec3(0.93, 0.91, 0.88) * (0.80 + 0.30 * play), 0.58), vec3(1.0), 20.0, 0.45);
    }
    if (cloth == 24) return zoneShine(zoneGrain(dye, 0.0050, 0.16), vec3(1.0, 0.97, 0.90), 40.0, 0.30);
    return zoneShine(zoneGrain(dye, 0.0036, 0.12), vec3(1.0, 0.95, 0.86), 9.0, 0.08);
}

// Lay a material over an already dyed or printed ground. The gradients belong to the coordinate in metres.
vec3 zoneCloth(int cloth, vec3 ground, vec2 at, vec2 du, vec2 dv) {
    if (cloth >= 18) return zoneSolid(cloth, ground);
    vec3 n = normalize(normal), v = -normalize(offset);
    if (!gl_FrontFacing) n = -n;
    if (cloth == 15) return satinFinish(ground, n, v);
    if (cloth == 16) return velvetFinish(ground, clamp(dot(n, v), 0.0, 1.0));
    int id = zoneWeaves[cloth - 1];
    vec4 tile = fabricTiles[id - 1];
    vec3 ink = fabricMask(texture0, tile, at * tile.w, du * tile.w, dv * tile.w);
    return clamp(fabricDye(id, ground, ink), 0.0, 1.0);
}

// A new dye alone keeps the braid or lace of the cut. Buttons turn into plain enamel.
vec3 zoneTrim(vec4 zone, int role, vec3 relief, vec2 at, vec2 du, vec2 dv) {
    if (zone.w > 1.0) return zoneCloth(int(zone.w), zone.rgb, at, du, dv);
    if (role == 4) return zoneShine(0.92 * zone.rgb, vec3(1.0), 24.0, 0.28);
    if (role == 5) return sequins(zone.rgb, at, secondary.y);
    return clamp(zone.rgb * (0.72 + 0.28 * relief.r + 0.36 * relief.b), 0.0, 1.0);
}
