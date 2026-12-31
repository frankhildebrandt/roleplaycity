// Air right above hot asphalt bends a very flat look back up. Far ahead the road shows the sky like a puddle that keeps
// its distance. Uneven ground breaks its edge.
float mirage(float slope) {
    float edge = 0.010 * (noiseOn(level, 0.031).r - 0.5) + 0.004 * (noiseOn(level, 0.19).a - 0.5);
    return heat.x * smoothstep(0.024, 0.011, slope + edge) * (1.0 - smoothstep(0.0, 0.25, weather.w));
}

// Only the flat look far ahead pays for the ray to what the hot air mirrors.
vec3 shimmered(vec3 rgb, vec3 facet, vec3 v, float paving) {
    float share = paving * mirage(dot(facet, v));
    if (share == 0.0) return rgb;
    vec3 ray = reflect(-v, facet);
    return mix(rgb, withEcho(skyMirror(ray, 0.0), ray, 0.02), share);
}
