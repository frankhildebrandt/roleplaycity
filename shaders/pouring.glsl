// How much rain runs off at this place, see visitWeather in fronts.glsl. Frozen water stays where it is.

// Water in gutters and downpipes. It swells with a shower and still comes down for minutes behind it.
float pouring() {
    return (1.0 - cold()) * max(smoothstep(0.0, 0.6, weather.y), 0.8 * smoothstep(0.30, 1.0, weather.w));
}

// Drops from the edges of roofs, few of them after the shower.
float dripping() {
    return (1.0 - cold()) * max(smoothstep(0.0, 0.6, weather.y), 0.14 * weather.w);
}
