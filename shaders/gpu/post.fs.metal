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
    uint antialias;
};

constant spvUnsafeArray<float2, 4> _968 = spvUnsafeArray<float2, 4>({ float2(0.20999999344348907470703125, 0.4199999868869781494140625), float2(-0.910000026226043701171875, 0.319999992847442626953125), float2(0.62999999523162841796875, -0.25), float2(-0.25, -0.810000002384185791015625) });

struct rpc_main_out
{
    float4 finalColor [[color(0)]];
};

struct rpc_main_in
{
    float2 fragTexCoord [[user(locn0)]];
};

static inline __attribute__((always_inline))
float2 focalScale(constant Draw& _94)
{
    return float2(_94.cameraProjection[0].x, _94.cameraProjection[1].y);
}

static inline __attribute__((always_inline))
float2 renderUV(thread float2& uv)
{
    uv.y = 1.0 - uv.y;
    return uv;
}

static inline __attribute__((always_inline))
float depthAt(thread const float2& uv, constant Draw& _94, texture2d<float> depthMap, sampler depthMapSmplr)
{
    float2 param = uv;
    float2 _116 = renderUV(param);
    float raw = depthMap.sample(depthMapSmplr, _116, level(0.0)).x;
    return _94.cameraProjection[3].z / (raw + _94.cameraProjection[2].z);
}

static inline __attribute__((always_inline))
float3 viewPosition(thread const float2& uv, constant Draw& _94, texture2d<float> depthMap, sampler depthMapSmplr)
{
    float2 ray = (((uv * 2.0) - float2(1.0)) + _94.cameraProjection[2].xy) / focalScale(_94);
    float2 param = uv;
    return float3(ray, -1.0) * depthAt(param, _94, depthMap, depthMapSmplr);
}

static inline __attribute__((always_inline))
float3 contactNormal(thread const float3& position)
{
    float3 normal = fast::normalize(cross(dfdx(position), dfdy(position)));
    normal = -normal;
    return normal;
}

static inline __attribute__((always_inline))
float nearDistance(constant Draw& _94)
{
    return _94.cameraProjection[3].z / (_94.cameraProjection[2].z + 1.0);
}

static inline __attribute__((always_inline))
float traceThree(thread const float3& origin, thread const float3& direction, thread const float3& t, thread float& shadow, thread const bool& interior, constant Draw& _94, texture2d<float> depthMap, sampler depthMapSmplr)
{
    float3 travel = (t * 0.550000011920928955078125) * (float3(0.3499999940395355224609375) + (t * 0.64999997615814208984375));
    float3 d = -(float3(origin.z) + (travel * direction.z));
    float2 scale = focalScale(_94);
    float3 _196;
    if (interior)
    {
        _196 = d;
    }
    else
    {
        _196 = fast::max(d, float3(nearDistance(_94)));
    }
    float3 divisor = _196;
    float3 x = (((((float3(origin.x) + (travel * direction.x)) * scale.x) / divisor) - float3(_94.cameraProjection[2].x)) * 0.5) + float3(0.5);
    float3 y = (((((float3(origin.y) + (travel * direction.y)) * scale.y) / divisor) - float3(_94.cameraProjection[2].y)) * 0.5) + float3(0.5);
    float2 param = float2(x.x, y.x);
    float2 param_1 = float2(x.y, y.y);
    float2 param_2 = float2(x.z, y.z);
    float3 behind = d - float3(depthAt(param, _94, depthMap, depthMapSmplr), depthAt(param_1, _94, depthMap, depthMapSmplr), depthAt(param_2, _94, depthMap, depthMapSmplr));
    if (fast::max(behind.x, fast::max(behind.y, behind.z)) <= 0.0030000000260770320892333984375)
    {
        return shadow;
    }
    float3 thickness = float3(0.070000000298023223876953125) + (travel * 0.180000007152557373046875);
    float3 hit = smoothstep(float3(0.0030000000260770320892333984375), float3(0.02500000037252902984619140625), behind) * (float3(1.0) - smoothstep(float3(0.039999999105930328369140625), thickness, behind));
    float3 fade = float3(1.0) - smoothstep(float3(0.119999997317790985107421875), float3(0.550000011920928955078125), travel);
    if (!interior)
    {
        float3 edge = fast::min(fast::min(x, float3(1.0) - x), fast::min(y, float3(1.0) - y));
        fade *= (smoothstep(float3(0.0), float3(0.02500000037252902984619140625), edge) * float3(d > float3(nearDistance(_94))));
    }
    float3 value = hit * fade;
    shadow = fast::max(shadow, value.x);
    float _359;
    if (shadow >= 0.9900000095367431640625)
    {
        _359 = shadow;
    }
    else
    {
        _359 = fast::max(shadow, value.y);
    }
    shadow = _359;
    float _371;
    if (shadow >= 0.9900000095367431640625)
    {
        _371 = shadow;
    }
    else
    {
        _371 = fast::max(shadow, value.z);
    }
    shadow = _371;
    return shadow;
}

static inline __attribute__((always_inline))
float traceContact(thread const float3& origin, thread const float3& direction, thread const int& steps, constant Draw& _94, texture2d<float> depthMap, sampler depthMapSmplr)
{
    float3 last = origin + (direction * 0.550000011920928955078125);
    float2 scale = focalScale(_94);
    float2 a = abs((origin.xy * scale) + (_94.cameraProjection[2].xy * origin.z));
    float2 b = abs((last.xy * scale) + (_94.cameraProjection[2].xy * last.z));
    bool _425 = (-fast::max(origin.z, last.z)) > nearDistance(_94);
    bool _438;
    if (_425)
    {
        _438 = fast::max(a.x, a.y) < ((-0.94900000095367431640625) * origin.z);
    }
    else
    {
        _438 = _425;
    }
    bool _450;
    if (_438)
    {
        _450 = fast::max(b.x, b.y) < ((-0.94900000095367431640625) * last.z);
    }
    else
    {
        _450 = _438;
    }
    bool interior = _450;
    float3 param = origin;
    float3 param_1 = direction;
    float3 param_2 = float3(0.5, 1.5, 2.5) / float3(float(steps));
    float param_3 = 0.0;
    bool param_4 = interior;
    float _467 = traceThree(param, param_1, param_2, param_3, param_4, _94, depthMap, depthMapSmplr);
    float shadow = _467;
    if (shadow < 0.9900000095367431640625)
    {
        float3 param_5 = origin;
        float3 param_6 = direction;
        float3 param_7 = float3(3.5, 4.5, 5.5) / float3(float(steps));
        float param_8 = shadow;
        bool param_9 = interior;
        float _489 = traceThree(param_5, param_6, param_7, param_8, param_9, _94, depthMap, depthMapSmplr);
        shadow = _489;
    }
    if ((steps == 9) && (shadow < 0.9900000095367431640625))
    {
        float3 param_10 = origin;
        float3 param_11 = direction;
        float3 param_12 = float3(0.72222220897674560546875, 0.833333313465118408203125, 0.9444444179534912109375);
        float param_13 = shadow;
        bool param_14 = interior;
        float _511 = traceThree(param_10, param_11, param_12, param_13, param_14, _94, depthMap, depthMapSmplr);
        shadow = _511;
    }
    return shadow;
}

static inline __attribute__((always_inline))
float contactShadow(thread const float3& position, constant Draw& _94, texture2d<float> depthMap, sampler depthMapSmplr)
{
    float3 param = position;
    float3 normal = contactNormal(param);
    float facing = dot(normal, float3(_94.lightDirection));
    float depth = -position.z;
    if ((depth > 26.0) || (facing <= 0.0500000007450580596923828125))
    {
        return 0.0;
    }
    float3 origin = position + (normal * (0.007000000216066837310791015625 + (0.00150000001303851604461669921875 * depth)));
    float shadow;
    if (_94.rayCount == 1)
    {
        float3 param_1 = origin;
        float3 param_2 = float3(_94.lightDirection);
        int param_3 = 6;
        shadow = traceContact(param_1, param_2, param_3, _94, depthMap, depthMapSmplr);
    }
    else
    {
        float3 spread = cross(normal, float3(_94.lightDirection)) * 0.054999999701976776123046875;
        float3 param_4 = origin;
        float3 param_5 = float3(_94.lightDirection) - spread;
        int param_6 = 9;
        float3 param_7 = origin;
        float3 param_8 = float3(_94.lightDirection) + spread;
        int param_9 = 9;
        shadow = 0.5 * (traceContact(param_4, param_5, param_6, _94, depthMap, depthMapSmplr) + traceContact(param_7, param_8, param_9, _94, depthMap, depthMapSmplr));
    }
    return ((0.23999999463558197021484375 * shadow) * smoothstep(0.0500000007450580596923828125, 0.3499999940395355224609375, facing)) * (1.0 - smoothstep(14.0, 26.0, depth));
}

static inline __attribute__((always_inline))
float3 colorAt(thread const float2& uv, texture2d<float> texture0, sampler texture0Smplr)
{
    float2 param = uv;
    float2 _166 = renderUV(param);
    return texture0.sample(texture0Smplr, _166, level(0.0)).xyz;
}

static inline __attribute__((always_inline))
float2 motionPixels(thread const float2& uv, thread const float3& position, thread const float2& size, constant Draw& _94)
{
    if (_94.lens.x <= 0.0)
    {
        return float2(0.0);
    }
    float4 old = _94.previousClip * float4(position, 1.0);
    if (old.w < nearDistance(_94))
    {
        return float2(0.0);
    }
    float2 velocity = (((((old.xy / float2(old.w)) * 0.5) + float2(0.5)) - uv) * size) * _94.lens.x;
    float limit = fast::min(20.0, size.y * 0.014999999664723873138427734375);
    return velocity * fast::min(1.0, limit / fast::max(length(velocity), 0.001000000047497451305389404296875));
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
    bool _792 = luma(param_14) < low;
    bool _801;
    if (!_792)
    {
        float3 param_15 = outer;
        _801 = luma(param_15) > high;
    }
    else
    {
        _801 = _792;
    }
    return select(outer, inner, bool3(_801));
}

static inline __attribute__((always_inline))
float3 lensColor(thread const float2& uv, thread const float3& position, thread const float2& size, constant Draw& _94, texture2d<float> depthMap, sampler depthMapSmplr, texture2d<float> texture0, sampler texture0Smplr)
{
    float2 param = uv;
    float3 center = colorAt(param, texture0, texture0Smplr);
    float2 param_1 = uv;
    float3 param_2 = position;
    float2 param_3 = size;
    float2 motion = motionPixels(param_1, param_2, param_3, _94);
    float depth = -position.z;
    float defocus = smoothstep(0.07999999821186065673828125, 0.949999988079071044921875, abs(1.0 - (fast::max(_94.lens.z, nearDistance(_94)) / depth)));
    float radius = (_94.lens.y * fast::min(5.0, size.y * 0.0040000001899898052215576171875)) * defocus;
    bool _910 = radius < 0.3499999940395355224609375;
    bool _918;
    if (_910)
    {
        _918 = dot(motion, motion) < 0.4900000095367431640625;
    }
    else
    {
        _918 = _910;
    }
    if (_918)
    {
        float3 _926;
        if (_94.antialias != 0u)
        {
            float2 param_4 = uv;
            float2 param_5 = float2(1.0) / size;
            float3 param_6 = center;
            _926 = smoothEdge(param_4, param_5, param_6, texture0, texture0Smplr);
        }
        else
        {
            _926 = center;
        }
        return _926;
    }
    float3 sum = center;
    float weight = 1.0;
    for (int i = 0; i < 4; i++)
    {
        float2 offset = ((_968[i] * radius) + ((motion * (float(i) + 1.0)) * 0.125)) / size;
        for (int side = -1; side <= 1; side += 2)
        {
            float2 tap = uv + (offset * float(side));
            float2 param_7 = tap;
            float gap = abs(depthAt(param_7, _94, depthMap, depthMapSmplr) - depth) / depth;
            float w = 1.0 - smoothstep(0.0350000001490116119384765625, 0.14000000059604644775390625, gap);
            float2 param_8 = tap;
            sum += (colorAt(param_8, texture0, texture0Smplr) * w);
            weight += w;
        }
    }
    return sum / float3(weight);
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Draw& _94 [[buffer(0)]], texture2d<float> texture0 [[texture(0)]], texture2d<float> depthMap [[texture(1)]], sampler texture0Smplr [[sampler(0)]], sampler depthMapSmplr [[sampler(1)]])
{
    rpc_main_out out = {};
    float2 size = float2(int2(texture0.get_width(), texture0.get_height()));
    float2 param = in.fragTexCoord;
    float3 position = viewPosition(param, _94, depthMap, depthMapSmplr);
    float _1052;
    if (_94.rayCount > 0)
    {
        float3 param_1 = position;
        _1052 = contactShadow(param_1, _94, depthMap, depthMapSmplr);
    }
    else
    {
        _1052 = 0.0;
    }
    float shade = _1052;
    float2 param_2 = in.fragTexCoord;
    float3 param_3 = position;
    float2 param_4 = size;
    float3 color = lensColor(param_2, param_3, param_4, _94, depthMap, depthMapSmplr, texture0, texture0Smplr);
    out.finalColor = float4(color * (1.0 - shade), 1.0);
    return out;
}
