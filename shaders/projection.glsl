// Use GL screen coordinates. Flip rendered images at the lookup only.
vec2 renderUV(vec2 uv) {
#ifdef RPC_GPU
    uv.y = 1.0 - uv.y;
#endif
    return uv;
}
