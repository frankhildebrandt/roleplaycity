in vec3 offset;
in vec3 normal;
in vec4 tint;
in vec2 uv;
in vec2 secondary;
flat in float lodStep;
in vec3 rest;
flat in vec3 weathered;
#include "frame.glsl"
#include "projection.glsl"
#include "lamp_block.glsl"
uniform sampler2D texture0;
uniform vec4 colDiffuse;
uniform vec3 glow;      // light that an object emits at dusk
#include "programs.glsl"
out vec4 finalColor;
vec3 position;

#include "motion.glsl"
#include "light.glsl"
#include "albedo.glsl"
#include "daylight.glsl"
#include "halls.glsl"
#include "shadows.glsl"
#include "backlight.glsl"
#include "material_list.glsl"
#include "materials.glsl"
#include "textile.glsl"
#include "brittle.glsl"
#include "fire_uv.glsl"
#include "hearth.glsl"
#include "wear.glsl"
#include "pouring.glsl"
#include "facade.glsl"
#include "landscape.glsl"
#include "air.glsl"
#include "sky.glsl"
#include "echoes.glsl"
#include "reflections.glsl"
#include "bodywork.glsl"
#include "looking_glass.glsl"
#include "furnishings.glsl"
#include "showroom.glsl"
#include "sashes.glsl"
#include "rooms.glsl"
#include "glass.glsl"
#include "water.glsl"
#include "sea_waves.glsl"
#include "swash.glsl"
#include "wind.glsl"
#include "weather.glsl"
#include "mirage.glsl"
#include "spray.glsl"
#include "surroundings.glsl"
#include "sheen.glsl"
#include "lamps.glsl"
#include "objects.glsl"
#include "window_light.glsl"
#if defined(RPC_GPU) && !defined(RPC_PICTURES)
#include "stamp_map.glsl"
#include "trodden.glsl"
#endif
#include "ripples.glsl"
#include "cards.glsl"
#include "portrait.glsl"

const int BLADE = 0x30;   // grass of the lawn, which only shaders/grass.vs draws

// The alpha of a vertex colour names the material of painted geometry. Generated ones start at 0x20.
int tag() {
// Only the two foliage tags are submitted to the dedicated cutout pipeline, and clear panes, cards and grass to their own.
#if defined(RPC_PANE)
    return 0x3e;
#elif defined(RPC_CARD)
    return CARD;
#elif defined(RPC_GRASS)
    return BLADE;
#elif defined(RPC_GPU) && defined(RPC_CUTOUT) && !defined(RPC_FADE)
    return tint.a < (float(0x20 + NEEDLES) - 0.5) / 255.0 ? 0x20 + LEAVES : 0x20 + NEEDLES;
#else
    return surface == 0 ? int(tint.a * 255.0 + 0.5) : -1;
#endif
}

bool tagged(int value) {
    return !drawnElsewhere(value) && tag() == value;
}

// Water and windows show the sun even where they turn away from it, in glints and in the room behind.
bool transparent() {
    int kind = kindOf(tag());
    return (!drawnElsewhere(0x06) && kind == WATER) || (!drawnElsewhere(0x0a) && kind == WINDOWS);
}

// The film dims only the share of light that came from the surroundings. Display values keep their cover.
vec4 collected(vec3 light, vec3 soft) {
    float share = clamp(luma(soft) / max(luma(light), 0.0001), 0.0, 1.0);
    return vec4(exposed(light), linearTarget > 0.0 ? share : 1.0);
}

// Local ambient occlusion stays under planted feet even under roofs or in diffuse light.
float contactShade(float dist) {
    float strength = 0.0;
    for (int i = 0; i < contactCount; ++i) {
        vec3 from = position - contact[2*i].xyz;
        if (dot(from, from) > 0.64) continue;
        vec3 edge = contact[2*i + 1].xyz - contact[2*i].xyz;
        float u = clamp(dot(from, edge) / max(0.0001, dot(edge, edge)), 0.0, 1.0);
        vec3 delta = from - u * edge;
        float d2 = dot(delta.xz, delta.xz);
        float fade = exp2(-12.0 * abs(delta.y));
        strength = max(strength, fade * (0.55 * exp2(-89.0 * d2) + 0.24 * exp2(-11.0 * d2)));
    }
    return 1.0 - strength * (1.0 - smoothstep(7.5, 11.0, dist));
}

// Light from windows reaches the ground in front of them and the sides of cars that face them, hardly their own wall. In
// a room the scattered share is larger.
vec3 windowLight(LampRay ray, float scattered, vec3 base, vec3 n, vec3 v, vec3 sheen, float film, float sharp) {
    if (ray.energy == vec3(0.0)) return ray.energy;
    vec3 light = base * (scattered + (1.0 - scattered) * max(dot(n, ray.direction), 0.0));
    if (sharp > 0.0) light += glint(n, v, ray.direction, sheen, film, sharp) * 0.09;
    return ray.energy * light;
}

// Two headlights in one cone mirror in a wet road from their own places.
vec3 lampGlint(LampRay ray, vec3 n, vec3 v, vec3 sheen, float film, float sharp) {
    if (ray.energy == vec3(0.0)) return vec3(0.0);
    if (ray.twin == vec3(0.0)) return ray.energy * glint(n, v, ray.direction, sheen, film, sharp);
    return 0.5 * ray.energy * (glint(n, v, normalize(ray.direction + ray.twin), sheen, film, sharp) +
                               glint(n, v, normalize(ray.direction - ray.twin), sheen, film, sharp));
}

vec3 lampLight(vec3 base, vec3 n, vec3 v, vec3 sheen, float film, float gloss) {
    float sharp = film > 0.0 || sheen != vec3(0.0) ? highlightPower(gloss) : 0.0;
    uvec4 nearby = lampsNearby();
    LampRay daylight = daylightRay();
    vec3 windows = windowLight(windowRay(), 0.05, base, n, v, sheen, film, sharp)
                 + windowLight(daylight, 0.45, base, n, v, sheen, film, sharp) + base * neonLight(n);
    if (lampAt(nearby, 0) == 255) return windows;
    LampView view = lampView();
    vec3 sum = vec3(0.0);
    for (int i = 0; i < 16; i += 2) {
        int a = lampAt(nearby, i);
        if (a == 255) break;
        int b = lampAt(nearby, i + 1);
        LampRay first, second;
        lampPair(a, b, n, view, first, second);
        vec2 diffuse = 0.16 + 0.84 * max(vec2(dot(n, first.direction), dot(n, second.direction)), 0.0);
        sum += base * (first.energy * diffuse.x + second.energy * diffuse.y);
        if (sharp == 0.0) continue;
        sum += lampGlint(first, n, v, sheen, film, sharp) * 0.09;
        sum += lampGlint(second, n, v, sheen, film, sharp) * 0.09;
    }
    return sum * lampsBeside(daylight) + windows;
}

// Keep the distant glow independent of the number of visible rooms.
vec3 roomLight() {
    vec2 pane = floor(vec2(position.x + position.z, position.y) * vec2(0.41, 0.33));
    float pick = grain(pane);
    vec3 warm = mix(vec3(1.0, 0.52, 0.17), vec3(1.0, 0.78, 0.48), pick);
    return warm * (0.30 + 0.55 * grain(pane + 7.3)) * (0.78 + 0.22 * sin(position.y * 2.1));
}

#include "snow.glsl"
#include "sea.glsl"
#include "panes.glsl"
#ifdef RPC_PANE
#include "pane_rain.glsl"
#include "joints.glsl"
#endif
#include "immersion.glsl"
#include "fountain.glsl"
#include "runoff.glsl"
#include "flakes.glsl"

void main() {
#if defined(RPC_FADE) || !defined(RPC_GPU)
    // Each screen pixel belongs to exactly one LOD. Both sides still write opaque depth.
    if (lodStep != 0.0) {
        float pixel = fract(52.9829189 * fract(dot(floor(gl_FragCoord.xy), vec2(0.06711056, 0.00583715))));
        if ((pixel < abs(lodStep) - 1.0) != (lodStep > 0.0)) discard;
    }
#endif
    bool burning = surface == 12 && hearthUV(uv);
    recordMotion(surface != 13 && !burning, false);
    recordAlbedo(vec3(0.0), surface == 13 ? 0.0 : 1.0);
    position = offset + origin;
    setDaylight(position.xz);
    dimHalls();
    if (submerged() && (tagged(0x08) || tagged(0x07))) {
        finalColor = vec4(exposed(underside(normalize(offset), length(offset))), 1.0);
        return;
    }
    if (tagged(0x08)) {
        finalColor = vec4(exposed(skyColor(normalize(offset))), 1.0);
        return;
    }
    if (surface == 13) {
        finalColor = secondary.y <= -100.0 ? flakeColor() : secondary.y <= -50.0 ? runoffColor() : secondary.y < 0.0 ? fountainColor()
                   : secondary.y < 2.0 ? rainColor() : sprayColor();
        return;
    }
    float dist = length(offset);
    vec3 v = -offset / dist;
    if (submerged() && dist >= -fogDistance) {
        finalColor = vec4(exposed(airColor(-v)), 1.0);
        return;
    }
    stepX = dFdx(offset);
    stepY = dFdy(offset);
#ifdef RPC_PANE
    if (isJoint(secondary)) {
        vec4 joint = jointShade(uv.x, secondary.x, tint.r, vec2(dFdx(uv.x), dFdy(uv.x)));
        joint.a *= (1.0 - luma(hazeAt(dist))) * (1.0 - snow * surroundings(vec3(0.0, 1.0, 0.0)).x);
        finalColor = joint;
        return;
    }
    finalColor = rainyPane(normalize(normal), v, dist);
    return;
#elif !defined(RPC_GPU)
    if (tagged(0x3e)) discard;
#endif
    if (burning) {
        float t = time + secondary.x;
        vec3 fire = uv.x < -49.0 ? hearth(uv + 64.0, t)
            : incandescent(.99-.72*(uv.y+64.0)+.16*sin(t*9.3+(uv.x+48.0)*43.0));
        finalColor = collected(mix(fire, airColor(-v), hazeAt(dist)), vec3(0.0));
        return;
    }
    if (tagged(0x07)) {
        vec3 water = seaColor(v, dist), haze = hazeAt(dist);
        finalColor = collected(mix(water, airColor(-v), haze), vec3(0.0));
        return;
    }
    vec2 panePixel = fwidth(uv);
    vec3 n = normalize(normal);
    if (surface == 12 && !gl_FrontFacing) n = -n;
    bool bent = dot(fwidth(normal), vec3(1.0)) > 0.00002;
    float close = 1.0 - smoothstep(14.0, 48.0, dist);
    vec3 texel = surface == 12 ? texture(texture0, uv).rgb : vec3(0.0);
    vec3 base = surface == 12 ? texel * colDiffuse.rgb : tint.rgb;
    float paving = 0.0, metal = 0.0;
    int layer = tag() - 0x20;
    bool coated = !drawnElsewhere(0x20 + GRASS);
    bool pavingStone = tagged(0x17) || tagged(0x1e);
    bool leaf = layer == LEAVES || layer == NEEDLES || tagged(CARD) || tagged(BLADE);
    Finish finish = Finish(n, 0.0, 1.0);
    float thick = leaf ? 0.0 : -1.0;
    if (tagged(0x11)) distantGround(base, n);
#ifdef RPC_GRASS
    else if (tagged(BLADE)) blade(dist, base, finish);
#endif
    else if (tagged(CARD)) thick = portrait(normal, uv, secondary.x, v, base, finish);
#ifdef RPC_CUTOUT
    else if (leaf && secondary.y < -3.5) canopy(layer, dist, v, base, finish);
#endif
    else if (coated && layer >= GRASS && layer <= NEEDLES) coat(layer, bent || layer == BARK, base, finish);
    else if (pavingStone) {
        // Keep the bond continuous across the different slopes of adjoining terrain triangles.
        coat(tagged(0x17) ? CONCRETE : BRICK, n.y > 0.72, base, finish);
        paving = 1.0;
    } else if (tagged(0x1f)) {
        float intact = smoothstep(0.30, 0.52, noiseOn(level, 0.83).r);
        base = mix(vec3(0.34), base, 1.0 - close * (1.0 - intact));
        paving = 1.0;
    } else if (tagged(WOOL) || tagged(VELVET)) {
        Woven cloth = woven(tag(), base, n, v);
        base = cloth.color;
        finish.normal = cloth.normal;
    } else if (tagged(0xff) || tagged(0)) paint(bent, close, base, finish);
    else if (tagged(0x3d)) lacquer(bent, close, base, finish, metal);
    else if (surface == 12 && polish > 0.0) crafted(finish, metal);
    vec3 facet = tagged(CARD) ? finish.normal : normalize(normal);
    vec2 around = surroundings(facet);
    float rainExposure = 1.0 - around.y;
    bool road = tagged(0x10) || tagged(0x14);
    if (road) {
        float wet = weather.w * (1.0 - cold()) * rainExposure;
        if (!submerged() && n.y > 0.72) reliefWater = wet;
        if (tagged(0x10)) landscape(dist, wet, base, finish, paving);
        else {
            street(dist, base, finish);
            paving = 1.0;
        }
    } else if (tagged(0x3b)) iron(bent, dist, rainExposure, around.x, base, finish);
    else if (coated && tag() >= 0x36 && tag() <= 0x3c) patina(tag(), bent, dist, rainExposure, base, finish);
    if (vehicles && (weathered.y > 0.0 || (weathered.y == 0.0 && weathered.x > 0.0))) driven(tagged(0x3d), base, finish, metal);
    bool ground = road || pavingStone || tagged(0x1f);
    if (ground && paving > 0.0 && n.y > 0.72) {
        float edge = tagged(0x10) ? 1.0 - smoothstep(0.18, 0.74, abs(uv.x)) : 0.0;
        // On paved streets only weathered stretches lose the top course. Keep paint aligned with its substrate.
        bool sealed = tagged(0x1f) || (tagged(0x14) && tint.r < 0.6);
        float traffic = tagged(0x10) ? 1.0 - smoothstep(-0.06, 0.06, uv.x) : float(sealed);
        wear(dist, traffic, edge, sealed, base, finish);
    }
#if defined(RPC_GPU) && !defined(RPC_PICTURES)
    if (tagged(0x10) || tagged(BLADE)) base *= trackShade(position.xz, base);
#endif
    base = linear(max(base, 0.0));

    float free = lane(), buried = snowOn(leaf ? finish.normal : kerbed(facet, ground, dist), leaf, free, finish.open, around.y);
    if (buried > 0.0) snowed(buried, free, facet, base, finish);
    metal *= 1.0 - buried;
    n = finish.normal;
    sheltered = around.y * (1.0 - around.x);
    float open = around.x, hollow = finish.open * gorge(around, dist);
    float gloss = finish.gloss, film = 0.0;
    vec3 sheen = drySheen(base, gloss, metal);
    float moist = moisture(free) * (1.0 - buried);
    if (!submerged() && ground && moist > 0.005 && n.y > 0.72) {
        float soak = moist * mix(0.45, 1.0, paving) * rainExposure;
        base = wetGround(base, n, film, soak, dist, free);
        film *= paving;
        gloss = mix(mix(0.45, gloss, polish), 0.86, film);
        sheen *= 1.0 - film;
    }
    if (!submerged() && tagged(0x10) && uv.x > 8.0 && secondary.y < -2.0 && position.y < secondary.y + 0.8)
        washBeach(dist, secondary.x * smoothstep(8.0, 10.0, uv.x), base, n, film, gloss, sheen);
    vec3 polished = vec3(0.0), diffuse = base * (1.0 - metal);
    bool mirroring = surface == 12 || tagged(0x3d);
    if (mirroring && max(gloss, metal) > 0.0) polished = softMirror(n, v, base, gloss, metal, open) * hollow;
    float incidence = max(dot(n, sun), 0.0);
    if (leaf && thick >= 0.0) incidence = 0.72 * max((dot(n, sun) + 0.35) / 1.35, 0.0);
    bool averted = incidence == 0.0 && film == 0.0 && thick < 0.0 && !transparent() && !submerged();
    float visible = averted ? 0.0 : sunlight(facet);
    if (tagged(CARD)) visible *= ownShade(normal.z);
    if (tagged(BLADE)) incidence += 0.20 * pow(max(dot(-v, sun), 0.0), 3.0);
    vec3 soft = polished + diffuse * ambientLight(n, open) * hollow;
    vec3 rgb = soft + diffuse * sunLight * visible * incidence;
    if (thick >= 0.0 && !tagged(BLADE)) rgb += diffuse * sunLight * backlight(v, thick);
    if (submerged()) rgb *= waterLight(n, visible);
    if (film > 0.0) {
        vec3 ray = reflect(-v, n);
        vec3 image = mirror(ray, n.xz * vec2(0.40, 0.90), 1.4 - film, dist) * mix(0.35, 1.0, open);
        rgb = mix(rgb, image, film * wetFresnel(dot(n, v)));
    }
    if (heat.x > 0.0 && ground && paving > 0.0 && n.y > 0.72) rgb = shimmered(rgb, facet, v, paving);
    if (film > 0.0 || sheen != vec3(0.0)) rgb += sunLight * visible * glint(n, v, sun, sheen, film, highlightPower(gloss)) * 0.04;
    bool framed = tagged(0x0a) || tagged(0x0b), furnished = framed || tagged(0x19) || tagged(0x1a);
    float amount = furnished ? 1.0 - smoothstep(13.0, 34.0, dist) : 0.0;
    if (amount < 1.0 || framed) {
        vec3 lamps = lampLight(diffuse, n, v, sheen, film, gloss);
        rgb += lamps;
        soft += 0.7 * lamps;
    }
    vec3 dark = rgb;
    if (tagged(0x15) || tagged(0x16) || furnished) {
        bool lit = tagged(0x16) || tagged(0x1a) || tagged(0x0b);
        float night = 1.0 - smoothstep(-0.12, 0.10, skySun.y), glass = 1.0;
        vec3 rail = framed ? linear(joinery) : metalSash;
        vec3 wood = rgb * rail / base, glowing = lit ? roomLight() * night * (1.0 - amount) : vec3(0.0);
        vec2 askew = vec2(0.0);
        vec3 front = 0.55 * sunLight * visible * incidence;
        float shine = 0.20;
        bool street = false;
        if (furnished) {
            Pane pane = paneHere(panePixel);
            if (framed) {
                pane = glazing(pane);
                glass = glassShare(pane);
            } else if (tall(pane)) glass = slimShare(pane);
            Room room = roomBehind(pane, n, v);
            vec3 light = roomDaylight(n, open, visible), bulb = roomBulb(room, lit, night);
            vec3 inside = roomFromAfar(room, pane, 0.30 * light, 5.0 * glowing);
            if (amount > 0.0) inside = mix(inside, interior(room, pane, 0.42 * light, bulb), amount);
            rgb = dressed(room, pane, inside, front + 0.8 * light + 0.52 * amount * bulb + glowing);
            glowing = vec3(0.0);
            askew = askewOf(room, pane, dist);
            shine = shineOf(room, pane);
            street = room.assigned;
        } else rgb = distantBlinds(rgb, front + 0.8 * roomDaylight(n, open, visible), dist);
        rgb = paneColor(rgb, n, askew, shine, street, v, open, visible) + glowing;
        rgb = mix(wood, rgb, glass);
        soft = mix(soft * rail / base, soft, glass);
        diffuse = mix(rail, diffuse * (1.0 - amount), glass);
    }
    if (tagged(0x01)) rgb = linear(tint.rgb) * 1.9;
    if (tagged(0x02)) rgb = linear(tint.rgb) * 9.0;
    if (tagged(0x18)) rgb = mix(rgb * vec3(0.36, 0.47, 0.72), linear(tint.rgb) * 5.0, skySun.w);
    if (tagged(0x3f)) rgb += linear(tint.rgb) * (0.12 * skySun.w);
    if (tagged(0x03)) rgb = waterColor(v, dist, visible, POOL, 0.55 * waves());
    if (tagged(0x06)) rgb = waterColor(v, dist, visible, vec3(0.012, 0.075, 0.095), waves());
    if (surface == 12) rgb += linear(texel) * glow * (emission * skySun.w);
    diffuse = withoutGlow(diffuse, dark, rgb);
    if (surface == 12 && onGlass()) {
        vec4 seen = lookingGlass();
        rgb = mix(rgb, seen.rgb, seen.a);
        soft *= 1.0 - seen.a;
        diffuse *= 1.0 - seen.a;
    }
    if (dist < 11.0 && n.y > 0.65) {
        float planted = contactShade(dist);
        rgb *= planted;
        soft *= planted;
    }
    vec3 haze = hazeAt(dist);
    recordAlbedo(diffuse * hollow * (1.0 - haze), 1.0 - 0.5 * (leaf ? 0.0 : brittleness(tag(), around.y)));
    finalColor = collected(mix(rgb, airColor(-v), haze), soft * (1.0 - haze));
}
