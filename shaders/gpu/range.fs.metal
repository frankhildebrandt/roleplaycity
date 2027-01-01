#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct Draw
{
    float2 place;
    float2 depthScale;
};

struct rpc_main_out
{
    float4 finalColor [[color(0)]];
};

static inline __attribute__((always_inline))
float viewDepth(thread const float& raw, thread const float& near, thread const float& shift)
{
    return near / (raw + shift);
}

fragment rpc_main_out rpc_main(constant Draw& _32 [[buffer(0)]], texture2d<float> depthMap [[texture(0)]], sampler depthMapSmplr [[sampler(0)]])
{
    rpc_main_out out = {};
    float param = depthMap.sample(depthMapSmplr, _32.place, level(0.0)).x;
    float param_1 = _32.depthScale.x;
    float param_2 = _32.depthScale.y;
    out.finalColor = float4(viewDepth(param, param_1, param_2));
    return out;
}
