#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct rpc_main_out
{
    float4 finalColor [[color(0)]];
};

struct rpc_main_in
{
    float2 inkUV [[user(locn0)]];
    float4 inkTint [[user(locn1)]];
};

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], texture2d<float> inkAtlas [[texture(0)]], sampler inkAtlasSmplr [[sampler(0)]])
{
    rpc_main_out out = {};
    out.finalColor = inkAtlas.sample(inkAtlasSmplr, in.inkUV) * in.inkTint;
    return out;
}
