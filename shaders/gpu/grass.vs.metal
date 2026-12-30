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
    float4 trodden[2];
    float4 wakes;
};

struct Draw
{
    float4 block;
    float4 tiles[9];
};

constant spvUnsafeArray<float, 3> _746 = spvUnsafeArray<float, 3>({ 6.0, 14.0, 32.0 });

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
float4 ground(thread const int2& at, constant Draw& _540, texture2d<float> lawnMap, sampler lawnMapSmplr)
{
    int2 tile = int2(floor(float2(at) / float2(24.0)));
    int2 slot = tile - (int2(3) * int2(floor(float2(tile) / float2(3.0))));
    float4 filled = _540.tiles[(slot.y * 3) + slot.x];
    bool _551 = filled.w == 0.0;
    bool _566;
    if (!_551)
    {
        _566 = any(filled.xy != (float2(tile * int2(24)) * 2.0));
    }
    else
    {
        _566 = _551;
    }
    if (_566)
    {
        return float4(0.0);
    }
    int2 side = int2(72);
    return lawnMap.read(uint2((at - (side * int2(floor(float2(at) / float2(side)))))), 0);
}

static inline __attribute__((always_inline))
bool open(thread const float2& root, thread const float& free, constant Draw& _540, texture2d<float> coverMap, sampler coverMapSmplr)
{
    int2 size = int2(coverMap.get_width(), coverMap.get_height());
    int2 at = int2(floor(((root - _540.block.xz) / float2(144.0)) * float2(size)));
    bool _629 = any(at < int2(0));
    bool _637;
    if (!_629)
    {
        _637 = any(at >= size);
    }
    else
    {
        _637 = _629;
    }
    if (_637)
    {
        return false;
    }
    float top = coverMap.read(uint2(at), 0).y;
    bool _653 = abs(top - 0.99800002574920654296875) < 0.0010999999940395355224609375;
    bool _663;
    if (!_653)
    {
        _663 = (top < 0.709999978542327880859375) && (free > 0.0);
    }
    else
    {
        _663 = _653;
    }
    return _663;
}

static inline __attribute__((always_inline))
bool blooms(thread const float2& root, thread const float3& look, thread const float& _length)
{
    float spot = 0.5 + ((0.5 * sin((root.x / 3.099999904632568359375) + (1.7000000476837158203125 * sin(root.y / 4.30000019073486328125)))) * cos((root.y / 2.7000000476837158203125) - (root.x / 7.900000095367431640625)));
    return fract(look.z * 57.0) < ((0.1599999964237213134765625 * smoothstep(0.2800000011920928955078125, 0.4199999868869781494140625, _length)) * smoothstep(0.3499999940395355224609375, 0.85000002384185791015625, spot));
}

static inline __attribute__((always_inline))
float breeze(constant Frame& _107)
{
    return ((0.319999992847442626953125 + (0.25 * _107.weatherHere.x)) + (0.430000007152557373046875 * _107.weatherHere.y)) + (0.550000011920928955078125 * _107.storm.w);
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
    float3 _290 = float3(at, view.w - 1.0);
    return stampMap.sample(stampMapSmplr, _290.xy, uint(rint(_290.z)), level(0.0)) * (1.0 - smoothstep(0.439999997615814208984375, 0.4900000095367431640625, fast::max(border.x, border.y)));
}

static inline __attribute__((always_inline))
float4 treadAt(thread const float4& view, thread const float2& place, texture2d_array<float> stampMap, sampler stampMapSmplr)
{
    float4 param = view;
    float2 param_1 = place;
    float4 here = stampAt(param, param_1, stampMap, stampMapSmplr);
    float4 _310 = here;
    float4 _314 = here;
    float2 _317 = _314.xy / float2(fast::max(length(_310.xy), 1.0));
    here.x = _317.x;
    here.y = _317.y;
    return float4(here.xy, fast::min(here.z, 1.0), here.w);
}

static inline __attribute__((always_inline))
float3 yielding(thread const float3& grown, thread const float& along, thread const float& tall, thread const float4& tread, thread const float2& facing, thread const float2& rise)
{
    float2 aside = tread.xy + (facing * 0.1500000059604644775390625);
    float2 level0 = aside * (((0.949999988079071044921875 * along) * tall) / fast::max(length(aside), 0.00999999977648258209228515625));
    float3 lying = float3(level0.x, dot(rise, level0) + ((0.0599999986588954925537109375 * along) * tall), level0.y);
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
    float3 _474;
    if (kind < 0.3499999940395355224609375)
    {
        _474 = float3(0.930000007152557373046875, 0.910000026226043701171875, 0.839999973773956298828125);
    }
    else
    {
        float3 _485;
        if (kind < 0.62000000476837158203125)
        {
            _485 = float3(0.920000016689300537109375, 0.7400000095367431640625, 0.180000007152557373046875);
        }
        else
        {
            _485 = select(float3(0.800000011920928955078125, 0.2700000107288360595703125, 0.20000000298023223876953125), float3(0.550000011920928955078125, 0.4699999988079071044921875, 0.800000011920928955078125), bool3(kind < 0.85000002384185791015625));
        }
        _474 = _485;
    }
    float3 color = _474;
    return color * (0.87999999523162841796875 + (0.20000000298023223876953125 * look.y));
}

vertex rpc_main_out rpc_main(constant Frame& _107 [[buffer(0)]], constant Draw& _540 [[buffer(1)]], texture2d<float> lawnMap [[texture(0)]], texture2d<float> coverMap [[texture(1)]], texture2d_array<float> stampMap [[texture(2)]], sampler lawnMapSmplr [[sampler(0)]], sampler coverMapSmplr [[sampler(1)]], sampler stampMapSmplr [[sampler(2)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])
{
    rpc_main_out out = {};
    float4 weather = _107.weatherHere;
    float thunder = _107.storm.w;
    out.weathered = float3(0.0);
    out.rest = float3(0.0);
    int ring = int(gl_InstanceIndex) / 22500;
    int i = spvSMod(int(gl_InstanceIndex), 22500);
    float reach = _746[ring];
    float size = (2.0 * reach) / 150.0;
    int2 cell = (int2(floor(float2(_107.eye[0], _107.eye[2]) / float2(size))) + int2(spvSMod(i, 150), i / 150)) - int2(75);
    int2 param = cell;
    int param_1 = ring;
    float3 chance = dice(param, param_1);
    int2 param_2 = cell;
    int param_3 = ring + 7;
    float3 look = dice(param_2, param_3);
    float2 root = (float2(cell) + chance.xy) * size;
    float away = length(root - float2(_107.eye[0], _107.eye[2]));
    float grown = 1.0 - smoothstep(0.550000011920928955078125, 1.0, away / reach);
    float2 q = (root + float2(24.0)) / float2(2.0);
    float2 f = fract(q);
    int2 at = int2(floor(q));
    int turn = ((f.x + f.y) > 1.0) ? (-1) : 1;
    if (turn < 0)
    {
        at += int2(1);
        f = float2(1.0) - f;
    }
    int2 param_4 = at;
    float4 a = ground(param_4, _540, lawnMap, lawnMapSmplr);
    int2 param_5 = at + int2(turn, 0);
    float4 b = ground(param_5, _540, lawnMap, lawnMapSmplr);
    int2 param_6 = at + int2(0, turn);
    float4 c = ground(param_6, _540, lawnMap, lawnMapSmplr);
    float3 share = float3((1.0 - f.x) - f.y, f);
    float cover = (2.0 * dot(share, abs(float3(a.y, b.y, c.y)))) - 1.0;
    float free = (2.0 * dot(share, step(float3(9.9999997473787516355514526367188e-05), float3(a.y, b.y, c.y)))) - 1.0;
    float3 middle = float3(root.x, dot(share, float3(a.x, b.x, c.x)), root.y) - float3(_107.origin);
    float4 spot = _107.viewProjection * float4(middle, 1.0);
    bool _934 = spot.w > (-0.5);
    bool _946;
    if (_934)
    {
        _946 = abs(spot.x) < ((spot.w * 1.10000002384185791015625) + 1.0);
    }
    else
    {
        _946 = _934;
    }
    bool seen = _946;
    bool _956 = ((chance.z >= cover) || (grown <= 0.0)) || (!seen);
    bool _966;
    if (!_956)
    {
        float2 param_7 = root;
        float param_8 = free;
        _966 = !open(param_7, param_8, _540, coverMap, coverMapSmplr);
    }
    else
    {
        _966 = _956;
    }
    if (_966)
    {
        out.former = float3(0.0);
        out.normal = float3(0.0);
        out.offset = float3(0.0);
        out.tint = float4(0.0);
        out.secondary = float2(0.0);
        out.uv = float2(0.0);
        out.lodStep = 0.0;
        out.gl_Position = float4(2.0, 2.0, 2.0, 1.0);
        out.gl_ClipDistance[0] = 1.0;
        out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
        return out;
    }
    float _992;
    if (int(gl_VertexIndex) == 4)
    {
        _992 = 1.0;
    }
    else
    {
        _992 = 0.5 * float(int(gl_VertexIndex) / 2);
    }
    float along = _992;
    float _1004;
    if (int(gl_VertexIndex) == 4)
    {
        _1004 = 0.0;
    }
    else
    {
        _1004 = float(spvSMod(int(gl_VertexIndex), 2)) - 0.5;
    }
    float side = _1004;
    float2 param_9 = root;
    float3 param_10 = look;
    float param_11 = dot(share, float3(a.w, b.w, c.w));
    bool blooming = blooms(param_9, param_10, param_11);
    if (blooming)
    {
        along = 1.0;
        side = 0.0;
    }
    float angle = 6.283185482025146484375 * look.x;
    float tall = (dot(share, float3(a.w, b.w, c.w)) * (0.550000011920928955078125 + (0.75 * look.y))) * grown;
    tall *= (1.0 - (0.75 * _107.snow));
    float2 facing = float2(cos(angle), sin(angle));
    float width = ((0.0089999996125698089599609375 + (0.001599999959580600261688232421875 * away)) * (1.0 - (0.550000011920928955078125 * along))) * (0.800000011920928955078125 + (0.5 * look.z));
    float2 across = fast::normalize(mix(float2(-facing.y, facing.x), float2(root.y - _107.eye[2u], _107.eye[0u] - root.x) / float2(fast::max(away, 0.00999999977648258209228515625)), float2(0.60000002384185791015625)) + float2(9.9999997473787516355514526367188e-05));
    float2 lean = facing * (0.100000001490116119384765625 + (0.37999999523162841796875 * look.z));
    float ripple = 0.0900000035762786865234375 * sin((3.2999999523162841796875 * _107.time) + (6.280000209808349609375 * look.y));
    float earlier = 0.0900000035762786865234375 * sin((3.2999999523162841796875 * _107.previousTime) + (6.280000209808349609375 * look.y));
    float2 param_12 = root;
    float param_13 = _107.time;
    float param_14 = gustPhase(param_12, param_13);
    float param_15 = _107.time;
    float2 bend = lean + ((((float2(-0.959999978542327880859375, 0.2800000011920928955078125) + float2(ripple)) * 0.949999988079071044921875) * breeze(_107)) * gust(param_14, param_15));
    float2 param_16 = root;
    float param_17 = _107.previousTime;
    float param_18 = gustPhase(param_16, param_17);
    float param_19 = _107.previousTime;
    float2 bent = lean + ((((float2(-0.959999978542327880859375, 0.2800000011920928955078125) + float2(earlier)) * 0.949999988079071044921875) * breeze(_107)) * gust(param_18, param_19));
    float curve = (along * along) * tall;
    float3 blade = middle + ((float3(across.x, 0.0, across.y) * side) * width);
    float3 stem = float3(bend.x * curve, ((tall * along) - ((0.3499999940395355224609375 * dot(bend, bend)) * curve)) - 0.0199999995529651641845703125, bend.y * curve);
    float3 stood = float3(bent.x * curve, ((tall * along) - ((0.3499999940395355224609375 * dot(bent, bent)) * curve)) - 0.0199999995529651641845703125, bent.y * curve);
    float4 param_20 = _107.trodden[0];
    float2 param_21 = root;
    float4 tread = treadAt(param_20, param_21, stampMap, stampMapSmplr);
    float2 rise = (float2(b.x - a.x, c.x - a.x) * float(turn)) / float2(2.0);
    float3 param_22 = stem;
    float param_23 = along;
    float param_24 = tall;
    float4 param_25 = tread;
    float2 param_26 = facing;
    float2 param_27 = rise;
    out.offset = blade + yielding(param_22, param_23, param_24, param_25, param_26, param_27);
    float4 param_28 = _107.trodden[1];
    float2 param_29 = root;
    float3 param_30 = stood;
    float param_31 = along;
    float param_32 = tall;
    float4 param_33 = treadAt(param_28, param_29, stampMap, stampMapSmplr);
    float2 param_34 = facing;
    float2 param_35 = rise;
    out.former = blade + yielding(param_30, param_31, param_32, param_33, param_34, param_35);
    float3 slope = float3(a.x - b.x, 0.0, a.x - c.x) * float(turn);
    out.normal = fast::normalize((float3(slope.x, 2.0, slope.z) / float3(2.0)) + ((float3(facing.x, 0.0, facing.y) * 0.3499999940395355224609375) * grown));
    float param_36 = a.z;
    float param_37 = b.z;
    float param_38 = c.z;
    out.tint = float4(((unpacked(param_36) * share.x) + (unpacked(param_37) * share.y)) + (unpacked(param_38) * share.z), 1.0);
    float4 _1382 = out.tint;
    float3 _1384 = _1382.xyz * mix(float3(1.0), mix(float3(0.86000001430511474609375, 0.939999997615814208984375, 0.89999997615814208984375), float3(1.15999996662139892578125, 1.07000005245208740234375, 0.920000016689300537109375), float3(look.x)), float3(grown));
    out.tint.x = _1384.x;
    out.tint.y = _1384.y;
    out.tint.z = _1384.z;
    out.uv = float2(along * (1.0 - tread.w), grown);
    out.secondary = float2(0.0);
    out.lodStep = 0.0;
    if (blooming)
    {
        int param_39 = int(gl_VertexIndex);
        out.uv = headCorner(param_39);
        float2 param_40 = out.uv;
        float3 param_41 = (float3(_107.eye) - float3(_107.origin)) - out.offset;
        float param_42 = away;
        float param_43 = look.y;
        float3 petal = blossom(param_40, param_41, param_42, param_43) * grown;
        out.offset += petal;
        out.former += petal;
        float2 param_44 = root;
        float3 param_45 = look;
        float3 _1433 = petals(param_44, param_45);
        out.tint.x = _1433.x;
        out.tint.y = _1433.y;
        out.tint.z = _1433.z;
        out.secondary.y = 1.0;
    }
    out.gl_Position = _107.viewProjection * float4(out.offset, 1.0);
    out.gl_ClipDistance[0] = 1.0;
    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
    return out;
}
