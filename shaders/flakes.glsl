// Precipitation in the cold. The first frost mixes flakes into the rain, soon there are only flakes.
float cold() {
    return clamp(12.0 * snow, 0.0, 1.0);
}

bool flaky(float seed) {
    return seed < cold();
}
