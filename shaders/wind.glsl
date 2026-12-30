// One front of gusts crosses the island. It bends plants and hair and carries steam away.
const vec2 downwind = vec2(-0.96, 0.28);

float gustPhase(vec2 place, float seconds) {
    return dot(place, vec2(0.044, -0.013)) + 1.49 * seconds;
}

float gust(float phase, float seconds) {
    return 0.65 + 0.22 * sin(phase) + 0.13 * sin(1.73 * phase - 0.8 * seconds);
}

// Bad weather brings more of it.
float breeze() {
    return 0.32 + 0.25 * weatherHere.x + 0.43 * weatherHere.y + 0.55 * storm.w;
}

// The gusts at a place added up over the last seconds, which is how far they carried something light.
float carried(vec2 place, float now, float seconds) {
    float then = now - seconds;
    vec2 phase = vec2(gustPhase(place, then), gustPhase(place, now));
    vec2 slow = cos(phase), quick = cos(1.73 * phase - 0.8 * vec2(then, now));
    return 0.65 * seconds + 0.22 / 1.49 * (slow.x - slow.y) + 0.13 / (1.73 * 1.49 - 0.8) * (quick.x - quick.y);
}
