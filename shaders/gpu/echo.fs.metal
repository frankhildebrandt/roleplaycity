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
    float2 fragTexCoord [[user(locn0)]];
};

static inline __attribute__((always_inline))
float2 renderUV(thread float2& uv)
{
    uv.y = 1.0 - uv.y;
    return uv;
}

static inline __attribute__((always_inline))
float viewDepth(thread const float& raw, thread const float& near, thread const float& shift)
{
    return near / (raw + shift);
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Draw& _80 [[buffer(0)]], texture2d<float> scene [[texture(0)]], texture2d<float> depthMap [[texture(1)]], sampler sceneSmplr [[sampler(0)]], sampler depthMapSmplr [[sampler(1)]], float4 gl_FragCoord [[position]])
{
    rpc_main_out out = {};
    float raw = depthMap.read(uint2((int2(2) * int2(gl_FragCoord.xy))), 0).x;
    float2 param = in.fragTexCoord;
    float2 _68 = renderUV(param);
    float3 light = scene.sample(sceneSmplr, _68, level(0.0)).xyz;
    float param_1 = raw;
    float param_2 = _80.depthScale.x;
    float param_3 = _80.depthScale.y;
    out.finalColor = float4(fast::min(light, float3(24.0)), fast::min(viewDepth(param_1, param_2, param_3), 60000.0));
    return out;
}
