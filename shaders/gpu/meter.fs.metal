#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct rpc_main_out
{
    float4 finalColor [[color(0)]];
};

struct rpc_main_in
{
    float2 fragTexCoord [[user(locn0)]];
};

static inline __attribute__((always_inline))
float2 renderUV(thread float2& uv)
{
    uv.y = 1.0 - uv.y;
    return uv;
}

static inline __attribute__((always_inline))
float luma(thread const float3& color)
{
    return dot(color, float3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], texture2d<float> scene [[texture(0)]], sampler sceneSmplr [[sampler(0)]])
{
    rpc_main_out out = {};
    float2 cell = float2(fwidth(in.fragTexCoord.x), fwidth(in.fragTexCoord.y));
    float sum = 0.0;
    for (int i = 0; i < 64; i++)
    {
        float2 part = (float2(float(i & 7), float(i >> 3)) - float2(3.5)) * 0.125;
        float2 param = in.fragTexCoord + (part * cell);
        float2 _91 = renderUV(param);
        float3 param_1 = scene.sample(sceneSmplr, _91, level(0.0)).xyz;
        sum += log2(fast::clamp(luma(param_1), 0.00200000009499490261077880859375, 3.0));
    }
    out.finalColor = float4(sum / 64.0);
    return out;
}
