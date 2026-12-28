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

static inline __attribute__((always_inline))
float3 shaftLight(constant Draw& _111, texture2d<float> depthMap, sampler depthMapSmplr, thread float2& fragTexCoord, texture2d<float> shafts, sampler shaftsSmplr)
{
    float2 param = fragTexCoord;
    float2 _171 = renderUV(param);
    float param_1 = depthMap.sample(depthMapSmplr, _171, level(0.0)).x;
    float param_2 = _111.depthScale.x;
    float param_3 = _111.depthScale.y;
    float depth = viewDepth(param_1, param_2, param_3);
    int2 size = int2(shafts.get_width(), shafts.get_height());
    float2 param_4 = fragTexCoord;
    float2 _194 = renderUV(param_4);
    float2 place = (_194 * float2(size)) - float2(0.5);
    int2 base = int2(floor(place));
    float2 part = place - float2(base);
    float4 sum = float4(0.0);
    for (int i = 0; i < 4; i++)
    {
        int2 corner = int2(i & 1, i >> 1);
        float4 light = shafts.read(uint2(clamp(base + corner, int2(0), size - int2(1))), 0);
        float2 share = mix(float2(1.0) - part, part, float2(corner));
        sum += ((float4(light.xyz, 1.0) * ((share.x * share.y) + 0.001000000047497451305389404296875)) / float4(0.0199999995529651641845703125 + (abs(light.w - depth) / depth)));
    }
    return sum.xyz / float3(sum.w);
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
float3 graded(thread float3& color, constant Draw& _111)
{
    float3 param = color;
    float tone = luma(param);
    float middle = (4.0 * tone) * (1.0 - tone);
    color += (mix(float3(_111.shadows), float3(_111.lights), float3(tone)) * middle);
    float3 param_1 = color;
    color = mix(float3(luma(param_1)), color, float3(1.0 + _111.saturation));
    color = fast::clamp(color, float3(0.0), float3(1.0));
    return mix(color, (color * color) * (float3(3.0) - (color * 2.0)), float3(_111.contrast));
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Draw& _111 [[buffer(0)]], texture2d<float> scene [[texture(0)]], texture2d<float> bloom [[texture(1)]], texture2d<float> shafts [[texture(2)]], texture2d<float> depthMap [[texture(3)]], sampler sceneSmplr [[sampler(0)]], sampler bloomSmplr [[sampler(1)]], sampler shaftsSmplr [[sampler(2)]], sampler depthMapSmplr [[sampler(3)]])
{
    rpc_main_out out = {};
    float2 param = in.fragTexCoord;
    float2 _293 = renderUV(param);
    float3 light = scene.sample(sceneSmplr, _293, level(0.0)).xyz;
    if (_111.bloomStrength > 0.0)
    {
        float2 param_1 = in.fragTexCoord;
        float2 _308 = renderUV(param_1);
        light += (bloom.sample(bloomSmplr, _308, level(0.0)).xyz * _111.bloomStrength);
    }
    if (_111.depthScale.x > 0.0)
    {
        light += shaftLight(_111, depthMap, depthMapSmplr, in.fragTexCoord, shafts, shaftsSmplr);
    }
    float3 param_2 = light * (1.0 + _111.exposureShift);
    float3 param_3 = display(param_2);
    float3 _332 = graded(param_3, _111);
    out.finalColor = float4(_332, 1.0);
    return out;
}
