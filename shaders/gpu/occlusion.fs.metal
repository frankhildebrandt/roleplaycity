#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct Draw
{
    float4 lens;
    float2 depthScale;
    float focal;
    int probes;
    float3 lightDirection;
};

struct rpc_main_out
{
    float4 finalColor [[color(0)]];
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
float3 pointAt(thread int2& texel, texture2d<float> depthMap, sampler depthMapSmplr, constant Draw& _121)
{
    int2 size = int2(depthMap.get_width(), depthMap.get_height());
    texel = clamp(texel, int2(0), size - int2(1));
    float2 param = (float2(texel) + float2(0.5)) / float2(size);
    float2 _112 = renderUV(param);
    float2 screen = (_112 * 2.0) - float2(1.0);
    float param_1 = depthMap.read(uint2(texel), 0).x;
    float param_2 = _121.depthScale.x;
    float param_3 = _121.depthScale.y;
    return float3((screen * _121.lens.xy) + _121.lens.zw, -1.0) * viewDepth(param_1, param_2, param_3);
}

static inline __attribute__((always_inline))
float3 shorter(thread const float3& before, thread const float3& center, thread const float3& after)
{
    float3 a = center - before;
    float3 b = after - center;
    return select(b, a, bool3(abs(a.z) < abs(b.z)));
}

static inline __attribute__((always_inline))
float3 normalAt(thread const int2& texel, thread const float3& center, texture2d<float> depthMap, sampler depthMapSmplr, constant Draw& _121)
{
    int2 param = texel - int2(1, 0);
    float3 _182 = pointAt(param, depthMap, depthMapSmplr, _121);
    int2 param_1 = texel + int2(1, 0);
    float3 _186 = pointAt(param_1, depthMap, depthMapSmplr, _121);
    float3 param_2 = _182;
    float3 param_3 = center;
    float3 param_4 = _186;
    float3 x = shorter(param_2, param_3, param_4);
    int2 param_5 = texel - int2(0, 1);
    float3 _197 = pointAt(param_5, depthMap, depthMapSmplr, _121);
    int2 param_6 = texel + int2(0, 1);
    float3 _201 = pointAt(param_6, depthMap, depthMapSmplr, _121);
    float3 param_7 = _197;
    float3 param_8 = center;
    float3 param_9 = _201;
    float3 y = shorter(param_7, param_8, param_9);
    float3 n = fast::normalize(cross(x, y));
    float3 _217;
    if (dot(n, center) > 0.0)
    {
        _217 = -n;
    }
    else
    {
        _217 = n;
    }
    return _217;
}

static inline __attribute__((always_inline))
float contact(thread const float3& center, thread const float3& normal, thread const float& shift, texture2d<float> depthMap, sampler depthMapSmplr, constant Draw& _121)
{
    float facing = dot(normal, _121.lightDirection);
    float depth = -center.z;
    float away = (_121.probes > 12) ? 36.0 : 26.0;
    if (((_121.probes == 0) || (facing <= 0.0500000007450580596923828125)) || (depth > away))
    {
        return 0.0;
    }
    float3 from = center + (normal * (0.004999999888241291046142578125 + (0.00150000001303851604461669921875 * depth)));
    float2 size = float2(int2(depthMap.get_width(), depthMap.get_height()));
    float shade = 0.0;
    for (int i = 0; i < _121.probes; i++)
    {
        float t = (float(i) + shift) / float(_121.probes);
        float travel = (0.5 * t) * (0.3499999940395355224609375 + (0.64999997615814208984375 * t));
        float3 point = from + (_121.lightDirection * travel);
        float2 uv = ((((point.xy / float2(-point.z)) - _121.lens.zw) / _121.lens.xy) * 0.5) + float2(0.5);
        bool _551 = point.z > (-0.0500000007450580596923828125);
        bool _563;
        if (!_551)
        {
            _563 = any(abs(uv - float2(0.5)) > float2(0.5));
        }
        else
        {
            _563 = _551;
        }
        if (_563)
        {
            break;
        }
        float2 param = uv;
        float2 _570 = renderUV(param);
        int2 param_1 = int2(_570 * size);
        float3 _575 = pointAt(param_1, depthMap, depthMapSmplr, _121);
        float behind = _575.z - point.z;
        float hit = smoothstep(0.00200000009499490261077880859375, 0.01200000010430812835693359375, behind) * (1.0 - smoothstep(0.039999999105930328369140625, 0.070000000298023223876953125 + (0.180000007152557373046875 * travel), behind));
        shade = fast::max(shade, hit * (1.0 - smoothstep(0.119999997317790985107421875, 0.5, travel)));
    }
    return (shade * smoothstep(0.0500000007450580596923828125, 0.3499999940395355224609375, facing)) * (1.0 - smoothstep(away - 12.0, away, depth));
}

static inline __attribute__((always_inline))
float raised(thread const float& horizon, thread const float& low, thread const int2& texel, thread const float3& center, thread const float3& view, texture2d<float> depthMap, sampler depthMapSmplr, constant Draw& _121)
{
    int2 param = texel;
    float3 _230 = pointAt(param, depthMap, depthMapSmplr, _121);
    float3 delta = _230 - center;
    float far = length(delta);
    float weight = fast::clamp(2.0 - ((2.0 * far) / 1.2000000476837158203125), 0.0, 1.0);
    return fast::max(horizon, mix(low, dot(delta, view) / fast::max(far, 9.9999997473787516355514526367188e-05), weight));
}

static inline __attribute__((always_inline))
float arc(thread const float& horizon, thread const float& n)
{
    return 0.25 * ((cos(n) + ((2.0 * horizon) * sin(n))) - cos((2.0 * horizon) - n));
}

static inline __attribute__((always_inline))
float openSlice(thread const int2& texel, thread const float3& center, thread const float3& normal, thread const float3& view, thread const float& angle, thread const float& shift, thread const float& radius, texture2d<float> depthMap, sampler depthMapSmplr, constant Draw& _121)
{
    float2 side = float2(cos(angle), sin(angle));
    float2 param = side;
    float2 _284 = renderUV(param);
    float2 param_1 = float2(0.0);
    float2 _287 = renderUV(param_1);
    float3 along = float3(_284 - _287, 0.0);
    float3 across = fast::normalize(cross(along, view));
    float3 level0 = along - (view * dot(along, view));
    float3 inside = normal - (across * dot(normal, across));
    float share = length(inside);
    float n = sign(dot(level0, inside)) * acos(fast::clamp(dot(inside, view) / fast::max(share, 9.9999997473787516355514526367188e-05), -1.0, 1.0));
    float2 low = float2(cos(n + 1.57079601287841796875), cos(n - 1.57079601287841796875));
    float2 horizon = low;
    for (int i = 0; i < 4; i++)
    {
        float t = (float(i) + shift) / 4.0;
        int2 offset = int2(round(side * fast::max((t * t) * radius, float(i) + 1.5)));
        float param_2 = horizon.x;
        float param_3 = low.x;
        int2 param_4 = texel + offset;
        float3 param_5 = center;
        float3 param_6 = view;
        horizon.x = raised(param_2, param_3, param_4, param_5, param_6, depthMap, depthMapSmplr, _121);
        float param_7 = horizon.y;
        float param_8 = low.y;
        int2 param_9 = texel - offset;
        float3 param_10 = center;
        float3 param_11 = view;
        horizon.y = raised(param_7, param_8, param_9, param_10, param_11, depthMap, depthMapSmplr, _121);
    }
    float ahead = n + fast::clamp(acos(fast::clamp(horizon.x, -1.0, 1.0)) - n, -1.57079601287841796875, 1.57079601287841796875);
    float behind = n + fast::clamp((-acos(fast::clamp(horizon.y, -1.0, 1.0))) - n, -1.57079601287841796875, 1.57079601287841796875);
    float param_12 = ahead;
    float param_13 = n;
    float param_14 = behind;
    float param_15 = n;
    return share * (arc(param_12, param_13) + arc(param_14, param_15));
}

fragment rpc_main_out rpc_main(constant Draw& _121 [[buffer(0)]], texture2d<float> depthMap [[texture(0)]], sampler depthMapSmplr [[sampler(0)]], float4 gl_FragCoord [[position]])
{
    rpc_main_out out = {};
    int2 place = int2(gl_FragCoord.xy);
    int2 texel = int2(2) * place;
    int2 param = texel;
    float3 _633 = pointAt(param, depthMap, depthMapSmplr, _121);
    float3 center = _633;
    float depth = -center.z;
    if (depth > 90.0)
    {
        out.finalColor = float4(1.0, fast::min(depth, 60000.0), 0.0, 1.0);
        return out;
    }
    float3 view = -fast::normalize(center);
    int2 param_1 = texel;
    float3 param_2 = center;
    float3 normal = normalAt(param_1, param_2, depthMap, depthMapSmplr, _121);
    float radius = fast::min((_121.focal * 1.2000000476837158203125) / depth, 0.2199999988079071044921875 * float(int2(depthMap.get_width(), depthMap.get_height()).y));
    float turn = float((((place.x + place.y) & 3) << 2) + (place.x & 3)) / 16.0;
    float shift = (0.25 * float((place.y - place.x) & 3)) + 0.125;
    float3 param_3 = center;
    float3 param_4 = normal;
    float param_5 = shift;
    float shade = contact(param_3, param_4, param_5, depthMap, depthMapSmplr, _121);
    center += ((normal * 0.00150000001303851604461669921875) * depth);
    float open = 0.0;
    for (int i = 0; i < 2; i++)
    {
        int2 param_6 = texel;
        float3 param_7 = center;
        float3 param_8 = normal;
        float3 param_9 = view;
        float param_10 = (((float(i) + turn) * 2.0) * 1.57079601287841796875) / 2.0;
        float param_11 = shift;
        float param_12 = radius;
        open += openSlice(param_6, param_7, param_8, param_9, param_10, param_11, param_12, depthMap, depthMapSmplr, _121);
    }
    open = powr(fast::clamp(open / 2.0, 0.0, 1.0), 1.7000000476837158203125);
    out.finalColor = float4(mix(open, 1.0, smoothstep(54.0, 90.0, depth)), depth, shade, 1.0);
    return out;
}
