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

// Implementation of the GLSL degrees() function
template<typename T>
inline T degrees(T r)
{
    return r * T(57.2957795131);
}

template <typename T>
static inline depth2d<T> spvDepthCast(texture2d<T> t)
{
    return reinterpret_cast<thread const depth2d<T> &>(t);
}

template <typename T>
static inline depth2d_array<T> spvDepthCast(texture2d_array<T> t)
{
    return reinterpret_cast<thread const depth2d_array<T> &>(t);
}

template <typename T>
static inline depthcube<T> spvDepthCast(texturecube<T> t)
{
    return reinterpret_cast<thread const depthcube<T> &>(t);
}

template <typename T>
static inline depthcube_array<T> spvDepthCast(texturecube_array<T> t)
{
    return reinterpret_cast<thread const depthcube_array<T> &>(t);
}

struct Spot
{
    float3 axis;
    float stop;
    float slope;
    float lift;
    float twin;
    float picture;
    float shade;
    float range;
    float2 right;
};

struct LampRay
{
    float3 direction;
    float3 energy;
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
};

struct Draw
{
    float4 colDiffuse;
    float4 detail;
    int surface;
    float soak;
    uint cameraOwner;
    float4 blend;
};

struct Cells
{
    uint4 lampCells[1];
};

struct Spot_1
{
    packed_float3 axis;
    float stop;
    float slope;
    float lift;
    float twin;
    float picture;
    float shade;
    float range;
    float2 right;
};

struct Lamp
{
    packed_float3 position;
    float core;
    packed_float3 light;
    float edge;
    float place;
    float shade;
    float halo;
    float distant;
};

struct Lamps
{
    float4 lampGrid[2];
    Spot_1 spots[24];
    Lamp lamp[1];
};

constant spvUnsafeArray<float2, 12> _1794 = spvUnsafeArray<float2, 12>({ float2(0.1599999964237213134765625, 0.100000001490116119384765625), float2(-0.20999999344348907470703125, 0.25), float2(-0.119999997317790985107421875, -0.37000000476837158203125), float2(0.4600000083446502685546875, -0.119999997317790985107421875), float2(0.2700000107288360595703125, 0.5299999713897705078125), float2(-0.589999973773956298828125, -0.119999997317790985107421875), float2(-0.449999988079071044921875, 0.60000002384185791015625), float2(0.36000001430511474609375, -0.660000026226043701171875), float2(0.800000011920928955078125, 0.20999999344348907470703125), float2(-0.5099999904632568359375, -0.689999997615814208984375), float2(0.0500000007450580596923828125, 0.930000007152557373046875), float2(0.7799999713897705078125, -0.569999992847442626953125) });
constant spvUnsafeArray<float3, 7> _2565 = spvUnsafeArray<float3, 7>({ float3(0.930000007152557373046875, 0.75, 0.5099999904632568359375), float3(0.62999999523162841796875, 0.3400000035762786865234375, 0.1599999964237213134765625), float3(0.60000002384185791015625, 0.3499999940395355224609375, 0.4900000095367431640625), float3(0.37000000476837158203125, 0.1599999964237213134765625, 0.3400000035762786865234375), float3(0.37000000476837158203125, 0.4900000095367431640625, 0.36000001430511474609375), float3(0.1500000059604644775390625, 0.23000000417232513427734375, 0.37999999523162841796875), float3(0.20000000298023223876953125, 0.180000007152557373046875, 0.20999999344348907470703125) });
constant spvUnsafeArray<float3, 3> _2732 = spvUnsafeArray<float3, 3>({ float3(1.0, 0.5099999904632568359375, 0.2800000011920928955078125), float3(0.930000007152557373046875, 0.2899999916553497314453125, 0.4000000059604644775390625), float3(0.810000002384185791015625, 0.20000000298023223876953125, 0.10999999940395355224609375) });
constant spvUnsafeArray<float3, 7> _2776 = spvUnsafeArray<float3, 7>({ float3(0.85000002384185791015625, 0.38999998569488525390625, 0.4600000083446502685546875), float3(0.89999997615814208984375, 0.3300000131130218505859375, 0.23999999463558197021484375), float3(0.75, 0.085000000894069671630859375, 0.12999999523162841796875), float3(0.63999998569488525390625, 0.119999997317790985107421875, 0.319999992847442626953125), float3(0.430000007152557373046875, 0.064999997615814208984375, 0.10999999940395355224609375), float3(0.62999999523162841796875, 0.2899999916553497314453125, 0.25), float3(0.4199999868869781494140625, 0.12999999523162841796875, 0.300000011920928955078125) });
constant spvUnsafeArray<float4, 132> _5425 = spvUnsafeArray<float4, 132>({ float4(64.0, 64.0, 128.0, 10.0), float4(192.0, 64.0, 128.0, 10.0), float4(64.0, 192.0, 128.0, 12.0), float4(192.0, 192.0, 128.0, 10.0), float4(896.0, 128.0, 256.0, 4.0), float4(320.0, 64.0, 128.0, 10.0), float4(448.0, 64.0, 128.0, 10.0), float4(320.0, 192.0, 128.0, 10.0), float4(128.0, 384.0, 256.0, 5.0), float4(384.0, 384.0, 256.0, 4.5), float4(640.0, 384.0, 256.0, 4.0), float4(768.0, 768.0, 512.0, 7.0), float4(128.0, 640.0, 256.0, 6.0), float4(384.0, 640.0, 256.0, 5.0), float4(128.0, 896.0, 256.0, 6.0), float4(384.0, 896.0, 256.0, 5.0), float4(1152.0, 128.0, 256.0, 6.0), float4(1408.0, 128.0, 256.0, 6.0), float4(1664.0, 128.0, 256.0, 6.0), float4(1920.0, 128.0, 256.0, 6.0), float4(1152.0, 384.0, 256.0, 6.0), float4(1408.0, 384.0, 256.0, 6.0), float4(1664.0, 384.0, 256.0, 7.0), float4(64.0, 1088.0, 128.0, 3.0), float4(192.0, 1088.0, 128.0, 3.0), float4(320.0, 1088.0, 128.0, 5.0), float4(448.0, 1088.0, 128.0, 4.0), float4(576.0, 1088.0, 128.0, 5.0), float4(704.0, 1088.0, 128.0, 6.0), float4(832.0, 1088.0, 128.0, 7.0), float4(960.0, 1088.0, 128.0, 4.0), float4(1088.0, 1088.0, 128.0, 6.0), float4(1216.0, 1088.0, 128.0, 8.0), float4(1344.0, 1088.0, 128.0, 5.0), float4(1472.0, 1088.0, 128.0, 7.0), float4(1600.0, 1088.0, 128.0, 5.0), float4(1920.0, 384.0, 256.0, 5.0), float4(1152.0, 640.0, 256.0, 6.0), float4(1408.0, 640.0, 256.0, 5.0), float4(1664.0, 640.0, 256.0, 4.0), float4(1728.0, 1088.0, 128.0, 5.0), float4(1856.0, 1088.0, 128.0, 6.0), float4(1984.0, 1088.0, 128.0, 7.0), float4(64.0, 1216.0, 128.0, 5.0), float4(192.0, 1216.0, 128.0, 6.0), float4(320.0, 1216.0, 128.0, 6.0), float4(448.0, 1216.0, 128.0, 5.0), float4(576.0, 1216.0, 128.0, 5.0), float4(704.0, 1216.0, 128.0, 6.0), float4(832.0, 1216.0, 128.0, 5.0), float4(1920.0, 640.0, 256.0, 7.0), float4(1152.0, 896.0, 256.0, 5.0), float4(1408.0, 896.0, 256.0, 5.0), float4(1664.0, 896.0, 256.0, 6.0), float4(1920.0, 896.0, 256.0, 5.0), float4(960.0, 1216.0, 128.0, 5.0), float4(1088.0, 1216.0, 128.0, 6.0), float4(1216.0, 1216.0, 128.0, 5.0), float4(1344.0, 1216.0, 128.0, 6.0), float4(1472.0, 1216.0, 128.0, 6.0), float4(1600.0, 1216.0, 128.0, 5.0), float4(1728.0, 1216.0, 128.0, 5.0), float4(1856.0, 1216.0, 128.0, 7.0), float4(1984.0, 1216.0, 128.0, 6.0), float4(128.0, 2432.0, 256.0, 5.5), float4(384.0, 2432.0, 256.0, 6.0), float4(640.0, 2432.0, 256.0, 6.0), float4(896.0, 2432.0, 256.0, 5.5), float4(1152.0, 2432.0, 256.0, 4.5), float4(1408.0, 2432.0, 256.0, 6.0), float4(1664.0, 2432.0, 256.0, 5.5), float4(1920.0, 2432.0, 256.0, 5.0), float4(128.0, 2688.0, 256.0, 7.0), float4(384.0, 2688.0, 256.0, 3.0), float4(640.0, 2688.0, 256.0, 5.0), float4(896.0, 2688.0, 256.0, 2.7000000476837158203125), float4(1152.0, 2688.0, 256.0, 2.5), float4(1408.0, 2688.0, 256.0, 2.599999904632568359375), float4(1664.0, 2688.0, 256.0, 2.7999999523162841796875), float4(1920.0, 2688.0, 256.0, 3.5), float4(64.0, 3904.0, 128.0, 10.0), float4(192.0, 3904.0, 128.0, 10.0), float4(320.0, 3904.0, 128.0, 8.0), float4(448.0, 3904.0, 128.0, 9.0), float4(576.0, 3904.0, 128.0, 8.0), float4(704.0, 3904.0, 128.0, 8.0), float4(832.0, 3904.0, 128.0, 6.0), float4(960.0, 3904.0, 128.0, 5.0), float4(128.0, 2944.0, 256.0, 6.0), float4(384.0, 2944.0, 256.0, 5.0), float4(640.0, 2944.0, 256.0, 5.0), float4(896.0, 2944.0, 256.0, 5.0), float4(1152.0, 2944.0, 256.0, 7.0), float4(1408.0, 2944.0, 256.0, 6.0), float4(1664.0, 2944.0, 256.0, 5.0), float4(1920.0, 2944.0, 256.0, 5.0), float4(128.0, 3200.0, 256.0, 5.0), float4(384.0, 3200.0, 256.0, 4.5), float4(640.0, 3200.0, 256.0, 4.0), float4(896.0, 3200.0, 256.0, 5.0), float4(1152.0, 3200.0, 256.0, 3.5), float4(1408.0, 3200.0, 256.0, 4.0), float4(1664.0, 3200.0, 256.0, 5.0), float4(1920.0, 3200.0, 256.0, 5.0), float4(64.0, 4032.0, 128.0, 3.5), float4(192.0, 4032.0, 128.0, 5.0), float4(320.0, 4032.0, 128.0, 4.0), float4(448.0, 4032.0, 128.0, 3.5), float4(576.0, 4032.0, 128.0, 4.0), float4(704.0, 4032.0, 128.0, 4.0), float4(832.0, 4032.0, 128.0, 4.0), float4(960.0, 4032.0, 128.0, 5.0), float4(128.0, 3456.0, 256.0, 2.0), float4(384.0, 3456.0, 256.0, 3.0), float4(640.0, 3456.0, 256.0, 2.0), float4(896.0, 3456.0, 256.0, 3.0), float4(1152.0, 3456.0, 256.0, 4.0), float4(1408.0, 3456.0, 256.0, 3.0), float4(1664.0, 3456.0, 256.0, 2.2000000476837158203125), float4(1920.0, 3456.0, 256.0, 3.5), float4(128.0, 3712.0, 256.0, 3.0), float4(384.0, 3712.0, 256.0, 3.5), float4(640.0, 3712.0, 256.0, 3.5), float4(896.0, 3712.0, 256.0, 3.5), float4(1152.0, 3712.0, 256.0, 3.0), float4(1408.0, 3712.0, 256.0, 3.5), float4(1664.0, 3712.0, 256.0, 3.5), float4(1920.0, 3712.0, 256.0, 4.0), float4(448.0, 192.0, 128.0, 12.0), float4(576.0, 64.0, 128.0, 12.0), float4(896.0, 384.0, 256.0, 12.0), float4(704.0, 64.0, 128.0, 28.0) });
constant spvUnsafeArray<float, 16> _9462 = spvUnsafeArray<float, 16>({ 0.017999999225139617919921875, 0.0419999994337558746337890625, 0.0280000008642673492431640625, 0.0570000000298023223876953125, 0.061999998986721038818359375, 0.0719999969005584716796875, 0.07400000095367431640625, 0.0379999987781047821044921875, 0.0599999986588954925537109375, 0.02199999988079071044921875, 0.054999999701976776123046875, 0.0460000000894069671630859375, 0.0320000015199184417724609375, 0.0430000014603137969970703125, 0.06599999964237213134765625, 0.0 });
constant spvUnsafeArray<float, 34> _10967 = spvUnsafeArray<float, 34>({ 0.14200000464916229248046875, 0.254000008106231689453125, 0.361999988555908203125, 0.430000007152557373046875, 0.500999987125396728515625, 0.568000018596649169921875, 0.614000022411346435546875, 0.711000025272369384765625, 0.662000000476837158203125, 0.68599998950958251953125, 0.591000020503997802734375, 0.790000021457672119140625, 0.1739999949932098388671875, 0.21199999749660491943359375, 0.3079999983310699462890625, 0.397000014781951904296875, 0.46700000762939453125, 0.537000000476837158203125, 0.638000011444091796875, 0.7469999790191650390625, 1.08000004291534423828125, 1.08000004291534423828125, 0.4839999973773956298828125, 0.60399997234344482421875, 0.412000000476837158203125, 0.4930000007152557373046875, 0.453000009059906005859375, 0.323000013828277587890625, 0.566999971866607666015625, 0.513000011444091796875, 0.472999989986419677734375, 0.52600002288818359375, 0.462999999523162841796875, 0.6549999713897705078125 });

struct rpc_main_out
{
    float4 finalColor [[color(0)]];
    float4 finalMotion [[color(1)]];
    float4 finalAlbedo [[color(2)]];
};

struct rpc_main_in
{
    float3 offset [[user(locn0)]];
    float3 normal [[user(locn1)]];
    float4 tint [[user(locn2)]];
    float2 uv [[user(locn3)]];
    float2 secondary [[user(locn4)]];
    float3 fiber [[user(locn5)]];
    float3 rest [[user(locn6)]];
    float3 former [[user(locn8)]];
};

static inline __attribute__((always_inline))
void recordMotion(thread const bool& lasting, thread const bool& cameraOwner, constant Frame& _741, thread float3& offset, thread float3& former, thread float4& finalMotion)
{
    float4 now = _741.viewProjection * float4(offset, 1.0);
    float4 before = _741.previousView * float4(former, 1.0);
    bool _1245 = _741.tracking > 0.0;
    bool _1252;
    if (_1245)
    {
        _1252 = before.w > 0.00999999977648258209228515625;
    }
    else
    {
        _1252 = _1245;
    }
    bool known = _1252;
    float2 _1255;
    if (known)
    {
        _1255 = (((now.xy / float2(now.w)) - _741.jitter) - (before.xy / float2(before.w))) * 0.5;
    }
    else
    {
        _1255 = float2(0.0);
    }
    float2 travel = _1255;
    float mask = float(cameraOwner);
    float4 _1288;
    if (_741.tracking > 0.0)
    {
        _1288 = float4(select(float2(4.0), travel, bool2(lasting)), mask, 1.0);
    }
    else
    {
        _1288 = float4(mask);
    }
    finalMotion = _1288;
}

static inline __attribute__((always_inline))
void recordAlbedo(thread const float3& reflected, thread const float& cover, thread float4& finalAlbedo)
{
    finalAlbedo = float4(sqrt(fast::clamp(reflected, float3(0.0), float3(1.0))), cover);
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
    float _844;
    if (lag > 0.0)
    {
        _844 = sqrt(aside2 + chord2);
    }
    else
    {
        _844 = _distance;
    }
    float nearest = _844;
    float param = (spot.w - lag) / 90.0;
    float _863 = ease(param);
    float param_1 = nearest / spot.z;
    return ((way.w * _863) * fast::max(1.0 - ((lag + way.z) / 240.0), 0.0)) * withinFront(param_1).y;
}

static inline __attribute__((always_inline))
void crossCells(thread const int& count, thread const float2& place, thread float4& air, thread float& storms, constant Frame& _741)
{
    for (int i = 0; i < count; i++)
    {
        float4 spot = _741.front[3 * i];
        float4 way = _741.front[(3 * i) + 1];
        float2 from = place - spot.xy;
        float _distance = length(from);
        if (_distance > ((1.60000002384185791015625 * spot.z) + (240.0 * length(way.xy))))
        {
            continue;
        }
        float param = _distance / spot.z;
        float4 share = _741.front[(3 * i) + 2] * withinFront(param);
        float4 param_1 = spot;
        float4 param_2 = way;
        float2 param_3 = from;
        float param_4 = _distance;
        air = fast::max(air, float4(share.xyz, frontMoisture(param_1, param_2, param_3, param_4)));
        storms = fast::max(storms, share.w);
    }
}

static inline __attribute__((always_inline))
void visitWeather(thread const float2& place, thread float4& weather, constant Frame& _741, thread float& thunder)
{
    if (_741.frontCount == 0)
    {
        return;
    }
    weather = _741.baseWeather;
    thunder = _741.baseThunder;
    int param = _741.frontCount;
    float2 param_1 = place;
    float4 param_2 = weather;
    float param_3 = thunder;
    crossCells(param, param_1, param_2, param_3, _741);
    weather = param_2;
    thunder = param_3;
}

static inline __attribute__((always_inline))
float3 throughAir(thread const float& height, constant Frame& _741)
{
    float path = (1.0 / (height + (0.02500000037252902984619140625 * exp((-11.0) * height)))) - 1.0;
    return float3(3.0, 2.8599998950958251953125, 2.61999988555908203125) * exp(float3(0.039999999105930328369140625, 0.087999999523162841796875, 0.185000002384185791015625) * ((-path) * (1.0 + (0.449999988079071044921875 * _741.duskGlow.w))));
}

static inline __attribute__((always_inline))
float nightfall(constant Frame& _741)
{
    return smoothstep(0.0199999995529651641845703125, 0.300000011920928955078125, -_741.skySun.y);
}

static inline __attribute__((always_inline))
float moonlight(constant Frame& _741)
{
    return nightfall(_741) * _741.moon.w;
}

static inline __attribute__((always_inline))
float3 sunColor(thread float4& weather, constant Frame& _741)
{
    float param = fast::max(_741.skySun.y, 0.0);
    float3 key = (throughAir(param, _741) * smoothstep(0.0, 0.07500000298023223876953125, _741.skySun.y)) + (float3(0.1500000059604644775390625, 0.22200000286102294921875, 0.3449999988079071044921875) * moonlight(_741));
    return (key * (1.0 - (0.949999988079071044921875 * weather.x))) * (1.0 - (0.75 * weather.z));
}

static inline __attribute__((always_inline))
float daylight(constant Frame& _741)
{
    return smoothstep(-0.1500000059604644775390625, 0.20999999344348907470703125, _741.skySun.y);
}

static inline __attribute__((always_inline))
float dusk(thread float4& weather, constant Frame& _741)
{
    return (1.0 - smoothstep(0.0, (_741.skySun.y > 0.0) ? 0.4600000083446502685546875 : 0.17000000178813934326171875, abs(_741.skySun.y))) * (1.0 - weather.x);
}

static inline __attribute__((always_inline))
float twilight(thread float4& weather, constant Frame& _741)
{
    return ((1.0 - smoothstep(-0.100000001490116119384765625, 0.100000001490116119384765625, _741.skySun.y)) * smoothstep(-0.37999999523162841796875, -0.07999999821186065673828125, _741.skySun.y)) * (1.0 - weather.z);
}

static inline __attribute__((always_inline))
float late(thread float4& weather, constant Frame& _741)
{
    return (smoothstep(-0.20999999344348907470703125, -0.039999999105930328369140625, _741.skySun.y) * (1.0 - smoothstep(0.02999999932944774627685546875, 0.2599999904632568359375, _741.skySun.y))) * (1.0 - weather.x);
}

static inline __attribute__((always_inline))
float cold(constant Frame& _741)
{
    return fast::clamp(12.0 * _741.snow, 0.0, 1.0);
}

static inline __attribute__((always_inline))
float gloom(thread float& thunder)
{
    return 1.0 - (0.449999988079071044921875 * thunder);
}

static inline __attribute__((always_inline))
float3 flashLight(constant Frame& _741)
{
    return float3(0.4199999868869781494140625, 0.5, 0.7200000286102294921875) * _741.storm.z;
}

static inline __attribute__((always_inline))
float3 domeColor(thread float4& weather, constant Frame& _741, thread float& thunder)
{
    float day = daylight(_741);
    float3 clear = (((mix(float3(0.0280000008642673492431640625, 0.0439999997615814208984375, 0.09399999678134918212890625), float3(0.449999988079071044921875, 0.5299999713897705078125, 0.660000026226043701171875), float3(day)) + (((_741.duskGlow.xyz * 0.189999997615814208984375) + float3(0.0, 0.0, 0.006000000052154064178466796875)) * dusk(weather, _741))) + (float3(0.0500000007450580596923828125, 0.092000000178813934326171875, 0.20499999821186065673828125) * twilight(weather, _741))) + ((_741.afterglow.xyz * 0.20000000298023223876953125) * late(weather, _741))) + (float3(0.0500000007450580596923828125, 0.0719999969005584716796875, 0.11200000345706939697265625) * (nightfall(_741) - moonlight(_741)));
    float3 cover = mix(float3(0.04500000178813934326171875, 0.056000001728534698486328125, 0.07999999821186065673828125), float3(0.7200000286102294921875, 0.7599999904632568359375, 0.819999992847442626953125), float3(day));
    return ((mix(clear, cover, float3(fast::max(weather.x, 0.699999988079071044921875 * weather.z))) * (1.0 - ((0.2199999988079071044921875 * weather.y) * (1.0 - cold(_741))))) * gloom(thunder)) + flashLight(_741);
}

static inline __attribute__((always_inline))
float3 greyColor(constant Frame& _741)
{
    return mix(float3(0.008000000379979610443115234375, 0.010999999940395355224609375, 0.0170000009238719940185546875), float3(0.569999992847442626953125, 0.62999999523162841796875, 0.680000007152557373046875), float3(daylight(_741)));
}

static inline __attribute__((always_inline))
float3 horizonColor(thread float4& weather, constant Frame& _741, thread float& thunder)
{
    float day = daylight(_741);
    float3 noon = mix(float3(0.579999983310699462890625, 0.920000016689300537109375, 1.2799999713897705078125), float3(0.959999978542327880859375, 1.0, 1.0299999713897705078125), float3(0.5 * _741.duskGlow.w));
    float3 clear = (mix(float3(0.00650000013411045074462890625, 0.01200000010430812835693359375, 0.02899999916553497314453125), noon, float3(day)) + ((((_741.duskGlow.xyz * 0.7599999904632568359375) - float3(0.0, 0.0199999995529651641845703125, 0.180000007152557373046875)) * dusk(weather, _741)) * day)) + (float3(0.0949999988079071044921875, 0.13500000536441802978515625, 0.23499999940395355224609375) * twilight(weather, _741));
    return (mix(clear, greyColor(_741), float3(fast::clamp((weather.x * 0.85000002384185791015625) + (weather.z * 0.5), 0.0, 1.0))) * (1.0 - (0.25 * weather.y))) * gloom(thunder);
}

static inline __attribute__((always_inline))
float3 zenithColor(thread float4& weather, constant Frame& _741, thread float& thunder)
{
    float3 noon = mix(float3(0.02999999932944774627685546875, 0.2150000035762786865234375, 0.7400000095367431640625), float3(0.119999997317790985107421875, 0.3300000131130218505859375, 0.75), float3(0.60000002384185791015625 * _741.duskGlow.w));
    float3 clear = mix(float3(0.001599999959580600261688232421875, 0.00319999991916120052337646484375, 0.011500000022351741790771484375), fast::max(noon, float3(0.0)), float3(daylight(_741))) + (float3(0.01200000010430812835693359375, 0.034000001847743988037109375, 0.119999997317790985107421875) * twilight(weather, _741));
    return mix(clear, horizonColor(weather, _741, thunder) * 0.89999997615814208984375, float3(fast::max(smoothstep(0.3499999940395355224609375, 1.0, weather.x), 0.800000011920928955078125 * weather.z)));
}

static inline __attribute__((always_inline))
void setDaylight(thread float4& weather, constant Frame& _741, thread float& thunder, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, thread float3& emberLight)
{
    sunLight = sunColor(weather, _741);
    domeLight = domeColor(weather, _741, thunder);
    zenithLight = zenithColor(weather, _741, thunder);
    float3 _6910 = horizonColor(weather, _741, thunder);
    airLight = _6910;
    coverLight = _6910;
    lateLight = _741.afterglow.xyz * late(weather, _741);
    emberLight = _741.duskGlow.xyz * late(weather, _741);
    if (_741.frontCount == 0)
    {
        return;
    }
    float4 local = weather;
    float loud = thunder;
    weather = _741.baseWeather;
    thunder = _741.baseThunder;
    airLight = horizonColor(weather, _741, thunder);
    lateLight = _741.afterglow.xyz * late(weather, _741);
    emberLight = _741.duskGlow.xyz * late(weather, _741);
    weather = local;
    thunder = loud;
}

static inline __attribute__((always_inline))
void setDaylight(thread const float2& place, thread float4& weather, constant Frame& _741, thread float& thunder, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, thread float3& emberLight)
{
    float2 param = place;
    visitWeather(param, weather, _741, thunder);
    setDaylight(weather, _741, thunder, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight);
}

static inline __attribute__((always_inline))
float grain(thread float3& p)
{
    p = fract(p * float3(0.103100001811981201171875, 0.10300000011920928955078125, 0.097300000488758087158203125));
    p += float3(dot(p, p.yzx + float3(33.3300018310546875)));
    return fract((p.x + p.y) * p.z);
}

static inline __attribute__((always_inline))
float tissue(thread const float3& p)
{
    float3 i = floor(p);
    float3 f = smoothstep(float3(0.0), float3(1.0), fract(p));
    float3 param = i;
    float _2834 = grain(param);
    float3 param_1 = i + float3(1.0, 0.0, 0.0);
    float _2839 = grain(param_1);
    float3 param_2 = i + float3(0.0, 1.0, 0.0);
    float _2844 = grain(param_2);
    float3 param_3 = i + float3(1.0, 1.0, 0.0);
    float _2849 = grain(param_3);
    float4 a = float4(_2834, _2839, _2844, _2849);
    i.z += 1.0;
    float3 param_4 = i;
    float _2858 = grain(param_4);
    float3 param_5 = i + float3(1.0, 0.0, 0.0);
    float _2862 = grain(param_5);
    float3 param_6 = i + float3(0.0, 1.0, 0.0);
    float _2866 = grain(param_6);
    float3 param_7 = i + float3(1.0, 1.0, 0.0);
    float _2870 = grain(param_7);
    float4 b = float4(_2858, _2862, _2866, _2870);
    float4 z = mix(a, b, float4(f.z));
    return mix(mix(z.x, z.y, f.x), mix(z.z, z.w, f.x), f.y) - 0.5;
}

static inline __attribute__((always_inline))
float layerRib(thread const float& _distance, thread const float& period)
{
    float fade = 1.0 - smoothstep(0.319999992847442626953125, 0.949999988079071044921875, fwidth(_distance) / period);
    return cos(_distance * (6.283185482025146484375 / period)) * fade;
}

static inline __attribute__((always_inline))
float layerLine(thread const float& d, thread const float& halfWidth)
{
    float pixel = fast::max(4.9999998736893758177757263183594e-05, 0.60000002384185791015625 * fwidth(d));
    return 1.0 - smoothstep(halfWidth - pixel, halfWidth + pixel, abs(d));
}

static inline __attribute__((always_inline))
float3 shortsColor(thread float3& cloth, constant Draw& _2319, thread float2& uv)
{
    float waist = uv.x;
    float hem = uv.y;
    if (_2319.detail.w == 3.0)
    {
        float param = hem;
        float param_1 = 0.03599999845027923583984375;
        float stripe = smoothstep(-0.1500000059604644775390625, 0.20000000298023223876953125, layerRib(param, param_1));
        cloth = mix(cloth, float3(0.7799999713897705078125, 0.810000002384185791015625, 0.819999992847442626953125), float3(stripe));
    }
    float3 elastic = _2319.colDiffuse.xyz * 0.680000007152557373046875;
    float tape = fast::max(smoothstep(-0.001000000047497451305389404296875, 0.001000000047497451305389404296875, waist), 1.0 - smoothstep(-0.00200000009499490261077880859375, 0.0, hem));
    cloth = mix(cloth, elastic, float3(tape));
    float param_2 = hem - 0.0030000000260770320892333984375;
    float param_3 = 0.0007999999797903001308441162109375;
    float param_4 = waist + 0.0030000000260770320892333984375;
    float param_5 = 0.0007999999797903001308441162109375;
    float seam = layerLine(param_2, param_3) + layerLine(param_4, param_5);
    cloth *= (1.0 - (0.23000000417232513427734375 * seam));
    if (_2319.detail.w != 5.0)
    {
        float param_6 = waist - 0.0240000002086162567138671875;
        float param_7 = 0.00200000009499490261077880859375;
        float param_8 = waist - 0.0170000009238719940185546875;
        float param_9 = 0.0007999999797903001308441162109375;
        float trim = layerLine(param_6, param_7) + layerLine(param_8, param_9);
        cloth = mix(cloth, float3(0.85000002384185791015625, 0.819999992847442626953125, 0.730000019073486328125), float3(0.769999980926513671875 * trim));
    }
    return cloth;
}

static inline __attribute__((always_inline))
float3 sockColor(thread float3& cloth, constant Draw& _2319, thread float2& uv, thread float3& rest)
{
    float band = smoothstep(-0.001000000047497451305389404296875, 0.00200000009499490261077880859375, uv.y);
    float param = rest.x + rest.z;
    float param_1 = 0.0040000001899898052215576171875;
    cloth *= ((1.0 - (0.14000000059604644775390625 * band)) + ((0.07999999821186065673828125 * band) * layerRib(param, param_1)));
    if (_2319.detail.w == 8.0)
    {
        float param_2 = uv.y + 0.0130000002682209014892578125;
        float param_3 = 0.004999999888241291046142578125;
        float param_4 = uv.y + 0.02999999932944774627685546875;
        float param_5 = 0.004999999888241291046142578125;
        float trim = layerLine(param_2, param_3) + layerLine(param_4, param_5);
        cloth = mix(cloth, float3(0.86000001430511474609375, 0.839999973773956298828125, 0.75), float3(trim));
    }
    float toe = 1.0 - smoothstep(-0.0199999995529651641845703125, -0.01600000075995922088623046875, uv.x);
    float param_6 = uv.x + 0.01899999938905239105224609375;
    float param_7 = 0.001000000047497451305389404296875;
    return cloth * ((1.0 - (0.189999997615814208984375 * toe)) - (0.20999999344348907470703125 * layerLine(param_6, param_7)));
}

static inline __attribute__((always_inline))
float3 gloveColor(thread float3& cloth, thread const float& grain_1, constant Frame& _741, thread float3& position, constant Draw& _2319, thread float2& uv, thread float3& rest, thread float3& normal)
{
    float cuff = 1.0 - smoothstep(-0.0320000015199184417724609375, -0.02999999932944774627685546875, uv.y);
    float param = uv.y + 0.02500000037252902984619140625;
    float param_1 = 0.0013999999500811100006103515625;
    cloth *= ((1.0 - (0.23000000417232513427734375 * cuff)) - (0.2199999988079071044921875 * layerLine(param, param_1)));
    if (_2319.detail.w == 11.0)
    {
        float param_2 = uv.x + (0.449999988079071044921875 * abs(rest.z));
        float param_3 = 0.0030000000260770320892333984375;
        float rib = layerRib(param_2, param_3);
        return cloth * ((1.0 + (0.1500000059604644775390625 * rib)) + (0.2599999904632568359375 * grain_1));
    }
    float grazing = 1.0 - abs(dot(fast::normalize(normal), fast::normalize(float3(_741.eye) - position)));
    return cloth + ((float3(0.10999999940395355224609375, 0.119999997317790985107421875, 0.12999999523162841796875) * grazing) * grazing);
}

static inline __attribute__((always_inline))
float3 layerColor(constant Frame& _741, thread float3& position, constant Draw& _2319, thread float2& uv, thread float3& rest, thread float2& secondary, thread float3& normal, texture2d<float> texture0, sampler texture0Smplr)
{
    if (_741.pass == 1)
    {
        return float3(1.0);
    }
    if (_2319.detail.w >= 12.0)
    {
        float3 leather = texture0.sample(texture0Smplr, uv).xyz;
        bool _3728 = _2319.detail.w == 12.0;
        bool _3735;
        if (!_3728)
        {
            _3735 = secondary.x > 0.5;
        }
        else
        {
            _3735 = _3728;
        }
        if (_3735)
        {
            return leather;
        }
        float light = dot(leather, float3(0.23000000417232513427734375, 0.62999999523162841796875, 0.14000000059604644775390625));
        return _2319.colDiffuse.xyz * (0.5 + (0.4199999868869781494140625 * sqrt(fast::min(1.89999997615814208984375, light * 34.0))));
    }
    float close = 1.0 - smoothstep(0.001000000047497451305389404296875, 0.0040000001899898052215576171875, length(fwidth(rest)));
    float _3766;
    if (close > 0.0)
    {
        float3 param = rest * 770.0;
        _3766 = tissue(param) * close;
    }
    else
    {
        _3766 = 0.0;
    }
    float fiber = _3766;
    float3 cloth = _2319.colDiffuse.xyz * (1.0 + (0.17000000178813934326171875 * fiber));
    if (_2319.detail.w <= 5.0)
    {
        float3 param_1 = cloth;
        float3 _3793 = shortsColor(param_1, _2319, uv);
        return _3793;
    }
    if (_2319.detail.w <= 8.0)
    {
        float3 param_2 = cloth;
        float3 _3802 = sockColor(param_2, _2319, uv, rest);
        return _3802;
    }
    float3 param_3 = cloth;
    float param_4 = fiber;
    float3 _3808 = gloveColor(param_3, param_4, _741, position, _2319, uv, rest, normal);
    return _3808;
}

static inline __attribute__((always_inline))
float3 fabricMask(texture2d<float> atlas, sampler atlasSmplr, thread const float4& tile, thread const float2& at, thread const float2& dx, thread const float2& dy)
{
    float2 center = tile.xy / float2(2048.0, 4096.0);
    float2 span = float2(0.75 * tile.z) / float2(2048.0, 4096.0);
    float2 coord = center + (span * (fract(at) - float2(0.5)));
    float3 ink = atlas.sample(atlasSmplr, coord, gradient2d(span * dx, span * dy)).xyz;
    float footprint2 = fast::max(dot(dx, dx), dot(dy, dy));
    if (footprint2 < 0.015625)
    {
        return ink;
    }
    float3 mean = atlas.sample(atlasSmplr, center, level(log2(tile.z))).xyz;
    return mix(ink, mean, float3(smoothstep(0.015625, 0.100000001490116119384765625, footprint2)));
}

static inline __attribute__((always_inline))
float3 fabricDye(thread const int& id, thread const float3& dye, thread const float3& ink)
{
    bool pale = dot(dye, float3(0.2599999904632568359375, 0.62999999523162841796875, 0.10999999940395355224609375)) > 0.519999980926513671875;
    float3 thread0 = select(float3(0.97500002384185791015625, 0.9409999847412109375, 0.84700000286102294921875), float3(0.104999996721744537353515625, 0.17000000178813934326171875, 0.25499999523162841796875), bool3(pale));
    float3 accent = select(float3(0.980000019073486328125, 0.689999997615814208984375, 0.2899999916553497314453125), float3(0.829999983310699462890625, 0.36000001430511474609375, 0.14000000059604644775390625), bool3(pale));
    bool _3903 = (id == 10) || (id == 11);
    bool _3913;
    if (!_3903)
    {
        _3913 = (id >= 37) && (id <= 40);
    }
    else
    {
        _3913 = _3903;
    }
    bool _3924;
    if (!_3913)
    {
        _3924 = (id >= 97) && (id <= 104);
    }
    else
    {
        _3924 = _3913;
    }
    if (_3924)
    {
        float3 flower = select(float3(0.920000016689300537109375, 0.25, 0.2599999904632568359375), float3(1.0, 0.7200000286102294921875, 0.2800000011920928955078125), bool3((dye.x > (dye.z + 0.119999997317790985107421875)) && (!pale)));
        float3 leaf = select(float3(0.579999983310699462890625, 0.75, 0.4900000095367431640625), float3(0.14000000059604644775390625, 0.3499999940395355224609375, 0.2800000011920928955078125), bool3(pale));
        return (mix(dye, thread0, float3(ink.x)) + ((flower - dye) * ink.y)) + ((leaf - dye) * ink.z);
    }
    if ((((id >= 65) && (id <= 92)) || (id == 121)) || (id == 122))
    {
        thread0 = float3(0.97500002384185791015625, 0.9409999847412109375, 0.84700000286102294921875);
        accent = float3(0.078000001609325408935546875, 0.12899999320507049560546875, 0.21199999749660491943359375);
    }
    bool _3996 = (id == 12) || (id == 131);
    bool _4006;
    if (!_3996)
    {
        _4006 = (id >= 17) && (id <= 23);
    }
    else
    {
        _4006 = _3996;
    }
    bool _4017;
    if (!_4006)
    {
        _4017 = (id >= 93) && (id <= 96);
    }
    else
    {
        _4017 = _4006;
    }
    if (_4017)
    {
        thread0 = mix(dye, thread0, float3(0.89999997615814208984375));
        accent = float3(0.9900000095367431640625, 0.959999978542327880859375, 0.89999997615814208984375);
    }
    if ((id >= 13) && (id <= 16))
    {
        thread0 = select(float3(0.839999973773956298828125, 0.810000002384185791015625, 0.87999999523162841796875), float3(0.08699999749660491943359375, 0.064999997615814208984375, 0.13500000536441802978515625), bool3(pale));
        if (id != 16)
        {
            accent = select(float3(0.949999988079071044921875, 0.189999997615814208984375, 0.310000002384185791015625), float3(0.5299999713897705078125, 0.0599999986588954925537109375, 0.180000007152557373046875), bool3(pale));
        }
    }
    return (mix(dye, thread0, float3(ink.x)) + ((accent - dye) * ink.y)) * (0.5 + ink.z);
}

static inline __attribute__((always_inline))
float3 shiftPanel(thread const int& role, thread const float3& fabric, thread const float& along, constant Draw& _2319, thread float3& rest)
{
    if (role == 9)
    {
        float param = rest.y;
        float param_1 = 0.0074999998323619365692138671875;
        float weft = layerRib(param, param_1);
        float param_2 = along;
        float param_3 = 0.00650000013411045074462890625;
        float warp = layerRib(param_2, param_3);
        return fabric * ((0.980000019073486328125 + (0.119999997317790985107421875 * (weft + warp))) - ((0.0900000035762786865234375 * weft) * warp));
    }
    if (role == 10)
    {
        float2 p = float2(rest.x + (0.12999999523162841796875 * rest.y), rest.y - (0.12999999523162841796875 * rest.x));
        float param_4 = p.y;
        float param_5 = 0.0089999996125698089599609375;
        float stitch = smoothstep(0.36000001430511474609375, 0.86000001430511474609375, layerRib(param_4, param_5));
        float param_6 = p.x + (0.62999999523162841796875 * p.y);
        float param_7 = 0.01200000010430812835693359375;
        float dash = smoothstep(-0.449999988079071044921875, 0.100000001490116119384765625, layerRib(param_6, param_7));
        float3 repair = mix(float3(0.680000007152557373046875, 0.2599999904632568359375, 0.119999997317790985107421875), fabric, float3(0.23000000417232513427734375));
        return mix(repair, float3(1.0, 0.839999973773956298828125, 0.579999983310699462890625), float3(stitch * dash));
    }
    if (role == 11)
    {
        float param_8 = rest.y;
        float param_9 = 0.064000003039836883544921875;
        float stripe = smoothstep(-0.0900000035762786865234375, 0.0900000035762786865234375, layerRib(param_8, param_9));
        float3 yarn = select(float3(0.839999973773956298828125, 0.100000001490116119384765625, 0.2700000107288360595703125), float3(0.100000001490116119384765625, 0.07999999821186065673828125, 0.14000000059604644775390625), bool3(_2319.colDiffuse.x > 0.4799999892711639404296875));
        float param_10 = along;
        float param_11 = 0.0057999999262392520904541015625;
        return mix(fabric, yarn, float3(0.910000026226043701171875 * stripe)) * (1.0 + (0.1500000059604644775390625 * layerRib(param_10, param_11)));
    }
    if (role == 12)
    {
        return float3(0.300000011920928955078125, 0.980000019073486328125, 0.819999992847442626953125);
    }
    return mix(fabric, float3(0.0460000000894069671630859375, 0.0439999997615814208984375, 0.119999997317790985107421875), float3(0.7599999904632568359375));
}

static inline __attribute__((always_inline))
float3 knitSock(thread const int& style, thread float3& cloth, thread const bool& second, constant Draw& _2319, thread float2& uv, thread float3& rest)
{
    float2 radial = float2(abs(rest.x) - (second ? 0.18199999630451202392578125 : 0.203999996185302734375), (second ? 0.120999999344348907470703125 : 0.1369999945163726806640625) - uv.x);
    float u = precise::atan2(radial.x, radial.y) * 0.15915493667125701904296875;
    float h = uv.y;
    float cuff = smoothstep(-0.00200000009499490261077880859375, 0.001000000047497451305389404296875, h);
    float toe = 1.0 - smoothstep(-0.02099999971687793731689453125, -0.017999999225139617919921875, uv.x);
    float heel = smoothstep(0.115000002086162567138671875, 0.119999997317790985107421875, uv.x - (0.540000021457672119140625 * (h + 0.20000000298023223876953125)));
    float3 cream = float3(0.939999997615814208984375, 0.87999999523162841796875, 0.730000019073486328125);
    float3 ink = float3(0.0900000035762786865234375, 0.07999999821186065673828125, 0.14000000059604644775390625);
    float3 yarn = select(cream, ink, bool3(dot(_2319.colDiffuse.xyz, float3(0.2599999904632568359375, 0.62999999523162841796875, 0.10999999940395355224609375)) > 0.519999980926513671875));
    if (style == 1)
    {
        float param = (rest.z + h) + abs(rest.x);
        float param_1 = 0.00449999980628490447998046875;
        float marl = layerRib(param, param_1);
        float param_2 = 32.0 * u;
        float param_3 = 1.0;
        cloth *= ((1.0 + (0.2199999988079071044921875 * marl)) + (0.12999999523162841796875 * layerRib(param_2, param_3)));
        cloth = mix(cloth, yarn, float3(0.910000026226043701171875 * cuff));
        float param_4 = h - 0.01200000010430812835693359375;
        float param_5 = 0.00200000009499490261077880859375;
        float param_6 = h + 0.007000000216066837310791015625;
        float param_7 = 0.001000000047497451305389404296875;
        float edge = fast::max(layerLine(param_4, param_5), layerLine(param_6, param_7));
        cloth = mix(cloth, float3(0.75, 0.2800000011920928955078125, 0.100000001490116119384765625), float3(fast::max(edge, fast::max(toe, heel))));
    }
    else
    {
        if (style == 2)
        {
            float param_8 = 6.0 * u;
            float param_9 = 1.0;
            float param_10 = h;
            float param_11 = 0.041000001132488250732421875;
            float squares = layerRib(param_8, param_9) * layerRib(param_10, param_11);
            float checks = smoothstep(-0.1500000059604644775390625, 0.1500000059604644775390625, squares) * smoothstep(-0.1270000040531158447265625, -0.12399999797344207763671875, h);
            cloth = mix(cloth, yarn, float3(0.910000026226043701171875 * checks));
            cloth = mix(cloth, ink, float3(fast::max(cuff, toe)));
            float param_12 = h - 0.007000000216066837310791015625;
            float param_13 = 0.00200000009499490261077880859375;
            cloth = mix(cloth, float3(0.89999997615814208984375, 0.100000001490116119384765625, 0.300000011920928955078125), float3(fast::max(layerLine(param_12, param_13), heel)));
        }
        else
        {
            if (style == 3)
            {
                float param_14 = abs((h + 0.0570000000298023223876953125) + (0.085000000894069671630859375 * abs(u))) - 0.010999999940395355224609375;
                float param_15 = 0.0030000000260770320892333984375;
                float tape = layerLine(param_14, param_15);
                float param_16 = (uv.x + (0.430000007152557373046875 * h)) + 0.02500000037252902984619140625;
                float param_17 = 0.0130000002682209014892578125;
                float arch = layerLine(param_16, param_17);
                cloth = mix(cloth, ink, float3(fast::max(arch, fast::max(heel, cuff))));
                float param_18 = h - 0.014999999664723873138427734375;
                float param_19 = 0.00179999996908009052276611328125;
                cloth = mix(cloth, float3(0.680000007152557373046875, 1.0, 0.189999997615814208984375), float3(fast::max(fast::max(tape, toe), layerLine(param_18, param_19))));
            }
            else
            {
                float2 p = float2(5.0 * u, 13.0 * h);
                float diamond = dot(abs(fract(p) - float2(0.5)), float2(1.0));
                float w = fast::max(0.02199999988079071044921875, 0.60000002384185791015625 * ((0.796000003814697265625 * length(fwidth(fast::normalize(radial)))) + (13.0 * fwidth(h))));
                float pin = fast::min(abs(fract(p.x + p.y) - 0.5), abs(fract(p.x - p.y) - 0.5));
                float line = smoothstep(-w, w, pin + 0.02300000004470348358154296875) - smoothstep(-w, w, pin - 0.02300000004470348358154296875);
                float fill = 1.0 - smoothstep(0.4550000131130218505859375 - w, 0.4550000131130218505859375 + w, diamond);
                float3 plaid = mix(cloth, float3(0.180000007152557373046875, 0.560000002384185791015625, 0.5299999713897705078125), float3(fill));
                plaid = mix(plaid, yarn, float3(0.86000001430511474609375 * line));
                cloth = mix(cloth, plaid, float3(smoothstep(-0.12600000202655792236328125, -0.119999997317790985107421875, h) * (1.0 - cuff)));
                float param_20 = h - 0.004999999888241291046142578125;
                float param_21 = 0.00150000001303851604461669921875;
                cloth = mix(cloth, float3(0.709999978542327880859375, 0.449999988079071044921875, 0.189999997615814208984375), float3(fast::max(fast::max(toe, heel), layerLine(param_20, param_21))));
            }
        }
    }
    float param_22 = 44.0 * u;
    float param_23 = 1.0;
    float param_24 = uv.x + 0.01899999938905239105224609375;
    float param_25 = 0.001000000047497451305389404296875;
    return cloth * ((1.0 + ((0.10999999940395355224609375 * cuff) * layerRib(param_22, param_23))) - (0.20000000298023223876953125 * layerLine(param_24, param_25)));
}

static inline __attribute__((always_inline))
float3 shirtPrint(thread const float3& fabric, thread const int& index, thread const bool& second, thread const bool& crop, constant Draw& _2319, thread float3& rest, texture2d<float> texture0, sampler texture0Smplr)
{
    float _4539;
    if (crop)
    {
        _4539 = second ? 1.21800005435943603515625 : 1.31700003147125244140625;
    }
    else
    {
        _4539 = second ? 1.17200005054473876953125 : 1.269999980926513671875;
    }
    float middle = _4539;
    float _4554;
    if (crop)
    {
        _4554 = 0.12600000202655792236328125;
    }
    else
    {
        _4554 = second ? 0.21400000154972076416015625 : 0.236000001430511474609375;
    }
    float width = _4554;
    float2 p = float2(-rest.x, middle - rest.y) / float2(width);
    float2 du = dfdx(p);
    float2 dv = dfdy(p);
    bool _4584 = rest.z >= (-0.0199999995529651641845703125);
    bool _4596;
    if (!_4584)
    {
        _4596 = fast::max(abs(p.x), abs(p.y)) > 0.5;
    }
    else
    {
        _4596 = _4584;
    }
    if (_4596)
    {
        return fabric;
    }
    float2 center = (float2(float(spvSMod(index, 8)), float((index / 8) + 5)) * 256.0) + float2(128.0);
    float2 coord = (center + (p * 192.0)) / float2(2048.0, 4096.0);
    float2 span = float2(0.09375, 0.046875);
    float3 ink = texture0.sample(texture0Smplr, coord, gradient2d(span * du, span * dv)).xyz;
    float fade = 1.0 - smoothstep(0.100000001490116119384765625, 0.23999999463558197021484375, fast::max(length(du), length(dv)));
    bool pale = dot(_2319.colDiffuse.xyz, float3(0.2599999904632568359375, 0.62999999523162841796875, 0.10999999940395355224609375)) > 0.519999980926513671875;
    float3 paper = select(float3(0.97500002384185791015625, 0.9409999847412109375, 0.84700000286102294921875), float3(0.104999996721744537353515625, 0.17000000178813934326171875, 0.25499999523162841796875), bool3(pale));
    float3 gold = select(float3(0.980000019073486328125, 0.689999997615814208984375, 0.2899999916553497314453125), float3(0.829999983310699462890625, 0.36000001430511474609375, 0.14000000059604644775390625), bool3(pale));
    float3 edge = select(float3(0.078000001609325408935546875, 0.12899999320507049560546875, 0.21199999749660491943359375), float3(0.412000000476837158203125, 0.72500002384185791015625, 0.717999994754791259765625), bool3(pale));
    float cover = dot(ink, float3(1.0));
    float3 paint = ((paper * ink.x) + (gold * ink.y)) + (edge * ink.z);
    return (fabric * (1.0 - (fast::min(cover, 1.0) * fade))) + (paint * (fade / fast::max(1.0, cover)));
}

static inline __attribute__((always_inline))
float3 sequins(thread const float3& base, thread const float2& panel, thread const float& gradient, thread float3& offset, thread float3& normal)
{
    float2 grid = panel * float2(65.0, 76.0);
    float span = length(fwidth(grid));
    grid.x += (mod(floor(grid.y), 2.0) * 0.5);
    float2 p = fract(grid) - float2(0.5);
    float variation = fract(dot(floor(grid), float2(0.754880011081695556640625, 0.569840013980865478515625)));
    float angle = fast::clamp(gradient + ((variation - 0.5) * 0.04500000178813934326171875), 0.0, 1.0) * 5.849999904632568359375;
    float3 pearl = float3(0.61000001430511474609375) + (cos(float3(angle) - float3(0.0, 2.094399929046630859375, 4.18879985809326171875)) * 0.38999998569488525390625);
    float edge = fast::clamp(span * 0.37999999523162841796875, 0.02500000037252902984619140625, 0.300000011920928955078125);
    float disc = 1.0 - smoothstep(0.4799999892711639404296875 - edge, 0.4799999892711639404296875 + edge, length(p));
    float focus = 1.0 - smoothstep(0.23000000417232513427734375, 0.87999999523162841796875, span);
    float spec = dot(fast::normalize(normal), -fast::normalize(offset)) + (0.60000002384185791015625 * (variation - 0.5));
    float highlight = smoothstep(0.87999999523162841796875, 1.10000002384185791015625, spec) * (1.0 - smoothstep(0.039999999105930328369140625, 0.37999999523162841796875, abs(p.y + 0.189999997615814208984375)));
    float3 thread0 = mix(base, pearl, float3(0.790000021457672119140625)) + (((float3(0.61000001430511474609375 * highlight) + float3(0.1500000059604644775390625 * variation)) - float3(0.07500000298023223876953125)) * focus);
    return fast::clamp(mix(base, thread0, float3(mix(0.63999998569488525390625, disc, focus))), float3(0.0), float3(1.0));
}

static inline __attribute__((always_inline))
float3 satinFinish(thread const float3& cloth, thread const float3& n, thread const float3& v, constant Frame& _741, thread float3& offset, thread float2& uv)
{
    float3 weft = (dfdy(offset) * dfdx(uv.y)) - (dfdx(offset) * dfdy(uv.y));
    float3 across = weft - (n * dot(n, weft));
    float3 _4097;
    if (_741.pass >= 2)
    {
        _4097 = float3(0.514933288097381591796875, 0.617919921875, -0.59415376186370849609375);
    }
    else
    {
        _4097 = float3(_741.sun);
    }
    float3 key = _4097;
    float3 h = fast::normalize(key + v);
    float slope = dot(h, across);
    float band = exp((((-34.0) * slope) * slope) / fast::max(dot(across, across), 1.0000000458137049657431332655433e-18));
    float specular = fast::max(dot(n, h), 0.0);
    float reflection = (0.23999999463558197021484375 * powr(specular, 19.0)) + ((0.2700000107288360595703125 * powr(specular, 6.0)) * band);
    float edge = 1.0 - fast::clamp(dot(n, v), 0.0, 1.0);
    return mix(cloth * 0.87000000476837158203125, float3(1.0, 0.980000019073486328125, 0.949999988079071044921875), float3(reflection + ((0.20999999344348907470703125 * edge) * edge)));
}

static inline __attribute__((always_inline))
float3 floralLace(thread const float3& cloth, thread float2& uv, texture2d<float> texture0, sampler texture0Smplr)
{
    float2 p = ((float2x2(float2(0.910000026226043701171875, 0.4149999916553497314453125), float2(-0.4149999916553497314453125, 0.910000026226043701171875)) * uv) * 12.19999980926513671875) + float2(0.25);
    p += (sin(p.yx * 3.1400001049041748046875) * 0.07500000298023223876953125);
    float4 param = float4(1152.0, 128.0, 256.0, 6.0);
    float2 param_1 = p;
    float2 param_2 = dfdx(p);
    float2 param_3 = dfdy(p);
    float3 rose = fabricMask(texture0, texture0Smplr, param, param_1, param_2, param_3);
    float2 vine = uv * float2(-8.0, 7.5);
    float4 param_4 = float4(1152.0, 384.0, 256.0, 6.0);
    float2 param_5 = vine;
    float2 param_6 = dfdx(vine);
    float2 param_7 = dfdy(vine);
    float3 leaf = fabricMask(texture0, texture0Smplr, param_4, param_5, param_6, param_7);
    float2 mesh = float2(uv.x + uv.y, uv.x - uv.y) * 249.0;
    float2 thread0 = abs(fract(mesh) - float2(0.5));
    float2 pixel = fwidth(mesh);
    float threshold = 0.1550000011920928955078125 + (0.3549999892711639404296875 * smoothstep(0.319999992847442626953125, 0.89999997615814208984375, fast::max(pixel.x, pixel.y)));
    float stitch = fast::max(rose.x + rose.y, 0.4600000083446502685546875 * (leaf.x + leaf.y));
    bool _4270 = stitch < 0.14000000059604644775390625;
    bool _4280;
    if (_4270)
    {
        _4280 = fast::min(thread0.x, thread0.y) > threshold;
    }
    else
    {
        _4280 = _4270;
    }
    if (_4280)
    {
        discard_fragment();
    }
    float3 yarn = mix(cloth, float3(1.0, 0.9700000286102294921875, 0.910000026226043701171875), float3(0.119999997317790985107421875));
    float relief = (0.800000011920928955078125 + (0.2599999904632568359375 * smoothstep(0.039999999105930328369140625, 0.4600000083446502685546875, stitch))) + (0.2199999988079071044921875 * (rose.z - 0.5));
    return mix(cloth * 0.730000019073486328125, yarn * relief, float3(smoothstep(0.014999999664723873138427734375, 0.2199999988079071044921875, stitch)));
}

static inline __attribute__((always_inline))
float3 velvetFinish(thread const float3& cloth, thread const float& facing)
{
    float edge = 1.0 - facing;
    float3 nap = (cloth * 0.4600000083446502685546875) + float3(0.14000000059604644775390625, 0.119999997317790985107421875, 0.14000000059604644775390625);
    return (cloth * (0.64999997615814208984375 + (0.0900000035762786865234375 * edge))) + ((nap * edge) * edge);
}

static inline __attribute__((always_inline))
float3 fabricFinish(thread const int& finish, thread const int& role, thread const int& id, thread float3& cloth, constant Frame& _741, thread float3& offset, constant Draw& _2319, thread float2& uv, thread float3& normal, texture2d<float> texture0, sampler texture0Smplr, thread bool& gl_FrontFacing)
{
    float3 n = fast::normalize(normal);
    float3 v = -fast::normalize(offset);
    if (!gl_FrontFacing)
    {
        n = -n;
    }
    float facing = fast::clamp(dot(n, v), 0.0, 1.0);
    if (role == 4)
    {
        return mix(float3(0.62000000476837158203125, 0.5099999904632568359375, 0.38999998569488525390625), float3(1.0, 0.9700000286102294921875, 0.87000000476837158203125), float3(facing));
    }
    if (role != 0)
    {
        return mix(_2319.colDiffuse.xyz * 0.819999992847442626953125, cloth, float3(0.2199999988079071044921875));
    }
    if (id == 1)
    {
        cloth = mix(_2319.colDiffuse.xyz, cloth, float3(0.36000001430511474609375));
    }
    if (finish == 1)
    {
        float3 param = cloth;
        float3 param_1 = n;
        float3 param_2 = v;
        return satinFinish(param, param_1, param_2, _741, offset, uv);
    }
    if (finish == 2)
    {
        float3 param_3 = cloth;
        float3 _4406 = floralLace(param_3, uv, texture0, texture0Smplr);
        return _4406;
    }
    float3 param_4 = cloth;
    float param_5 = facing;
    return velvetFinish(param_4, param_5);
}

static inline __attribute__((always_inline))
float3 fabricColor(constant Frame& _741, thread float3& offset, constant Draw& _2319, thread float2& uv, thread float3& rest, thread float2& secondary, thread float3& normal, texture2d<float> texture0, sampler texture0Smplr, thread bool& gl_FrontFacing)
{
    if (_741.pass == 1)
    {
        return float3(1.0);
    }
    int variant = max(0, (int(_2319.detail.w) - 1));
    int panel = (variant >> 13) & 3;
    int _5199;
    if (panel != 0)
    {
        _5199 = 0;
    }
    else
    {
        _5199 = int(round(secondary.x));
    }
    int role = _5199;
    if (role == 6)
    {
        return _2319.colDiffuse.xyz * 0.439999997615814208984375;
    }
    bool _5221 = uv.x < (-0.75);
    bool _5229;
    if (_5221)
    {
        _5229 = (!gl_FrontFacing) || (role == 7);
    }
    else
    {
        _5229 = _5221;
    }
    if (_5229)
    {
        return _2319.colDiffuse.xyz * 0.560000002384185791015625;
    }
    int _5243;
    if ((role >= 1) && (role <= 4))
    {
        _5243 = 128 + role;
    }
    else
    {
        _5243 = 1 + (variant & 127);
    }
    int id = _5243;
    float4 tile = _5425[id - 1];
    float2 radial = float2(rest.x, (rest.z + 0.02500000037252902984619140625) * 1.35000002384185791015625);
    float side = 1.0 - (abs(radial.y) * rsqrt(dot(radial, radial) + 9.9999997473787516355514526367188e-05));
    float along = rest.x * (1.0 + (0.560000002384185791015625 * side));
    if (role == 2)
    {
        along = (rest.x + rest.y) + rest.z;
    }
    float2 at = float2(along, -rest.y) * tile.w;
    if ((id == 113) || (id == 115))
    {
        at.x += 0.5;
    }
    float2 du = dfdx(at);
    float2 dv = dfdy(at);
    float2 across = float2(dfdx(secondary.y), dfdy(secondary.y));
    bool _5508 = role == 3;
    bool _5515;
    if (_5508)
    {
        _5515 = dot(across, across) > 0.0;
    }
    else
    {
        _5515 = _5508;
    }
    if (_5515)
    {
        at.y = 0.9900000095367431640625 - (0.980000019073486328125 * secondary.y);
        du.y = (-0.980000019073486328125) * across.x;
        dv.y = (-0.980000019073486328125) * across.y;
    }
    float4 param = tile;
    float2 param_1 = at;
    float2 param_2 = du;
    float2 param_3 = dv;
    int param_4 = id;
    float3 param_5 = _2319.colDiffuse.xyz;
    float3 param_6 = fabricMask(texture0, texture0Smplr, param, param_1, param_2, param_3);
    float3 fabric = fast::clamp(fabricDye(param_4, param_5, param_6), float3(0.0), float3(1.0));
    if ((role >= 9) && (role <= 13))
    {
        int param_7 = role;
        float3 param_8 = fabric;
        float param_9 = along;
        return shiftPanel(param_7, param_8, param_9, _2319, rest);
    }
    int sock = (variant >> 17) & 7;
    if ((panel == 1) && (sock != 0))
    {
        int param_10 = sock;
        float3 param_11 = fabric;
        bool param_12 = (variant & 32768) != 0;
        float3 _5588 = knitSock(param_10, param_11, param_12, _2319, uv, rest);
        return _5588;
    }
    int decal = (variant >> 7) & 63;
    if (((role == 0) && (decal > 0)) && (decal <= 32))
    {
        float3 param_13 = fabric;
        int param_14 = decal - 1;
        bool param_15 = (variant & 32768) != 0;
        bool param_16 = (variant & 65536) != 0;
        return shirtPrint(param_13, param_14, param_15, param_16, _2319, rest, texture0, texture0Smplr);
    }
    if (panel == 2)
    {
        float param_17 = along;
        float param_18 = 0.0040000001899898052215576171875;
        fabric *= (1.0 + (0.12999999523162841796875 * layerRib(param_17, param_18)));
    }
    if (panel == 3)
    {
        float param_19 = along;
        float param_20 = 0.0057999999262392520904541015625;
        float ribs = layerRib(param_19, param_20);
        float param_21 = along;
        float param_22 = 0.011599999852478504180908203125;
        float trough = layerRib(param_21, param_22);
        fabric *= ((1.0 - (0.086000002920627593994140625 * ribs)) + (0.104999996721744537353515625 * trough));
    }
    if ((uv.x < (-0.75)) && (role == 8))
    {
        float3 n = fast::normalize(normal);
        float3 v = -fast::normalize(offset);
        float3 ray = reflect(-v, n);
        float edge = 1.0 - fast::clamp(dot(n, v), 0.0, 1.0);
        float band = dot(ray, float3(0.819999992847442626953125, 0.14000000059604644775390625, 0.550000011920928955078125));
        float glint = (0.25 / (1.0 + ((26.0 * band) * band))) + (0.319999992847442626953125 / (1.0 + ((188.0 * band) * band)));
        float rim = 0.20000000298023223876953125 * smoothstep(0.87999999523162841796875, 0.99500000476837158203125, abs(dot(ray.xz, float2(0.800000011920928955078125, 0.60000002384185791015625))));
        return mix(fabric * 0.769999980926513671875, float3(0.87000000476837158203125, 0.920000016689300537109375, 1.0), float3((glint + rim) + ((0.2700000107288360595703125 * edge) * edge)));
    }
    if (role == 5)
    {
        float3 param_23 = fabric;
        float2 param_24 = float2(along, -rest.y);
        float param_25 = secondary.y;
        return sequins(param_23, param_24, param_25, offset, normal);
    }
    int finish = (variant >> 20) & 3;
    if (finish != 0)
    {
        int param_26 = finish;
        int param_27 = role;
        int param_28 = id;
        float3 param_29 = fabric;
        float3 _5759 = fabricFinish(param_26, param_27, param_28, param_29, _741, offset, _2319, uv, normal, texture0, texture0Smplr, gl_FrontFacing);
        return _5759;
    }
    return fabric;
}

static inline __attribute__((always_inline))
float3 shoeColor(constant Frame& _741, constant Draw& _2319, thread float2& uv, thread float2& secondary, texture2d<float> texture0, sampler texture0Smplr)
{
    if (_741.pass == 1)
    {
        return float3(1.0);
    }
    int role = int(round(secondary.x));
    float3 dye = _2319.colDiffuse.xyz;
    float3 accent = _2319.detail.xyz;
    float2 weave = uv * 18.0;
    float2 dx = dfdx(weave);
    float2 dy = dfdy(weave);
    if (role == 2)
    {
        return mix(float3(0.082999996840953826904296875, 0.0810000002384185791015625, 0.08900000154972076416015625), dye, float3(0.07999999821186065673828125));
    }
    if (role == 3)
    {
        return mix(accent, float3(0.980000019073486328125, 0.959999978542327880859375, 0.88999998569488525390625), float3(0.63999998569488525390625));
    }
    if (role == 4)
    {
        return float3(0.62999999523162841796875, 0.660000026226043701171875, 0.699999988079071044921875);
    }
    if (role == 5)
    {
        return mix(float3(0.10999999940395355224609375, 0.085000000894069671630859375, 0.075999997556209564208984375), dye, float3(0.20999999344348907470703125));
    }
    if (role == 6)
    {
        return float3(0.910000026226043701171875, 0.88999998569488525390625, 0.839999973773956298828125);
    }
    if (role == 7)
    {
        return float3(0.660000026226043701171875, 0.4199999868869781494140625, 0.2199999988079071044921875);
    }
    if (role == 8)
    {
        return dye * 0.63999998569488525390625;
    }
    if (role == 9)
    {
        return float3(0.910000026226043701171875, 0.680000007152557373046875, 0.2700000107288360595703125);
    }
    float4 param = float4(64.0, 64.0, 128.0, 10.0);
    float2 param_1 = weave;
    float2 param_2 = dx;
    float2 param_3 = dy;
    float grain_1 = fabricMask(texture0, texture0Smplr, param, param_1, param_2, param_3).z - 0.5;
    float cut = _2319.detail.w;
    bool _5874 = (cut <= 6.0) || (cut == 26.0);
    bool _5885;
    if (!_5874)
    {
        _5885 = (cut >= 98.0) && (cut <= 115.0);
    }
    else
    {
        _5885 = _5874;
    }
    bool _5896;
    if (!_5885)
    {
        _5896 = (cut >= 175.0) && (cut <= 179.0);
    }
    else
    {
        _5896 = _5885;
    }
    bool canvas = ((_5896 || (cut == 186.0)) || (cut == 187.0)) || (cut == 192.0);
    float textureStrength = canvas ? 1.14999997615814208984375 : 0.4199999868869781494140625;
    return select(dye, accent, bool3(role == 1)) * (1.0 + (grain_1 * textureStrength));
}

static inline __attribute__((always_inline))
bool hair(constant Draw& _2319)
{
    bool _6079 = _2319.surface == 2;
    bool _6086;
    if (!_6079)
    {
        _6086 = _2319.surface == 8;
    }
    else
    {
        _6086 = _6079;
    }
    return _6086;
}

static inline __attribute__((always_inline))
float linerMask(thread const float& x, thread const float& lid, thread const int& liner, constant Draw& _2319)
{
    float _2441;
    if (liner == 3)
    {
        _2441 = 8.0 * smoothstep(42.0, 53.0, x);
    }
    else
    {
        _2441 = 0.0;
    }
    float wing = _2441;
    float outer = (liner == 3) ? 53.0 : 46.0;
    float side = smoothstep(22.0, 29.0, x) * (1.0 - smoothstep(outer - 4.0, outer, x));
    float width = (liner == 1) ? 1.0 : 1.4500000476837158203125;
    float stretch = 1.0 + ((2.599999904632568359375 * _2319.blend.x) * (1.0 - smoothstep(39.0, 45.0, x)));
    float offset = lid - wing;
    float distanceToLine = abs(fast::max(offset, offset * stretch) - 0.300000011920928955078125);
    return side * (1.0 - smoothstep(width - 0.550000011920928955078125, width + 0.550000011920928955078125, distanceToLine));
}

static inline __attribute__((always_inline))
float3 eyeMakeup(thread float3& base, thread const float2& p, thread const int& shadowIndex, thread const int& liner, thread const float& value, constant Draw& _2319)
{
    float x = p.x - 34.59999847412109375;
    float lid = (834.25 + ((0.0240000002086162567138671875 * x) * x)) - p.y;
    if (shadowIndex > 0)
    {
        float side = smoothstep(18.5, 28.0, p.x) * (1.0 - smoothstep(41.0, 54.0, p.x));
        float shade = smoothstep(-3.2000000476837158203125, 0.0, lid) * (1.0 - smoothstep(1.0, 12.0, lid));
        base = mix(base, _2565[shadowIndex - 1] * value, float3((0.730000019073486328125 * side) * shade));
    }
    if (liner > 0)
    {
        float3 ink = select(float3(0.0419999994337558746337890625, 0.0280000008642673492431640625, 0.0350000001490116119384765625), float3(0.2199999988079071044921875, 0.100000001490116119384765625, 0.064999997615814208984375), bool3(liner == 1));
        float param = p.x;
        float param_1 = lid;
        int param_2 = liner;
        base = mix(base, ink * value, float3(0.930000007152557373046875 * linerMask(param, param_1, param_2, _2319)));
    }
    return base;
}

static inline __attribute__((always_inline))
float lipMask(thread const float2& p, thread float2& secondary)
{
    float bow = 2.5 * (1.0 - smoothstep(0.0, 5.80000019073486328125, p.x));
    float upper = (894.79998779296875 + bow) + ((0.0234999991953372955322265625 * p.x) * p.x);
    float lower = 924.0999755859375 - ((0.026000000536441802978515625 * p.x) * p.x);
    float edge = fast::min(p.y - upper, lower - p.y);
    return smoothstep(-1.39999997615814208984375, 1.7999999523162841796875, edge) * (0.85000002384185791015625 + (0.1500000059604644775390625 * secondary.y));
}

static inline __attribute__((always_inline))
float3 cosmetics(thread float3& base, constant Draw& _2319, thread float2& uv, thread float2& secondary, thread float4& tint)
{
    float2 p = float2(abs(uv.y - 0.51683199405670166015625), uv.x) * 1000.0;
    bool _2629 = p.y < 820.0;
    bool _2637;
    if (!_2629)
    {
        _2637 = p.y > 926.0;
    }
    else
    {
        _2637 = _2629;
    }
    bool _2644;
    if (!_2637)
    {
        _2644 = p.x > 90.0;
    }
    else
    {
        _2644 = _2637;
    }
    if (_2644)
    {
        return base;
    }
    int fields = int(_2319.detail.w) >> 6;
    int lip = fields & 7;
    int blush = (fields >> 6) & 3;
    float value = 0.36000001430511474609375 + (1.059999942779541015625 * dot(base, float3(0.3499999940395355224609375, 0.540000021457672119140625, 0.10999999940395355224609375)));
    if (p.y < 846.0)
    {
        float3 param = base;
        float2 param_1 = p;
        int param_2 = (fields >> 3) & 7;
        int param_3 = fields >> 8;
        float param_4 = value;
        float3 _2689 = eyeMakeup(param, param_1, param_2, param_3, param_4, _2319);
        return _2689;
    }
    bool _2692 = blush > 0;
    bool _2699;
    if (_2692)
    {
        _2699 = p.y < 891.0;
    }
    else
    {
        _2699 = _2692;
    }
    if (_2699)
    {
        float2 cheek = p - float2(49.0, 868.0);
        cheek.y += (0.310000002384185791015625 * cheek.x);
        float falloff = 1.0 - smoothstep(0.0, 1.0, length(cheek / float2(40.0, 21.0)));
        base = mix(base, _2732[blush - 1] * value, float3((0.2199999988079071044921875 * tint.z) * falloff));
    }
    bool _2751 = lip > 0;
    bool _2758;
    if (_2751)
    {
        _2758 = p.y > 892.0;
    }
    else
    {
        _2758 = _2751;
    }
    if (_2758)
    {
        float2 param_5 = p;
        base = mix(base, _2776[lip - 1] * value, float3(0.819999992847442626953125 * lipMask(param_5, secondary)));
    }
    return base;
}

static inline __attribute__((always_inline))
float freckleLayer(thread const float2& p, thread const float& amount)
{
    float footprint = length(fwidth(p));
    float2 cell = floor(p);
    float3 param = float3(cell, 1.0);
    float _3046 = grain(param);
    float3 param_1 = float3(cell, 2.0);
    float _3052 = grain(param_1);
    float2 center = float2(_3046, _3052);
    float2 delta = (fract(p) - float2(0.5)) - ((center - float2(0.5)) * 0.569999992847442626953125);
    float3 param_2 = float3(cell, 3.0);
    float _3073 = grain(param_2);
    float radius = 0.082999996840953826904296875 + (0.125 * _3073);
    float edge = 0.04500000178813934326171875 + (0.37000000476837158203125 * footprint);
    float spot = 1.0 - smoothstep(radius - edge, radius + edge, length(delta));
    float3 param_3 = float3(cell, 4.0);
    float _3098 = grain(param_3);
    float pigment = smoothstep(0.910000026226043701171875, 1.2799999713897705078125, _3098 + (0.1599999964237213134765625 * amount));
    return (spot * pigment) * (1.0 - smoothstep(0.2199999988079071044921875, 0.660000026226043701171875, footprint));
}

static inline __attribute__((always_inline))
float beard(constant Draw& _2319, thread float4& tint)
{
    float _2903;
    if (mod(_2319.detail.w, 8.0) > 0.0)
    {
        _2903 = fast::max(tint.x, tint.y);
    }
    else
    {
        _2903 = 0.0;
    }
    return _2903;
}

static inline __attribute__((always_inline))
float3 stubble(thread const float3& skin, thread const float& density, constant Draw& _2319, thread float2& uv)
{
    float2 p = uv * float2(895.0, 660.0);
    float footprint = length(fwidth(p));
    float fade = 1.0 - smoothstep(0.2599999904632568359375, 1.17999994754791259765625, footprint);
    float2 cell = floor(p);
    float3 param = float3(cell, 0.0);
    float _2939 = grain(param);
    float seed = _2939;
    float3 param_1 = float3(cell, 1.0);
    float _2946 = grain(param_1);
    float3 param_2 = float3(cell, 2.0);
    float _2952 = grain(param_2);
    float2 offset = float2(_2946, _2952) - float2(0.5);
    float2 q = (fract(p) - float2(0.5)) - (offset * float2(0.62000000476837158203125, 0.4600000083446502685546875));
    q.x += ((seed - 0.5) * q.y);
    float width = 0.10999999940395355224609375 + (0.1599999964237213134765625 * footprint);
    float hair_1 = 1.0 - smoothstep(0.119999997317790985107421875 - width, 0.119999997317790985107421875 + width, length(q * float2(1.0, 0.550000011920928955078125)));
    float alpha = (mod(_2319.detail.w, 8.0) == 1.0) ? 0.3300000131130218505859375 : 0.7799999713897705078125;
    float vary = ((seed - 0.5) * hair_1) * fade;
    float coverage = (alpha + ((fade * (hair_1 - 0.100000001490116119384765625)) * 0.589999973773956298828125)) + (0.10999999940395355224609375 * vary);
    float3 tone = _2319.detail.xyz * (0.7799999713897705078125 + (0.62000000476837158203125 * vary));
    return mix(skin, tone, float3(fast::clamp(coverage * density, 0.0, 1.0)));
}

static inline __attribute__((always_inline))
float3 skinColor(thread float3& base, constant Draw& _2319, thread float2& uv, thread float3& rest, thread float2& secondary, thread float4& tint)
{
    float luminance = dot(base, float3(0.2599999904632568359375, 0.62999999523162841796875, 0.10999999940395355224609375));
    base = mix(base, sqrt(base), float3(0.23999999463558197021484375 * (1.0 - smoothstep(0.17000000178813934326171875, 0.5099999904632568359375, luminance))));
    float area = length(fwidth(rest));
    float close = 1.0 - smoothstep(0.00150000001303851604461669921875, 0.004999999888241291046142578125, area);
    float flush = tint.z;
    if (close > 0.0)
    {
        float3 param = rest * 143.0;
        float patches = tissue(param);
        float3 param_1 = rest * 610.0;
        float flecks = tissue(param_1);
        flush += (close * ((patches * 0.5) + (flecks * 0.2599999904632568359375)));
        base *= (1.0 - (close * ((0.0460000000894069671630859375 * flecks) + ((0.07500000298023223876953125 * tint.z) * smoothstep(0.2599999904632568359375, 0.449999988079071044921875, flecks)))));
    }
    base *= (float3(1.0) + (float3(0.0390000008046627044677734375, -0.06599999964237213134765625, -0.061999998986721038818359375) * flush));
    base *= (float3(1.0) + (float3(0.0350000001490116119384765625, -0.064999997615814208984375, -0.0350000001490116119384765625) * secondary.y));
    if (_2319.detail.w >= 64.0)
    {
        float3 param_2 = base;
        float3 _3207 = cosmetics(param_2, _2319, uv, secondary, tint);
        base = _3207;
    }
    float amount = mod(floor(_2319.detail.w / 8.0), 8.0);
    if ((amount > 0.0) && (close > 0.0))
    {
        float cheek = smoothstep(0.063000001013278961181640625, 0.115999996662139892578125, -rest.z) * smoothstep(0.0199999995529651641845703125, 0.790000021457672119140625, tint.z);
        float2 face = rest.xy;
        face.x += ((sign(rest.x) * fast::max(rest.z + 0.12999999523162841796875, 0.0)) * 0.540000021457672119140625);
        float2 param_3 = face * 220.0;
        float param_4 = amount;
        float2 param_5 = face * 353.0;
        float param_6 = amount;
        float spots = freckleLayer(param_3, param_4) + (0.689999997615814208984375 * freckleLayer(param_5, param_6));
        base *= (float3(1.0) - (((float3(0.310000002384185791015625, 0.4600000083446502685546875, 0.5299999713897705078125) * spots) * cheek) * close));
    }
    if (mod(_2319.detail.w, 8.0) > 0.0)
    {
        float3 param_7 = base;
        float param_8 = beard(_2319, tint);
        base = stubble(param_7, param_8, _2319, uv);
    }
    return base;
}

static inline __attribute__((always_inline))
float2 stockingRadial(thread const float3& p, thread const bool& second)
{
    float bend = smoothstep(0.439999997615814208984375, 0.60000002384185791015625, p.y);
    float x = ((0.217999994754791259765625 - (0.100000001490116119384765625 * p.y)) + (0.004999999888241291046142578125 * smoothstep(0.2199999988079071044921875, 0.4000000059604644775390625, p.y))) - (0.0199999995529651641845703125 * bend);
    float z = ((-0.01400000043213367462158203125) + (0.01400000043213367462158203125 * smoothstep(0.10999999940395355224609375, 0.3499999940395355224609375, p.y))) - (0.03599999845027923583984375 * bend);
    if (second)
    {
        x -= (0.010999999940395355224609375 * (1.0 - smoothstep(0.100000001490116119384765625, 0.2700000107288360595703125, p.y)));
        z -= (0.01899999938905239105224609375 + (0.00999999977648258209228515625 * bend));
    }
    float2 radial = float2(p.x - x, z - p.z);
    return select(radial, float2(0.0, 0.001000000047497451305389404296875), bool2(dot(radial, radial) < 9.9999999747524270787835121154785e-07));
}

static inline __attribute__((always_inline))
float stockingWidth(thread const float& top, thread const int& finish)
{
    return fast::min(_9462[finish - 1], 0.0280000008642673492431640625 + (fast::max(top - 0.14200000464916229248046875, 0.0) * 0.550000011920928955078125));
}

static inline __attribute__((always_inline))
float2 stockingScallop(thread const int& finish, thread const float& u)
{
    if (finish == 10)
    {
        return float2(0.0024999999441206455230712890625 * (1.0 + cos(201.0619354248046875 * u)), 32.0);
    }
    if (((finish == 7) || (finish == 11)) || (finish == 15))
    {
        return float2(0.006000000052154064178466796875 * (1.0 + cos(75.39821624755859375 * u)), 12.0);
    }
    if (finish == 14)
    {
        return float2(0.0089999996125698089599609375 * (1.0 + cos(50.26548004150390625 * u)), 8.0);
    }
    return float2(0.0);
}

static inline __attribute__((always_inline))
float stockingOpening(thread const int& cut, thread const float3& p, thread const bool& second, thread const float& u)
{
    if (cut == 32)
    {
        return (p.y - 0.157000005245208740234375) - (0.01600000075995922088623046875 * cos(6.283185482025146484375 * u));
    }
    if (cut == 33)
    {
        float arch = (p.z + (second ? 0.10300000011920928955078125 : 0.082999996840953826904296875)) - (0.4199999868869781494140625 * p.y);
        return fast::max(p.y - 0.12600000202655792236328125, 0.0240000002086162567138671875 - abs(arch));
    }
    if (cut == 35)
    {
        float2 rear = float2(0.4199999868869781494140625 * (0.5 - abs(u)), p.y - 0.538999974727630615234375);
        return fast::min(p.y - 0.425000011920928955078125, length(rear) - 0.037000000476837158203125);
    }
    return 1.0;
}

static inline __attribute__((always_inline))
float stockingLine(thread const float& d, thread const float& halfWidth, thread const float& pixel)
{
    float w = fast::max(9.9999997473787516355514526367188e-06, 0.64999997615814208984375 * pixel);
    return smoothstep(-w, w, d + halfWidth) - smoothstep(-w, w, d - halfWidth);
}

static inline __attribute__((always_inline))
float stockingFoot(thread const float& across, thread const bool& second, thread float3& rest)
{
    float toe = ((-rest.z) - (second ? 0.14699999988079071044921875 : 0.15800000727176666259765625)) - (0.2199999988079071044921875 * across);
    float heel = (rest.z - (0.4199999868869781494140625 * rest.y)) + (second ? 0.026000000536441802978515625 : 0.00200000009499490261077880859375);
    float edge = fast::max(toe, heel);
    float pixel = fast::max(9.9999997473787516355514526367188e-05, fwidth(edge));
    float cap = smoothstep(-pixel, pixel, edge);
    float param = edge;
    float param_1 = 0.0013999999500811100006103515625;
    float param_2 = pixel;
    return (1.0 - (0.2199999988079071044921875 * cap)) - (0.189999997615814208984375 * stockingLine(param, param_1, param_2));
}

static inline __attribute__((always_inline))
float stockingStripe(thread const float& phase, thread const float& halfWidth, thread const float& pixel)
{
    float param = fract(phase + 0.5) - 0.5;
    float param_1 = halfWidth;
    float param_2 = pixel;
    float stripe = stockingLine(param, param_1, param_2);
    return mix(stripe, 2.0 * halfWidth, smoothstep(0.25, 0.7200000286102294921875, pixel));
}

static inline __attribute__((always_inline))
float stockingDensity(thread const int& weave, thread const float2& at, thread const float2& pixel)
{
    if (weave == 2)
    {
        return 0.430000007152557373046875;
    }
    if (weave == 3)
    {
        return 0.20999999344348907470703125;
    }
    if ((weave != 4) && (weave != 5))
    {
        return 1.0;
    }
    float2 count = select(float2(12.0, 26.0), float2(32.0, 72.0), bool2(weave == 4));
    float size = (weave == 4) ? 0.079000003635883331298828125 : 0.0500000007450580596923828125;
    float2 q = count * at;
    float w = dot(count, pixel);
    float param = q.x + q.y;
    float param_1 = size;
    float param_2 = w;
    float a = stockingStripe(param, param_1, param_2);
    float param_3 = q.x - q.y;
    float param_4 = size;
    float param_5 = w;
    float b = stockingStripe(param_3, param_4, param_5);
    return a + ((1.0 - a) * b);
}

static inline __attribute__((always_inline))
float stockingWeb(thread const float2& q, thread const float& pixel)
{
    float a = fast::max(abs(q.x), abs(q.y));
    float b = fast::min(abs(q.x), abs(q.y));
    float param = fast::min(b, 0.7070000171661376953125 * (a - b));
    float param_1 = 0.010999999940395355224609375;
    float param_2 = pixel;
    float spokes = stockingLine(param, param_1, param_2);
    float arc = a + (((0.839999973773956298828125 * b) * (a - b)) / fast::max(a, 0.001000000047497451305389404296875));
    float param_3 = 4.80000019073486328125 * arc;
    float param_4 = 0.05099999904632568359375;
    float param_5 = 4.80000019073486328125 * pixel;
    return fast::max(spokes, stockingStripe(param_3, param_4, param_5));
}

static inline __attribute__((always_inline))
float stockingBat(thread const float2& q, thread const float& pixel)
{
    float x = abs(q.x);
    float upper = fast::max(0.054999999701976776123046875 + (0.166999995708465576171875 * smoothstep(0.0599999986588954925537109375, 0.430000007152557373046875, x)), 0.1640000045299530029296875 - (1.9700000286102294921875 * abs(x - 0.048000000417232513427734375)));
    float lower = ((-0.1940000057220458984375) + (0.430000007152557373046875 * x)) + (0.097999997437000274658203125 * abs(sin(22.0 * x)));
    lower = mix(lower, 0.23499999940395355224609375, smoothstep(0.3400000035762786865234375, 0.449999988079071044921875, x));
    float d = fast::max(fast::max(lower - q.y, q.y - upper), x - 0.439999997615814208984375);
    return 1.0 - smoothstep(-pixel, pixel, d);
}

static inline __attribute__((always_inline))
float stockingArch(thread const float2& q, thread const float& pixel)
{
    float x = abs(q.x);
    float y = fast::max(q.y + 0.10999999940395355224609375, 0.0);
    float arch = abs(length(float2(x + 0.20000000298023223876953125, y)) - 0.60000002384185791015625);
    float inner = abs(length(float2(abs(x - 0.180000007152557373046875) + 0.119999997317790985107421875, y)) - 0.300000011920928955078125);
    float rose = abs(length(q - float2(0.0, 0.254000008106231689453125)) - 0.082999996840953826904296875);
    float sill = fast::max(abs(q.y + 0.444999992847442626953125), x - 0.4000000059604644775390625);
    float param = fast::min(fast::min(arch, inner), fast::min(sill, rose));
    float param_1 = 0.0170000009238719940185546875;
    float param_2 = pixel;
    return stockingLine(param, param_1, param_2);
}

static inline __attribute__((always_inline))
float stockingMoon(thread const float2& q, thread const float& row, thread const float& pixel)
{
    float phase = mod(row, 3.0) - 1.0;
    float disc = length(q) - 0.24500000476837158203125;
    if (phase != 0.0)
    {
        disc = fast::max(disc, 0.22100000083446502685546875 - length(q - float2(0.12399999797344207763671875 * phase, 0.0350000001490116119384765625)));
    }
    float2 s = abs(fract(q + float2(0.14000000059604644775390625, 0.189999997615814208984375)) - float2(0.5));
    float star = ((0.4199999868869781494140625 * (s.x + s.y)) + (1.62000000476837158203125 * fast::min(s.x, s.y))) - 0.0599999986588954925537109375;
    return 1.0 - smoothstep(-pixel, pixel, fast::min(disc, star));
}

static inline __attribute__((always_inline))
float stockingGoth(thread const int& pattern, thread const float2& at, thread const float2& pixel)
{
    float2 repeat = select(float2(4.0, 10.0), float2(5.0, 15.0), bool2(pattern == 14));
    float2 tile = (at * repeat) + float2(0.5, 0.0);
    if (pattern == 14)
    {
        tile.x += (0.5 * floor(tile.y));
    }
    float2 q = fract(tile) - float2(0.5);
    float w = fast::max(repeat.x * pixel.x, repeat.y * pixel.y);
    float motif;
    if (pattern == 13)
    {
        float2 param = q;
        float param_1 = w;
        motif = stockingWeb(param, param_1);
    }
    else
    {
        if (pattern == 14)
        {
            float2 param_2 = q;
            float param_3 = w;
            motif = stockingBat(param_2, param_3);
        }
        else
        {
            if (pattern == 15)
            {
                float2 param_4 = q;
                float param_5 = w;
                motif = stockingArch(param_4, param_5);
            }
            else
            {
                float2 param_6 = q;
                float param_7 = floor(tile.y);
                float param_8 = w;
                motif = stockingMoon(param_6, param_7, param_8);
            }
        }
    }
    return mix(motif, 0.1599999964237213134765625, smoothstep(0.14000000059604644775390625, 0.4799999892711639404296875, w));
}

static inline __attribute__((always_inline))
float stockingFlower(thread const float2& p, thread const float& pixel)
{
    float2 q = abs(p);
    float axis = fast::max(q.y, dot(q, float2(0.866025388240814208984375, 0.5)));
    float petal = (dot(q, q) - (axis * axis)) + ((0.25 * (axis - 0.1599999964237213134765625)) * (axis - 0.1599999964237213134765625));
    return 1.0 - smoothstep(0.004999999888241291046142578125 - (0.0900000035762786865234375 * pixel), 0.004999999888241291046142578125 + (0.0900000035762786865234375 * pixel), petal);
}

static inline __attribute__((always_inline))
float3 stockingLace(thread const float3& dye, thread const float3& yarn, thread const float2& p, thread const float& pixel)
{
    float param = 3.0 * (p.x + p.y);
    float param_1 = 0.054999999701976776123046875;
    float param_2 = 3.0 * pixel;
    float param_3 = 3.0 * (p.x - p.y);
    float param_4 = 0.054999999701976776123046875;
    float param_5 = 3.0 * pixel;
    float net = fast::max(stockingStripe(param, param_1, param_2), stockingStripe(param_3, param_4, param_5));
    float2 q = fract(p) - float2(0.5);
    float2 param_6 = q;
    float param_7 = pixel;
    float flower = stockingFlower(param_6, param_7);
    float angle = precise::atan2(q.x, fast::max(abs(q.y), 9.9999997473787516355514526367188e-06));
    float param_8 = (length(q) - 0.3400000035762786865234375) - (0.041000001132488250732421875 * cos(6.0 * angle));
    float param_9 = 0.02099999971687793731689453125;
    float param_10 = pixel;
    float loop = stockingLine(param_8, param_9, param_10);
    float param_11 = length(abs(q) - float2(0.5)) - 0.1019999980926513671875;
    float param_12 = 0.026000000536441802978515625;
    float param_13 = pixel;
    float knot = stockingLine(param_11, param_12, param_13);
    float thread0 = fast::max(flower, fast::max(loop, knot)) * (1.0 - smoothstep(0.1500000059604644775390625, 0.449999988079071044921875, pixel));
    return mix(dye * (0.680000007152557373046875 + (0.3400000035762786865234375 * net)), yarn, float3((0.519999980926513671875 * thread0) + (0.100000001490116119384765625 * net)));
}

static inline __attribute__((always_inline))
float3 stockingPrint(thread const int& pattern, thread float3& dye, thread const float3& yarn, thread const float2& uvLeg, thread const float2& pixel)
{
    float u = uvLeg.x;
    float v = uvLeg.y;
    if (pattern == 1)
    {
        return dye;
    }
    if (pattern == 2)
    {
        float param = 24.0 * u;
        float param_1 = 0.0439999997615814208984375;
        float param_2 = 24.0 * pixel.x;
        return mix(dye, yarn, float3(0.540000021457672119140625 * stockingStripe(param, param_1, param_2)));
    }
    if (pattern == 3)
    {
        float chevron = (61.0 * v) + (1.39999997615814208984375 * abs(fract(12.0 * u) - 0.5));
        float param_3 = chevron;
        float param_4 = 0.23000000417232513427734375;
        float param_5 = (61.0 * pixel.y) + (16.799999237060546875 * pixel.x);
        float weave = stockingStripe(param_3, param_4, param_5);
        return mix(dye * 0.86000001430511474609375, yarn, float3(0.25 * weave));
    }
    if (pattern == 4)
    {
        float param_6 = 12.0 * u;
        float param_7 = 0.068999998271465301513671875;
        float param_8 = 12.0 * pixel.x;
        float chalk = stockingStripe(param_6, param_7, param_8);
        float param_9 = (12.0 * u) + 0.1500000059604644775390625;
        float param_10 = 0.01899999938905239105224609375;
        float param_11 = 12.0 * pixel.x;
        float pin = stockingStripe(param_9, param_10, param_11);
        return mix(dye, yarn, float3((0.4900000095367431640625 * chalk) + (0.3300000131130218505859375 * pin)));
    }
    if (pattern == 5)
    {
        float param_12 = abs(u - 0.25) - 0.02500000037252902984619140625;
        float param_13 = 0.01600000075995922088623046875;
        float param_14 = pixel.x;
        float tape = stockingLine(param_12, param_13, param_14);
        return mix(dye, yarn, float3(0.86000001430511474609375 * tape));
    }
    if (pattern == 6)
    {
        float param_15 = 16.0 * v;
        float param_16 = 0.2150000035762786865234375;
        float param_17 = 16.0 * pixel.y;
        return mix(dye, yarn, float3(0.769999980926513671875 * stockingStripe(param_15, param_16, param_17)));
    }
    if ((pattern == 8) || (pattern == 9))
    {
        float2 q = uvLeg * float2(6.0, 15.0);
        float2 w = pixel * float2(6.0, 15.0);
        float param_18 = q.x;
        float param_19 = 0.23999999463558197021484375;
        float param_20 = w.x;
        float x = stockingStripe(param_18, param_19, param_20);
        float param_21 = q.y;
        float param_22 = 0.23999999463558197021484375;
        float param_23 = w.y;
        float y = stockingStripe(param_21, param_22, param_23);
        if (pattern == 8)
        {
            return mix(dye, yarn, float3(0.38999998569488525390625 * (x + y)));
        }
        float param_24 = q.x + 0.3499999940395355224609375;
        float param_25 = 0.0240000002086162567138671875;
        float param_26 = w.x;
        float param_27 = q.y + 0.3499999940395355224609375;
        float param_28 = 0.0240000002086162567138671875;
        float param_29 = w.y;
        float gold = fast::max(stockingStripe(param_24, param_25, param_26), stockingStripe(param_27, param_28, param_29));
        float param_30 = q.x;
        float param_31 = 0.0439999997615814208984375;
        float param_32 = w.x;
        float param_33 = q.y;
        float param_34 = 0.0439999997615814208984375;
        float param_35 = w.y;
        float _cross = fast::max(stockingStripe(param_30, param_31, param_32), stockingStripe(param_33, param_34, param_35));
        float3 plaid = mix(dye * (1.0 - (0.2700000107288360595703125 * (x + y))), yarn, float3(0.3400000035762786865234375 * _cross));
        return mix(plaid, float3(0.88999998569488525390625, 0.64999997615814208984375, 0.310000002384185791015625), float3(0.62999999523162841796875 * gold));
    }
    float2 q_1 = uvLeg * float2(8.0, 21.0);
    float w_1 = fast::max(8.0 * pixel.x, 21.0 * pixel.y);
    if (pattern == 12)
    {
        float3 param_36 = dye;
        float3 param_37 = yarn;
        float2 param_38 = q_1;
        float param_39 = w_1;
        return stockingLace(param_36, param_37, param_38, param_39);
    }
    if (pattern != 11)
    {
        q_1.x += (0.5 * floor(q_1.y));
    }
    q_1 = fract(q_1) - float2(0.5);
    float fade = 1.0 - smoothstep(0.20000000298023223876953125, 0.519999980926513671875, w_1);
    if (pattern == 7)
    {
        float dotMask = 1.0 - smoothstep(0.1500000059604644775390625 - w_1, 0.1500000059604644775390625 + w_1, length(q_1));
        return mix(dye, yarn, float3(0.7599999904632568359375 * mix(0.071000002324581146240234375, dotMask, fade)));
    }
    if (pattern == 11)
    {
        float param_40 = q_1.x - (0.189999997615814208984375 * cos(q_1.y * 6.283185482025146484375));
        float param_41 = 0.02300000004470348358154296875;
        float param_42 = w_1;
        float stem = stockingLine(param_40, param_41, param_42);
        float2 leaf = float2(q_1.x + 0.119999997317790985107421875, abs(q_1.y) - 0.2199999988079071044921875);
        leaf.y -= (0.4799999892711639404296875 * leaf.x);
        stem = fast::max(stem, 1.0 - smoothstep(0.075999997556209564208984375 - w_1, 0.075999997556209564208984375 + w_1, length(leaf * float2(0.4199999868869781494140625, 1.0))));
        float3 green = select(float3(0.579999983310699462890625, 0.75, 0.4900000095367431640625), float3(0.14000000059604644775390625, 0.3499999940395355224609375, 0.2800000011920928955078125), bool3(yarn.x < 0.5));
        dye = mix(dye, green, float3((0.819999992847442626953125 * stem) * fade));
        q_1 = (q_1 - float2(0.189999997615814208984375, 0.0)) * 1.41999995708465576171875;
        w_1 *= 1.41999995708465576171875;
    }
    float2 param_43 = q_1;
    float param_44 = w_1;
    float3 petals = mix(dye, yarn, float3((0.829999983310699462890625 * stockingFlower(param_43, param_44)) * fade));
    float pollen = 1.0 - smoothstep(0.06800000369548797607421875 - w_1, 0.06800000369548797607421875 + w_1, length(q_1));
    float3 heart = select(float3(0.959999978542327880859375, 0.3499999940395355224609375, 0.319999992847442626953125), float3(1.0, 0.7200000286102294921875, 0.2800000011920928955078125), bool3(dye.x > (dye.z + 0.119999997317790985107421875)));
    return mix(petals, heart, float3(pollen * fade));
}

static inline __attribute__((always_inline))
float3 shinPanel(thread const float3& cloth, thread const float3& yarn, thread const float2& at, thread const float2& pixel)
{
    float width = 0.09700000286102294921875 + (0.054999999701976776123046875 * smoothstep(0.1599999964237213134765625, 0.37999999523162841796875, at.y));
    float edge = fast::max(abs(at.x) - width, 2.2999999523162841796875 * (abs(at.y - 0.2980000078678131103515625) - 0.12600000202655792236328125));
    float w = fast::max(pixel.x, 2.2999999523162841796875 * pixel.y);
    float pad = 1.0 - smoothstep(-w, w, edge);
    float param = at.y * 59.0;
    float param_1 = 0.3400000035762786865234375;
    float param_2 = pixel.y * 59.0;
    float rib = stockingStripe(param, param_1, param_2);
    float3 insert = mix(cloth, yarn, float3(0.2899999916553497314453125 + (0.25 * rib)));
    float param_3 = edge;
    float param_4 = 0.006000000052154064178466796875;
    float param_5 = w;
    float piping = stockingLine(param_3, param_4, param_5);
    return mix(mix(cloth, insert, float3(pad)), float3(0.829999983310699462890625, 0.37000000476837158203125, 0.1500000059604644775390625), float3(piping));
}

static inline __attribute__((always_inline))
float3 punkKnit(thread const float3& cloth, thread const float2& at, thread const float2& pixel, constant Draw& _2319, thread float3& rest)
{
    float row = (at.y * 10.0) + ((rest.x > 0.0) ? 0.5 : 0.0);
    float param = row;
    float param_1 = 0.2199999988079071044921875;
    float param_2 = pixel.y * 10.0;
    float stripe = stockingStripe(param, param_1, param_2);
    float3 yarn = select(float3(0.839999973773956298828125, 0.100000001490116119384765625, 0.2700000107288360595703125), float3(0.100000001490116119384765625, 0.07999999821186065673828125, 0.14000000059604644775390625), bool3(_2319.detail.x > 0.4799999892711639404296875));
    float3 ground = mix(cloth, yarn, float3(stripe * 0.930000007152557373046875));
    float param_3 = at.x - 0.25;
    float param_4 = 0.0379999987781047821044921875;
    float param_5 = pixel.x;
    float tape = stockingLine(param_3, param_4, param_5);
    float zig = abs(fract(27.0 * at.y) - 0.5) - (11.0 * abs(at.x - 0.25));
    float param_6 = zig;
    float param_7 = 0.046999998390674591064453125;
    float param_8 = (27.0 * pixel.y) + (11.0 * pixel.x);
    float stitch = stockingLine(param_6, param_7, param_8);
    return mix(ground, mix(float3(0.093000002205371856689453125, 0.070000000298023223876953125, 0.119999997317790985107421875), float3(1.0, 0.86000001430511474609375, 0.680000007152557373046875), float3(stitch)), float3(tape));
}

static inline __attribute__((always_inline))
float3 clubKnit(thread float3& cloth, thread const float2& at, thread const float2& pixel)
{
    float h = at.y - (0.3400000035762786865234375 * abs(at.x));
    float w = pixel.y + (0.3400000035762786865234375 * pixel.x);
    float param = abs(h - 0.18199999630451202392578125) - 0.00999999977648258209228515625;
    float param_1 = 0.00260000000707805156707763671875;
    float param_2 = w;
    float trim = stockingLine(param, param_1, param_2);
    float param_3 = abs(at.x) - 0.2389999926090240478515625;
    float param_4 = 0.0089999996125698089599609375;
    float param_5 = pixel.x;
    float rail = stockingLine(param_3, param_4, param_5);
    float3 dark = mix(cloth, float3(0.071000002324581146240234375, 0.0460000000894069671630859375, 0.1500000059604644775390625), float3(0.730000019073486328125));
    cloth = mix(cloth, dark, float3(1.0 - smoothstep(0.17000000178813934326171875 - w, 0.17000000178813934326171875 + w, h)));
    return mix(cloth, float3(0.2899999916553497314453125, 0.980000019073486328125, 0.810000002384185791015625), float3(fast::max(rail, trim)));
}

static inline __attribute__((always_inline))
float3 compressionKnit(thread float3& cloth, thread const float3& yarn, thread const float2& at, thread const float2& pixel, thread const float& depth)
{
    float turn = cos(6.283185482025146484375 * at.x);
    float ankle = at.y - (0.02899999916553497314453125 * turn);
    float w = pixel.y + (0.1829999983310699462890625 * pixel.x);
    float param = ankle - 0.12600000202655792236328125;
    float param_1 = 0.02999999932944774627685546875;
    float param_2 = w;
    float support = stockingLine(param, param_1, param_2);
    float param_3 = abs(ankle - 0.12600000202655792236328125) - 0.026000000536441802978515625;
    float param_4 = 0.001599999959580600261688232421875;
    float param_5 = w;
    float seam = stockingLine(param_3, param_4, param_5);
    float panel = smoothstep(0.100000001490116119384765625, 0.25, at.y) * (1.0 - smoothstep(0.37000000476837158203125, 0.439999997615814208984375, at.y));
    float welt = 1.0 - smoothstep(0.0500000007450580596923828125 - pixel.y, 0.0500000007450580596923828125 + pixel.y, depth);
    float warp = (32.0 * at.x) + ((0.75 * panel) * sin(12.5663700103759765625 * at.x));
    float param_6 = warp;
    float param_7 = 0.189999997615814208984375;
    float param_8 = (42.0 * pixel.x) + (12.0 * pixel.y);
    float rib = stockingStripe(param_6, param_7, param_8);
    float param_9 = 118.0 * ankle;
    float param_10 = 0.20999999344348907470703125;
    float param_11 = 118.0 * w;
    float weft = stockingStripe(param_9, param_10, param_11);
    float stitches = mix(rib, weft, support);
    float param_12 = depth - 0.048000000417232513427734375;
    float param_13 = 0.00200000009499490261077880859375;
    float param_14 = pixel.y;
    float edge = stockingLine(param_12, param_13, param_14);
    cloth *= (((0.87999999523162841796875 + (0.2199999988079071044921875 * stitches)) - (0.12999999523162841796875 * welt)) - (0.07999999821186065673828125 * support));
    return mix(cloth, yarn, float3((0.2800000011920928955078125 * fast::max(edge, seam)) + ((0.0599999986588954925537109375 * panel) * rib)));
}

static inline __attribute__((always_inline))
float3 backbordKnit(thread const int& cut, thread const float3& cloth, thread const float3& yarn, thread const float2& at, thread const float2& pixel, thread const float& opening, thread const float& edge)
{
    float u = at.x;
    float y = at.y;
    float param = u * 36.0;
    float param_1 = 0.23999999463558197021484375;
    float param_2 = pixel.x * 36.0;
    float rib = stockingStripe(param, param_1, param_2);
    if (cut == 28)
    {
        float heel = (y - 0.1319999992847442626953125) - (0.041000001132488250732421875 * cos(6.283185482025146484375 * u));
        float param_3 = heel;
        float param_4 = 0.03599999845027923583984375;
        float param_5 = pixel.y + (0.2599999904632568359375 * pixel.x);
        float padding = stockingLine(param_3, param_4, param_5);
        return cloth * ((1.0 - (0.2800000011920928955078125 * padding)) - (0.0900000035762786865234375 * rib));
    }
    if (cut == 29)
    {
        float ankle = y + (0.02999999932944774627685546875 * cos(6.283185482025146484375 * u));
        float param_6 = abs(ankle - 0.17499999701976776123046875) - 0.02199999988079071044921875;
        float param_7 = 0.006000000052154064178466796875;
        float param_8 = pixel.y + (0.189999997615814208984375 * pixel.x);
        float turn = stockingLine(param_6, param_7, param_8);
        return mix(cloth * (0.949999988079071044921875 + (0.0900000035762786865234375 * rib)), yarn, float3(0.62000000476837158203125 * turn));
    }
    if (cut == 30)
    {
        float param_9 = abs(u) - 0.23700000345706939697265625;
        float param_10 = 0.02199999988079071044921875;
        float param_11 = pixel.x;
        float rail = stockingLine(param_9, param_10, param_11);
        float param_12 = y - 0.138999998569488525390625;
        float param_13 = 0.014999999664723873138427734375;
        float param_14 = pixel.y;
        float ankle_1 = stockingLine(param_12, param_13, param_14);
        return mix(cloth * (0.85000002384185791015625 + (0.1500000059604644775390625 * rib)), yarn, float3(0.63999998569488525390625 * fast::max(rail, ankle_1)));
    }
    if (cut == 31)
    {
        float clock = abs(u - 0.25) + (abs(y - 0.323000013828277587890625) * 1.4500000476837158203125);
        float param_15 = clock - 0.0570000000298023223876953125;
        float param_16 = 0.004999999888241291046142578125;
        float param_17 = pixel.x + (1.4500000476837158203125 * pixel.y);
        float stitch = stockingLine(param_15, param_16, param_17);
        return mix(cloth, yarn, float3(0.540000021457672119140625 * stitch));
    }
    if (cut == 34)
    {
        float param_18 = u * 18.0;
        float param_19 = 0.1599999964237213134765625;
        float param_20 = pixel.x * 18.0;
        float fold = stockingStripe(param_18, param_19, param_20);
        return cloth * ((0.839999973773956298828125 + (0.17000000178813934326171875 * fold)) + (0.070000000298023223876953125 * rib));
    }
    float param_21 = opening - 0.010999999940395355224609375;
    float param_22 = 0.010999999940395355224609375;
    float param_23 = edge;
    float binding = stockingLine(param_21, param_22, param_23);
    float param_24 = opening - 0.0170000009238719940185546875;
    float param_25 = 0.001599999959580600261688232421875;
    float param_26 = edge;
    float stitch_1 = stockingLine(param_24, param_25, param_26);
    return mix(cloth * ((1.0 - (0.119999997317790985107421875 * rib)) - (0.2199999988079071044921875 * binding)), yarn, float3(0.64999997615814208984375 * stitch_1));
}

static inline __attribute__((always_inline))
float stockingKnit(thread const float2& at, thread const float2& pixel)
{
    float column = 26.0 * at.x;
    float v = (57.0 * at.y) - (1.2000000476837158203125 * abs(fract(column) - 0.5));
    float param = v;
    float param_1 = 0.23999999463558197021484375;
    float param_2 = (57.0 * pixel.y) + (31.200000762939453125 * pixel.x);
    float stitch = stockingStripe(param, param_1, param_2);
    float param_3 = column;
    float param_4 = 0.100000001490116119384765625;
    float param_5 = 26.0 * pixel.x;
    float channel = stockingStripe(param_3, param_4, param_5);
    return (0.85000002384185791015625 + (0.4099999964237213134765625 * stitch)) - (0.23999999463558197021484375 * channel);
}

static inline __attribute__((always_inline))
float3 stockingBand(thread const int& finish, thread const float3& yarn, thread const float& rib, thread const float& u, thread const float& depth, thread const float& hem, thread const float& width, thread const float2& pixel, constant Draw& _2319)
{
    float v = depth / width;
    float dv = pixel.y / width;
    float3 dye = _2319.detail.xyz;
    float3 band = dye * (0.819999992847442626953125 + (0.20000000298023223876953125 * rib));
    if (finish == 1)
    {
        float param = v - 0.17000000178813934326171875;
        float param_1 = 0.0599999986588954925537109375;
        float param_2 = dv;
        return dye * (0.930000007152557373046875 - (0.25 * stockingLine(param, param_1, param_2)));
    }
    else
    {
        if (finish == 2)
        {
            float param_3 = 42.0 * u;
            float param_4 = 0.20000000298023223876953125;
            float param_5 = 42.0 * pixel.x;
            float ridge = stockingStripe(param_3, param_4, param_5);
            return dye * (0.730000019073486328125 + (0.319999992847442626953125 * ridge));
        }
        else
        {
            if (finish == 3)
            {
                return dye * (0.7400000095367431640625 + (0.3499999940395355224609375 * sin(3.141590118408203125 * fast::clamp(v, 0.0, 1.0))));
            }
            else
            {
                if (finish == 4)
                {
                    float param_6 = abs(v - 0.5) - 0.180000007152557373046875;
                    float param_7 = 0.0949999988079071044921875;
                    float param_8 = dv;
                    return mix(band, yarn, float3(0.910000026226043701171875 * stockingLine(param_6, param_7, param_8)));
                }
                else
                {
                    if (finish == 5)
                    {
                        float param_9 = v - 0.5;
                        float param_10 = 0.14000000059604644775390625;
                        float param_11 = dv;
                        float param_12 = abs(v - 0.5) - 0.310000002384185791015625;
                        float param_13 = 0.0430000014603137969970703125;
                        float param_14 = dv;
                        float stripe = fast::max(stockingLine(param_9, param_10, param_11), stockingLine(param_12, param_13, param_14));
                        return mix(band, yarn, float3(0.86000001430511474609375 * stripe));
                    }
                    else
                    {
                        if (finish == 6)
                        {
                            float param_15 = abs(v - 0.5) - 0.36000001430511474609375;
                            float param_16 = 0.0240000002086162567138671875;
                            float param_17 = dv;
                            return mix(band, yarn, float3(0.5299999713897705078125 * stockingLine(param_15, param_16, param_17)));
                        }
                        else
                        {
                            if ((finish == 7) || (finish == 15))
                            {
                                float2 motif = float2(12.0 * u, (v - 0.119999997317790985107421875) * 2.2999999523162841796875);
                                float3 param_18 = dye;
                                float3 param_19 = yarn;
                                float2 param_20 = motif;
                                float param_21 = fast::max(12.0 * pixel.x, 2.2999999523162841796875 * dv);
                                band = stockingLace(param_18, param_19, param_20, param_21);
                                float param_22 = hem - 0.00200000009499490261077880859375;
                                float param_23 = 0.001599999959580600261688232421875;
                                float param_24 = pixel.y;
                                return mix(band, yarn, float3(0.61000001430511474609375 * stockingLine(param_22, param_23, param_24)));
                            }
                            else
                            {
                                if (finish == 8)
                                {
                                    return dye * (0.810000002384185791015625 + (0.1500000059604644775390625 * rib));
                                }
                                else
                                {
                                    if (finish == 9)
                                    {
                                        float2 stitch = float2(12.0 * u, 1.7999999523162841796875 * v);
                                        float w = (12.0 * pixel.x) + (1.7999999523162841796875 * dv);
                                        float param_25 = stitch.x + stitch.y;
                                        float param_26 = 0.04500000178813934326171875;
                                        float param_27 = w;
                                        float param_28 = stitch.x - stitch.y;
                                        float param_29 = 0.04500000178813934326171875;
                                        float param_30 = w;
                                        float braid = fast::max(stockingStripe(param_25, param_26, param_27), stockingStripe(param_28, param_29, param_30));
                                        float param_31 = abs(v - 0.5) - 0.4199999868869781494140625;
                                        float param_32 = 0.0280000008642673492431640625;
                                        float param_33 = dv;
                                        float border = stockingLine(param_31, param_32, param_33);
                                        return mix(band, yarn, float3(0.63999998569488525390625 * fast::max(braid, border)));
                                    }
                                    else
                                    {
                                        if (finish == 10)
                                        {
                                            float param_34 = length(float2(fract(32.0 * u) - 0.5, (2.0 * v) - 0.60000002384185791015625)) - 0.310000002384185791015625;
                                            float param_35 = 0.078000001609325408935546875;
                                            float param_36 = (32.0 * pixel.x) + (2.0 * dv);
                                            float picot = stockingLine(param_34, param_35, param_36);
                                            return mix(band, yarn, float3(0.75 * picot));
                                        }
                                        else
                                        {
                                            if (finish == 11)
                                            {
                                                float2 q = float2(fract(12.0 * u) - 0.5, v - 0.550000011920928955078125);
                                                float w_1 = fast::max(12.0 * pixel.x, dv);
                                                float2 param_37 = q;
                                                float param_38 = w_1;
                                                float flowers = fast::max(stockingFlower(param_37, param_38), 1.0 - smoothstep(0.0599999986588954925537109375 - w_1, 0.0599999986588954925537109375 + w_1, length(q)));
                                                return mix(band, yarn, float3((0.829999983310699462890625 * flowers) * (1.0 - smoothstep(0.1500000059604644775390625, 0.4799999892711639404296875, w_1))));
                                            }
                                            else
                                            {
                                                if (finish == 12)
                                                {
                                                    float diamond = abs(fract(14.0 * u) - 0.5) + abs(v - 0.5);
                                                    float w_2 = (14.0 * pixel.x) + dv;
                                                    float param_39 = diamond - 0.37000000476837158203125;
                                                    float param_40 = 0.04500000178813934326171875;
                                                    float param_41 = w_2;
                                                    float ink = stockingLine(param_39, param_40, param_41) + (0.4099999964237213134765625 * (1.0 - smoothstep(0.14000000059604644775390625 - w_2, 0.14000000059604644775390625 + w_2, diamond)));
                                                    return mix(band, yarn, float3((0.769999980926513671875 * ink) * (1.0 - smoothstep(0.2199999988079071044921875, 0.62999999523162841796875, w_2))));
                                                }
                                                else
                                                {
                                                    if (finish == 13)
                                                    {
                                                        float param_42 = v - 0.2899999916553497314453125;
                                                        float param_43 = 0.039999999105930328369140625;
                                                        float param_44 = dv + 0.10999999940395355224609375;
                                                        float sheen = stockingLine(param_42, param_43, param_44) + (0.310000002384185791015625 * powr(fast::max(0.0, cos(u * 12.5663700103759765625)), 6.0));
                                                        return mix(dye * 0.819999992847442626953125, float3(1.0), float3(0.4799999892711639404296875 * sheen));
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    float wave = 0.5 + (0.20000000298023223876953125 * cos(50.26548004150390625 * u));
    float param_45 = abs(v - wave) - 0.1270000040531158447265625;
    float param_46 = 0.039999999105930328369140625;
    float param_47 = dv + (10.1000003814697265625 * pixel.x);
    return mix(band, yarn, float3(0.839999973773956298828125 * stockingLine(param_45, param_46, param_47)));
}

static inline __attribute__((always_inline))
float3 stockingStraps(thread const float3& cloth, thread const float& u, thread const float& rise, thread const float2& pixel, thread const float& top, thread float& stockingCover, constant Draw& _2319)
{
    float across = ((0.180000007152557373046875 - abs(u - 0.25)) * 0.4199999868869781494140625) - (0.12999999523162841796875 * rise);
    float width = fast::max(pixel.x * 0.4199999868869781494140625, pixel.y);
    float param = across;
    float param_1 = 0.0089999996125698089599609375;
    float param_2 = width;
    float ribbon = stockingLine(param, param_1, param_2) * smoothstep((-0.01600000075995922088623046875) - width, (-0.01600000075995922088623046875) + width, rise);
    float clip = fast::max(abs(across) - 0.0130000002682209014892578125, abs(rise - 0.001000000047497451305389404296875) - 0.0130000002682209014892578125);
    float buckle = 1.0 - smoothstep(-width, width, clip);
    float param_3 = abs(across) - 0.00650000013411045074462890625;
    float param_4 = 0.0007999999797903001308441162109375;
    float param_5 = width;
    float trim = stockingLine(param_3, param_4, param_5);
    if (top < 0.560000002384185791015625)
    {
        float param_6 = rise - 0.063000001013278961181640625;
        float param_7 = 0.008000000379979610443115234375;
        float param_8 = pixel.y;
        float strap = stockingLine(param_6, param_7, param_8);
        ribbon = fast::max(strap, ribbon * (1.0 - smoothstep(0.063000001013278961181640625 - width, 0.063000001013278961181640625 + width, rise)));
        float param_9 = abs(rise - 0.063000001013278961181640625) - 0.004999999888241291046142578125;
        float param_10 = 0.001000000047497451305389404296875;
        float param_11 = pixel.y;
        trim = mix(trim, stockingLine(param_9, param_10, param_11), strap);
    }
    float3 tape = _2319.detail.xyz * (0.7200000286102294921875 + (0.300000011920928955078125 * trim));
    float param_12 = clip + 0.00200000009499490261077880859375;
    float param_13 = 0.00179999996908009052276611328125;
    float param_14 = width;
    float param_15 = rise - 0.00200000009499490261077880859375;
    float param_16 = 0.00200000009499490261077880859375;
    float param_17 = width;
    float metal = fast::max(stockingLine(param_12, param_13, param_14), stockingLine(param_15, param_16, param_17)) * buckle;
    float cover = fast::max(ribbon, buckle);
    stockingCover = fast::max(stockingCover, cover);
    return mix(mix(cloth, tape, float3(cover)), float3(0.87999999523162841796875, 0.75, 0.5099999904632568359375), float3(metal));
}

static inline __attribute__((always_inline))
float3 stockingColor(thread const float3& skin, thread float& stockingCover, constant Draw& _2319, thread float3& rest, texture2d<float> fabricSheet, sampler fabricSheetSmplr)
{
    int fields = int((-_2319.detail.w) / 64.0);
    int cut = ((fields & 31) + (((fields >> 20) & 1) * 32)) + 1;
    int pattern = (((fields >> 5) & 15) + (((fields >> 17) & 7) * 16)) + 1;
    bool second = (fields & 512) != 0;
    int weave = ((fields >> 10) & 7) + 1;
    int _10877;
    if ((cut == 22) || (cut == 23))
    {
        _10877 = 16;
    }
    else
    {
        _10877 = ((fields >> 13) & 15) + 1;
    }
    int finish = _10877;
    if ((cut >= 24) && (weave != 6))
    {
        weave = 1;
    }
    bool straps = (finish == 8) || (finish == 15);
    float3 p = float3(abs(rest.x), rest.yz) / float3(second ? 0.90299999713897705078125 : 1.0);
    float3 param = p;
    bool param_1 = second;
    float2 radial = stockingRadial(param, param_1);
    float u = precise::atan2(radial.x, radial.y) * 0.15915493667125701904296875;
    float2 pixel = fast::max(float2(9.9999997473787516355514526367188e-06), float2(length(fwidth(fast::normalize(radial))) * 0.15915493667125701904296875, fwidth(p.y)));
    float top = _10967[cut - 2];
    if (cut == 28)
    {
        top += (0.0089999996125698089599609375 * cos(6.283185482025146484375 * u));
    }
    if (cut == 32)
    {
        top -= (0.01200000010430812835693359375 * sin(6.283185482025146484375 * u));
    }
    float _11000;
    if ((cut >= 24) && (finish == 1))
    {
        _11000 = 0.00999999977648258209228515625;
    }
    else
    {
        float param_2 = top;
        int param_3 = finish;
        _11000 = stockingWidth(param_2, param_3);
    }
    float width = _11000;
    float depth = top - p.y;
    if (cut == 2)
    {
        depth -= (0.17000000178813934326171875 * radial.y);
    }
    int param_4 = finish;
    float param_5 = u;
    float2 scallop = stockingScallop(param_4, param_5);
    float fade = 1.0 - smoothstep(0.25, 0.7200000286102294921875, scallop.y * pixel.x);
    float hem = depth - (scallop.x * fade);
    float edge = fast::max(9.9999997473787516355514526367188e-05, 0.64999997615814208984375 * mix(fwidth(depth), fwidth(depth - scallop.x), fade));
    stockingCover = smoothstep(-edge, edge, hem);
    int param_6 = cut;
    float3 param_7 = p;
    bool param_8 = second;
    float param_9 = u;
    float opening = stockingOpening(param_6, param_7, param_8, param_9);
    float openingPixel = fast::max(9.9999997473787516355514526367188e-05, fwidth(opening));
    stockingCover *= smoothstep(-openingPixel, openingPixel, opening);
    float close = 1.0 - smoothstep(0.001000000047497451305389404296875, 0.0040000001899898052215576171875, length(fwidth(rest)));
    float param_10 = p.y;
    float param_11 = 0.0024000001139938831329345703125;
    float knit = layerRib(param_10, param_11);
    float param_12 = radial.x;
    bool param_13 = second;
    float foot = stockingFoot(param_12, param_13, rest);
    if ((stockingCover == 0.0) && (!straps))
    {
        return skin;
    }
    float3 dye = _2319.detail.xyz;
    bool pale = dot(dye, float3(0.2599999904632568359375, 0.62999999523162841796875, 0.10999999940395355224609375)) > 0.519999980926513671875;
    float3 yarn = select(float3(0.97500002384185791015625, 0.9409999847412109375, 0.84700000286102294921875), float3(0.104999996721744537353515625, 0.17000000178813934326171875, 0.25499999523162841796875), bool3(pale));
    float2 at = float2(u, p.y);
    int param_14 = weave;
    float2 param_15 = at;
    float2 param_16 = pixel;
    float density = stockingDensity(param_14, param_15, param_16);
    float3 cloth;
    if (pattern > 16)
    {
        float4 tile = _5425[pattern - 1];
        float2 repeats = float2(fast::max(1.0, round(0.4199999868869781494140625 * tile.w)), tile.w);
        float2 stepSize = pixel * repeats;
        float4 param_17 = tile;
        float2 param_18 = float2(u, -p.y) * repeats;
        float2 param_19 = float2(stepSize.x, 0.0);
        float2 param_20 = float2(0.0, stepSize.y);
        float3 ink = fabricMask(fabricSheet, fabricSheetSmplr, param_17, param_18, param_19, param_20);
        int param_21 = pattern;
        float3 param_22 = dye;
        float3 param_23 = ink;
        cloth = fast::clamp(fabricDye(param_21, param_22, param_23), float3(0.0), float3(1.0));
        bool _11193 = pattern <= 23;
        bool _11202;
        if (!_11193)
        {
            _11202 = (pattern >= 93) && (pattern <= 96);
        }
        else
        {
            _11202 = _11193;
        }
        if (_11202)
        {
            density = mix(density, 1.0, fast::clamp(ink.x + ink.y, 0.0, 1.0));
        }
        else
        {
            bool _11219 = (pattern >= 65) && (pattern <= 72);
            bool _11229;
            if (!_11219)
            {
                _11229 = (pattern >= 89) && (pattern <= 92);
            }
            else
            {
                _11229 = _11219;
            }
            if (_11229)
            {
                density = mix(density, 1.0, ink.x);
            }
        }
    }
    else
    {
        if (pattern >= 13)
        {
            int param_24 = pattern;
            float2 param_25 = at;
            float2 param_26 = pixel;
            float motif = stockingGoth(param_24, param_25, param_26);
            bool sheer = (weave >= 2) && (weave <= 5);
            cloth = mix(dye, yarn, float3(motif * (sheer ? 0.070000000298023223876953125 : 0.689999997615814208984375)));
            density = mix(density, 1.0, motif);
        }
        else
        {
            int param_27 = pattern;
            float3 param_28 = dye;
            float3 param_29 = yarn;
            float2 param_30 = at;
            float2 param_31 = pixel;
            float3 _11277 = stockingPrint(param_27, param_28, param_29, param_30, param_31);
            cloth = _11277;
        }
    }
    if (cut == 24)
    {
        float3 param_32 = cloth;
        float3 param_33 = yarn;
        float2 param_34 = at;
        float2 param_35 = pixel;
        cloth = shinPanel(param_32, param_33, param_34, param_35);
    }
    if (cut == 25)
    {
        float3 param_36 = cloth;
        float2 param_37 = at;
        float2 param_38 = pixel;
        cloth = punkKnit(param_36, param_37, param_38, _2319, rest);
    }
    if (cut == 26)
    {
        float3 param_39 = cloth;
        float2 param_40 = at;
        float2 param_41 = pixel;
        float3 _11313 = clubKnit(param_39, param_40, param_41);
        cloth = _11313;
    }
    if (cut == 27)
    {
        float3 param_42 = cloth;
        float3 param_43 = yarn;
        float2 param_44 = at;
        float2 param_45 = pixel;
        float param_46 = depth;
        float3 _11329 = compressionKnit(param_42, param_43, param_44, param_45, param_46);
        cloth = _11329;
    }
    if (cut >= 28)
    {
        int param_47 = cut;
        float3 param_48 = cloth;
        float3 param_49 = yarn;
        float2 param_50 = at;
        float2 param_51 = pixel;
        float param_52 = opening;
        float param_53 = openingPixel;
        cloth = backbordKnit(param_47, param_48, param_49, param_50, param_51, param_52, param_53);
    }
    if ((weave == 6) || (cut == 25))
    {
        float2 param_54 = at;
        float2 param_55 = pixel;
        cloth *= stockingKnit(param_54, param_55);
    }
    float param_56 = 64.0 * u;
    float param_57 = 0.2199999988079071044921875;
    float param_58 = 64.0 * pixel.x;
    float rib = stockingStripe(param_56, param_57, param_58) - 0.439999997615814208984375;
    float cuff = 0.0;
    if (width > 0.0)
    {
        cuff = 1.0 - smoothstep(width - pixel.y, width + pixel.y, depth);
        if (cuff > 0.0)
        {
            int param_59 = finish;
            float3 param_60 = yarn;
            float param_61 = rib;
            float param_62 = u;
            float param_63 = depth;
            float param_64 = hem;
            float param_65 = width;
            float2 param_66 = pixel;
            float3 band = stockingBand(param_59, param_60, param_61, param_62, param_63, param_64, param_65, param_66, _2319);
            cloth = mix(cloth, band, float3(cuff));
            float param_67 = (depth - width) + 0.0030000000260770320892333984375;
            float param_68 = 0.0010999999940395355224609375;
            float param_69 = pixel.y;
            cloth *= (1.0 - (0.23000000417232513427734375 * stockingLine(param_67, param_68, param_69)));
        }
    }
    float shaft = smoothstep(0.05200000107288360595703125, 0.104999996721744537353515625, p.y);
    stockingCover *= mix(1.0, density, shaft * (1.0 - cuff));
    if (straps)
    {
        float3 param_70 = cloth;
        float param_71 = u;
        float param_72 = -depth;
        float2 param_73 = pixel;
        float param_74 = top;
        float3 _11458 = stockingStraps(param_70, param_71, param_72, param_73, param_74, stockingCover, _2319);
        cloth = _11458;
    }
    if (stockingCover == 0.0)
    {
        return skin;
    }
    cloth = mix(dye, cloth, float3(shaft));
    float _11473;
    if (close > 0.0)
    {
        float3 param_75 = rest * 770.0;
        _11473 = tissue(param_75) * close;
    }
    else
    {
        _11473 = 0.0;
    }
    float fibre = _11473;
    cloth *= (foot * ((1.0 + (0.1599999964237213134765625 * fibre)) + (0.032999999821186065673828125 * knit)));
    return mix(skin, cloth, float3(stockingCover));
}

static inline __attribute__((always_inline))
float3 lashColor(thread const float& alpha, thread float& opacity, constant Draw& _2319, thread float2& uv, thread float3& rest)
{
    if (_2319.detail.w == 0.0)
    {
        opacity = alpha * 0.579999983310699462890625;
        return float3(0.104999996721744537353515625, 0.063000001013278961181640625, 0.05099999904632568359375);
    }
    bool upper = uv.y < ((rest.x < 0.0) ? 0.63999998569488525390625 : 0.4000000059604644775390625);
    float _2350;
    if (_2319.detail.w == 1.0)
    {
        _2350 = 1.059999942779541015625;
    }
    else
    {
        _2350 = (_2319.detail.w == 2.0) ? 1.42999994754791259765625 : 1.12999999523162841796875;
    }
    float coat = _2350;
    opacity = fast::min(0.910000026226043701171875, alpha * (upper ? coat : 0.709999978542327880859375));
    return select(float3(0.04500000178813934326171875, 0.0320000015199184417724609375, 0.032999999821186065673828125), float3(0.05900000035762786865234375, 0.034000001847743988037109375, 0.026000000536441802978515625), bool3(_2319.detail.w == 1.0));
}

static inline __attribute__((always_inline))
float fiberNoise(thread const float& x)
{
    float width = fwidth(x);
    float3 seed = float3(floor(x), 1.0, 0.5);
    float3 param = seed;
    float _6099 = grain(param);
    float3 param_1 = seed + float3(1.0, 0.0, 0.0);
    float _6103 = grain(param_1);
    float value = mix(_6099, _6103, smoothstep(0.0, 1.0, fract(x)));
    return (value - 0.5) * (1.0 - smoothstep(0.449999988079071044921875, 1.7000000476837158203125, width));
}

static inline __attribute__((always_inline))
float3 hairColor(thread const float4& texel, thread float& opacity, constant Draw& _2319, thread float2& uv, thread float3& rest, thread float2& secondary, texture2d<float> texture0, sampler texture0Smplr)
{
    bool _6119 = _2319.surface == 2;
    bool _6125;
    if (_6119)
    {
        _6125 = texel.w < 0.730000019073486328125;
    }
    else
    {
        _6125 = _6119;
    }
    if (_6125)
    {
        discard_fragment();
    }
    bool _6131 = _2319.surface == 8;
    bool _6137;
    if (_6131)
    {
        _6137 = texel.w >= 0.730000019073486328125;
    }
    else
    {
        _6137 = _6131;
    }
    if (_6137)
    {
        discard_fragment();
    }
    float _6144;
    if (_2319.surface == 2)
    {
        _6144 = 1.0;
    }
    else
    {
        _6144 = smoothstep(0.0199999995529651641845703125, 0.730000019073486328125, texel.w);
    }
    opacity = _6144;
    float strand = dot(texel.xyz, float3(0.25, 0.62000000476837158203125, 0.12999999523162841796875));
    float4 smoothSample = texture0.sample(texture0Smplr, uv, bias(1.7999999523162841796875));
    float average = dot(smoothSample.xyz, float3(0.25, 0.62000000476837158203125, 0.12999999523162841796875));
    float coverage = smoothstep(0.699999988079071044921875, 0.99800002574920654296875, texel.w);
    float contrast = (coverage * (strand - average)) / fast::max(0.07500000298023223876953125, average);
    float exposure = (average + 0.017999999225139617919921875) / (_2319.detail.w + 0.017999999225139617919921875);
    float value = mix(0.87999999523162841796875, 0.670000016689300537109375 + (0.3300000131130218505859375 * fast::min(1.64999997615814208984375, exposure)), coverage);
    if (all(secondary == float2(0.0)))
    {
        float3 param = rest * 245.0;
        float3 param_1 = rest * 632.0;
        float curl = tissue(param) + (0.660000026226043701171875 * tissue(param_1));
        return _2319.colDiffuse.xyz * ((0.62999999523162841796875 + (0.2199999988079071044921875 * value)) + (0.7799999713897705078125 * curl));
    }
    float path = secondary.x + (0.00022000000171829015016555786132812 * sin((secondary.y * 103.0) + (secondary.x * 139.0)));
    float param_2 = path * 460.0;
    float param_3 = path * 1285.0;
    float fibers = (0.2199999988079071044921875 * fiberNoise(param_2)) + (0.38999998569488525390625 * fiberNoise(param_3));
    float light = 0.23999999463558197021484375 + ((0.86000001430511474609375 * value) / (1.0 + (value * 0.319999992847442626953125)));
    return (_2319.colDiffuse.xyz * light) * ((1.0 + (0.36000001430511474609375 * fast::clamp(contrast, -0.550000011920928955078125, 0.550000011920928955078125))) + fibers);
}

static inline __attribute__((always_inline))
float3 albedo(thread float& opacity, constant Frame& _741, thread float& stockingCover, thread float3& offset, thread float3& position, constant Draw& _2319, thread float2& uv, thread float3& rest, thread float2& secondary, thread float4& tint, thread float3& normal, texture2d<float> texture0, sampler texture0Smplr, thread bool& gl_FrontFacing, texture2d<float> fabricSheet, sampler fabricSheetSmplr)
{
    opacity = 1.0;
    if (_2319.surface == 14)
    {
        return layerColor(_741, position, _2319, uv, rest, secondary, normal, texture0, texture0Smplr);
    }
    if (_2319.surface == 15)
    {
        float3 _12183 = fabricColor(_741, offset, _2319, uv, rest, secondary, normal, texture0, texture0Smplr, gl_FrontFacing);
        return _12183;
    }
    if (_2319.surface == 18)
    {
        return shoeColor(_741, _2319, uv, secondary, texture0, texture0Smplr);
    }
    if (_2319.surface == 17)
    {
        return texture0.sample(texture0Smplr, uv).xyz;
    }
    if (_2319.surface == 0)
    {
        return tint.xyz;
    }
    float4 texel = texture0.sample(texture0Smplr, uv, bias(hair(_2319) ? (-0.64999997615814208984375) : (-0.1500000059604644775390625)));
    bool _12219 = texel.w < 0.039999999105930328369140625;
    bool _12232;
    if (!_12219)
    {
        bool _12225 = _741.pass == 1;
        bool _12231;
        if (_12225)
        {
            _12231 = texel.w < 0.5;
        }
        else
        {
            _12231 = _12225;
        }
        _12232 = _12231;
    }
    else
    {
        _12232 = _12219;
    }
    if (_12232)
    {
        discard_fragment();
    }
    bool _12238 = _2319.surface == 1;
    bool _12245;
    if (!_12238)
    {
        _12245 = _2319.surface == 16;
    }
    else
    {
        _12245 = _12238;
    }
    bool _12251;
    if (_12245)
    {
        _12251 = _741.pass != 1;
    }
    else
    {
        _12251 = _12245;
    }
    if (_12251)
    {
        float3 param = texel.xyz * _2319.colDiffuse.xyz;
        float3 _12262 = skinColor(param, _2319, uv, rest, secondary, tint);
        float3 skin = _12262;
        float3 _12266;
        if (_2319.surface == 16)
        {
            float3 param_1 = skin;
            float3 _12271 = stockingColor(param_1, stockingCover, _2319, rest, fabricSheet, fabricSheetSmplr);
            _12266 = _12271;
        }
        else
        {
            _12266 = skin;
        }
        return _12266;
    }
    if (_2319.surface == 9)
    {
        opacity = texel.w;
        bool _12285 = _2319.detail.w == 1.0;
        bool _12291;
        if (_12285)
        {
            _12291 = uv.x > 0.5;
        }
        else
        {
            _12291 = _12285;
        }
        bool _12297;
        if (_12291)
        {
            _12297 = uv.y > 0.5;
        }
        else
        {
            _12297 = _12291;
        }
        if (_12297)
        {
            if (_741.pass == 1)
            {
                discard_fragment();
            }
            float facing = abs(dot(fast::normalize(normal), fast::normalize(float3(_741.eye) - position)));
            opacity *= (0.100000001490116119384765625 + (0.550000011920928955078125 * powr(1.0 - fast::min(1.0, facing), 5.0)));
        }
    }
    if (_2319.surface == 3)
    {
        if (texel.w < 0.5)
        {
            discard_fragment();
        }
        return mix(texel.xyz, float3(dot(texel.xyz, float3(0.2599999904632568359375, 0.62999999523162841796875, 0.10999999940395355224609375))), float3(0.23999999463558197021484375));
    }
    if (_2319.surface == 6)
    {
        float param_2 = texel.w;
        float param_3;
        float3 _12353 = lashColor(param_2, param_3, _2319, uv, rest);
        opacity = param_3;
        return _12353;
    }
    if (hair(_2319))
    {
        float4 param_4 = texel;
        float param_5;
        float3 _12362 = hairColor(param_4, param_5, _2319, uv, rest, secondary, texture0, texture0Smplr);
        opacity = param_5;
        return _12362;
    }
    if (_2319.surface == 5)
    {
        float strand = dot(texel.xyz, float3(0.25, 0.62000000476837158203125, 0.12999999523162841796875));
        opacity = fast::min(1.0, texel.w * 1.2999999523162841796875);
        return _2319.colDiffuse.xyz * (0.3300000131130218505859375 + (strand * 2.0));
    }
    if (_2319.surface == 4)
    {
        float shade = dot(texel.xyz, float3(0.23000000417232513427734375, 0.62999999523162841796875, 0.14000000059604644775390625));
        float3 _12400;
        if (secondary.x > 0.5)
        {
            _12400 = _2319.detail.xyz;
        }
        else
        {
            _12400 = _2319.colDiffuse.xyz;
        }
        float3 fabric = _12400;
        if (all(fabric == float3(1.0)))
        {
            return texel.xyz;
        }
        return (fabric * shade) * ((secondary.x > 0.5) ? 1.7799999713897705078125 : 1.41999995708465576171875);
    }
    return texel.xyz * _2319.colDiffuse.xyz;
}

static inline __attribute__((always_inline))
bool skinSurface(thread float& stockingCover, constant Draw& _2319)
{
    bool _8413 = _2319.surface == 1;
    bool _8423;
    if (!_8413)
    {
        _8423 = (_2319.surface == 16) && (stockingCover < 0.5);
    }
    else
    {
        _8423 = _8413;
    }
    return _8423;
}

static inline __attribute__((always_inline))
float3 hollow(thread float& stockingCover, constant Draw& _2319, thread float4& tint)
{
    bool _12439 = _2319.surface == 0;
    bool _12444;
    if (!_12439)
    {
        _12444 = hair(_2319);
    }
    else
    {
        _12444 = _12439;
    }
    if (_12444)
    {
        return float3(1.0);
    }
    return mix(select(float3(0.680000007152557373046875), float3(0.60000002384185791015625, 0.4600000083446502685546875, 0.4099999964237213134765625), bool3(skinSurface(stockingCover, _2319))), float3(1.0), float3(tint.w));
}

static inline __attribute__((always_inline))
void feelSkin(thread const float3& n, thread float3& softness, thread float3& offset)
{
    float3 x = dfdx(offset);
    float3 y = dfdy(offset);
    float area = fast::max(dot(x, x) + dot(y, y), 9.9999999600419720025001879548654e-13);
    float bend = fast::clamp((dot(dfdx(n), x) + dot(dfdy(n), y)) / area, 0.0, 90.0);
    bend = mix(bend, 22.0, smoothstep(0.00150000001303851604461669921875, 0.004999999888241291046142578125, sqrt(area)));
    softness = float3(0.0035999999381601810455322265625, 0.001599999959580600261688232421875, 0.0010999999940395355224609375) * bend;
}

static inline __attribute__((always_inline))
void shadeHair(thread float3& base, thread float3& n, thread const float3& v, thread float& hairDepth, thread float4& tint)
{
    float facing = dot(n, v);
    hairDepth = tint.w * mix(0.5, 1.0, smoothstep(-0.4199999868869781494140625, 0.0199999995529651641845703125, facing));
    base *= hairDepth;
    n -= (v * (2.0 * fast::min(0.0, facing)));
}

static inline __attribute__((always_inline))
float layerAt(thread const float& height)
{
    float fine = 29.25;
    float gap = 3.75;
    return ((fast::min(height, fine) / 1.5) + fast::clamp((height - fine) / gap, 0.0, 1.0)) + (fast::max((height - fine) - gap, 0.0) / 6.0);
}

static inline __attribute__((always_inline))
float2 surroundings(thread const float3& n, constant Frame& _741, thread float3& position, texture3d<float> skyVolume, sampler skyVolumeSmplr)
{
    if (_741.skylight.w == 0.0)
    {
        return float2(1.0, 0.0);
    }
    float3 place = (position - _741.skylight.xyz) + (n * 1.2000000476837158203125);
    float param = place.y;
    float layer = layerAt(param);
    float2 q = place.xz / float2(144.0);
    float2 border = fast::min(q, float2(1.0) - q) * 8.0;
    float inside = fast::clamp(fast::min(fast::min(border.x, border.y), fast::min(layer / 2.0, (36.0 - layer) / 3.0)), 0.0, 1.0);
    return mix(float2(1.0, 0.0), skyVolume.sample(skyVolumeSmplr, float3(q, layer / 36.0)).xy, float2(inside));
}

static inline __attribute__((always_inline))
float3 ambientLight(thread const float3& n, thread const float& open, constant Frame& _741, thread float3& sunLight, thread float3& domeLight, thread float3& airLight)
{
    float3 ground = mix(float3(0.23000000417232513427734375, 0.20000000298023223876953125, 0.1599999964237213134765625), float3(0.62000000476837158203125, 0.660000026226043701171875, 0.7200000286102294921875), float3(0.89999997615814208984375 * _741.snow)) * (domeLight + ((sunLight * 0.550000011920928955078125) * fast::max(_741.sun[1u], 0.0)));
    float3 outside = mix(ground, domeLight, float3(0.5 + (0.5 * n.y)));
    float2 side = fast::normalize(float2(_741.sun[0], _741.sun[2]) + float2(9.9999997473787516355514526367188e-05));
    outside += (((sunLight * 0.0599999986588954925537109375) + (airLight * 0.07999999821186065673828125)) * fast::max(dot(n.xz, side), 0.0));
    float3 indoor = (((domeLight * 0.4600000083446502685546875) - (flashLight(_741) * 0.4000000059604644775390625)) + (sunLight * 0.0949999988079071044921875)) * (0.86000001430511474609375 + (0.14000000059604644775390625 * n.y));
    return mix(indoor, outside, float3(open));
}

static inline __attribute__((always_inline))
float4 inLayer(thread const int& i, thread const float3& n, constant Frame& _741, thread float3& offset)
{
    if (_741.cascade[i].w == 0.0)
    {
        return float4(0.0);
    }
    float3 q = (_741.shadowMatrix[i] * float4(offset + ((n * _741.cascade[i].x) * 1.5), 1.0)).xyz;
    q.z -= ((_741.cascade[i].x * 0.699999988079071044921875) / _741.cascade[i].z);
    float2 border = abs(q.xy - float2(0.5));
    return float4(q, 1.0 - smoothstep(0.4199999868869781494140625, 0.4900000095367431640625, fast::max(border.x, border.y)));
}

static inline __attribute__((always_inline))
float2 renderUV(thread float2& uv)
{
    uv.y = 1.0 - uv.y;
    return uv;
}

static inline __attribute__((always_inline))
float2 softEdge(thread const spvUnsafeArray<float4, 3>& at, thread float4& weather, constant Frame& _741, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr)
{
    float wide = _741.penumbra * (1.0 + (1.5 * fast::max(weather.z, 0.5 * weather.x)));
    float found = 0.0;
    float nearness = 0.0;
    int first = (at[0].w > 0.0) ? 0 : 1;
    int blocked = 0;
    for (int i = first; (i < min((first + 2), 3)) && (blocked < 12); i++)
    {
        if (at[i].w == 0.0)
        {
            continue;
        }
        blocked = 0;
        for (int j = 0; j < 12; j++)
        {
            float2 look = _1794[j] * 8.0;
            float2 param = at[i].xy + (look * _741.cascade[i].y);
            float2 _1818 = renderUV(param);
            float3 _1823 = float3(_1818, float(i));
            float depth = shadowDepth.sample(shadowDepthSmplr, _1823.xy, uint(rint(_1823.z)), level(0.0)).x;
            float away = (at[i].z - depth) * _741.cascade[i].z;
            float counts = fast::clamp((((0.5 * wide) * away) / (length(look) * _741.cascade[i].x)) - 1.0, 0.0, 1.0);
            found += counts;
            nearness += (counts / fast::max(away, 0.00999999977648258209228515625));
            bool _1860 = away > 0.0;
            bool _1871;
            if (_1860)
            {
                _1871 = (wide * away) < (8.0 * _741.cascade[i].x);
            }
            else
            {
                _1871 = _1860;
            }
            if (_1871)
            {
                blocked++;
            }
        }
    }
    float2 _1882;
    if (found == 0.0)
    {
        _1882 = float2(0.0);
    }
    else
    {
        _1882 = float2((wide * found) / nearness, fast::min(2.0 * found, 1.0));
    }
    return _1882;
}

static inline __attribute__((always_inline))
float tent(thread float3& q, thread const float& layer, thread const float& texel, texture2d_array<float> shadowMap, sampler shadowMapSmplr)
{
    float2 param = q.xy;
    float2 _1472 = renderUV(param);
    q.x = _1472.x;
    q.y = _1472.y;
    float2 grid = floor((q.xy / float2(texel)) + float2(0.5));
    float2 s = ((q.xy / float2(texel)) + float2(0.5)) - grid;
    float2 corner = (grid - float2(0.5)) * texel;
    float3 wx = float3(4.0 - (3.0 * s.x), 7.0, 1.0 + (3.0 * s.x));
    float3 wy = float3(4.0 - (3.0 * s.y), 7.0, 1.0 + (3.0 * s.y));
    float3 x = (float3(((3.0 - (2.0 * s.x)) / wx.x) - 2.0, (3.0 + s.x) / wx.y, (s.x / wx.z) + 2.0) * texel) + float3(corner.x);
    float3 y = (float3(((3.0 - (2.0 * s.y)) / wy.x) - 2.0, (3.0 + s.y) / wy.y, (s.y / wy.z) + 2.0) * texel) + float3(corner.y);
    float sum = 0.0;
    for (int j = 0; j < 3; j++)
    {
        float4 _1602 = float4(x.x, y[j], layer, q.z);
        float4 _1614 = float4(x.y, y[j], layer, q.z);
        float4 _1626 = float4(x.z, y[j], layer, q.z);
        float3 row = float3(spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _1602.xy, uint(rint(_1602.z)), _1602.w), spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _1614.xy, uint(rint(_1614.z)), _1614.w), spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _1626.xy, uint(rint(_1626.z)), _1626.w));
        sum += (wy[j] * dot(row, wx));
    }
    return sum / 144.0;
}

static inline __attribute__((always_inline))
float soften(thread const float3& q, thread const float& layer, thread const float& texel, thread const float& width, texture2d_array<float> shadowMap, sampler shadowMapSmplr)
{
    int side = int(fast::clamp(ceil(0.5 * width), 3.0, 8.0));
    float sum = 0.0;
    float total = 0.0;
    for (int white = 0; white < 2; white++)
    {
        for (int j = 0; j < side; j++)
        {
            int _1927 = spvSMod(j + white, 2);
            for (int i = _1927; i < side; i += 2)
            {
                float2 at = (((float2(float(i), float(j)) + float2(0.5)) / float2(float(side))) * 2.0) - float2(1.0);
                float2 weight = float2(1.0) - (at * at);
                float share = weight.x * weight.y;
                float2 param = q.xy + (at * ((0.5 * width) * texel));
                float2 _1975 = renderUV(param);
                float4 _1981 = float4(_1975, layer, q.z);
                sum += (share * spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _1981.xy, uint(rint(_1981.z)), _1981.w));
                total += share;
            }
        }
        if ((sum == 0.0) || (sum == total))
        {
            break;
        }
    }
    return sum / total;
}

static inline __attribute__((always_inline))
float cloudEdge(thread float4& weather)
{
    return mix(0.555000007152557373046875, 0.300000011920928955078125, weather.x);
}

static inline __attribute__((always_inline))
float2 cloudDrift(thread const float2& from, thread const float& moment)
{
    return (from * 0.00120000005699694156646728515625) + (float2(0.01200000010430812835693359375, 0.0040000001899898052215576171875) * moment);
}

static inline __attribute__((always_inline))
float2 cloudsAlong(thread const float3& ray, thread const float2& from, constant Frame& _741)
{
    float2 param = from;
    float param_1 = _741.time;
    return (ray.xz * (1.5499999523162841796875 / (ray.y + 0.100000001490116119384765625))) + cloudDrift(param, param_1);
}

static inline __attribute__((always_inline))
float cloudBody(thread const float2& p, thread float2& drift, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float bank = noiseMap.sample(noiseMapSmplr, (p * 0.046999998390674591064453125), level(0.0)).x;
    drift = p + float2(0.550000011920928955078125 * (bank - 0.5));
    float heap = noiseMap.sample(noiseMapSmplr, ((drift * 0.1019999980926513671875) + float2(0.310000002384185791015625)), level(0.0)).x;
    float billow = abs((2.0 * noiseMap.sample(noiseMapSmplr, ((drift * 0.09399999678134918212890625) - float2(0.17000000178813934326171875)), level(0.0)).w) - 1.0);
    return ((0.5 * bank) + (0.3400000035762786865234375 * heap)) + (0.17000000178813934326171875 * billow);
}

static inline __attribute__((always_inline))
float cloudAt(thread const float2& p, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float2 param = p;
    float2 param_1;
    float _1360 = cloudBody(param, param_1, noiseMap, noiseMapSmplr);
    float2 drift = param_1;
    float body = _1360;
    return body + (0.100000001490116119384765625 * noiseMap.sample(noiseMapSmplr, ((drift * 0.38999998569488525390625) + float2(0.62999999523162841796875))).w);
}

static inline __attribute__((always_inline))
float cloudLight(thread float4& weather, constant Frame& _741, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position)
{
    float open = 1.0 - smoothstep(0.550000011920928955078125, 1.0, weather.x);
    bool _1422 = (_741.cloudShade * open) <= 0.0;
    bool _1431;
    if (!_1422)
    {
        _1431 = _741.sun[1u] <= 0.0199999995529651641845703125;
    }
    else
    {
        _1431 = _1422;
    }
    if (_1431)
    {
        return 1.0;
    }
    float edge = cloudEdge(weather);
    float3 param = float3(_741.sun);
    float2 param_1 = position.xz;
    float2 param_2 = cloudsAlong(param, param_1, _741);
    float cover = smoothstep(edge - 0.0599999986588954925537109375, edge + 0.070000000298023223876953125, cloudAt(param_2, noiseMap, noiseMapSmplr));
    return 1.0 - (((_741.cloudShade * open) * smoothstep(0.0199999995529651641845703125, 0.1500000059604644775390625, _741.sun[1u])) * cover);
}

static inline __attribute__((always_inline))
float sunlight(thread const float3& n, thread float4& weather, constant Frame& _741, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, texture2d_array<float> shadowMap, sampler shadowMapSmplr, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr)
{
    int param = 0;
    float3 param_1 = n;
    int param_2 = 1;
    float3 param_3 = n;
    int param_4 = 2;
    float3 param_5 = n;
    spvUnsafeArray<float4, 3> _2023 = spvUnsafeArray<float4, 3>({ inLayer(param, param_1, _741, offset), inLayer(param_2, param_3, _741, offset), inLayer(param_4, param_5, _741, offset) });
    spvUnsafeArray<float4, 3> at = _2023;
    bool _2027 = _741.penumbra > 0.0;
    bool _2036;
    if (_2027)
    {
        _2036 = dot(n, float3(_741.sun)) > (-0.3499999940395355224609375);
    }
    else
    {
        _2036 = _2027;
    }
    float2 _2037;
    if (_2036)
    {
        spvUnsafeArray<float4, 3> param_6 = at;
        _2037 = softEdge(param_6, weather, _741, shadowDepth, shadowDepthSmplr);
    }
    else
    {
        _2037 = float2(0.0);
    }
    float2 edge = _2037;
    float light = 0.0;
    float open = 1.0;
    float _2106;
    for (int i = 0; (i < 3) && (open > 0.0040000001899898052215576171875); i++)
    {
        float width = edge.x / fast::max(_741.cascade[i].x, 9.9999997473787516355514526367188e-05);
        float share = open * at[i].w;
        bool _2073 = i < 2;
        bool _2081;
        if (_2073)
        {
            _2081 = at[i + 1].w > 0.0;
        }
        else
        {
            _2081 = _2073;
        }
        if (_2081)
        {
            share *= (1.0 - smoothstep(12.0, 16.0, width));
        }
        if (share == 0.0)
        {
            continue;
        }
        float soft = edge.y * smoothstep(5.0, 8.0, width);
        if (soft < 1.0)
        {
            float3 param_7 = at[i].xyz;
            float param_8 = float(i);
            float param_9 = _741.cascade[i].y;
            float _2121 = tent(param_7, param_8, param_9, shadowMap, shadowMapSmplr);
            _2106 = _2121;
        }
        else
        {
            _2106 = 0.0;
        }
        float hit = _2106;
        if (soft > 0.0)
        {
            float3 param_10 = at[i].xyz;
            float param_11 = float(i);
            float param_12 = _741.cascade[i].y;
            float param_13 = fast::min(width, 16.0);
            hit = mix(hit, soften(param_10, param_11, param_12, param_13, shadowMap, shadowMapSmplr), soft);
        }
        light += (share * hit);
        open -= share;
    }
    return (light + open) * cloudLight(weather, _741, noiseMap, noiseMapSmplr, position);
}

static inline __attribute__((always_inline))
bool submerged(constant Frame& _741)
{
    return _741.fogDistance < 0.0;
}

static inline __attribute__((always_inline))
float curtainDensity(constant Frame& _741)
{
    return mix(0.001550000044517219066619873046875, 0.0062000001780688762664794921875, cold(_741));
}

static inline __attribute__((always_inline))
float airDensity(thread const float4& sky, constant Frame& _741)
{
    float _7173;
    if (_741.fogDistance > 0.0)
    {
        _7173 = _741.fogDistance;
    }
    else
    {
        _7173 = 3140.0;
    }
    float reach = _7173;
    return (((0.0003600000054575502872467041015625 * (3140.0 / reach)) * (1.0 + (0.699999988079071044921875 * _741.duskGlow.w))) + (curtainDensity(_741) * sky.y)) + (((0.02099999971687793731689453125 * sky.z) * sky.z) * sky.z);
}

static inline __attribute__((always_inline))
float2 crossedFronts(thread const float3& ray, thread const float& reach, constant Frame& _741)
{
    float2 sum = float2(0.0);
    float level0 = fast::max(length(ray.xz), 0.001000000047497451305389404296875);
    float2 ahead = ray.xz / float2(level0);
    float2 roof = float2(1290.0 / (fast::max(ray.y, 0.0) + 0.100000001490116119384765625), 1000000.0);
    float2 floors = float2(0.0);
    if (ray.y > 0.0)
    {
        roof.y = (fast::max(150.0 - _741.eye[1u], 0.0) / ray.y) * level0;
    }
    else
    {
        floors.y = (fast::max(_741.eye[1u] - 150.0, 0.0) / fast::max(-ray.y, 9.9999997473787516355514526367188e-05)) * level0;
    }
    float2 last = fast::min(roof, float2(reach * level0));
    for (int i = 0; i < _741.frontCount; i++)
    {
        float4 spot = _741.front[3 * i];
        float2 from = (float2(_741.eye[0], _741.eye[2]) - spot.xy) / float2(spot.z);
        float middle = -dot(from, ahead);
        float miss2 = dot(from, from) - (middle * middle);
        if (miss2 >= 1.0)
        {
            continue;
        }
        float wide = sqrt(1.0 - miss2);
        float2 a = fast::clamp(floors / float2(spot.z), float2(middle - wide), float2(middle + wide)) - float2(middle);
        float2 b = fast::clamp(last / float2(spot.z), float2(middle - wide), float2(middle + wide)) - float2(middle);
        float2 depth = (fast::max(((b - a) * (1.0 - miss2)) - ((((b * b) * b) - ((a * a) * a)) / float2(3.0)), float2(0.0)) * spot.z) / float2(level0);
        float distant = fast::max(middle - wide, 0.0) * spot.z;
        float2 share = _741.front[(3 * i) + 2].yz;
        sum += ((float2(share.x, (share.y * share.y) * share.y) * depth) * exp((-0.0001599999959580600261688232421875) * distant));
    }
    return sum;
}

static inline __attribute__((always_inline))
float3 bowColors(thread const float& place)
{
    float3 from = (float3(place) - float3(0.920000016689300537109375, 0.550000011920928955078125, 0.07999999821186065673828125)) / float3(0.4000000059604644775390625, 0.3300000131130218505859375, 0.36000001430511474609375);
    return exp((-from) * from);
}

static inline __attribute__((always_inline))
float3 rainbowLight(thread const float3& ray, thread const float& rain, constant Frame& _741)
{
    if (_741.rainbow <= 0.0)
    {
        return float3(0.0);
    }
    float away = degrees(acos(fast::clamp(-dot(ray, _741.skySun.xyz), -1.0, 1.0)));
    if (away > 57.0)
    {
        return float3(0.0);
    }
    float param = (away - 40.59999847412109375) / 1.7999999523162841796875;
    float3 first = bowColors(param) + float3(0.1599999964237213134765625 * (1.0 - smoothstep(39.0, 42.0, away)));
    float param_1 = (53.40000152587890625 - away) / 3.0;
    float3 second = bowColors(param_1) * smoothstep(1.2000000476837158203125, 3.599999904632568359375, rain);
    float param_2 = fast::max(_741.skySun.y, 0.0);
    return (throughAir(param_2, _741) * (0.100000001490116119384765625 * _741.rainbow)) * (first + (second * 0.2599999904632568359375));
}

static inline __attribute__((always_inline))
float veilAlong(thread const float3& ray, thread const float& distanceToEye, constant Frame& _741, thread float& veil, thread float3& veilLight)
{
    if (_741.frontCount == 0)
    {
        return 0.0;
    }
    float3 param = ray;
    float param_1 = distanceToEye;
    float2 thick = crossedFronts(param, param_1, _741) * mix(float2(0.00340000004507601261138916015625, 0.006000000052154064178466796875), float2(curtainDensity(_741), 0.02099999971687793731689453125), _741.weatherHere.yz);
    float sum = thick.x + thick.y;
    if (sum < 9.9999997473787516355514526367188e-05)
    {
        return 0.0;
    }
    veilLight = (greyColor(_741) * ((mix(mix(0.4600000083446502685546875, 0.75, _741.weatherHere.y), 1.0, cold(_741)) * thick.x) + (mix(1.4500000476837158203125, 1.10000002384185791015625, _741.weatherHere.z) * thick.y))) / float3(sum);
    float3 param_2 = ray;
    float param_3 = thick.x;
    veilLight += ((rainbowLight(param_2, param_3, _741) * thick.x) / float3(sum));
    veil = 1.0 - exp(-sum);
    return sum;
}

static inline __attribute__((always_inline))
float3 hazeAt(thread const float& distanceToEye, constant Frame& _741, thread float& veil, thread float3& veilLight, thread float3& position)
{
    if (submerged(_741))
    {
        float d = distanceToEye / (-_741.fogDistance);
        float3 transmission = exp(float3(-3.900000095367431640625, -1.5, -1.17999994754791259765625) * d);
        return float3(1.0) - (transmission * (1.0 - smoothstep(0.37999999523162841796875, 1.0, d)));
    }
    float fog = _741.baseWeather.z;
    float _7313;
    if (_741.fogDistance > 0.0)
    {
        _7313 = _741.fogDistance;
    }
    else
    {
        _7313 = 3140.0;
    }
    float reach = _7313;
    float4 param = _741.baseWeather;
    float density = airDensity(param, _741);
    float2 ends = fast::max(float2(position.y, _741.eye[1u]), float2(0.0));
    float2 low = exp(ends * (-0.006000000052154064178466796875));
    float layer = ((low.x + low.y) + (4.0 * sqrt(low.x * low.y))) / 6.0;
    density *= mix(1.0, fast::max(0.4199999868869781494140625, layer), fog);
    float3 scatter = mix(float3(0.7200000286102294921875, 1.0, 1.41999995708465576171875), float3(1.0), float3(fast::clamp(fog + _741.baseWeather.y, 0.0, 1.0)));
    float way = fast::max(0.0, distanceToEye - 3.0);
    float3 param_1 = fast::normalize(position - float3(_741.eye));
    float param_2 = way;
    float _7381 = veilAlong(param_1, param_2, _741, veil, veilLight);
    float curtain = _7381;
    veil = fast::max(veil, curtain / ((curtain + (way * density)) + 9.9999997473787516355514526367188e-05));
    float3 fade = float3(1.0) - exp((scatter * ((-way) * density)) - float3(curtain));
    return mix(fade, float3(1.0), float3(smoothstep(0.4600000083446502685546875 * reach, reach, distanceToEye)));
}

static inline __attribute__((always_inline))
float3 display(thread const float3& light)
{
    float3 x = light * 1.08000004291534423828125;
    float peak = fast::max(fast::max(x.x, x.y), fast::max(x.z, 9.9999997473787516355514526367188e-05));
    return sqrt(mix(x * ((1.0 - exp(-peak)) / peak), float3(1.0) - exp(-x), float3(0.4000000059604644775390625)));
}

static inline __attribute__((always_inline))
float3 tone(thread const float3& light)
{
    float3 param = light * 0.21400000154972076416015625;
    return display(param) / float3(0.5);
}

static inline __attribute__((always_inline))
float3 embers(thread const float& toward, thread float3& emberLight)
{
    return emberLight * (float3(0.89999997615814208984375 * powr(toward, 3.0)) + (float3(1.0, 1.4500000476837158203125, 0.800000011920928955078125) * (1.5 * powr(toward, 14.0))));
}

static inline __attribute__((always_inline))
float3 flashGlow(thread const float3& ray, constant Frame& _741)
{
    if (_741.storm.z <= 0.0)
    {
        return float3(0.0);
    }
    float3 strike = fast::normalize(float3(_741.storm.x - _741.eye[0u], 420.0, _741.storm.y - _741.eye[2u]));
    float toward = fast::max(dot(ray, strike), 0.0);
    return flashLight(_741) * ((0.300000011920928955078125 + ((0.449999988079071044921875 * toward) * toward)) + (1.60000002384185791015625 * powr(toward, 14.0)));
}

static inline __attribute__((always_inline))
float3 airColor(thread const float3& ray, thread float4& weather, constant Frame& _741, thread float& veil, thread float3& veilLight, thread float3& sunLight, thread float3& airLight, thread float3& emberLight)
{
    if (submerged(_741))
    {
        float sky = smoothstep(-0.75, 0.949999988079071044921875, ray.y);
        float light = mix(0.0949999988079071044921875, 1.0, daylight(_741)) * (1.0 - (0.36000001430511474609375 * weather.y));
        float depth = fast::max(0.0, (-_741.eye[1u]) - 3.0);
        return (mix(float3(0.008000000379979610443115234375, 0.06800000369548797607421875, 0.10999999940395355224609375), float3(0.032999999821186065673828125, 0.319999992847442626953125, 0.3499999940395355224609375), float3(sky)) * light) * exp((-0.078000001609325408935546875) * depth);
    }
    float toward = fast::max(dot(ray, _741.skySun.xyz), 0.0);
    float glow = (0.054999999701976776123046875 * powr(toward, 5.0)) + (0.12999999523162841796875 * powr(toward, 40.0));
    float param = toward;
    float3 low = ((sunLight * glow) * daylight(_741)) + embers(param, emberLight);
    float3 param_1 = ray;
    return mix(airLight + low, veilLight, float3(veil)) + flashGlow(param_1, _741);
}

static inline __attribute__((always_inline))
float3 mannequin(thread const float3& canvas, thread const float3& n, thread const float3& view, thread float4& weather, constant Frame& _741, thread float& veil, thread float3& veilLight, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, texture2d_array<float> shadowMap, sampler shadowMapSmplr, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr, constant Draw& _2319, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& emberLight, texture3d<float> skyVolume, sampler skyVolumeSmplr)
{
    float3 fill = mix(float3(0.4699999988079071044921875, 0.660000026226043701171875, 0.699999988079071044921875), float3(0.89999997615814208984375, 0.88999998569488525390625, 0.790000021457672119140625), float3(_2319.colDiffuse.y));
    float d = dot(n, fast::normalize(float3(-0.5299999713897705078125, 0.800000011920928955078125, 0.319999992847442626953125) + (view * 0.579999983310699462890625)));
    float band = (0.62000000476837158203125 + (0.20999999344348907470703125 * smoothstep(-0.14000000059604644775390625, -0.100000001490116119384765625, d))) + (0.17000000178813934326171875 * smoothstep(0.4699999988079071044921875, 0.5099999904632568359375, d));
    float3 color = mix(float3(0.12999999523162841796875, 0.20000000298023223876953125, 0.23999999463558197021484375), (fill * canvas) * band, float3(smoothstep(0.100000001490116119384765625, 0.1599999964237213134765625, dot(n, view))));
    if (_741.pass >= 2)
    {
        return color;
    }
    float3 param = float3(0.0);
    float3 param_1 = n;
    float param_2 = surroundings(param, _741, position, skyVolume, skyVolumeSmplr).x;
    float3 param_3 = n;
    float3 light = ambientLight(param_1, param_2, _741, sunLight, domeLight, airLight) + (sunLight * sunlight(param_3, weather, _741, offset, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr));
    float param_4 = length(offset);
    float3 _12901 = hazeAt(param_4, _741, veil, veilLight, position);
    float3 haze = _12901;
    float3 param_5 = light;
    float3 param_6 = -view;
    float3 param_7 = airColor(param_6, weather, _741, veil, veilLight, sunLight, airLight, emberLight);
    return mix(color * fast::min(tone(param_5), float3(1.0499999523162841796875)), display(param_7), haze);
}

static inline __attribute__((always_inline))
float luma(thread const float3& color)
{
    return dot(color, float3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));
}

static inline __attribute__((always_inline))
float lightCover(thread const float3& shown, thread const float& cover, thread const float& behind)
{
    float3 param = shown;
    float front = luma(param);
    float3 tones = float3(behind, front, mix(behind, front, cover));
    float3 light = -log(float3(1.0) - fast::min(tones * tones, float3(0.995999991893768310546875)));
    float span = light.y - light.x;
    float _6521;
    if (abs(span) < 0.00200000009499490261077880859375)
    {
        _6521 = cover;
    }
    else
    {
        _6521 = fast::clamp((light.z - light.x) / span, 0.0, 1.0);
    }
    return _6521;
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
float4 developed(thread const float3& shown, thread float& cover, thread const float3& air, constant Frame& _741)
{
    if (_741.linearTarget == 0.0)
    {
        return float4(shown, cover);
    }
    if (cover < 1.0)
    {
        float3 param = air * 0.60000002384185791015625;
        float3 param_1 = display(param);
        float3 param_2 = shown;
        float param_3 = cover;
        float param_4 = luma(param_1);
        cover = lightCover(param_2, param_3, param_4);
    }
    float3 param_5 = shown;
    return float4(fast::min(undisplay(param_5), float3(3.0)), cover);
}

static inline __attribute__((always_inline))
float studioShadow(thread const float3& n, thread const float3& key, constant Frame& _741, thread float3& offset, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr)
{
    float3 shadow = (_741.shadowMatrix[0] * float4(offset, 1.0)).xyz;
    bool _12089 = _741.pass != 3;
    bool _12101;
    if (!_12089)
    {
        _12101 = any(abs(shadow.xy - float2(0.5)) > float2(0.4900000095367431640625));
    }
    else
    {
        _12101 = _12089;
    }
    if (_12101)
    {
        return 0.0;
    }
    float bias0 = 0.0004199999966658651828765869140625 + (0.000780000002123415470123291015625 * (1.0 - fast::max(0.0, dot(n, key))));
    float2 delta = float2(0.001240000012330710887908935546875, 0.0);
    float result = 0.0;
    for (int i = 0; i < 24; i++)
    {
        float2 tap = shadow.xy + (delta * sqrt(float(i) + 0.4000000059604644775390625));
        float2 param = tap;
        float2 _12141 = renderUV(param);
        float3 _12144 = float3(_12141, 0.0);
        float depth = shadowDepth.sample(shadowDepthSmplr, _12144.xy, uint(rint(_12144.z))).x;
        result += smoothstep(0.0, 0.001850000000558793544769287109375, (shadow.z - bias0) - depth);
        delta = float2x2(float2(-0.737370014190673828125, 0.67549002170562744140625), float2(-0.67549002170562744140625, -0.737370014190673828125)) * delta;
    }
    return result / 24.0;
}

static inline __attribute__((always_inline))
float3 besideShade(thread const float& share, constant Frame& _741, thread float& stockingCover, constant Draw& _2319)
{
    bool _2263 = _741.skinDepth == 0.0;
    bool _2269;
    if (!_2263)
    {
        _2269 = !skinSurface(stockingCover, _2319);
    }
    else
    {
        _2269 = _2263;
    }
    if (_2269)
    {
        return float3(share);
    }
    return float3(share) + ((float3(0.550000011920928955078125, 0.1599999964237213134765625, 0.0500000007450580596923828125) * share) * (1.0 - share));
}

static inline __attribute__((always_inline))
float pores(thread float3& rest)
{
    float close = 1.0 - smoothstep(0.00069999997504055500030517578125, 0.00200000009499490261077880859375, length(fwidth(rest)));
    float _3328;
    if (close > 0.0)
    {
        float3 param = rest * 955.0;
        _3328 = tissue(param) * close;
    }
    else
    {
        _3328 = 0.0;
    }
    return _3328;
}

static inline __attribute__((always_inline))
float3 received(thread const float3& n, thread const float3& l, constant Frame& _741, thread float3& softness, thread float& stockingCover, constant Draw& _2319)
{
    float facing = dot(n, l);
    if (!skinSurface(stockingCover, _2319))
    {
        return float3(fast::max(facing, 0.0));
    }
    if (_741.skinDepth == 0.0)
    {
        float3 wrap = float3(0.560000002384185791015625, 0.3300000131130218505859375, 0.2599999904632568359375);
        return fast::max((float3(facing) + wrap) / (float3(1.0) + wrap), float3(0.0));
    }
    float soft = (facing + 0.20000000298023223876953125) / 1.2000000476837158203125;
    return (float3(soft) + sqrt(float3(soft * soft) + (softness * softness))) * 0.5;
}

static inline __attribute__((always_inline))
float3 skinLight(thread float3& base, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& pore, constant Frame& _741, thread float3& softness, thread float& stockingCover, constant Draw& _2319, thread float2& secondary, thread float4& tint)
{
    float nl = dot(n, l);
    float3 param = n;
    float3 param_1 = l;
    float3 diffuse = received(param, param_1, _741, softness, stockingCover, _2319);
    if (_741.skinDepth == 0.0)
    {
        diffuse += (((float3(0.550000011920928955078125, 0.119999997317790985107421875, 0.07999999821186065673828125) * tint.z) * fast::max(0.0, -nl)) * (1.0 - fast::max(0.0, dot(n, v))));
    }
    float nh = fast::max(0.0, dot(n, fast::normalize(v + l)));
    float wet = secondary.y;
    float oil = secondary.x;
    float specular = (0.0280000008642673492431640625 + (0.0540000014007091522216796875 * oil)) * powr(nh, 24.0);
    specular += (((0.0170000009238719940185546875 + (0.06800000369548797607421875 * oil)) + (0.20000000298023223876953125 * wet)) * powr(nh, 119.0));
    base *= (1.0 + (0.0949999988079071044921875 * pore));
    specular *= (1.0 + (0.709999978542327880859375 * pore));
    specular *= (smoothstep(-0.1500000059604644775390625, 0.4600000083446502685546875, nl) * (1.0 - (beard(_2319, tint) * 0.699999988079071044921875)));
    return (base * diffuse) + float3(specular);
}

static inline __attribute__((always_inline))
float3 softHighlights(thread const float3& color)
{
    float peak = fast::max(color.x, fast::max(color.y, color.z));
    float excess = fast::max(0.0, peak - 0.790000021457672119140625);
    return color * (1.0 - ((excess * excess) / ((0.20999999344348907470703125 + excess) * fast::max(peak, 0.790000021457672119140625))));
}

static inline __attribute__((always_inline))
float shoeGloss(thread const float3& n, thread const float3& v, thread const float3& l, constant Draw& _2319, thread float2& secondary)
{
    int role = int(round(secondary.x));
    bool metal = (role == 4) || (role == 9);
    float cut = _2319.detail.w;
    bool boot = (((((cut == 59.0) || (cut == 61.0)) || (cut == 64.0)) || (cut == 65.0)) || (cut == 67.0)) || (cut == 148.0);
    bool _5968 = (cut >= 68.0) && (cut <= 82.0);
    bool _5979;
    if (!_5968)
    {
        _5979 = (cut >= 116.0) && (cut <= 121.0);
    }
    else
    {
        _5979 = _5968;
    }
    bool _5982 = _5979 || (cut == 128.0);
    bool _5993;
    if (!_5982)
    {
        _5993 = (cut >= 165.0) && (cut <= 172.0);
    }
    else
    {
        _5993 = _5982;
    }
    bool dress = _5993;
    bool _5999 = (role < 2) || (role == 8);
    bool _6028;
    if (_5999)
    {
        bool _6004 = boot || dress;
        bool _6013;
        if (!_6004)
        {
            _6013 = (cut >= 9.0) && (cut <= 12.0);
        }
        else
        {
            _6013 = _6004;
        }
        bool _6017 = _6013 || (cut == 17.0);
        bool _6027;
        if (!_6017)
        {
            _6027 = (cut >= 27.0) && (cut <= 29.0);
        }
        else
        {
            _6027 = _6017;
        }
        _6028 = _6027;
    }
    else
    {
        _6028 = _5999;
    }
    bool polished = _6028;
    if ((!metal) && (!polished))
    {
        return 0.0;
    }
    float light = fast::clamp(dot(n, l) * 4.0, 0.0, 1.0);
    float reflection = fast::max(dot(n, fast::normalize(l + v)), 0.0);
    if ((cut == 168.0) && (role == 0))
    {
        return (light * 0.4600000083446502685546875) * powr(reflection, 65.0);
    }
    return (light * (metal ? 0.63999998569488525390625 : 0.2199999988079071044921875)) * powr(reflection, metal ? 76.0 : 38.0);
}

static inline __attribute__((always_inline))
float3 hairSheen(thread const float3& base, thread const float3& n, thread const float3& v, thread const float3& l, thread float& hairDepth, thread float2& secondary, thread float3& fiber)
{
    float3 h = fast::normalize(v + l);
    float3 t = fast::normalize(fiber + float3(9.9999997473787516355514526367188e-06));
    float shift = dot(base, float3(0.3300000131130218505859375));
    float primary = dot(fast::normalize(t + (n * (0.07999999821186065673828125 + (0.119999997317790985107421875 * shift)))), h);
    float alternate = dot(fast::normalize(t - (n * 0.2599999904632568359375)), h);
    float facing = smoothstep(-0.1500000059604644775390625, 0.85000002384185791015625, dot(n, l));
    float3 sheen = float3(0.300000011920928955078125, 0.2700000107288360595703125, 0.23999999463558197021484375) * exp(((-56.0) * primary) * primary);
    sheen += ((float3(0.0599999986588954925537109375) + (base * 0.62000000476837158203125)) * exp(((-16.0) * alternate) * alternate));
    if (all(secondary == float2(0.0)))
    {
        sheen *= 0.2199999988079071044921875;
    }
    return ((sheen * facing) * (0.4199999868869781494140625 + (0.519999980926513671875 * shift))) * hairDepth;
}

static inline __attribute__((always_inline))
float3 portrait(thread const float3& base, thread const float3& n, thread const float3& v, constant Frame& _741, thread float3& softness, thread float& hairDepth, thread float& stockingCover, thread float3& offset, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr, constant Draw& _2319, thread float3& rest, thread float2& secondary, thread float4& tint, thread float3& fiber)
{
    float3 key = float3(0.514933288097381591796875, 0.617919921875, -0.59415376186370849609375);
    float3 rim = float3(-0.6859796047210693359375, 0.407879769802093505859375, 0.60254967212677001953125);
    float3 param = n;
    float3 param_1 = key;
    float param_2 = 1.0 - studioShadow(param, param_1, _741, offset, shadowDepth, shadowDepthSmplr);
    float3 visibility = float3(1.0) - ((float3(1.0) - besideShade(param_2, _741, stockingCover, _2319)) * (hair(_2319) ? 0.2700000107288360595703125 : 0.670000016689300537109375));
    float diffuse = fast::max(0.0, (dot(n, key) + 0.12999999523162841796875) / 1.12999999523162841796875);
    float edge = powr(1.0 - fast::clamp(dot(n, v), 0.0, 1.0), 2.0);
    float back = fast::max(0.0, dot(n, rim));
    float3 bounce = float3(0.37999999523162841796875, 0.435000002384185791015625, 0.4900000095367431640625) + float3(0.0949999988079071044921875 * n.y);
    if (skinSurface(stockingCover, _2319))
    {
        float3 fill = float3(0.4199999868869781494140625, 0.449999988079071044921875, 0.5099999904632568359375) + float3(0.0610000006854534149169921875 * n.y);
        float3 param_3 = base;
        float3 param_4 = n;
        float3 param_5 = v;
        float3 param_6 = key;
        float param_7 = pores(rest);
        float3 _12600 = skinLight(param_3, param_4, param_5, param_6, param_7, _741, softness, stockingCover, _2319, secondary, tint);
        float3 lit = (_12600 * float3(0.709999978542327880859375, 0.670000016689300537109375, 0.62999999523162841796875)) * visibility;
        float3 param_8 = ((base * fill) + lit) + (((base + float3(0.310000002384185791015625 * edge)) * float3(0.4900000095367431640625, 0.670000016689300537109375, 0.7200000286102294921875)) * back);
        return softHighlights(param_8);
    }
    float3 light = bounce + ((float3(0.800000011920928955078125, 0.689999997615814208984375, 0.579999983310699462890625) * diffuse) * visibility);
    light += (float3(0.519999980926513671875, 0.709999978542327880859375, 0.769999980926513671875) * back);
    float gloss = (_2319.surface == 3) ? 0.14000000059604644775390625 : 0.02199999988079071044921875;
    float specular = powr(fast::max(dot(n, fast::normalize(v + key)), 0.0), (_2319.surface == 3) ? 160.0 : 32.0);
    float3 _12657;
    if (hair(_2319))
    {
        _12657 = base * float3(0.23000000417232513427734375, 0.310000002384185791015625, 0.37999999523162841796875);
    }
    else
    {
        _12657 = float3(0.20000000298023223876953125, 0.300000011920928955078125, 0.3300000131130218505859375);
    }
    float3 edgeColor = _12657;
    float3 color = ((base * light) + (visibility * (gloss * specular))) + ((edgeColor * edge) * back);
    if (_2319.surface == 18)
    {
        float3 param_9 = n;
        float3 param_10 = v;
        float3 param_11 = key;
        color += (visibility * shoeGloss(param_9, param_10, param_11, _2319, secondary));
    }
    if (hair(_2319))
    {
        float3 param_12 = base;
        float3 param_13 = n;
        float3 param_14 = v;
        float3 param_15 = key;
        float3 param_16 = base;
        float3 param_17 = n;
        float3 param_18 = v;
        float3 param_19 = rim;
        color += ((hairSheen(param_12, param_13, param_14, param_15, hairDepth, secondary, fiber) * visibility) + (hairSheen(param_16, param_17, param_18, param_19, hairDepth, secondary, fiber) * 0.63999998569488525390625));
    }
    float3 _12726;
    if (hair(_2319))
    {
        float3 param_20 = color;
        _12726 = softHighlights(param_20);
    }
    else
    {
        _12726 = color;
    }
    return _12726;
}

static inline __attribute__((always_inline))
float3 eyeLight(thread const float3& rgb, thread const float3& base, thread const float3& shine, thread float2& uv)
{
    float2 pupil = select(float2(0.2949999868869781494140625, 0.70200002193450927734375), float2(0.704999983310699462890625, 0.296999990940093994140625), bool2(uv.x > 0.5));
    float2 iris = uv - pupil;
    float glint = 1.0 - smoothstep(0.004999999888241291046142578125, 0.017999999225139617919921875, length(iris - float2(-0.03599999845027923583984375, -0.037000000476837158203125)));
    glint += (0.319999992847442626953125 * (1.0 - smoothstep(0.0030000000260770320892333984375, 0.01200000010430812835693359375, length(iris - float2(0.05099999904632568359375, -0.01400000043213367462158203125)))));
    float radius = length(iris);
    float3 color = mix(rgb, base, float3(0.14000000059604644775390625)) * (0.569999992847442626953125 + (0.38999998569488525390625 * smoothstep(-0.06599999964237213134765625, 0.0089999996125698089599609375, iris.y)));
    color *= (1.0 + (0.14000000059604644775390625 * (1.0 - smoothstep(0.0599999986588954925537109375, 0.10999999940395355224609375, radius))));
    color = mix(float3(0.026000000536441802978515625, 0.0199999995529651641845703125, 0.0170000009238719940185546875), color, float3(smoothstep(0.0320000015199184417724609375, 0.046999998390674591064453125, radius)));
    return color + ((float3(0.810000002384185791015625, 0.86000001430511474609375, 0.939999997615814208984375) * glint) * shine);
}

static inline __attribute__((always_inline))
bool cloth(thread float& stockingCover, constant Draw& _2319)
{
    bool _11544 = _2319.surface == 4;
    bool _11551;
    if (!_11544)
    {
        _11551 = _2319.surface == 14;
    }
    else
    {
        _11551 = _11544;
    }
    bool _11558;
    if (!_11551)
    {
        _11558 = _2319.surface == 15;
    }
    else
    {
        _11558 = _11551;
    }
    bool _11570;
    if (!_11558)
    {
        bool _11564 = _2319.surface == 16;
        bool _11569;
        if (_11564)
        {
            _11569 = !skinSurface(stockingCover, _2319);
        }
        else
        {
            _11569 = _11564;
        }
        _11570 = _11569;
    }
    else
    {
        _11570 = _11558;
    }
    return _11570;
}

static inline __attribute__((always_inline))
void soakSurface(thread float3& base, thread const float3& n, thread float& wetness, thread float& stockingCover, constant Draw& _2319)
{
    bool _11667 = skinSurface(stockingCover, _2319);
    bool _11672;
    if (!_11667)
    {
        _11672 = hair(_2319);
    }
    else
    {
        _11672 = _11667;
    }
    bool _11677;
    if (!_11672)
    {
        _11677 = cloth(stockingCover, _2319);
    }
    else
    {
        _11677 = _11672;
    }
    bool _11685;
    if (!_11677)
    {
        _11685 = _2319.surface == 18;
    }
    else
    {
        _11685 = _11677;
    }
    bool takesWater = _11685;
    if ((_2319.soak <= 0.0) || (!takesWater))
    {
        return;
    }
    wetness = fast::clamp((1.60000002384185791015625 * _2319.soak) - (0.300000011920928955078125 * (1.0 - n.y)), 0.0, 1.0);
    float _11706;
    if (cloth(stockingCover, _2319))
    {
        _11706 = 0.699999988079071044921875;
    }
    else
    {
        float _11711;
        if (hair(_2319))
        {
            _11711 = 0.7200000286102294921875;
        }
        else
        {
            _11711 = (_2319.surface == 18) ? 0.839999973773956298828125 : 0.939999997615814208984375;
        }
        _11706 = _11711;
    }
    float darker = _11706;
    base *= mix(1.0, darker, wetness);
}

static inline __attribute__((always_inline))
float3 sunThrough(thread const float3& n, thread float4& weather, constant Frame& _741, thread float& stockingCover, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, texture2d_array<float> shadowMap, sampler shadowMapSmplr, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr, constant Draw& _2319)
{
    float behind = 0.1500000059604644775390625 - dot(n, float3(_741.sun));
    bool _2294 = _741.skinDepth == 0.0;
    bool _2300;
    if (!_2294)
    {
        _2300 = !skinSurface(stockingCover, _2319);
    }
    else
    {
        _2300 = _2294;
    }
    if (_2300 || (behind <= 0.0))
    {
        return float3(0.0);
    }
    float3 param = -n;
    return (float3(0.4000000059604644775390625, 0.100000001490116119384765625, 0.0599999986588954925537109375) * behind) * sunlight(param, weather, _741, offset, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr);
}

static inline __attribute__((always_inline))
float beads(thread float& wetness, thread float& stockingCover, constant Draw& _2319, thread float3& rest)
{
    bool _11727 = wetness <= 0.0;
    bool _11732;
    if (!_11727)
    {
        _11732 = cloth(stockingCover, _2319);
    }
    else
    {
        _11732 = _11727;
    }
    bool _11737;
    if (!_11732)
    {
        _11737 = hair(_2319);
    }
    else
    {
        _11737 = _11732;
    }
    if (_11737)
    {
        return 0.0;
    }
    float close = 1.0 - smoothstep(0.000600000028498470783233642578125, 0.00179999996908009052276611328125, length(fwidth(rest)));
    float _11750;
    if (close > 0.0)
    {
        float3 param = rest * 310.0;
        _11750 = (close * wetness) * smoothstep(0.1599999964237213134765625, 0.3400000035762786865234375, tissue(param));
    }
    else
    {
        _11750 = 0.0;
    }
    return _11750;
}

static inline __attribute__((always_inline))
float3 dented(thread const float3& n, thread const float& height, thread float3& offset)
{
    float3 x = dfdx(offset);
    float3 y = dfdy(offset);
    float3 across = cross(y, n);
    float3 along = cross(n, x);
    float area = dot(x, across);
    float3 slope = ((across * dfdx(height)) + (along * dfdy(height))) * sign(area);
    return fast::normalize((n * fast::max(abs(area), 9.9999999600419720025001879548654e-13)) - slope);
}

static inline __attribute__((always_inline))
float gorge(thread const float2& around, thread const float& dist)
{
    float depth = 1.0 - smoothstep(0.119999997317790985107421875, 0.519999980926513671875, around.x);
    return 1.0 - (((0.5 * depth) * (1.0 - around.y)) * (1.0 - smoothstep(24.0, 72.0, dist)));
}

static inline __attribute__((always_inline))
float3 fuzz(thread const float3& base, thread const float3& n, thread const float3& v, thread float& wetness)
{
    float edge = 1.0 - fast::clamp(dot(n, v), 0.0, 1.0);
    float3 param = base;
    return mix(float3(luma(param)), base, float3(0.60000002384185791015625)) * ((((0.550000011920928955078125 * (1.0 - wetness)) * edge) * edge) * edge);
}

static inline __attribute__((always_inline))
float3 lit(thread const float3& base, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& pore, constant Frame& _741, thread float& wetness, thread float3& softness, thread float& hairDepth, thread float& stockingCover, constant Draw& _2319, thread float2& secondary, thread float4& tint, thread float3& fiber)
{
    if (skinSurface(stockingCover, _2319))
    {
        float3 param = base;
        float3 param_1 = n;
        float3 param_2 = v;
        float3 param_3 = l;
        float param_4 = pore;
        float3 _12758 = skinLight(param, param_1, param_2, param_3, param_4, _741, softness, stockingCover, _2319, secondary, tint);
        return _12758;
    }
    float3 color = base * fast::max(dot(n, l), 0.0);
    if (_2319.surface == 18)
    {
        float3 param_5 = n;
        float3 param_6 = v;
        float3 param_7 = l;
        return color + float3(shoeGloss(param_5, param_6, param_7, _2319, secondary));
    }
    if (hair(_2319))
    {
        float3 param_8 = base;
        float3 param_9 = n;
        float3 param_10 = v;
        float3 param_11 = l;
        return color + hairSheen(param_8, param_9, param_10, param_11, hairDepth, secondary, fiber);
    }
    float3 _12799;
    if (cloth(stockingCover, _2319))
    {
        float3 param_12 = base;
        float3 param_13 = n;
        float3 param_14 = v;
        _12799 = color + ((fuzz(param_12, param_13, param_14, wetness) * _741.polish) * fast::max(dot(n, l) + 0.25, 0.0));
    }
    else
    {
        _12799 = color;
    }
    return _12799;
}

static inline __attribute__((always_inline))
float wetSheen(thread const float3& n, thread const float3& v, thread const float3& l, thread float& wetness, thread float& stockingCover, constant Draw& _2319)
{
    if (wetness <= 0.0)
    {
        return 0.0;
    }
    float facing = fast::max(dot(n, fast::normalize(v + l)), 0.0);
    float _11782;
    if (cloth(stockingCover, _2319))
    {
        _11782 = 0.070000000298023223876953125 * powr(facing, 18.0);
    }
    else
    {
        _11782 = (0.100000001490116119384765625 * powr(facing, 40.0)) + (0.3400000035762786865234375 * powr(facing, 260.0));
    }
    float spot = _11782;
    return (wetness * spot) * smoothstep(-0.0500000007450580596923828125, 0.25, dot(n, l));
}

static inline __attribute__((always_inline))
float3 wetMirror(thread const float3& n, thread const float3& v, thread const float& open, constant Frame& _741, thread float& wetness, thread float& stockingCover, constant Draw& _2319, thread float3& sunLight, thread float3& domeLight, thread float3& airLight)
{
    if (wetness <= 0.0)
    {
        return float3(0.0);
    }
    float edge = 1.0 - fast::clamp(dot(n, v), 0.0, 1.0);
    float share = 0.0199999995529651641845703125 + ((((0.319999992847442626953125 * edge) * edge) * edge) * edge);
    float3 param = reflect(-v, n);
    float param_1 = open;
    return ambientLight(param, param_1, _741, sunLight, domeLight, airLight) * ((wetness * (cloth(stockingCover, _2319) ? 0.5 : 1.0)) * share);
}

static inline __attribute__((always_inline))
float3 surroundingGloss(thread const float3& base, thread const float3& n, thread const float3& v, thread const float& open, constant Frame& _741, thread float& wetness, thread float& hairDepth, thread float& stockingCover, constant Draw& _2319, thread float2& secondary, thread float3& sunLight, thread float3& domeLight, thread float3& airLight)
{
    float3 param = reflect(-v, n);
    float param_1 = open;
    float3 image = ambientLight(param, param_1, _741, sunLight, domeLight, airLight);
    if (cloth(stockingCover, _2319))
    {
        float3 param_2 = base;
        float3 param_3 = n;
        float3 param_4 = v;
        return fuzz(param_2, param_3, param_4, wetness) * image;
    }
    float edge = 1.0 - fast::clamp(dot(n, v), 0.0, 1.0);
    float squared = edge * edge;
    if (skinSurface(stockingCover, _2319))
    {
        return image * (((0.0500000007450580596923828125 + (0.0599999986588954925537109375 * secondary.x)) + (0.119999997317790985107421875 * secondary.y)) + ((0.3400000035762786865234375 * squared) * squared));
    }
    float3 _11650;
    if (hair(_2319))
    {
        _11650 = image * ((0.02999999932944774627685546875 + ((0.119999997317790985107421875 * squared) * edge)) * hairDepth);
    }
    else
    {
        _11650 = float3(0.0);
    }
    return _11650;
}

static inline __attribute__((always_inline))
float4 throughWindows(constant Frame& _741, thread float3& position, texture3d<float> windowVolume, sampler windowVolumeSmplr)
{
    float3 q = (position - _741.skylight.xyz) / float3(144.0, 30.0, 144.0);
    float3 border = fast::clamp(float3(16.0, 7.0, 16.0) * fast::min(q, float3(1.0) - q), float3(0.0), float3(1.0));
    float _11882;
    if (q.y < 0.5)
    {
        _11882 = step(0.0, q.y);
    }
    else
    {
        _11882 = border.y;
    }
    float inside = fast::min(border.x, border.z) * _11882;
    float4 _11895;
    if (inside == 0.0)
    {
        _11895 = float4(0.0);
    }
    else
    {
        _11895 = windowVolume.sample(windowVolumeSmplr, float3(q.xz, q.y)) * inside;
    }
    return _11895;
}

static inline __attribute__((always_inline))
float daylightIn(thread const float4& stored)
{
    return fast::max(-stored.y, 0.0);
}

static inline __attribute__((always_inline))
float3 fromWindow(thread const float4& stored, thread const float& strength)
{
    float2 toward = stored.zw / float2(strength);
    return float3(toward.x, sqrt(fast::max(1.0 - dot(toward, toward), 0.0)), toward.y);
}

static inline __attribute__((always_inline))
LampRay daylightRay(constant Frame& _741, thread float& sheltered, thread float3& position, thread float3& sunLight, thread float3& domeLight, texture3d<float> windowVolume, sampler windowVolumeSmplr)
{
    LampRay ray = LampRay{ float3(0.0, 1.0, 0.0), float3(0.0) };
    bool _12006 = (_741.windowDay * sheltered) == 0.0;
    bool _12013;
    if (!_12006)
    {
        _12013 = _741.pass > 1;
    }
    else
    {
        _12013 = _12006;
    }
    if (_12013)
    {
        return ray;
    }
    float4 light = throughWindows(_741, position, windowVolume, windowVolumeSmplr);
    float4 param = light;
    float day = daylightIn(param);
    if (day < 0.0005000000237487256526947021484375)
    {
        return ray;
    }
    float4 param_1 = light;
    float param_2 = day;
    ray.direction = fromWindow(param_1, param_2);
    float straight = fast::max(dot(ray.direction.xz, float2(_741.sun[0], _741.sun[2])), 0.0);
    float3 view = domeLight + (sunLight * ((0.1599999964237213134765625 * fast::max(_741.sun[1u], 0.0)) + (0.2199999988079071044921875 * straight)));
    ray.energy = view * ((4.19999980926513671875 * sheltered) * day);
    return ray;
}

static inline __attribute__((always_inline))
float lampsBeside(thread const LampRay& daylight_1)
{
    float3 param = daylight_1.energy;
    return 1.0 - (0.85000002384185791015625 * smoothstep(0.0, 0.550000011920928955078125, luma(param)));
}

static inline __attribute__((always_inline))
uint4 lampCell(thread const int3& cell, thread const int& level0, const device Cells& _7596)
{
    return _7596.lampCells[cell.x + (64 * (cell.z + (64 * (cell.y + (16 * level0)))))];
}

static inline __attribute__((always_inline))
uint4 lampsNearby(thread float3& position, const device Cells& _7596, const device Lamps& _7623)
{
    if (((device float*)&_7623.lampGrid[0])[3u] == 0.0)
    {
        return uint4(4294967295u);
    }
    for (int i = 0; i < 2; i++)
    {
        int3 cell = int3(floor((position - _7623.lampGrid[i].xyz) / float3(((device float*)&_7623.lampGrid[i])[3u])));
        bool _7657 = all(cell >= int3(0));
        bool _7664;
        if (_7657)
        {
            _7664 = all(cell < int3(64, 16, 64));
        }
        else
        {
            _7664 = _7657;
        }
        if (_7664)
        {
            int3 param = cell;
            int param_1 = i;
            return lampCell(param, param_1, _7596);
        }
    }
    return uint4(4294967295u);
}

static inline __attribute__((always_inline))
int lampAt(thread const uint4& list, thread const int& i)
{
    return int((list[i >> 2] >> uint(8 * (i & 3))) & 255u);
}

static inline __attribute__((always_inline))
float lampOpen(thread const int& i, thread const float3& n, thread float3& position, const device Lamps& _7623, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float3 ray = position - float3(_7623.lamp[i].position);
    float3 size = abs(ray);
    ray += (n * (0.02999999932944774627685546875 + (0.0199999995529651641845703125 * fast::max(size.x, fast::max(size.y, size.z)))));
    size = abs(ray);
    float3 q = float3(ray.xy, ray.z);
    float face = 4.0;
    bool _7730 = size.x > size.y;
    bool _7738;
    if (_7730)
    {
        _7738 = size.x > size.z;
    }
    else
    {
        _7738 = _7730;
    }
    if (_7738)
    {
        q = float3(ray.yz, ray.x);
        face = 0.0;
    }
    else
    {
        if (size.y > size.z)
        {
            q = float3(ray.zx, ray.y);
            face = 2.0;
        }
    }
    if (q.z < 0.0)
    {
        face += 1.0;
    }
    else
    {
        q.x = -q.x;
    }
    float depth = abs(q.z);
    float2 uv = fast::clamp(((q.xy / float2(depth)) * 0.5) + float2(0.5), float2(0.00390625), float2(0.99609375));
    float2 place = float2(mod(_7623.lamp[i].place, 12.0), floor(_7623.lamp[i].place / 12.0));
    float compare = 0.5 + ((0.5 * (32.5 - (32.0 / ((depth * 0.9900000095367431640625) - 0.0199999995529651641845703125)))) / 31.5);
    float2 param = uv;
    float2 _7820 = renderUV(param);
    float4 _7828 = float4((place + _7820) / float2(12.0), face, compare);
    return spvDepthCast(lampShadow).sample_compare(lampShadowSmplr, _7828.xy, uint(rint(_7828.z)), _7828.w);
}

static inline __attribute__((always_inline))
float spotLobe(thread const float3& ray, thread const Spot& spot, thread const float3& right, thread const float3& up)
{
    float depth = dot(ray, spot.axis);
    if (depth <= 0.0199999995529651641845703125)
    {
        return 0.0;
    }
    float2 at = float2(dot(ray, right), dot(ray, up)) / float2(depth);
    float aside = abs(at.x) / spot.slope;
    if (spot.lift > spot.slope)
    {
        float away = length(at) / spot.slope;
        return exp(((-2.0) * away) * away) * (1.0 - smoothstep(0.699999988079071044921875, 1.0, away));
    }
    float below = (spot.lift + (0.2199999988079071044921875 * fast::clamp(at.x, 0.0, 0.23999999463558197021484375))) - at.y;
    float beam = (exp(((-11.0) * fast::max(below, 0.0)) - ((2.2000000476837158203125 * aside) * aside)) * depth) / (depth + 10.0);
    return (smoothstep(-0.0040000001899898052215576171875, 0.01400000043213367462158203125, below) * beam) * (1.0 - smoothstep(0.75, 1.0, aside));
}

static inline __attribute__((always_inline))
float twinLobe(thread const float3& ray, thread const Spot& spot, thread const float3& right, thread const float3& up)
{
    float3 param = ray + (right * spot.twin);
    Spot param_1 = spot;
    float3 param_2 = right;
    float3 param_3 = up;
    float3 param_4 = ray - (right * spot.twin);
    Spot param_5 = spot;
    float3 param_6 = right;
    float3 param_7 = up;
    return 0.5 * (spotLobe(param, param_1, param_2, param_3) + spotLobe(param_4, param_5, param_6, param_7));
}

static inline __attribute__((always_inline))
float spotOpen(thread const Spot& spot, thread float3& ray, thread const float3& n, thread const float3& right, thread const float3& up, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float near = 0.300000011920928955078125;
    float depth = dot(ray, spot.axis);
    ray += (n * (0.01200000010430812835693359375 + (0.0040000001899898052215576171875 * depth)));
    depth = dot(ray, spot.axis);
    float2 at = float2(dot(ray, right), dot(ray, up)) / float2(depth * spot.slope);
    bool _7988 = depth < near;
    bool _8000;
    if (!_7988)
    {
        _8000 = fast::max(abs(at.x), abs(at.y)) > 0.99500000476837158203125;
    }
    else
    {
        _8000 = _7988;
    }
    if (_8000)
    {
        return 1.0;
    }
    float2 place = float2(mod(spot.picture, 2.0), floor(spot.picture / 2.0));
    float compare = (spot.range / (spot.range - near)) * (1.0 - (near / ((depth * 0.99800002574920654296875) - 0.00999999977648258209228515625)));
    float2 param = (at * 0.5) + float2(0.5);
    float2 _8035 = renderUV(param);
    float4 _8042 = float4((place + _8035) / float2(2.0), 6.0, compare);
    return spvDepthCast(lampShadow).sample_compare(lampShadowSmplr, _8042.xy, uint(rint(_8042.z)), _8042.w);
}

static inline __attribute__((always_inline))
float spotShare(thread const int& i, thread const float3& way, thread const float3& n, const device Lamps& _7623, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float3 ray = -way;
    float depth = dot(ray, float3(_7623.spots[i].axis));
    float aside = dot(ray.xz, _7623.spots[i].right);
    bool _8064 = depth <= 0.0199999995529651641845703125;
    bool _8080;
    if (!_8064)
    {
        _8080 = abs(aside) > ((depth * _7623.spots[i].slope) + _7623.spots[i].twin);
    }
    else
    {
        _8080 = _8064;
    }
    if (_8080)
    {
        return 0.0;
    }
    Spot spot;
    spot.axis = float3(_7623.spots[i].axis);
    spot.stop = _7623.spots[i].stop;
    spot.slope = _7623.spots[i].slope;
    spot.lift = _7623.spots[i].lift;
    spot.twin = _7623.spots[i].twin;
    spot.picture = _7623.spots[i].picture;
    spot.shade = _7623.spots[i].shade;
    spot.range = _7623.spots[i].range;
    spot.right = _7623.spots[i].right;
    float3 right = float3(spot.right.x, 0.0, spot.right.y);
    float3 up = cross(right, spot.axis);
    if (dot(ray, up) > (depth * (fast::min(spot.lift, spot.slope) + 0.0599999986588954925537109375)))
    {
        return 0.0;
    }
    float3 param = ray;
    Spot param_1 = spot;
    float3 param_2 = right;
    float3 param_3 = up;
    float light = fast::max(twinLobe(param, param_1, param_2, param_3) - 0.00200000009499490261077880859375, 0.0);
    if (light == 0.0)
    {
        return 0.0;
    }
    float _8154;
    if (spot.shade > 0.0)
    {
        Spot param_4 = spot;
        float3 param_5 = ray;
        float3 param_6 = n;
        float3 param_7 = right;
        float3 param_8 = up;
        float _8167 = spotOpen(param_4, param_5, param_6, param_7, param_8, lampShadow, lampShadowSmplr);
        _8154 = _8167;
    }
    else
    {
        _8154 = 1.0;
    }
    float open = _8154;
    float walled = 1.0 - smoothstep(spot.stop + 0.300000011920928955078125, spot.stop + 0.60000002384185791015625, depth);
    return light * mix(walled, open, spot.shade);
}

static inline __attribute__((always_inline))
void lampPair(thread const int& a, thread int& b, thread const float3& n, thread LampRay& first, thread LampRay& second, thread float3& position, const device Lamps& _7623, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    bool paired = b != 255;
    if (!paired)
    {
        b = a;
    }
    float3 u = float3(_7623.lamp[a].position) - position;
    float3 w = float3(_7623.lamp[b].position) - position;
    float2 d2 = float2(dot(u, u), dot(w, w));
    float2 edge = d2 * float2(_7623.lamp[a].edge, _7623.lamp[b].edge);
    bool _8239;
    if (paired)
    {
        _8239 = edge.y < 1.0;
    }
    else
    {
        _8239 = paired;
    }
    bool2 valid = bool2(edge.x < 1.0, _8239);
    float2 shade = float2(_7623.lamp[a].shade, _7623.lamp[b].shade);
    bool _8257;
    if (valid.x)
    {
        _8257 = shade.x > 0.0;
    }
    else
    {
        _8257 = valid.x;
    }
    float _8258;
    if (_8257)
    {
        int param = a;
        float3 param_1 = n;
        _8258 = lampOpen(param, param_1, position, _7623, lampShadow, lampShadowSmplr);
    }
    else
    {
        _8258 = 1.0;
    }
    float left = _8258;
    bool _8276;
    if (valid.y)
    {
        _8276 = shade.y > 0.0;
    }
    else
    {
        _8276 = valid.y;
    }
    float _8277;
    if (_8276)
    {
        int param_2 = b;
        float3 param_3 = n;
        _8277 = lampOpen(param_2, param_3, position, _7623, lampShadow, lampShadowSmplr);
    }
    else
    {
        _8277 = 1.0;
    }
    float right = _8277;
    float2 inverseLength = rsqrt(fast::max(d2, float2(9.9999997473787516355514526367188e-05)));
    u *= inverseLength.x;
    w *= inverseLength.y;
    float2 falloff = float2(1.0) - (edge * edge);
    float2 energy = (falloff * falloff) / (float2(1.0) + (d2 * float2(_7623.lamp[a].core, _7623.lamp[b].core)));
    energy *= mix(float2(1.0), float2(left, right), shade);
    energy = select(float2(0.0), energy * 2.0, valid);
    bool _8335 = energy.x > 0.0;
    bool _8342;
    if (_8335)
    {
        _8342 = _7623.lamp[a].place < (-1.5);
    }
    else
    {
        _8342 = _8335;
    }
    if (_8342)
    {
        int param_4 = int((-1.5) - _7623.lamp[a].place);
        float3 param_5 = float3(_7623.lamp[a].position) - position;
        float3 param_6 = n;
        energy.x *= spotShare(param_4, param_5, param_6, _7623, lampShadow, lampShadowSmplr);
    }
    bool _8366 = energy.y > 0.0;
    bool _8373;
    if (_8366)
    {
        _8373 = _7623.lamp[b].place < (-1.5);
    }
    else
    {
        _8373 = _8366;
    }
    if (_8373)
    {
        int param_7 = int((-1.5) - _7623.lamp[b].place);
        float3 param_8 = float3(_7623.lamp[b].position) - position;
        float3 param_9 = n;
        energy.y *= spotShare(param_7, param_8, param_9, _7623, lampShadow, lampShadowSmplr);
    }
    first = LampRay{ u, float3(_7623.lamp[a].light) * energy.x };
    second = LampRay{ w, float3(_7623.lamp[b].light) * energy.y };
}

static inline __attribute__((always_inline))
void addLamp(thread const LampRay& ray, thread const float3& base, thread const float3& n, thread const float3& v, thread const float& pore, thread float3& total, thread float3& rgb, constant Frame& _741, thread float& wetness, thread float3& softness, thread float& hairDepth, thread float& stockingCover, constant Draw& _2319, thread float2& secondary, thread float4& tint, thread float3& fiber)
{
    float3 param = n;
    float3 param_1 = ray.direction;
    total += (ray.energy * (float3(0.180000007152557373046875) + (received(param, param_1, _741, softness, stockingCover, _2319) * 0.819999992847442626953125)));
    float3 param_2 = base;
    float3 param_3 = n;
    float3 param_4 = v;
    float3 param_5 = ray.direction;
    float param_6 = pore;
    float3 param_7 = n;
    float3 param_8 = v;
    float3 param_9 = ray.direction;
    rgb += (((base * 0.180000007152557373046875) + ((lit(param_2, param_3, param_4, param_5, param_6, _741, wetness, softness, hairDepth, stockingCover, _2319, secondary, tint, fiber) + float3(wetSheen(param_7, param_8, param_9, wetness, stockingCover, _2319))) * 0.819999992847442626953125)) * ray.energy);
}

static inline __attribute__((always_inline))
LampRay windowRay(constant Frame& _741, thread float3& position, texture3d<float> windowVolume, sampler windowVolumeSmplr)
{
    float night = _741.windowGlow * (1.0 - smoothstep(-0.119999997317790985107421875, 0.100000001490116119384765625, _741.skySun.y));
    LampRay ray = LampRay{ float3(0.0, 1.0, 0.0), float3(0.0) };
    if (night == 0.0)
    {
        return ray;
    }
    float4 light = throughWindows(_741, position, windowVolume, windowVolumeSmplr);
    float4 param = light;
    float day = daylightIn(param);
    float warm = fast::max(light.x - day, 0.0);
    float cool = fast::max(light.y, 0.0);
    if ((warm + cool) < 0.0005000000237487256526947021484375)
    {
        return ray;
    }
    float4 param_1 = light;
    float param_2 = (warm + cool) + day;
    ray.direction = fromWindow(param_1, param_2);
    ray.energy = ((float3(1.559999942779541015625, 0.85000002384185791015625, 0.37000000476837158203125) * warm) + (float3(0.709999978542327880859375, 0.959999978542327880859375, 1.16999995708465576171875) * cool)) * (2.2000000476837158203125 * night);
    return ray;
}

static inline __attribute__((always_inline))
bool unlit(constant Draw& _2319, thread float4& tint)
{
    bool _12827 = _2319.surface == 0;
    bool _12833;
    if (_12827)
    {
        _12833 = tint.w < 0.00999999977648258209228515625;
    }
    else
    {
        _12833 = _12827;
    }
    return _12833;
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _741 [[buffer(0)]], constant Draw& _2319 [[buffer(1)]], const device Lamps& _7623 [[buffer(2)]], const device Cells& _7596 [[buffer(3)]], texture2d<float> texture0 [[texture(0)]], texture2d_array<float> shadowMap [[texture(1)]], texture2d_array<float> shadowDepth [[texture(2)]], texture2d<float> noiseMap [[texture(3)]], texture3d<float> skyVolume [[texture(4)]], texture2d_array<float> lampShadow [[texture(5)]], texture2d<float> fabricSheet [[texture(6)]], texture3d<float> windowVolume [[texture(7)]], sampler texture0Smplr [[sampler(0)]], sampler shadowMapSmplr [[sampler(1)]], sampler shadowDepthSmplr [[sampler(2)]], sampler noiseMapSmplr [[sampler(3)]], sampler skyVolumeSmplr [[sampler(4)]], sampler lampShadowSmplr [[sampler(5)]], sampler fabricSheetSmplr [[sampler(6)]], sampler windowVolumeSmplr [[sampler(7)]], bool gl_FrontFacing [[front_facing]])
{
    rpc_main_out out = {};
    float4 weather = _741.weatherHere;
    float thunder = _741.storm.w;
    float wetness = 0.0;
    float3 softness = float3(0.0);
    float hairDepth = 1.0;
    float veil = 0.0;
    float3 veilLight = float3(0.0);
    float stockingCover = 0.0;
    float sheltered = 0.0;
    bool param = true;
    bool param_1 = _2319.cameraOwner != 0u;
    recordMotion(param, param_1, _741, in.offset, in.former, out.finalMotion);
    float3 param_2 = float3(0.0);
    float param_3 = 1.0;
    recordAlbedo(param_2, param_3, out.finalAlbedo);
    float3 position = in.offset + float3(_741.origin);
    float2 param_4 = position.xz;
    float3 sunLight;
    float3 domeLight;
    float3 zenithLight;
    float3 coverLight;
    float3 airLight;
    float3 lateLight;
    float3 emberLight;
    setDaylight(param_4, weather, _741, thunder, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight);
    float param_5;
    float3 _12987 = albedo(param_5, _741, stockingCover, in.offset, position, _2319, in.uv, in.rest, in.secondary, in.tint, in.normal, texture0, texture0Smplr, gl_FrontFacing, fabricSheet, fabricSheetSmplr);
    float opacity = param_5;
    float3 base = _12987;
    if (_741.pass == 1)
    {
        out.finalColor = float4(1.0);
        return out;
    }
    base *= hollow(stockingCover, _2319, in.tint);
    float3 n = fast::normalize(in.normal);
    bool _13005 = _2319.surface != 0;
    bool _13010;
    if (_13005)
    {
        _13010 = !gl_FrontFacing;
    }
    else
    {
        _13010 = _13005;
    }
    bool _13015;
    if (_13010)
    {
        _13015 = !hair(_2319);
    }
    else
    {
        _13015 = _13010;
    }
    if (_13015)
    {
        n = -n;
    }
    float3 param_6 = n;
    feelSkin(param_6, softness, in.offset);
    float3 v = -fast::normalize(in.offset);
    if (hair(_2319))
    {
        float3 param_7 = base;
        float3 param_8 = n;
        float3 param_9 = v;
        shadeHair(param_7, param_8, param_9, hairDepth, in.tint);
        base = param_7;
        n = param_8;
    }
    if (_2319.surface == 17)
    {
        float3 param_10 = base;
        float3 param_11 = n;
        float3 param_12 = v;
        float3 _13050 = mannequin(param_10, param_11, param_12, weather, _741, veil, veilLight, in.offset, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr, _2319, sunLight, domeLight, airLight, emberLight, skyVolume, skyVolumeSmplr);
        float3 param_13 = _13050;
        float param_14 = 1.0;
        float3 param_15 = airLight;
        float4 _13055 = developed(param_13, param_14, param_15, _741);
        out.finalColor = _13055;
        return out;
    }
    if (_741.pass >= 2)
    {
        float3 param_16 = base;
        float3 param_17 = n;
        float3 param_18 = v;
        float3 color = portrait(param_16, param_17, param_18, _741, softness, hairDepth, stockingCover, in.offset, shadowDepth, shadowDepthSmplr, _2319, in.rest, in.secondary, in.tint, in.fiber);
        if (_2319.surface == 3)
        {
            float3 param_19 = color;
            float3 param_20 = base;
            float3 param_21 = float3(1.0);
            color = eyeLight(param_19, param_20, param_21, in.uv);
        }
        out.finalColor = float4(color, opacity);
        return out;
    }
    float3 param_22 = base;
    float3 param_23 = n;
    soakSurface(param_22, param_23, wetness, stockingCover, _2319);
    base = param_22;
    float3 param_24 = float3(0.0);
    float2 around = surroundings(param_24, _741, position, skyVolume, skyVolumeSmplr);
    float open = around.x;
    sheltered = around.y * (1.0 - open);
    float3 param_25 = n;
    float param_26 = sunlight(param_25, weather, _741, in.offset, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr);
    float3 key = sunLight * besideShade(param_26, _741, stockingCover, _2319);
    float3 param_27 = n;
    float3 glow = sunLight * sunThrough(param_27, weather, _741, stockingCover, in.offset, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr, _2319);
    bool _13120 = skinSurface(stockingCover, _2319);
    bool _13125;
    if (!_13120)
    {
        _13125 = cloth(stockingCover, _2319);
    }
    else
    {
        _13125 = _13120;
    }
    float _13126;
    if (_13125)
    {
        _13126 = pores(in.rest);
    }
    else
    {
        _13126 = 0.0;
    }
    float grain_1 = _13126;
    float pore = skinSurface(stockingCover, _2319) ? grain_1 : 0.0;
    bool _13137 = !hair(_2319);
    bool _13145;
    if (_13137)
    {
        _13145 = fast::max(_741.polish, wetness) > 0.0;
    }
    else
    {
        _13145 = _13137;
    }
    if (_13145)
    {
        float3 param_28 = n;
        float param_29 = ((9.0000001364387571811676025390625e-05 * _741.polish) * grain_1) + (0.000349999987520277500152587890625 * beads(wetness, stockingCover, _2319, in.rest));
        n = dented(param_28, param_29, in.offset);
    }
    float3 param_30 = n;
    float param_31 = open;
    float2 param_32 = around;
    float param_33 = length(in.offset);
    float3 dome = ambientLight(param_30, param_31, _741, sunLight, domeLight, airLight) * gorge(param_32, param_33);
    float3 param_34 = n;
    float3 param_35 = float3(_741.sun);
    float3 total = (dome + (key * received(param_34, param_35, _741, softness, stockingCover, _2319))) + glow;
    float3 param_36 = base;
    float3 param_37 = n;
    float3 param_38 = v;
    float3 param_39 = float3(_741.sun);
    float param_40 = pore;
    float3 param_41 = n;
    float3 param_42 = v;
    float3 param_43 = float3(_741.sun);
    float3 param_44 = n;
    float3 param_45 = v;
    float param_46 = open;
    float3 rgb = ((base * (dome + glow)) + ((lit(param_36, param_37, param_38, param_39, param_40, _741, wetness, softness, hairDepth, stockingCover, _2319, in.secondary, in.tint, in.fiber) + float3(wetSheen(param_41, param_42, param_43, wetness, stockingCover, _2319))) * key)) + wetMirror(param_44, param_45, param_46, _741, wetness, stockingCover, _2319, sunLight, domeLight, airLight);
    if (_741.polish > 0.0)
    {
        float3 param_47 = base;
        float3 param_48 = n;
        float3 param_49 = v;
        float param_50 = open;
        rgb += surroundingGloss(param_47, param_48, param_49, param_50, _741, wetness, hairDepth, stockingCover, _2319, in.secondary, sunLight, domeLight, airLight);
    }
    LampRay daylight_1 = daylightRay(_741, sheltered, position, sunLight, domeLight, windowVolume, windowVolumeSmplr);
    LampRay param_51 = daylight_1;
    float lamps = lampsBeside(param_51);
    uint4 nearby = lampsNearby(position, _7596, _7623);
    LampRay param_59;
    LampRay param_60;
    for (int i = 0; i < 16; i += 2)
    {
        uint4 param_52 = nearby;
        int param_53 = i;
        int a = lampAt(param_52, param_53);
        if (a == 255)
        {
            break;
        }
        uint4 param_54 = nearby;
        int param_55 = i + 1;
        int b = lampAt(param_54, param_55);
        int param_56 = a;
        int param_57 = b;
        float3 param_58 = n;
        lampPair(param_56, param_57, param_58, param_59, param_60, position, _7623, lampShadow, lampShadowSmplr);
        LampRay first = param_59;
        LampRay second = param_60;
        first.energy *= lamps;
        second.energy *= lamps;
        LampRay param_61 = first;
        float3 param_62 = base;
        float3 param_63 = n;
        float3 param_64 = v;
        float param_65 = pore;
        float3 param_66 = total;
        float3 param_67 = rgb;
        addLamp(param_61, param_62, param_63, param_64, param_65, param_66, param_67, _741, wetness, softness, hairDepth, stockingCover, _2319, in.secondary, in.tint, in.fiber);
        total = param_66;
        rgb = param_67;
        if (b == 255)
        {
            break;
        }
        LampRay param_68 = second;
        float3 param_69 = base;
        float3 param_70 = n;
        float3 param_71 = v;
        float param_72 = pore;
        float3 param_73 = total;
        float3 param_74 = rgb;
        addLamp(param_68, param_69, param_70, param_71, param_72, param_73, param_74, _741, wetness, softness, hairDepth, stockingCover, _2319, in.secondary, in.tint, in.fiber);
        total = param_73;
        rgb = param_74;
    }
    LampRay param_75 = windowRay(_741, position, windowVolume, windowVolumeSmplr);
    float3 param_76 = base;
    float3 param_77 = n;
    float3 param_78 = v;
    float param_79 = pore;
    float3 param_80 = total;
    float3 param_81 = rgb;
    addLamp(param_75, param_76, param_77, param_78, param_79, param_80, param_81, _741, wetness, softness, hairDepth, stockingCover, _2319, in.secondary, in.tint, in.fiber);
    total = param_80;
    rgb = param_81;
    LampRay param_82 = daylight_1;
    float3 param_83 = base;
    float3 param_84 = n;
    float3 param_85 = v;
    float param_86 = pore;
    float3 param_87 = total;
    float3 param_88 = rgb;
    addLamp(param_82, param_83, param_84, param_85, param_86, param_87, param_88, _741, wetness, softness, hairDepth, stockingCover, _2319, in.secondary, in.tint, in.fiber);
    total = param_87;
    rgb = param_88;
    float3 param_89 = total;
    rgb *= (tone(param_89) / fast::max(total, float3(9.9999997473787516355514526367188e-05)));
    if (unlit(_2319, in.tint))
    {
        rgb = in.tint.xyz;
    }
    bool _13389 = skinSurface(stockingCover, _2319);
    bool _13394;
    if (!_13389)
    {
        _13394 = hair(_2319);
    }
    else
    {
        _13394 = _13389;
    }
    if (_13394)
    {
        float3 param_90 = rgb;
        rgb = softHighlights(param_90);
    }
    if (_2319.surface == 3)
    {
        float3 param_91 = total * 1.60000002384185791015625;
        float3 param_92 = rgb;
        float3 param_93 = base;
        float3 param_94 = mix(float3(1.0), fast::min(tone(param_91), float3(1.0)), float3(_741.polish));
        rgb = eyeLight(param_92, param_93, param_94, in.uv);
    }
    float param_95 = length(in.offset);
    float3 _13424 = hazeAt(param_95, _741, veil, veilLight, position);
    float3 haze = _13424;
    if (!unlit(_2319, in.tint))
    {
        float3 param_96 = ((base * 0.800000011920928955078125) * base) * (float3(1.0) - haze);
        float param_97 = opacity;
        recordAlbedo(param_96, param_97, out.finalAlbedo);
    }
    float3 param_98 = -v;
    float3 param_99 = airColor(param_98, weather, _741, veil, veilLight, sunLight, airLight, emberLight);
    float3 param_100 = mix(rgb, display(param_99), haze);
    float param_101 = opacity;
    float3 param_102 = airLight;
    float4 _13455 = developed(param_100, param_101, param_102, _741);
    out.finalColor = _13455;
    return out;
}
