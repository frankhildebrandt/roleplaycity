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

// Implementation of signed integer mod accurate to SPIR-V specification
template<typename Tx, typename Ty>
inline Tx spvSMod(Tx x, Ty y)
{
    Tx remainder = x - y * (x / y);
    return select(Tx(remainder + y), remainder, remainder == 0 || (x >= 0) == (y >= 0));
}

struct Edge
{
    float2 toward;
    float3 place;
    short open;
};

struct Draw
{
    float4 lens;
    float2 depthScale;
    float focal;
    float3 sideways;
    float3 upwards;
    float3 backwards;
    float3 eye;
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
float3 pointBehind(thread const float2& uv, thread const float& depth, constant Draw& _133)
{
    return float3((((uv * 2.0) - float2(1.0)) * _133.lens.xy) + _133.lens.zw, -1.0) * depth;
}

static inline __attribute__((always_inline))
float3 pointAt(thread int2& texel, constant Draw& _133, texture2d<float> depthMap, sampler depthMapSmplr)
{
    int2 size = int2(depthMap.get_width(), depthMap.get_height());
    texel = clamp(texel, int2(0), size - int2(1));
    float param = depthMap.read(uint2(texel), 0).x;
    float param_1 = _133.depthScale.x;
    float param_2 = _133.depthScale.y;
    float depth = viewDepth(param, param_1, param_2);
    float2 param_3 = (float2(texel) + float2(0.5)) / float2(size);
    float2 _192 = renderUV(param_3);
    float2 param_4 = _192;
    float param_5 = depth;
    return pointBehind(param_4, param_5, _133);
}

static inline __attribute__((always_inline))
float3 shorter(thread const float3& before, thread const float3& center, thread const float3& after)
{
    float3 a = center - before;
    float3 b = after - center;
    return select(b, a, bool3(abs(a.z) < abs(b.z)));
}

static inline __attribute__((always_inline))
float3 normalAt(thread const int2& texel, thread const float3& center, constant Draw& _133, texture2d<float> depthMap, sampler depthMapSmplr)
{
    int2 param = texel - int2(1, 0);
    float3 _227 = pointAt(param, _133, depthMap, depthMapSmplr);
    int2 param_1 = texel + int2(1, 0);
    float3 _231 = pointAt(param_1, _133, depthMap, depthMapSmplr);
    float3 param_2 = _227;
    float3 param_3 = center;
    float3 param_4 = _231;
    float3 x = shorter(param_2, param_3, param_4);
    int2 param_5 = texel - int2(0, 1);
    float3 _242 = pointAt(param_5, _133, depthMap, depthMapSmplr);
    int2 param_6 = texel + int2(0, 1);
    float3 _246 = pointAt(param_6, _133, depthMap, depthMapSmplr);
    float3 param_7 = _242;
    float3 param_8 = center;
    float3 param_9 = _246;
    float3 y = shorter(param_7, param_8, param_9);
    float3 n = fast::normalize(cross(x, y));
    float3 _262;
    if (dot(n, center) > 0.0)
    {
        _262 = -n;
    }
    else
    {
        _262 = n;
    }
    return _262;
}

static inline __attribute__((always_inline))
float3 inWorld(thread const float3& point, constant Draw& _133)
{
    return ((_133.sideways * point.x) + (_133.upwards * point.y)) + (_133.backwards * point.z);
}

static inline __attribute__((always_inline))
float4 grainAt(thread const float3& place, thread const float& scale, constant Draw& _133, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float2 across = float2(0.709999978542327880859375, 0.5299999713897705078125);
    float2 near = place.xz + (across * place.y);
    float2 start = _133.eye.xz + (across * _133.eye.y);
    return noiseMap.sample(noiseMapSmplr, ((near * scale) + fract(start * scale)), level(0.0));
}

static inline __attribute__((always_inline))
float searchFrom(thread const float3& place, thread const float& brittle, thread const float& metre, constant Draw& _133, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float3 param = place;
    float param_1 = 0.310000002384185791015625;
    float _721;
    if (grainAt(param, param_1, _133, noiseMap, noiseMapSmplr).w < 0.439999997615814208984375)
    {
        _721 = (0.01600000075995922088623046875 * brittle) + (1.5 / metre);
    }
    else
    {
        _721 = 0.054999999701976776123046875 * brittle;
    }
    float longest = _721;
    return fast::min(metre * longest, 48.0);
}

static inline __attribute__((always_inline))
float2 spoke(thread const int& i)
{
    float angle = (6.283185482025146484375 * float(i)) / 8.0;
    return float2(cos(angle), sin(angle));
}

static inline __attribute__((always_inline))
float3 pointNear(thread const int2& texel, thread const float2& _step, constant Draw& _133, texture2d<float> depthMap, sampler depthMapSmplr)
{
    int2 param = texel + int2(round(_step));
    float3 _278 = pointAt(param, _133, depthMap, depthMapSmplr);
    return _278;
}

static inline __attribute__((always_inline))
float pixelsToEdge(thread const int2& texel, thread const float3& center, thread const float3& normal, thread const float2& toward, thread const float& reach, constant Draw& _133, texture2d<float> depthMap, sampler depthMapSmplr)
{
    float slack = 0.00120000005699694156646728515625 + (0.000600000028498470783233642578125 * (-center.z));
    int2 param = texel;
    float2 param_1 = toward * reach;
    float3 _step = pointNear(param, param_1, _133, depthMap, depthMapSmplr) - center;
    if (dot(_step, normal) > (-fast::max(slack, 0.2199999988079071044921875 * fast::min(length(_step), 0.054999999701976776123046875))))
    {
        return -1.0;
    }
    float inside = 0.0;
    float outside = reach;
    int i = 0;
    for (;;)
    {
        bool _326 = i < 6;
        bool _334;
        if (_326)
        {
            _334 = (outside - inside) > 0.60000002384185791015625;
        }
        else
        {
            _334 = _326;
        }
        if (_334)
        {
            float middle = 0.5 * (inside + outside);
            int2 param_2 = texel;
            float2 param_3 = toward * middle;
            if (dot(pointNear(param_2, param_3, _133, depthMap, depthMapSmplr) - center, normal) > (-slack))
            {
                inside = middle;
            }
            else
            {
                outside = middle;
            }
            i++;
            continue;
        }
        else
        {
            break;
        }
    }
    return outside;
}

static inline __attribute__((always_inline))
float2 towardEdge(thread const int2& texel, thread const float3& center, thread const float3& normal, thread const float& reach, constant Draw& _133, texture2d<float> depthMap, sampler depthMapSmplr)
{
    float nearest = reach;
    int best = -1;
    int _404;
    spvUnsafeArray<float, 8> hits;
    for (int i = 0; i < 8; i++)
    {
        if ((i == 4) && (best < 0))
        {
            return float2(0.0);
        }
        if (i < 4)
        {
            _404 = 2 * i;
        }
        else
        {
            _404 = ((2 * i) + 1) - 8;
        }
        int turn = _404;
        int param = turn;
        int2 param_1 = texel;
        float3 param_2 = center;
        float3 param_3 = normal;
        float2 param_4 = spoke(param);
        float param_5 = reach;
        hits[turn] = pixelsToEdge(param_1, param_2, param_3, param_4, param_5, _133, depthMap, depthMapSmplr);
        bool _438 = hits[turn] < 0.0;
        bool _447;
        if (!_438)
        {
            _447 = hits[turn] >= nearest;
        }
        else
        {
            _447 = _438;
        }
        if (_447)
        {
            continue;
        }
        nearest = hits[turn];
        best = turn;
    }
    int before = spvSMod((best + 8) - 1, 8);
    int after = spvSMod(best + 1, 8);
    bool _470 = hits[before] < 0.0;
    bool _488;
    if (!_470)
    {
        bool _477 = hits[after] >= 0.0;
        bool _487;
        if (_477)
        {
            _487 = hits[after] < hits[before];
        }
        else
        {
            _487 = _477;
        }
        _488 = _487;
    }
    else
    {
        _488 = _470;
    }
    int other = _488 ? after : before;
    int param_6 = best;
    float2 a = spoke(param_6) * nearest;
    if (hits[other] < 0.0)
    {
        return a;
    }
    int param_7 = other;
    float2 along = (spoke(param_7) * hits[other]) - a;
    float share = (-dot(a, along)) / fast::max(dot(along, along), 0.00999999977648258209228515625);
    float2 _532;
    if ((share < 0.0) || (share > 1.0))
    {
        _532 = a;
    }
    else
    {
        _532 = a + (along * share);
    }
    return _532;
}

static inline __attribute__((always_inline))
Edge nearestEdge(thread const int2& texel, thread const float3& center, thread const float3& normal, thread const float& reach, constant Draw& _133, texture2d<float> depthMap, sampler depthMapSmplr)
{
    int2 param = texel;
    float3 param_1 = center;
    float3 param_2 = normal;
    float param_3 = reach;
    float2 toward = towardEdge(param, param_1, param_2, param_3, _133, depthMap, depthMapSmplr);
    float far = length(toward);
    float slack = 0.0024999999441206455230712890625 + (0.00120000005699694156646728515625 * (-center.z));
    bool _566 = far == 0.0;
    bool _586;
    if (!_566)
    {
        int2 param_4 = texel;
        float2 param_5 = toward * ((-2.0) / far);
        _586 = abs(dot(pointNear(param_4, param_5, _133, depthMap, depthMapSmplr) - center, normal)) > slack;
    }
    else
    {
        _586 = _566;
    }
    if (_586)
    {
        return Edge{ float2(0.0), center, short(false) };
    }
    float2 param_6 = ((float2(texel) + float2(0.5)) + toward) / float2(int2(depthMap.get_width(), depthMap.get_height()));
    float2 _606 = renderUV(param_6);
    float2 param_7 = _606;
    float param_8 = 1.0;
    float3 ray = pointBehind(param_7, param_8, _133);
    float3 place = ray * (dot(center, normal) / dot(ray, normal));
    int2 param_9 = texel;
    float2 param_10 = toward * (1.0 + (3.0 / far));
    float3 next = pointNear(param_9, param_10, _133, depthMap, depthMapSmplr) - place;
    if (dot(next, normal) > ((-0.4199999868869781494140625) * length(next)))
    {
        return Edge{ float2(0.0), center, short(false) };
    }
    return Edge{ toward, place, short(length(next) > 0.13750000298023223876953125) };
}

static inline __attribute__((always_inline))
float damage(thread const float3& place, thread const float& brittle, constant Draw& _133, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float3 param = place;
    float param_1 = 0.310000002384185791015625;
    float4 broad = grainAt(param, param_1, _133, noiseMap, noiseMapSmplr);
    float3 param_2 = place;
    float param_3 = 1.2999999523162841796875;
    float4 fine = grainAt(param_2, param_3, _133, noiseMap, noiseMapSmplr);
    float struck = smoothstep(0.5, 0.60000002384185791015625, broad.w) * smoothstep(0.37999999523162841796875, 0.62000000476837158203125, fine.x);
    return brittle * ((0.00200000009499490261077880859375 + (0.01200000010430812835693359375 * fine.w)) + (0.041000001132488250732421875 * struck));
}

static inline __attribute__((always_inline))
float3 broken(thread const float3& own, thread const float3& behind, thread const bool& open, thread const float& inside, thread const float3& place, constant Draw& _133, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    if (open)
    {
        return behind;
    }
    float3 param = place;
    float param_1 = 6.0;
    float pale = 0.980000019073486328125 + (0.3400000035762786865234375 * grainAt(param, param_1, _133, noiseMap, noiseMapSmplr).y);
    return (mix(own, behind, float3(0.5)) * pale) * (1.0 - (0.37999999523162841796875 * exp((-fast::max(inside, 0.0)) / 0.0040000001899898052215576171875)));
}

fragment rpc_main_out rpc_main(constant Draw& _133 [[buffer(0)]], texture2d<float> depthMap [[texture(0)]], texture2d<float> scene [[texture(1)]], texture2d<float> albedoMap [[texture(2)]], texture2d<float> noiseMap [[texture(3)]], sampler depthMapSmplr [[sampler(0)]], sampler sceneSmplr [[sampler(1)]], sampler albedoMapSmplr [[sampler(2)]], sampler noiseMapSmplr [[sampler(3)]], float4 gl_FragCoord [[position]])
{
    rpc_main_out out = {};
    int2 texel = int2(gl_FragCoord.xy);
    float cover = albedoMap.read(uint2(texel), 0).w;
    float brittle = 2.0 * (1.0 - cover);
    if ((cover < 0.449999988079071044921875) || (brittle < 0.0500000007450580596923828125))
    {
        discard_fragment();
    }
    int2 param = texel;
    float3 _841 = pointAt(param, _133, depthMap, depthMapSmplr);
    float3 center = _841;
    float depth = -center.z;
    float pixel = depth / _133.focal;
    float largest = (0.054999999701976776123046875 * brittle) / pixel;
    if ((depth > 26.0) || (largest < 1.0))
    {
        discard_fragment();
    }
    int2 param_1 = texel;
    float3 param_2 = center;
    float3 normal = normalAt(param_1, param_2, _133, depthMap, depthMapSmplr);
    float3 param_3 = center;
    float3 param_4 = inWorld(param_3, _133);
    float param_5 = brittle;
    float param_6 = 1.0 / pixel;
    int2 param_7 = texel;
    float3 param_8 = center;
    float3 param_9 = normal;
    float param_10 = searchFrom(param_4, param_5, param_6, _133, noiseMap, noiseMapSmplr);
    Edge edge = nearestEdge(param_7, param_8, param_9, param_10, _133, depthMap, depthMapSmplr);
    if (all(edge.toward == float2(0.0)))
    {
        discard_fragment();
    }
    float3 param_11 = edge.place;
    float3 param_12 = inWorld(param_11, _133);
    float param_13 = brittle;
    float deep = damage(param_12, param_13, _133, noiseMap, noiseMapSmplr);
    float away = length(edge.place - center);
    if (bool(edge.open))
    {
        deep *= smoothstep(0.100000001490116119384765625, 0.300000011920928955078125, dot(normal, -fast::normalize(center)));
    }
    float cut = smoothstep(-0.699999988079071044921875, 0.699999988079071044921875, (deep - away) / pixel);
    float3 own = scene.read(uint2(texel), 0).xyz;
    int2 mirrored = texel + int2(round(edge.toward * (2.0 + (1.0 / length(edge.toward)))));
    float3 behind = scene.read(uint2(clamp(mirrored, int2(0), int2(scene.get_width(), scene.get_height()) - int2(1))), 0).xyz;
    float _972;
    if (bool(edge.open))
    {
        _972 = 0.0;
    }
    else
    {
        _972 = 1.0 - smoothstep(0.0, (0.00999999977648258209228515625 * brittle) + pixel, away);
    }
    float worn = _972;
    float3 rounded = mix(own, behind, float3(0.449999988079071044921875 * worn)) * (1.0 + ((0.119999997317790985107421875 * brittle) * worn));
    float3 param_14 = center;
    float3 param_15 = own;
    float3 param_16 = behind;
    bool param_17 = bool(edge.open);
    float param_18 = deep - away;
    float3 param_19 = inWorld(param_14, _133);
    float3 result = mix(rounded, broken(param_15, param_16, param_17, param_18, param_19, _133, noiseMap, noiseMapSmplr), float3(cut));
    float share = (1.0 - smoothstep(15.6000003814697265625, 26.0, depth)) * smoothstep(1.0, 2.0, largest);
    out.finalColor = float4(mix(own, result, float3(share)), 1.0);
    return out;
}
