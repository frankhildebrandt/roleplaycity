// How far a surface is out of focus, from -1 in front of the sharp zone over zero inside it to 1 far behind it.
// The zone reaches from half to three times the focal distance and never starts further away than 1.5 metres, so the
// surroundings of the subject stay sharp. At the trace limit focus approaches infinity. A distant coast should then
// stay as sharp as the horizon.
float confusion(float depth, float focus) {
    float behind = (1.0 - smoothstep(24.0, 32.0, focus)) * max(0.0, 1.0 - 3.0 * focus / depth);
    float before = clamp(0.5 * min(focus, 3.0) / depth - 1.0, 0.0, 1.0);
    return behind - before;
}
