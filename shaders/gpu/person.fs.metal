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
    float4 weather;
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
    float4 contact[64];
};

struct Draw
{
    float4 colDiffuse;
    float4 detail;
    int surface;
    float soak;
    float4 blend;
};

struct Cells
{
    uint4 lampCells[1];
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
    float spare;
};

struct Lamps
{
    float4 lampGrid[2];
    Lamp lamp[255];
};

constant spvUnsafeArray<float3, 7> _1519 = spvUnsafeArray<float3, 7>({ float3(0.930000007152557373046875, 0.75, 0.5099999904632568359375), float3(0.62999999523162841796875, 0.3400000035762786865234375, 0.1599999964237213134765625), float3(0.60000002384185791015625, 0.3499999940395355224609375, 0.4900000095367431640625), float3(0.37000000476837158203125, 0.1599999964237213134765625, 0.3400000035762786865234375), float3(0.37000000476837158203125, 0.4900000095367431640625, 0.36000001430511474609375), float3(0.1500000059604644775390625, 0.23000000417232513427734375, 0.37999999523162841796875), float3(0.20000000298023223876953125, 0.180000007152557373046875, 0.20999999344348907470703125) });
constant spvUnsafeArray<float3, 3> _1686 = spvUnsafeArray<float3, 3>({ float3(1.0, 0.5099999904632568359375, 0.2800000011920928955078125), float3(0.930000007152557373046875, 0.2899999916553497314453125, 0.4000000059604644775390625), float3(0.810000002384185791015625, 0.20000000298023223876953125, 0.10999999940395355224609375) });
constant spvUnsafeArray<float3, 7> _1732 = spvUnsafeArray<float3, 7>({ float3(0.85000002384185791015625, 0.38999998569488525390625, 0.4600000083446502685546875), float3(0.89999997615814208984375, 0.3300000131130218505859375, 0.23999999463558197021484375), float3(0.75, 0.085000000894069671630859375, 0.12999999523162841796875), float3(0.63999998569488525390625, 0.119999997317790985107421875, 0.319999992847442626953125), float3(0.430000007152557373046875, 0.064999997615814208984375, 0.10999999940395355224609375), float3(0.62999999523162841796875, 0.2899999916553497314453125, 0.25), float3(0.4199999868869781494140625, 0.12999999523162841796875, 0.300000011920928955078125) });
constant spvUnsafeArray<float4, 132> _4393 = spvUnsafeArray<float4, 132>({ float4(64.0, 64.0, 128.0, 10.0), float4(192.0, 64.0, 128.0, 10.0), float4(64.0, 192.0, 128.0, 12.0), float4(192.0, 192.0, 128.0, 10.0), float4(896.0, 128.0, 256.0, 4.0), float4(320.0, 64.0, 128.0, 10.0), float4(448.0, 64.0, 128.0, 10.0), float4(320.0, 192.0, 128.0, 10.0), float4(128.0, 384.0, 256.0, 5.0), float4(384.0, 384.0, 256.0, 4.5), float4(640.0, 384.0, 256.0, 4.0), float4(768.0, 768.0, 512.0, 7.0), float4(128.0, 640.0, 256.0, 6.0), float4(384.0, 640.0, 256.0, 5.0), float4(128.0, 896.0, 256.0, 6.0), float4(384.0, 896.0, 256.0, 5.0), float4(1152.0, 128.0, 256.0, 6.0), float4(1408.0, 128.0, 256.0, 6.0), float4(1664.0, 128.0, 256.0, 6.0), float4(1920.0, 128.0, 256.0, 6.0), float4(1152.0, 384.0, 256.0, 6.0), float4(1408.0, 384.0, 256.0, 6.0), float4(1664.0, 384.0, 256.0, 7.0), float4(64.0, 1088.0, 128.0, 3.0), float4(192.0, 1088.0, 128.0, 3.0), float4(320.0, 1088.0, 128.0, 5.0), float4(448.0, 1088.0, 128.0, 4.0), float4(576.0, 1088.0, 128.0, 5.0), float4(704.0, 1088.0, 128.0, 6.0), float4(832.0, 1088.0, 128.0, 7.0), float4(960.0, 1088.0, 128.0, 4.0), float4(1088.0, 1088.0, 128.0, 6.0), float4(1216.0, 1088.0, 128.0, 8.0), float4(1344.0, 1088.0, 128.0, 5.0), float4(1472.0, 1088.0, 128.0, 7.0), float4(1600.0, 1088.0, 128.0, 5.0), float4(1920.0, 384.0, 256.0, 5.0), float4(1152.0, 640.0, 256.0, 6.0), float4(1408.0, 640.0, 256.0, 5.0), float4(1664.0, 640.0, 256.0, 4.0), float4(1728.0, 1088.0, 128.0, 5.0), float4(1856.0, 1088.0, 128.0, 6.0), float4(1984.0, 1088.0, 128.0, 7.0), float4(64.0, 1216.0, 128.0, 5.0), float4(192.0, 1216.0, 128.0, 6.0), float4(320.0, 1216.0, 128.0, 6.0), float4(448.0, 1216.0, 128.0, 5.0), float4(576.0, 1216.0, 128.0, 5.0), float4(704.0, 1216.0, 128.0, 6.0), float4(832.0, 1216.0, 128.0, 5.0), float4(1920.0, 640.0, 256.0, 7.0), float4(1152.0, 896.0, 256.0, 5.0), float4(1408.0, 896.0, 256.0, 5.0), float4(1664.0, 896.0, 256.0, 6.0), float4(1920.0, 896.0, 256.0, 5.0), float4(960.0, 1216.0, 128.0, 5.0), float4(1088.0, 1216.0, 128.0, 6.0), float4(1216.0, 1216.0, 128.0, 5.0), float4(1344.0, 1216.0, 128.0, 6.0), float4(1472.0, 1216.0, 128.0, 6.0), float4(1600.0, 1216.0, 128.0, 5.0), float4(1728.0, 1216.0, 128.0, 5.0), float4(1856.0, 1216.0, 128.0, 7.0), float4(1984.0, 1216.0, 128.0, 6.0), float4(128.0, 2432.0, 256.0, 5.5), float4(384.0, 2432.0, 256.0, 6.0), float4(640.0, 2432.0, 256.0, 6.0), float4(896.0, 2432.0, 256.0, 5.5), float4(1152.0, 2432.0, 256.0, 4.5), float4(1408.0, 2432.0, 256.0, 6.0), float4(1664.0, 2432.0, 256.0, 5.5), float4(1920.0, 2432.0, 256.0, 5.0), float4(128.0, 2688.0, 256.0, 7.0), float4(384.0, 2688.0, 256.0, 3.0), float4(640.0, 2688.0, 256.0, 5.0), float4(896.0, 2688.0, 256.0, 2.7000000476837158203125), float4(1152.0, 2688.0, 256.0, 2.5), float4(1408.0, 2688.0, 256.0, 2.599999904632568359375), float4(1664.0, 2688.0, 256.0, 2.7999999523162841796875), float4(1920.0, 2688.0, 256.0, 3.5), float4(64.0, 3904.0, 128.0, 10.0), float4(192.0, 3904.0, 128.0, 10.0), float4(320.0, 3904.0, 128.0, 8.0), float4(448.0, 3904.0, 128.0, 9.0), float4(576.0, 3904.0, 128.0, 8.0), float4(704.0, 3904.0, 128.0, 8.0), float4(832.0, 3904.0, 128.0, 6.0), float4(960.0, 3904.0, 128.0, 5.0), float4(128.0, 2944.0, 256.0, 6.0), float4(384.0, 2944.0, 256.0, 5.0), float4(640.0, 2944.0, 256.0, 5.0), float4(896.0, 2944.0, 256.0, 5.0), float4(1152.0, 2944.0, 256.0, 7.0), float4(1408.0, 2944.0, 256.0, 6.0), float4(1664.0, 2944.0, 256.0, 5.0), float4(1920.0, 2944.0, 256.0, 5.0), float4(128.0, 3200.0, 256.0, 5.0), float4(384.0, 3200.0, 256.0, 4.5), float4(640.0, 3200.0, 256.0, 4.0), float4(896.0, 3200.0, 256.0, 5.0), float4(1152.0, 3200.0, 256.0, 3.5), float4(1408.0, 3200.0, 256.0, 4.0), float4(1664.0, 3200.0, 256.0, 5.0), float4(1920.0, 3200.0, 256.0, 5.0), float4(64.0, 4032.0, 128.0, 3.5), float4(192.0, 4032.0, 128.0, 5.0), float4(320.0, 4032.0, 128.0, 4.0), float4(448.0, 4032.0, 128.0, 3.5), float4(576.0, 4032.0, 128.0, 4.0), float4(704.0, 4032.0, 128.0, 4.0), float4(832.0, 4032.0, 128.0, 4.0), float4(960.0, 4032.0, 128.0, 5.0), float4(128.0, 3456.0, 256.0, 2.0), float4(384.0, 3456.0, 256.0, 3.0), float4(640.0, 3456.0, 256.0, 2.0), float4(896.0, 3456.0, 256.0, 3.0), float4(1152.0, 3456.0, 256.0, 4.0), float4(1408.0, 3456.0, 256.0, 3.0), float4(1664.0, 3456.0, 256.0, 2.2000000476837158203125), float4(1920.0, 3456.0, 256.0, 3.5), float4(128.0, 3712.0, 256.0, 3.0), float4(384.0, 3712.0, 256.0, 3.5), float4(640.0, 3712.0, 256.0, 3.5), float4(896.0, 3712.0, 256.0, 3.5), float4(1152.0, 3712.0, 256.0, 3.0), float4(1408.0, 3712.0, 256.0, 3.5), float4(1664.0, 3712.0, 256.0, 3.5), float4(1920.0, 3712.0, 256.0, 4.0), float4(448.0, 192.0, 128.0, 12.0), float4(576.0, 64.0, 128.0, 12.0), float4(896.0, 384.0, 256.0, 12.0), float4(704.0, 64.0, 128.0, 28.0) });
constant spvUnsafeArray<float, 16> _7495 = spvUnsafeArray<float, 16>({ 0.017999999225139617919921875, 0.0419999994337558746337890625, 0.0280000008642673492431640625, 0.0570000000298023223876953125, 0.061999998986721038818359375, 0.0719999969005584716796875, 0.07400000095367431640625, 0.0379999987781047821044921875, 0.0599999986588954925537109375, 0.02199999988079071044921875, 0.054999999701976776123046875, 0.0460000000894069671630859375, 0.0320000015199184417724609375, 0.0430000014603137969970703125, 0.06599999964237213134765625, 0.0 });
constant spvUnsafeArray<float, 34> _9007 = spvUnsafeArray<float, 34>({ 0.14200000464916229248046875, 0.254000008106231689453125, 0.361999988555908203125, 0.430000007152557373046875, 0.500999987125396728515625, 0.568000018596649169921875, 0.614000022411346435546875, 0.711000025272369384765625, 0.662000000476837158203125, 0.68599998950958251953125, 0.591000020503997802734375, 0.790000021457672119140625, 0.1739999949932098388671875, 0.21199999749660491943359375, 0.3079999983310699462890625, 0.397000014781951904296875, 0.46700000762939453125, 0.537000000476837158203125, 0.638000011444091796875, 0.7469999790191650390625, 1.08000004291534423828125, 1.08000004291534423828125, 0.4839999973773956298828125, 0.60399997234344482421875, 0.412000000476837158203125, 0.4930000007152557373046875, 0.453000009059906005859375, 0.323000013828277587890625, 0.566999971866607666015625, 0.513000011444091796875, 0.472999989986419677734375, 0.52600002288818359375, 0.462999999523162841796875, 0.6549999713897705078125 });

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
    float3 former [[user(locn7)]];
};

static inline __attribute__((always_inline))
void recordMotion(thread const bool& lasting, constant Frame& _593, thread float3& offset, thread float3& former, thread float2& finalMotion)
{
    float4 now = _593.viewProjection * float4(offset, 1.0);
    float4 before = _593.previousView * float4(former, 1.0);
    bool _622 = _593.tracking > 0.0;
    bool _629;
    if (_622)
    {
        _629 = before.w > 0.00999999977648258209228515625;
    }
    else
    {
        _629 = _622;
    }
    bool known = _629;
    float2 _632;
    if (known)
    {
        _632 = (((now.xy / float2(now.w)) - _593.jitter) - (before.xy / float2(before.w))) * 0.5;
    }
    else
    {
        _632 = float2(0.0);
    }
    float2 travel = _632;
    finalMotion = select(float2(4.0), travel, bool2(lasting));
}

static inline __attribute__((always_inline))
void recordAlbedo(thread const float3& reflected, thread const float& cover, thread float4& finalAlbedo)
{
    finalAlbedo = float4(sqrt(fast::clamp(reflected, float3(0.0), float3(1.0))), cover);
}

static inline __attribute__((always_inline))
float3 sunColor(constant Frame& _593)
{
    float height = fast::max(_593.skySun.y, 0.0);
    float path = (1.0 / (height + (0.02500000037252902984619140625 * exp((-11.0) * height)))) - 1.0;
    float3 day = float3(3.0, 2.8599998950958251953125, 2.61999988555908203125) * exp(float3(0.039999999105930328369140625, 0.087999999523162841796875, 0.185000002384185791015625) * (-path));
    float3 key = (day * smoothstep(0.0, 0.07500000298023223876953125, _593.skySun.y)) + (float3(0.0540000014007091522216796875, 0.082999996840953826904296875, 0.14200000464916229248046875) * smoothstep(0.0, 0.14000000059604644775390625, -_593.skySun.y));
    return (key * (1.0 - (0.949999988079071044921875 * _593.weather.x))) * (1.0 - (0.75 * _593.weather.z));
}

static inline __attribute__((always_inline))
float daylight(constant Frame& _593)
{
    return smoothstep(-0.1500000059604644775390625, 0.20999999344348907470703125, _593.skySun.y);
}

static inline __attribute__((always_inline))
float dusk(constant Frame& _593)
{
    return (1.0 - smoothstep(0.0, 0.4600000083446502685546875, abs(_593.skySun.y))) * (1.0 - _593.weather.x);
}

static inline __attribute__((always_inline))
float3 domeColor(constant Frame& _593)
{
    float day = daylight(_593);
    float3 clear = mix(float3(0.0280000008642673492431640625, 0.0439999997615814208984375, 0.09399999678134918212890625), float3(0.449999988079071044921875, 0.5299999713897705078125, 0.660000026226043701171875), float3(day)) + (float3(0.104999996721744537353515625, 0.02999999932944774627685546875, 0.01200000010430812835693359375) * dusk(_593));
    float3 cover = mix(float3(0.04500000178813934326171875, 0.056000001728534698486328125, 0.07999999821186065673828125), float3(0.7200000286102294921875, 0.7599999904632568359375, 0.819999992847442626953125), float3(day));
    return mix(clear, cover, float3(fast::max(_593.weather.x, 0.699999988079071044921875 * _593.weather.z))) * (1.0 - (0.2199999988079071044921875 * _593.weather.y));
}

static inline __attribute__((always_inline))
float3 horizonColor(constant Frame& _593)
{
    float day = daylight(_593);
    float3 clear = mix(float3(0.00650000013411045074462890625, 0.01200000010430812835693359375, 0.02899999916553497314453125), float3(0.579999983310699462890625, 0.920000016689300537109375, 1.2799999713897705078125), float3(day)) + ((float3(0.4199999868869781494140625, 0.100000001490116119384765625, -0.1599999964237213134765625) * dusk(_593)) * day);
    float3 cover = mix(float3(0.008000000379979610443115234375, 0.010999999940395355224609375, 0.0170000009238719940185546875), float3(0.569999992847442626953125, 0.62999999523162841796875, 0.680000007152557373046875), float3(day));
    return mix(clear, cover, float3(fast::clamp((_593.weather.x * 0.85000002384185791015625) + (_593.weather.z * 0.5), 0.0, 1.0))) * (1.0 - (0.25 * _593.weather.y));
}

static inline __attribute__((always_inline))
float3 zenithColor(constant Frame& _593)
{
    float3 clear = mix(float3(0.001599999959580600261688232421875, 0.00319999991916120052337646484375, 0.011500000022351741790771484375), float3(0.02999999932944774627685546875, 0.2150000035762786865234375, 0.7400000095367431640625), float3(daylight(_593)));
    return mix(clear, horizonColor(_593) * 0.89999997615814208984375, float3(fast::max(smoothstep(0.3499999940395355224609375, 1.0, _593.weather.x), 0.800000011920928955078125 * _593.weather.z)));
}

static inline __attribute__((always_inline))
void setDaylight(constant Frame& _593, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& zenithLight)
{
    sunLight = sunColor(_593);
    domeLight = domeColor(_593);
    airLight = horizonColor(_593);
    zenithLight = zenithColor(_593);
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
    float _1790 = grain(param);
    float3 param_1 = i + float3(1.0, 0.0, 0.0);
    float _1795 = grain(param_1);
    float3 param_2 = i + float3(0.0, 1.0, 0.0);
    float _1800 = grain(param_2);
    float3 param_3 = i + float3(1.0, 1.0, 0.0);
    float _1805 = grain(param_3);
    float4 a = float4(_1790, _1795, _1800, _1805);
    i.z += 1.0;
    float3 param_4 = i;
    float _1814 = grain(param_4);
    float3 param_5 = i + float3(1.0, 0.0, 0.0);
    float _1818 = grain(param_5);
    float3 param_6 = i + float3(0.0, 1.0, 0.0);
    float _1822 = grain(param_6);
    float3 param_7 = i + float3(1.0, 1.0, 0.0);
    float _1826 = grain(param_7);
    float4 b = float4(_1814, _1818, _1822, _1826);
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
float3 shortsColor(thread float3& cloth, constant Draw& _1267, thread float2& uv)
{
    float waist = uv.x;
    float hem = uv.y;
    if (_1267.detail.w == 3.0)
    {
        float param = hem;
        float param_1 = 0.03599999845027923583984375;
        float stripe = smoothstep(-0.1500000059604644775390625, 0.20000000298023223876953125, layerRib(param, param_1));
        cloth = mix(cloth, float3(0.7799999713897705078125, 0.810000002384185791015625, 0.819999992847442626953125), float3(stripe));
    }
    float3 elastic = _1267.colDiffuse.xyz * 0.680000007152557373046875;
    float tape = fast::max(smoothstep(-0.001000000047497451305389404296875, 0.001000000047497451305389404296875, waist), 1.0 - smoothstep(-0.00200000009499490261077880859375, 0.0, hem));
    cloth = mix(cloth, elastic, float3(tape));
    float param_2 = hem - 0.0030000000260770320892333984375;
    float param_3 = 0.0007999999797903001308441162109375;
    float param_4 = waist + 0.0030000000260770320892333984375;
    float param_5 = 0.0007999999797903001308441162109375;
    float seam = layerLine(param_2, param_3) + layerLine(param_4, param_5);
    cloth *= (1.0 - (0.23000000417232513427734375 * seam));
    if (_1267.detail.w != 5.0)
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
float3 sockColor(thread float3& cloth, constant Draw& _1267, thread float2& uv, thread float3& rest)
{
    float band = smoothstep(-0.001000000047497451305389404296875, 0.00200000009499490261077880859375, uv.y);
    float param = rest.x + rest.z;
    float param_1 = 0.0040000001899898052215576171875;
    cloth *= ((1.0 - (0.14000000059604644775390625 * band)) + ((0.07999999821186065673828125 * band) * layerRib(param, param_1)));
    if (_1267.detail.w == 8.0)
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
float3 gloveColor(thread float3& cloth, thread const float& grain_1, constant Frame& _593, thread float3& position, constant Draw& _1267, thread float2& uv, thread float3& rest, thread float3& normal)
{
    float cuff = 1.0 - smoothstep(-0.0320000015199184417724609375, -0.02999999932944774627685546875, uv.y);
    float param = uv.y + 0.02500000037252902984619140625;
    float param_1 = 0.0013999999500811100006103515625;
    cloth *= ((1.0 - (0.23000000417232513427734375 * cuff)) - (0.2199999988079071044921875 * layerLine(param, param_1)));
    if (_1267.detail.w == 11.0)
    {
        float param_2 = uv.x + (0.449999988079071044921875 * abs(rest.z));
        float param_3 = 0.0030000000260770320892333984375;
        float rib = layerRib(param_2, param_3);
        return cloth * ((1.0 + (0.1500000059604644775390625 * rib)) + (0.2599999904632568359375 * grain_1));
    }
    float grazing = 1.0 - abs(dot(fast::normalize(normal), fast::normalize(float3(_593.eye) - position)));
    return cloth + ((float3(0.10999999940395355224609375, 0.119999997317790985107421875, 0.12999999523162841796875) * grazing) * grazing);
}

static inline __attribute__((always_inline))
float3 layerColor(constant Frame& _593, thread float3& position, constant Draw& _1267, thread float2& uv, thread float3& rest, thread float2& secondary, thread float3& normal, texture2d<float> texture0, sampler texture0Smplr)
{
    if (_593.pass == 1)
    {
        return float3(1.0);
    }
    if (_1267.detail.w >= 12.0)
    {
        float3 leather = texture0.sample(texture0Smplr, uv).xyz;
        bool _2690 = _1267.detail.w == 12.0;
        bool _2697;
        if (!_2690)
        {
            _2697 = secondary.x > 0.5;
        }
        else
        {
            _2697 = _2690;
        }
        if (_2697)
        {
            return leather;
        }
        float light = dot(leather, float3(0.23000000417232513427734375, 0.62999999523162841796875, 0.14000000059604644775390625));
        return _1267.colDiffuse.xyz * (0.5 + (0.4199999868869781494140625 * sqrt(fast::min(1.89999997615814208984375, light * 34.0))));
    }
    float close = 1.0 - smoothstep(0.001000000047497451305389404296875, 0.0040000001899898052215576171875, length(fwidth(rest)));
    float _2728;
    if (close > 0.0)
    {
        float3 param = rest * 770.0;
        _2728 = tissue(param) * close;
    }
    else
    {
        _2728 = 0.0;
    }
    float fiber = _2728;
    float3 cloth = _1267.colDiffuse.xyz * (1.0 + (0.17000000178813934326171875 * fiber));
    if (_1267.detail.w <= 5.0)
    {
        float3 param_1 = cloth;
        float3 _2755 = shortsColor(param_1, _1267, uv);
        return _2755;
    }
    if (_1267.detail.w <= 8.0)
    {
        float3 param_2 = cloth;
        float3 _2764 = sockColor(param_2, _1267, uv, rest);
        return _2764;
    }
    float3 param_3 = cloth;
    float param_4 = fiber;
    float3 _2770 = gloveColor(param_3, param_4, _593, position, _1267, uv, rest, normal);
    return _2770;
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
    bool _2865 = (id == 10) || (id == 11);
    bool _2876;
    if (!_2865)
    {
        _2876 = (id >= 37) && (id <= 40);
    }
    else
    {
        _2876 = _2865;
    }
    bool _2887;
    if (!_2876)
    {
        _2887 = (id >= 97) && (id <= 104);
    }
    else
    {
        _2887 = _2876;
    }
    if (_2887)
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
    bool _2960 = (id == 12) || (id == 131);
    bool _2970;
    if (!_2960)
    {
        _2970 = (id >= 17) && (id <= 23);
    }
    else
    {
        _2970 = _2960;
    }
    bool _2981;
    if (!_2970)
    {
        _2981 = (id >= 93) && (id <= 96);
    }
    else
    {
        _2981 = _2970;
    }
    if (_2981)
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
float3 shiftPanel(thread const int& role, thread const float3& fabric, thread const float& along, constant Draw& _1267, thread float3& rest)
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
        float3 yarn = select(float3(0.839999973773956298828125, 0.100000001490116119384765625, 0.2700000107288360595703125), float3(0.100000001490116119384765625, 0.07999999821186065673828125, 0.14000000059604644775390625), bool3(_1267.colDiffuse.x > 0.4799999892711639404296875));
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
float3 knitSock(thread const int& style, thread float3& cloth, thread const bool& second, constant Draw& _1267, thread float2& uv, thread float3& rest)
{
    float2 radial = float2(abs(rest.x) - (second ? 0.18199999630451202392578125 : 0.203999996185302734375), (second ? 0.120999999344348907470703125 : 0.1369999945163726806640625) - uv.x);
    float u = precise::atan2(radial.x, radial.y) * 0.15915493667125701904296875;
    float h = uv.y;
    float cuff = smoothstep(-0.00200000009499490261077880859375, 0.001000000047497451305389404296875, h);
    float toe = 1.0 - smoothstep(-0.02099999971687793731689453125, -0.017999999225139617919921875, uv.x);
    float heel = smoothstep(0.115000002086162567138671875, 0.119999997317790985107421875, uv.x - (0.540000021457672119140625 * (h + 0.20000000298023223876953125)));
    float3 cream = float3(0.939999997615814208984375, 0.87999999523162841796875, 0.730000019073486328125);
    float3 ink = float3(0.0900000035762786865234375, 0.07999999821186065673828125, 0.14000000059604644775390625);
    float3 yarn = select(cream, ink, bool3(dot(_1267.colDiffuse.xyz, float3(0.2599999904632568359375, 0.62999999523162841796875, 0.10999999940395355224609375)) > 0.519999980926513671875));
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
float3 shirtPrint(thread const float3& fabric, thread const int& index, thread const bool& second, thread const bool& crop, constant Draw& _1267, thread float3& rest, texture2d<float> texture0, sampler texture0Smplr)
{
    float _3505;
    if (crop)
    {
        _3505 = second ? 1.21800005435943603515625 : 1.31700003147125244140625;
    }
    else
    {
        _3505 = second ? 1.17200005054473876953125 : 1.269999980926513671875;
    }
    float middle = _3505;
    float _3520;
    if (crop)
    {
        _3520 = 0.12600000202655792236328125;
    }
    else
    {
        _3520 = second ? 0.21400000154972076416015625 : 0.236000001430511474609375;
    }
    float width = _3520;
    float2 p = float2(-rest.x, middle - rest.y) / float2(width);
    float2 du = dfdx(p);
    float2 dv = dfdy(p);
    bool _3550 = rest.z >= (-0.0199999995529651641845703125);
    bool _3562;
    if (!_3550)
    {
        _3562 = fast::max(abs(p.x), abs(p.y)) > 0.5;
    }
    else
    {
        _3562 = _3550;
    }
    if (_3562)
    {
        return fabric;
    }
    float2 center = (float2(float(spvSMod(index, 8)), float((index / 8) + 5)) * 256.0) + float2(128.0);
    float2 coord = (center + (p * 192.0)) / float2(2048.0, 4096.0);
    float2 span = float2(0.09375, 0.046875);
    float3 ink = texture0.sample(texture0Smplr, coord, gradient2d(span * du, span * dv)).xyz;
    float fade = 1.0 - smoothstep(0.100000001490116119384765625, 0.23999999463558197021484375, fast::max(length(du), length(dv)));
    bool pale = dot(_1267.colDiffuse.xyz, float3(0.2599999904632568359375, 0.62999999523162841796875, 0.10999999940395355224609375)) > 0.519999980926513671875;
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
float3 satinFinish(thread const float3& cloth, thread const float3& n, thread const float3& v, constant Frame& _593, thread float3& offset, thread float2& uv)
{
    float3 weft = (dfdy(offset) * dfdx(uv.y)) - (dfdx(offset) * dfdy(uv.y));
    float3 across = weft - (n * dot(n, weft));
    float3 _3061;
    if (_593.pass >= 2)
    {
        _3061 = float3(0.514933288097381591796875, 0.617919921875, -0.59415376186370849609375);
    }
    else
    {
        _3061 = float3(_593.sun);
    }
    float3 key = _3061;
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
    bool _3235 = stitch < 0.14000000059604644775390625;
    bool _3245;
    if (_3235)
    {
        _3245 = fast::min(thread0.x, thread0.y) > threshold;
    }
    else
    {
        _3245 = _3235;
    }
    if (_3245)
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
float3 fabricFinish(thread const int& finish, thread const int& role, thread const int& id, thread float3& cloth, constant Frame& _593, thread float3& offset, constant Draw& _1267, thread float2& uv, thread float3& normal, texture2d<float> texture0, sampler texture0Smplr, thread bool& gl_FrontFacing)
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
        return mix(_1267.colDiffuse.xyz * 0.819999992847442626953125, cloth, float3(0.2199999988079071044921875));
    }
    if (id == 1)
    {
        cloth = mix(_1267.colDiffuse.xyz, cloth, float3(0.36000001430511474609375));
    }
    if (finish == 1)
    {
        float3 param = cloth;
        float3 param_1 = n;
        float3 param_2 = v;
        return satinFinish(param, param_1, param_2, _593, offset, uv);
    }
    if (finish == 2)
    {
        float3 param_3 = cloth;
        float3 _3372 = floralLace(param_3, uv, texture0, texture0Smplr);
        return _3372;
    }
    float3 param_4 = cloth;
    float param_5 = facing;
    return velvetFinish(param_4, param_5);
}

static inline __attribute__((always_inline))
float3 fabricColor(constant Frame& _593, thread float3& offset, constant Draw& _1267, thread float2& uv, thread float3& rest, thread float2& secondary, thread float3& normal, texture2d<float> texture0, sampler texture0Smplr, thread bool& gl_FrontFacing)
{
    if (_593.pass == 1)
    {
        return float3(1.0);
    }
    int variant = max(0, (int(_1267.detail.w) - 1));
    int panel = (variant >> 13) & 3;
    int _4167;
    if (panel != 0)
    {
        _4167 = 0;
    }
    else
    {
        _4167 = int(round(secondary.x));
    }
    int role = _4167;
    if (role == 6)
    {
        return _1267.colDiffuse.xyz * 0.439999997615814208984375;
    }
    bool _4189 = uv.x < (-0.75);
    bool _4197;
    if (_4189)
    {
        _4197 = (!gl_FrontFacing) || (role == 7);
    }
    else
    {
        _4197 = _4189;
    }
    if (_4197)
    {
        return _1267.colDiffuse.xyz * 0.560000002384185791015625;
    }
    int _4211;
    if ((role >= 1) && (role <= 4))
    {
        _4211 = 128 + role;
    }
    else
    {
        _4211 = 1 + (variant & 127);
    }
    int id = _4211;
    float4 tile = _4393[id - 1];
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
    bool _4477 = role == 3;
    bool _4484;
    if (_4477)
    {
        _4484 = dot(across, across) > 0.0;
    }
    else
    {
        _4484 = _4477;
    }
    if (_4484)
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
    float3 param_5 = _1267.colDiffuse.xyz;
    float3 param_6 = fabricMask(texture0, texture0Smplr, param, param_1, param_2, param_3);
    float3 fabric = fast::clamp(fabricDye(param_4, param_5, param_6), float3(0.0), float3(1.0));
    if ((role >= 9) && (role <= 13))
    {
        int param_7 = role;
        float3 param_8 = fabric;
        float param_9 = along;
        return shiftPanel(param_7, param_8, param_9, _1267, rest);
    }
    int sock = (variant >> 17) & 7;
    if ((panel == 1) && (sock != 0))
    {
        int param_10 = sock;
        float3 param_11 = fabric;
        bool param_12 = (variant & 32768) != 0;
        float3 _4557 = knitSock(param_10, param_11, param_12, _1267, uv, rest);
        return _4557;
    }
    int decal = (variant >> 7) & 63;
    if (((role == 0) && (decal > 0)) && (decal <= 32))
    {
        float3 param_13 = fabric;
        int param_14 = decal - 1;
        bool param_15 = (variant & 32768) != 0;
        bool param_16 = (variant & 65536) != 0;
        return shirtPrint(param_13, param_14, param_15, param_16, _1267, rest, texture0, texture0Smplr);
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
        float3 _4729 = fabricFinish(param_26, param_27, param_28, param_29, _593, offset, _1267, uv, normal, texture0, texture0Smplr, gl_FrontFacing);
        return _4729;
    }
    return fabric;
}

static inline __attribute__((always_inline))
float3 shoeColor(constant Frame& _593, constant Draw& _1267, thread float2& uv, thread float2& secondary, texture2d<float> texture0, sampler texture0Smplr)
{
    if (_593.pass == 1)
    {
        return float3(1.0);
    }
    int role = int(round(secondary.x));
    float3 dye = _1267.colDiffuse.xyz;
    float3 accent = _1267.detail.xyz;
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
    float cut = _1267.detail.w;
    bool _4844 = (cut <= 6.0) || (cut == 26.0);
    bool _4855;
    if (!_4844)
    {
        _4855 = (cut >= 98.0) && (cut <= 115.0);
    }
    else
    {
        _4855 = _4844;
    }
    bool _4866;
    if (!_4855)
    {
        _4866 = (cut >= 175.0) && (cut <= 179.0);
    }
    else
    {
        _4866 = _4855;
    }
    bool canvas = ((_4866 || (cut == 186.0)) || (cut == 187.0)) || (cut == 192.0);
    float textureStrength = canvas ? 1.14999997615814208984375 : 0.4199999868869781494140625;
    return select(dye, accent, bool3(role == 1)) * (1.0 + (grain_1 * textureStrength));
}

static inline __attribute__((always_inline))
bool hair(constant Draw& _1267)
{
    bool _5049 = _1267.surface == 2;
    bool _5056;
    if (!_5049)
    {
        _5056 = _1267.surface == 8;
    }
    else
    {
        _5056 = _5049;
    }
    return _5056;
}

static inline __attribute__((always_inline))
float linerMask(thread const float& x, thread const float& lid, thread const int& liner, constant Draw& _1267)
{
    float _1389;
    if (liner == 3)
    {
        _1389 = 8.0 * smoothstep(42.0, 53.0, x);
    }
    else
    {
        _1389 = 0.0;
    }
    float wing = _1389;
    float outer = (liner == 3) ? 53.0 : 46.0;
    float side = smoothstep(22.0, 29.0, x) * (1.0 - smoothstep(outer - 4.0, outer, x));
    float width = (liner == 1) ? 1.0 : 1.4500000476837158203125;
    float stretch = 1.0 + ((2.599999904632568359375 * _1267.blend.x) * (1.0 - smoothstep(39.0, 45.0, x)));
    float offset = lid - wing;
    float distanceToLine = abs(fast::max(offset, offset * stretch) - 0.300000011920928955078125);
    return side * (1.0 - smoothstep(width - 0.550000011920928955078125, width + 0.550000011920928955078125, distanceToLine));
}

static inline __attribute__((always_inline))
float3 eyeMakeup(thread float3& base, thread const float2& p, thread const int& shadowIndex, thread const int& liner, thread const float& value, constant Draw& _1267)
{
    float x = p.x - 34.59999847412109375;
    float lid = (834.25 + ((0.0240000002086162567138671875 * x) * x)) - p.y;
    if (shadowIndex > 0)
    {
        float side = smoothstep(18.5, 28.0, p.x) * (1.0 - smoothstep(41.0, 54.0, p.x));
        float shade = smoothstep(-3.2000000476837158203125, 0.0, lid) * (1.0 - smoothstep(1.0, 12.0, lid));
        base = mix(base, _1519[shadowIndex - 1] * value, float3((0.730000019073486328125 * side) * shade));
    }
    if (liner > 0)
    {
        float3 ink = select(float3(0.0419999994337558746337890625, 0.0280000008642673492431640625, 0.0350000001490116119384765625), float3(0.2199999988079071044921875, 0.100000001490116119384765625, 0.064999997615814208984375), bool3(liner == 1));
        float param = p.x;
        float param_1 = lid;
        int param_2 = liner;
        base = mix(base, ink * value, float3(0.930000007152557373046875 * linerMask(param, param_1, param_2, _1267)));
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
float3 cosmetics(thread float3& base, constant Draw& _1267, thread float2& uv, thread float2& secondary, thread float4& tint)
{
    float2 p = float2(abs(uv.y - 0.51683199405670166015625), uv.x) * 1000.0;
    bool _1583 = p.y < 820.0;
    bool _1591;
    if (!_1583)
    {
        _1591 = p.y > 926.0;
    }
    else
    {
        _1591 = _1583;
    }
    bool _1598;
    if (!_1591)
    {
        _1598 = p.x > 90.0;
    }
    else
    {
        _1598 = _1591;
    }
    if (_1598)
    {
        return base;
    }
    int fields = int(_1267.detail.w) >> 6;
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
        float3 _1643 = eyeMakeup(param, param_1, param_2, param_3, param_4, _1267);
        return _1643;
    }
    bool _1646 = blush > 0;
    bool _1653;
    if (_1646)
    {
        _1653 = p.y < 891.0;
    }
    else
    {
        _1653 = _1646;
    }
    if (_1653)
    {
        float2 cheek = p - float2(49.0, 868.0);
        cheek.y += (0.310000002384185791015625 * cheek.x);
        float falloff = 1.0 - smoothstep(0.0, 1.0, length(cheek / float2(40.0, 21.0)));
        base = mix(base, _1686[blush - 1] * value, float3((0.2199999988079071044921875 * tint.z) * falloff));
    }
    bool _1705 = lip > 0;
    bool _1712;
    if (_1705)
    {
        _1712 = p.y > 892.0;
    }
    else
    {
        _1712 = _1705;
    }
    if (_1712)
    {
        float2 param_5 = p;
        base = mix(base, _1732[lip - 1] * value, float3(0.819999992847442626953125 * lipMask(param_5, secondary)));
    }
    return base;
}

static inline __attribute__((always_inline))
float freckleLayer(thread const float2& p, thread const float& amount)
{
    float footprint = length(fwidth(p));
    float2 cell = floor(p);
    float3 param = float3(cell, 1.0);
    float _2003 = grain(param);
    float3 param_1 = float3(cell, 2.0);
    float _2009 = grain(param_1);
    float2 center = float2(_2003, _2009);
    float2 delta = (fract(p) - float2(0.5)) - ((center - float2(0.5)) * 0.569999992847442626953125);
    float3 param_2 = float3(cell, 3.0);
    float _2030 = grain(param_2);
    float radius = 0.082999996840953826904296875 + (0.125 * _2030);
    float edge = 0.04500000178813934326171875 + (0.37000000476837158203125 * footprint);
    float spot = 1.0 - smoothstep(radius - edge, radius + edge, length(delta));
    float3 param_3 = float3(cell, 4.0);
    float _2055 = grain(param_3);
    float pigment = smoothstep(0.910000026226043701171875, 1.2799999713897705078125, _2055 + (0.1599999964237213134765625 * amount));
    return (spot * pigment) * (1.0 - smoothstep(0.2199999988079071044921875, 0.660000026226043701171875, footprint));
}

static inline __attribute__((always_inline))
float beard(constant Draw& _1267, thread float4& tint)
{
    float _1859;
    if (mod(_1267.detail.w, 8.0) > 0.0)
    {
        _1859 = fast::max(tint.x, tint.y);
    }
    else
    {
        _1859 = 0.0;
    }
    return _1859;
}

static inline __attribute__((always_inline))
float3 stubble(thread const float3& skin, thread const float& density, constant Draw& _1267, thread float2& uv)
{
    float2 p = uv * float2(895.0, 660.0);
    float footprint = length(fwidth(p));
    float fade = 1.0 - smoothstep(0.2599999904632568359375, 1.17999994754791259765625, footprint);
    float2 cell = floor(p);
    float3 param = float3(cell, 0.0);
    float _1895 = grain(param);
    float seed = _1895;
    float3 param_1 = float3(cell, 1.0);
    float _1902 = grain(param_1);
    float3 param_2 = float3(cell, 2.0);
    float _1908 = grain(param_2);
    float2 offset = float2(_1902, _1908) - float2(0.5);
    float2 q = (fract(p) - float2(0.5)) - (offset * float2(0.62000000476837158203125, 0.4600000083446502685546875));
    q.x += ((seed - 0.5) * q.y);
    float width = 0.10999999940395355224609375 + (0.1599999964237213134765625 * footprint);
    float hair_1 = 1.0 - smoothstep(0.119999997317790985107421875 - width, 0.119999997317790985107421875 + width, length(q * float2(1.0, 0.550000011920928955078125)));
    float alpha = (mod(_1267.detail.w, 8.0) == 1.0) ? 0.3300000131130218505859375 : 0.7799999713897705078125;
    float vary = ((seed - 0.5) * hair_1) * fade;
    float coverage = (alpha + ((fade * (hair_1 - 0.100000001490116119384765625)) * 0.589999973773956298828125)) + (0.10999999940395355224609375 * vary);
    float3 tone = _1267.detail.xyz * (0.7799999713897705078125 + (0.62000000476837158203125 * vary));
    return mix(skin, tone, float3(fast::clamp(coverage * density, 0.0, 1.0)));
}

static inline __attribute__((always_inline))
float3 skinColor(thread float3& base, constant Draw& _1267, thread float2& uv, thread float3& rest, thread float2& secondary, thread float4& tint)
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
    if (_1267.detail.w >= 64.0)
    {
        float3 param_2 = base;
        float3 _2164 = cosmetics(param_2, _1267, uv, secondary, tint);
        base = _2164;
    }
    float amount = mod(floor(_1267.detail.w / 8.0), 8.0);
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
    if (mod(_1267.detail.w, 8.0) > 0.0)
    {
        float3 param_7 = base;
        float param_8 = beard(_1267, tint);
        base = stubble(param_7, param_8, _1267, uv);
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
    return fast::min(_7495[finish - 1], 0.0280000008642673492431640625 + (fast::max(top - 0.14200000464916229248046875, 0.0) * 0.550000011920928955078125));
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
float3 punkKnit(thread const float3& cloth, thread const float2& at, thread const float2& pixel, constant Draw& _1267, thread float3& rest)
{
    float row = (at.y * 10.0) + ((rest.x > 0.0) ? 0.5 : 0.0);
    float param = row;
    float param_1 = 0.2199999988079071044921875;
    float param_2 = pixel.y * 10.0;
    float stripe = stockingStripe(param, param_1, param_2);
    float3 yarn = select(float3(0.839999973773956298828125, 0.100000001490116119384765625, 0.2700000107288360595703125), float3(0.100000001490116119384765625, 0.07999999821186065673828125, 0.14000000059604644775390625), bool3(_1267.detail.x > 0.4799999892711639404296875));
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
float3 stockingBand(thread const int& finish, thread const float3& yarn, thread const float& rib, thread const float& u, thread const float& depth, thread const float& hem, thread const float& width, thread const float2& pixel, constant Draw& _1267)
{
    float v = depth / width;
    float dv = pixel.y / width;
    float3 dye = _1267.detail.xyz;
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
float3 stockingStraps(thread const float3& cloth, thread const float& u, thread const float& rise, thread const float2& pixel, thread const float& top, thread float& stockingCover, constant Draw& _1267)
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
    float3 tape = _1267.detail.xyz * (0.7200000286102294921875 + (0.300000011920928955078125 * trim));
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
float3 stockingColor(thread const float3& skin, thread float& stockingCover, constant Draw& _1267, thread float3& rest, texture2d<float> fabricSheet, sampler fabricSheetSmplr)
{
    int fields = int((-_1267.detail.w) / 64.0);
    int cut = ((fields & 31) + (((fields >> 20) & 1) * 32)) + 1;
    int pattern = (((fields >> 5) & 15) + (((fields >> 17) & 7) * 16)) + 1;
    bool second = (fields & 512) != 0;
    int weave = ((fields >> 10) & 7) + 1;
    int _8917;
    if ((cut == 22) || (cut == 23))
    {
        _8917 = 16;
    }
    else
    {
        _8917 = ((fields >> 13) & 15) + 1;
    }
    int finish = _8917;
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
    float top = _9007[cut - 2];
    if (cut == 28)
    {
        top += (0.0089999996125698089599609375 * cos(6.283185482025146484375 * u));
    }
    if (cut == 32)
    {
        top -= (0.01200000010430812835693359375 * sin(6.283185482025146484375 * u));
    }
    float _9040;
    if ((cut >= 24) && (finish == 1))
    {
        _9040 = 0.00999999977648258209228515625;
    }
    else
    {
        float param_2 = top;
        int param_3 = finish;
        _9040 = stockingWidth(param_2, param_3);
    }
    float width = _9040;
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
    float3 dye = _1267.detail.xyz;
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
        float4 tile = _4393[pattern - 1];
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
        bool _9233 = pattern <= 23;
        bool _9242;
        if (!_9233)
        {
            _9242 = (pattern >= 93) && (pattern <= 96);
        }
        else
        {
            _9242 = _9233;
        }
        if (_9242)
        {
            density = mix(density, 1.0, fast::clamp(ink.x + ink.y, 0.0, 1.0));
        }
        else
        {
            bool _9259 = (pattern >= 65) && (pattern <= 72);
            bool _9269;
            if (!_9259)
            {
                _9269 = (pattern >= 89) && (pattern <= 92);
            }
            else
            {
                _9269 = _9259;
            }
            if (_9269)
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
            float3 _9317 = stockingPrint(param_27, param_28, param_29, param_30, param_31);
            cloth = _9317;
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
        cloth = punkKnit(param_36, param_37, param_38, _1267, rest);
    }
    if (cut == 26)
    {
        float3 param_39 = cloth;
        float2 param_40 = at;
        float2 param_41 = pixel;
        float3 _9354 = clubKnit(param_39, param_40, param_41);
        cloth = _9354;
    }
    if (cut == 27)
    {
        float3 param_42 = cloth;
        float3 param_43 = yarn;
        float2 param_44 = at;
        float2 param_45 = pixel;
        float param_46 = depth;
        float3 _9370 = compressionKnit(param_42, param_43, param_44, param_45, param_46);
        cloth = _9370;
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
            float3 band = stockingBand(param_59, param_60, param_61, param_62, param_63, param_64, param_65, param_66, _1267);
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
        float3 _9499 = stockingStraps(param_70, param_71, param_72, param_73, param_74, stockingCover, _1267);
        cloth = _9499;
    }
    if (stockingCover == 0.0)
    {
        return skin;
    }
    cloth = mix(dye, cloth, float3(shaft));
    float _9514;
    if (close > 0.0)
    {
        float3 param_75 = rest * 770.0;
        _9514 = tissue(param_75) * close;
    }
    else
    {
        _9514 = 0.0;
    }
    float fibre = _9514;
    cloth *= (foot * ((1.0 + (0.1599999964237213134765625 * fibre)) + (0.032999999821186065673828125 * knit)));
    return mix(skin, cloth, float3(stockingCover));
}

static inline __attribute__((always_inline))
float3 lashColor(thread const float& alpha, thread float& opacity, constant Draw& _1267, thread float2& uv, thread float3& rest)
{
    if (_1267.detail.w == 0.0)
    {
        opacity = alpha * 0.579999983310699462890625;
        return float3(0.104999996721744537353515625, 0.063000001013278961181640625, 0.05099999904632568359375);
    }
    bool upper = uv.y < ((rest.x < 0.0) ? 0.63999998569488525390625 : 0.4000000059604644775390625);
    float _1298;
    if (_1267.detail.w == 1.0)
    {
        _1298 = 1.059999942779541015625;
    }
    else
    {
        _1298 = (_1267.detail.w == 2.0) ? 1.42999994754791259765625 : 1.12999999523162841796875;
    }
    float coat = _1298;
    opacity = fast::min(0.910000026226043701171875, alpha * (upper ? coat : 0.709999978542327880859375));
    return select(float3(0.04500000178813934326171875, 0.0320000015199184417724609375, 0.032999999821186065673828125), float3(0.05900000035762786865234375, 0.034000001847743988037109375, 0.026000000536441802978515625), bool3(_1267.detail.w == 1.0));
}

static inline __attribute__((always_inline))
float fiberNoise(thread const float& x)
{
    float width = fwidth(x);
    float3 seed = float3(floor(x), 1.0, 0.5);
    float3 param = seed;
    float _5069 = grain(param);
    float3 param_1 = seed + float3(1.0, 0.0, 0.0);
    float _5073 = grain(param_1);
    float value = mix(_5069, _5073, smoothstep(0.0, 1.0, fract(x)));
    return (value - 0.5) * (1.0 - smoothstep(0.449999988079071044921875, 1.7000000476837158203125, width));
}

static inline __attribute__((always_inline))
float3 hairColor(thread const float4& texel, thread float& opacity, constant Draw& _1267, thread float2& uv, thread float3& rest, thread float2& secondary, texture2d<float> texture0, sampler texture0Smplr)
{
    bool _5089 = _1267.surface == 2;
    bool _5095;
    if (_5089)
    {
        _5095 = texel.w < 0.730000019073486328125;
    }
    else
    {
        _5095 = _5089;
    }
    if (_5095)
    {
        discard_fragment();
    }
    bool _5101 = _1267.surface == 8;
    bool _5107;
    if (_5101)
    {
        _5107 = texel.w >= 0.730000019073486328125;
    }
    else
    {
        _5107 = _5101;
    }
    if (_5107)
    {
        discard_fragment();
    }
    float _5114;
    if (_1267.surface == 2)
    {
        _5114 = 1.0;
    }
    else
    {
        _5114 = smoothstep(0.0199999995529651641845703125, 0.730000019073486328125, texel.w);
    }
    opacity = _5114;
    float strand = dot(texel.xyz, float3(0.25, 0.62000000476837158203125, 0.12999999523162841796875));
    float4 smoothSample = texture0.sample(texture0Smplr, uv, bias(1.7999999523162841796875));
    float average = dot(smoothSample.xyz, float3(0.25, 0.62000000476837158203125, 0.12999999523162841796875));
    float coverage = smoothstep(0.699999988079071044921875, 0.99800002574920654296875, texel.w);
    float contrast = (coverage * (strand - average)) / fast::max(0.07500000298023223876953125, average);
    float exposure = (average + 0.017999999225139617919921875) / (_1267.detail.w + 0.017999999225139617919921875);
    float value = mix(0.87999999523162841796875, 0.670000016689300537109375 + (0.3300000131130218505859375 * fast::min(1.64999997615814208984375, exposure)), coverage);
    if (all(secondary == float2(0.0)))
    {
        float3 param = rest * 245.0;
        float3 param_1 = rest * 632.0;
        float curl = tissue(param) + (0.660000026226043701171875 * tissue(param_1));
        return _1267.colDiffuse.xyz * ((0.62999999523162841796875 + (0.2199999988079071044921875 * value)) + (0.7799999713897705078125 * curl));
    }
    float path = secondary.x + (0.00022000000171829015016555786132812 * sin((secondary.y * 103.0) + (secondary.x * 139.0)));
    float param_2 = path * 460.0;
    float param_3 = path * 1285.0;
    float fibers = (0.2199999988079071044921875 * fiberNoise(param_2)) + (0.38999998569488525390625 * fiberNoise(param_3));
    float light = 0.23999999463558197021484375 + ((0.86000001430511474609375 * value) / (1.0 + (value * 0.319999992847442626953125)));
    return (_1267.colDiffuse.xyz * light) * ((1.0 + (0.36000001430511474609375 * fast::clamp(contrast, -0.550000011920928955078125, 0.550000011920928955078125))) + fibers);
}

static inline __attribute__((always_inline))
float3 albedo(thread float& opacity, thread float& stockingCover, constant Frame& _593, thread float3& offset, thread float3& position, constant Draw& _1267, thread float2& uv, thread float3& rest, thread float2& secondary, thread float4& tint, thread float3& normal, texture2d<float> texture0, sampler texture0Smplr, thread bool& gl_FrontFacing, texture2d<float> fabricSheet, sampler fabricSheetSmplr)
{
    opacity = 1.0;
    if (_1267.surface == 14)
    {
        return layerColor(_593, position, _1267, uv, rest, secondary, normal, texture0, texture0Smplr);
    }
    if (_1267.surface == 15)
    {
        float3 _9999 = fabricColor(_593, offset, _1267, uv, rest, secondary, normal, texture0, texture0Smplr, gl_FrontFacing);
        return _9999;
    }
    if (_1267.surface == 18)
    {
        return shoeColor(_593, _1267, uv, secondary, texture0, texture0Smplr);
    }
    if (_1267.surface == 17)
    {
        return texture0.sample(texture0Smplr, uv).xyz;
    }
    if (_1267.surface == 0)
    {
        return tint.xyz;
    }
    float4 texel = texture0.sample(texture0Smplr, uv, bias(hair(_1267) ? (-0.64999997615814208984375) : (-0.1500000059604644775390625)));
    bool _10035 = texel.w < 0.039999999105930328369140625;
    bool _10048;
    if (!_10035)
    {
        bool _10041 = _593.pass == 1;
        bool _10047;
        if (_10041)
        {
            _10047 = texel.w < 0.5;
        }
        else
        {
            _10047 = _10041;
        }
        _10048 = _10047;
    }
    else
    {
        _10048 = _10035;
    }
    if (_10048)
    {
        discard_fragment();
    }
    bool _10054 = _1267.surface == 1;
    bool _10061;
    if (!_10054)
    {
        _10061 = _1267.surface == 16;
    }
    else
    {
        _10061 = _10054;
    }
    bool _10067;
    if (_10061)
    {
        _10067 = _593.pass != 1;
    }
    else
    {
        _10067 = _10061;
    }
    if (_10067)
    {
        float3 param = texel.xyz * _1267.colDiffuse.xyz;
        float3 _10078 = skinColor(param, _1267, uv, rest, secondary, tint);
        float3 skin = _10078;
        float3 _10082;
        if (_1267.surface == 16)
        {
            float3 param_1 = skin;
            float3 _10087 = stockingColor(param_1, stockingCover, _1267, rest, fabricSheet, fabricSheetSmplr);
            _10082 = _10087;
        }
        else
        {
            _10082 = skin;
        }
        return _10082;
    }
    if (_1267.surface == 9)
    {
        opacity = texel.w;
        bool _10101 = _1267.detail.w == 1.0;
        bool _10107;
        if (_10101)
        {
            _10107 = uv.x > 0.5;
        }
        else
        {
            _10107 = _10101;
        }
        bool _10113;
        if (_10107)
        {
            _10113 = uv.y > 0.5;
        }
        else
        {
            _10113 = _10107;
        }
        if (_10113)
        {
            if (_593.pass == 1)
            {
                discard_fragment();
            }
            float facing = abs(dot(fast::normalize(normal), fast::normalize(float3(_593.eye) - position)));
            opacity *= (0.100000001490116119384765625 + (0.550000011920928955078125 * powr(1.0 - fast::min(1.0, facing), 5.0)));
        }
    }
    if (_1267.surface == 3)
    {
        if (texel.w < 0.5)
        {
            discard_fragment();
        }
        return mix(texel.xyz, float3(dot(texel.xyz, float3(0.2599999904632568359375, 0.62999999523162841796875, 0.10999999940395355224609375))), float3(0.23999999463558197021484375));
    }
    if (_1267.surface == 6)
    {
        float param_2 = texel.w;
        float param_3;
        float3 _10169 = lashColor(param_2, param_3, _1267, uv, rest);
        opacity = param_3;
        return _10169;
    }
    if (hair(_1267))
    {
        float4 param_4 = texel;
        float param_5;
        float3 _10178 = hairColor(param_4, param_5, _1267, uv, rest, secondary, texture0, texture0Smplr);
        opacity = param_5;
        return _10178;
    }
    if (_1267.surface == 5)
    {
        float strand = dot(texel.xyz, float3(0.25, 0.62000000476837158203125, 0.12999999523162841796875));
        opacity = fast::min(1.0, texel.w * 1.2999999523162841796875);
        return _1267.colDiffuse.xyz * (0.3300000131130218505859375 + (strand * 2.0));
    }
    if (_1267.surface == 4)
    {
        float shade = dot(texel.xyz, float3(0.23000000417232513427734375, 0.62999999523162841796875, 0.14000000059604644775390625));
        float3 _10216;
        if (secondary.x > 0.5)
        {
            _10216 = _1267.detail.xyz;
        }
        else
        {
            _10216 = _1267.colDiffuse.xyz;
        }
        float3 fabric = _10216;
        if (all(fabric == float3(1.0)))
        {
            return texel.xyz;
        }
        return (fabric * shade) * ((secondary.x > 0.5) ? 1.7799999713897705078125 : 1.41999995708465576171875);
    }
    return texel.xyz * _1267.colDiffuse.xyz;
}

static inline __attribute__((always_inline))
bool skinSurface(thread float& stockingCover, constant Draw& _1267)
{
    bool _6441 = _1267.surface == 1;
    bool _6451;
    if (!_6441)
    {
        _6451 = (_1267.surface == 16) && (stockingCover < 0.5);
    }
    else
    {
        _6451 = _6441;
    }
    return _6451;
}

static inline __attribute__((always_inline))
float3 hollow(thread float& stockingCover, constant Draw& _1267, thread float4& tint)
{
    bool _10255 = _1267.surface == 0;
    bool _10260;
    if (!_10255)
    {
        _10260 = hair(_1267);
    }
    else
    {
        _10260 = _10255;
    }
    if (_10260)
    {
        return float3(1.0);
    }
    return mix(select(float3(0.680000007152557373046875), float3(0.60000002384185791015625, 0.4600000083446502685546875, 0.4099999964237213134765625), bool3(skinSurface(stockingCover, _1267))), float3(1.0), float3(tint.w));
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
float2 surroundings(thread const float3& n, constant Frame& _593, thread float3& position, texture3d<float> skyVolume, sampler skyVolumeSmplr)
{
    if (_593.skylight.w == 0.0)
    {
        return float2(1.0, 0.0);
    }
    float3 cell = ((position - _593.skylight.xyz) + (n * 1.2000000476837158203125)) / float3(1.5);
    float3 q = cell.xzy / float3(96.0, 96.0, 20.0);
    float3 border = fast::min(q, float3(1.0) - q) * float3(8.0, 8.0, 10.0);
    float inside = fast::clamp(fast::min(fast::min(border.x, border.y), border.z), 0.0, 1.0);
    return mix(float2(1.0, 0.0), skyVolume.sample(skyVolumeSmplr, q).xy, float2(inside));
}

static inline __attribute__((always_inline))
float3 ambientLight(thread const float3& n, thread const float& open, constant Frame& _593, thread float3& sunLight, thread float3& domeLight, thread float3& airLight)
{
    float3 ground = float3(0.23000000417232513427734375, 0.20000000298023223876953125, 0.1599999964237213134765625) * (domeLight + ((sunLight * 0.550000011920928955078125) * fast::max(_593.sun[1u], 0.0)));
    float3 outside = mix(ground, domeLight, float3(0.5 + (0.5 * n.y)));
    float2 side = fast::normalize(float2(_593.sun[0], _593.sun[2]) + float2(9.9999997473787516355514526367188e-05));
    outside += (((sunLight * 0.0599999986588954925537109375) + (airLight * 0.07999999821186065673828125)) * fast::max(dot(n.xz, side), 0.0));
    float3 indoor = ((domeLight * 0.4600000083446502685546875) + (sunLight * 0.0949999988079071044921875)) * (0.86000001430511474609375 + (0.14000000059604644775390625 * n.y));
    return mix(indoor, outside, float3(open));
}

static inline __attribute__((always_inline))
float2 renderUV(thread float2& uv)
{
    uv.y = 1.0 - uv.y;
    return uv;
}

static inline __attribute__((always_inline))
float tent(thread float3& q, thread const float& layer, thread const float& texel, texture2d_array<float> shadowMap, sampler shadowMapSmplr)
{
    float2 param = q.xy;
    float2 _824 = renderUV(param);
    q.x = _824.x;
    q.y = _824.y;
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
        float4 _957 = float4(x.x, y[j], layer, q.z);
        float4 _969 = float4(x.y, y[j], layer, q.z);
        float4 _981 = float4(x.z, y[j], layer, q.z);
        float3 row = float3(spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _957.xy, uint(rint(_957.z)), _957.w), spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _969.xy, uint(rint(_969.z)), _969.w), spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _981.xy, uint(rint(_981.z)), _981.w));
        sum += (wy[j] * dot(row, wx));
    }
    return sum / 144.0;
}

static inline __attribute__((always_inline))
float cloudEdge(constant Frame& _593)
{
    return mix(0.555000007152557373046875, 0.300000011920928955078125, _593.weather.x);
}

static inline __attribute__((always_inline))
float2 cloudsAlong(thread const float3& ray, thread const float2& from, constant Frame& _593)
{
    return ((ray.xz * (1.5499999523162841796875 / (ray.y + 0.100000001490116119384765625))) + (from * 0.00120000005699694156646728515625)) + (float2(0.01200000010430812835693359375, 0.0040000001899898052215576171875) * _593.time);
}

static inline __attribute__((always_inline))
float cloudAt(thread const float2& p, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float bank = noiseMap.sample(noiseMapSmplr, (p * 0.046999998390674591064453125)).x;
    float2 drift = p + float2(0.550000011920928955078125 * (bank - 0.5));
    float heap = noiseMap.sample(noiseMapSmplr, ((drift * 0.1019999980926513671875) + float2(0.310000002384185791015625))).x;
    float billow = abs((2.0 * noiseMap.sample(noiseMapSmplr, ((drift * 0.09399999678134918212890625) - float2(0.17000000178813934326171875))).w) - 1.0);
    float wisp = noiseMap.sample(noiseMapSmplr, ((drift * 0.38999998569488525390625) + float2(0.62999999523162841796875))).w;
    return (((0.5 * bank) + (0.3400000035762786865234375 * heap)) + (0.17000000178813934326171875 * billow)) + (0.100000001490116119384765625 * wisp);
}

static inline __attribute__((always_inline))
float cloudLight(constant Frame& _593, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position)
{
    float open = 1.0 - smoothstep(0.550000011920928955078125, 1.0, _593.weather.x);
    bool _773 = (_593.cloudShade * open) <= 0.0;
    bool _782;
    if (!_773)
    {
        _782 = _593.sun[1u] <= 0.0199999995529651641845703125;
    }
    else
    {
        _782 = _773;
    }
    if (_782)
    {
        return 1.0;
    }
    float edge = cloudEdge(_593);
    float3 param = float3(_593.sun);
    float2 param_1 = position.xz;
    float2 param_2 = cloudsAlong(param, param_1, _593);
    float cover = smoothstep(edge - 0.0599999986588954925537109375, edge + 0.070000000298023223876953125, cloudAt(param_2, noiseMap, noiseMapSmplr));
    return 1.0 - (((_593.cloudShade * open) * smoothstep(0.0199999995529651641845703125, 0.1500000059604644775390625, _593.sun[1u])) * cover);
}

static inline __attribute__((always_inline))
float sunlight(thread const float3& n, constant Frame& _593, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, texture2d_array<float> shadowMap, sampler shadowMapSmplr)
{
    float light = 0.0;
    float open = 1.0;
    for (int i = 0; (i < 3) && (open > 0.0040000001899898052215576171875); i++)
    {
        float4 scale = _593.cascade[i];
        if (scale.w == 0.0)
        {
            continue;
        }
        float3 q = (_593.shadowMatrix[i] * float4(offset + ((n * scale.x) * 1.5), 1.0)).xyz;
        float2 border = abs(q.xy - float2(0.5));
        float edge = fast::max(border.x, border.y);
        if (edge > 0.49500000476837158203125)
        {
            continue;
        }
        q.z -= ((scale.x * 0.699999988079071044921875) / scale.z);
        float share = open * (1.0 - smoothstep(0.4199999868869781494140625, 0.4900000095367431640625, edge));
        float3 param = q;
        float param_1 = float(i);
        float param_2 = scale.y;
        float _1091 = tent(param, param_1, param_2, shadowMap, shadowMapSmplr);
        light += (share * _1091);
        open -= share;
    }
    return (light + open) * cloudLight(_593, noiseMap, noiseMapSmplr, position);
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
bool submerged(constant Frame& _593)
{
    return _593.fogDistance < 0.0;
}

static inline __attribute__((always_inline))
float3 airColor(thread const float3& ray, constant Frame& _593, thread float3& sunLight, thread float3& airLight)
{
    if (submerged(_593))
    {
        float sky = smoothstep(-0.75, 0.949999988079071044921875, ray.y);
        float light = mix(0.0949999988079071044921875, 1.0, daylight(_593)) * (1.0 - (0.36000001430511474609375 * _593.weather.y));
        float depth = fast::max(0.0, (-_593.eye[1u]) - 3.0);
        return (mix(float3(0.008000000379979610443115234375, 0.06800000369548797607421875, 0.10999999940395355224609375), float3(0.032999999821186065673828125, 0.319999992847442626953125, 0.3499999940395355224609375), float3(sky)) * light) * exp((-0.078000001609325408935546875) * depth);
    }
    float toward = fast::max(dot(ray, _593.skySun.xyz), 0.0);
    float glow = (0.054999999701976776123046875 * powr(toward, 5.0)) + (0.12999999523162841796875 * powr(toward, 40.0));
    return airLight + ((sunLight * glow) * daylight(_593));
}

static inline __attribute__((always_inline))
float3 hazeAt(thread const float& distanceToEye, constant Frame& _593, thread float3& position)
{
    if (submerged(_593))
    {
        float d = distanceToEye / (-_593.fogDistance);
        float3 transmission = exp(float3(-3.900000095367431640625, -1.5, -1.17999994754791259765625) * d);
        return float3(1.0) - (transmission * (1.0 - smoothstep(0.37999999523162841796875, 1.0, d)));
    }
    float fog = _593.weather.z;
    float _5835;
    if (_593.fogDistance > 0.0)
    {
        _5835 = _593.fogDistance;
    }
    else
    {
        _5835 = 3140.0;
    }
    float reach = _5835;
    float density = ((0.0003600000054575502872467041015625 * (3140.0 / reach)) + (0.001550000044517219066619873046875 * _593.weather.y)) + (((0.02099999971687793731689453125 * fog) * fog) * fog);
    float2 ends = fast::max(float2(position.y, _593.eye[1u]), float2(0.0));
    float2 low = exp(ends * (-0.006000000052154064178466796875));
    float layer = ((low.x + low.y) + (4.0 * sqrt(low.x * low.y))) / 6.0;
    density *= mix(1.0, fast::max(0.4199999868869781494140625, layer), fog);
    float3 scatter = mix(float3(0.7200000286102294921875, 1.0, 1.41999995708465576171875), float3(1.0), float3(fast::clamp(fog + _593.weather.y, 0.0, 1.0)));
    float3 fade = float3(1.0) - exp(scatter * ((-fast::max(0.0, distanceToEye - 3.0)) * density));
    return mix(fade, float3(1.0), float3(smoothstep(0.4600000083446502685546875 * reach, reach, distanceToEye)));
}

static inline __attribute__((always_inline))
float3 mannequin(thread const float3& canvas, thread const float3& n, thread const float3& view, constant Frame& _593, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, texture2d_array<float> shadowMap, sampler shadowMapSmplr, constant Draw& _1267, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, texture3d<float> skyVolume, sampler skyVolumeSmplr)
{
    float3 fill = mix(float3(0.4699999988079071044921875, 0.660000026226043701171875, 0.699999988079071044921875), float3(0.89999997615814208984375, 0.88999998569488525390625, 0.790000021457672119140625), float3(_1267.colDiffuse.y));
    float d = dot(n, fast::normalize(float3(-0.5299999713897705078125, 0.800000011920928955078125, 0.319999992847442626953125) + (view * 0.579999983310699462890625)));
    float band = (0.62000000476837158203125 + (0.20999999344348907470703125 * smoothstep(-0.14000000059604644775390625, -0.100000001490116119384765625, d))) + (0.17000000178813934326171875 * smoothstep(0.4699999988079071044921875, 0.5099999904632568359375, d));
    float3 color = mix(float3(0.12999999523162841796875, 0.20000000298023223876953125, 0.23999999463558197021484375), (fill * canvas) * band, float3(smoothstep(0.100000001490116119384765625, 0.1599999964237213134765625, dot(n, view))));
    if (_593.pass >= 2)
    {
        return color;
    }
    float3 param = float3(0.0);
    float3 param_1 = n;
    float param_2 = surroundings(param, _593, position, skyVolume, skyVolumeSmplr).x;
    float3 param_3 = n;
    float3 light = ambientLight(param_1, param_2, _593, sunLight, domeLight, airLight) + (sunLight * sunlight(param_3, _593, offset, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr));
    float3 param_4 = light;
    float3 param_5 = -view;
    float3 param_6 = airColor(param_5, _593, sunLight, airLight);
    float param_7 = length(offset);
    return mix(color * fast::min(tone(param_4), float3(1.0499999523162841796875)), display(param_6), hazeAt(param_7, _593, position));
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
    float _5491;
    if (abs(span) < 0.00200000009499490261077880859375)
    {
        _5491 = cover;
    }
    else
    {
        _5491 = fast::clamp((light.z - light.x) / span, 0.0, 1.0);
    }
    return _5491;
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
float4 developed(thread const float3& shown, thread float& cover, thread const float3& air, constant Frame& _593)
{
    if (_593.linearTarget == 0.0)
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
float studioShadow(thread const float3& n, thread const float3& key, constant Frame& _593, thread float3& offset, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr)
{
    float3 shadow = (_593.shadowMatrix[0] * float4(offset, 1.0)).xyz;
    bool _9901 = _593.pass != 3;
    bool _9913;
    if (!_9901)
    {
        _9913 = any(abs(shadow.xy - float2(0.5)) > float2(0.4900000095367431640625));
    }
    else
    {
        _9913 = _9901;
    }
    if (_9913)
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
        float2 _9957 = renderUV(param);
        float3 _9960 = float3(_9957, 0.0);
        float depth = shadowDepth.sample(shadowDepthSmplr, _9960.xy, uint(rint(_9960.z))).x;
        result += smoothstep(0.0, 0.001850000000558793544769287109375, (shadow.z - bias0) - depth);
        delta = float2x2(float2(-0.737370014190673828125, 0.67549002170562744140625), float2(-0.67549002170562744140625, -0.737370014190673828125)) * delta;
    }
    return result / 24.0;
}

static inline __attribute__((always_inline))
float3 besideShade(thread const float& share, thread float& stockingCover, constant Frame& _593, constant Draw& _1267)
{
    bool _1208 = _593.skinDepth == 0.0;
    bool _1214;
    if (!_1208)
    {
        _1214 = !skinSurface(stockingCover, _1267);
    }
    else
    {
        _1214 = _1208;
    }
    if (_1214)
    {
        return float3(share);
    }
    return float3(share) + ((float3(0.550000011920928955078125, 0.1599999964237213134765625, 0.0500000007450580596923828125) * share) * (1.0 - share));
}

static inline __attribute__((always_inline))
float pores(thread float3& rest)
{
    float close = 1.0 - smoothstep(0.00069999997504055500030517578125, 0.00200000009499490261077880859375, length(fwidth(rest)));
    float _2286;
    if (close > 0.0)
    {
        float3 param = rest * 955.0;
        _2286 = tissue(param) * close;
    }
    else
    {
        _2286 = 0.0;
    }
    return _2286;
}

static inline __attribute__((always_inline))
float3 received(thread const float3& n, thread const float3& l, thread float3& softness, thread float& stockingCover, constant Frame& _593, constant Draw& _1267)
{
    float facing = dot(n, l);
    if (!skinSurface(stockingCover, _1267))
    {
        return float3(fast::max(facing, 0.0));
    }
    if (_593.skinDepth == 0.0)
    {
        float3 wrap = float3(0.560000002384185791015625, 0.3300000131130218505859375, 0.2599999904632568359375);
        return fast::max((float3(facing) + wrap) / (float3(1.0) + wrap), float3(0.0));
    }
    float soft = (facing + 0.20000000298023223876953125) / 1.2000000476837158203125;
    return (float3(soft) + sqrt(float3(soft * soft) + (softness * softness))) * 0.5;
}

static inline __attribute__((always_inline))
float3 skinLight(thread float3& base, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& pore, thread float3& softness, thread float& stockingCover, constant Frame& _593, constant Draw& _1267, thread float2& secondary, thread float4& tint)
{
    float nl = dot(n, l);
    float3 param = n;
    float3 param_1 = l;
    float3 diffuse = received(param, param_1, softness, stockingCover, _593, _1267);
    if (_593.skinDepth == 0.0)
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
    specular *= (smoothstep(-0.1500000059604644775390625, 0.4600000083446502685546875, nl) * (1.0 - (beard(_1267, tint) * 0.699999988079071044921875)));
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
float shoeGloss(thread const float3& n, thread const float3& v, thread const float3& l, constant Draw& _1267, thread float2& secondary)
{
    int role = int(round(secondary.x));
    bool metal = (role == 4) || (role == 9);
    float cut = _1267.detail.w;
    bool boot = (((((cut == 59.0) || (cut == 61.0)) || (cut == 64.0)) || (cut == 65.0)) || (cut == 67.0)) || (cut == 148.0);
    bool _4938 = (cut >= 68.0) && (cut <= 82.0);
    bool _4949;
    if (!_4938)
    {
        _4949 = (cut >= 116.0) && (cut <= 121.0);
    }
    else
    {
        _4949 = _4938;
    }
    bool _4952 = _4949 || (cut == 128.0);
    bool _4963;
    if (!_4952)
    {
        _4963 = (cut >= 165.0) && (cut <= 172.0);
    }
    else
    {
        _4963 = _4952;
    }
    bool dress = _4963;
    bool _4969 = (role < 2) || (role == 8);
    bool _4998;
    if (_4969)
    {
        bool _4974 = boot || dress;
        bool _4983;
        if (!_4974)
        {
            _4983 = (cut >= 9.0) && (cut <= 12.0);
        }
        else
        {
            _4983 = _4974;
        }
        bool _4987 = _4983 || (cut == 17.0);
        bool _4997;
        if (!_4987)
        {
            _4997 = (cut >= 27.0) && (cut <= 29.0);
        }
        else
        {
            _4997 = _4987;
        }
        _4998 = _4997;
    }
    else
    {
        _4998 = _4969;
    }
    bool polished = _4998;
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
float3 portrait(thread const float3& base, thread const float3& n, thread const float3& v, thread float3& softness, thread float& hairDepth, thread float& stockingCover, constant Frame& _593, thread float3& offset, constant Draw& _1267, thread float3& rest, thread float2& secondary, thread float4& tint, thread float3& fiber, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr)
{
    float3 key = float3(0.514933288097381591796875, 0.617919921875, -0.59415376186370849609375);
    float3 rim = float3(-0.6859796047210693359375, 0.407879769802093505859375, 0.60254967212677001953125);
    float3 param = n;
    float3 param_1 = key;
    float param_2 = 1.0 - studioShadow(param, param_1, _593, offset, shadowDepth, shadowDepthSmplr);
    float3 visibility = float3(1.0) - ((float3(1.0) - besideShade(param_2, stockingCover, _593, _1267)) * (hair(_1267) ? 0.2700000107288360595703125 : 0.670000016689300537109375));
    float diffuse = fast::max(0.0, (dot(n, key) + 0.12999999523162841796875) / 1.12999999523162841796875);
    float edge = powr(1.0 - fast::clamp(dot(n, v), 0.0, 1.0), 2.0);
    float back = fast::max(0.0, dot(n, rim));
    float3 bounce = float3(0.37999999523162841796875, 0.435000002384185791015625, 0.4900000095367431640625) + float3(0.0949999988079071044921875 * n.y);
    if (skinSurface(stockingCover, _1267))
    {
        float3 fill = float3(0.4199999868869781494140625, 0.449999988079071044921875, 0.5099999904632568359375) + float3(0.0610000006854534149169921875 * n.y);
        float3 param_3 = base;
        float3 param_4 = n;
        float3 param_5 = v;
        float3 param_6 = key;
        float param_7 = pores(rest);
        float3 _10416 = skinLight(param_3, param_4, param_5, param_6, param_7, softness, stockingCover, _593, _1267, secondary, tint);
        float3 lit = (_10416 * float3(0.709999978542327880859375, 0.670000016689300537109375, 0.62999999523162841796875)) * visibility;
        float3 param_8 = ((base * fill) + lit) + (((base + float3(0.310000002384185791015625 * edge)) * float3(0.4900000095367431640625, 0.670000016689300537109375, 0.7200000286102294921875)) * back);
        return softHighlights(param_8);
    }
    float3 light = bounce + ((float3(0.800000011920928955078125, 0.689999997615814208984375, 0.579999983310699462890625) * diffuse) * visibility);
    light += (float3(0.519999980926513671875, 0.709999978542327880859375, 0.769999980926513671875) * back);
    float gloss = (_1267.surface == 3) ? 0.14000000059604644775390625 : 0.02199999988079071044921875;
    float specular = powr(fast::max(dot(n, fast::normalize(v + key)), 0.0), (_1267.surface == 3) ? 160.0 : 32.0);
    float3 _10473;
    if (hair(_1267))
    {
        _10473 = base * float3(0.23000000417232513427734375, 0.310000002384185791015625, 0.37999999523162841796875);
    }
    else
    {
        _10473 = float3(0.20000000298023223876953125, 0.300000011920928955078125, 0.3300000131130218505859375);
    }
    float3 edgeColor = _10473;
    float3 color = ((base * light) + (visibility * (gloss * specular))) + ((edgeColor * edge) * back);
    if (_1267.surface == 18)
    {
        float3 param_9 = n;
        float3 param_10 = v;
        float3 param_11 = key;
        color += (visibility * shoeGloss(param_9, param_10, param_11, _1267, secondary));
    }
    if (hair(_1267))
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
    float3 _10542;
    if (hair(_1267))
    {
        float3 param_20 = color;
        _10542 = softHighlights(param_20);
    }
    else
    {
        _10542 = color;
    }
    return _10542;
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
bool cloth(thread float& stockingCover, constant Draw& _1267)
{
    bool _9585 = _1267.surface == 4;
    bool _9592;
    if (!_9585)
    {
        _9592 = _1267.surface == 14;
    }
    else
    {
        _9592 = _9585;
    }
    bool _9599;
    if (!_9592)
    {
        _9599 = _1267.surface == 15;
    }
    else
    {
        _9599 = _9592;
    }
    bool _9611;
    if (!_9599)
    {
        bool _9605 = _1267.surface == 16;
        bool _9610;
        if (_9605)
        {
            _9610 = !skinSurface(stockingCover, _1267);
        }
        else
        {
            _9610 = _9605;
        }
        _9611 = _9610;
    }
    else
    {
        _9611 = _9599;
    }
    return _9611;
}

static inline __attribute__((always_inline))
void soakSurface(thread float3& base, thread const float3& n, thread float& wetness, thread float& stockingCover, constant Draw& _1267)
{
    bool _9708 = skinSurface(stockingCover, _1267);
    bool _9713;
    if (!_9708)
    {
        _9713 = hair(_1267);
    }
    else
    {
        _9713 = _9708;
    }
    bool _9718;
    if (!_9713)
    {
        _9718 = cloth(stockingCover, _1267);
    }
    else
    {
        _9718 = _9713;
    }
    bool _9726;
    if (!_9718)
    {
        _9726 = _1267.surface == 18;
    }
    else
    {
        _9726 = _9718;
    }
    bool takesWater = _9726;
    if ((_1267.soak <= 0.0) || (!takesWater))
    {
        return;
    }
    wetness = fast::clamp((1.60000002384185791015625 * _1267.soak) - (0.300000011920928955078125 * (1.0 - n.y)), 0.0, 1.0);
    float _9748;
    if (cloth(stockingCover, _1267))
    {
        _9748 = 0.699999988079071044921875;
    }
    else
    {
        float _9753;
        if (hair(_1267))
        {
            _9753 = 0.7200000286102294921875;
        }
        else
        {
            _9753 = (_1267.surface == 18) ? 0.839999973773956298828125 : 0.939999997615814208984375;
        }
        _9748 = _9753;
    }
    float darker = _9748;
    base *= mix(1.0, darker, wetness);
}

static inline __attribute__((always_inline))
float3 sunThrough(thread const float3& n, thread float& stockingCover, constant Frame& _593, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, texture2d_array<float> shadowMap, sampler shadowMapSmplr, constant Draw& _1267)
{
    float behind = 0.1500000059604644775390625 - dot(n, float3(_593.sun));
    bool _1241 = _593.skinDepth == 0.0;
    bool _1247;
    if (!_1241)
    {
        _1247 = !skinSurface(stockingCover, _1267);
    }
    else
    {
        _1247 = _1241;
    }
    if (_1247 || (behind <= 0.0))
    {
        return float3(0.0);
    }
    float3 param = -n;
    return (float3(0.4000000059604644775390625, 0.100000001490116119384765625, 0.0599999986588954925537109375) * behind) * sunlight(param, _593, offset, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr);
}

static inline __attribute__((always_inline))
float beads(thread float& wetness, thread float& stockingCover, constant Draw& _1267, thread float3& rest)
{
    bool _9769 = wetness <= 0.0;
    bool _9774;
    if (!_9769)
    {
        _9774 = cloth(stockingCover, _1267);
    }
    else
    {
        _9774 = _9769;
    }
    bool _9779;
    if (!_9774)
    {
        _9779 = hair(_1267);
    }
    else
    {
        _9779 = _9774;
    }
    if (_9779)
    {
        return 0.0;
    }
    float close = 1.0 - smoothstep(0.000600000028498470783233642578125, 0.00179999996908009052276611328125, length(fwidth(rest)));
    float _9792;
    if (close > 0.0)
    {
        float3 param = rest * 310.0;
        _9792 = (close * wetness) * smoothstep(0.1599999964237213134765625, 0.3400000035762786865234375, tissue(param));
    }
    else
    {
        _9792 = 0.0;
    }
    return _9792;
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
float3 fuzz(thread const float3& base, thread const float3& n, thread const float3& v, thread float& wetness)
{
    float edge = 1.0 - fast::clamp(dot(n, v), 0.0, 1.0);
    float3 param = base;
    return mix(float3(luma(param)), base, float3(0.60000002384185791015625)) * ((((0.550000011920928955078125 * (1.0 - wetness)) * edge) * edge) * edge);
}

static inline __attribute__((always_inline))
float3 lit(thread const float3& base, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& pore, thread float& wetness, thread float3& softness, thread float& hairDepth, thread float& stockingCover, constant Frame& _593, constant Draw& _1267, thread float2& secondary, thread float4& tint, thread float3& fiber)
{
    if (skinSurface(stockingCover, _1267))
    {
        float3 param = base;
        float3 param_1 = n;
        float3 param_2 = v;
        float3 param_3 = l;
        float param_4 = pore;
        float3 _10574 = skinLight(param, param_1, param_2, param_3, param_4, softness, stockingCover, _593, _1267, secondary, tint);
        return _10574;
    }
    float3 color = base * fast::max(dot(n, l), 0.0);
    if (_1267.surface == 18)
    {
        float3 param_5 = n;
        float3 param_6 = v;
        float3 param_7 = l;
        return color + float3(shoeGloss(param_5, param_6, param_7, _1267, secondary));
    }
    if (hair(_1267))
    {
        float3 param_8 = base;
        float3 param_9 = n;
        float3 param_10 = v;
        float3 param_11 = l;
        return color + hairSheen(param_8, param_9, param_10, param_11, hairDepth, secondary, fiber);
    }
    float3 _10615;
    if (cloth(stockingCover, _1267))
    {
        float3 param_12 = base;
        float3 param_13 = n;
        float3 param_14 = v;
        _10615 = color + ((fuzz(param_12, param_13, param_14, wetness) * _593.polish) * fast::max(dot(n, l) + 0.25, 0.0));
    }
    else
    {
        _10615 = color;
    }
    return _10615;
}

static inline __attribute__((always_inline))
float wetSheen(thread const float3& n, thread const float3& v, thread const float3& l, thread float& wetness, thread float& stockingCover, constant Draw& _1267)
{
    if (wetness <= 0.0)
    {
        return 0.0;
    }
    float facing = fast::max(dot(n, fast::normalize(v + l)), 0.0);
    float _9824;
    if (cloth(stockingCover, _1267))
    {
        _9824 = 0.070000000298023223876953125 * powr(facing, 18.0);
    }
    else
    {
        _9824 = (0.100000001490116119384765625 * powr(facing, 40.0)) + (0.3400000035762786865234375 * powr(facing, 260.0));
    }
    float spot = _9824;
    return (wetness * spot) * smoothstep(-0.0500000007450580596923828125, 0.25, dot(n, l));
}

static inline __attribute__((always_inline))
float3 wetMirror(thread const float3& n, thread const float3& v, thread const float& open, thread float& wetness, thread float& stockingCover, constant Frame& _593, constant Draw& _1267, thread float3& sunLight, thread float3& domeLight, thread float3& airLight)
{
    if (wetness <= 0.0)
    {
        return float3(0.0);
    }
    float edge = 1.0 - fast::clamp(dot(n, v), 0.0, 1.0);
    float share = 0.0199999995529651641845703125 + ((((0.319999992847442626953125 * edge) * edge) * edge) * edge);
    float3 param = reflect(-v, n);
    float param_1 = open;
    return ambientLight(param, param_1, _593, sunLight, domeLight, airLight) * ((wetness * (cloth(stockingCover, _1267) ? 0.5 : 1.0)) * share);
}

static inline __attribute__((always_inline))
float3 surroundingGloss(thread const float3& base, thread const float3& n, thread const float3& v, thread const float& open, thread float& wetness, thread float& hairDepth, thread float& stockingCover, constant Frame& _593, constant Draw& _1267, thread float2& secondary, thread float3& sunLight, thread float3& domeLight, thread float3& airLight)
{
    float3 param = reflect(-v, n);
    float param_1 = open;
    float3 image = ambientLight(param, param_1, _593, sunLight, domeLight, airLight);
    if (cloth(stockingCover, _1267))
    {
        float3 param_2 = base;
        float3 param_3 = n;
        float3 param_4 = v;
        return fuzz(param_2, param_3, param_4, wetness) * image;
    }
    float edge = 1.0 - fast::clamp(dot(n, v), 0.0, 1.0);
    float squared = edge * edge;
    if (skinSurface(stockingCover, _1267))
    {
        return image * (((0.0500000007450580596923828125 + (0.0599999986588954925537109375 * secondary.x)) + (0.119999997317790985107421875 * secondary.y)) + ((0.3400000035762786865234375 * squared) * squared));
    }
    float3 _9691;
    if (hair(_1267))
    {
        _9691 = image * ((0.02999999932944774627685546875 + ((0.119999997317790985107421875 * squared) * edge)) * hairDepth);
    }
    else
    {
        _9691 = float3(0.0);
    }
    return _9691;
}

static inline __attribute__((always_inline))
uint4 lampCell(thread const int3& cell, thread const int& level0, const device Cells& _6044)
{
    return _6044.lampCells[cell.x + (64 * (cell.z + (64 * (cell.y + (16 * level0)))))];
}

static inline __attribute__((always_inline))
uint4 lampsNearby(thread float3& position, const device Cells& _6044, const device Lamps& _6070)
{
    if (((device float*)&_6070.lampGrid[0])[3u] == 0.0)
    {
        return uint4(4294967295u);
    }
    for (int i = 0; i < 2; i++)
    {
        int3 cell = int3(floor((position - _6070.lampGrid[i].xyz) / float3(((device float*)&_6070.lampGrid[i])[3u])));
        bool _6104 = all(cell >= int3(0));
        bool _6111;
        if (_6104)
        {
            _6111 = all(cell < int3(64, 16, 64));
        }
        else
        {
            _6111 = _6104;
        }
        if (_6111)
        {
            int3 param = cell;
            int param_1 = i;
            return lampCell(param, param_1, _6044);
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
float lampOpen(thread const int& i, thread const float3& n, thread float3& position, const device Lamps& _6070, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float3 ray = position - float3(_6070.lamp[i].position);
    float3 size = abs(ray);
    ray += (n * (0.02999999932944774627685546875 + (0.0199999995529651641845703125 * fast::max(size.x, fast::max(size.y, size.z)))));
    size = abs(ray);
    float3 q = float3(ray.xy, ray.z);
    float face = 4.0;
    bool _6176 = size.x > size.y;
    bool _6184;
    if (_6176)
    {
        _6184 = size.x > size.z;
    }
    else
    {
        _6184 = _6176;
    }
    if (_6184)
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
    float2 place = float2(mod(_6070.lamp[i].place, 12.0), floor(_6070.lamp[i].place / 12.0));
    float compare = 0.5 + ((0.5 * (32.5 - (32.0 / ((depth * 0.9900000095367431640625) - 0.0199999995529651641845703125)))) / 31.5);
    float2 param = uv;
    float2 _6266 = renderUV(param);
    float4 _6274 = float4((place + _6266) / float2(12.0), face, compare);
    return spvDepthCast(lampShadow).sample_compare(lampShadowSmplr, _6274.xy, uint(rint(_6274.z)), _6274.w);
}

static inline __attribute__((always_inline))
void lampPair(thread const int& a, thread int& b, thread const float3& n, thread LampRay& first, thread LampRay& second, thread float3& position, const device Lamps& _6070, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    bool paired = b != 255;
    if (!paired)
    {
        b = a;
    }
    float3 u = float3(_6070.lamp[a].position) - position;
    float3 w = float3(_6070.lamp[b].position) - position;
    float2 d2 = float2(dot(u, u), dot(w, w));
    float2 edge = d2 * float2(_6070.lamp[a].edge, _6070.lamp[b].edge);
    bool _6329;
    if (paired)
    {
        _6329 = edge.y < 1.0;
    }
    else
    {
        _6329 = paired;
    }
    bool2 valid = bool2(edge.x < 1.0, _6329);
    float2 shade = float2(_6070.lamp[a].shade, _6070.lamp[b].shade);
    bool _6347;
    if (valid.x)
    {
        _6347 = shade.x > 0.0;
    }
    else
    {
        _6347 = valid.x;
    }
    float _6348;
    if (_6347)
    {
        int param = a;
        float3 param_1 = n;
        _6348 = lampOpen(param, param_1, position, _6070, lampShadow, lampShadowSmplr);
    }
    else
    {
        _6348 = 1.0;
    }
    float left = _6348;
    bool _6366;
    if (valid.y)
    {
        _6366 = shade.y > 0.0;
    }
    else
    {
        _6366 = valid.y;
    }
    float _6367;
    if (_6366)
    {
        int param_2 = b;
        float3 param_3 = n;
        _6367 = lampOpen(param_2, param_3, position, _6070, lampShadow, lampShadowSmplr);
    }
    else
    {
        _6367 = 1.0;
    }
    float right = _6367;
    float2 inverseLength = rsqrt(fast::max(d2, float2(9.9999997473787516355514526367188e-05)));
    u *= inverseLength.x;
    w *= inverseLength.y;
    float2 falloff = float2(1.0) - (edge * edge);
    float2 energy = (falloff * falloff) / (float2(1.0) + (d2 * float2(_6070.lamp[a].core, _6070.lamp[b].core)));
    energy *= mix(float2(1.0), float2(left, right), shade);
    energy = select(float2(0.0), energy * 2.0, valid);
    first = LampRay{ u, float3(_6070.lamp[a].light) * energy.x };
    second = LampRay{ w, float3(_6070.lamp[b].light) * energy.y };
}

static inline __attribute__((always_inline))
void addLamp(thread const LampRay& ray, thread const float3& base, thread const float3& n, thread const float3& v, thread const float& pore, thread float3& total, thread float3& rgb, thread float& wetness, thread float3& softness, thread float& hairDepth, thread float& stockingCover, constant Frame& _593, constant Draw& _1267, thread float2& secondary, thread float4& tint, thread float3& fiber)
{
    float3 param = n;
    float3 param_1 = ray.direction;
    total += (ray.energy * (float3(0.180000007152557373046875) + (received(param, param_1, softness, stockingCover, _593, _1267) * 0.819999992847442626953125)));
    float3 param_2 = base;
    float3 param_3 = n;
    float3 param_4 = v;
    float3 param_5 = ray.direction;
    float param_6 = pore;
    float3 param_7 = n;
    float3 param_8 = v;
    float3 param_9 = ray.direction;
    rgb += (((base * 0.180000007152557373046875) + ((lit(param_2, param_3, param_4, param_5, param_6, wetness, softness, hairDepth, stockingCover, _593, _1267, secondary, tint, fiber) + float3(wetSheen(param_7, param_8, param_9, wetness, stockingCover, _1267))) * 0.819999992847442626953125)) * ray.energy);
}

static inline __attribute__((always_inline))
bool unlit(constant Draw& _1267, thread float4& tint)
{
    bool _10643 = _1267.surface == 0;
    bool _10649;
    if (_10643)
    {
        _10649 = tint.w < 0.00999999977648258209228515625;
    }
    else
    {
        _10649 = _10643;
    }
    return _10649;
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _593 [[buffer(0)]], constant Draw& _1267 [[buffer(1)]], const device Lamps& _6070 [[buffer(2)]], const device Cells& _6044 [[buffer(3)]], texture2d<float> texture0 [[texture(0)]], texture2d_array<float> shadowMap [[texture(1)]], texture2d_array<float> shadowDepth [[texture(2)]], texture2d<float> noiseMap [[texture(3)]], texture3d<float> skyVolume [[texture(4)]], texture2d_array<float> lampShadow [[texture(5)]], texture2d<float> fabricSheet [[texture(6)]], sampler texture0Smplr [[sampler(0)]], sampler shadowMapSmplr [[sampler(1)]], sampler shadowDepthSmplr [[sampler(2)]], sampler noiseMapSmplr [[sampler(3)]], sampler skyVolumeSmplr [[sampler(4)]], sampler lampShadowSmplr [[sampler(5)]], sampler fabricSheetSmplr [[sampler(6)]], bool gl_FrontFacing [[front_facing]])
{
    rpc_main_out out = {};
    float2 finalMotion = {};
    float wetness = 0.0;
    float3 softness = float3(0.0);
    float hairDepth = 1.0;
    float stockingCover = 0.0;
    bool param = true;
    recordMotion(param, _593, in.offset, in.former, finalMotion);
    float3 param_1 = float3(0.0);
    float param_2 = 1.0;
    recordAlbedo(param_1, param_2, out.finalAlbedo);
    float3 sunLight;
    float3 domeLight;
    float3 airLight;
    float3 zenithLight;
    setDaylight(_593, sunLight, domeLight, airLight, zenithLight);
    float3 position = in.offset + float3(_593.origin);
    float param_3;
    float3 _10794 = albedo(param_3, stockingCover, _593, in.offset, position, _1267, in.uv, in.rest, in.secondary, in.tint, in.normal, texture0, texture0Smplr, gl_FrontFacing, fabricSheet, fabricSheetSmplr);
    float opacity = param_3;
    float3 base = _10794;
    if (_593.pass == 1)
    {
        out.finalColor = float4(1.0);
        out.finalMotion.xy = finalMotion;
        return out;
    }
    base *= hollow(stockingCover, _1267, in.tint);
    float3 n = fast::normalize(in.normal);
    bool _10812 = _1267.surface != 0;
    bool _10817;
    if (_10812)
    {
        _10817 = !gl_FrontFacing;
    }
    else
    {
        _10817 = _10812;
    }
    bool _10822;
    if (_10817)
    {
        _10822 = !hair(_1267);
    }
    else
    {
        _10822 = _10817;
    }
    if (_10822)
    {
        n = -n;
    }
    float3 param_4 = n;
    feelSkin(param_4, softness, in.offset);
    float3 v = -fast::normalize(in.offset);
    if (hair(_1267))
    {
        float3 param_5 = base;
        float3 param_6 = n;
        float3 param_7 = v;
        shadeHair(param_5, param_6, param_7, hairDepth, in.tint);
        base = param_5;
        n = param_6;
    }
    if (_1267.surface == 17)
    {
        float3 param_8 = base;
        float3 param_9 = n;
        float3 param_10 = v;
        float3 param_11 = mannequin(param_8, param_9, param_10, _593, in.offset, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr, _1267, sunLight, domeLight, airLight, skyVolume, skyVolumeSmplr);
        float param_12 = 1.0;
        float3 param_13 = airLight;
        float4 _10862 = developed(param_11, param_12, param_13, _593);
        out.finalColor = _10862;
        out.finalMotion.xy = finalMotion;
        return out;
    }
    if (_593.pass >= 2)
    {
        float3 param_14 = base;
        float3 param_15 = n;
        float3 param_16 = v;
        float3 color = portrait(param_14, param_15, param_16, softness, hairDepth, stockingCover, _593, in.offset, _1267, in.rest, in.secondary, in.tint, in.fiber, shadowDepth, shadowDepthSmplr);
        if (_1267.surface == 3)
        {
            float3 param_17 = color;
            float3 param_18 = base;
            float3 param_19 = float3(1.0);
            color = eyeLight(param_17, param_18, param_19, in.uv);
        }
        out.finalColor = float4(color, opacity);
        out.finalMotion.xy = finalMotion;
        return out;
    }
    float3 param_20 = base;
    float3 param_21 = n;
    soakSurface(param_20, param_21, wetness, stockingCover, _1267);
    base = param_20;
    float3 param_22 = float3(0.0);
    float open = surroundings(param_22, _593, position, skyVolume, skyVolumeSmplr).x;
    float3 param_23 = n;
    float param_24 = sunlight(param_23, _593, in.offset, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr);
    float3 key = sunLight * besideShade(param_24, stockingCover, _593, _1267);
    float3 param_25 = n;
    float3 glow = sunLight * sunThrough(param_25, stockingCover, _593, in.offset, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr, _1267);
    bool _10920 = skinSurface(stockingCover, _1267);
    bool _10925;
    if (!_10920)
    {
        _10925 = cloth(stockingCover, _1267);
    }
    else
    {
        _10925 = _10920;
    }
    float _10926;
    if (_10925)
    {
        _10926 = pores(in.rest);
    }
    else
    {
        _10926 = 0.0;
    }
    float grain_1 = _10926;
    float pore = skinSurface(stockingCover, _1267) ? grain_1 : 0.0;
    bool _10937 = !hair(_1267);
    bool _10945;
    if (_10937)
    {
        _10945 = fast::max(_593.polish, wetness) > 0.0;
    }
    else
    {
        _10945 = _10937;
    }
    if (_10945)
    {
        float3 param_26 = n;
        float param_27 = ((9.0000001364387571811676025390625e-05 * _593.polish) * grain_1) + (0.000349999987520277500152587890625 * beads(wetness, stockingCover, _1267, in.rest));
        n = dented(param_26, param_27, in.offset);
    }
    float3 param_28 = n;
    float param_29 = open;
    float3 dome = ambientLight(param_28, param_29, _593, sunLight, domeLight, airLight);
    float3 param_30 = n;
    float3 param_31 = float3(_593.sun);
    float3 total = (dome + (key * received(param_30, param_31, softness, stockingCover, _593, _1267))) + glow;
    float3 param_32 = base;
    float3 param_33 = n;
    float3 param_34 = v;
    float3 param_35 = float3(_593.sun);
    float param_36 = pore;
    float3 param_37 = n;
    float3 param_38 = v;
    float3 param_39 = float3(_593.sun);
    float3 param_40 = n;
    float3 param_41 = v;
    float param_42 = open;
    float3 rgb = ((base * (dome + glow)) + ((lit(param_32, param_33, param_34, param_35, param_36, wetness, softness, hairDepth, stockingCover, _593, _1267, in.secondary, in.tint, in.fiber) + float3(wetSheen(param_37, param_38, param_39, wetness, stockingCover, _1267))) * key)) + wetMirror(param_40, param_41, param_42, wetness, stockingCover, _593, _1267, sunLight, domeLight, airLight);
    if (_593.polish > 0.0)
    {
        float3 param_43 = base;
        float3 param_44 = n;
        float3 param_45 = v;
        float param_46 = open;
        rgb += surroundingGloss(param_43, param_44, param_45, param_46, wetness, hairDepth, stockingCover, _593, _1267, in.secondary, sunLight, domeLight, airLight);
    }
    uint4 nearby = lampsNearby(position, _6044, _6070);
    LampRay param_54;
    LampRay param_55;
    for (int i = 0; i < 16; i += 2)
    {
        uint4 param_47 = nearby;
        int param_48 = i;
        int a = lampAt(param_47, param_48);
        if (a == 255)
        {
            break;
        }
        uint4 param_49 = nearby;
        int param_50 = i + 1;
        int b = lampAt(param_49, param_50);
        int param_51 = a;
        int param_52 = b;
        float3 param_53 = n;
        lampPair(param_51, param_52, param_53, param_54, param_55, position, _6070, lampShadow, lampShadowSmplr);
        LampRay first = param_54;
        LampRay second = param_55;
        LampRay param_56 = first;
        float3 param_57 = base;
        float3 param_58 = n;
        float3 param_59 = v;
        float param_60 = pore;
        float3 param_61 = total;
        float3 param_62 = rgb;
        addLamp(param_56, param_57, param_58, param_59, param_60, param_61, param_62, wetness, softness, hairDepth, stockingCover, _593, _1267, in.secondary, in.tint, in.fiber);
        total = param_61;
        rgb = param_62;
        if (b == 255)
        {
            break;
        }
        LampRay param_63 = second;
        float3 param_64 = base;
        float3 param_65 = n;
        float3 param_66 = v;
        float param_67 = pore;
        float3 param_68 = total;
        float3 param_69 = rgb;
        addLamp(param_63, param_64, param_65, param_66, param_67, param_68, param_69, wetness, softness, hairDepth, stockingCover, _593, _1267, in.secondary, in.tint, in.fiber);
        total = param_68;
        rgb = param_69;
    }
    float3 param_70 = total;
    rgb *= (tone(param_70) / fast::max(total, float3(9.9999997473787516355514526367188e-05)));
    if (unlit(_1267, in.tint))
    {
        rgb = in.tint.xyz;
    }
    bool _11132 = skinSurface(stockingCover, _1267);
    bool _11137;
    if (!_11132)
    {
        _11137 = hair(_1267);
    }
    else
    {
        _11137 = _11132;
    }
    if (_11137)
    {
        float3 param_71 = rgb;
        rgb = softHighlights(param_71);
    }
    if (_1267.surface == 3)
    {
        float3 param_72 = total * 1.60000002384185791015625;
        float3 param_73 = rgb;
        float3 param_74 = base;
        float3 param_75 = mix(float3(1.0), fast::min(tone(param_72), float3(1.0)), float3(_593.polish));
        rgb = eyeLight(param_73, param_74, param_75, in.uv);
    }
    float param_76 = length(in.offset);
    float3 haze = hazeAt(param_76, _593, position);
    if (!unlit(_1267, in.tint))
    {
        float3 param_77 = ((base * 0.800000011920928955078125) * base) * (float3(1.0) - haze);
        float param_78 = opacity;
        recordAlbedo(param_77, param_78, out.finalAlbedo);
    }
    float3 param_79 = -v;
    float3 param_80 = airColor(param_79, _593, sunLight, airLight);
    float3 param_81 = mix(rgb, display(param_80), haze);
    float param_82 = opacity;
    float3 param_83 = airLight;
    float4 _11198 = developed(param_81, param_82, param_83, _593);
    out.finalColor = _11198;
    out.finalMotion.xy = finalMotion;
    return out;
}
