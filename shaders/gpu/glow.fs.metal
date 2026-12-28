#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct Frame
{
    float4x4 viewProjection;
    float4x4 shadowMatrix[3];
    float4 cascade[3];
    float3 origin;
    float time;
    float3 eye;
    float fogDistance;
    float3 sun;
    float shadowDetail;
    float4 skySun;
    float4 weather;
    float2 reflectionPlane;
    int contactCount;
    int pass;
    float4 skylight;
    float4 contact[64];
};

struct rpc_main_out
{
    float4 finalColor [[color(0)]];
};

struct rpc_main_in
{
    float2 corner [[user(locn0)]];
    float3 glow [[user(locn1), flat]];
    float spread [[user(locn2), flat]];
};

static inline __attribute__((always_inline))
float3 display(thread const float3& light)
{
    float3 x = light * 1.08000004291534423828125;
    float peak = fast::max(fast::max(x.x, x.y), fast::max(x.z, 9.9999997473787516355514526367188e-05));
    return sqrt(mix(x * ((1.0 - exp(-peak)) / peak), float3(1.0) - exp(-x), float3(0.4000000059604644775390625)));
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]])
{
    rpc_main_out out = {};
    float r = dot(in.corner, in.corner);
    float ring = fast::max(0.0, 1.0 - r);
    float light = (0.89999997615814208984375 * exp((-mix(70.0, 320.0, in.spread)) * r)) + (((mix(0.026000000536441802978515625, 0.02199999988079071044921875, in.spread) * ring) * ring) / (0.0500000007450580596923828125 + (2.0 * r)));
    float3 param = in.glow * light;
    out.finalColor = float4(display(param), 1.0);
    return out;
}
