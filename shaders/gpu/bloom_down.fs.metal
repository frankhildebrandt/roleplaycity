#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct Draw
{
    float threshold;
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
float3 lightAt(thread const float2& uv, texture2d<float> source, sampler sourceSmplr)
{
    float2 param = uv;
    float2 _46 = renderUV(param);
    return source.sample(sourceSmplr, _46, level(0.0)).xyz;
}

static inline __attribute__((always_inline))
float4 weighted(thread const float2& uv, texture2d<float> source, sampler sourceSmplr)
{
    float2 param = uv;
    float3 light = fast::min(lightAt(param, source, sourceSmplr), float3(60.0));
    float weight = 1.0 / (1.0 + fast::max(light.x, fast::max(light.y, light.z)));
    return float4(light * weight, weight);
}

static inline __attribute__((always_inline))
float3 bright(thread const float3& light, constant Draw& _95)
{
    float peak = fast::max(light.x, fast::max(light.y, light.z));
    float knee = 0.25 * _95.threshold;
    float soft = fast::clamp((peak - _95.threshold) + knee, 0.0, 2.0 * knee);
    float extra = fast::max(peak - _95.threshold, (soft * soft) / (4.0 * knee));
    return light * (extra / fast::max(peak, 9.9999997473787516355514526367188e-05));
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Draw& _95 [[buffer(0)]], texture2d<float> source [[texture(0)]], sampler sourceSmplr [[sampler(0)]])
{
    rpc_main_out out = {};
    float2 pixel = float2(1.0) / float2(int2(source.get_width(), source.get_height()));
    float2 flip = float2(pixel.x, -pixel.y);
    if (_95.threshold > 0.0)
    {
        float2 param = in.fragTexCoord - pixel;
        float2 param_1 = in.fragTexCoord + pixel;
        float2 param_2 = in.fragTexCoord - flip;
        float2 param_3 = in.fragTexCoord + flip;
        float4 sum = ((weighted(param, source, sourceSmplr) + weighted(param_1, source, sourceSmplr)) + weighted(param_2, source, sourceSmplr)) + weighted(param_3, source, sourceSmplr);
        float3 param_4 = sum.xyz / float3(sum.w);
        out.finalColor = float4(bright(param_4, _95), 1.0);
        return out;
    }
    float2 param_5 = in.fragTexCoord - pixel;
    float2 param_6 = in.fragTexCoord + pixel;
    float2 param_7 = in.fragTexCoord - flip;
    float2 param_8 = in.fragTexCoord + flip;
    float3 corners = ((lightAt(param_5, source, sourceSmplr) + lightAt(param_6, source, sourceSmplr)) + lightAt(param_7, source, sourceSmplr)) + lightAt(param_8, source, sourceSmplr);
    float2 param_9 = in.fragTexCoord;
    out.finalColor = float4((lightAt(param_9, source, sourceSmplr) * 0.5) + (corners * 0.125), 1.0);
    return out;
}
