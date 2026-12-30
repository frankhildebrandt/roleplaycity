// Centre and side in atlas texels, then repeats per metre. The last row is reserved for trim.
const vec4 fabricTiles[132] = vec4[132](
    vec4(  64,   64, 128,  10), vec4( 192,   64, 128,  10), vec4(  64,  192, 128,  12), vec4( 192,  192, 128,  10),
    vec4( 896,  128, 256,   4), vec4( 320,   64, 128,  10), vec4( 448,   64, 128,  10), vec4( 320,  192, 128,  10),
    vec4( 128,  384, 256,   5), vec4( 384,  384, 256, 4.5), vec4( 640,  384, 256,   4), vec4( 768,  768, 512,   7),
    vec4( 128,  640, 256,   6), vec4( 384,  640, 256,   5), vec4( 128,  896, 256,   6), vec4( 384,  896, 256,   5),
    vec4(1152,  128, 256,   6), vec4(1408,  128, 256,   6), vec4(1664,  128, 256,   6), vec4(1920,  128, 256,   6),
    vec4(1152,  384, 256,   6), vec4(1408,  384, 256,   6), vec4(1664,  384, 256,   7), vec4(  64, 1088, 128,   3),
    vec4( 192, 1088, 128,   3), vec4( 320, 1088, 128,   5), vec4( 448, 1088, 128,   4), vec4( 576, 1088, 128,   5),
    vec4( 704, 1088, 128,   6), vec4( 832, 1088, 128,   7), vec4( 960, 1088, 128,   4), vec4(1088, 1088, 128,   6),
    vec4(1216, 1088, 128,   8), vec4(1344, 1088, 128,   5), vec4(1472, 1088, 128,   7), vec4(1600, 1088, 128,   5),
    vec4(1920,  384, 256,   5), vec4(1152,  640, 256,   6), vec4(1408,  640, 256,   5), vec4(1664,  640, 256,   4),
    vec4(1728, 1088, 128,   5), vec4(1856, 1088, 128,   6), vec4(1984, 1088, 128,   7), vec4(  64, 1216, 128,   5),
    vec4( 192, 1216, 128,   6), vec4( 320, 1216, 128,   6), vec4( 448, 1216, 128,   5), vec4( 576, 1216, 128,   5),
    vec4( 704, 1216, 128,   6), vec4( 832, 1216, 128,   5), vec4(1920,  640, 256,   7), vec4(1152,  896, 256,   5),
    vec4(1408,  896, 256,   5), vec4(1664,  896, 256,   6), vec4(1920,  896, 256,   5), vec4( 960, 1216, 128,   5),
    vec4(1088, 1216, 128,   6), vec4(1216, 1216, 128,   5), vec4(1344, 1216, 128,   6), vec4(1472, 1216, 128,   6),
    vec4(1600, 1216, 128,   5), vec4(1728, 1216, 128,   5), vec4(1856, 1216, 128,   7), vec4(1984, 1216, 128,   6),
    vec4( 128, 2432, 256, 5.5), vec4( 384, 2432, 256,   6), vec4( 640, 2432, 256,   6), vec4( 896, 2432, 256, 5.5),
    vec4(1152, 2432, 256, 4.5), vec4(1408, 2432, 256,   6), vec4(1664, 2432, 256, 5.5), vec4(1920, 2432, 256,   5),
    vec4( 128, 2688, 256,   7), vec4( 384, 2688, 256,   3), vec4( 640, 2688, 256,   5), vec4( 896, 2688, 256, 2.7),
    vec4(1152, 2688, 256, 2.5), vec4(1408, 2688, 256, 2.6), vec4(1664, 2688, 256, 2.8), vec4(1920, 2688, 256, 3.5),
    vec4(  64, 3904, 128,  10), vec4( 192, 3904, 128,  10), vec4( 320, 3904, 128,   8), vec4( 448, 3904, 128,   9),
    vec4( 576, 3904, 128,   8), vec4( 704, 3904, 128,   8), vec4( 832, 3904, 128,   6), vec4( 960, 3904, 128,   5),
    vec4( 128, 2944, 256,   6), vec4( 384, 2944, 256,   5), vec4( 640, 2944, 256,   5), vec4( 896, 2944, 256,   5),
    vec4(1152, 2944, 256,   7), vec4(1408, 2944, 256,   6), vec4(1664, 2944, 256,   5), vec4(1920, 2944, 256,   5),
    vec4( 128, 3200, 256,   5), vec4( 384, 3200, 256, 4.5), vec4( 640, 3200, 256,   4), vec4( 896, 3200, 256,   5),
    vec4(1152, 3200, 256, 3.5), vec4(1408, 3200, 256,   4), vec4(1664, 3200, 256,   5), vec4(1920, 3200, 256,   5),
    vec4(  64, 4032, 128, 3.5), vec4( 192, 4032, 128,   5), vec4( 320, 4032, 128,   4), vec4( 448, 4032, 128, 3.5),
    vec4( 576, 4032, 128,   4), vec4( 704, 4032, 128,   4), vec4( 832, 4032, 128,   4), vec4( 960, 4032, 128,   5),
    vec4( 128, 3456, 256,   2), vec4( 384, 3456, 256,   3), vec4( 640, 3456, 256,   2), vec4( 896, 3456, 256,   3),
    vec4(1152, 3456, 256,   4), vec4(1408, 3456, 256,   3), vec4(1664, 3456, 256, 2.2), vec4(1920, 3456, 256, 3.5),
    vec4( 128, 3712, 256,   3), vec4( 384, 3712, 256, 3.5), vec4( 640, 3712, 256, 3.5), vec4( 896, 3712, 256, 3.5),
    vec4(1152, 3712, 256,   3), vec4(1408, 3712, 256, 3.5), vec4(1664, 3712, 256, 3.5), vec4(1920, 3712, 256,   4),
    vec4( 448,  192, 128,  12), vec4( 576,   64, 128,  12), vec4( 896,  384, 256,  12), vec4( 704,   64, 128,  28)
);
const vec2 fabricSize = vec2(2048.0, 4096.0);

// Use unwrapped gradients. Fade to the tile's own last mip before a tap can leave its repeated border.
vec3 fabricMask(sampler2D atlas, vec4 tile, vec2 at, vec2 dx, vec2 dy) {
    vec2 center = tile.xy / fabricSize;
    vec2 span = 0.75 * tile.z / fabricSize;
    vec2 coord = center + span * (fract(at) - 0.5);
    vec3 ink = textureGrad(atlas, coord, span * dx, span * dy).rgb;
    float footprint2 = max(dot(dx, dx), dot(dy, dy));
    if (footprint2 < 0.015625) return ink;
    vec3 mean = textureLod(atlas, center, log2(tile.z)).rgb;
    return mix(ink, mean, smoothstep(0.015625, 0.10, footprint2));
}

// Two inks on a dyed ground. The third channel holds relief, or green leaves on botanical prints.
vec3 fabricDye(int id, vec3 dye, vec3 ink) {
    bool pale = dot(dye, vec3(0.26, 0.63, 0.11)) > 0.52;
    vec3 thread = pale ? vec3(0.105, 0.17, 0.255) : vec3(0.975, 0.941, 0.847);
    vec3 accent = pale ? vec3(0.83, 0.36, 0.14) : vec3(0.98, 0.69, 0.29);
    if (id == 10 || id == 11 || (id >= 37 && id <= 40) || (id >= 97 && id <= 104)) {
        vec3 flower = dye.r > dye.b + 0.12 && !pale ? vec3(1.0, 0.72, 0.28) : vec3(0.92, 0.25, 0.26);
        vec3 leaf = pale ? vec3(0.14, 0.35, 0.28) : vec3(0.58, 0.75, 0.49);
        return mix(dye, thread, ink.r) + ink.g * (flower - dye) + ink.b * (leaf - dye);
    }
    if ((id >= 65 && id <= 92) || id == 121 || id == 122) {
        // A raised loop or faded warp stays lighter than its shadow on every dye.
        thread = vec3(0.975, 0.941, 0.847);
        accent = vec3(0.078, 0.129, 0.212);
    }
    if (id == 12 || id == 131 || (id >= 17 && id <= 23) || (id >= 93 && id <= 96)) {
        thread = mix(dye, thread, 0.9);
        accent = vec3(0.99, 0.96, 0.90);
    }
    if (id >= 13 && id <= 16) {
        thread = pale ? vec3(0.087, 0.065, 0.135) : vec3(0.84, 0.81, 0.88);
        if (id != 16) accent = pale ? vec3(0.53, 0.06, 0.18) : vec3(0.95, 0.19, 0.31);
    }
    return (mix(dye, thread, ink.r) + ink.g * (accent - dye)) * (0.50 + ink.b);
}

#include "fabric_finishes.glsl"

// Overlapping sequin rows are fixed to the rest pose. Average them beyond pixel resolution.
vec3 sequins(vec3 base, vec2 panel, float gradient) {
    vec2 grid = panel * vec2(65.0, 76.0);
    float span = length(fwidth(grid));
    grid.x += mod(floor(grid.y), 2.0) * 0.5;
    vec2 p = fract(grid) - 0.5;
    float variation = fract(dot(floor(grid), vec2(0.75488, 0.56984)));
    float angle = clamp(gradient + (variation - 0.5) * 0.045, 0.0, 1.0) * 5.85;
    vec3 pearl = 0.61 + 0.39 * cos(angle - vec3(0.0, 2.0944, 4.1888));
    float edge = clamp(span * 0.38, 0.025, 0.3);
    float disc = 1.0 - smoothstep(0.48 - edge, 0.48 + edge, length(p));
    float focus = 1.0 - smoothstep(0.23, 0.88, span);
    float spec = dot(normalize(normal), -normalize(offset)) + 0.6 * (variation - 0.5);
    float highlight = smoothstep(0.88, 1.1, spec) * (1.0 - smoothstep(0.04, 0.38, abs(p.y + 0.19)));
    vec3 thread = mix(base, pearl, 0.79) + focus * (vec3(0.61 * highlight) + 0.15 * variation - 0.075);
    return clamp(mix(base, thread, mix(0.64, disc, focus)), 0.0, 1.0);
}

// Project one graphic onto the front panel before the pose is applied. The decal stays on the cloth.
vec3 shirtPrint(vec3 fabric, int index, bool second, bool crop) {
    float middle = crop ? (second ? 1.218 : 1.317) : (second ? 1.172 : 1.270);
    float width = crop ? 0.126 : (second ? 0.214 : 0.236);
    vec2 p = vec2(-rest.x, middle - rest.y) / width;
    vec2 du = dFdx(p), dv = dFdy(p);
    if (rest.z >= -0.02 || max(abs(p.x), abs(p.y)) > 0.5) return fabric;
    vec2 center = vec2(index % 8, index / 8 + 5) * 256.0 + 128.0;
    vec2 coord = (center + 192.0 * p) / fabricSize;
    vec2 span = 192.0 / fabricSize;
    vec3 ink = textureGrad(texture0, coord, span * du, span * dv).rgb;
    float fade = 1.0 - smoothstep(0.10, 0.24, max(length(du), length(dv)));
    bool pale = dot(colDiffuse.rgb, vec3(0.26, 0.63, 0.11)) > 0.52;
    vec3 paper = pale ? vec3(0.105, 0.17, 0.255) : vec3(0.975, 0.941, 0.847);
    vec3 gold = pale ? vec3(0.83, 0.36, 0.14) : vec3(0.98, 0.69, 0.29);
    vec3 edge = pale ? vec3(0.412, 0.725, 0.718) : vec3(0.078, 0.129, 0.212);
    float cover = dot(ink, vec3(1.0));
    vec3 paint = paper * ink.r + gold * ink.g + edge * ink.b;
    return fabric * (1.0 - min(cover, 1.0) * fade) + paint * (fade / max(1.0, cover));
}

int material();
#include "knitwear.glsl"
#include "street_fabrics.glsl"
#include "zones.glsl"

// Wrap the front and back panels towards the side seams in the bind pose.
vec3 fabricColor() {
    if (pass == 1) return vec3(1.0);
    int variant = max(0, int(detail.w) - 1);
    int panel = (variant >> 13) & 3;
    int role = panel != 0 ? 0 : int(round(secondary.x));
    // Inside a fold, the reverse of the cloth shares the unprinted, shaded dye of its facing.
    bool reverse = !gl_FrontFacing && (uv.x < -0.75 || (role <= 2 && tint.g > 0.0 && tint.g < 1.0));
    if (reverse || (role == 6 && !hide()) || (role == 7 && uv.x < -0.75)) return colDiffuse.rgb * 0.44;
    // Bindings and lapels are cut from the same hide. Only the shell can carry a painted pattern.
    if (hide() && (role != 0 || (material() == 0 && (variant & 127) == 0))) return leatherColor(role, colDiffuse.rgb);
    int id = (role >= 1 && role <= 4) ? 128 + role : 1 + (variant & 127);
    vec4 tile = fabricTiles[id - 1];
    vec2 radial = vec2(rest.x, (rest.z + 0.025) * 1.35);
    float side = 1.0 - abs(radial.y) * inversesqrt(dot(radial, radial) + 0.0001);
    float along = rest.x * (1.0 + 0.56 * side);
    if (role == 2) along = rest.x + rest.y + rest.z;
    vec2 at = vec2(along, -rest.y) * tile.w;
    // Centre the spiral and the sunburst between the shoulders.
    if (id == 113 || id == 115) at.x += 0.5;
    vec2 du = dFdx(at), dv = dFdy(at);
    vec2 across = vec2(dFdx(secondary.y), dFdy(secondary.y));
    if (role == 3 && dot(across, across) > 0.0) {
        at.y = 0.99 - 0.98 * secondary.y;
        du.y = -0.98 * across.x;
        dv.y = -0.98 * across.y;
#ifndef RPC_GPU
        // GL uses isotropic filtering on rigs. Split narrow hems across two shorter footprints.
        float height = length(vec2(du.y, dv.y));
        float width = max(length(vec2(du.x, dv.x)), 1.0 / (0.75 * tile.z));
        if (height > width && height < 0.125) {
            float split = smoothstep(width, 2.0 * width, height) * (1.0 - smoothstep(0.08, 0.125, height));
            vec2 shift = vec2(0.0, 0.25 * height * split);
            du.y *= 1.0 - 0.5 * split;
            dv.y *= 1.0 - 0.5 * split;
            vec3 ink = 0.5 * (fabricMask(texture0, tile, at - shift, du, dv) + fabricMask(texture0, tile, at + shift, du, dv));
            return clamp(fabricDye(id, colDiffuse.rgb, ink), 0.0, 1.0);
        }
#endif
    }
    vec3 relief = fabricMask(texture0, tile, at, du, dv);
    vec4 zone = zones[zoneOf(role)];
    if (zone.w > 0.0 && zoneOf(role) != 0) return zoneTrim(zone, role, relief, at / tile.w, du / tile.w, dv / tile.w);
    vec3 fabric = clamp(fabricDye(id, colDiffuse.rgb, relief), 0.0, 1.0);
    if (role >= 9 && role <= 13) return shiftPanel(role, fabric, along);
    int sock = (variant >> 17) & 7;
    if (panel == 1 && sock != 0) return knitSock(sock, fabric, (variant & 32768) != 0);
    int decal = (variant >> 7) & 63;
    if (zone.w > 1.0) {
        fabric = zoneCloth(int(zone.w), fabric, at / tile.w, du / tile.w, dv / tile.w);
        if (decal == 0 || decal > 32) return fabric;
    }
    // A chosen cloth replaces the one that came with the cut, but keeps its print, graphic, seams and buttons.
    if (material() > 0 && (role == 0 || role == 8) && (decal == 0 || decal > 32)) {
        return decal == 42 ? headline(fabric, (variant & 32768) != 0) : fabric;
    }
    if (decal > 32) return streetFabric(decal, role, variant, fabric, along);
    if (role == 0 && decal > 0 && decal <= 32) {
        return shirtPrint(fabric, decal - 1, (variant & 32768) != 0, (variant & 65536) != 0);
    }
    if (panel == 2) fabric *= 1.0 + 0.13 * layerRib(along, 0.0040);
    if (panel == 3) {
        float ribs = layerRib(along, 0.0058);
        float trough = layerRib(along, 0.0116);
        fabric *= 1.0 - 0.086 * ribs + 0.105 * trough;
    }
    // A broad light strip and a cool edge reflection follow the lacquered shell.
    if (uv.x < -0.75 && role == 8) {
        vec3 n = normalize(normal), v = -normalize(offset);
        vec3 ray = reflect(-v, n);
        float edge = 1.0 - clamp(dot(n, v), 0.0, 1.0);
        float band = dot(ray, vec3(0.82, 0.14, 0.55));
        float glint = 0.25 / (1.0 + 26.0 * band * band) + 0.32 / (1.0 + 188.0 * band * band);
        float rim = 0.20 * smoothstep(0.88, 0.995, abs(dot(ray.xz, vec2(0.80, 0.60))));
        return mix(0.77 * fabric, vec3(0.87, 0.92, 1.0), glint + rim + 0.27 * edge * edge);
    }
    if (role == 5) return sequins(fabric, vec2(along, -rest.y), secondary.y);
    int finish = (variant >> 20) & 7;
    if (finish >= 4) return hide() ? leatherColor(role, fabric) : fabric;
    if (finish != 0) return fabricFinish(finish, role, id, fabric);
    return fabric;
}
