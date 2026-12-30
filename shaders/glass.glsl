// Old panes are never quite flat. The bends are wide and shallow, because the mirrored houses across the street
// magnify them many times over: a finer grain would tear their image into single pixels. Each window also hangs a little
// askew, so neighbours mirror a different part of the sky.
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

// Outside light hardly returns from the room behind a pane, so the glass shows mostly what it mirrors.
vec3 paneColor(vec3 room, vec3 n, vec2 askew, vec3 v, float open, float visible) {
    n = paneNormal(n, askew);
    vec3 ray = reflect(-v, n);
    vec3 image = paneMirror(opposite(skyColor(ray), ray, 0.8) * mix(0.2, 1.0, open), ray);
    image += sunLight * visible * highlight(n, v, sun, 0.86) * 0.5;
    return mix(0.62 * room, image, 0.09 + 0.91 * fresnel(max(dot(n, v), 0.0)));
}
