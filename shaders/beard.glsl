// Use the same falloff for the raised beard geometry and the stubble beneath it.
float beardCoverage(float style, vec2 zones, float x) {
    if (style == 0.0) return 0.0;
    float jaw = zones.x;
    float lip = zones.y;
    if (style == 2.0) return lip;
    if (style == 4.0) jaw *= 1.0 - smoothstep(0.018, 0.035, abs(x));
    if (style == 5.0) return jaw * smoothstep(0.039, 0.057, abs(x));
    return max(jaw, lip);
}
