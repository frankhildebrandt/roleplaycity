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
    uint hasBounce;
    uint adapts;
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
    float2 _188 = renderUV(param);
    float2 place = (_188 * float2(size)) - float2(0.5);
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
float3 occluded(thread const float4& light, thread const float& open, thread const float& contact, thread const float3& found)
{
    float3 albedo = (light.xyz * 0.449999988079071044921875) / float3(fast::max(fast::max(light.x, light.y), fast::max(light.z, 9.9999997473787516355514526367188e-05)));
    float3 a = (albedo * 2.040400028228759765625) - float3(0.3323999941349029541015625);
    float3 b = (albedo * (-4.79510021209716796875)) + float3(0.6417000293731689453125);
    float3 c = (albedo * 2.755199909210205078125) + float3(0.69029998779296875);
    float3 kept = fast::max(float3(open), ((((a * open) + b) * open) + c) * open);
    float share = fast::clamp(light.w, 0.0, 1.0);
    float3 soft = light.xyz * share;
    return ((light.xyz * (1.0 - share)) * (1.0 - (0.60000002384185791015625 * contact))) + fast::max(soft * kept, (soft * open) + found);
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
float3 graded(thread float3& color, constant Draw& _128)
{
    float3 param = color;
    float tone = luma(param);
    float middle = (4.0 * tone) * (1.0 - tone);
    color += (mix(float3(_128.shadows), float3(_128.lights), float3(tone)) * middle);
    float3 param_1 = color;
    color = mix(float3(luma(param_1)), color, float3(1.0 + _128.saturation));
    color = fast::clamp(color, float3(0.0), float3(1.0));
    return mix(color, (color * color) * (float3(3.0) - (color * 2.0)), float3(_128.contrast));
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Draw& _128 [[buffer(0)]], texture2d<float> scene [[texture(0)]], texture2d<float> bloom [[texture(1)]], texture2d<float> shafts [[texture(2)]], texture2d<float> depthMap [[texture(3)]], texture2d<float> occlusion [[texture(4)]], texture2d<float> bounce [[texture(5)]], texture2d<float> albedoMap [[texture(6)]], texture2d<float> pupil [[texture(7)]], sampler sceneSmplr [[sampler(0)]], sampler bloomSmplr [[sampler(1)]], sampler shaftsSmplr [[sampler(2)]], sampler depthMapSmplr [[sampler(3)]], sampler occlusionSmplr [[sampler(4)]], sampler bounceSmplr [[sampler(5)]], sampler albedoMapSmplr [[sampler(6)]], sampler pupilSmplr [[sampler(7)]], float4 gl_FragCoord [[position]])
{
    rpc_main_out out = {};
    float2 param = in.fragTexCoord;
    float2 _367 = renderUV(param);
    float4 collected = scene.sample(sceneSmplr, _367, level(0.0));
    float _385;
    if (((_128.hasShafts != 0u) || (_128.hasOcclusion != 0u)) || (_128.hasBounce != 0u))
    {
        float2 param_1 = in.fragTexCoord;
        float2 _392 = renderUV(param_1);
        float param_2 = depthMap.sample(depthMapSmplr, _392, level(0.0)).x;
        float param_3 = _128.depthScale.x;
        float param_4 = _128.depthScale.y;
        _385 = viewDepth(param_2, param_3, param_4);
    }
    else
    {
        _385 = 1.0;
    }
    float depth = _385;
    float3 _410;
    if (_128.hasBounce != 0u)
    {
        _410 = albedoMap.read(uint2(int2(gl_FragCoord.xy)), 0).xyz;
    }
    else
    {
        _410 = float3(0.0);
    }
    float3 reflected = _410;
    float3 _430;
    if (_128.hasBounce != 0u)
    {
        int param_5 = 3;
        float param_6 = depth;
        _430 = (reflected * reflected) * enlarged(bounce, bounceSmplr, param_5, param_6, in.fragTexCoord).xyz;
    }
    else
    {
        _430 = float3(0.0);
    }
    float3 found = _430;
    float4 _449;
    if (_128.hasOcclusion != 0u)
    {
        int param_7 = 1;
        float param_8 = depth;
        _449 = enlarged(occlusion, occlusionSmplr, param_7, param_8, in.fragTexCoord);
    }
    else
    {
        _449 = float4(1.0, 0.0, 0.0, 0.0);
    }
    float4 corner = _449;
    float4 param_9 = collected;
    float param_10 = corner.x;
    float param_11 = corner.z;
    float3 param_12 = found;
    float3 light = occluded(param_9, param_10, param_11, param_12);
    if (_128.bloomStrength > 0.0)
    {
        float2 param_13 = in.fragTexCoord;
        float2 _484 = renderUV(param_13);
        light += (bloom.sample(bloomSmplr, _484, level(0.0)).xyz * _128.bloomStrength);
    }
    if (_128.hasShafts != 0u)
    {
        int param_14 = 3;
        float param_15 = depth;
        light += enlarged(shafts, shaftsSmplr, param_14, param_15, in.fragTexCoord).xyz;
    }
    if (_128.adapts != 0u)
    {
        light *= pupil.read(uint2(int2(0)), 0).y;
    }
    float3 param_16 = light * (1.0 + _128.exposureShift);
    float3 param_17 = display(param_16);
    float3 _526 = graded(param_17, _128);
    out.finalColor = float4(_526, 1.0);
    return out;
}
