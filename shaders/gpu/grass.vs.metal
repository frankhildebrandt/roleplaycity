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
    float neon;
    float4 trodden[2];
    float4 wakes;
};

struct Draw
{
    float4 block;
    float4 spread;
    float4 tiles[25];
    float4 patches[200];
};

constant spvUnsafeArray<float3, 5> _1033 = spvUnsafeArray<float3, 5>({ float3(0.0, 1.0, -0.37999999523162841796875), float3(-0.5, 0.0, 0.0), float3(0.0, 0.300000011920928955078125, 0.0), float3(0.5, 0.0, 0.0), float3(0.0, 0.85000002384185791015625, 0.37999999523162841796875) });
constant spvUnsafeArray<float3, 5> _1044 = spvUnsafeArray<float3, 5>({ float3(-0.5, 0.0, 0.0), float3(0.5, 0.0, 0.0), float3(-0.5, 0.5, 0.0), float3(0.5, 0.5, 0.0), float3(0.0, 1.0, 0.0) });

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
float2 scattered(thread const int& number, thread const float2& chance)
{
    float2 even = float2(0.75487768650054931640625, 0.56984031200408935546875) * float(number);
    return fract(even + (((chance - float2(0.5)) * 0.4000000059604644775390625) / float2(sqrt(float(number) + 1.0))));
}

static inline __attribute__((always_inline))
float ownReach(thread const int& number, constant Draw& _534)
{
    float before = float(number) / 16.0;
    return _534.spread.y * powr(1.0 + (before / _534.spread.z), (-1.0) / _534.spread.w);
}

static inline __attribute__((always_inline))
float4 ground(thread const int2& at, constant Draw& _534, texture2d<float> lawnMap, sampler lawnMapSmplr)
{
    int2 tile = int2(floor(float2(at) / float2(24.0)));
    int2 slot = tile - (int2(5) * int2(floor(float2(tile) / float2(5.0))));
    float4 filled = _534.tiles[(slot.y * 5) + slot.x];
    bool _605 = filled.w == 0.0;
    bool _620;
    if (!_605)
    {
        _620 = any(filled.xy != (float2(tile * int2(24)) * 2.0));
    }
    else
    {
        _620 = _605;
    }
    if (_620)
    {
        return float4(0.0);
    }
    int2 side = int2(120);
    return lawnMap.read(uint2((at - (side * int2(floor(float2(at) / float2(side)))))), 0);
}

static inline __attribute__((always_inline))
bool open(thread const float2& root, thread const float& free, constant Draw& _534, texture2d<float> coverMap, sampler coverMapSmplr)
{
    int2 size = int2(coverMap.get_width(), coverMap.get_height());
    int2 at = int2(floor(((root - _534.block.xz) / float2(144.0)) * float2(size)));
    bool _683 = any(at < int2(0));
    bool _691;
    if (!_683)
    {
        _691 = any(at >= size);
    }
    else
    {
        _691 = _683;
    }
    if (_691)
    {
        return free > 0.0;
    }
    float top = coverMap.read(uint2(at), 0).y;
    bool _708 = abs(top - 0.99800002574920654296875) < 0.0010999999940395355224609375;
    bool _718;
    if (!_708)
    {
        _718 = (top < 0.709999978542327880859375) && (free > 0.0);
    }
    else
    {
        _718 = _708;
    }
    return _718;
}

static inline __attribute__((always_inline))
bool blooms(thread const float2& root, thread const float3& look, thread const float& _length)
{
    float spot = 0.5 + ((0.5 * sin((root.x / 3.099999904632568359375) + (1.7000000476837158203125 * sin(root.y / 4.30000019073486328125)))) * cos((root.y / 2.7000000476837158203125) - (root.x / 7.900000095367431640625)));
    return fract(look.z * 57.0) < ((0.1599999964237213134765625 * smoothstep(0.2800000011920928955078125, 0.4199999868869781494140625, _length)) * smoothstep(0.3499999940395355224609375, 0.85000002384185791015625, spot));
}

static inline __attribute__((always_inline))
float breeze(constant Frame& _116)
{
    return ((0.319999992847442626953125 + (0.25 * _116.weatherHere.x)) + (0.430000007152557373046875 * _116.weatherHere.y)) + (0.550000011920928955078125 * _116.storm.w);
}

static inline __attribute__((always_inline))
float gustPhase(thread const float2& place, thread const float& seconds)
{
    return dot(place, float2(0.0439999997615814208984375, -0.0130000002682209014892578125)) + (1.4900000095367431640625 * seconds);
}

static inline __attribute__((always_inline))
float gust(thread const float& phase, thread const float& seconds)
{
    return (0.64999997615814208984375 + (0.2199999988079071044921875 * sin(phase))) + (0.12999999523162841796875 * sin((1.730000019073486328125 * phase) - (0.800000011920928955078125 * seconds)));
}

static inline __attribute__((always_inline))
float4 stampAt(thread const float4& view, thread const float2& place, texture2d_array<float> stampMap, sampler stampMapSmplr)
{
    if (view.w == 0.0)
    {
        return float4(0.0);
    }
    float2 at = (place - view.xy) / float2(view.z);
    float2 border = abs(at - float2(0.5));
    float3 _299 = float3(at, view.w - 1.0);
    return stampMap.sample(stampMapSmplr, _299.xy, uint(rint(_299.z)), level(0.0)) * (1.0 - smoothstep(0.439999997615814208984375, 0.4900000095367431640625, fast::max(border.x, border.y)));
}

static inline __attribute__((always_inline))
float4 treadAt(thread const float4& view, thread const float2& place, texture2d_array<float> stampMap, sampler stampMapSmplr)
{
    float4 param = view;
    float2 param_1 = place;
    float4 here = stampAt(param, param_1, stampMap, stampMapSmplr);
    float4 _319 = here;
    float4 _323 = here;
    float2 _326 = _323.xy / float2(fast::max(length(_319.xy), 1.0));
    here.x = _326.x;
    here.y = _326.y;
    return float4(here.xy, fast::min(here.z, 1.0), here.w);
}

static inline __attribute__((always_inline))
float3 yielding(thread const float3& grown, thread const float& along, thread const float& tall, thread const float4& tread, thread const float2& facing, thread const float2& rise)
{
    float2 aside = tread.xy + (facing * 0.1500000059604644775390625);
    float2 level0 = aside * (((0.949999988079071044921875 * along) * tall) / fast::max(length(aside), 0.00999999977648258209228515625));
    float3 lying = float3(level0.x, dot(rise, level0) + ((0.02999999932944774627685546875 * along) * tall), level0.y);
    float3 leaning = grown + (float3(tread.x, (-0.25) * length(tread.xy), tread.y) * (((0.800000011920928955078125 * along) * along) * tall));
    return mix(leaning, lying, float3(tread.w));
}

static inline __attribute__((always_inline))
float3 unpacked(thread const float& _packed)
{
    return floor(mod(float3(_packed) / float3(65536.0, 256.0, 1.0), float3(256.0))) / float3(255.0);
}

static inline __attribute__((always_inline))
float2 headCorner(thread const int& corner)
{
    if (corner == 4)
    {
        return float2(0.0, 1.0);
    }
    return float2(((corner < 2) ? 0.589999973773956298828125 : 0.949999988079071044921875) * float((2 * spvSMod(corner, 2)) - 1), (corner < 2) ? (-0.810000002384185791015625) : 0.310000002384185791015625);
}

static inline __attribute__((always_inline))
float3 blossom(thread const float2& at, thread const float3& toward, thread const float& away, thread const float& size)
{
    float3 dir = fast::normalize(toward + float3(0.0, 9.9999997473787516355514526367188e-05, 0.0));
    float3 right = fast::normalize(float3(dir.z, 0.0, -dir.x) + float3(9.9999997473787516355514526367188e-05, 0.0, 0.0));
    return ((right * at.x) + (cross(dir, right) * at.y)) * ((0.01400000043213367462158203125 + (0.01200000010430812835693359375 * size)) + (0.000899999984540045261383056640625 * away));
}

static inline __attribute__((always_inline))
float3 petals(thread const float2& root, thread const float3& look)
{
    float kind = fract((0.5 + (0.5 * sin((root.x / 11.0) + (2.0 * sin(root.y / 9.0))))) + (0.449999988079071044921875 * step(0.75, look.x)));
    float3 _483;
    if (kind < 0.3499999940395355224609375)
    {
        _483 = float3(0.930000007152557373046875, 0.910000026226043701171875, 0.839999973773956298828125);
    }
    else
    {
        float3 _494;
        if (kind < 0.62000000476837158203125)
        {
            _494 = float3(0.920000016689300537109375, 0.7400000095367431640625, 0.180000007152557373046875);
        }
        else
        {
            _494 = select(float3(0.800000011920928955078125, 0.2700000107288360595703125, 0.20000000298023223876953125), float3(0.550000011920928955078125, 0.4699999988079071044921875, 0.800000011920928955078125), bool3(kind < 0.85000002384185791015625));
        }
        _483 = _494;
    }
    float3 color = _483;
    return color * (0.87999999523162841796875 + (0.20000000298023223876953125 * look.y));
}

vertex rpc_main_out rpc_main(constant Frame& _116 [[buffer(0)]], constant Draw& _534 [[buffer(1)]], texture2d<float> lawnMap [[texture(0)]], texture2d<float> coverMap [[texture(1)]], texture2d_array<float> stampMap [[texture(2)]], sampler lawnMapSmplr [[sampler(0)]], sampler coverMapSmplr [[sampler(1)]], sampler stampMapSmplr [[sampler(2)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])
{
    rpc_main_out out = {};
    float4 weather = _116.weatherHere;
    float thunder = _116.storm.w;
    out.weathered = float3(0.0);
    out.rest = float3(0.0);
    out.former = float3(0.0);
    out.normal = float3(0.0);
    out.offset = float3(0.0);
    out.tint = float4(0.0);
    out.secondary = float2(0.0);
    out.uv = float2(0.0);
    out.lodStep = 0.0;
    out.gl_Position = float4(2.0, 2.0, 2.0, 1.0);
    out.gl_ClipDistance[0] = 1.0;
    int blades = int(_534.block.w);
    int number = spvSMod(int(gl_InstanceIndex), blades);
    int2 cell = int2(_534.patches[int(gl_InstanceIndex) / blades].xy);
    int2 param = cell;
    int param_1 = 2 * number;
    float3 chance = dice(param, param_1);
    int2 param_2 = cell;
    int param_3 = (2 * number) + 1;
    float3 look = dice(param_2, param_3);
    int param_4 = number;
    float2 param_5 = chance.xy;
    float2 root = (float2(cell) + scattered(param_4, param_5)) * 4.0;
    int param_6 = number;
    float reach = ownReach(param_6, _534);
    float away = length(root - float2(_116.eye[0], _116.eye[2]));
    float grown = 1.0 - smoothstep(0.699999988079071044921875, 1.0, away / reach);
    if (grown <= 0.0)
    {
        out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
        return out;
    }
    float2 q = (root + float2(24.0)) / float2(2.0);
    float2 f = fract(q);
    int2 at = int2(floor(q));
    int turn = ((f.x + f.y) > 1.0) ? (-1) : 1;
    if (turn < 0)
    {
        at += int2(1);
        f = float2(1.0) - f;
    }
    int2 param_7 = at;
    float4 a = ground(param_7, _534, lawnMap, lawnMapSmplr);
    int2 param_8 = at + int2(turn, 0);
    float4 b = ground(param_8, _534, lawnMap, lawnMapSmplr);
    int2 param_9 = at + int2(0, turn);
    float4 c = ground(param_9, _534, lawnMap, lawnMapSmplr);
    float3 share = float3((1.0 - f.x) - f.y, f);
    float cover = (2.0 * dot(share, abs(float3(a.y, b.y, c.y)))) - 1.0;
    float free = (2.0 * dot(share, step(float3(9.9999997473787516355514526367188e-05), float3(a.y, b.y, c.y)))) - 1.0;
    if (free <= 0.0)
    {
        grown *= (1.0 - smoothstep(40.0, 54.0, away));
    }
    float3 middle = float3(root.x, dot(share, float3(a.x, b.x, c.x)), root.y) - float3(_116.origin);
    bool _998 = (chance.z >= cover) || (grown <= 0.0);
    bool _1008;
    if (!_998)
    {
        float2 param_10 = root;
        float param_11 = free;
        _1008 = !open(param_10, param_11, _534, coverMap, coverMapSmplr);
    }
    else
    {
        _1008 = _998;
    }
    if (_1008)
    {
        out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
        return out;
    }
    bool tuft = reach > 20.0;
    float3 _1019;
    if (tuft)
    {
        _1019 = _1033[int(gl_VertexIndex)];
    }
    else
    {
        _1019 = _1044[int(gl_VertexIndex)];
    }
    float3 corner = _1019;
    float2 param_12 = root;
    float3 param_13 = look;
    float param_14 = dot(share, float3(a.w, b.w, c.w));
    bool blooming = blooms(param_12, param_13, param_14);
    if (blooming)
    {
        corner = float3(0.0, 1.0, 0.0);
        tuft = false;
    }
    float along = corner.y;
    float angle = 6.283185482025146484375 * look.x;
    float tall = (dot(share, float3(a.w, b.w, c.w)) * (0.550000011920928955078125 + (0.75 * look.y))) * grown;
    tall *= (1.0 - (0.75 * _116.snow));
    float2 facing = float2(cos(angle), sin(angle));
    float width = ((0.0089999996125698089599609375 + (0.001599999959580600261688232421875 * away)) * (1.0 - (0.550000011920928955078125 * along))) * (0.800000011920928955078125 + (0.5 * look.z));
    float2 across = fast::normalize(mix(float2(-facing.y, facing.x), float2(root.y - _116.eye[2u], _116.eye[0u] - root.x) / float2(fast::max(away, 0.00999999977648258209228515625)), float2(0.60000002384185791015625)) + float2(9.9999997473787516355514526367188e-05));
    float2 lean = facing * (0.100000001490116119384765625 + (0.37999999523162841796875 * look.z));
    float ripple = 0.0900000035762786865234375 * sin((3.2999999523162841796875 * _116.time) + (6.280000209808349609375 * look.y));
    float earlier = 0.0900000035762786865234375 * sin((3.2999999523162841796875 * _116.previousTime) + (6.280000209808349609375 * look.y));
    float2 param_15 = root;
    float param_16 = _116.time;
    float param_17 = gustPhase(param_15, param_16);
    float param_18 = _116.time;
    float2 bend = lean + ((((float2(-0.959999978542327880859375, 0.2800000011920928955078125) + float2(ripple)) * 0.949999988079071044921875) * breeze(_116)) * gust(param_17, param_18));
    float2 param_19 = root;
    float param_20 = _116.previousTime;
    float param_21 = gustPhase(param_19, param_20);
    float param_22 = _116.previousTime;
    float2 bent = lean + ((((float2(-0.959999978542327880859375, 0.2800000011920928955078125) + float2(earlier)) * 0.949999988079071044921875) * breeze(_116)) * gust(param_21, param_22));
    float curve = (along * along) * tall;
    if (tuft)
    {
        width *= 2.0;
    }
    float3 blade = middle + (float3(across.x, 0.0, across.y) * ((corner.x * width) + (corner.z * tall)));
    float3 stem = float3(bend.x * curve, ((tall * along) - ((0.3499999940395355224609375 * dot(bend, bend)) * curve)) - 0.0199999995529651641845703125, bend.y * curve);
    float3 stood = float3(bent.x * curve, ((tall * along) - ((0.3499999940395355224609375 * dot(bent, bent)) * curve)) - 0.0199999995529651641845703125, bent.y * curve);
    float4 param_23 = _116.trodden[0];
    float2 param_24 = root;
    float4 tread = treadAt(param_23, param_24, stampMap, stampMapSmplr);
    float2 rise = (float2(b.x - a.x, c.x - a.x) * float(turn)) / float2(2.0);
    float3 param_25 = stem;
    float param_26 = along;
    float param_27 = tall;
    float4 param_28 = tread;
    float2 param_29 = facing;
    float2 param_30 = rise;
    out.offset = blade + yielding(param_25, param_26, param_27, param_28, param_29, param_30);
    float4 param_31 = _116.trodden[1];
    float2 param_32 = root;
    float3 param_33 = stood;
    float param_34 = along;
    float param_35 = tall;
    float4 param_36 = treadAt(param_31, param_32, stampMap, stampMapSmplr);
    float2 param_37 = facing;
    float2 param_38 = rise;
    out.former = blade + yielding(param_33, param_34, param_35, param_36, param_37, param_38);
    float distinct = grown * (1.0 - (0.89999997615814208984375 * smoothstep(5.0, 28.0, away)));
    float3 slope = float3(a.x - b.x, 0.0, a.x - c.x) * float(turn);
    out.normal = fast::normalize((float3(slope.x, 2.0, slope.z) / float3(2.0)) + ((float3(facing.x, 0.0, facing.y) * 0.3499999940395355224609375) * distinct));
    float param_39 = a.z;
    float param_40 = b.z;
    float param_41 = c.z;
    out.tint = float4(((unpacked(param_39) * share.x) + (unpacked(param_40) * share.y)) + (unpacked(param_41) * share.z), 1.0);
    float4 _1441 = out.tint;
    float3 _1443 = _1441.xyz * mix(float3(1.0), mix(float3(0.86000001430511474609375, 0.939999997615814208984375, 0.89999997615814208984375), float3(1.15999996662139892578125, 1.07000005245208740234375, 0.920000016689300537109375), float3(look.x)), float3(distinct));
    out.tint.x = _1443.x;
    out.tint.y = _1443.y;
    out.tint.z = _1443.z;
    out.uv = float2(along * (1.0 - tread.w), distinct);
    if (blooming)
    {
        int param_42 = int(gl_VertexIndex);
        out.uv = headCorner(param_42);
        float2 param_43 = out.uv;
        float3 param_44 = (float3(_116.eye) - float3(_116.origin)) - out.offset;
        float param_45 = away;
        float param_46 = look.y;
        float3 petal = blossom(param_43, param_44, param_45, param_46) * grown;
        out.offset += petal;
        out.former += petal;
        float2 param_47 = root;
        float3 param_48 = look;
        float3 _1492 = petals(param_47, param_48);
        out.tint.x = _1492.x;
        out.tint.y = _1492.y;
        out.tint.z = _1492.z;
        out.secondary.y = 1.0;
    }
    out.gl_Position = _116.viewProjection * float4(out.offset, 1.0);
    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
    return out;
}
