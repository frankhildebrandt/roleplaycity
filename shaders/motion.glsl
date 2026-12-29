// Records how far a surface moved on the screen since the last frame, so the picture of that frame can follow it.
#ifdef RPC_GPU
in vec3 former;       // where offset was in the last frame, relative to the current origin
out vec4 finalMotion; // motion in RG and the camera owner in B, or just the owner in R without TAA

// Rain and spray have no lasting place on the screen. Any value outside the picture says so.
const float restless = 4.0;

void recordMotion(bool lasting, bool cameraOwner) {
    vec4 now = viewProjection * vec4(offset, 1.0), before = previousView * vec4(former, 1.0);
    bool known = tracking > 0.0 && before.w > 0.01;
    vec2 travel = known ? 0.5 * (now.xy / now.w - jitter - before.xy / before.w) : vec2(0.0);
    float mask = cameraOwner ? 1.0 : 0.0;
    finalMotion = tracking > 0.0 ? vec4(lasting ? travel : vec2(restless), mask, 1.0) : vec4(mask);
}
#else
void recordMotion(bool lasting, bool cameraOwner) {}
#endif
