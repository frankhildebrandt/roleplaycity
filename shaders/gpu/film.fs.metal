#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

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
float3 display(thread const float3& light)
{
    float3 x = light * 1.08000004291534423828125;
    float peak = fast::max(fast::max(x.x, x.y), fast::max(x.z, 9.9999997473787516355514526367188e-05));
    return sqrt(mix(x * ((1.0 - exp(-peak)) / peak), float3(1.0) - exp(-x), float3(0.4000000059604644775390625)));
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], texture2d<float> scene [[texture(0)]], sampler sceneSmplr [[sampler(0)]])
{
    rpc_main_out out = {};
    float2 param = in.fragTexCoord;
    float2 _76 = renderUV(param);
    float3 light = scene.sample(sceneSmplr, _76, level(0.0)).xyz;
    float3 param_1 = light;
    out.finalColor = float4(display(param_1), 1.0);
    return out;
}
