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
};

struct Draw
{
    float4 block;
    float4 tiles[9];
};

constant spvUnsafeArray<float, 3> _388 = spvUnsafeArray<float, 3>({ 6.0, 14.0, 32.0 });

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
float3 dice(thread const int2& cell, thread const int& ring)
{
    uint3 v = (uint3(int3(cell, ring)) * uint3(1664525u)) + uint3(1013904223u);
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
float4 ground(thread const int2& at, constant Draw& _239, texture2d<float> lawnMap, sampler lawnMapSmplr)
{
    int2 tile = int2(floor(float2(at) / float2(24.0)));
    int2 slot = tile - (int2(3) * int2(floor(float2(tile) / float2(3.0))));
    float4 filled = _239.tiles[(slot.y * 3) + slot.x];
    bool _252 = filled.w == 0.0;
    bool _268;
    if (!_252)
    {
        _268 = any(filled.xy != (float2(tile * int2(24)) * 2.0));
    }
    else
    {
        _268 = _252;
    }
    if (_268)
    {
        return float4(0.0);
    }
    int2 side = int2(72);
    return lawnMap.read(uint2((at - (side * int2(floor(float2(at) / float2(side)))))), 0);
}

static inline __attribute__((always_inline))
bool open(thread const float2& root, thread const float& free, constant Draw& _239, texture2d<float> coverMap, sampler coverMapSmplr)
{
    int2 size = int2(coverMap.get_width(), coverMap.get_height());
    int2 at = int2(floor(((root - _239.block.xz) / float2(144.0)) * float2(size)));
    bool _333 = any(at < int2(0));
    bool _341;
    if (!_333)
    {
        _341 = any(at >= size);
    }
    else
    {
        _341 = _333;
    }
    if (_341)
    {
        return false;
    }
    float top = coverMap.read(uint2(at), 0).y;
    bool _357 = abs(top - 0.99800002574920654296875) < 0.0010999999940395355224609375;
    bool _367;
    if (!_357)
    {
        _367 = (top < 0.709999978542327880859375) && (free > 0.0);
    }
    else
    {
        _367 = _357;
    }
    return _367;
}

static inline __attribute__((always_inline))
float breeze(constant Frame& _64)
{
    return ((0.319999992847442626953125 + (0.25 * _64.weatherHere.x)) + (0.430000007152557373046875 * _64.weatherHere.y)) + (0.550000011920928955078125 * _64.storm.w);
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
float3 unpacked(thread const float& _packed)
{
    return floor(mod(float3(_packed) / float3(65536.0, 256.0, 1.0), float3(256.0))) / float3(255.0);
}

vertex rpc_main_out rpc_main(constant Frame& _64 [[buffer(0)]], constant Draw& _239 [[buffer(1)]], texture2d<float> lawnMap [[texture(0)]], texture2d<float> coverMap [[texture(1)]], sampler lawnMapSmplr [[sampler(0)]], sampler coverMapSmplr [[sampler(1)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])
{
    rpc_main_out out = {};
    float4 weather = _64.weatherHere;
    float thunder = _64.storm.w;
    out.weathered = float3(0.0);
    out.rest = float3(0.0);
    int ring = int(gl_InstanceIndex) / 22500;
    int i = spvSMod(int(gl_InstanceIndex), 22500);
    float reach = _388[ring];
    float size = (2.0 * reach) / 150.0;
    int2 cell = (int2(floor(float2(_64.eye[0], _64.eye[2]) / float2(size))) + int2(spvSMod(i, 150), i / 150)) - int2(75);
    int2 param = cell;
    int param_1 = ring;
    float3 chance = dice(param, param_1);
    int2 param_2 = cell;
    int param_3 = ring + 7;
    float3 look = dice(param_2, param_3);
    float2 root = (float2(cell) + chance.xy) * size;
    float away = length(root - float2(_64.eye[0], _64.eye[2]));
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
    float4 a = ground(param_4, _239, lawnMap, lawnMapSmplr);
    int2 param_5 = at + int2(turn, 0);
    float4 b = ground(param_5, _239, lawnMap, lawnMapSmplr);
    int2 param_6 = at + int2(0, turn);
    float4 c = ground(param_6, _239, lawnMap, lawnMapSmplr);
    float3 share = float3((1.0 - f.x) - f.y, f);
    float cover = (2.0 * dot(share, abs(float3(a.y, b.y, c.y)))) - 1.0;
    float free = (2.0 * dot(share, step(float3(9.9999997473787516355514526367188e-05), float3(a.y, b.y, c.y)))) - 1.0;
    float3 middle = float3(root.x, dot(share, float3(a.x, b.x, c.x)), root.y) - float3(_64.origin);
    float4 spot = _64.viewProjection * float4(middle, 1.0);
    bool _578 = spot.w > (-0.5);
    bool _590;
    if (_578)
    {
        _590 = abs(spot.x) < ((spot.w * 1.10000002384185791015625) + 1.0);
    }
    else
    {
        _590 = _578;
    }
    bool seen = _590;
    bool _600 = ((chance.z >= cover) || (grown <= 0.0)) || (!seen);
    bool _610;
    if (!_600)
    {
        float2 param_7 = root;
        float param_8 = free;
        _610 = !open(param_7, param_8, _239, coverMap, coverMapSmplr);
    }
    else
    {
        _610 = _600;
    }
    if (_610)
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
    float _638;
    if (int(gl_VertexIndex) == 4)
    {
        _638 = 1.0;
    }
    else
    {
        _638 = 0.5 * float(int(gl_VertexIndex) / 2);
    }
    float along = _638;
    float _651;
    if (int(gl_VertexIndex) == 4)
    {
        _651 = 0.0;
    }
    else
    {
        _651 = float(spvSMod(int(gl_VertexIndex), 2)) - 0.5;
    }
    float side = _651;
    float angle = 6.283185482025146484375 * look.x;
    float tall = (dot(share, float3(a.w, b.w, c.w)) * (0.550000011920928955078125 + (0.75 * look.y))) * grown;
    tall *= (1.0 - (0.75 * _64.snow));
    float2 facing = float2(cos(angle), sin(angle));
    float width = ((0.0089999996125698089599609375 + (0.001599999959580600261688232421875 * away)) * (1.0 - (0.550000011920928955078125 * along))) * (0.800000011920928955078125 + (0.5 * look.z));
    float2 across = fast::normalize(mix(float2(-facing.y, facing.x), float2(root.y - _64.eye[2u], _64.eye[0u] - root.x) / float2(fast::max(away, 0.00999999977648258209228515625)), float2(0.60000002384185791015625)) + float2(9.9999997473787516355514526367188e-05));
    float2 lean = facing * (0.100000001490116119384765625 + (0.37999999523162841796875 * look.z));
    float ripple = 0.0900000035762786865234375 * sin((3.2999999523162841796875 * _64.time) + (6.280000209808349609375 * look.y));
    float earlier = 0.0900000035762786865234375 * sin((3.2999999523162841796875 * _64.previousTime) + (6.280000209808349609375 * look.y));
    float2 param_9 = root;
    float param_10 = _64.time;
    float param_11 = gustPhase(param_9, param_10);
    float param_12 = _64.time;
    float2 bend = lean + ((((float2(-0.959999978542327880859375, 0.2800000011920928955078125) + float2(ripple)) * 0.949999988079071044921875) * breeze(_64)) * gust(param_11, param_12));
    float2 param_13 = root;
    float param_14 = _64.previousTime;
    float param_15 = gustPhase(param_13, param_14);
    float param_16 = _64.previousTime;
    float2 bent = lean + ((((float2(-0.959999978542327880859375, 0.2800000011920928955078125) + float2(earlier)) * 0.949999988079071044921875) * breeze(_64)) * gust(param_15, param_16));
    float curve = (along * along) * tall;
    float3 blade = middle + ((float3(across.x, 0.0, across.y) * side) * width);
    out.offset = blade + float3(bend.x * curve, ((tall * along) - ((0.3499999940395355224609375 * dot(bend, bend)) * curve)) - 0.0199999995529651641845703125, bend.y * curve);
    out.former = blade + float3(bent.x * curve, ((tall * along) - ((0.3499999940395355224609375 * dot(bent, bent)) * curve)) - 0.0199999995529651641845703125, bent.y * curve);
    float3 slope = float3(a.x - b.x, 0.0, a.x - c.x) * float(turn);
    out.normal = fast::normalize((float3(slope.x, 2.0, slope.z) / float3(2.0)) + ((float3(facing.x, 0.0, facing.y) * 0.3499999940395355224609375) * grown));
    float param_17 = a.z;
    float param_18 = b.z;
    float param_19 = c.z;
    out.tint = float4(((unpacked(param_17) * share.x) + (unpacked(param_18) * share.y)) + (unpacked(param_19) * share.z), 1.0);
    float4 _958 = out.tint;
    float3 _960 = _958.xyz * mix(float3(1.0), mix(float3(0.86000001430511474609375, 0.939999997615814208984375, 0.89999997615814208984375), float3(1.15999996662139892578125, 1.07000005245208740234375, 0.920000016689300537109375), float3(look.x)), float3(grown));
    out.tint.x = _960.x;
    out.tint.y = _960.y;
    out.tint.z = _960.z;
    out.uv = float2(along, grown);
    out.secondary = float2(0.0);
    out.lodStep = 0.0;
    out.gl_Position = _64.viewProjection * float4(out.offset, 1.0);
    out.gl_ClipDistance[0] = 1.0;
    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
    return out;
}
