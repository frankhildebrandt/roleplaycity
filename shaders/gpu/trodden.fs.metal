#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct rpc_main_out
{
    float4 finalColor [[color(0)]];
};

struct rpc_main_in
{
    float2 spot [[user(locn0)]];
    float2 way [[user(locn1), flat]];
    float radius [[user(locn2), flat]];
    float2 strength [[user(locn3), flat]];
    float fresh [[user(locn4), flat]];
};

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]])
{
    rpc_main_out out = {};
    float size = dot(in.way, in.way);
    float _20;
    if (size > 0.0)
    {
        _20 = fast::clamp(dot(in.spot, in.way) / size, 0.0, 1.0);
    }
    else
    {
        _20 = 0.0;
    }
    float t = _20;
    float2 off = in.spot - (in.way * t);
    float away = length(off) / in.radius;
    float2 along = in.way / float2(fast::max(sqrt(size), 0.0500000007450580596923828125));
    float2 outward = off / float2(fast::max(length(off), 0.001000000047497451305389404296875));
    float2 aside = (mix(along, outward, float2(smoothstep(0.0, 0.699999988079071044921875, away))) * in.strength.x) * (1.0 - smoothstep(0.5, 1.0, away));
    float here = in.fresh * (1.0 - smoothstep(0.699999988079071044921875, 1.0, away));
    out.finalColor = float4(aside, here, in.strength.y * (1.0 - smoothstep(0.60000002384185791015625, 1.0, away)));
    return out;
}
