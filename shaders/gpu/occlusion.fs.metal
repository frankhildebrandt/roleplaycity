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
float3 pointBehind(thread const float2& uv, thread const float& depth, constant Draw& _105)
{
    return float3((((uv * 2.0) - float2(1.0)) * _105.lens.xy) + _105.lens.zw, -1.0) * depth;
}

static inline __attribute__((always_inline))
float3 pointAt(thread int2& texel, constant Draw& _105, texture2d<float> depthMap, sampler depthMapSmplr)
{
    int2 size = int2(depthMap.get_width(), depthMap.get_height());
    texel = clamp(texel, int2(0), size - int2(1));
    float param = depthMap.read(uint2(texel), 0).x;
    float param_1 = _105.depthScale.x;
    float param_2 = _105.depthScale.y;
    float depth = viewDepth(param, param_1, param_2);
    float2 param_3 = (float2(texel) + float2(0.5)) / float2(size);
    float2 _185 = renderUV(param_3);
    float2 param_4 = _185;
    float param_5 = depth;
    return pointBehind(param_4, param_5, _105);
}

static inline __attribute__((always_inline))
float3 shorter(thread const float3& before, thread const float3& center, thread const float3& after)
{
    float3 a = center - before;
    float3 b = after - center;
    return select(b, a, bool3(abs(a.z) < abs(b.z)));
}

static inline __attribute__((always_inline))
float3 normalAt(thread const int2& texel, thread const float3& center, constant Draw& _105, texture2d<float> depthMap, sampler depthMapSmplr)
{
    int2 param = texel - int2(1, 0);
    float3 _220 = pointAt(param, _105, depthMap, depthMapSmplr);
    int2 param_1 = texel + int2(1, 0);
    float3 _224 = pointAt(param_1, _105, depthMap, depthMapSmplr);
    float3 param_2 = _220;
    float3 param_3 = center;
    float3 param_4 = _224;
    float3 x = shorter(param_2, param_3, param_4);
    int2 param_5 = texel - int2(0, 1);
    float3 _235 = pointAt(param_5, _105, depthMap, depthMapSmplr);
    int2 param_6 = texel + int2(0, 1);
    float3 _239 = pointAt(param_6, _105, depthMap, depthMapSmplr);
    float3 param_7 = _235;
    float3 param_8 = center;
    float3 param_9 = _239;
    float3 y = shorter(param_7, param_8, param_9);
    float3 n = fast::normalize(cross(x, y));
    float3 _255;
    if (dot(n, center) > 0.0)
    {
        _255 = -n;
    }
    else
    {
        _255 = n;
    }
    return _255;
}

static inline __attribute__((always_inline))
float2 placeOf(thread const float3& point, constant Draw& _105)
{
    return ((((point.xy / float2(-point.z)) - _105.lens.zw) / _105.lens.xy) * 0.5) + float2(0.5);
}

static inline __attribute__((always_inline))
float contact(thread const float3& center, thread const float3& normal, thread const float& facing, thread const float& shift, constant Draw& _105, texture2d<float> depthMap, sampler depthMapSmplr)
{
    float depth = -center.z;
    float away = (_105.probes > 12) ? 36.0 : 26.0;
    if (((_105.probes == 0) || (facing <= 0.0500000007450580596923828125)) || (depth > away))
    {
        return 0.0;
    }
    float bias0 = 0.0030000000260770320892333984375 + fast::min(0.00150000001303851604461669921875 * depth, depth / _105.focal);
    float3 from = center + (normal * bias0);
    float2 size = float2(int2(depthMap.get_width(), depthMap.get_height()));
    float shade = 0.0;
    for (int i = 0; i < _105.probes; i++)
    {
        float t = (float(i) + shift) / float(_105.probes);
        float travel = (0.5 * t) * (0.3499999940395355224609375 + (0.64999997615814208984375 * t));
        float3 point = from + (_105.lightDirection * travel);
        if (point.z > (-0.0500000007450580596923828125))
        {
            break;
        }
        float3 param = point;
        float2 uv = placeOf(param, _105);
        float2 margin = float2(0.5) - abs(uv - float2(0.5));
        float edge = fast::min(margin.x, margin.y);
        if (edge <= 0.0)
        {
            break;
        }
        float2 param_1 = uv;
        float2 _674 = renderUV(param_1);
        int2 param_2 = int2(_674 * size);
        float3 _679 = pointAt(param_2, _105, depthMap, depthMapSmplr);
        float3 obstacle = _679;
        float behind = obstacle.z - point.z;
        float hit = smoothstep(0.00200000009499490261077880859375, 0.01200000010430812835693359375, behind) * (1.0 - smoothstep(0.039999999105930328369140625, 0.070000000298023223876953125 + (0.180000007152557373046875 * travel), behind));
        hit *= (smoothstep(0.0, bias0, dot(obstacle - center, normal)) * smoothstep(0.0, 0.02500000037252902984619140625, edge));
        shade = fast::max(shade, hit * (1.0 - smoothstep(0.119999997317790985107421875, 0.5, travel)));
        if (shade >= 0.9900000095367431640625)
        {
            break;
        }
    }
    return (shade * smoothstep(0.0500000007450580596923828125, 0.3499999940395355224609375, facing)) * (1.0 - smoothstep(away - 12.0, away, depth));
}

static inline __attribute__((always_inline))
float2 raised(thread const float2& horizon, thread const float& low, thread const int2& texel, thread const float3& center, thread const float3& view, thread const float3& normal, constant Draw& _105, texture2d<float> depthMap, sampler depthMapSmplr)
{
    int2 param = texel;
    float3 _268 = pointAt(param, _105, depthMap, depthMapSmplr);
    float3 delta = _268 - center;
    float far = fast::max(length(delta), 9.9999997473787516355514526367188e-05);
    float cosine = dot(delta, view) / far;
    float rise = smoothstep(0.07999999821186065673828125, 0.60000002384185791015625, dot(delta, normal) / far);
    float close = fast::max(horizon.y, rise * (1.0 - smoothstep(0.02999999932944774627685546875, 0.20000000298023223876953125, far)));
    float jump = smoothstep(0.1599999964237213134765625, 0.4600000083446502685546875, delta.z - fast::min(0.14000000059604644775390625, (7.0 * (-center.z)) / _105.focal));
    float weight = fast::clamp(2.0 - ((2.0 * far) / 1.2000000476837158203125), 0.0, 1.0);
    weight *= (1.0 - (jump * fast::max(0.0, 1.0 - (3.0 * close))));
    return float2(fast::max(horizon.x, mix(low, cosine, weight)), close);
}

static inline __attribute__((always_inline))
float arc(thread const float& horizon, thread const float& n)
{
    return 0.25 * ((cos(n) + ((2.0 * horizon) * sin(n))) - cos((2.0 * horizon) - n));
}

static inline __attribute__((always_inline))
float2 openSlice(thread const int2& texel, thread const float3& center, thread const float3& normal, thread const float3& view, thread const float& angle, thread const float& shift, thread const float& radius, constant Draw& _105, texture2d<float> depthMap, sampler depthMapSmplr)
{
    float2 side = float2(cos(angle), sin(angle));
    float2 param = side;
    float2 _375 = renderUV(param);
    float2 param_1 = float2(0.0);
    float2 _378 = renderUV(param_1);
    float3 along = float3(_375 - _378, 0.0);
    float3 across = fast::normalize(cross(along, view));
    float3 level0 = along - (view * dot(along, view));
    float3 inside = normal - (across * dot(normal, across));
    float share = length(inside);
    float n = sign(dot(level0, inside)) * acos(fast::clamp(dot(inside, view) / fast::max(share, 9.9999997473787516355514526367188e-05), -1.0, 1.0));
    float2 low = float2(cos(n + 1.57079601287841796875), cos(n - 1.57079601287841796875));
    float2 left = float2(low.x, 0.0);
    float2 right = float2(low.y, 0.0);
    for (int i = 0; i < 4; i++)
    {
        float t = (float(i) + shift) / 4.0;
        int2 offset = int2(round(side * fast::max((t * t) * radius, float(i) + 1.5)));
        float2 param_2 = left;
        float param_3 = low.x;
        int2 param_4 = texel + offset;
        float3 param_5 = center;
        float3 param_6 = view;
        float3 param_7 = normal;
        left = raised(param_2, param_3, param_4, param_5, param_6, param_7, _105, depthMap, depthMapSmplr);
        float2 param_8 = right;
        float param_9 = low.y;
        int2 param_10 = texel - offset;
        float3 param_11 = center;
        float3 param_12 = view;
        float3 param_13 = normal;
        right = raised(param_8, param_9, param_10, param_11, param_12, param_13, _105, depthMap, depthMapSmplr);
    }
    float ahead = n + fast::clamp(acos(fast::clamp(left.x, -1.0, 1.0)) - n, -1.57079601287841796875, 1.57079601287841796875);
    float behind = n + fast::clamp((-acos(fast::clamp(right.x, -1.0, 1.0))) - n, -1.57079601287841796875, 1.57079601287841796875);
    float support = (left.y + right.y) + (left.y * right.y);
    float param_14 = ahead;
    float param_15 = n;
    float param_16 = behind;
    float param_17 = n;
    return float2(share * (arc(param_14, param_15) + arc(param_16, param_17)), support);
}

fragment rpc_main_out rpc_main(constant Draw& _105 [[buffer(0)]], texture2d<float> depthMap [[texture(0)]], sampler depthMapSmplr [[sampler(0)]], float4 gl_FragCoord [[position]])
{
    rpc_main_out out = {};
    int2 place = int2(gl_FragCoord.xy);
    int2 texel = max((int2(2) * place), int2(1));
    int2 param = texel;
    float3 _759 = pointAt(param, _105, depthMap, depthMapSmplr);
    float3 center = _759;
    float depth = -center.z;
    int2 size = int2(depthMap.get_width(), depthMap.get_height());
    bool _770 = depth > 90.0;
    bool _779;
    if (!_770)
    {
        _779 = any(size < int2(3));
    }
    else
    {
        _779 = _770;
    }
    if (_779)
    {
        out.finalColor = float4(1.0, fast::min(depth, 60000.0), 0.0, 0.0);
        return out;
    }
    float3 view = -fast::normalize(center);
    int2 param_1 = texel;
    float3 param_2 = center;
    float3 normal = normalAt(param_1, param_2, _105, depthMap, depthMapSmplr);
    float radius = fast::min((_105.focal * 1.2000000476837158203125) / depth, 0.2199999988079071044921875 * float(size.y));
    float turn = float((((place.x + place.y) & 3) << 2) + (place.x & 3)) / 16.0;
    float shift = (0.25 * float((place.y - place.x) & 3)) + 0.125;
    float facing = dot(normal, _105.lightDirection);
    float3 param_3 = center;
    float3 param_4 = normal;
    float param_5 = facing;
    float param_6 = shift;
    float shade = contact(param_3, param_4, param_5, param_6, _105, depthMap, depthMapSmplr);
    float plane = fast::max(9.9999997473787516355514526367188e-05, (-dot(normal, center)) / _105.lens.y);
    center += ((normal * 0.00150000001303851604461669921875) * depth);
    float open = 0.0;
    float close = 0.0;
    for (int i = 0; i < 2; i++)
    {
        float angle = (((float(i) + turn) * 2.0) * 1.57079601287841796875) / 2.0;
        int2 param_7 = texel;
        float3 param_8 = center;
        float3 param_9 = normal;
        float3 param_10 = view;
        float param_11 = angle;
        float param_12 = shift;
        float param_13 = radius;
        float2 slice = openSlice(param_7, param_8, param_9, param_10, param_11, param_12, param_13, _105, depthMap, depthMapSmplr);
        open += slice.x;
        close = fast::max(close, slice.y);
    }
    open = powr(fast::clamp(open / 2.0, 0.0, 1.0), 1.7000000476837158203125 + (0.699999988079071044921875 * close));
    open = mix(open, 1.0, smoothstep(54.0, 90.0, depth));
    float _930;
    if (facing > 0.0500000007450580596923828125)
    {
        _930 = plane;
    }
    else
    {
        _930 = -plane;
    }
    out.finalColor = float4(open, depth, shade, _930);
    return out;
}
