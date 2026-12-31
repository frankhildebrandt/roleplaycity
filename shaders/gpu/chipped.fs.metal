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
    int2 across;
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
float3 pointBehind(thread const float2& uv, thread const float& depth, constant Draw& _154)
{
    return float3((((uv * 2.0) - float2(1.0)) * _154.lens.xy) + _154.lens.zw, -1.0) * depth;
}

static inline __attribute__((always_inline))
float3 pointAt(thread int2& texel, constant Draw& _154, texture2d<float> depthMap, sampler depthMapSmplr)
{
    int2 size = int2(depthMap.get_width(), depthMap.get_height());
    texel = clamp(texel, int2(0), size - int2(1));
    float param = depthMap.read(uint2(texel), 0).x;
    float param_1 = _154.depthScale.x;
    float param_2 = _154.depthScale.y;
    float depth = viewDepth(param, param_1, param_2);
    float2 param_3 = (float2(texel) + float2(0.5)) / float2(size);
    float2 _213 = renderUV(param_3);
    float2 param_4 = _213;
    float param_5 = depth;
    return pointBehind(param_4, param_5, _154);
}

static inline __attribute__((always_inline))
float3 shorter(thread const float3& before, thread const float3& center, thread const float3& after)
{
    float3 a = center - before;
    float3 b = after - center;
    return select(b, a, bool3(abs(a.z) < abs(b.z)));
}

static inline __attribute__((always_inline))
float3 normalAt(thread const int2& texel, thread const float3& center, constant Draw& _154, texture2d<float> depthMap, sampler depthMapSmplr)
{
    int2 param = texel - int2(1, 0);
    float3 _248 = pointAt(param, _154, depthMap, depthMapSmplr);
    int2 param_1 = texel + int2(1, 0);
    float3 _252 = pointAt(param_1, _154, depthMap, depthMapSmplr);
    float3 param_2 = _248;
    float3 param_3 = center;
    float3 param_4 = _252;
    float3 x = shorter(param_2, param_3, param_4);
    int2 param_5 = texel - int2(0, 1);
    float3 _263 = pointAt(param_5, _154, depthMap, depthMapSmplr);
    int2 param_6 = texel + int2(0, 1);
    float3 _267 = pointAt(param_6, _154, depthMap, depthMapSmplr);
    float3 param_7 = _263;
    float3 param_8 = center;
    float3 param_9 = _267;
    float3 y = shorter(param_7, param_8, param_9);
    float3 n = fast::normalize(cross(x, y));
    float3 _283;
    if (dot(n, center) > 0.0)
    {
        _283 = -n;
    }
    else
    {
        _283 = n;
    }
    return _283;
}

static inline __attribute__((always_inline))
float3 inWorld(thread const float3& point, constant Draw& _154)
{
    return ((_154.sideways * point.x) + (_154.upwards * point.y)) + (_154.backwards * point.z);
}

static inline __attribute__((always_inline))
float4 grainAt(thread const float3& place, thread const float& scale, thread const float& pixel, constant Draw& _154, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float2 across = float2(0.709999978542327880859375, 0.5299999713897705078125);
    float2 near = place.xz + (across * place.y);
    float2 start = _154.eye.xz + (across * _154.eye.y);
    float width = scale * pixel;
    return noiseMap.sample(noiseMapSmplr, ((near * scale) + fract(start * scale)), gradient2d(float2(width, 0.0), float2(0.0, width)));
}

static inline __attribute__((always_inline))
float searchFrom(thread const float3& place, thread const float& brittle, thread const float& pixel, constant Draw& _154, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float3 param = place;
    float param_1 = 0.310000002384185791015625;
    float param_2 = pixel;
    float struck = smoothstep(0.37000000476837158203125, 0.4699999988079071044921875, grainAt(param, param_1, param_2, _154, noiseMap, noiseMapSmplr).w);
    float longest = mix((0.01600000075995922088623046875 * brittle) + (1.5 * pixel), 0.054999999701976776123046875 * brittle, struck);
    return fast::min(longest / pixel, 48.0);
}

static inline __attribute__((always_inline))
float2 spoke(thread const int& i)
{
    float angle = (6.283185482025146484375 * float(i)) / 8.0;
    return float2(cos(angle), sin(angle));
}

static inline __attribute__((always_inline))
float3 pointNear(thread const int2& texel, thread const float2& _step, constant Draw& _154, texture2d<float> depthMap, sampler depthMapSmplr)
{
    int2 param = texel + int2(round(_step));
    float3 _299 = pointAt(param, _154, depthMap, depthMapSmplr);
    return _299;
}

static inline __attribute__((always_inline))
float pixelsToEdge(thread const int2& texel, thread const float3& center, thread const float3& normal, thread const float2& toward, thread const float& reach, constant Draw& _154, texture2d<float> depthMap, sampler depthMapSmplr)
{
    float slack = 0.00120000005699694156646728515625 + (0.000600000028498470783233642578125 * (-center.z));
    int2 param = texel;
    float2 param_1 = toward * reach;
    float3 _step = pointNear(param, param_1, _154, depthMap, depthMapSmplr) - center;
    if (dot(_step, normal) > (-fast::max(slack, 0.2199999988079071044921875 * fast::min(length(_step), 0.054999999701976776123046875))))
    {
        return -1.0;
    }
    float inside = 0.0;
    float outside = reach;
    int i = 0;
    for (;;)
    {
        bool _347 = i < 6;
        bool _355;
        if (_347)
        {
            _355 = (outside - inside) > 0.60000002384185791015625;
        }
        else
        {
            _355 = _347;
        }
        if (_355)
        {
            float middle = 0.5 * (inside + outside);
            int2 param_2 = texel;
            float2 param_3 = toward * middle;
            if (dot(pointNear(param_2, param_3, _154, depthMap, depthMapSmplr) - center, normal) > (-slack))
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
float2 towardEdge(thread const int2& texel, thread const float3& center, thread const float3& normal, thread const float& reach, constant Draw& _154, texture2d<float> depthMap, sampler depthMapSmplr)
{
    float nearest = reach;
    int best = -1;
    int _425;
    spvUnsafeArray<float, 8> hits;
    for (int i = 0; i < 8; i++)
    {
        if ((i == 4) && (best < 0))
        {
            return float2(0.0);
        }
        if (i < 4)
        {
            _425 = 2 * i;
        }
        else
        {
            _425 = ((2 * i) + 1) - 8;
        }
        int turn = _425;
        int param = turn;
        int2 param_1 = texel;
        float3 param_2 = center;
        float3 param_3 = normal;
        float2 param_4 = spoke(param);
        float param_5 = reach;
        hits[turn] = pixelsToEdge(param_1, param_2, param_3, param_4, param_5, _154, depthMap, depthMapSmplr);
        bool _459 = hits[turn] < 0.0;
        bool _468;
        if (!_459)
        {
            _468 = hits[turn] >= nearest;
        }
        else
        {
            _468 = _459;
        }
        if (_468)
        {
            continue;
        }
        nearest = hits[turn];
        best = turn;
    }
    int before = spvSMod((best + 8) - 1, 8);
    int after = spvSMod(best + 1, 8);
    bool _491 = hits[before] < 0.0;
    bool _509;
    if (!_491)
    {
        bool _498 = hits[after] >= 0.0;
        bool _508;
        if (_498)
        {
            _508 = hits[after] < hits[before];
        }
        else
        {
            _508 = _498;
        }
        _509 = _508;
    }
    else
    {
        _509 = _491;
    }
    int other = _509 ? after : before;
    int param_6 = best;
    float2 a = spoke(param_6) * nearest;
    if (hits[other] < 0.0)
    {
        return a;
    }
    int param_7 = other;
    float2 along = (spoke(param_7) * hits[other]) - a;
    float share = (-dot(a, along)) / fast::max(dot(along, along), 0.00999999977648258209228515625);
    float2 _553;
    if ((share < 0.0) || (share > 1.0))
    {
        _553 = a;
    }
    else
    {
        _553 = a + (along * share);
    }
    return _553;
}

static inline __attribute__((always_inline))
Edge nearestEdge(thread const int2& texel, thread const float3& center, thread const float3& normal, thread const float& reach, constant Draw& _154, texture2d<float> depthMap, sampler depthMapSmplr)
{
    Edge none = Edge{ texel, center, short(false) };
    int2 param = texel;
    float3 param_1 = center;
    float3 param_2 = normal;
    float param_3 = reach;
    float2 toward = towardEdge(param, param_1, param_2, param_3, _154, depthMap, depthMapSmplr);
    float far = length(toward);
    float slack = 0.0024999999441206455230712890625 + (0.00120000005699694156646728515625 * (-center.z));
    bool _592 = far == 0.0;
    bool _612;
    if (!_592)
    {
        int2 param_4 = texel;
        float2 param_5 = toward * ((-2.0) / far);
        _612 = abs(dot(pointNear(param_4, param_5, _154, depthMap, depthMapSmplr) - center, normal)) > slack;
    }
    else
    {
        _612 = _592;
    }
    if (_612)
    {
        return none;
    }
    int2 size = int2(depthMap.get_width(), depthMap.get_height());
    float2 param_6 = ((float2(texel) + float2(0.5)) + toward) / float2(size);
    float2 _632 = renderUV(param_6);
    float2 param_7 = _632;
    float param_8 = 1.0;
    float3 ray = pointBehind(param_7, param_8, _154);
    float incidence = dot(ray, normal);
    if (incidence >= (-0.039999999105930328369140625))
    {
        return none;
    }
    float3 place = ray * (dot(center, normal) / incidence);
    int2 across = texel + int2(round(toward * (1.0 + (1.25 / far))));
    bool _669 = any(across < int2(0));
    bool _677;
    if (!_669)
    {
        _677 = any(across >= size);
    }
    else
    {
        _677 = _669;
    }
    if (_677)
    {
        return none;
    }
    int2 param_9 = across;
    float3 _685 = pointAt(param_9, _154, depthMap, depthMapSmplr);
    float3 next = _685 - place;
    float gap = length(next);
    if (dot(next, normal) >= ((-0.4199999868869781494140625) * gap))
    {
        return none;
    }
    bool open = gap > 0.13750000298023223876953125;
    bool _713;
    if (open)
    {
        _713 = next.z >= 0.0;
    }
    else
    {
        _713 = open;
    }
    if (_713)
    {
        return none;
    }
    return Edge{ across, place, short(open) };
}

static inline __attribute__((always_inline))
float continuity(thread const float4& material, thread const Edge& edge, texture2d<float> albedoMap, sampler albedoMapSmplr)
{
    if (bool(edge.open))
    {
        return 1.0;
    }
    float4 other = albedoMap.read(uint2(edge.across), 0);
    if (abs(other.w - material.w) > 0.014999999664723873138427734375)
    {
        return 0.0;
    }
    return 1.0 - smoothstep(0.20000000298023223876953125, 0.449999988079071044921875, length(other.xyz - material.xyz));
}

static inline __attribute__((always_inline))
float damage(thread const float3& place, thread const float& brittle, thread const float& pixel, thread float& rubbed, constant Draw& _154, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float3 param = place;
    float param_1 = 0.310000002384185791015625;
    float param_2 = pixel;
    float4 broad = grainAt(param, param_1, param_2, _154, noiseMap, noiseMapSmplr);
    float3 param_3 = place;
    float param_4 = 1.2999999523162841796875;
    float param_5 = pixel;
    float4 fine = grainAt(param_3, param_4, param_5, _154, noiseMap, noiseMapSmplr);
    rubbed = smoothstep(0.2199999988079071044921875, 0.7200000286102294921875, (0.64999997615814208984375 * broad.x) + (0.3499999940395355224609375 * fine.w));
    float line = 0.00200000009499490261077880859375 + ((0.01200000010430812835693359375 * fine.w) * mix(0.449999988079071044921875, 1.0, rubbed));
    float struck = smoothstep(0.5, 0.60000002384185791015625, broad.w) * smoothstep(0.37999999523162841796875, 0.62000000476837158203125, fine.x);
    float chip = 0.054999999701976776123046875 - (0.01200000010430812835693359375 * smoothstep(0.25, 0.7200000286102294921875, fine.z));
    return brittle * mix(line, chip, struck);
}

static inline __attribute__((always_inline))
float luma(thread const float3& color)
{
    return dot(color, float3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));
}

static inline __attribute__((always_inline))
float3 broken(thread const float3& own, thread const float3& other, thread const float4& grain, thread const float& brittle, thread const float& inside)
{
    float3 facet = mix(own, other, float3(0.319999992847442626953125 + (0.36000001430511474609375 * grain.z)));
    float3 param = facet;
    float3 bare = mix(facet, float3(luma(param)), float3(0.2199999988079071044921875 * brittle));
    float pale = 1.0 + (brittle * (0.039999999105930328369140625 + (0.25 * grain.y)));
    float root = mix(0.680000007152557373046875, 1.0, smoothstep(0.0, 0.007000000216066837310791015625, inside));
    return (bare * pale) * root;
}

fragment rpc_main_out rpc_main(constant Draw& _154 [[buffer(0)]], texture2d<float> depthMap [[texture(0)]], texture2d<float> scene [[texture(1)]], texture2d<float> albedoMap [[texture(2)]], texture2d<float> noiseMap [[texture(3)]], sampler depthMapSmplr [[sampler(0)]], sampler sceneSmplr [[sampler(1)]], sampler albedoMapSmplr [[sampler(2)]], sampler noiseMapSmplr [[sampler(3)]], float4 gl_FragCoord [[position]])
{
    rpc_main_out out = {};
    int2 texel = int2(gl_FragCoord.xy);
    float4 material = albedoMap.read(uint2(texel), 0);
    float brittle = fast::min(1.0, 2.0 * (1.0 - material.w));
    if ((material.w < 0.449999988079071044921875) || (brittle < 0.0500000007450580596923828125))
    {
        discard_fragment();
    }
    int2 param = texel;
    float3 _989 = pointAt(param, _154, depthMap, depthMapSmplr);
    float3 center = _989;
    float depth = -center.z;
    float pixel = depth / _154.focal;
    float largest = (0.054999999701976776123046875 * brittle) / pixel;
    if ((depth > 26.0) || (largest < 1.0))
    {
        discard_fragment();
    }
    bool _1015 = any(texel == int2(0));
    bool _1027;
    if (!_1015)
    {
        _1027 = any(texel == (int2(depthMap.get_width(), depthMap.get_height()) - int2(1)));
    }
    else
    {
        _1027 = _1015;
    }
    if (_1027)
    {
        discard_fragment();
    }
    int2 param_1 = texel;
    float3 param_2 = center;
    float3 normal = normalAt(param_1, param_2, _154, depthMap, depthMapSmplr);
    float3 param_3 = center;
    float3 param_4 = inWorld(param_3, _154);
    float param_5 = brittle;
    float param_6 = pixel;
    int2 param_7 = texel;
    float3 param_8 = center;
    float3 param_9 = normal;
    float param_10 = searchFrom(param_4, param_5, param_6, _154, noiseMap, noiseMapSmplr);
    Edge edge = nearestEdge(param_7, param_8, param_9, param_10, _154, depthMap, depthMapSmplr);
    if (all(edge.across == texel))
    {
        discard_fragment();
    }
    float away = length(edge.place - center);
    if (away > ((0.054999999701976776123046875 * brittle) + pixel))
    {
        discard_fragment();
    }
    float4 param_11 = material;
    Edge param_12 = edge;
    float match = continuity(param_11, param_12, albedoMap, albedoMapSmplr);
    if (match == 0.0)
    {
        discard_fragment();
    }
    float facing = dot(normal, -fast::normalize(center));
    float footprint = pixel / fast::max(facing, 0.25);
    float3 param_13 = edge.place;
    float3 param_14 = inWorld(param_13, _154);
    float param_15 = brittle;
    float param_16 = footprint;
    float param_17;
    float _1112 = damage(param_14, param_15, param_16, param_17, _154, noiseMap, noiseMapSmplr);
    float rubbed = param_17;
    float deep = _1112;
    float3 param_18 = normal;
    float exposed = mix(0.300000011920928955078125, 1.0, smoothstep(-0.89999997615814208984375, -0.1500000059604644775390625, inWorld(param_18, _154).y));
    deep *= exposed;
    if (bool(edge.open))
    {
        deep *= smoothstep(0.100000001490116119384765625, 0.300000011920928955078125, facing);
    }
    float cut = smoothstep(-0.699999988079071044921875, 0.699999988079071044921875, (deep - away) / pixel);
    float worn = (exposed * rubbed) * (1.0 - smoothstep(0.0, (0.01200000010430812835693359375 * brittle) + pixel, away));
    bool _1158 = cut == 0.0;
    bool _1166;
    if (_1158)
    {
        _1166 = bool(edge.open) || (worn == 0.0);
    }
    else
    {
        _1166 = _1158;
    }
    if (_1166)
    {
        discard_fragment();
    }
    float3 own = scene.read(uint2(texel), 0).xyz;
    float3 other = scene.read(uint2(edge.across), 0).xyz;
    float3 result = mix(own, other, float3(cut));
    if (!bool(edge.open))
    {
        float3 lip = mix(own, other, float3(0.449999988079071044921875)) + (abs(own - other) * 0.180000007152557373046875);
        float3 rounded = mix(own, lip * (1.0 + (0.119999997317790985107421875 * brittle)), float3(worn));
        float3 param_19 = center;
        float3 param_20 = inWorld(param_19, _154);
        float param_21 = 2.400000095367431640625;
        float param_22 = footprint;
        float4 grain = grainAt(param_20, param_21, param_22, _154, noiseMap, noiseMapSmplr);
        float3 param_23 = own;
        float3 param_24 = other;
        float4 param_25 = grain;
        float param_26 = brittle;
        float param_27 = deep - away;
        result = mix(rounded, broken(param_23, param_24, param_25, param_26, param_27), float3(cut * smoothstep(0.0040000001899898052215576171875, 0.01600000075995922088623046875, deep)));
    }
    float share = (1.0 - smoothstep(15.6000003814697265625, 26.0, depth)) * smoothstep(1.0, 2.0, largest);
    out.finalColor = float4(mix(own, result, float3(share * match)), 1.0);
    return out;
}
