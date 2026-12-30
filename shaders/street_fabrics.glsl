#include "grain.glsl"

// Special cuts share the regular swatches. The print and each binding stay in the bind pose.
vec3 polishedHide(vec3 dye) {
    vec3 n = normalize(normal), v = -normalize(offset);
    vec3 spec = reflect(-v, n);
    float band = dot(spec, vec3(0.82, 0.18, 0.54));
    float edge = 1.0 - clamp(abs(dot(n, v)), 0.0, 1.0);
    float light = 0.11 / (1.0 + 26.0 * band * band) + 0.16 / (1.0 + 230.0 * band * band);
    return mix(0.79 * dye, vec3(0.86, 0.91, 1.0), light + 0.22 * edge * edge);
}

// Worn leather scatters most of the light. A fine grain breaks up the broad sheen, seams stay in its own tone.
vec3 mattHide(int role, vec3 dye) {
    vec3 n = normalize(normal), v = -normalize(offset);
    float band = dot(reflect(-v, n), vec3(0.82, 0.18, 0.54));
    float edge = 1.0 - clamp(abs(dot(n, v)), 0.0, 1.0);
    if (role == 4) return vec3(0.36, 0.37, 0.39) + 0.34 / (1.0 + 9.0 * band * band);
    float close = 1.0 - smoothstep(0.0007, 0.0024, length(fwidth(rest)));
    float grain = close > 0.0 ? close * tissue(rest * 640.0) : 0.0;
    float sheen = (0.055 + 0.05 * grain) / (1.0 + 7.0 * band * band) + 0.07 * edge * edge;
    vec3 hide = dye * (0.96 + 0.22 * grain);
    return mix(role == 2 ? mix(hide, vec3(0.62, 0.61, 0.60), 0.17) : hide, vec3(0.80, 0.82, 0.86), sheen);
}

// Warp and weft aligned to the cut, with the smaller threads vanishing below pixel size.
vec3 checkKnit(vec3 base, vec2 st, bool vest) {
    vec2 p = st * (vest ? 34.0 : 25.0);
    vec2 line = abs(fract(p + 0.5) - 0.5);
    vec2 pixel = fwidth(p) * 0.5 + 0.0001;
    vec2 fine = 1.0 - smoothstep(vec2(0.027) - pixel, vec2(0.027) + pixel, line);
    vec2 bar = 1.0 - smoothstep(vec2(0.18) - pixel, vec2(0.18) + pixel, line);
    float fade = 1.0 - smoothstep(0.12, 0.52, max(pixel.x, pixel.y));
    if (!vest) return base * (0.90 + (0.10 - 0.13 * (fine.x + fine.y) - 0.083 * (bar.x + bar.y)) * fade);
    vec2 cell = fract(p);
    float twill = step(0.5, fract((p.x + p.y) * 2.0));
    float ink = (step(0.5, cell.x) + step(0.5, cell.y) + twill) >= 2.0 ? 1.0 : 0.0;
    return mix(base, vec3(0.96, 0.91, 0.82), mix(0.5, ink, fade));
}

vec3 denimWash(vec3 dye, int role, float along) {
    if (role == 4) return vec3(0.83, 0.60, 0.36);
    if (role == 2) {
        float dash = smoothstep(-0.3, 0.1, layerRib(along, 0.008));
        return mix(dye, vec3(0.94, 0.87, 0.73), 0.24 + 0.53 * dash);
    }
    float fade = layerRib(rest.y + 0.018 * sin(21.0 * along), 0.043);
    float slub = layerRib(along * 0.77 + rest.y, 0.0025);
    float ankle = 1.0 - smoothstep(0.11, 0.19, abs(rest.y - 0.48));
    if (role == 1) return colDiffuse.rgb * 0.83;
    return dye * (1.02 + 0.12 * slub + 0.044 * ankle * fade);
}

vec3 boxerPrint(int choice, int role, vec3 fabric, float along) {
    if (role == 1 || choice == 1) return fabric;
    vec2 st = vec2(along, -rest.y) * vec2(11.0, 11.5);
    vec4 ink = texture(fabricSheet, st);
    if (choice == 2) return mix(fabric, vec3(0.86, 0.035, 0.13), ink.b);
    if (choice == 3) return mix(fabric, vec3(0.96, 0.74, 0.04), ink.a);
    return checkKnit(fabric, st * 0.07, false);
}

// Screen print only on the front jersey. The chest placement follows each adult block.
vec3 headline(vec3 fabric, bool second) {
    float width = second ? 0.211 : 0.226;
    vec2 p = vec2(-rest.x / width, ((second ? 1.228 : 1.328) - rest.y) / 0.210);
    vec2 st = p + vec2(0.5, 0.0);
    float ink = texture(fabricSheet, st).r;
    if (rest.z > -0.051 || min(st.x, st.y) < 0.0 || max(st.x, st.y) > 1.0) return fabric;
    vec3 printDye = dot(colDiffuse.rgb, vec3(0.32, 0.58, 0.1)) > 0.42 ? vec3(0.055, 0.046, 0.047) : vec3(0.94);
    return mix(fabric, printDye, ink);
}

// Wrap the ribs around the body and each sleeve in the bind pose, so they never bunch up at the sides.
float knitCourse(bool second) {
    float shoulder = second ? 1.354 : 1.454, width = second ? 0.163 : 0.192;
    float x = abs(rest.x), drop = shoulder - rest.y;
    if (x < width + 0.008 + 0.42 * max(0.0, drop)) return 0.165 * atan(rest.x, -0.020 - rest.z);
    float across = 0.74 * (x - width) - 0.67 * drop;
    float bend = max(0.0, 0.67 * (x - width) + 0.74 * drop - 0.23);
    return 0.055 * atan(across, -0.022 - 0.78 * bend - rest.z);
}

// Soft boucle loops with a twisted cable every few centimetres. The bindings carry plain, deep ribs.
vec3 slouchKnit(int role, vec3 fabric, bool second) {
    if (role == 2 || role == 3) return vec3(0.99, 0.98, 0.95);
    float course = knitCourse(second);
    if (role == 1) return colDiffuse.rgb * (0.90 + 0.20 * layerRib(course, 0.0072));
    vec2 loop = vec2(course, rest.y) / 0.0042;
    vec2 cell = floor(loop), part = fract(loop);
    part *= part * (3.0 - 2.0 * part);
    vec4 tuft = fract(sin(vec4(cell.x, cell.x + 1.0, cell.x, cell.x + 1.0) * 12.99 +
                          vec4(cell.y, cell.y, cell.y + 1.0, cell.y + 1.0) * 78.23) * 437.585);
    float nap = mix(mix(tuft.x, tuft.y, part.x), mix(tuft.z, tuft.w, part.x), part.y) - 0.5;
    nap *= 1.0 - smoothstep(0.35, 1.0, max(fwidth(loop.x), fwidth(loop.y)));
    float cable = pow(abs(layerRib(course + 0.0016 * sin(rest.y * 390.0), 0.040)), 12.0);
    return fabric * (1.02 + 0.15 * nap + 0.035 * layerRib(course, 0.0080) - 0.11 * cable);
}

// Suits bind dark cloth in its own tone. Seams and buttons are a shade lighter, so lapels and pockets stay readable.
vec3 suitTrim(int role, vec3 trim) {
    vec3 dye = colDiffuse.rgb;
    bool pale = dot(dye, vec3(0.26, 0.63, 0.11)) > 0.52;
    if (role == 0 || pale) return trim;
    return mix(0.86 * dye, trim, role == 1 ? 0.09 : 0.27);
}

// Signed distance to a heart that stands on its tip. It is one unit tall.
float heartEdge(vec2 p) {
    p.x = abs(p.x);
    if (p.x + p.y > 1.0) return length(p - vec2(0.25, 0.75)) - 0.35355;
    vec2 a = p - vec2(0.0, 1.0), b = p - 0.5 * max(p.x + p.y, 0.0);
    return sqrt(min(dot(a, a), dot(b, b))) * sign(p.x - p.y);
}

// Smooth value noise in cells of one unit.
float lint(vec2 p) {
    vec2 cell = floor(p), part = fract(p);
    part *= part * (3.0 - 2.0 * part);
    return mix(mix(grain(cell), grain(cell + vec2(1.0, 0.0)), part.x),
               mix(grain(cell + vec2(0.0, 1.0)), grain(cell + 1.0), part.x), part.y);
}

// Pale and dark threads mottle a stonewashed twill. Creases fan out from the crotch and the thighs are worn lighter.
vec3 stonewash(vec3 dye, float blur) {
    float cloud = lint(uv * vec2(34.0, 13.0)) - 0.5;
    float mottle = lint(uv * vec2(260.0, 170.0)) - 0.5;
    float slub = (lint(uv * vec2(900.0, 120.0)) - 0.5) * (1.0 - smoothstep(0.0008, 0.0035, blur));
    float twill = layerRib(uv.x + 0.6 * uv.y, 0.0019) * (1.0 - smoothstep(0.0003, 0.0009, blur));
    float thigh = exp(-pow((uv.x + 0.075) / 0.045, 2.0)) * smoothstep(0.02, 0.16, uv.y) * (1.0 - smoothstep(0.42, 0.68, uv.y));
    float fan = uv.y + 0.55 * uv.x + 0.012 * lint(uv * vec2(40.0, 60.0));
    float lap = smoothstep(-0.20, -0.12, uv.x) * (1.0 - smoothstep(-0.06, -0.015, uv.x))
              * smoothstep(-0.06, -0.02, uv.y) * (1.0 - smoothstep(0.05, 0.12, uv.y));
    float crease = lap * (pow(0.5 + 0.5 * layerRib(fan, 0.024), 3.0) - 0.3);
    return dye * (0.80 + 0.24 * cloud + 0.34 * mottle + 0.30 * slub + 0.05 * twill + 0.26 * thigh + 0.24 * crease);
}

// Washed denim sewn in its own tone. Frayed hearts run down the outside of either leg.
// The cloth carries the arc from the side seam and the depth below the hip, both in metres.
vec3 heartDenim(vec3 dye, int role, float along) {
    if (role == 4) return vec3(0.80, 0.81, 0.82);
    if (role == 2) return colDiffuse.rgb * (0.52 + 0.34 * smoothstep(-0.3, 0.1, layerRib(along, 0.008)));
    float blur = fwidth(uv.x) + fwidth(uv.y);
    dye = stonewash(role == 0 ? dye : colDiffuse.rgb, blur);
    if (role == 1) return dye * (0.93 + 0.16 * lint(uv * vec2(210.0, 90.0)));
    float left = step(0.0, rest.x), row = floor((uv.y - 0.035 - 0.045 * left) / 0.132);
    if (row < 0.0 || row > 5.0) return dye;
    float odd = mod(row + left, 2.0);
    vec2 middle = vec2(mix(-0.082, -0.022, odd), 0.101 + 0.045 * left + 0.132 * row);
    float turn = mix(-0.30, 0.34, odd) + 0.24 * (grain(vec2(row + 3.0, left + 7.0)) - 0.5);
    vec2 at = (uv - middle) * vec2(rest.x < 0.0 ? -1.0 : 1.0, -1.0);
    at = vec2(cos(turn) * at.x - sin(turn) * at.y, sin(turn) * at.x + cos(turn) * at.y);
    float size = 0.092 + 0.014 * grain(vec2(row, left));
    float edge = size * heartEdge(at / size + vec2(0.0, 0.52));
    // Loose threads leave the raw edge at uneven lengths. They melt into an even band at a distance.
    float fray = 0.0044 * (lint(uv * 1500.0) - 0.5) + 0.0084 * (lint(uv * 330.0) - 0.5);
    float soft = 0.0008 + 0.7 * blur;
    float thread = 1.0 - smoothstep(0.0052 - soft, 0.0052 + soft, abs(edge + fray));
    float inside = 1.0 - smoothstep(-soft, soft, edge);
    // Some hearts are backed with black cloth, the others frame the bare denim.
    float backed = step(0.5, grain(vec2(3.0 * row + 1.0, 5.0 * left + 2.0)));
    dye *= 1.0 - inside * mix(0.10, 0.66, backed);
    return mix(dye, vec3(0.90, 0.89, 0.86), 0.92 * thread);
}

// The contrast blazer cuts collar, lapels and pocket flaps from black cloth, whatever the chosen dye and pattern.
vec3 blackFacing(int role, vec3 fabric, float along) {
    if (role == 0) return fabric;
    if (role == 1) return mix(colDiffuse.rgb, fabric, 0.09);
    float twill = layerRib(along + rest.y, 0.0036);
    vec3 cloth = vec3(0.047, 0.043, 0.048) * (1.0 + 0.24 * twill);
    if (role == 5) return cloth;
    return role == 2 ? vec3(0.085, 0.078, 0.082) : cloth * 1.7;
}

vec3 streetFabric(int style, int role, int variant, vec3 fabric, float along) {
    if (style == 33) return polishedHide(fabric * (role == 2 ? 0.65 : 1.0));
    if (style == 34) {
        vec3 knit = role == 0 ? fabric : colDiffuse.rgb * 0.92;
        return knit * (0.98 + 0.16 * layerRib(uv.x, 0.0092));
    }
    if (style == 35 && role == 1) return mix(colDiffuse.rgb, vec3(1.0, 0.92, 0.19), 0.52);
    if (style == 36) {
        if (role == 1) return colDiffuse.rgb * (0.59 + 0.13 * layerRib(uv.x, 0.0048));
        if (role == 2) return vec3(0.057, 0.047, 0.056);
        if (role == 4) return vec3(0.84, 0.66, 0.38) * (0.88 + 0.19 * layerRib(rest.y, 0.006));
        if (role == 5) return vec3(0.91, 0.85, 0.76);
        vec2 st = vec2(along + 0.45 * rest.z, -rest.y + 0.29 * rest.z) * 3.7;
        float shade = texture(fabricSheet, st).g;
        return mix(vec3(0.12, 0.024, 0.039), fabric, 0.07 + 0.95 * shade);
    }
    if (style == 37) return checkKnit(fabric, uv, false);
    if (style == 38) {
        if (role == 1) return colDiffuse.rgb * (1.1 + 0.16 * layerRib(uv.x, 0.005));
        if (role >= 2) return role == 4 ? vec3(0.75, 0.69, 0.61) : vec3(0.99, 0.98, 0.96);
        return checkKnit(fabric, uv, true);
    }
    if (style == 39) return polishedHide(role == 1 ? colDiffuse.rgb : fabric);
    if (style == 40) {
        if (role == 4) return vec3(0.94, 0.72, 0.37);
        if (role == 2) return vec3(0.06, 0.045, 0.05);
        if (role == 1) return polishedHide(0.88 * colDiffuse.rgb);
    }
    if (style == 41) return slouchKnit(role, fabric, (variant & 32768) != 0);
    if (style == 42 && role == 0) return headline(fabric, (variant & 32768) != 0);
    if (style == 43) return denimWash(fabric, role, along);
    if (style == 44) return role == 4 ? vec3(0.86, 0.86, 0.84) : polishedHide(fabric);
    if (style == 45) return boxerPrint(1 + (variant & 127), role, colDiffuse.rgb, along);
    if (style == 46) {
        float course = knitCourse((variant & 32768) != 0);
        float rib = layerRib(course, role == 0 ? 0.0058 : 0.0040);
        vec3 yarn = role == 0 ? fabric : colDiffuse.rgb;
        return yarn * (0.97 + 0.14 * rib);
    }
    if (style == 47) return suitTrim(role, fabric);
    if (style == 48) return blackFacing(role, fabric, along);
    if (style == 49) return mattHide(role, role == 0 ? fabric : colDiffuse.rgb);
    if (style == 51) {
        // Fine, slightly uneven ribs in soft jersey. The raised loops catch just enough light to read on black.
        float course = knitCourse((variant & 32768) != 0);
        float rib = layerRib(course + 0.0011 * lint(vec2(course * 160.0, rest.y * 34.0)), 0.0047);
        float loops = 0.55 + 0.9 * lint(vec2(course * 210.0, rest.y * 95.0));
        vec3 yarn = role == 0 ? fabric : colDiffuse.rgb;
        return role == 0 ? yarn * (1.0 + 0.30 * rib * loops) + 0.0085 * (1.0 + rib) * loops : yarn;
    }
    if (style == 50) return heartDenim(fabric, role, along);
    return fabric;
}
