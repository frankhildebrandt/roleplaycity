#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct Draw
{
    float2 depthScale;
};

struct rpc_main_out
{
    float4 finalColor [[color(0)]];
};

struct rpc_main_in
{
    float2 corner [[user(locn0)]];
    float2 grain [[user(locn1)]];
    float3 lit [[user(locn2)]];
    float cover [[user(locn3), flat]];
    float away [[user(locn4), flat]];
    float depth [[user(locn5), flat]];
    float grit [[user(locn6), flat]];
    float near [[user(locn7), flat]];
};

static inline __attribute__((always_inline))
float viewDepth(thread const float& raw, thread const float& near, thread const float& shift)
{
    return near / (raw + shift);
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Draw& _41 [[buffer(0)]], texture2d<float> depthMap [[texture(0)]], texture2d<float> noiseMap [[texture(1)]], sampler depthMapSmplr [[sampler(0)]], sampler noiseMapSmplr [[sampler(1)]], float4 gl_FragCoord [[position]])
{
    rpc_main_out out = {};
    float param = depthMap.read(uint2(int2(gl_FragCoord.xy)), 0).x;
    float param_1 = _41.depthScale.x;
    float param_2 = _41.depthScale.y;
    float behind = viewDepth(param, param_1, param_2) - in.away;
    float open = smoothstep((-0.20000000298023223876953125) * in.depth, 0.60000002384185791015625 * in.depth, behind) * smoothstep(0.25, in.near, in.away);
    float billow = (0.800000011920928955078125 * noiseMap.sample(noiseMapSmplr, in.grain).x) + (0.20000000298023223876953125 * noiseMap.sample(noiseMapSmplr, ((in.grain * 2.2999999523162841796875) + float2(0.300000011920928955078125))).x);
    float drops = noiseMap.sample(noiseMapSmplr, ((in.grain * 9.0) + float2(0.699999988079071044921875))).x;
    float body = smoothstep(1.0, 0.0, length(in.corner) + (1.89999997615814208984375 * (billow - 0.5)));
    float alpha = ((in.cover * open) * body) * smoothstep(1.0, 0.699999988079071044921875, length(in.corner));
    alpha *= mix(1.0, 0.3499999940395355224609375 + (1.5 * smoothstep(0.3499999940395355224609375, 0.699999988079071044921875, drops)), in.grit);
    if (alpha < 0.00200000009499490261077880859375)
    {
        discard_fragment();
    }
    out.finalColor = float4((in.lit * (0.699999988079071044921875 + (0.60000002384185791015625 * billow))) * alpha, alpha);
    return out;
}
