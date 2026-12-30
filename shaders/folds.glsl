// Cloth gathers on the inside of a bent joint and lies flat on the outside. The folds are a relief in the bind pose, so
// they stay on their threads while the figure moves, and prints keep their shape.
#ifdef RPC_GPU
// Keep the structure in step with native/graphics/creases.hpp.
struct Crease {
    vec4 pivot;
    vec4 axis;
    vec4 bend;
};
layout(std140) uniform Folds {
    Crease creases[9];  // shoulder, elbow, hip and knee of the left side, then of the right one, and the waist
};
uniform vec2 foldSize;  // depth and width in metres, zero for everything that keeps its shape

// Smooth noise between -1 and 1 and how fast it changes along x.
vec2 strands(vec2 p) {
    vec2 i = floor(p), f = p - i;
    vec2 s = f * f * (3.0 - 2.0 * f);
    vec4 corner = vec4(grain(vec3(i, 3.7)), grain(vec3(i + vec2(1, 0), 3.7)),
                       grain(vec3(i + vec2(0, 1), 3.7)), grain(vec3(i + vec2(1, 1), 3.7)));
    vec2 ends = mix(corner.xy, corner.zw, s.y);
    return vec2(2.0 * mix(ends.x, ends.y, s.x) - 1.0, 12.0 * f.x * (1.0 - f.x) * (ends.y - ends.x));
}

// The slope and the shade of soft ridges between narrow valleys, at most one ridge per unit. Noise bends the
// folds, makes some of them strong and lets others end or stay away.
vec2 pleats(float across, float along) {
    vec2 drift = strands(vec2(0.45 * across + 1.7 * along, 7.0 * along));
    float turn = 3.14159 * (across + 1.15 * drift.x + 0.22 * sin(37.0 * along));
    float wave = sin(turn), height = smoothstep(-0.55, 0.75, drift.x);
    float ridge = sqrt(wave * wave + 0.02);
    float slope = 3.14159 * cos(turn) * (1.0 + 0.52 * drift.y) * wave / ridge;
    return height * vec2(1.25 * slope, 1.8 * exp(-5.0 * ridge));
}

// Folds run around the limb. They stand close together at the crook and spread towards the far side. A slack piece has
// wider and flatter ones. Return the way up their slopes and their shade.
vec4 gathered(Crease crease, float reach, float girth, float slack) {
    float strength = length(crease.bend.xyz);
    if (strength < 0.004) return vec4(0.0);
    vec3 p = rest - crease.pivot.xyz;
    float along = dot(p, crease.axis.xyz);
    vec3 around = p - along * crease.axis.xyz;
    float radius = length(around);
    vec3 crook = crease.bend.xyz / strength;
    float inside = dot(around, crook) / max(radius, 0.01);
    float share = strength / slack * smoothstep(-0.65, 0.50, inside) * (1.0 - smoothstep(0.35 * reach, reach, abs(along)))
                * (1.0 - smoothstep(0.65 * girth, girth, radius));
    if (share <= 0.0) return vec4(0.0);
    float spread = slack * foldSize.y * mix(1.9, 0.75, smoothstep(-0.6, 0.9, inside));
    vec2 fold = share * pleats(along / spread, dot(around, cross(crease.axis.xyz, crook)));
    return vec4(crease.axis.xyz * fold.x / spread, fold.y);
}

// A turned chest pulls folds from one hip to the opposite ribs.
vec4 twisted(Crease waist) {
    float strength = abs(waist.bend.w);
    if (strength < 0.004) return vec4(0.0);
    vec3 p = rest - waist.pivot.xyz;
    float side = 0.15 * atan(p.x, -p.z);
    float share = strength * (1.0 - smoothstep(0.05, 0.20, abs(p.y))) * (1.0 - smoothstep(0.20, 0.36, abs(side)));
    if (share <= 0.0) return vec4(0.0);
    float lean = 0.62 * sign(waist.bend.w);
    vec2 fold = share * pleats((0.78 * p.y + lean * side) / foldSize.y, 0.78 * side - lean * p.y);
    vec3 around = normalize(vec3(-p.z, 0.0, p.x));
    return vec4((vec3(0.0, 0.78, 0.0) + lean * around) * fold.x / foldSize.y, fold.y);
}

// A hanging skirt has its own way to fold around the legs, see skirt.glsl.
vec4 allFolds() {
    int side = rest.x < 0.0 ? 0 : 4;
    float reach = 0.055 + 2.6 * foldSize.y;
    vec4 sum = gathered(creases[side], reach, 0.15, 1.4) + gathered(creases[side + 1], reach, 0.12, 1.0);
    sum += gathered(creases[8], 0.17, 0.40, 1.5) + twisted(creases[8]);
    if (surface == 15 && uv.x < -0.75) return sum;
    sum += gathered(creases[side + 2], reach + 0.06, 0.24, 1.2) * smoothstep(0.0, 0.035, abs(rest.x));
    return sum + gathered(creases[side + 3], reach, 0.16, 1.0);
}

// Bend the normal along the folds and shade the valleys between them, steep ones the most. Far away, where they would only
// flicker, they fade.
void foldCloth(inout vec3 base, inout vec3 n) {
    if (clothFolds == 0.0 || foldSize.x == 0.0) return;
    vec3 right = dFdx(rest), down = dFdy(rest);
    float near = 1.0 - smoothstep(9.0, 14.0, length(offset));
    if (near == 0.0) return;
    vec4 fold = near * allFolds();
    n = sloped(n, foldSize.x * vec2(dot(fold.xyz, right), dot(fold.xyz, down)));
    base *= 1.0 - 0.5 * min(fold.w, 1.0) * min(5.0 * foldSize.x / foldSize.y, 1.0);
}
#else
void foldCloth(inout vec3 base, inout vec3 n) {}
#endif
