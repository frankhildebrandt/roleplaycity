// Repeating patterns for the material recipes, ported from slop3.js (MIT, github.com/frankhildebrandt/slop3.js).
// Coordinates run from zero to one across a tile. Whole periods hide the seams, whole numbers in the hash
// give every graphics card the same picture.
float hashAt(ivec2 cell, int channel, int seed) {
    uint h = uint(seed) ^ uint(cell.x) * 374761393u ^ uint(cell.y) * 668265263u ^ uint(channel) * 1274126177u;
    h = (h ^ (h >> 16)) * 2246822519u;
    return float(h ^ (h >> 13)) / 4294967296.0;
}

// Coordinates may leave the tile by a few repeats, but the remainder of a negative number is undefined.
ivec2 wrap(ivec2 cell, ivec2 period) {
    return (cell + 32 * period) % period;
}

// Smooth value noise with its own period along each axis.
float field(vec2 uv, ivec2 period, int seed) {
    vec2 p = uv * vec2(period), t = smoothstep(0.0, 1.0, fract(p));
    ivec2 cell = ivec2(floor(p)), a = wrap(cell, period), b = wrap(cell + 1, period);
    return mix(mix(hashAt(a, 0, seed), hashAt(ivec2(b.x, a.y), 0, seed), t.x),
               mix(hashAt(ivec2(a.x, b.y), 0, seed), hashAt(b, 0, seed), t.x), t.y);
}

float noise(vec2 uv, int period, int seed) {
    return field(uv, ivec2(period), seed);
}

float fbm(vec2 uv, int period, int seed, int octaves, float gain) {
    float sum = 0.0, total = 0.0, weight = 1.0;
    for (int i = 0; i < octaves; ++i) {
        sum += weight * noise(uv, period << i, seed + 17 * i);
        total += weight;
        weight *= gain;
    }
    return sum / total;
}

vec2 warp(vec2 uv, int period, int seed, float strength) {
    return uv + strength * (vec2(noise(uv, period, seed), noise(uv, period, seed + 1)) - 0.5);
}

// Distance to the nearest scattered point, distance to the border between two of them and a number per cell.
struct Cell {
    float radius, boundary, id;
};

Cell cells(vec2 uv, ivec2 count, int seed) {
    vec2 p = uv * vec2(count);
    ivec2 cell = ivec2(floor(p));
    float nearest = 9.0, second = 9.0, id = 0.0;
    for (int i = 0; i < 9; ++i) {
        ivec2 at = cell + ivec2(i % 3, i / 3) - 1, key = wrap(at, count);
        vec2 from = p - vec2(at) - mix(vec2(0.15), vec2(0.85), vec2(hashAt(key, 0, seed), hashAt(key, 1, seed)));
        float d = dot(from, from);
        if (d < nearest) {
            second = nearest;
            nearest = d;
            id = hashAt(key, 2, seed);
        } else {
            second = min(second, d);
        }
    }
    return Cell(sqrt(nearest), sqrt(second) - sqrt(nearest), id);
}

// The topmost of many tapered marks, one per cell: how much it covers, its number and the place along it.
struct Mark {
    float cover, id, along;
};

// Sizes count in cells, up to two of them. A spread of one turns the marks every way.
Mark marks(vec2 uv, int period, int seed, vec2 size, float angle, float spread) {
    vec2 p = uv * float(period);
    ivec2 cell = ivec2(floor(p));
    Mark top = Mark(0.0, 0.0, 0.0);
    for (int i = 0; i < 9; ++i) {
        ivec2 at = cell + ivec2(i % 3, i / 3) - 1, key = wrap(at, ivec2(period));
        vec2 from = p - vec2(at) - vec2(hashAt(key, 0, seed), hashAt(key, 1, seed));
        float id = hashAt(key, 2, seed), turn = angle + (hashAt(key, 3, seed) - 0.5) * 6.2831853 * spread;
        vec2 axis = vec2(cos(turn), sin(turn));
        float along = 2.0 * dot(from, axis) / (size.x * (0.6 + 0.4 * id));
        float across = 2.0 * abs(from.y * axis.x - from.x * axis.y) / (size.y * max(1.0 - along * along, 0.001));
        float cover = abs(along) < 1.0 ? 1.0 - smoothstep(0.7, 1.0, across) : 0.0;
        if (cover > 0.0 && id >= top.id) top = Mark(cover, id, 0.5 + 0.5 * along);
    }
    return top;
}
