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
    uint hasShafts;
    uint hasOcclusion;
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
float4 enlarged(texture2d<float> map, sampler mapSmplr, thread const int& channel, thread const float& depth, thread float2& fragTexCoord)
{
    int2 size = int2(map.get_width(), map.get_height());
    float2 param = fragTexCoord;
    float2 _187 = renderUV(param);
    float2 place = (_187 * float2(size)) - float2(0.5);
    int2 base = int2(floor(place));
    float2 part = place - float2(base);
    float4 sum = float4(0.0);
    float weights = 0.0;
    for (int i = 0; i < 4; i++)
    {
        int2 corner = int2(i & 1, i >> 1);
        float4 texel = map.read(uint2(clamp(base + corner, int2(0), size - int2(1))), 0);
        float2 share = mix(float2(1.0) - part, part, float2(corner));
        float weight = ((share.x * share.y) + 0.001000000047497451305389404296875) / (0.0199999995529651641845703125 + (abs(texel[channel] - depth) / depth));
        sum += (texel * weight);
        weights += weight;
    }
    return sum / float4(weights);
}

static inline __attribute__((always_inline))
float3 occluded(thread const float4& light, thread const float& open, thread const float& contact)
{
    float3 albedo = (light.xyz * 0.449999988079071044921875) / float3(fast::max(fast::max(light.x, light.y), fast::max(light.z, 9.9999997473787516355514526367188e-05)));
    float3 a = (albedo * 2.040400028228759765625) - float3(0.3323999941349029541015625);
    float3 b = (albedo * (-4.79510021209716796875)) + float3(0.6417000293731689453125);
    float3 c = (albedo * 2.755199909210205078125) + float3(0.69029998779296875);
    float3 kept = fast::max(float3(open), ((((a * open) + b) * open) + c) * open);
    return light.xyz * mix(float3(1.0 - (0.60000002384185791015625 * contact)), kept, float3(fast::clamp(light.w, 0.0, 1.0)));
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
float3 graded(thread float3& color, constant Draw& _127)
{
    float3 param = color;
    float tone = luma(param);
    float middle = (4.0 * tone) * (1.0 - tone);
    color += (mix(float3(_127.shadows), float3(_127.lights), float3(tone)) * middle);
    float3 param_1 = color;
    color = mix(float3(luma(param_1)), color, float3(1.0 + _127.saturation));
    color = fast::clamp(color, float3(0.0), float3(1.0));
    return mix(color, (color * color) * (float3(3.0) - (color * 2.0)), float3(_127.contrast));
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Draw& _127 [[buffer(0)]], texture2d<float> scene [[texture(0)]], texture2d<float> bloom [[texture(1)]], texture2d<float> shafts [[texture(2)]], texture2d<float> depthMap [[texture(3)]], texture2d<float> occlusion [[texture(4)]], sampler sceneSmplr [[sampler(0)]], sampler bloomSmplr [[sampler(1)]], sampler shaftsSmplr [[sampler(2)]], sampler depthMapSmplr [[sampler(3)]], sampler occlusionSmplr [[sampler(4)]])
{
    rpc_main_out out = {};
    float2 param = in.fragTexCoord;
    float2 _351 = renderUV(param);
    float4 collected = scene.sample(sceneSmplr, _351, level(0.0));
    float _364;
    if ((_127.hasShafts != 0u) || (_127.hasOcclusion != 0u))
    {
        float2 param_1 = in.fragTexCoord;
        float2 _371 = renderUV(param_1);
        float param_2 = depthMap.sample(depthMapSmplr, _371, level(0.0)).x;
        float param_3 = _127.depthScale.x;
        float param_4 = _127.depthScale.y;
        _364 = viewDepth(param_2, param_3, param_4);
    }
    else
    {
        _364 = 1.0;
    }
    float depth = _364;
    float3 light = collected.xyz;
    if (_127.hasOcclusion != 0u)
    {
        int param_5 = 1;
        float param_6 = depth;
        float4 found = enlarged(occlusion, occlusionSmplr, param_5, param_6, in.fragTexCoord);
        float4 param_7 = collected;
        float param_8 = found.x;
        float param_9 = found.z;
        light = occluded(param_7, param_8, param_9);
    }
    if (_127.bloomStrength > 0.0)
    {
        float2 param_10 = in.fragTexCoord;
        float2 _420 = renderUV(param_10);
        light += (bloom.sample(bloomSmplr, _420, level(0.0)).xyz * _127.bloomStrength);
    }
    if (_127.hasShafts != 0u)
    {
        int param_11 = 3;
        float param_12 = depth;
        light += enlarged(shafts, shaftsSmplr, param_11, param_12, in.fragTexCoord).xyz;
    }
    float3 param_13 = light * (1.0 + _127.exposureShift);
    float3 param_14 = display(param_13);
    float3 _449 = graded(param_14, _127);
    out.finalColor = float4(_449, 1.0);
    return out;
}
