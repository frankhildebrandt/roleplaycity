// Raymath projects to [-w, w]. Only the rasterizer needs SDL's [0, w] depth.
vec4 clipPosition(vec4 p) {
#ifdef RPC_GPU
    p.z = (p.z + p.w) * 0.5;
#endif
    return p;
}

// Keep all projection math in GL coordinates. Flip rendered images at the lookup only.
vec2 renderUV(vec2 uv) {
#ifdef RPC_GPU
    uv.y = 1.0 - uv.y;
#endif
    return uv;
}
