#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct Draw
{
    float slice;
};

struct rpc_main_out
{
    float4 result [[color(0)]];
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
    float2 _52 = renderUV(param);
    return texture0.sample(texture0Smplr, _52, level(0.0)).xy;
}

static inline __attribute__((always_inline))
float escape(thread const float3& p, thread const float2& side, thread const float& rise, thread float2& roof, texture2d<float> texture0, sampler texture0Smplr)
{
    bool under = roof.x > (p.y + 0.4000000059604644775390625);
    float light = 1.0;
    float travel = 0.449999988079071044921875;
    int i = 0;
    for (; (i < 8) && (light > 0.039999999105930328369140625); i++, travel *= 1.7200000286102294921875)
    {
        float3 q = p + (float3(side.x, rise, side.y) * travel);
        float2 param = q.xz;
        float2 cover = coverAt(param, texture0, texture0Smplr);
        bool _112;
        if (under)
        {
            _112 = q.y > roof.x;
        }
        else
        {
            _112 = under;
        }
        if (_112)
        {
            return light * (1.0 - roof.y);
        }
        if (cover.x > q.y)
        {
            if (under)
            {
                roof = cover;
            }
            else
            {
                light *= (1.0 - cover.y);
            }
        }
        else
        {
            under = false;
        }
    }
    return light;
}

fragment rpc_main_out rpc_main(constant Draw& _157 [[buffer(0)]], texture2d<float> texture0 [[texture(0)]], sampler texture0Smplr [[sampler(0)]], float4 gl_FragCoord [[position]])
{
    rpc_main_out out = {};
    float2 result = {};
    float3 p = float3(gl_FragCoord.x, _157.slice + 0.5, gl_FragCoord.y) * 1.5;
    float2 param = p.xz;
    float2 roof = coverAt(param, texture0, texture0Smplr);
    float sum = 0.0;
    for (int i = 0; i < 28; i++)
    {
        float radius = sqrt((float(i) + 0.5) / 28.0);
        float angle = 2.399962902069091796875 * float(i);
        float3 param_1 = p;
        float2 param_2 = float2(cos(angle), sin(angle));
        float param_3 = sqrt(1.0 - (radius * radius)) / radius;
        float2 param_4 = roof;
        float _213 = escape(param_1, param_2, param_3, param_4, texture0, texture0Smplr);
        sum += _213;
    }
    result = float2(sum / 28.0, smoothstep(0.300000011920928955078125, 1.2000000476837158203125, roof.x - p.y) * step(0.89999997615814208984375, roof.y));
    out.result.xy = result;
    return out;
}
