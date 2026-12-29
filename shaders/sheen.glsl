// How strongly a dry surface mirrors bright lights, one for paint, stone and wood. Metal tints its reflection.
// Plaster, grass and other rough grounds scatter so widely that almost nothing is left to see.
vec3 drySheen(vec3 base, float gloss, float metal) {
    return polish * smoothstep(0.04, 0.30, gloss) * mix(vec3(1.0), 25.0 * base, metal);
}

// Even rough asphalt shines when a low light skims over it towards the eye.
float skim(vec3 v, vec3 l) {
    float edge = 1.0 - sqrt(max(0.5 + 0.5 * dot(v, l), 0.0));
    float squared = edge * edge;
    return 1.0 + 14.0 * squared * squared * edge;
}

// A film of water covers the dry surface. Dry highlights fade before a surface turns away from the light.
vec3 glint(vec3 n, vec3 v, vec3 l, vec3 sheen, float film, float gloss) {
    vec3 dry = sheen * (1.6 * skim(v, l) * min(4.0 * max(dot(n, l), 0.0), 1.0));
    return max(dry, vec3(film)) * highlight(n, v, l, gloss);
}

// Smooth objects mirror the sky, metal in its own colour. Rough ones and rooms return the light around them.
// The image replaces the daylight on metal. It shows no lamps, so metal keeps those like any other paint.
vec3 softMirror(vec3 n, vec3 v, vec3 base, float gloss, float metal, float open) {
    vec3 ray = reflect(-v, n), front = mix(vec3(0.04), base, metal);
    float edge = 1.0 - clamp(dot(n, v), 0.0, 1.0);
    vec3 fresnel = front + (max(vec3(gloss * gloss), front) - front) * pow(edge, 5.0);
    vec3 image = mix(ambientLight(ray, open), skyMirror(ray, 0.6), gloss * open);
    if (gloss > 0.45) {
        vec4 found = echo(ray, 0.35 * (1.0 - gloss));
        image = mix(image, found.rgb, found.a * smoothstep(0.45, 0.70, gloss));
    }
    return fresnel * image * max(metal, smoothstep(0.20, 0.90, gloss));
}
