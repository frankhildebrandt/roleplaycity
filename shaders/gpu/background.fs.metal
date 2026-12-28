#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct Draw
{
    float4 upper;
    float4 lower;
};

struct rpc_main_out
{
    float4 finalColor [[color(0)]];
};

struct rpc_main_in
{
    float2 fragTexCoord [[user(locn0)]];
};

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Draw& _12 [[buffer(0)]])
{
    rpc_main_out out = {};
    out.finalColor = mix(_12.lower, _12.upper, float4(in.fragTexCoord.y));
    return out;
}
