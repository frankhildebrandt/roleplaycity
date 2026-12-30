#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct Frame
{
    float4x4 viewProjection;
    float4x4 shadowMatrix[3];
    float4 cascade[3];
    packed_float3 origin;
    float time;
    packed_float3 eye;
    float fogDistance;
    packed_float3 sun;
    float cloudShade;
    float4 skySun;
    float4 weatherHere;
    float2 reflectionPlane;
    int contactCount;
    int pass;
    float4 skylight;
    float linearTarget;
    float emission;
    float polish;
    float haloFade;
    float4x4 previousView;
    float2 jitter;
    float previousTime;
    float tracking;
    float skinDepth;
    float mirrors;
    float penumbra;
    float windowGlow;
    float4 glass[2];
    float4 billowView[2];
    float4 storm;
    float relief;
    float baseThunder;
    int frontCount;
    float ripples;
    float4 baseWeather;
    float4 duskGlow;
    float4 afterglow;
    float4 front[24];
    float4 contact[64];
    float4 seaWeather;
    int seaFronts;
    float rainbow;
    float milky;
    float snow;
    float4 moon;
    float raindrops;
    float windowDay;
    float2 heat;
    float clothFolds;
    float4 trodden[2];
    float4 wakes;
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
    float remote [[user(locn3), flat]];
};

static inline __attribute__((always_inline))
float3 display(thread const float3& light)
{
    float3 x = light * 1.08000004291534423828125;
    float peak = fast::max(fast::max(x.x, x.y), fast::max(x.z, 9.9999997473787516355514526367188e-05));
    return sqrt(mix(x * ((1.0 - exp(-peak)) / peak), float3(1.0) - exp(-x), float3(0.4000000059604644775390625)));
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

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _36 [[buffer(0)]])
{
    rpc_main_out out = {};
    float4 weather = _36.weatherHere;
    float thunder = _36.storm.w;
    float r = dot(in.corner, in.corner);
    float ring = fast::max(0.0, 1.0 - r);
    float centre = (0.89999997615814208984375 * in.remote) * exp((-mix(70.0, 320.0, in.spread)) * r);
    float light = centre + (((mix(0.026000000536441802978515625, 0.02199999988079071044921875, in.spread) * ring) * ring) / (mix(0.60000002384185791015625, 0.0500000007450580596923828125, in.remote) + (2.0 * r)));
    float3 param = (in.glow * light) * (1.0 - _36.haloFade);
    float3 shown = display(param);
    if (_36.linearTarget > 0.0)
    {
        float3 param_1 = shown + ((float3(1.0) - shown) * 0.119999997317790985107421875);
        float3 param_2 = float3(0.119999997317790985107421875);
        shown = undisplay(param_1) - undisplay(param_2);
    }
    out.finalColor = float4(shown, 1.0);
    return out;
}
