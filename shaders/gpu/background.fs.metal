#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct Draw
{
    float4 upper;
    float4 lower;
    float linearTarget;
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
float3 undisplay(thread const float3& color)
{
    float3 y = fast::min(color * color, float3(0.995999991893768310546875));
    float top = fast::max(fast::max(y.x, y.y), fast::max(y.z, 9.9999997473787516355514526367188e-05));
    float peak = -log(1.0 - top);
    float slope = (0.60000002384185791015625 * top) / peak;
    float3 x = y * (peak / top);
    for (int i = 0; i < 2; i++)
    {
        float3 fade = exp(-x) * 0.4000000059604644775390625;
        x += ((((y - float3(0.4000000059604644775390625)) + fade) - (x * slope)) / (float3(slope) + fade));
    }
    return fast::max(x, float3(0.0)) / float3(1.08000004291534423828125);
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Draw& _106 [[buffer(0)]])
{
    rpc_main_out out = {};
    float4 color = mix(_106.lower, _106.upper, float4(in.fragTexCoord.y));
    float4 _126;
    if (_106.linearTarget > 0.0)
    {
        float3 param = color.xyz;
        _126 = float4(undisplay(param), color.w);
    }
    else
    {
        _126 = color;
    }
    out.finalColor = _126;
    return out;
}
