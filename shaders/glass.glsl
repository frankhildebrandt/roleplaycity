// Old panes are never quite flat. The bends are wide and shallow, because the mirrored houses across the street
// magnify them many times over: a finer grain would tear their image into single pixels. Each window also hangs a little
// askew, see askewOf in blinds.glsl, so neighbours mirror a different part of the sky. Across town they
// differ less, or a facade would turn into a mosaic.
vec3 paneNormal(vec3 n, vec2 askew) {
    Face face = faceOf(n, false);
    vec2 bend = textureLod(noiseMap, pattern(face, 0.037), 4.0).ra;
    vec2 wave = textureLod(noiseMap, pattern(face, 0.21), 4.0).ra;
    return tilt(n, face, 0.05 * (bend - 0.5) + 0.006 * (wave - 0.5) + askew);
}

// A distant pane covers so few pixels that the houses in it would only be specks. There the plain image remains.
vec3 paneMirror(vec3 image, vec3 ray) {
    vec4 found = echo(ray, 0.01);
    return mix(image, found.rgb, found.a * (1.0 - smoothstep(28.0, 60.0, length(offset))));
}

// Trees and houses across the garden or the street end in a ragged line. Upper storeys look over them into the sky.
vec3 outlook(vec3 ray) {
    float crest = 0.20 * textureLod(noiseMap, ray.xz * 1.9 + 0.5, 2.0).r - 0.05;
    float town = 0.85 * (1.0 - smoothstep(25.0, 90.0, position.y));
    vec3 walls = (0.19 * domeLight + 0.07 * sunLight) * vec3(0.85, 1.0, 0.80);
    return mix(skyColor(ray), walls, town * (1.0 - smoothstep(crest - 0.03, crest + 0.03, ray.y)));
}

// Klint has a row of houses across every street, 22 metres away and 14 metres wide each. Low panes mirror their fronts and
// windows, high ones the sky above their flat roofs. The facing of the wall keeps the row in its place.
vec3 streetOutlook(vec3 ray, vec3 facing) {
    vec3 met = position + ray * 22.0 / max(dot(ray, facing), 0.2);
    float along = dot(met.xz, vec2(facing.z, -facing.x)), pick = grain(vec2(floor(along / 14.0), 17.0));
    float roof = 9.0 + 32.0 * pick * pick, lit = max(-dot(ray.xz, sun.xz), 0.0) * smoothstep(0.2, 0.8, met.y / roof);
    vec2 bay = abs(fract(vec2(along / 2.8, met.y / 3.3)) - 0.5);
    float hole = (1.0 - smoothstep(0.22, 0.30, max(bay.x, bay.y))) * (1.0 - smoothstep(30.0, 90.0, length(offset)));
    vec3 front = mix(vec3(0.95, 0.62, 0.48), vec3(0.95, 0.90, 0.80), fract(7.0 * pick)) * (1.0 - 0.5 * hole);
    front *= 0.16 * domeLight + 0.22 * sunLight * lit;
    return mix(skyColor(ray), front, 1.0 - smoothstep(roof - 0.5, roof + 0.5, met.y));
}

// Outside light hardly returns from the room behind a pane. The shine is the share it mirrors even from straight ahead.
vec3 paneColor(vec3 room, vec3 n, vec2 askew, float shine, bool street, vec3 v, float open, float visible) {
    vec3 facing = n;
    n = paneNormal(n, askew);
    vec3 ray = reflect(-v, n);
    vec3 image = paneMirror((street ? streetOutlook(ray, facing) : outlook(ray)) * mix(0.2, 1.0, open), ray);
    image += sunLight * visible * highlight(n, v, sun, 0.86) * 0.5;
    return mix(0.68 * room, image, shine + (1.0 - shine) * fresnel(max(dot(n, v), 0.0)));
}
