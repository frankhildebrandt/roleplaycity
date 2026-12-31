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

constant spvUnsafeArray<float2, 6> _1545 = spvUnsafeArray<float2, 6>({ float2(0.20999999344348907470703125, 0.4199999868869781494140625), float2(-0.910000026226043701171875, 0.319999992847442626953125), float2(0.62999999523162841796875, -0.25), float2(-0.25, -0.810000002384185791015625), float2(0.319999992847442626953125, -0.540000021457672119140625), float2(0.7599999904632568359375, 0.5299999713897705078125) });

struct rpc_main_out
{
    float4 finalColor [[color(0)]];
};

struct rpc_main_in
{
    float2 fragTexCoord [[user(locn0)]];
};

static inline __attribute__((always_inline))
float2 tranceUV(thread const float2& uv, thread const float& aspect, constant Draw& _324)
{
    float2 p = ((uv - float2(0.5)) * float2(aspect, 1.0)) * _324.tone.w;
    float s = sin(_324.drift.x);
    float c = cos(_324.drift.x);
    p = float2((c * p.x) - (s * p.y), (s * p.x) + (c * p.y));
    p += (float2(sin((7.0 * p.y) + _324.drift.w), cos((5.0 * p.x) + _324.drift.w)) * _324.drift.z);
    return (p / float2(aspect, 1.0)) + float2(0.5);
}

static inline __attribute__((always_inline))
float2 renderUV(thread float2& uv)
{
    uv.y = 1.0 - uv.y;
    return uv;
}

static inline __attribute__((always_inline))
float depthAt(thread const float2& uv, constant Draw& _324, texture2d<float> depthMap, sampler depthMapSmplr)
{
    float2 param = uv;
    float2 _343 = renderUV(param);
    float raw = depthMap.sample(depthMapSmplr, _343, level(0.0)).x;
    return _324.cameraProjection[3].z / (raw + _324.cameraProjection[2].z);
}

static inline __attribute__((always_inline))
float layerBelow(thread const float& height)
{
    return (sign(height) * 1.2000000476837158203125) * (1.0 - exp((-abs(height)) / 1.2000000476837158203125));
}

static inline __attribute__((always_inline))
float hotAir(thread const float3& ray, thread const float& depth, constant Draw& _324)
{
    float scale = length(ray);
    float way = fast::min(depth * scale, 500.0);
    float slope = ray.y / scale;
    float climb = slope * way;
    float _1931;
    if (abs(climb) < 0.00999999977648258209228515625)
    {
        _1931 = way * exp((-abs(_324.eyeAbove)) / 1.2000000476837158203125);
    }
    else
    {
        float param = _324.eyeAbove + climb;
        float param_1 = _324.eyeAbove;
        _1931 = (way * (layerBelow(param) - layerBelow(param_1))) / climb;
    }
    float path = _1931;
    float level0 = smoothstep(0.100000001490116119384765625, 0.0, abs(slope)) * smoothstep(120.0, 400.0, way);
    return smoothstep(8.0, 90.0, path) + (0.300000011920928955078125 * level0);
}

static inline __attribute__((always_inline))
float2 ripple(thread const float2& p, constant Draw& _324)
{
    float2 bend = sin(float2((1.2999999523162841796875 * p.y) + (1.89999997615814208984375 * _324.heatPhase), (0.89999997615814208984375 * p.x) + (1.39999997615814208984375 * _324.heatPhase)));
    float side = sin(((1.7000000476837158203125 * p.x) + (1.2000000476837158203125 * bend.x)) + (2.2999999523162841796875 * _324.heatPhase));
    float rise = (0.60000002384185791015625 * sin(((2.099999904632568359375 * p.y) + (1.39999997615814208984375 * bend.y)) - (4.69999980926513671875 * _324.heatPhase))) + (0.4000000059604644775390625 * sin((((3.7000000476837158203125 * p.y) + (1.10000002384185791015625 * p.x)) - (1.5 * bend.x)) - (6.900000095367431640625 * _324.heatPhase)));
    return float2(0.4000000059604644775390625 * side, rise);
}

static inline __attribute__((always_inline))
float2 focalScale(constant Draw& _324)
{
    return float2(_324.cameraProjection[0].x, _324.cameraProjection[1].y);
}

static inline __attribute__((always_inline))
float closestAround(thread const float2& uv, constant Draw& _324, texture2d<float> depthMap, sampler depthMapSmplr)
{
    float2 margin = float2(1.60000002384185791015625) / float2(int2(depthMap.get_width(), depthMap.get_height()));
    float2 param = uv + float2(margin.x, 0.0);
    float2 param_1 = uv - float2(margin.x, 0.0);
    float across = fast::min(depthAt(param, _324, depthMap, depthMapSmplr), depthAt(param_1, _324, depthMap, depthMapSmplr));
    float2 param_2 = uv + float2(0.0, margin.y);
    float2 param_3 = uv - float2(0.0, margin.y);
    float along = fast::min(depthAt(param_2, _324, depthMap, depthMapSmplr), depthAt(param_3, _324, depthMap, depthMapSmplr));
    float2 param_4 = uv;
    return fast::min(depthAt(param_4, _324, depthMap, depthMapSmplr), fast::min(across, along));
}

static inline __attribute__((always_inline))
float2 overGround(thread const float2& uv, thread const float& depth, constant Draw& _324, texture2d<float> depthMap, sampler depthMapSmplr)
{
    if ((_324.heatStrength <= 0.0) || (depth < 28.0))
    {
        return float2(0.0);
    }
    float3 ray = (float3(_324.rayForward) + (float3(_324.rayRight) * ((uv.x * 2.0) - 1.0))) + (float3(_324.rayUp) * ((uv.y * 2.0) - 1.0));
    float2 place = float2(270.0 * precise::atan2(ray.x, -ray.z), (480.0 * ray.y) / length(ray));
    float3 param = ray;
    float param_1 = depth;
    float amount = (_324.heatStrength * fast::min(hotAir(param, param_1, _324), 1.0)) * smoothstep(28.0, 75.0, depth);
    float2 param_2 = place;
    float2 shift = ((ripple(param_2, _324) * (0.001300000003539025783538818359375 * amount)) * 0.5) * focalScale(_324);
    float2 param_3 = uv + shift;
    return shift * smoothstep(28.0, 75.0, closestAround(param_3, _324, depthMap, depthMapSmplr));
}

static inline __attribute__((always_inline))
float2 inColumn(thread const int& i, thread const float2& uv, thread const float& depth, thread const float2& size, constant Draw& _324, texture2d<float> depthMap, sampler depthMapSmplr)
{
    float4 line = _324.columns[2 * i];
    float4 form = _324.columns[(2 * i) + 1];
    if (depth < form.z)
    {
        return float2(0.0);
    }
    float2 aspect = float2(size.x / size.y, 1.0);
    float2 from = (uv - line.xy) * aspect;
    float2 axis = (line.zw - line.xy) * aspect;
    float along = fast::clamp(dot(from, axis) / dot(axis, axis), 0.0, 1.0);
    float aside = length(from - (axis * along)) / (form.x * (1.0 + (1.60000002384185791015625 * along)));
    float amount = (form.w * smoothstep(1.0, 0.20000000298023223876953125, aside)) * (1.0 - (0.89999997615814208984375 * along));
    if (amount <= 0.0)
    {
        return float2(0.0);
    }
    float2 param = ((from * 1.39999997615814208984375) / float2(form.x)) + float2(7.30000019073486328125 * float(i));
    float2 shift = (ripple(param, _324) * ((0.1599999964237213134765625 * fast::min(form.x, 0.02199999988079071044921875)) * amount)) / aspect;
    float2 param_1 = uv + shift;
    return select(shift, float2(0.0), bool2(closestAround(param_1, _324, depthMap, depthMapSmplr) < form.z));
}

static inline __attribute__((always_inline))
float2 heatUV(thread const float2& uv, thread const float2& size, constant Draw& _324, texture2d<float> depthMap, sampler depthMapSmplr)
{
    float2 param = uv;
    float depth = depthAt(param, _324, depthMap, depthMapSmplr);
    float2 param_1 = uv;
    float param_2 = depth;
    float2 shift = overGround(param_1, param_2, _324, depthMap, depthMapSmplr);
    for (int i = 0; i < _324.columnCount; i++)
    {
        int param_3 = i;
        float2 param_4 = uv;
        float param_5 = depth;
        float2 param_6 = size;
        shift += inColumn(param_3, param_4, param_5, param_6, _324, depthMap, depthMapSmplr);
    }
    return uv + shift;
}

static inline __attribute__((always_inline))
float3 viewPosition(thread const float2& uv, constant Draw& _324, texture2d<float> depthMap, sampler depthMapSmplr)
{
    float2 ray = (((uv * 2.0) - float2(1.0)) + _324.cameraProjection[2].xy) / focalScale(_324);
    float2 param = uv;
    return float3(ray, -1.0) * depthAt(param, _324, depthMap, depthMapSmplr);
}

static inline __attribute__((always_inline))
float2 contactTexel(thread const float3& point, thread const float2& size, constant Draw& _324)
{
    float2 uv = ((((point.xy * focalScale(_324)) / float2(-point.z)) - _324.cameraProjection[2].xy) * 0.5) + float2(0.5);
    float2 param = uv;
    float2 _785 = renderUV(param);
    return floor(_785 * size);
}

static inline __attribute__((always_inline))
float contactGap(thread const float3& position, thread const float3& delta, thread const float& coord, thread const float& limit, constant Draw& _324, texture2d<float> depthMap, sampler depthMapSmplr)
{
    float gap = abs(delta.z);
    float depth = -position.z;
    bool _801 = gap <= limit;
    bool _809;
    if (!_801)
    {
        _809 = gap > (0.5 * depth);
    }
    else
    {
        _809 = _801;
    }
    if (_809)
    {
        return gap;
    }
    float3 _819;
    if ((int(coord) & 1) == 0)
    {
        _819 = position + delta;
    }
    else
    {
        _819 = position - delta;
    }
    float3 peer = _819;
    float2 size = float2(int2(depthMap.get_width(), depthMap.get_height()));
    float3 param = position;
    float2 param_1 = size;
    float3 param_2 = peer;
    float2 param_3 = size;
    float2 opposite = (contactTexel(param, param_1, _324) * 2.0) - contactTexel(param_2, param_3, _324);
    bool _853 = any(opposite < float2(0.0));
    bool _861;
    if (!_853)
    {
        _861 = any(opposite >= size);
    }
    else
    {
        _861 = _853;
    }
    if (_861)
    {
        return gap;
    }
    float2 param_4 = (opposite + float2(0.5)) / size;
    float2 _873 = renderUV(param_4);
    float2 param_5 = _873;
    float other = depthAt(param_5, _324, depthMap, depthMapSmplr);
    float residual = abs(depth + (peer.z * (2.0 - (depth / other))));
    return fast::min(gap, residual);
}

static inline __attribute__((always_inline))
float nearDistance(constant Draw& _324)
{
    return _324.cameraProjection[3].z / (_324.cameraProjection[2].z + 1.0);
}

static inline __attribute__((always_inline))
float traceThree(thread const float3& origin, thread const float3& direction, thread const float3& t, thread float& shadow, thread const bool& interior, constant Draw& _324, texture2d<float> depthMap, sampler depthMapSmplr)
{
    float3 travel = (t * 0.550000011920928955078125) * (float3(0.3499999940395355224609375) + (t * 0.64999997615814208984375));
    float3 d = -(float3(origin.z) + (travel * direction.z));
    float2 scale = focalScale(_324);
    float3 _420;
    if (interior)
    {
        _420 = d;
    }
    else
    {
        _420 = fast::max(d, float3(nearDistance(_324)));
    }
    float3 divisor = _420;
    float3 x = (((((float3(origin.x) + (travel * direction.x)) * scale.x) / divisor) - float3(_324.cameraProjection[2].x)) * 0.5) + float3(0.5);
    float3 y = (((((float3(origin.y) + (travel * direction.y)) * scale.y) / divisor) - float3(_324.cameraProjection[2].y)) * 0.5) + float3(0.5);
    float2 param = float2(x.x, y.x);
    float2 param_1 = float2(x.y, y.y);
    float2 param_2 = float2(x.z, y.z);
    float3 behind = d - float3(depthAt(param, _324, depthMap, depthMapSmplr), depthAt(param_1, _324, depthMap, depthMapSmplr), depthAt(param_2, _324, depthMap, depthMapSmplr));
    if (fast::max(behind.x, fast::max(behind.y, behind.z)) <= 0.0030000000260770320892333984375)
    {
        return shadow;
    }
    float3 thickness = float3(0.070000000298023223876953125) + (travel * 0.180000007152557373046875);
    float3 hit = smoothstep(float3(0.0030000000260770320892333984375), float3(0.017999999225139617919921875), behind) * (float3(1.0) - smoothstep(float3(0.039999999105930328369140625), thickness, behind));
    float3 fade = float3(1.0) - smoothstep(float3(0.119999997317790985107421875), float3(0.550000011920928955078125), travel);
    if (!interior)
    {
        float3 edge = fast::min(fast::min(x, float3(1.0) - x), fast::min(y, float3(1.0) - y));
        fade *= (smoothstep(float3(0.0), float3(0.02500000037252902984619140625), edge) * float3(d > float3(nearDistance(_324))));
    }
    float3 value = hit * fade;
    shadow = fast::max(shadow, value.x);
    float _584;
    if (shadow >= 0.9900000095367431640625)
    {
        _584 = shadow;
    }
    else
    {
        _584 = fast::max(shadow, value.y);
    }
    shadow = _584;
    float _596;
    if (shadow >= 0.9900000095367431640625)
    {
        _596 = shadow;
    }
    else
    {
        _596 = fast::max(shadow, value.z);
    }
    shadow = _596;
    return shadow;
}

static inline __attribute__((always_inline))
float traceContact(thread const float3& origin, thread const float3& direction, thread const int& steps, constant Draw& _324, texture2d<float> depthMap, sampler depthMapSmplr)
{
    float3 last = origin + (direction * 0.550000011920928955078125);
    float2 scale = focalScale(_324);
    float2 a = abs((origin.xy * scale) + (_324.cameraProjection[2].xy * origin.z));
    float2 b = abs((last.xy * scale) + (_324.cameraProjection[2].xy * last.z));
    bool _650 = (-fast::max(origin.z, last.z)) > nearDistance(_324);
    bool _663;
    if (_650)
    {
        _663 = fast::max(a.x, a.y) < ((-0.94900000095367431640625) * origin.z);
    }
    else
    {
        _663 = _650;
    }
    bool _675;
    if (_663)
    {
        _675 = fast::max(b.x, b.y) < ((-0.94900000095367431640625) * last.z);
    }
    else
    {
        _675 = _663;
    }
    bool interior = _675;
    float3 param = origin;
    float3 param_1 = direction;
    float3 param_2 = float3(0.5, 1.5, 2.5) / float3(float(steps));
    float param_3 = 0.0;
    bool param_4 = interior;
    float _692 = traceThree(param, param_1, param_2, param_3, param_4, _324, depthMap, depthMapSmplr);
    float shadow = _692;
    if (shadow < 0.9900000095367431640625)
    {
        float3 param_5 = origin;
        float3 param_6 = direction;
        float3 param_7 = float3(3.5, 4.5, 5.5) / float3(float(steps));
        float param_8 = shadow;
        bool param_9 = interior;
        float _714 = traceThree(param_5, param_6, param_7, param_8, param_9, _324, depthMap, depthMapSmplr);
        shadow = _714;
    }
    if ((steps >= 9) && (shadow < 0.9900000095367431640625))
    {
        float3 param_10 = origin;
        float3 param_11 = direction;
        float3 param_12 = float3(6.5, 7.5, 8.5) / float3(float(steps));
        float param_13 = shadow;
        bool param_14 = interior;
        float _740 = traceThree(param_10, param_11, param_12, param_13, param_14, _324, depthMap, depthMapSmplr);
        shadow = _740;
    }
    if ((steps == 12) && (shadow < 0.9900000095367431640625))
    {
        float3 param_15 = origin;
        float3 param_16 = direction;
        float3 param_17 = float3(0.791666686534881591796875, 0.875, 0.958333313465118408203125);
        float param_18 = shadow;
        bool param_19 = interior;
        float _762 = traceThree(param_15, param_16, param_17, param_18, param_19, _324, depthMap, depthMapSmplr);
        shadow = _762;
    }
    return shadow;
}

static inline __attribute__((always_inline))
float contactShadow(thread const float3& position, constant Draw& _324, texture2d<float> depthMap, sampler depthMapSmplr, thread float4& gl_FragCoord)
{
    float3 dx = dfdx(position);
    float3 dy = dfdy(position);
    float3 normal = fast::normalize(cross(dx, dy));
    normal = -normal;
    float facing = dot(normal, float3(_324.lightDirection));
    float depth = -position.z;
    float reach = (_324.rayCount > 2) ? 36.0 : 26.0;
    if ((depth > reach) || (facing <= 0.0500000007450580596923828125))
    {
        return 0.0;
    }
    float pixel = (2.0 * depth) / (focalScale(_324).y * float(int2(depthMap.get_width(), depthMap.get_height()).y));
    float limit = 0.00999999977648258209228515625 + (4.0 * pixel);
    float3 param = position;
    float3 param_1 = dx;
    float param_2 = gl_FragCoord.x;
    float param_3 = limit;
    float3 param_4 = position;
    float3 param_5 = dy;
    float param_6 = gl_FragCoord.y;
    float param_7 = limit;
    float gap = fast::max(contactGap(param, param_1, param_2, param_3, _324, depthMap, depthMapSmplr), contactGap(param_4, param_5, param_6, param_7, _324, depthMap, depthMapSmplr));
    float surface = 1.0 - smoothstep(limit, 0.039999999105930328369140625 + (8.0 * pixel), gap);
    if (surface == 0.0)
    {
        return 0.0;
    }
    float3 origin = position + (normal * (0.004999999888241291046142578125 + fast::min(0.00150000001303851604461669921875 * depth, pixel)));
    float shadow;
    if (_324.rayCount == 1)
    {
        float3 param_8 = origin;
        float3 param_9 = float3(_324.lightDirection);
        int param_10 = 6;
        shadow = traceContact(param_8, param_9, param_10, _324, depthMap, depthMapSmplr);
    }
    else
    {
        float3 spread = cross(normal, float3(_324.lightDirection)) * 0.054999999701976776123046875;
        int steps = (_324.rayCount > 2) ? 12 : 9;
        float3 param_11 = origin;
        float3 param_12 = float3(_324.lightDirection) - spread;
        int param_13 = steps;
        float3 param_14 = origin;
        float3 param_15 = float3(_324.lightDirection) + spread;
        int param_16 = steps;
        shadow = 0.5 * (traceContact(param_11, param_12, param_13, _324, depthMap, depthMapSmplr) + traceContact(param_14, param_15, param_16, _324, depthMap, depthMapSmplr));
        if (_324.rayCount > 2)
        {
            float3 param_17 = origin;
            float3 param_18 = float3(_324.lightDirection);
            int param_19 = 12;
            shadow = mix(shadow, traceContact(param_17, param_18, param_19, _324, depthMap, depthMapSmplr), 0.4000000059604644775390625);
        }
    }
    return (((0.23999999463558197021484375 * surface) * shadow) * smoothstep(0.0500000007450580596923828125, 0.3499999940395355224609375, facing)) * (1.0 - smoothstep(reach - 12.0, reach, depth));
}

static inline __attribute__((always_inline))
float2 motionPixels(thread const float2& uv, thread const float3& position, thread const float2& size, constant Draw& _324)
{
    if (_324.lens.x <= 0.0)
    {
        return float2(0.0);
    }
    float4 old = _324.previousClip * float4(position, 1.0);
    if (old.w < nearDistance(_324))
    {
        return float2(0.0);
    }
    float2 velocity = (((((old.xy / float2(old.w)) * 0.5) + float2(0.5)) - uv) * size) * _324.lens.x;
    float limit = fast::min(20.0, size.y * 0.014999999664723873138427734375);
    return velocity * fast::min(1.0, limit / fast::max(length(velocity), 0.001000000047497451305389404296875));
}

static inline __attribute__((always_inline))
float discRadius(thread const float& depth, thread const float& alpha, thread const float2& size)
{
    return 0.0;
}

static inline __attribute__((always_inline))
float3 colorAt(thread const float2& uv, texture2d<float> texture0, sampler texture0Smplr)
{
    float2 param = uv;
    float2 _390 = renderUV(param);
    return texture0.sample(texture0Smplr, _390, level(0.0)).xyz;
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
    bool _1250 = luma(param_14) < low;
    bool _1259;
    if (!_1250)
    {
        float3 param_15 = outer;
        _1259 = luma(param_15) > high;
    }
    else
    {
        _1259 = _1250;
    }
    return select(outer, inner, bool3(_1259));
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
float3 edged(thread const float2& uv, thread const float2& pixel, thread const float3& center, constant Draw& _324, texture2d<float> texture0, sampler texture0Smplr)
{
    float3 _1340;
    if (_324.antialias == 0)
    {
        _1340 = center;
    }
    else
    {
        float3 _1348;
        if (_324.antialias == 1)
        {
            float2 param = uv;
            float2 param_1 = pixel;
            float3 param_2 = center;
            _1348 = smoothEdge(param, param_1, param_2, texture0, texture0Smplr);
        }
        else
        {
            float2 param_3 = uv;
            float2 param_4 = pixel;
            float3 param_5 = center;
            _1348 = crisp(param_3, param_4, param_5, texture0, texture0Smplr);
        }
        _1340 = _1348;
    }
    return _1340;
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
float3 blurTap(thread const float2& uv, constant Draw& _324, texture2d<float> texture0, sampler texture0Smplr)
{
    float2 param = uv;
    float3 color = colorAt(param, texture0, texture0Smplr);
    float3 _1437;
    if (_324.lightBlur != 0u)
    {
        float3 param_1 = color;
        _1437 = undisplay(param_1);
    }
    else
    {
        _1437 = color;
    }
    return _1437;
}

static inline __attribute__((always_inline))
float3 display(thread const float3& light)
{
    float3 x = light * 1.08000004291534423828125;
    float peak = fast::max(fast::max(x.x, x.y), fast::max(x.z, 9.9999997473787516355514526367188e-05));
    return sqrt(mix(x * ((1.0 - exp(-peak)) / peak), float3(1.0) - exp(-x), float3(0.4000000059604644775390625)));
}

static inline __attribute__((always_inline))
float3 lensColor(thread const float2& uv, thread const float3& position, thread const float2& size, constant Draw& _324, texture2d<float> depthMap, sampler depthMapSmplr, texture2d<float> texture0, sampler texture0Smplr)
{
    float2 param = uv;
    float2 _1454 = renderUV(param);
    float4 source = texture0.sample(texture0Smplr, _1454, level(0.0));
    float3 center = source.xyz;
    float2 param_1 = uv;
    float3 param_2 = position;
    float2 param_3 = size;
    float2 motion = motionPixels(param_1, param_2, param_3, _324);
    float depth = -position.z;
    float param_4 = depth;
    float param_5 = source.w;
    float2 param_6 = size;
    float radius = discRadius(param_4, param_5, param_6);
    bool _1481 = radius < 0.3499999940395355224609375;
    bool _1489;
    if (_1481)
    {
        _1489 = dot(motion, motion) < 0.4900000095367431640625;
    }
    else
    {
        _1489 = _1481;
    }
    if (_1489)
    {
        float2 param_7 = uv;
        float2 param_8 = float2(1.0) / size;
        float3 param_9 = center;
        return edged(param_7, param_8, param_9, _324, texture0, texture0Smplr);
    }
    int taps = (fast::max(_324.lens.x, _324.lens.y) > 0.949999988079071044921875) ? 6 : 4;
    float2 param_10 = uv;
    float3 sum = blurTap(param_10, _324, texture0, texture0Smplr);
    float weight = 1.0;
    for (int i = 0; i < taps; i++)
    {
        float2 offset = ((_1545[i] * radius) + ((motion * (float(i) + 1.0)) / float2(float(2 * taps)))) / size;
        for (int side = -1; side <= 1; side += 2)
        {
            float2 tap = uv + (offset * float(side));
            float2 param_11 = tap;
            float gap = abs(depthAt(param_11, _324, depthMap, depthMapSmplr) - depth) / depth;
            float w = 1.0 - smoothstep(0.0350000001490116119384765625, 0.14000000059604644775390625, gap);
            float2 param_12 = tap;
            sum += (blurTap(param_12, _324, texture0, texture0Smplr) * w);
            weight += w;
        }
    }
    float3 _1613;
    if (_324.lightBlur != 0u)
    {
        float3 param_13 = sum / float3(weight);
        _1613 = display(param_13);
    }
    else
    {
        _1613 = sum / float3(weight);
    }
    return _1613;
}

static inline __attribute__((always_inline))
float3 tranceColor(thread const float2& uv, thread float3& color, thread const float2& size, constant Draw& _324, texture2d<float> texture0, sampler texture0Smplr)
{
    float2 height = float2(size.y / size.x, 1.0);
    if (_324.drift.y > 0.0)
    {
        float2 param = uv + ((float2(1.0, 0.2199999988079071044921875) * _324.drift.y) * height);
        color = mix(color, colorAt(param, texture0, texture0Smplr), float3(0.4199999868869781494140625));
    }
    float2 middle = uv - float2(0.5);
    if (_324.veil.x > 0.0)
    {
        float2 param_1 = uv;
        float3 center = colorAt(param_1, texture0, texture0Smplr);
        float2 param_2 = uv - (middle * _324.veil.x);
        color.x += (0.800000011920928955078125 * (colorAt(param_2, texture0, texture0Smplr).x - center.x));
        float2 param_3 = uv + (middle * _324.veil.x);
        color.z += (0.800000011920928955078125 * (colorAt(param_3, texture0, texture0Smplr).z - center.z));
    }
    float3 param_4 = color;
    color = mix(float3(luma(param_4)), color, float3(1.0 + _324.veil.w)) * (float3(1.0) + _324.tone.xyz);
    color = mix(color, float3(0.660000026226043701171875) + (_324.tone.xyz * 0.5), float3(_324.veil.z));
    return fast::clamp(color * (1.0 - (_324.veil.y * smoothstep(0.2800000011920928955078125, 0.800000011920928955078125, length(middle)))), float3(0.0), float3(1.0));
}

static inline __attribute__((always_inline))
float beyondWhite(thread const float3& color)
{
    float top = fast::max(color.x, fast::max(color.y, color.z));
    float peak = -log(fast::max(1.0 - (top * top), 0.001000000047497451305389404296875));
    float share = fast::clamp((peak - 2.2000000476837158203125) / 2.7999999523162841796875, 0.0, 1.0);
    return share * share;
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Draw& _324 [[buffer(0)]], texture2d<float> texture0 [[texture(0)]], texture2d<float> depthMap [[texture(1)]], sampler texture0Smplr [[sampler(0)]], sampler depthMapSmplr [[sampler(1)]], float4 gl_FragCoord [[position]])
{
    rpc_main_out out = {};
    float2 size = float2(int2(texture0.get_width(), texture0.get_height()));
    float2 _2280;
    if (_324.entranced != 0u)
    {
        float2 param = in.fragTexCoord;
        float param_1 = size.x / size.y;
        _2280 = tranceUV(param, param_1, _324);
    }
    else
    {
        _2280 = in.fragTexCoord;
    }
    float2 uv = _2280;
    bool _2299 = _324.heatStrength > 0.0;
    bool _2306;
    if (!_2299)
    {
        _2306 = _324.columnCount > 0;
    }
    else
    {
        _2306 = _2299;
    }
    if (_2306)
    {
        float2 param_2 = uv;
        float2 param_3 = size;
        uv = heatUV(param_2, param_3, _324, depthMap, depthMapSmplr);
    }
    float2 param_4 = uv;
    float3 position = viewPosition(param_4, _324, depthMap, depthMapSmplr);
    float _2322;
    if (_324.rayCount > 0)
    {
        float3 param_5 = position;
        _2322 = contactShadow(param_5, _324, depthMap, depthMapSmplr, gl_FragCoord);
    }
    else
    {
        _2322 = 0.0;
    }
    float shade = _2322;
    float2 param_6 = uv;
    float3 param_7 = position;
    float2 param_8 = size;
    float3 color = lensColor(param_6, param_7, param_8, _324, depthMap, depthMapSmplr, texture0, texture0Smplr) * (1.0 - shade);
    if (_324.entranced != 0u)
    {
        float2 param_9 = uv;
        float3 param_10 = color;
        float2 param_11 = size;
        float3 _2352 = tranceColor(param_9, param_10, param_11, _324, texture0, texture0Smplr);
        color = _2352;
    }
    float _2360;
    if (_324.glowing != 0u)
    {
        float3 param_12 = color;
        _2360 = 1.0 - beyondWhite(param_12);
    }
    else
    {
        _2360 = 1.0;
    }
    out.finalColor = float4(color, _2360);
    return out;
}
