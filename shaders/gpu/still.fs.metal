#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct Draw
{
    float4x4 cameraProjection;
    float4x4 previousClip;
    float3 lens;
    packed_float3 lightDirection;
    int rayCount;
    int antialias;
    uint lightBlur;
    uint entranced;
    uint glowing;
    float4 drift;
    float4 veil;
    float4 tone;
    packed_float3 rayRight;
    float heatStrength;
    packed_float3 rayUp;
    float eyeAbove;
    packed_float3 rayForward;
    float heatPhase;
    float4 columns[16];
    int columnCount;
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
float3 colorAt(thread const float2& uv, texture2d<float> texture0, sampler texture0Smplr)
{
    float2 param = uv;
    float2 _101 = renderUV(param);
    return texture0.sample(texture0Smplr, _101, level(0.0)).xyz;
}

static inline __attribute__((always_inline))
float luma(thread const float3& color)
{
    return dot(color, float3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));
}

static inline __attribute__((always_inline))
float3 smoothEdge(thread const float2& uv, thread const float2& pixel, thread const float3& center, texture2d<float> texture0, sampler texture0Smplr)
{
    float2 param = uv + float2(-pixel.x, pixel.y);
    float3 param_1 = colorAt(param, texture0, texture0Smplr);
    float nw = luma(param_1);
    float2 param_2 = uv + pixel;
    float3 param_3 = colorAt(param_2, texture0, texture0Smplr);
    float ne = luma(param_3);
    float2 param_4 = uv - pixel;
    float3 param_5 = colorAt(param_4, texture0, texture0Smplr);
    float sw = luma(param_5);
    float2 param_6 = uv + float2(pixel.x, -pixel.y);
    float3 param_7 = colorAt(param_6, texture0, texture0Smplr);
    float se = luma(param_7);
    float3 param_8 = center;
    float low = fast::min(luma(param_8), fast::min(fast::min(nw, ne), fast::min(sw, se)));
    float3 param_9 = center;
    float high = fast::max(luma(param_9), fast::max(fast::max(nw, ne), fast::max(sw, se)));
    if ((high - low) < fast::max(0.04500000178813934326171875, high * 0.1500000059604644775390625))
    {
        return center;
    }
    float2 edge = float2(((nw + ne) - sw) - se, ((sw + nw) - se) - ne);
    float bias0 = fast::max(0.008000000379979610443115234375, (((nw + ne) + sw) + se) * 0.03125);
    edge = pixel * fast::clamp(edge / float2(fast::min(abs(edge.x), abs(edge.y)) + bias0), float2(-6.0), float2(6.0));
    float2 param_10 = uv - (edge / float2(6.0));
    float2 param_11 = uv + (edge / float2(6.0));
    float3 inner = (colorAt(param_10, texture0, texture0Smplr) + colorAt(param_11, texture0, texture0Smplr)) * 0.5;
    float2 param_12 = uv - (edge * 0.5);
    float2 param_13 = uv + (edge * 0.5);
    float3 outer = (inner * 0.5) + ((colorAt(param_12, texture0, texture0Smplr) + colorAt(param_13, texture0, texture0Smplr)) * 0.25);
    float3 param_14 = outer;
    bool _275 = luma(param_14) < low;
    bool _284;
    if (!_275)
    {
        float3 param_15 = outer;
        _284 = luma(param_15) > high;
    }
    else
    {
        _284 = _275;
    }
    return select(outer, inner, bool3(_284));
}

static inline __attribute__((always_inline))
float3 crisp(thread const float2& uv, thread const float2& pixel, thread const float3& center, texture2d<float> texture0, sampler texture0Smplr)
{
    float2 param = uv + float2(0.0, pixel.y);
    float3 n = colorAt(param, texture0, texture0Smplr);
    float2 param_1 = uv - float2(0.0, pixel.y);
    float3 s = colorAt(param_1, texture0, texture0Smplr);
    float2 param_2 = uv + float2(pixel.x, 0.0);
    float3 e = colorAt(param_2, texture0, texture0Smplr);
    float2 param_3 = uv - float2(pixel.x, 0.0);
    float3 w = colorAt(param_3, texture0, texture0Smplr);
    float3 low = fast::min(center, fast::min(fast::min(n, s), fast::min(e, w)));
    float3 high = fast::max(center, fast::max(fast::max(n, s), fast::max(e, w)));
    return fast::clamp(center + ((((((center * 4.0) - n) - s) - e) - w) * 0.25), low, high);
}

static inline __attribute__((always_inline))
float3 edged(thread const float2& uv, thread const float2& pixel, thread const float3& center, texture2d<float> texture0, sampler texture0Smplr, constant Draw& _369)
{
    float3 _376;
    if (_369.antialias == 0)
    {
        _376 = center;
    }
    else
    {
        float3 _385;
        if (_369.antialias == 1)
        {
            float2 param = uv;
            float2 param_1 = pixel;
            float3 param_2 = center;
            _385 = smoothEdge(param, param_1, param_2, texture0, texture0Smplr);
        }
        else
        {
            float2 param_3 = uv;
            float2 param_4 = pixel;
            float3 param_5 = center;
            _385 = crisp(param_3, param_4, param_5, texture0, texture0Smplr);
        }
        _376 = _385;
    }
    return _376;
}

static inline __attribute__((always_inline))
float beyondWhite(thread const float3& color)
{
    float top = fast::max(color.x, fast::max(color.y, color.z));
    float peak = -log(fast::max(1.0 - (top * top), 0.001000000047497451305389404296875));
    float share = fast::clamp((peak - 2.2000000476837158203125) / 2.7999999523162841796875, 0.0, 1.0);
    return share * share;
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Draw& _369 [[buffer(0)]], texture2d<float> texture0 [[texture(0)]], sampler texture0Smplr [[sampler(0)]])
{
    rpc_main_out out = {};
    float2 size = float2(int2(texture0.get_width(), texture0.get_height()));
    float2 param = in.fragTexCoord;
    float2 param_1 = in.fragTexCoord;
    float2 param_2 = float2(1.0) / size;
    float3 param_3 = colorAt(param, texture0, texture0Smplr);
    float3 color = edged(param_1, param_2, param_3, texture0, texture0Smplr, _369);
    float _435;
    if (_369.glowing != 0u)
    {
        float3 param_4 = color;
        _435 = 1.0 - beyondWhite(param_4);
    }
    else
    {
        _435 = 1.0;
    }
    out.finalColor = float4(color, _435);
    return out;
}
