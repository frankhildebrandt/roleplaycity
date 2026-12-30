// The film pressed strong light into the last steps below white. Undo its curve to tell a lamp from paper. A white wall
// in the midday sun reaches 3 and goes only a little beyond.
float beyondWhite(vec3 color) {
    float top = max(color.r, max(color.g, color.b));
    float peak = -log(max(1.0 - top * top, 0.001));
    float share = clamp((peak - 2.2) / 2.8, 0.0, 1.0);
    return share * share;
}
