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

// Outside the camera image a polished surface still separates floor, openings and ceiling.
// Use the direction of the reflected ray, widening the transitions on brushed metal.
vec3 metalSurroundings(vec3 ray, float gloss, float open) {
    float blur = 0.012 + 0.44 * (1.0 - gloss);
    vec3 floorLight = vec3(0.20, 0.16, 0.12) * (domeLight + 0.45 * sunLight * max(sun.y, 0.0));
    vec3 wall = 0.045 * domeLight + 0.012 * sunLight;
    vec3 ceiling = 0.38 * domeLight + 0.055 * sunLight;
    float height = ray.y;
    float opening = smoothstep(-0.09 - blur, -0.09 + blur, height)
                  * (1.0 - smoothstep(0.38 - blur, 0.38 + blur, height));
    float exposureToSky = surroundings(ray * 3.0).x;
    vec3 room = mix(wall, ceiling, smoothstep(0.38 - blur, 0.38 + blur, height));
    room += opening * (0.32 + 1.8 * exposureToSky) * (domeLight + 0.22 * sunLight);
    vec3 upper = mix(room, skyMirror(ray, 0.6), open);
    return mix(floorLight, upper, smoothstep(-0.40 - blur, -0.40 + blur, height));
}

// Use reflections from the last frame wherever the reflected scene was actually visible.
vec3 softMirror(vec3 n, vec3 v, vec3 base, float gloss, float metal, float open) {
    vec3 ray = reflect(-v, n), front = mix(vec3(0.04), base, metal);
    float edge = 1.0 - clamp(dot(n, v), 0.0, 1.0);
    vec3 fresnel = front + (max(vec3(gloss * gloss), front) - front) * pow(edge, 5.0);
    vec3 image = mix(ambientLight(ray, open), skyMirror(ray, 0.6), gloss * open);
    float polished = metal * smoothstep(0.55, 0.89, gloss);
    if (polished > 0.0) image = mix(image, metalSurroundings(ray, gloss, open), polished);
    if (gloss > 0.45) {
        vec4 found = echo(ray, 0.35 * (1.0 - gloss));
        image = mix(image, found.rgb, found.a * smoothstep(0.45, 0.70, gloss));
    }
    return fresnel * image * max(metal, smoothstep(0.20, 0.90, gloss));
}
