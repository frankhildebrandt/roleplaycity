#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct Draw
{
    float white;
    float reach;
};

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
float3 decoded(thread const float3& color)
{
    return mix(color / float3(12.9200000762939453125), powr((color + float3(0.054999999701976776123046875)) / float3(1.05499994754791259765625), float3(2.400000095367431640625)), step(float3(0.040449999272823333740234375), color));
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Draw& _74 [[buffer(0)]], texture2d<float> canvas [[texture(0)]], sampler canvasSmplr [[sampler(0)]])
{
    rpc_main_out out = {};
    float2 param = in.fragTexCoord;
    float2 _63 = renderUV(param);
    float4 shown = canvas.sample(canvasSmplr, _63, level(0.0));
    float3 param_1 = shown.xyz;
    out.finalColor = float4((decoded(param_1) * _74.white) * exp2(_74.reach * (1.0 - shown.w)), 1.0);
    return out;
}
