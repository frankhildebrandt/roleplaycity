#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct Draw
{
    float4 lens;
    float2 depthScale;
    float focal;
};

struct rpc_main_out
{
    float4 finalColor [[color(0)]];
};

static inline __attribute__((always_inline))
float viewDepth(thread const float& raw, thread const float& near, thread const float& shift)
{
    return near / (raw + shift);
}

static inline __attribute__((always_inline))
float2 renderUV(thread float2& uv)
{
    uv.y = 1.0 - uv.y;
    return uv;
}

static inline __attribute__((always_inline))
float3 pointBehind(thread const float2& uv, thread const float& depth, constant Draw& _70)
{
    return float3((((uv * 2.0) - float2(1.0)) * _70.lens.xy) + _70.lens.zw, -1.0) * depth;
}

static inline __attribute__((always_inline))
float3 pointAt(thread int2& texel, constant Draw& _70, texture2d<float> depthMap, sampler depthMapSmplr)
{
    int2 size = int2(depthMap.get_width(), depthMap.get_height());
    texel = clamp(texel, int2(0), size - int2(1));
    float param = depthMap.read(uint2(texel), 0).x;
    float param_1 = _70.depthScale.x;
    float param_2 = _70.depthScale.y;
    float depth = viewDepth(param, param_1, param_2);
    float2 param_3 = (float2(texel) + float2(0.5)) / float2(size);
    float2 _129 = renderUV(param_3);
    float2 param_4 = _129;
    float param_5 = depth;
    return pointBehind(param_4, param_5, _70);
}

static inline __attribute__((always_inline))
float3 shorter(thread const float3& before, thread const float3& center, thread const float3& after)
{
    float3 a = center - before;
    float3 b = after - center;
    return select(b, a, bool3(abs(a.z) < abs(b.z)));
}

static inline __attribute__((always_inline))
float3 normalAt(thread const int2& texel, thread const float3& center, constant Draw& _70, texture2d<float> depthMap, sampler depthMapSmplr)
{
    int2 param = texel - int2(1, 0);
    float3 _165 = pointAt(param, _70, depthMap, depthMapSmplr);
    int2 param_1 = texel + int2(1, 0);
    float3 _169 = pointAt(param_1, _70, depthMap, depthMapSmplr);
    float3 param_2 = _165;
    float3 param_3 = center;
    float3 param_4 = _169;
    float3 x = shorter(param_2, param_3, param_4);
    int2 param_5 = texel - int2(0, 1);
    float3 _180 = pointAt(param_5, _70, depthMap, depthMapSmplr);
    int2 param_6 = texel + int2(0, 1);
    float3 _184 = pointAt(param_6, _70, depthMap, depthMapSmplr);
    float3 param_7 = _180;
    float3 param_8 = center;
    float3 param_9 = _184;
    float3 y = shorter(param_7, param_8, param_9);
    float3 n = fast::normalize(cross(x, y));
    float3 _200;
    if (dot(n, center) > 0.0)
    {
        _200 = -n;
    }
    else
    {
        _200 = n;
    }
    return _200;
}

fragment rpc_main_out rpc_main(constant Draw& _70 [[buffer(0)]], texture2d<float> depthMap [[texture(0)]], sampler depthMapSmplr [[sampler(0)]], float4 gl_FragCoord [[position]])
{
    rpc_main_out out = {};
    int2 texel = (int2(4) * int2(gl_FragCoord.xy)) + int2(1);
    int2 param = texel;
    float3 _224 = pointAt(param, _70, depthMap, depthMapSmplr);
    float3 center = _224;
    int2 param_1 = texel;
    float3 param_2 = center;
    out.finalColor = float4(normalAt(param_1, param_2, _70, depthMap, depthMapSmplr), fast::min(-center.z, 60000.0));
    return out;
}
