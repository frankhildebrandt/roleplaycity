#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct Draw
{
    packed_float3 shadows;
    float saturation;
    packed_float3 lights;
    float contrast;
    float exposureShift;
    float bloomStrength;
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
float3 display(thread const float3& light)
{
    float3 x = light * 1.08000004291534423828125;
    float peak = fast::max(fast::max(x.x, x.y), fast::max(x.z, 9.9999997473787516355514526367188e-05));
    return sqrt(mix(x * ((1.0 - exp(-peak)) / peak), float3(1.0) - exp(-x), float3(0.4000000059604644775390625)));
}

static inline __attribute__((always_inline))
float luma(thread const float3& color)
{
    return dot(color, float3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));
}

static inline __attribute__((always_inline))
float3 graded(thread float3& color, constant Draw& _95)
{
    float3 param = color;
    float tone = luma(param);
    float middle = (4.0 * tone) * (1.0 - tone);
    color += (mix(float3(_95.shadows), float3(_95.lights), float3(tone)) * middle);
    float3 param_1 = color;
    color = mix(float3(luma(param_1)), color, float3(1.0 + _95.saturation));
    color = fast::clamp(color, float3(0.0), float3(1.0));
    return mix(color, (color * color) * (float3(3.0) - (color * 2.0)), float3(_95.contrast));
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Draw& _95 [[buffer(0)]], texture2d<float> scene [[texture(0)]], texture2d<float> bloom [[texture(1)]], sampler sceneSmplr [[sampler(0)]], sampler bloomSmplr [[sampler(1)]])
{
    rpc_main_out out = {};
    float2 param = in.fragTexCoord;
    float2 _155 = renderUV(param);
    float3 light = scene.sample(sceneSmplr, _155, level(0.0)).xyz;
    if (_95.bloomStrength > 0.0)
    {
        float2 param_1 = in.fragTexCoord;
        float2 _172 = renderUV(param_1);
        light += (bloom.sample(bloomSmplr, _172, level(0.0)).xyz * _95.bloomStrength);
    }
    float3 param_2 = light * (1.0 + _95.exposureShift);
    float3 param_3 = display(param_2);
    float3 _189 = graded(param_3, _95);
    out.finalColor = float4(_189, 1.0);
    return out;
}
