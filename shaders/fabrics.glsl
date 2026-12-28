// Centre and side in atlas texels, then repeats per metre. The last row is reserved for trim.
const vec4 fabricTiles[20] = vec4[20](
    vec4( 64,  64, 128, 10), vec4(192,  64, 128, 10), vec4( 64, 192, 128, 12), vec4(192, 192, 128, 10),
    vec4(896, 128, 256,  4), vec4(320,  64, 128, 10), vec4(448,  64, 128, 10), vec4(320, 192, 128, 10),
    vec4(128, 384, 256,  5), vec4(384, 384, 256, 4.5), vec4(640, 384, 256,  4), vec4(768, 768, 512,  7),
    vec4(128, 640, 256,  6), vec4(384, 640, 256,  5), vec4(128, 896, 256,  6), vec4(384, 896, 256,  5),
    vec4(448, 192, 128, 12), vec4(576,  64, 128, 12), vec4(896, 384, 256, 12), vec4(704,  64, 128, 28)
);

// Use unwrapped gradients. Fade to the tile's own last mip before a tap can leave its repeated border.
vec3 fabricMask(vec4 tile, vec2 at, vec2 dx, vec2 dy) {
    vec2 center = tile.xy / 1024.0;
    float span = 0.75 * tile.z / 1024.0;
    vec2 coord = center + span * (fract(at) - 0.5);
    vec3 ink = textureGrad(texture0, coord, span * dx, span * dy).rgb;
    float footprint2 = max(dot(dx, dx), dot(dy, dy));
    if (footprint2 < 0.015625) return ink;
    vec3 mean = textureLod(texture0, center, log2(tile.z)).rgb;
    return mix(ink, mean, smoothstep(0.015625, 0.10, footprint2));
}

// Two inks on a dyed ground. The third channel holds relief, or green leaves on botanical prints.
vec3 fabricDye(int id, vec3 ink) {
    vec3 dye = colDiffuse.rgb;
    bool pale = dot(dye, vec3(0.26, 0.63, 0.11)) > 0.52;
    vec3 thread = pale ? vec3(0.105, 0.17, 0.255) : vec3(0.975, 0.941, 0.847);
    vec3 accent = pale ? vec3(0.83, 0.36, 0.14) : vec3(0.98, 0.69, 0.29);
    if (id == 10 || id == 11) {
        vec3 flower = dye.r > dye.b + 0.12 && !pale ? vec3(1.0, 0.72, 0.28) : vec3(0.92, 0.25, 0.26);
        vec3 leaf = pale ? vec3(0.14, 0.35, 0.28) : vec3(0.58, 0.75, 0.49);
        return mix(dye, thread, ink.r) + ink.g * (flower - dye) + ink.b * (leaf - dye);
    }
    if (id == 12 || id == 19) {
        thread = mix(dye, thread, 0.9);
        accent = vec3(0.99, 0.96, 0.90);
    }
    if (id >= 13 && id <= 16) {
        thread = pale ? vec3(0.087, 0.065, 0.135) : vec3(0.84, 0.81, 0.88);
        if (id != 16) accent = pale ? vec3(0.53, 0.06, 0.18) : vec3(0.95, 0.19, 0.31);
    }
    return (mix(dye, thread, ink.r) + ink.g * (accent - dye)) * (0.50 + ink.b);
}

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

// Wrap the front and back panels towards the side seams in the bind pose.
vec3 fabricColor() {
    if (pass == 1) return vec3(1.0);
    int role = int(round(secondary.x));
    int id = role >= 1 && role <= 4 ? 16 + role : clamp(int(detail.w), 1, 16);
    vec4 tile = fabricTiles[id - 1];
    vec2 radial = vec2(rest.x, (rest.z + 0.025) * 1.35);
    float side = 1.0 - abs(radial.y) * inversesqrt(dot(radial, radial) + 0.0001);
    float along = rest.x * (1.0 + 0.56 * side);
    if (id == 18) along = rest.x + rest.y + rest.z;
    vec2 at = vec2(along, -rest.y) * tile.w;
    vec2 du = dFdx(at), dv = dFdy(at);
    vec2 across = vec2(dFdx(secondary.y), dFdy(secondary.y));
    if (id == 19 && dot(across, across) > 0.0) {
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
            vec3 ink = 0.5 * (fabricMask(tile, at - shift, du, dv) + fabricMask(tile, at + shift, du, dv));
            return clamp(fabricDye(id, ink), 0.0, 1.0);
        }
#endif
    }
    vec3 fabric = clamp(fabricDye(id, fabricMask(tile, at, du, dv)), 0.0, 1.0);
    if (role == 5) return sequins(fabric, vec2(along, -rest.y), secondary.y);
    return fabric;
}
