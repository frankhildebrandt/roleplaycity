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
    float4 drift;
    float4 veil;
    float4 tone;
};

constant spvUnsafeArray<float2, 6> _1335 = spvUnsafeArray<float2, 6>({ float2(0.20999999344348907470703125, 0.4199999868869781494140625), float2(-0.910000026226043701171875, 0.319999992847442626953125), float2(0.62999999523162841796875, -0.25), float2(-0.25, -0.810000002384185791015625), float2(0.319999992847442626953125, -0.540000021457672119140625), float2(0.7599999904632568359375, 0.5299999713897705078125) });

struct rpc_main_out
{
    float4 finalColor [[color(0)]];
};

struct rpc_main_in
{
    float2 fragTexCoord [[user(locn0)]];
};

static inline __attribute__((always_inline))
float2 tranceUV(thread const float2& uv, thread const float& aspect, constant Draw& _243)
{
    float2 p = ((uv - float2(0.5)) * float2(aspect, 1.0)) * _243.tone.w;
    float s = sin(_243.drift.x);
    float c = cos(_243.drift.x);
    p = float2((c * p.x) - (s * p.y), (s * p.x) + (c * p.y));
    p += (float2(sin((7.0 * p.y) + _243.drift.w), cos((5.0 * p.x) + _243.drift.w)) * _243.drift.z);
    return (p / float2(aspect, 1.0)) + float2(0.5);
}

static inline __attribute__((always_inline))
float2 focalScale(constant Draw& _243)
{
    return float2(_243.cameraProjection[0].x, _243.cameraProjection[1].y);
}

static inline __attribute__((always_inline))
float2 renderUV(thread float2& uv)
{
    uv.y = 1.0 - uv.y;
    return uv;
}

static inline __attribute__((always_inline))
float depthAt(thread const float2& uv, constant Draw& _243, texture2d<float> depthMap, sampler depthMapSmplr)
{
    float2 param = uv;
    float2 _262 = renderUV(param);
    float raw = depthMap.sample(depthMapSmplr, _262, level(0.0)).x;
    return _243.cameraProjection[3].z / (raw + _243.cameraProjection[2].z);
}

static inline __attribute__((always_inline))
float3 viewPosition(thread const float2& uv, constant Draw& _243, texture2d<float> depthMap, sampler depthMapSmplr)
{
    float2 ray = (((uv * 2.0) - float2(1.0)) + _243.cameraProjection[2].xy) / focalScale(_243);
    float2 param = uv;
    return float3(ray, -1.0) * depthAt(param, _243, depthMap, depthMapSmplr);
}

static inline __attribute__((always_inline))
float3 contactNormal(thread const float3& position)
{
    float3 normal = fast::normalize(cross(dfdx(position), dfdy(position)));
    normal = -normal;
    return normal;
}

static inline __attribute__((always_inline))
float nearDistance(constant Draw& _243)
{
    return _243.cameraProjection[3].z / (_243.cameraProjection[2].z + 1.0);
}

static inline __attribute__((always_inline))
float traceThree(thread const float3& origin, thread const float3& direction, thread const float3& t, thread float& shadow, thread const bool& interior, constant Draw& _243, texture2d<float> depthMap, sampler depthMapSmplr)
{
    float3 travel = (t * 0.550000011920928955078125) * (float3(0.3499999940395355224609375) + (t * 0.64999997615814208984375));
    float3 d = -(float3(origin.z) + (travel * direction.z));
    float2 scale = focalScale(_243);
    float3 _339;
    if (interior)
    {
        _339 = d;
    }
    else
    {
        _339 = fast::max(d, float3(nearDistance(_243)));
    }
    float3 divisor = _339;
    float3 x = (((((float3(origin.x) + (travel * direction.x)) * scale.x) / divisor) - float3(_243.cameraProjection[2].x)) * 0.5) + float3(0.5);
    float3 y = (((((float3(origin.y) + (travel * direction.y)) * scale.y) / divisor) - float3(_243.cameraProjection[2].y)) * 0.5) + float3(0.5);
    float2 param = float2(x.x, y.x);
    float2 param_1 = float2(x.y, y.y);
    float2 param_2 = float2(x.z, y.z);
    float3 behind = d - float3(depthAt(param, _243, depthMap, depthMapSmplr), depthAt(param_1, _243, depthMap, depthMapSmplr), depthAt(param_2, _243, depthMap, depthMapSmplr));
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
        fade *= (smoothstep(float3(0.0), float3(0.02500000037252902984619140625), edge) * float3(d > float3(nearDistance(_243))));
    }
    float3 value = hit * fade;
    shadow = fast::max(shadow, value.x);
    float _502;
    if (shadow >= 0.9900000095367431640625)
    {
        _502 = shadow;
    }
    else
    {
        _502 = fast::max(shadow, value.y);
    }
    shadow = _502;
    float _514;
    if (shadow >= 0.9900000095367431640625)
    {
        _514 = shadow;
    }
    else
    {
        _514 = fast::max(shadow, value.z);
    }
    shadow = _514;
    return shadow;
}

static inline __attribute__((always_inline))
float traceContact(thread const float3& origin, thread const float3& direction, thread const int& steps, constant Draw& _243, texture2d<float> depthMap, sampler depthMapSmplr)
{
    float3 last = origin + (direction * 0.550000011920928955078125);
    float2 scale = focalScale(_243);
    float2 a = abs((origin.xy * scale) + (_243.cameraProjection[2].xy * origin.z));
    float2 b = abs((last.xy * scale) + (_243.cameraProjection[2].xy * last.z));
    bool _568 = (-fast::max(origin.z, last.z)) > nearDistance(_243);
    bool _581;
    if (_568)
    {
        _581 = fast::max(a.x, a.y) < ((-0.94900000095367431640625) * origin.z);
    }
    else
    {
        _581 = _568;
    }
    bool _593;
    if (_581)
    {
        _593 = fast::max(b.x, b.y) < ((-0.94900000095367431640625) * last.z);
    }
    else
    {
        _593 = _581;
    }
    bool interior = _593;
    float3 param = origin;
    float3 param_1 = direction;
    float3 param_2 = float3(0.5, 1.5, 2.5) / float3(float(steps));
    float param_3 = 0.0;
    bool param_4 = interior;
    float _610 = traceThree(param, param_1, param_2, param_3, param_4, _243, depthMap, depthMapSmplr);
    float shadow = _610;
    if (shadow < 0.9900000095367431640625)
    {
        float3 param_5 = origin;
        float3 param_6 = direction;
        float3 param_7 = float3(3.5, 4.5, 5.5) / float3(float(steps));
        float param_8 = shadow;
        bool param_9 = interior;
        float _632 = traceThree(param_5, param_6, param_7, param_8, param_9, _243, depthMap, depthMapSmplr);
        shadow = _632;
    }
    if ((steps >= 9) && (shadow < 0.9900000095367431640625))
    {
        float3 param_10 = origin;
        float3 param_11 = direction;
        float3 param_12 = float3(6.5, 7.5, 8.5) / float3(float(steps));
        float param_13 = shadow;
        bool param_14 = interior;
        float _658 = traceThree(param_10, param_11, param_12, param_13, param_14, _243, depthMap, depthMapSmplr);
        shadow = _658;
    }
    if ((steps == 12) && (shadow < 0.9900000095367431640625))
    {
        float3 param_15 = origin;
        float3 param_16 = direction;
        float3 param_17 = float3(0.791666686534881591796875, 0.875, 0.958333313465118408203125);
        float param_18 = shadow;
        bool param_19 = interior;
        float _680 = traceThree(param_15, param_16, param_17, param_18, param_19, _243, depthMap, depthMapSmplr);
        shadow = _680;
    }
    return shadow;
}

static inline __attribute__((always_inline))
float contactShadow(thread const float3& position, constant Draw& _243, texture2d<float> depthMap, sampler depthMapSmplr)
{
    float3 param = position;
    float3 normal = contactNormal(param);
    float facing = dot(normal, float3(_243.lightDirection));
    float depth = -position.z;
    float reach = (_243.rayCount > 2) ? 36.0 : 26.0;
    if ((depth > reach) || (facing <= 0.0500000007450580596923828125))
    {
        return 0.0;
    }
    float3 origin = position + (normal * (0.007000000216066837310791015625 + (0.00150000001303851604461669921875 * depth)));
    float shadow;
    if (_243.rayCount == 1)
    {
        float3 param_1 = origin;
        float3 param_2 = float3(_243.lightDirection);
        int param_3 = 6;
        shadow = traceContact(param_1, param_2, param_3, _243, depthMap, depthMapSmplr);
    }
    else
    {
        float3 spread = cross(normal, float3(_243.lightDirection)) * 0.054999999701976776123046875;
        int steps = (_243.rayCount > 2) ? 12 : 9;
        float3 param_4 = origin;
        float3 param_5 = float3(_243.lightDirection) - spread;
        int param_6 = steps;
        float3 param_7 = origin;
        float3 param_8 = float3(_243.lightDirection) + spread;
        int param_9 = steps;
        shadow = 0.5 * (traceContact(param_4, param_5, param_6, _243, depthMap, depthMapSmplr) + traceContact(param_7, param_8, param_9, _243, depthMap, depthMapSmplr));
        if (_243.rayCount > 2)
        {
            float3 param_10 = origin;
            float3 param_11 = float3(_243.lightDirection);
            int param_12 = 12;
            shadow = mix(shadow, traceContact(param_10, param_11, param_12, _243, depthMap, depthMapSmplr), 0.4000000059604644775390625);
        }
    }
    return ((0.23999999463558197021484375 * shadow) * smoothstep(0.0500000007450580596923828125, 0.3499999940395355224609375, facing)) * (1.0 - smoothstep(reach - 12.0, reach, depth));
}

static inline __attribute__((always_inline))
float2 motionPixels(thread const float2& uv, thread const float3& position, thread const float2& size, constant Draw& _243)
{
    if (_243.lens.x <= 0.0)
    {
        return float2(0.0);
    }
    float4 old = _243.previousClip * float4(position, 1.0);
    if (old.w < nearDistance(_243))
    {
        return float2(0.0);
    }
    float2 velocity = (((((old.xy / float2(old.w)) * 0.5) + float2(0.5)) - uv) * size) * _243.lens.x;
    float limit = fast::min(20.0, size.y * 0.014999999664723873138427734375);
    return velocity * fast::min(1.0, limit / fast::max(length(velocity), 0.001000000047497451305389404296875));
}

static inline __attribute__((always_inline))
bool onSubject(thread const float2& uv, thread const float& alpha, constant Draw& _243, texture2d<float> subjectMap, sampler subjectMapSmplr)
{
    float2 param = uv;
    float2 _1156 = renderUV(param);
    float4 sampleValue = subjectMap.sample(subjectMapSmplr, _1156, level(0.0));
    float _1162;
    if (_243.antialias == 2)
    {
        _1162 = sampleValue.z;
    }
    else
    {
        _1162 = sampleValue.x;
    }
    return _1162 > 0.5;
}

static inline __attribute__((always_inline))
float3 colorAt(thread const float2& uv, texture2d<float> texture0, sampler texture0Smplr)
{
    float2 param = uv;
    float2 _309 = renderUV(param);
    return texture0.sample(texture0Smplr, _309, level(0.0)).xyz;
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
    bool _984 = luma(param_14) < low;
    bool _993;
    if (!_984)
    {
        float3 param_15 = outer;
        _993 = luma(param_15) > high;
    }
    else
    {
        _993 = _984;
    }
    return select(outer, inner, bool3(_993));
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
float3 blurTap(thread const float2& uv, constant Draw& _243, texture2d<float> texture0, sampler texture0Smplr)
{
    float2 param = uv;
    float3 color = colorAt(param, texture0, texture0Smplr);
    float3 _1140;
    if (_243.lightBlur != 0u)
    {
        float3 param_1 = color;
        _1140 = undisplay(param_1);
    }
    else
    {
        _1140 = color;
    }
    return _1140;
}

static inline __attribute__((always_inline))
float3 display(thread const float3& light)
{
    float3 x = light * 1.08000004291534423828125;
    float peak = fast::max(fast::max(x.x, x.y), fast::max(x.z, 9.9999997473787516355514526367188e-05));
    return sqrt(mix(x * ((1.0 - exp(-peak)) / peak), float3(1.0) - exp(-x), float3(0.4000000059604644775390625)));
}

static inline __attribute__((always_inline))
float3 lensColor(thread const float2& uv, thread const float3& position, thread const float2& size, constant Draw& _243, texture2d<float> depthMap, sampler depthMapSmplr, texture2d<float> texture0, sampler texture0Smplr, texture2d<float> subjectMap, sampler subjectMapSmplr)
{
    float2 param = uv;
    float2 _1178 = renderUV(param);
    float4 source = texture0.sample(texture0Smplr, _1178, level(0.0));
    float3 center = source.xyz;
    float2 param_1 = uv;
    float3 param_2 = position;
    float2 param_3 = size;
    float2 motion = motionPixels(param_1, param_2, param_3, _243);
    float depth = -position.z;
    float focus = fast::max(_243.lens.z, nearDistance(_243));
    float power = (1.0 - smoothstep(24.0, 32.0, focus)) / focus;
    float defocus = smoothstep(0.07999999821186065673828125, 0.949999988079071044921875, fast::min(focus, 6.0) * abs(power - (1.0 / depth)));
    float radius = (_243.lens.y * fast::min(5.0, size.y * 0.0040000001899898052215576171875)) * defocus;
    bool _1233 = radius >= 0.3499999940395355224609375;
    bool _1242;
    if (_1233)
    {
        float2 param_4 = uv;
        float param_5 = source.w;
        _1242 = onSubject(param_4, param_5, _243, subjectMap, subjectMapSmplr);
    }
    else
    {
        _1242 = _1233;
    }
    if (_1242)
    {
        radius = 0.0;
    }
    bool _1246 = radius < 0.3499999940395355224609375;
    bool _1254;
    if (_1246)
    {
        _1254 = dot(motion, motion) < 0.4900000095367431640625;
    }
    else
    {
        _1254 = _1246;
    }
    if (_1254)
    {
        float3 _1260;
        if (_243.antialias == 0)
        {
            _1260 = center;
        }
        else
        {
            float3 _1268;
            if (_243.antialias == 1)
            {
                float2 param_6 = uv;
                float2 param_7 = float2(1.0) / size;
                float3 param_8 = center;
                _1268 = smoothEdge(param_6, param_7, param_8, texture0, texture0Smplr);
            }
            else
            {
                float2 param_9 = uv;
                float2 param_10 = float2(1.0) / size;
                float3 param_11 = center;
                _1268 = crisp(param_9, param_10, param_11, texture0, texture0Smplr);
            }
            _1260 = _1268;
        }
        return _1260;
    }
    int taps = (fast::max(_243.lens.x, _243.lens.y) > 0.949999988079071044921875) ? 6 : 4;
    float2 param_12 = uv;
    float3 sum = blurTap(param_12, _243, texture0, texture0Smplr);
    float weight = 1.0;
    for (int i = 0; i < taps; i++)
    {
        float2 offset = ((_1335[i] * radius) + ((motion * (float(i) + 1.0)) / float2(float(2 * taps)))) / size;
        for (int side = -1; side <= 1; side += 2)
        {
            float2 tap = uv + (offset * float(side));
            float2 param_13 = tap;
            float gap = abs(depthAt(param_13, _243, depthMap, depthMapSmplr) - depth) / depth;
            float w = 1.0 - smoothstep(0.0350000001490116119384765625, 0.14000000059604644775390625, gap);
            float2 param_14 = tap;
            sum += (blurTap(param_14, _243, texture0, texture0Smplr) * w);
            weight += w;
        }
    }
    float3 _1403;
    if (_243.lightBlur != 0u)
    {
        float3 param_15 = sum / float3(weight);
        _1403 = display(param_15);
    }
    else
    {
        _1403 = sum / float3(weight);
    }
    return _1403;
}

static inline __attribute__((always_inline))
float3 tranceColor(thread const float2& uv, thread float3& color, thread const float2& size, constant Draw& _243, texture2d<float> texture0, sampler texture0Smplr)
{
    float2 height = float2(size.y / size.x, 1.0);
    if (_243.drift.y > 0.0)
    {
        float2 param = uv + ((float2(1.0, 0.2199999988079071044921875) * _243.drift.y) * height);
        color = mix(color, colorAt(param, texture0, texture0Smplr), float3(0.4199999868869781494140625));
    }
    float2 middle = uv - float2(0.5);
    if (_243.veil.x > 0.0)
    {
        float2 param_1 = uv;
        float3 center = colorAt(param_1, texture0, texture0Smplr);
        float2 param_2 = uv - (middle * _243.veil.x);
        color.x += (0.800000011920928955078125 * (colorAt(param_2, texture0, texture0Smplr).x - center.x));
        float2 param_3 = uv + (middle * _243.veil.x);
        color.z += (0.800000011920928955078125 * (colorAt(param_3, texture0, texture0Smplr).z - center.z));
    }
    float3 param_4 = color;
    color = mix(float3(luma(param_4)), color, float3(1.0 + _243.veil.w)) * (float3(1.0) + _243.tone.xyz);
    color = mix(color, float3(0.660000026226043701171875) + (_243.tone.xyz * 0.5), float3(_243.veil.z));
    return fast::clamp(color * (1.0 - (_243.veil.y * smoothstep(0.2800000011920928955078125, 0.800000011920928955078125, length(middle)))), float3(0.0), float3(1.0));
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Draw& _243 [[buffer(0)]], texture2d<float> texture0 [[texture(0)]], texture2d<float> depthMap [[texture(1)]], texture2d<float> subjectMap [[texture(2)]], sampler texture0Smplr [[sampler(0)]], sampler depthMapSmplr [[sampler(1)]], sampler subjectMapSmplr [[sampler(2)]])
{
    rpc_main_out out = {};
    float2 size = float2(int2(texture0.get_width(), texture0.get_height()));
    float2 _1616;
    if (_243.entranced != 0u)
    {
        float2 param = in.fragTexCoord;
        float param_1 = size.x / size.y;
        _1616 = tranceUV(param, param_1, _243);
    }
    else
    {
        _1616 = in.fragTexCoord;
    }
    float2 uv = _1616;
    float2 param_2 = uv;
    float3 position = viewPosition(param_2, _243, depthMap, depthMapSmplr);
    float _1641;
    if (_243.rayCount > 0)
    {
        float3 param_3 = position;
        _1641 = contactShadow(param_3, _243, depthMap, depthMapSmplr);
    }
    else
    {
        _1641 = 0.0;
    }
    float shade = _1641;
    float2 param_4 = uv;
    float3 param_5 = position;
    float2 param_6 = size;
    float3 color = lensColor(param_4, param_5, param_6, _243, depthMap, depthMapSmplr, texture0, texture0Smplr, subjectMap, subjectMapSmplr) * (1.0 - shade);
    float3 _1665;
    if (_243.entranced != 0u)
    {
        float2 param_7 = uv;
        float3 param_8 = color;
        float2 param_9 = size;
        float3 _1674 = tranceColor(param_7, param_8, param_9, _243, texture0, texture0Smplr);
        _1665 = _1674;
    }
    else
    {
        _1665 = color;
    }
    out.finalColor = float4(_1665, 1.0);
    return out;
}
