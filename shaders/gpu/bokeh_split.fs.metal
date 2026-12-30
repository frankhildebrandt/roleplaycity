#pragma clang diagnostic ignored "-Wmissing-prototypes"
#pragma clang diagnostic ignored "-Wmissing-braces"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

template<typename T, uint Num>
struct spvUnsafeArray
{
    T elements[Num ? Num : 1];

    thread T& operator [] (size_t pos) thread
    {
        return elements[pos];
    }
    constexpr const thread T& operator [] (size_t pos) const thread
    {
        return elements[pos];
    }

    device T& operator [] (size_t pos) device
    {
        return elements[pos];
    }
    constexpr const device T& operator [] (size_t pos) const device
    {
        return elements[pos];
    }

    constexpr const constant T& operator [] (size_t pos) const constant
    {
        return elements[pos];
    }

    threadgroup T& operator [] (size_t pos) threadgroup
    {
        return elements[pos];
    }
    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup
    {
        return elements[pos];
    }
};

struct Draw
{
    float2 depthScale;
    float focus;
    uint tracked;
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
float confusion(thread const float& depth, thread const float& focus)
{
    float power = (1.0 - smoothstep(24.0, 32.0, focus)) / focus;
    float amount = fast::min(focus, 6.0) * (power - (1.0 / depth));
    return sign(amount) * smoothstep(0.07999999821186065673828125, 0.949999988079071044921875, abs(amount));
}

static inline __attribute__((always_inline))
float confusionAt(thread const float2& uv, texture2d<float> subjectMap, sampler subjectMapSmplr, constant Draw& _209, texture2d<float> depthMap, sampler depthMapSmplr)
{
    float4 mask = subjectMap.sample(subjectMapSmplr, uv, level(0.0));
    float _214;
    if (_209.tracked != 0u)
    {
        _214 = mask.z;
    }
    else
    {
        _214 = mask.x;
    }
    if (_214 > 0.5)
    {
        return 2.0;
    }
    float param = depthMap.sample(depthMapSmplr, uv, level(0.0)).x;
    float param_1 = _209.depthScale.x;
    float param_2 = _209.depthScale.y;
    float param_3 = viewDepth(param, param_1, param_2);
    float param_4 = _209.focus;
    return confusion(param_3, param_4);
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

static inline __attribute__((always_inline))
float beyondWhite(thread const float3& color)
{
    float top = fast::max(color.x, fast::max(color.y, color.z));
    float peak = -log(fast::max(1.0 - (top * top), 0.001000000047497451305389404296875));
    float share = fast::clamp((peak - 2.2000000476837158203125) / 2.7999999523162841796875, 0.0, 1.0);
    return share * share;
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Draw& _209 [[buffer(0)]], texture2d<float> picture [[texture(0)]], texture2d<float> depthMap [[texture(1)]], texture2d<float> subjectMap [[texture(2)]], sampler pictureSmplr [[sampler(0)]], sampler depthMapSmplr [[sampler(1)]], sampler subjectMapSmplr [[sampler(2)]])
{
    rpc_main_out out = {};
    float2 pixel = float2(0.5) / float2(int2(picture.get_width(), picture.get_height()));
    float2 param = in.fragTexCoord;
    float2 _264 = renderUV(param);
    float2 uv = _264;
    spvUnsafeArray<float2, 4> _291 = spvUnsafeArray<float2, 4>({ uv - pixel, uv + float2(pixel.x, -pixel.y), uv + float2(-pixel.x, pixel.y), uv + pixel });
    spvUnsafeArray<float2, 4> places = _291;
    float chosen = 2.0;
    spvUnsafeArray<float, 4> amounts;
    for (int i = 0; i < 4; i++)
    {
        float2 param_1 = places[i];
        amounts[i] = confusionAt(param_1, subjectMap, subjectMapSmplr, _209, depthMap, depthMapSmplr);
        bool _316 = amounts[i] < 1.5;
        bool _332;
        if (_316)
        {
            bool _320 = chosen > 1.5;
            bool _331;
            if (!_320)
            {
                _331 = abs(amounts[i]) > abs(chosen);
            }
            else
            {
                _331 = _320;
            }
            _332 = _331;
        }
        else
        {
            _332 = _316;
        }
        if (_332)
        {
            chosen = amounts[i];
        }
    }
    float4 sum = float4(0.0);
    for (int i_1 = 0; i_1 < 4; i_1++)
    {
        float3 color = picture.sample(pictureSmplr, places[i_1], level(0.0)).xyz;
        float weight = fast::max(0.0, 1.0 - (4.0 * abs(amounts[i_1] - chosen)));
        float3 param_2 = color;
        float3 param_3 = color;
        sum += (float4(undisplay(param_2) * (1.0 + (7.0 * beyondWhite(param_3))), 1.0) * weight);
    }
    out.finalColor = float4(sum.xyz / float3(sum.w), chosen);
    return out;
}
