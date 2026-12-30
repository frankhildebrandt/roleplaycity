#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct Draw
{
    float reach;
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
float2 ovalStep(thread const float2& size, thread float2& fragTexCoord)
{
    float2 aside = (((fragTexCoord * 2.0) - float2(1.0)) * size) / float2(length(size));
    return aside * 0.616441428661346435546875;
}

static inline __attribute__((always_inline))
float2 renderUV(thread float2& uv)
{
    uv.y = 1.0 - uv.y;
    return uv;
}

static inline __attribute__((always_inline))
float4 layerAt(thread float2& offset, thread const float2& oval, thread const float2& size, thread float2& fragTexCoord, texture2d<float> layer, sampler layerSmplr)
{
    offset -= (oval * dot(offset, oval));
    float2 param = fragTexCoord + (offset / size);
    float2 _116 = renderUV(param);
    return layer.sample(layerSmplr, _116, level(0.0));
}

static inline __attribute__((always_inline))
float2 ringPoint(thread const int& ring, thread const int& i, thread const int& rings)
{
    float angle = (6.283185482025146484375 * (float(i) + (0.5 * float(ring & 1)))) / float(6 * ring);
    return (float2(cos(angle), sin(angle)) * float(ring)) / float2(float(rings));
}

static inline __attribute__((always_inline))
float shareOf(thread const float& blur, thread const float& middle, thread const float& away, constant Draw& _146)
{
    if (blur > 1.5)
    {
        return 0.0;
    }
    if (middle < 0.0)
    {
        return smoothstep(0.100000001490116119384765625, 0.300000011920928955078125, blur - middle);
    }
    float _141;
    if (blur > 0.0)
    {
        _141 = fast::clamp(((_146.reach * blur) - away) + 1.0, 0.0, 1.0);
    }
    else
    {
        _141 = 0.0;
    }
    return _141;
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Draw& _146 [[buffer(0)]], texture2d<float> layer [[texture(0)]], sampler layerSmplr [[sampler(0)]])
{
    rpc_main_out out = {};
    float2 size = float2(int2(layer.get_width(), layer.get_height()));
    float2 param = size;
    float2 oval = ovalStep(param, in.fragTexCoord);
    float2 param_1 = float2(0.0);
    float2 param_2 = oval;
    float2 param_3 = size;
    float4 _179 = layerAt(param_1, param_2, param_3, in.fragTexCoord, layer, layerSmplr);
    float4 center = _179;
    bool covered = center.w < 0.0;
    float _190;
    if (covered)
    {
        _190 = 1.0;
    }
    else
    {
        _190 = center.w;
    }
    float radius = _146.reach * _190;
    bool _200 = center.w == 0.0;
    bool _207;
    if (!_200)
    {
        _207 = center.w > 1.5;
    }
    else
    {
        _207 = _200;
    }
    if (_207)
    {
        out.finalColor = float4(0.0);
        return out;
    }
    int rings = covered ? 2 : 5;
    float4 _221;
    if (covered)
    {
        _221 = float4(0.0);
    }
    else
    {
        _221 = float4(center.xyz, 1.0);
    }
    float4 sum = _221;
    for (int ring = 1; ring <= rings; ring++)
    {
        for (int i = 0; i < (6 * ring); i++)
        {
            int param_4 = ring;
            int param_5 = i;
            int param_6 = rings;
            float2 offset = ringPoint(param_4, param_5, param_6) * radius;
            float2 param_7 = offset;
            float2 param_8 = oval;
            float2 param_9 = size;
            float4 _269 = layerAt(param_7, param_8, param_9, in.fragTexCoord, layer, layerSmplr);
            float4 tap = _269;
            float param_10 = tap.w;
            float param_11 = center.w;
            float param_12 = length(offset);
            sum += (float4(tap.xyz, 1.0) * shareOf(param_10, param_11, param_12, _146));
        }
    }
    float4 _296;
    if (sum.w > 0.0)
    {
        _296 = float4(sum.xyz / float3(sum.w), 1.0);
    }
    else
    {
        _296 = float4(0.0);
    }
    out.finalColor = _296;
    return out;
}
