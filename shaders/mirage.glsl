// Air right above hot asphalt bends a very flat look back up. Far ahead the road shows the sky like a puddle that keeps
// its distance. Uneven ground breaks its edge.
float mirage(float slope) {
    float edge = 0.010 * (noiseOn(level, 0.031).r - 0.5) + 0.004 * (noiseOn(level, 0.19).a - 0.5);
    return heat.x * smoothstep(0.024, 0.011, slope + edge) * (1.0 - smoothstep(0.0, 0.25, weather.w));
}
