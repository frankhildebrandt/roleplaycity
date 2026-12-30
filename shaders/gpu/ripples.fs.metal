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
    float4 ring [[user(locn1), flat]];
};

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]])
{
    rpc_main_out out = {};
    float away = length(in.spot);
    float crest = (away - in.ring.x) / in.ring.y;
    float train = (sin(6.283199787139892578125 * crest) * exp(((-2.2000000476837158203125) * crest) * crest)) * (1.0 - smoothstep(1.2000000476837158203125, 1.60000002384185791015625, abs(crest)));
    float churned = 1.0 - smoothstep(0.25, 1.0, away / (0.25 + (0.550000011920928955078125 * in.ring.x)));
    out.finalColor = float4((in.spot * (in.ring.z * train)) / float2(fast::max(away, 0.0199999995529651641845703125)), 0.0, in.ring.w * churned);
    return out;
}
