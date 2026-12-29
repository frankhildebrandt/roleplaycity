#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct Draw
{
    float linearTarget;
    float shine;
};

struct rpc_main_out
{
    float4 finalColor [[color(0)]];
};

struct rpc_main_in
{
    float2 inkUV [[user(locn0)]];
    float4 inkTint [[user(locn1)]];
};

static inline __attribute__((always_inline))
float luma(thread const float3& color)
{
    return dot(color, float3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));
}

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

static inline __attribute__((always_inline))
float lightCover(thread const float3& shown, thread const float& cover, thread const float& behind)
{
    float3 param = shown;
    float front = luma(param);
    float3 tones = float3(behind, front, mix(behind, front, cover));
    float3 light = -log(float3(1.0) - fast::min(tones * tones, float3(0.995999991893768310546875)));
    float span = light.y - light.x;
    float _151;
    if (abs(span) < 0.00200000009499490261077880859375)
    {
        _151 = cover;
    }
    else
    {
        _151 = fast::clamp((light.z - light.x) / span, 0.0, 1.0);
    }
    return _151;
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Draw& _186 [[buffer(0)]], texture2d<float> inkAtlas [[texture(0)]], sampler inkAtlasSmplr [[sampler(0)]])
{
    rpc_main_out out = {};
    out.finalColor = inkAtlas.sample(inkAtlasSmplr, in.inkUV) * in.inkTint;
    if (_186.linearTarget > 0.0)
    {
        float3 param = out.finalColor.xyz;
        float board = 1.0 - luma(param);
        float3 param_1 = out.finalColor.xyz;
        float3 param_2 = out.finalColor.xyz;
        float param_3 = out.finalColor.w;
        float param_4 = board;
        out.finalColor = float4(undisplay(param_1) * _186.shine, lightCover(param_2, param_3, param_4));
    }
    return out;
}
