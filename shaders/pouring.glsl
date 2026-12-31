// Local precipitation from visitWeather. Each surface accounts for frost when water runs off.
float rainfall() {
    return smoothstep(0.0, 0.6, weather.y);
}

// Water in gutters and downpipes. It swells with a shower and still comes down for minutes behind it.
float pouring() {
    return (1.0 - cold()) * max(rainfall(), 0.8 * smoothstep(0.30, 1.0, weather.w));
}

// Drops from the edges of roofs, few of them after the shower.
float dripping() {
    return (1.0 - cold()) * max(rainfall(), 0.14 * weather.w);
}
