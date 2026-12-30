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

// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()
template<typename Tx, typename Ty>
inline Tx mod(Tx x, Ty y)
{
    return x - y * floor(x / y);
}

// Implementation of signed integer mod accurate to SPIR-V specification
template<typename Tx, typename Ty>
inline Tx spvSMod(Tx x, Ty y)
{
    Tx remainder = x - y * (x / y);
    return select(Tx(remainder + y), remainder, remainder == 0 || (x >= 0) == (y >= 0));
}

struct Eave
{
    float3 edge;
    int2 way;
    float fall;
    float flow;
    float below;
};

struct Frame
{
    float4x4 viewProjection;
    float4x4 shadowMatrix[3];
    float4 cascade[3];
    packed_float3 origin;
    float time;
    packed_float3 eye;
    float fogDistance;
    packed_float3 sun;
    float cloudShade;
    float4 skySun;
    float4 weatherHere;
    float2 reflectionPlane;
    int contactCount;
    int pass;
    float4 skylight;
    float linearTarget;
    float emission;
    float polish;
    float haloFade;
    float4x4 previousView;
    float2 jitter;
    float previousTime;
    float tracking;
    float skinDepth;
    float mirrors;
    float penumbra;
    float windowGlow;
    float4 glass[2];
    float4 billowView[2];
    float4 storm;
    float relief;
    float baseThunder;
    int frontCount;
    float ripples;
    float4 baseWeather;
    float4 duskGlow;
    float4 afterglow;
    float4 front[24];
    float4 contact[64];
    float4 seaWeather;
    int seaFronts;
    float rainbow;
    float milky;
    float snow;
    float4 moon;
    float raindrops;
    float windowDay;
    float2 heat;
    float clothFolds;
    float4 trodden[2];
    float4 wakes;
};

struct Draw
{
    float4 block;
};

constant spvUnsafeArray<int2, 4> _774 = spvUnsafeArray<int2, 4>({ int2(1, 0), int2(-1, 0), int2(0, 1), int2(0, -1) });

struct rpc_main_out
{
    float3 offset [[user(locn0)]];
    float3 normal [[user(locn1)]];
    float4 tint [[user(locn2)]];
    float2 uv [[user(locn3)]];
    float2 secondary [[user(locn4)]];
    float lodStep [[user(locn5)]];
    float3 rest [[user(locn6)]];
    float3 weathered [[user(locn7)]];
    float3 former [[user(locn8)]];
    float4 gl_Position [[position]];
    float gl_ClipDistance [[clip_distance]] [1];
    float gl_ClipDistance_0 [[user(clip0)]];
};

static inline __attribute__((always_inline))
float3 dice(thread const int2& cell, thread const int& number)
{
    uint3 v = (uint3(int3(cell, number)) * uint3(1664525u)) + uint3(1013904223u);
    v.x += (v.y * v.z);
    v.y += (v.z * v.x);
    v.z += (v.x * v.y);
    v ^= (v >> uint3(16u));
    v.x += (v.y * v.z);
    v.y += (v.z * v.x);
    v.z += (v.x * v.y);
    return float3(v & uint3(65535u)) / float3(65536.0);
}

static inline __attribute__((always_inline))
bool seen(thread const float2& place, constant Frame& _141)
{
    float4 low = _141.viewProjection * float4(place.x - _141.origin[0u], (_141.eye[1u] - _141.origin[1u]) - 10.0, place.y - _141.origin[2u], 1.0);
    float4 high = low + (_141.viewProjection[1] * 40.0);
    float depth = fast::max(low.w, high.w);
    bool _653 = depth > 0.0;
    bool _666;
    if (_653)
    {
        _666 = fast::min(abs(low.x), abs(high.x)) < (depth + 2.0);
    }
    else
    {
        _666 = _653;
    }
    return _666;
}

static inline __attribute__((always_inline))
float2 above(thread const int2& at, texture2d<float> coverMap, sampler coverMapSmplr)
{
    return coverMap.read(uint2(at), 0).xy;
}

static inline __attribute__((always_inline))
bool leafy(thread const float& kind)
{
    return kind < 0.709999978542327880859375;
}

static inline __attribute__((always_inline))
bool grassy(thread const float& kind)
{
    return abs(kind - 0.99800002574920654296875) < 0.0010999999940395355224609375;
}

static inline __attribute__((always_inline))
bool watery(thread const float& kind)
{
    return abs(kind - 0.99500000476837158203125) < 0.0010999999940395355224609375;
}

static inline __attribute__((always_inline))
bool broad(thread const int2& at, thread const int2& side, thread const float& top, texture2d<float> coverMap, sampler coverMapSmplr)
{
    int2 param = at - side;
    bool left = above(param, coverMap, coverMapSmplr).x > (top - 0.60000002384185791015625);
    int2 param_1 = at + side;
    bool right = above(param_1, coverMap, coverMapSmplr).x > (top - 0.60000002384185791015625);
    bool _692 = left && right;
    bool _711;
    if (!_692)
    {
        bool _710;
        if (left)
        {
            int2 param_2 = at - (int2(2) * side);
            _710 = above(param_2, coverMap, coverMapSmplr).x > (top - 0.60000002384185791015625);
        }
        else
        {
            _710 = left;
        }
        _711 = _710;
    }
    else
    {
        _711 = _692;
    }
    bool _730;
    if (!_711)
    {
        bool _729;
        if (right)
        {
            int2 param_3 = at + (int2(2) * side);
            _729 = above(param_3, coverMap, coverMapSmplr).x > (top - 0.60000002384185791015625);
        }
        else
        {
            _729 = right;
        }
        _730 = _729;
    }
    else
    {
        _730 = _711;
    }
    return _730;
}

static inline __attribute__((always_inline))
bool find(thread const int2& at, thread const float& texel, thread Eave& eave, constant Frame& _141, texture2d<float> coverMap, sampler coverMapSmplr, constant Draw& _917)
{
    int2 param = at;
    float2 roof = above(param, coverMap, coverMapSmplr);
    float2 ground = float2(1000.0, 0.0);
    float param_1 = roof.y;
    bool _743 = leafy(param_1);
    bool _751;
    if (!_743)
    {
        float param_2 = roof.y;
        _751 = grassy(param_2);
    }
    else
    {
        _751 = _743;
    }
    if (_751)
    {
        return false;
    }
    for (int i = 0; i < 4; i++)
    {
        int2 param_3 = at + _774[i];
        float2 next = above(param_3, coverMap, coverMapSmplr);
        if (next.x < ground.x)
        {
            ground = next;
            eave.way = _774[i];
        }
    }
    eave.fall = roof.x - ground.x;
    eave.below = ground.y;
    bool _810 = eave.fall < 1.10000002384185791015625;
    bool _818;
    if (!_810)
    {
        _818 = eave.fall > 100.0;
    }
    else
    {
        _818 = _810;
    }
    bool _826;
    if (!_818)
    {
        float param_4 = ground.y;
        _826 = watery(param_4);
    }
    else
    {
        _826 = _818;
    }
    if (_826)
    {
        return false;
    }
    int2 param_5 = at - eave.way;
    float near = above(param_5, coverMap, coverMapSmplr).x - roof.x;
    int2 param_6 = at - (int2(2) * eave.way);
    float far = above(param_6, coverMap, coverMapSmplr).x - roof.x;
    bool _858 = fast::min(near, far) < (-0.5);
    bool _873;
    if (!_858)
    {
        int2 param_7 = at;
        int2 param_8 = eave.way.yx;
        float param_9 = roof.x;
        _873 = !broad(param_7, param_8, param_9, coverMap, coverMapSmplr);
    }
    else
    {
        _873 = _858;
    }
    if (_873)
    {
        return false;
    }
    float slope = (0.5 * far) / texel;
    float low = 1.0 - smoothstep(4.0, 6.5, eave.fall);
    eave.flow = fast::max(smoothstep(0.02999999932944774627685546875, 0.20000000298023223876953125, slope), (0.699999988079071044921875 * low) * smoothstep(-0.300000011920928955078125, -0.0500000007450580596923828125, slope));
    float2 edge = ((float2(at) + float2(0.5)) + (float2(eave.way) * 0.5)) * texel;
    eave.edge = (_917.block.xyz + float3(edge.x, roof.x, edge.y)) - float3(_141.origin);
    return eave.flow > 0.0;
}

static inline __attribute__((always_inline))
float4 withinFront(thread const float& _distance)
{
    float4 t = fast::clamp((float4(1.60000002384185791015625, 1.0, 1.2000000476837158203125, 0.800000011920928955078125) - float4(_distance)) / float4(0.699999988079071044921875, 0.4000000059604644775390625, 0.800000011920928955078125, 0.4000000059604644775390625), float4(0.0), float4(1.0));
    return (t * t) * (float4(3.0) - (t * 2.0));
}

static inline __attribute__((always_inline))
float ease(thread float& t)
{
    t = fast::clamp(t, 0.0, 1.0);
    return (t * t) * (3.0 - (2.0 * t));
}

static inline __attribute__((always_inline))
float frontMoisture(thread const float4& spot, thread const float4& way, thread const float2& from, thread const float& _distance)
{
    float speed = length(way.xy);
    float ahead = dot(from, way.xy) / speed;
    float aside2 = fast::max((_distance * _distance) - (ahead * ahead), 0.0);
    float chord2 = fast::max(((0.36000001430511474609375 * spot.z) * spot.z) - aside2, 0.0);
    float lag = fast::max((-ahead) - sqrt(chord2), 0.0) / speed;
    float _235;
    if (lag > 0.0)
    {
        _235 = sqrt(aside2 + chord2);
    }
    else
    {
        _235 = _distance;
    }
    float nearest = _235;
    float param = (spot.w - lag) / 90.0;
    float _254 = ease(param);
    float param_1 = nearest / spot.z;
    return ((way.w * _254) * fast::max(1.0 - ((lag + way.z) / 240.0), 0.0)) * withinFront(param_1).y;
}

static inline __attribute__((always_inline))
void crossCells(thread const int& count, thread const float2& place, thread float4& air, thread float& storms, constant Frame& _141)
{
    for (int i = 0; i < count; i++)
    {
        float4 spot = _141.front[3 * i];
        float4 way = _141.front[(3 * i) + 1];
        float2 from = place - spot.xy;
        float _distance = length(from);
        if (_distance > ((1.60000002384185791015625 * spot.z) + (240.0 * length(way.xy))))
        {
            continue;
        }
        float param = _distance / spot.z;
        float4 share = _141.front[(3 * i) + 2] * withinFront(param);
        float4 param_1 = spot;
        float4 param_2 = way;
        float2 param_3 = from;
        float param_4 = _distance;
        air = fast::max(air, float4(share.xyz, frontMoisture(param_1, param_2, param_3, param_4)));
        storms = fast::max(storms, share.w);
    }
}

static inline __attribute__((always_inline))
void visitWeather(thread const float2& place, thread float4& weather, constant Frame& _141, thread float& thunder)
{
    if (_141.frontCount == 0)
    {
        return;
    }
    weather = _141.baseWeather;
    thunder = _141.baseThunder;
    int param = _141.frontCount;
    float2 param_1 = place;
    float4 param_2 = weather;
    float param_3 = thunder;
    crossCells(param, param_1, param_2, param_3, _141);
    weather = param_2;
    thunder = param_3;
}

static inline __attribute__((always_inline))
float cold(constant Frame& _141)
{
    return fast::clamp(12.0 * _141.snow, 0.0, 1.0);
}

static inline __attribute__((always_inline))
float dripping(thread float4& weather, constant Frame& _141)
{
    return (1.0 - cold(_141)) * fast::max(smoothstep(0.0, 0.60000002384185791015625, weather.y), 0.14000000059604644775390625 * weather.w);
}

static inline __attribute__((always_inline))
float streak(thread const float2& corner, thread const float3& speed, thread const float& size, thread float3& point, constant Frame& _141)
{
    float3 view = (float3(_141.eye) - float3(_141.origin)) - point;
    float quick = fast::max(length(speed), 0.00999999977648258209228515625);
    float away = length(view);
    float3 along = speed / float3(quick);
    float3 aside = cross(along, view / float3(fast::max(away, 0.0500000007450580596923828125)));
    aside /= float3(fast::max(length(aside), 0.0500000007450580596923828125));
    float width = fast::max(size, 0.000600000028498470783233642578125 * away);
    point += ((((aside * corner.x) * 1.73205077648162841796875) * width) + ((along * ((3.0 * corner.y) - 1.0)) * fast::max(0.0130000002682209014892578125 * quick, 1.2999999523162841796875 * width)));
    return size / width;
}

static inline __attribute__((always_inline))
float drip(thread const Eave& eave, thread const int2& cell, thread const int& number, thread const float2& corner, thread const float& texel, thread float3& point, thread float4& weather, constant Frame& _141)
{
    int2 param = cell;
    int param_1 = number;
    float3 habit = dice(param, param_1);
    float flight = sqrt((2.0 * eave.fall) / 9.81000041961669921875);
    float cycle = (flight + 0.23999999463558197021484375) * (1.0 + (0.800000011920928955078125 * habit.x));
    float turn = (_141.time / cycle) + habit.y;
    float age = fract(turn) * cycle;
    int2 param_2 = cell;
    int param_3 = number + (6 * (1 + int(mod(floor(turn), 4096.0))));
    float3 luck = dice(param_2, param_3);
    bool _999 = luck.x >= ((eave.flow * dripping(weather, _141)) * (0.4000000059604644775390625 + (1.2000000476837158203125 * habit.z)));
    bool _1007;
    if (!_999)
    {
        _1007 = age >= (flight + 0.23999999463558197021484375);
    }
    else
    {
        _1007 = _999;
    }
    if (_1007)
    {
        return 0.0;
    }
    float2 outward = float2(eave.way);
    float2 side = outward.yx;
    float3 _1034 = point;
    float2 _1036 = _1034.xz + (((side * (luck.y - 0.5)) * texel) + (outward * (0.0599999986588954925537109375 + (0.070000000298023223876953125 * luck.z))));
    point.x = _1036.x;
    point.z = _1036.y;
    float size = 0.006000000052154064178466796875 + (0.0040000001899898052215576171875 * habit.z);
    float seconds = fast::min(age, flight);
    float3 speed = float3(0.0, (-9.81000041961669921875) * seconds, 0.0);
    point.y -= ((4.905000209808349609375 * seconds) * seconds);
    if (age > flight)
    {
        seconds = age - flight;
        float turned = 6.283199787139892578125 * luck.y;
        speed = float3(0.60000002384185791015625 * cos(turned), 1.17719995975494384765625, 0.60000002384185791015625 * sin(turned));
        point += (speed * seconds);
        point.y -= ((4.905000209808349609375 * seconds) * seconds);
        speed.y -= (9.81000041961669921875 * seconds);
        size *= 0.60000002384185791015625;
    }
    float2 param_4 = corner;
    float3 param_5 = speed;
    float param_6 = size;
    float3 param_7 = point;
    float _1117 = streak(param_4, param_5, param_6, param_7, _141);
    point = param_7;
    return (0.89999997615814208984375 * _1117) * smoothstep(0.0, 0.0500000007450580596923828125, age);
}

static inline __attribute__((always_inline))
float3 flatDisc(thread const float2& corner, thread const float& radius, thread float2& inside)
{
    inside = float2(1.73205077648162841796875 * corner.x, 1.0 - (3.0 * corner.y));
    return float3(inside.x, 0.0, inside.y) * radius;
}

static inline __attribute__((always_inline))
float ring(thread const Eave& eave, thread const int2& cell, thread const float2& corner, thread const float& texel, thread float3& point, thread float4& weather, constant Frame& _141, thread float2& uv)
{
    int2 param = cell;
    int param_1 = 6;
    float3 habit = dice(param, param_1);
    float life = 0.449999988079071044921875 + (0.300000011920928955078125 * habit.x);
    float turn = (_141.time / life) + habit.y;
    float age = fract(turn);
    int2 param_2 = cell;
    int param_3 = 6 + (6 * (4097 + int(mod(floor(turn), 4096.0))));
    float3 luck = dice(param_2, param_3);
    if (luck.x >= ((0.89999997615814208984375 * eave.flow) * dripping(weather, _141)))
    {
        return 0.0;
    }
    float2 outward = float2(eave.way);
    float3 _1193 = point;
    float2 _1195 = _1193.xz + (((outward.yx * (luck.y - 0.5)) * texel) + (outward * (0.0199999995529651641845703125 + (0.119999997317790985107421875 * luck.z))));
    point.x = _1195.x;
    point.z = _1195.y;
    float2 param_4 = corner;
    float param_5 = 0.0199999995529651641845703125 + (0.10999999940395355224609375 * age);
    float2 param_6;
    float3 _1210 = flatDisc(param_4, param_5, param_6);
    uv = param_6;
    point += _1210;
    return (0.89999997615814208984375 * (1.0 - age)) * (1.0 - age);
}

static inline __attribute__((always_inline))
float damp(thread const Eave& eave, thread const int2& cell, thread const float2& corner, thread float3& point, thread float4& weather, constant Frame& _141, thread float2& uv)
{
    if (((cell.x + cell.y) & 1) == 1)
    {
        return 0.0;
    }
    float extra = smoothstep(0.0, 0.25, weather.w) - weather.w;
    float2 param = corner;
    float param_1 = 0.449999988079071044921875;
    float2 param_2;
    float3 _1244 = flatDisc(param, param_1, param_2);
    uv = param_2;
    point += _1244;
    return ((0.85000002384185791015625 * eave.flow) * (1.0 - cold(_141))) * extra;
}

vertex rpc_main_out rpc_main(constant Frame& _141 [[buffer(0)]], constant Draw& _917 [[buffer(1)]], texture2d<float> coverMap [[texture(0)]], sampler coverMapSmplr [[sampler(0)]], uint gl_VertexIndex [[vertex_id]], uint gl_InstanceIndex [[instance_id]])
{
    rpc_main_out out = {};
    float4 weather = _141.weatherHere;
    float thunder = _141.storm.w;
    int triangle = int(gl_VertexIndex) / 3;
    int across = int(_917.block.w);
    int _1272;
    if (spvSMod(int(gl_VertexIndex), 3) == 2)
    {
        _1272 = 0;
    }
    else
    {
        _1272 = (2 * spvSMod(int(gl_VertexIndex), 3)) - 1;
    }
    float2 corner = float2(float(_1272), float(spvSMod(int(gl_VertexIndex), 3) == 2));
    out.weathered = float3(0.0);
    out.rest = float3(0.0);
    out.former = float3(0.0);
    out.normal = float3(0.0);
    out.offset = float3(0.0);
    out.tint = float4(0.0);
    out.uv = corner;
    out.lodStep = 0.0;
    out.gl_Position = float4(2.0, 2.0, 2.0, 1.0);
    out.gl_ClipDistance[0] = 1.0;
    int2 size = int2(coverMap.get_width(), coverMap.get_height());
    float texel = 144.0 / float(size.x);
    float side = float(across) * texel;
    float reach = 0.62000000476837158203125 * side;
    float2 ahead = float2(_141.viewProjection[0].w, _141.viewProjection[2].w);
    int2 at = (int2(floor(((float2(_141.eye[0], _141.eye[2]) + (ahead * (0.300000011920928955078125 * side))) - _917.block.xz) / float2(texel))) - int2(across / 2)) + int2(spvSMod(int(gl_InstanceIndex), across), int(gl_InstanceIndex) / across);
    int2 cell = at + int2(round(_917.block.xz / float2(texel)));
    int2 param = cell;
    int param_1 = triangle;
    out.secondary = float2(dice(param, param_1).x, (triangle == 7) ? (-60.0) : (-1.0));
    bool _1392 = any(at < int2(2));
    bool _1402;
    if (!_1392)
    {
        _1402 = any(at >= (size - int2(2)));
    }
    else
    {
        _1402 = _1392;
    }
    if (_1402)
    {
        out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
        return out;
    }
    float2 place = _917.block.xz + ((float2(at) + float2(0.5)) * texel);
    float away = length(place - float2(_141.eye[0], _141.eye[2]));
    bool _1426 = away > reach;
    bool _1434;
    if (!_1426)
    {
        float2 param_2 = place;
        _1434 = !seen(param_2, _141);
    }
    else
    {
        _1434 = _1426;
    }
    Eave eave;
    bool _1447;
    if (!_1434)
    {
        int2 param_3 = at;
        float param_4 = texel;
        Eave param_5;
        bool _1444 = find(param_3, param_4, param_5, _141, coverMap, coverMapSmplr, _917);
        eave = param_5;
        _1447 = !_1444;
    }
    else
    {
        _1447 = _1434;
    }
    if (_1447)
    {
        out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
        return out;
    }
    float2 param_6 = eave.edge.xz + float2(_141.origin[0], _141.origin[2]);
    visitWeather(param_6, weather, _141, thunder);
    if ((weather.y + weather.w) <= 0.0)
    {
        out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
        return out;
    }
    float3 point = eave.edge;
    float cover = 1.0 - smoothstep(0.75, 1.0, away / reach);
    if (triangle < 6)
    {
        Eave param_7 = eave;
        int2 param_8 = cell;
        int param_9 = triangle;
        float2 param_10 = corner;
        float param_11 = texel;
        float3 param_12 = point;
        float _1495 = drip(param_7, param_8, param_9, param_10, param_11, param_12, weather, _141);
        point = param_12;
        cover *= _1495;
    }
    else
    {
        float param_13 = eave.below;
        bool _1503 = grassy(param_13);
        bool _1511;
        if (!_1503)
        {
            float param_14 = eave.below;
            _1511 = leafy(param_14);
        }
        else
        {
            _1511 = _1503;
        }
        if (_1511)
        {
            out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
            return out;
        }
        point.y += (0.01200000010430812835693359375 - eave.fall);
        float _1525;
        if (triangle == 6)
        {
            Eave param_15 = eave;
            int2 param_16 = cell;
            float2 param_17 = corner;
            float param_18 = texel;
            float3 param_19 = point;
            float _1538 = ring(param_15, param_16, param_17, param_18, param_19, weather, _141, out.uv);
            point = param_19;
            _1525 = _1538;
        }
        else
        {
            Eave param_20 = eave;
            int2 param_21 = cell;
            float2 param_22 = corner;
            float3 param_23 = point;
            float _1549 = damp(param_20, param_21, param_22, param_23, weather, _141, out.uv);
            point = param_23;
            _1525 = _1549;
        }
        cover *= _1525;
    }
    if (cover <= 0.0040000001899898052215576171875)
    {
        out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
        return out;
    }
    out.former = point;
    out.offset = point;
    out.normal = float3(0.0, 1.0, 0.0);
    out.tint = float4(0.0, 0.0, (triangle < 6) ? 0.0 : 1.0, cover);
    out.gl_Position = _141.viewProjection * float4(point, 1.0);
    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
    return out;
}
