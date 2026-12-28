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
    float slice;
};

struct rpc_main_out
{
    float4 sky0 [[color(0)]];
    float4 sky1 [[color(1)]];
    float4 sky2 [[color(2)]];
    float4 sky3 [[color(3)]];
};

static inline __attribute__((always_inline))
float2 renderUV(thread float2& uv)
{
    uv.y = 1.0 - uv.y;
    return uv;
}

static inline __attribute__((always_inline))
float2 coverAt(thread const float2& p, texture2d<float> texture0, sampler texture0Smplr)
{
    float2 param = float2(p.x, 144.0 - p.y) / float2(144.0);
    float2 _53 = renderUV(param);
    return texture0.sample(texture0Smplr, _53, level(0.0)).xy;
}

static inline __attribute__((always_inline))
float4 escape(thread const float2& p, thread const float4& start, thread const float2& side, thread const float& rise, thread float2& roof, texture2d<float> texture0, sampler texture0Smplr)
{
    float4 under = float4((start + float4(0.4000000059604644775390625)) < float4(roof.x));
    float4 light = float4(1.0);
    float4 activeRay = float4(1.0);
    float travel = 0.449999988079071044921875;
    spvUnsafeArray<float2, 8> taps;
    for (int i = 0; i < 8; i++, travel *= 1.7200000286102294921875)
    {
        float2 param = p + (side * travel);
        taps[i] = coverAt(param, texture0, texture0Smplr);
    }
    travel = 0.449999988079071044921875;
    for (int i_1 = 0; i_1 < 8; i_1++, travel *= 1.7200000286102294921875)
    {
        float2 cover = taps[i_1];
        float4 height = start + float4(rise * travel);
        float4 blocked = float4(height < float4(cover.x));
        float4 crossed = under * float4(height > float4(roof.x));
        light *= (float4(1.0) - (activeRay * ((crossed * roof.y) + (((float4(1.0) - under) * blocked) * cover.y))));
        activeRay *= ((float4(1.0) - crossed) * float4(light > float4(0.039999999105930328369140625)));
        under *= blocked;
        roof = cover;
    }
    return light;
}

fragment rpc_main_out rpc_main(constant Draw& _194 [[buffer(0)]], texture2d<float> texture0 [[texture(0)]], sampler texture0Smplr [[sampler(0)]], float4 gl_FragCoord [[position]])
{
    rpc_main_out out = {};
    float2 sky0 = {};
    float2 sky1 = {};
    float2 sky2 = {};
    float2 sky3 = {};
    float2 p = gl_FragCoord.xy * 1.5;
    float4 y = (float4(_194.slice) + float4(0.5, 1.5, 2.5, 3.5)) * 1.5;
    float2 param = p;
    float2 roof = coverAt(param, texture0, texture0Smplr);
    float4 sum = float4(0.0);
    for (int i = 0; i < 28; i++)
    {
        float radius = sqrt((float(i) + 0.5) / 28.0);
        float angle = 2.399962902069091796875 * float(i);
        float2 param_1 = p;
        float4 param_2 = y;
        float2 param_3 = float2(cos(angle), sin(angle));
        float param_4 = sqrt(1.0 - (radius * radius)) / radius;
        float2 param_5 = roof;
        float4 _251 = escape(param_1, param_2, param_3, param_4, param_5, texture0, texture0Smplr);
        sum += _251;
    }
    float4 shelter = smoothstep(float4(0.300000011920928955078125), float4(1.2000000476837158203125), float4(roof.x) - y) * step(0.89999997615814208984375, roof.y);
    sky0 = float2(sum.x / 28.0, shelter.x);
    sky1 = float2(sum.y / 28.0, shelter.y);
    sky2 = float2(sum.z / 28.0, shelter.z);
    sky3 = float2(sum.w / 28.0, shelter.w);
    out.sky0.xy = sky0;
    out.sky1.xy = sky1;
    out.sky2.xy = sky2;
    out.sky3.xy = sky3;
    return out;
}
