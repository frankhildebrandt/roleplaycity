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
float4 enlarged(texture2d<float> map, sampler mapSmplr, thread const int& channel, thread const float& depth, thread const float2& uv)
{
    int2 size = int2(map.get_width(), map.get_height());
    float2 param = uv;
    float2 _125 = renderUV(param);
    float2 place = (_125 * float2(size)) - float2(0.5);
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
float3 graded(thread float3& color, constant Draw& _231)
{
    float3 param = color;
    float tone = luma(param);
    float middle = (4.0 * tone) * (1.0 - tone);
    color += (mix(float3(_231.shadows), float3(_231.lights), float3(tone)) * middle);
    float3 param_1 = color;
    color = mix(float3(luma(param_1)), color, float3(1.0 + _231.saturation));
    color = fast::clamp(color, float3(0.0), float3(1.0));
    return mix(color, (color * color) * (float3(3.0) - (color * 2.0)), float3(_231.contrast));
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Draw& _231 [[buffer(0)]], texture2d<float> scene [[texture(0)]], texture2d<float> bloom [[texture(1)]], texture2d<float> shafts [[texture(2)]], texture2d<float> depthMap [[texture(3)]], texture2d<float> occlusion [[texture(4)]], texture2d<float> bounce [[texture(5)]], texture2d<float> albedoMap [[texture(6)]], texture2d<float> pupil [[texture(7)]], sampler sceneSmplr [[sampler(0)]], sampler bloomSmplr [[sampler(1)]], sampler shaftsSmplr [[sampler(2)]], sampler depthMapSmplr [[sampler(3)]], sampler occlusionSmplr [[sampler(4)]], sampler bounceSmplr [[sampler(5)]], sampler albedoMapSmplr [[sampler(6)]], sampler pupilSmplr [[sampler(7)]], float4 gl_FragCoord [[position]])
{
    rpc_main_out out = {};
    float2 param = in.fragTexCoord;
    float2 _368 = renderUV(param);
    float4 collected = scene.sample(sceneSmplr, _368, level(0.0));
    float _386;
    if (((_231.hasShafts != 0u) || (_231.hasOcclusion != 0u)) || (_231.hasBounce != 0u))
    {
        float2 param_1 = in.fragTexCoord;
        float2 _393 = renderUV(param_1);
        float param_2 = depthMap.sample(depthMapSmplr, _393, level(0.0)).x;
        float param_3 = _231.depthScale.x;
        float param_4 = _231.depthScale.y;
        _386 = viewDepth(param_2, param_3, param_4);
    }
    else
    {
        _386 = 1.0;
    }
    float depth = _386;
    float3 _411;
    if (_231.hasBounce != 0u)
    {
        _411 = albedoMap.read(uint2(int2(gl_FragCoord.xy)), 0).xyz;
    }
    else
    {
        _411 = float3(0.0);
    }
    float3 reflected = _411;
    float3 _431;
    if (_231.hasBounce != 0u)
    {
        int param_5 = 3;
        float param_6 = depth;
        float2 param_7 = in.fragTexCoord;
        _431 = (reflected * reflected) * enlarged(bounce, bounceSmplr, param_5, param_6, param_7).xyz;
    }
    else
    {
        _431 = float3(0.0);
    }
    float3 found = _431;
    float4 _452;
    if (_231.hasOcclusion != 0u)
    {
        int param_8 = 1;
        float param_9 = depth;
        float2 param_10 = in.fragTexCoord;
        _452 = enlarged(occlusion, occlusionSmplr, param_8, param_9, param_10);
    }
    else
    {
        _452 = float4(1.0, 0.0, 0.0, 0.0);
    }
    float4 corner = _452;
    float4 param_11 = collected;
    float param_12 = corner.x;
    float param_13 = corner.z;
    float3 param_14 = found;
    float3 light = occluded(param_11, param_12, param_13, param_14);
    if (_231.bloomStrength > 0.0)
    {
        float2 param_15 = in.fragTexCoord;
        float2 _489 = renderUV(param_15);
        light += (bloom.sample(bloomSmplr, _489, level(0.0)).xyz * _231.bloomStrength);
    }
    if (_231.hasShafts != 0u)
    {
        int param_16 = 3;
        float param_17 = depth;
        float2 param_18 = in.fragTexCoord;
        light += enlarged(shafts, shaftsSmplr, param_16, param_17, param_18).xyz;
    }
    if (_231.adapts != 0u)
    {
        light *= pupil.read(uint2(int2(0)), 0).y;
    }
    float3 param_19 = light * (1.0 + _231.exposureShift);
    float3 param_20 = display(param_19);
    float3 _533 = graded(param_20, _231);
    out.finalColor = float4(_533, 1.0);
    return out;
}
