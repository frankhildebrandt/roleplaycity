// Reserved GLB material coordinates. Ordinary UVs and atlas swatches stay untouched.
bool hearthUV(vec2 st) {
    return abs(st.y+63.5)<.51 && (abs(st.x+64.0)<4.0 || abs(st.x+47.5)<.51);
}
