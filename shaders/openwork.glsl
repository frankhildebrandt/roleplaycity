// Nets, lace, crochet and chain mail are drawn as threads around holes. All sizes are in metres.
bool openwork(int cloth) {
    return (cloth >= CROCHET && cloth <= DIAMONDS) || cloth == CHAIN;
}

float pixelSize() {
    return max(max(length(dFdx(rest)), length(dFdy(rest))), 1e-6);
}

// Coverage of a line or a disc from the distance to its middle.
float drawn(float away, float radius) {
    return clamp((radius - away) / pixelSize() + 0.5, 0.0, 1.0);
}

float scattered(vec2 cell) {
    return fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5453);
}

// Knotted diamonds, a little taller than wide.
float netting(vec2 p, float size, float radius) {
    vec2 q = vec2(p.x + 0.8 * p.y, p.x - 0.8 * p.y) / size;
    vec2 away = abs(fract(q) - 0.5) * size * 0.78;
    float line = drawn(min(away.x, away.y), radius);
    float knot = drawn(length(away), 2.1 * radius);
    return mix(min(1.0, 2.6 * radius / size * 2.0), max(line, knot), resolved(size));
}

// Hexagonal tulle, the ground of most lace.
float tulle(vec2 p, float size) {
    vec2 row = vec2(1.0, 1.7320508) * size;
    vec2 a = mod(p, row) - 0.5 * row, b = mod(p + 0.5 * row, row) - 0.5 * row;
    vec2 q = abs(dot(a, a) < dot(b, b) ? a : b);
    float away = 0.5 * size - max(q.x, 0.5 * q.x + 0.8660254 * q.y);
    // Fade to the average yarn area as a curved cell approaches the pixel grid.
    float pixel = max(max(length(dFdx(p)), length(dFdy(p))), 1e-6);
    float radius = 0.065 * size;
    float yarn = clamp((radius - away) / pixel + 0.5, 0.0, min(1.0, 2.0 * radius / pixel));
    return mix(yarn, 0.24, smoothstep(0.24, 0.78, pixel / size));
}

// A rosette of six petals with an eyelet. Fine gaps part the petals.
float rosette(vec2 p, float size, float turn) {
    float r = length(p) / size;
    if (r > 1.1) return 0.0;
    float angle = atan(p.y, p.x) + turn;
    float petal = abs(cos(3.0 * angle));
    float edge = 0.46 + 0.54 * sqrt(petal);
    float body = drawn((r - edge) * size, 0.0);
    float vein = drawn(abs(petal - 0.985) * 0.12 * size, 0.00025) * step(0.42, r) * step(r, 0.78);
    float gap = drawn(petal * r * size * 0.33, 0.00035) * step(0.30, r);
    float eyelet = drawn(abs(r - 0.21) * size, 0.045 * size);
    return body * (1.0 - max(gap, max(eyelet, 0.7 * vein)));
}

float florals(vec2 p) {
    vec2 q = p / 0.046;
    vec2 a = floor(q), b = floor(q + 0.5);
    float large = rosette((q - a - 0.5) * 0.046, 0.0175, 6.28 * scattered(a));
    float small = rosette((q - b) * 0.046, 0.0125, 6.28 * scattered(b + 17.0));
    return max(large, small);
}

// A pointed leaf along the first axis.
float leaf(vec2 p, float size) {
    float along = p.x / size;
    float width = 0.36 * size * (1.0 - along * along);
    float body = drawn(abs(p.y) - width, 0.0) * step(abs(along), 1.0);
    return body * (1.0 - 0.8 * drawn(abs(p.y), 0.0003) * step(along, 0.7));
}

// Winding stems with a leaf in each bend and a berry opposite to it.
float vines(vec2 p) {
    float column = floor(p.x / 0.038);
    vec2 q = vec2(p.x - (column + 0.5) * 0.038, p.y + 0.031 * mod(column, 2.0));
    float phase = q.y * 101.34;
    float bend = 0.0072 * sin(phase);
    float stem = drawn(abs(q.x - bend) / sqrt(1.0 + 0.53 * cos(phase) * cos(phase)), 0.0009);
    float turn = floor(q.y / 0.031);
    float side = mod(turn, 2.0) < 0.5 ? 1.0 : -1.0;
    vec2 at = vec2(-side * q.x, q.y - (turn + 0.5) * 0.031);
    vec2 up = vec2(at.x - 0.0035, at.y - 0.0035);
    float sprig = leaf(vec2(0.55 * up.x + 0.835 * up.y, 0.835 * up.x - 0.55 * up.y), 0.0098);
    vec2 down = vec2(at.x - 0.0050, at.y + 0.0085);
    sprig = max(sprig, leaf(vec2(0.80 * down.x - 0.60 * down.y, 0.60 * down.x + 0.80 * down.y), 0.0066));
    float berry = drawn(length(vec2(at.x + 0.0130, at.y)), 0.0019);
    return max(stem, max(sprig, berry));
}

float dots(vec2 p) {
    vec2 q = p / 0.013;
    vec2 near = min(abs(fract(q) - 0.5), 1.0);
    vec2 other = abs(fract(q + 0.5) - 0.5);
    return drawn(min(length(near), length(other)) * 0.013, 0.0019);
}

// Heavy cords form diamonds with a star in each. This lace has no tulle.
float diamonds(vec2 p) {
    vec2 q = vec2(p.x / 0.026, p.y / 0.036);
    vec2 cell = fract(vec2(q.x + q.y, q.x - q.y)) - 0.5;
    float cord = min(0.5 - abs(cell.x), 0.5 - abs(cell.y)) * 0.021;
    float ring = abs(length(cell) - 0.27) * 0.021;
    float spoke = min(abs(cell.x), abs(cell.y)) * 0.021;
    float shape = max(drawn(cord, 0.0014), max(drawn(ring, 0.0010), drawn(spoke, 0.0005)));
    return max(shape, drawn(length(cell) * 0.021, 0.0021));
}

// Rows of fans. Each one rests on the gaps of the row below.
float fans(vec2 p) {
    vec2 q = vec2(p.x / 0.024, p.y / 0.013);
    float row = floor(q.y);
    vec2 at = vec2((fract(q.x + 0.5 * mod(row, 2.0)) - 0.5) * 0.024, fract(q.y) * 0.013);
    float r = length(at), angle = atan(at.x, at.y);
    float ribs = drawn(abs(sin(4.0 * angle)) * r * 0.25, 0.00085) * step(r, 0.0115);
    float arcs = max(drawn(abs(r - 0.0112), 0.0013), drawn(abs(r - 0.0060), 0.0008));
    float chain = drawn(min(at.y, 0.013 - at.y), 0.0008);
    return max(max(ribs, arcs), max(chain, drawn(r, 0.0026)));
}

// One layer of rings, tilted so that each ring dips below its neighbour. Returns the height and the coverage.
vec2 rings(vec2 p, float tilt) {
    vec2 q = (fract(p / 0.0105) - 0.5) * 0.0105;
    float away = abs(length(q) - 0.0042) / 0.0011;
    float arch = sqrt(max(0.0, 1.0 - away * away));
    return vec2(0.0011 * arch + tilt * q.x, drawn(away * 0.0011, 0.0011));
}

vec3 chainMail(vec2 p) {
    vec2 a = rings(p, 0.22), b = rings(p + 0.00525, -0.22);
    float close = resolved(0.0105);
    vec2 top = a.y * (a.x + 0.01) > b.y * (b.x + 0.01) ? a : b;
    float cover = mix(0.80, max(a.y, b.y), close);
    return vec3(0.6 * top.x * top.y * close, (330.0 * top.x - 0.20) * close, cover);
}

// Relief in metres, shade and share of thread on one plane.
vec3 openWeave(int cloth, vec2 p) {
    if (cloth == CHAIN) return chainMail(p);
    if (cloth == CROCHET) {
        float yarn = mix(0.62, fans(p), resolved(0.013));
        float twist = cos((p.x + p.y) * 3600.0) * resolved(0.0018);
        return vec3(0.0009 * yarn * resolved(0.006), 0.10 * twist * yarn, yarn);
    }
    if (cloth == FINE_NET) return vec3(0.0, 0.0, tulle(p, 0.0026));
    if (cloth == NET) return vec3(0.0, 0.0, netting(p, 0.0085, 0.00042));
    if (cloth == WIDE_NET) return vec3(0.0, 0.0, netting(p, 0.0190, 0.00075));
    if (cloth == DIAMONDS) {
        float cord = mix(0.45, diamonds(p), resolved(0.021));
        return vec3(0.0005 * cord * resolved(0.005), 0.0, cord);
    }
    float motif = cloth == FLORAL ? florals(p) : cloth == VINES ? vines(p) : dots(p);
    float mean = cloth == FLORAL ? 0.48 : cloth == VINES ? 0.30 : 0.13;
    motif = mix(mean, motif, resolved(cloth == DOTTED ? 0.009 : 0.022));
    return vec3(0.0004 * motif * resolved(0.005), 0.06 * motif, max(0.94 * motif, tulle(p, 0.0019)));
}
