// Light wanders a little through skin before it leaves again, red the farthest. That softens the edge between light
// and shade and lets thin parts glow against the sun.
const vec3 drift = vec3(0.0036, 0.0016, 0.0011); // how far it wanders, in metres
const vec3 ember = vec3(0.40, 0.10, 0.06);       // what is left of it behind an ear
vec3 softness = vec3(0.0);   // of the edge between light and shade

// Light reaches around a tight bend such as the nose, but hardly around a cheek. A crease bends inwards and has
// nothing to reach around. Far away the pixels are coarser than the bends, so one value stands for the whole face.
void feelSkin(vec3 n) {
    vec3 x = dFdx(offset), y = dFdy(offset);
    float area = max(dot(x, x) + dot(y, y), 1e-12);
    float bend = clamp((dot(dFdx(n), x) + dot(dFdy(n), y)) / area, 0.0, 90.0);
    bend = mix(bend, 22.0, smoothstep(0.0015, 0.005, sqrt(area)));
    softness = drift * bend;
}

// The part of a light that a surface takes up. Without scattering, skin gets an equally soft edge everywhere.
// Red hardly reaches farther there, or a dim lamp would leave red blotches on the cheeks.
vec3 received(vec3 n, vec3 l) {
    float facing = dot(n, l);
    if (!skinSurface()) return vec3(max(facing, 0.0));
    if (skinDepth == 0.0) {
        vec3 wrap = vec3(0.36, 0.32, 0.30);
        return max((facing + wrap) / (1.0 + wrap), 0.0);
    }
    float soft = (facing + 0.2) / 1.2;
    return 0.5 * (soft + sqrt(soft * soft + softness * softness));
}

// Light from beside a cast shadow still arrives under its edge, red the most.
vec3 besideShade(float share) {
    if (skinDepth == 0.0 || !skinSurface()) return vec3(share);
    return share + vec3(0.55, 0.16, 0.05) * share * (1.0 - share);
}

// The sun behind an ear, a nostril or a finger. Moving the lookup out on the far side finds only thin parts lit,
// because the shadow of a whole head is still there.
vec3 sunThrough(vec3 n) {
    float behind = 0.15 - dot(n, sun);
    if (skinDepth == 0.0 || !skinSurface() || behind <= 0.0) return vec3(0.0);
    return ember * behind * sunlight(-n);
}
