// Cloth with a nap, only for models that ask for it with a tag of its own. Plain M.wear stays flat paint.
// Keep the tags in step with games/linden/scenery/materials.lua.
const int WOOL = 0x12, VELVET = 0x13;

// Pairs hold the brushed tufts first and the single fibres second.
struct Cloth {
    vec2 repeats;       // of the noise in a metre
    vec2 lean;          // how far they tilt the surface
    vec2 mottle;        // how far they change the colour
    float rib;          // how dark the furrows of the twill are
    float front, rim;   // brightness seen from the front and what the standing fibres add at a flat angle
};
const Cloth wool = Cloth(vec2(1.7, 9.0), vec2(0.22, 0.50), vec2(0.12, 0.36), 0.045, 0.97, 0.35);
const Cloth velvet = Cloth(vec2(0.9, 7.0), vec2(0.55, 0.45), vec2(0.08, 0.32), 0.0, 0.90, 1.0);

struct Woven {
    vec3 color, normal;
};

// Diagonal ribs 4 mm apart. They are gone before two pixels share one, so they never turn into a coarser pattern.
float twill(Face face) {
    const float scale = 112.0;
    const vec2 slant = vec2(2.0, 1.0);
    vec2 pace = scale * vec2(dot(slant, along(face, stepX)), dot(slant, along(face, stepY)));
    float seen = 1.0 - smoothstep(0.20, 0.42, length(pace));
    return seen > 0.0 ? seen * sin(6.2831853 * dot(slant, pattern(face, scale))) : 0.0;
}

// The tilt and the change of colour as seen on one plane of the world.
vec4 brushed(Cloth cloth, Face face, float share, vec2 seen) {
    if (share <= 0.0) return vec4(0.0);
    vec4 tuft = noiseOn(face, cloth.repeats.x) - 0.5;
    vec2 lean = seen.x * cloth.lean.x * vec2(tuft.r, tuft.a);
    float tone = seen.x * cloth.mottle.x * tuft.g;
    if (seen.y > 0.0) {
        vec4 fibre = noiseOn(face, cloth.repeats.y) - 0.5;
        lean += seen.y * cloth.lean.y * vec2(fibre.r, fibre.a);
        tone += seen.y * cloth.mottle.y * fibre.g;
    }
    if (cloth.rib > 0.0) tone += cloth.rib * twill(face);
    return share * vec4(face.side * lean.x + face.up * lean.y, tone);
}

// Folds turn gradually from one plane to the next, so no seam cuts through the nap. Most places need a single plane.
vec4 nap(Cloth cloth, vec3 n, vec2 seen) {
    const vec3 up = vec3(0.0, 1.0, 0.0);
    vec3 share = max(n * n - 0.2, 0.0);
    share /= dot(share, vec3(1.0));
    return brushed(cloth, Face(level.up, up), share.x, seen) + brushed(cloth, level, share.y, seen)
         + brushed(cloth, Face(level.side, up), share.z, seen);
}

// Dyed cloth without any gloss. The pile shines only by its own colour, more at a flat angle and less the paler it is,
// and it never returns more light than it gets. The shade of a fold in the paint stays.
Woven woven(int tag, vec3 color, vec3 n, vec3 view) {
    Cloth cloth = tag == VELVET ? velvet : wool;
    float pixel = sqrt(length(stepX) * length(stepY));
    vec2 seen = vec2(1.0 - smoothstep(0.005, 0.016, pixel), 1.0 - smoothstep(0.0010, 0.004, pixel));
    vec4 relief = seen.x > 0.0 ? nap(cloth, n, seen) : vec4(0.0);
    vec3 lean = vec3(relief.x, relief.y, relief.z);
    vec3 normal = normalize(n + lean - n * dot(n, lean));
    float edge = 1.0 - clamp(dot(normal, view), 0.0, 1.0);
    float pale = max(color.r, max(color.g, color.b));
    float shine = (1.0 + relief.w) * (cloth.front + cloth.rim * edge * edge * (1.0 - pale));
    return Woven(color * min(shine, 1.0 / max(pale, 0.01)), normal);
}
