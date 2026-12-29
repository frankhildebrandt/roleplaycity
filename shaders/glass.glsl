// Old panes are never quite flat. Large bends give each window its own piece of sky or of the houses opposite.
vec3 paneNormal(vec3 n) {
    Face face = faceOf(n, false);
    vec4 bend = noiseOn(face, 0.037), wave = noiseOn(face, 0.21);
    return tilt(n, face, 0.16 * (bend.ra - 0.5) + 0.035 * (wave.ra - 0.5));
}

// Outside light hardly returns from the room behind a pane, so the glass shows mostly what it mirrors.
vec3 paneColor(vec3 room, vec3 n, vec3 v, float open, float visible) {
    n = paneNormal(n);
    vec3 ray = reflect(-v, n);
    vec3 image = withEcho(opposite(skyColor(ray), ray, 0.8) * mix(0.2, 1.0, open), ray, 0.0);
    image += sunLight * visible * highlight(n, v, sun, 0.86) * 0.5;
    return mix(0.62 * room, image, 0.09 + 0.91 * fresnel(max(dot(n, v), 0.0)));
}
