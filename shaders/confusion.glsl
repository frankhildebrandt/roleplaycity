// How far a surface is out of focus, from -1 in front of the focal distance over zero to 1 behind it.
// At the trace limit focus approaches infinity. A distant coast should stay as sharp as the horizon.
float confusion(float depth, float focus) {
    float power = (1.0 - smoothstep(24.0, 32.0, focus)) / focus;
    float amount = min(focus, 6.0) * (power - 1.0 / depth);
    return sign(amount) * smoothstep(0.08, 0.95, abs(amount));
}
