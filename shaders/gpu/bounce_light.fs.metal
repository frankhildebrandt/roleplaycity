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

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], texture2d<float> scene [[texture(0)]], texture2d<float> albedoMap [[texture(1)]], sampler sceneSmplr [[sampler(0)]], sampler albedoMapSmplr [[sampler(1)]])
{
    rpc_main_out out = {};
    float2 param = in.fragTexCoord;
    float2 _29 = renderUV(param);
    float2 at = _29;
    float2 _step = float2(1.0) / float2(int2(scene.get_width(), scene.get_height()));
    float3 sum = float3(0.0);
    for (int i = 0; i < 4; i++)
    {
        float2 place = at + (((float2(float(i & 1), float(i >> 1)) * 2.0) - float2(1.0)) * _step);
        float3 root = albedoMap.sample(albedoMapSmplr, place, level(0.0)).xyz;
        sum += fast::min(scene.sample(sceneSmplr, place, level(0.0)).xyz, (root * 2.5) * root);
    }
    out.finalColor = float4(sum * 0.25, 1.0);
    return out;
}
