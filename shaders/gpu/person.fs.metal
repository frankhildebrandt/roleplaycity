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
    float3 twin;
};

struct Crease
{
    float4 pivot;
    float4 axis;
    float4 bend;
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
    float4 colDiffuse;
    float4 detail;
    int surface;
    float soak;
    uint cameraOwner;
    float lodFade;
    float4 zones[8];
    float4 blend;
    float2 foldSize;
    float lodBacking;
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

struct Crease_1
{
    float4 pivot;
    float4 axis;
    float4 bend;
};

struct Folds
{
    Crease_1 creases[9];
};

constant spvUnsafeArray<float2, 12> _2145 = spvUnsafeArray<float2, 12>({ float2(0.1599999964237213134765625, 0.100000001490116119384765625), float2(-0.20999999344348907470703125, 0.25), float2(-0.119999997317790985107421875, -0.37000000476837158203125), float2(0.4600000083446502685546875, -0.119999997317790985107421875), float2(0.2700000107288360595703125, 0.5299999713897705078125), float2(-0.589999973773956298828125, -0.119999997317790985107421875), float2(-0.449999988079071044921875, 0.60000002384185791015625), float2(0.36000001430511474609375, -0.660000026226043701171875), float2(0.800000011920928955078125, 0.20999999344348907470703125), float2(-0.5099999904632568359375, -0.689999997615814208984375), float2(0.0500000007450580596923828125, 0.930000007152557373046875), float2(0.7799999713897705078125, -0.569999992847442626953125) });
constant spvUnsafeArray<float3, 15> _2946 = spvUnsafeArray<float3, 15>({ float3(0.930000007152557373046875, 0.75, 0.5099999904632568359375), float3(0.62999999523162841796875, 0.3400000035762786865234375, 0.1599999964237213134765625), float3(0.60000002384185791015625, 0.3499999940395355224609375, 0.4900000095367431640625), float3(0.37000000476837158203125, 0.1599999964237213134765625, 0.3400000035762786865234375), float3(0.37000000476837158203125, 0.4900000095367431640625, 0.36000001430511474609375), float3(0.1500000059604644775390625, 0.23000000417232513427734375, 0.37999999523162841796875), float3(0.20000000298023223876953125, 0.180000007152557373046875, 0.20999999344348907470703125), float3(0.953000009059906005859375, 0.88999998569488525390625, 0.811999976634979248046875), float3(0.851000010967254638671875, 0.62699997425079345703125, 0.18400000035762786865234375), float3(0.9409999847412109375, 0.4979999959468841552734375, 0.689999997615814208984375), float3(0.658999979496002197265625, 0.122000001370906829833984375, 0.17299999296665191650390625), float3(0.122000001370906829833984375, 0.6549999713897705078125, 0.658999979496002197265625), float3(0.1410000026226043701171875, 0.282000005245208740234375, 0.768999993801116943359375), float3(0.05900000035762786865234375, 0.477999985218048095703125, 0.2980000078678131103515625), float3(0.071000002324581146240234375, 0.05900000035762786865234375, 0.07500000298023223876953125) });
constant spvUnsafeArray<float3, 3> _3380 = spvUnsafeArray<float3, 3>({ float3(1.0, 0.5099999904632568359375, 0.2800000011920928955078125), float3(0.930000007152557373046875, 0.2899999916553497314453125, 0.4000000059604644775390625), float3(0.810000002384185791015625, 0.20000000298023223876953125, 0.10999999940395355224609375) });
constant spvUnsafeArray<float3, 15> _3446 = spvUnsafeArray<float3, 15>({ float3(0.85000002384185791015625, 0.38999998569488525390625, 0.4600000083446502685546875), float3(0.89999997615814208984375, 0.3300000131130218505859375, 0.23999999463558197021484375), float3(0.75, 0.085000000894069671630859375, 0.12999999523162841796875), float3(0.63999998569488525390625, 0.119999997317790985107421875, 0.319999992847442626953125), float3(0.430000007152557373046875, 0.064999997615814208984375, 0.10999999940395355224609375), float3(0.62999999523162841796875, 0.2899999916553497314453125, 0.25), float3(0.4199999868869781494140625, 0.12999999523162841796875, 0.300000011920928955078125), float3(0.768999993801116943359375, 0.537000000476837158203125, 0.435000002384185791015625), float3(0.94900000095367431640625, 0.54100000858306884765625, 0.4199999868869781494140625), float3(0.9409999847412109375, 0.33700001239776611328125, 0.114000000059604644775390625), float3(0.83099997043609619140625, 0.122000001370906829833984375, 0.556999981403350830078125), float3(0.41600000858306884765625, 0.17299999296665191650390625, 0.611999988555908203125), float3(0.1369999945163726806640625, 0.2669999897480010986328125, 0.709999978542327880859375), float3(0.05900000035762786865234375, 0.12899999320507049560546875, 0.3449999988079071044921875), float3(0.0900000035762786865234375, 0.07500000298023223876953125, 0.1019999980926513671875) });
constant spvUnsafeArray<int, 17> _10226 = spvUnsafeArray<int, 17>({ 1, 1, 81, 82, 83, 84, 85, 86, 87, 88, 73, 74, 75, 76, 1, 1, 33 });
constant spvUnsafeArray<float4, 132> _10399 = spvUnsafeArray<float4, 132>({ float4(64.0, 64.0, 128.0, 10.0), float4(192.0, 64.0, 128.0, 10.0), float4(64.0, 192.0, 128.0, 12.0), float4(192.0, 192.0, 128.0, 10.0), float4(896.0, 128.0, 256.0, 4.0), float4(320.0, 64.0, 128.0, 10.0), float4(448.0, 64.0, 128.0, 10.0), float4(320.0, 192.0, 128.0, 10.0), float4(128.0, 384.0, 256.0, 5.0), float4(384.0, 384.0, 256.0, 4.5), float4(640.0, 384.0, 256.0, 4.0), float4(768.0, 768.0, 512.0, 7.0), float4(128.0, 640.0, 256.0, 6.0), float4(384.0, 640.0, 256.0, 5.0), float4(128.0, 896.0, 256.0, 6.0), float4(384.0, 896.0, 256.0, 5.0), float4(1152.0, 128.0, 256.0, 6.0), float4(1408.0, 128.0, 256.0, 6.0), float4(1664.0, 128.0, 256.0, 6.0), float4(1920.0, 128.0, 256.0, 6.0), float4(1152.0, 384.0, 256.0, 6.0), float4(1408.0, 384.0, 256.0, 6.0), float4(1664.0, 384.0, 256.0, 7.0), float4(64.0, 1088.0, 128.0, 3.0), float4(192.0, 1088.0, 128.0, 3.0), float4(320.0, 1088.0, 128.0, 5.0), float4(448.0, 1088.0, 128.0, 4.0), float4(576.0, 1088.0, 128.0, 5.0), float4(704.0, 1088.0, 128.0, 6.0), float4(832.0, 1088.0, 128.0, 7.0), float4(960.0, 1088.0, 128.0, 4.0), float4(1088.0, 1088.0, 128.0, 6.0), float4(1216.0, 1088.0, 128.0, 8.0), float4(1344.0, 1088.0, 128.0, 5.0), float4(1472.0, 1088.0, 128.0, 7.0), float4(1600.0, 1088.0, 128.0, 5.0), float4(1920.0, 384.0, 256.0, 5.0), float4(1152.0, 640.0, 256.0, 6.0), float4(1408.0, 640.0, 256.0, 5.0), float4(1664.0, 640.0, 256.0, 4.0), float4(1728.0, 1088.0, 128.0, 5.0), float4(1856.0, 1088.0, 128.0, 6.0), float4(1984.0, 1088.0, 128.0, 7.0), float4(64.0, 1216.0, 128.0, 5.0), float4(192.0, 1216.0, 128.0, 6.0), float4(320.0, 1216.0, 128.0, 6.0), float4(448.0, 1216.0, 128.0, 5.0), float4(576.0, 1216.0, 128.0, 5.0), float4(704.0, 1216.0, 128.0, 6.0), float4(832.0, 1216.0, 128.0, 5.0), float4(1920.0, 640.0, 256.0, 7.0), float4(1152.0, 896.0, 256.0, 5.0), float4(1408.0, 896.0, 256.0, 5.0), float4(1664.0, 896.0, 256.0, 6.0), float4(1920.0, 896.0, 256.0, 5.0), float4(960.0, 1216.0, 128.0, 5.0), float4(1088.0, 1216.0, 128.0, 6.0), float4(1216.0, 1216.0, 128.0, 5.0), float4(1344.0, 1216.0, 128.0, 6.0), float4(1472.0, 1216.0, 128.0, 6.0), float4(1600.0, 1216.0, 128.0, 5.0), float4(1728.0, 1216.0, 128.0, 5.0), float4(1856.0, 1216.0, 128.0, 7.0), float4(1984.0, 1216.0, 128.0, 6.0), float4(128.0, 2432.0, 256.0, 5.5), float4(384.0, 2432.0, 256.0, 6.0), float4(640.0, 2432.0, 256.0, 6.0), float4(896.0, 2432.0, 256.0, 5.5), float4(1152.0, 2432.0, 256.0, 4.5), float4(1408.0, 2432.0, 256.0, 6.0), float4(1664.0, 2432.0, 256.0, 5.5), float4(1920.0, 2432.0, 256.0, 5.0), float4(128.0, 2688.0, 256.0, 7.0), float4(384.0, 2688.0, 256.0, 3.0), float4(640.0, 2688.0, 256.0, 5.0), float4(896.0, 2688.0, 256.0, 2.7000000476837158203125), float4(1152.0, 2688.0, 256.0, 2.5), float4(1408.0, 2688.0, 256.0, 2.599999904632568359375), float4(1664.0, 2688.0, 256.0, 2.7999999523162841796875), float4(1920.0, 2688.0, 256.0, 3.5), float4(64.0, 3904.0, 128.0, 10.0), float4(192.0, 3904.0, 128.0, 10.0), float4(320.0, 3904.0, 128.0, 8.0), float4(448.0, 3904.0, 128.0, 9.0), float4(576.0, 3904.0, 128.0, 8.0), float4(704.0, 3904.0, 128.0, 8.0), float4(832.0, 3904.0, 128.0, 6.0), float4(960.0, 3904.0, 128.0, 5.0), float4(128.0, 2944.0, 256.0, 6.0), float4(384.0, 2944.0, 256.0, 5.0), float4(640.0, 2944.0, 256.0, 5.0), float4(896.0, 2944.0, 256.0, 5.0), float4(1152.0, 2944.0, 256.0, 7.0), float4(1408.0, 2944.0, 256.0, 6.0), float4(1664.0, 2944.0, 256.0, 5.0), float4(1920.0, 2944.0, 256.0, 5.0), float4(128.0, 3200.0, 256.0, 5.0), float4(384.0, 3200.0, 256.0, 4.5), float4(640.0, 3200.0, 256.0, 4.0), float4(896.0, 3200.0, 256.0, 5.0), float4(1152.0, 3200.0, 256.0, 3.5), float4(1408.0, 3200.0, 256.0, 4.0), float4(1664.0, 3200.0, 256.0, 5.0), float4(1920.0, 3200.0, 256.0, 5.0), float4(64.0, 4032.0, 128.0, 3.5), float4(192.0, 4032.0, 128.0, 5.0), float4(320.0, 4032.0, 128.0, 4.0), float4(448.0, 4032.0, 128.0, 3.5), float4(576.0, 4032.0, 128.0, 4.0), float4(704.0, 4032.0, 128.0, 4.0), float4(832.0, 4032.0, 128.0, 4.0), float4(960.0, 4032.0, 128.0, 5.0), float4(128.0, 3456.0, 256.0, 2.0), float4(384.0, 3456.0, 256.0, 3.0), float4(640.0, 3456.0, 256.0, 2.0), float4(896.0, 3456.0, 256.0, 3.0), float4(1152.0, 3456.0, 256.0, 4.0), float4(1408.0, 3456.0, 256.0, 3.0), float4(1664.0, 3456.0, 256.0, 2.2000000476837158203125), float4(1920.0, 3456.0, 256.0, 3.5), float4(128.0, 3712.0, 256.0, 3.0), float4(384.0, 3712.0, 256.0, 3.5), float4(640.0, 3712.0, 256.0, 3.5), float4(896.0, 3712.0, 256.0, 3.5), float4(1152.0, 3712.0, 256.0, 3.0), float4(1408.0, 3712.0, 256.0, 3.5), float4(1664.0, 3712.0, 256.0, 3.5), float4(1920.0, 3712.0, 256.0, 4.0), float4(448.0, 192.0, 128.0, 12.0), float4(576.0, 64.0, 128.0, 12.0), float4(896.0, 384.0, 256.0, 12.0), float4(704.0, 64.0, 128.0, 28.0) });
constant spvUnsafeArray<float, 16> _12784 = spvUnsafeArray<float, 16>({ 0.017999999225139617919921875, 0.0419999994337558746337890625, 0.0280000008642673492431640625, 0.0570000000298023223876953125, 0.061999998986721038818359375, 0.0719999969005584716796875, 0.07400000095367431640625, 0.0379999987781047821044921875, 0.0599999986588954925537109375, 0.02199999988079071044921875, 0.054999999701976776123046875, 0.0460000000894069671630859375, 0.0320000015199184417724609375, 0.0430000014603137969970703125, 0.06599999964237213134765625, 0.0 });
constant spvUnsafeArray<float, 36> _14649 = spvUnsafeArray<float, 36>({ 0.14200000464916229248046875, 0.254000008106231689453125, 0.361999988555908203125, 0.430000007152557373046875, 0.500999987125396728515625, 0.568000018596649169921875, 0.614000022411346435546875, 0.711000025272369384765625, 0.662000000476837158203125, 0.68599998950958251953125, 0.591000020503997802734375, 0.790000021457672119140625, 0.1739999949932098388671875, 0.21199999749660491943359375, 0.3079999983310699462890625, 0.397000014781951904296875, 0.46700000762939453125, 0.537000000476837158203125, 0.638000011444091796875, 0.7469999790191650390625, 1.08000004291534423828125, 1.08000004291534423828125, 0.4839999973773956298828125, 0.60399997234344482421875, 0.412000000476837158203125, 0.4930000007152557373046875, 0.453000009059906005859375, 0.323000013828277587890625, 0.566999971866607666015625, 0.513000011444091796875, 0.472999989986419677734375, 0.52600002288818359375, 0.462999999523162841796875, 0.6549999713897705078125, 0.694999992847442626953125, 0.75 });
constant spvUnsafeArray<float, 6> _15348 = spvUnsafeArray<float, 6>({ 0.0, 0.1500000059604644775390625, 0.300000011920928955078125, 0.449999988079071044921875, 0.60000002384185791015625, 0.800000011920928955078125 });
constant spvUnsafeArray<float4, 24> _15377 = spvUnsafeArray<float4, 24>({ float4(0.0, 1.0, 0.0, 1.0), float4(0.039999999105930328369140625, 12.0, 0.0, 0.5), float4(0.0, 1.0, 0.0, 1.0), float4(0.12999999523162841796875, 26.0, 0.0500000007450580596923828125, 0.0), float4(0.0, 1.0, 0.0, 1.0), float4(0.0199999995529651641845703125, 9.0, 0.0, 0.60000002384185791015625), float4(0.0, 1.0, 0.0, 3.400000095367431640625), float4(0.3400000035762786865234375, 16.0, 0.100000001490116119384765625, 0.0), float4(0.17000000178813934326171875, 9.0, 0.0500000007450580596923828125, 0.300000011920928955078125), float4(0.0, 1.0, 0.0, 1.2999999523162841796875), float4(0.0, 1.0, 0.0, 1.7000000476837158203125), float4(0.0, 1.0, 0.0, 2.2000000476837158203125), float4(0.0, 1.0, 0.0, 1.0), float4(0.0500000007450580596923828125, 20.0, 0.0, 0.0), float4(0.0500000007450580596923828125, 20.0, 0.0, 0.0), float4(0.0500000007450580596923828125, 20.0, 0.0, 0.0), float4(0.070000000298023223876953125, 18.0, 0.0, 0.20000000298023223876953125), float4(0.070000000298023223876953125, 18.0, 0.0, 0.20000000298023223876953125), float4(0.070000000298023223876953125, 18.0, 0.0, 0.20000000298023223876953125), float4(0.070000000298023223876953125, 18.0, 0.0, 0.20000000298023223876953125), float4(0.2599999904632568359375, 22.0, 0.1599999964237213134765625, 0.0), float4(1.10000002384185791015625, 210.0, 0.62000000476837158203125, 0.0), float4(0.62000000476837158203125, 64.0, 0.36000001430511474609375, 0.0), float4(1.2999999523162841796875, 46.0, 0.550000011920928955078125, 0.0) });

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
void lodCoverage(constant Draw& _2672, thread float4& gl_FragCoord)
{
    float rank = fract(52.98291778564453125 * fract(dot(floor(gl_FragCoord.xy), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));
    if ((rank < abs(_2672.lodFade)) == (_2672.lodFade > 0.0))
    {
        discard_fragment();
    }
}

static inline __attribute__((always_inline))
void recordMotion(thread const bool& lasting, thread const bool& cameraOwner, constant Frame& _1088, thread float3& offset, thread float3& former, thread float4& finalMotion)
{
    float4 now = _1088.viewProjection * float4(offset, 1.0);
    float4 before = _1088.previousView * float4(former, 1.0);
    bool _1593 = _1088.tracking > 0.0;
    bool _1600;
    if (_1593)
    {
        _1600 = before.w > 0.00999999977648258209228515625;
    }
    else
    {
        _1600 = _1593;
    }
    bool known = _1600;
    float2 _1603;
    if (known)
    {
        _1603 = (((now.xy / float2(now.w)) - _1088.jitter) - (before.xy / float2(before.w))) * 0.5;
    }
    else
    {
        _1603 = float2(0.0);
    }
    float2 travel = _1603;
    float mask = float(cameraOwner);
    float4 _1636;
    if (_1088.tracking > 0.0)
    {
        _1636 = float4(select(float2(4.0), travel, bool2(lasting)), mask, 1.0);
    }
    else
    {
        _1636 = float4(mask);
    }
    finalMotion = _1636;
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
    float _1192;
    if (lag > 0.0)
    {
        _1192 = sqrt(aside2 + chord2);
    }
    else
    {
        _1192 = _distance;
    }
    float nearest = _1192;
    float param = (spot.w - lag) / 90.0;
    float _1211 = ease(param);
    float param_1 = nearest / spot.z;
    return ((way.w * _1211) * fast::max(1.0 - ((lag + way.z) / 240.0), 0.0)) * withinFront(param_1).y;
}

static inline __attribute__((always_inline))
void crossCells(thread const int& count, thread const float2& place, thread float4& air, thread float& storms, constant Frame& _1088)
{
    for (int i = 0; i < count; i++)
    {
        float4 spot = _1088.front[3 * i];
        float4 way = _1088.front[(3 * i) + 1];
        float2 from = place - spot.xy;
        float _distance = length(from);
        if (_distance > ((1.60000002384185791015625 * spot.z) + (240.0 * length(way.xy))))
        {
            continue;
        }
        float param = _distance / spot.z;
        float4 share = _1088.front[(3 * i) + 2] * withinFront(param);
        float4 param_1 = spot;
        float4 param_2 = way;
        float2 param_3 = from;
        float param_4 = _distance;
        air = fast::max(air, float4(share.xyz, frontMoisture(param_1, param_2, param_3, param_4)));
        storms = fast::max(storms, share.w);
    }
}

static inline __attribute__((always_inline))
void visitWeather(thread const float2& place, thread float4& weather, constant Frame& _1088, thread float& thunder)
{
    if (_1088.frontCount == 0)
    {
        return;
    }
    weather = _1088.baseWeather;
    thunder = _1088.baseThunder;
    int param = _1088.frontCount;
    float2 param_1 = place;
    float4 param_2 = weather;
    float param_3 = thunder;
    crossCells(param, param_1, param_2, param_3, _1088);
    weather = param_2;
    thunder = param_3;
}

static inline __attribute__((always_inline))
float3 throughAir(thread const float& height, constant Frame& _1088)
{
    float path = (1.0 / (height + (0.02500000037252902984619140625 * exp((-11.0) * height)))) - 1.0;
    return float3(3.0, 2.8599998950958251953125, 2.61999988555908203125) * exp(float3(0.039999999105930328369140625, 0.087999999523162841796875, 0.185000002384185791015625) * ((-path) * (1.0 + (0.449999988079071044921875 * _1088.duskGlow.w))));
}

static inline __attribute__((always_inline))
float nightfall(constant Frame& _1088)
{
    return smoothstep(0.0199999995529651641845703125, 0.300000011920928955078125, -_1088.skySun.y);
}

static inline __attribute__((always_inline))
float moonlight(constant Frame& _1088)
{
    return nightfall(_1088) * _1088.moon.w;
}

static inline __attribute__((always_inline))
float3 sunColor(thread float4& weather, constant Frame& _1088)
{
    float param = fast::max(_1088.skySun.y, 0.0);
    float3 key = (throughAir(param, _1088) * smoothstep(0.0, 0.07500000298023223876953125, _1088.skySun.y)) + (float3(0.1500000059604644775390625, 0.22200000286102294921875, 0.3449999988079071044921875) * moonlight(_1088));
    return (key * (1.0 - (0.949999988079071044921875 * weather.x))) * (1.0 - (0.75 * weather.z));
}

static inline __attribute__((always_inline))
float daylight(constant Frame& _1088)
{
    return smoothstep(-0.1500000059604644775390625, 0.20999999344348907470703125, _1088.skySun.y);
}

static inline __attribute__((always_inline))
float dusk(thread float4& weather, constant Frame& _1088)
{
    return (1.0 - smoothstep(0.0, (_1088.skySun.y > 0.0) ? 0.4600000083446502685546875 : 0.17000000178813934326171875, abs(_1088.skySun.y))) * (1.0 - weather.x);
}

static inline __attribute__((always_inline))
float twilight(thread float4& weather, constant Frame& _1088)
{
    return ((1.0 - smoothstep(-0.100000001490116119384765625, 0.100000001490116119384765625, _1088.skySun.y)) * smoothstep(-0.37999999523162841796875, -0.07999999821186065673828125, _1088.skySun.y)) * (1.0 - weather.z);
}

static inline __attribute__((always_inline))
float late(thread float4& weather, constant Frame& _1088)
{
    return (smoothstep(-0.20999999344348907470703125, -0.039999999105930328369140625, _1088.skySun.y) * (1.0 - smoothstep(0.02999999932944774627685546875, 0.2599999904632568359375, _1088.skySun.y))) * (1.0 - weather.x);
}

static inline __attribute__((always_inline))
float cold(constant Frame& _1088)
{
    return fast::clamp(12.0 * _1088.snow, 0.0, 1.0);
}

static inline __attribute__((always_inline))
float gloom(thread float& thunder)
{
    return 1.0 - (0.449999988079071044921875 * thunder);
}

static inline __attribute__((always_inline))
float3 flashLight(constant Frame& _1088)
{
    return float3(0.4199999868869781494140625, 0.5, 0.7200000286102294921875) * _1088.storm.z;
}

static inline __attribute__((always_inline))
float3 domeColor(thread float4& weather, constant Frame& _1088, thread float& thunder)
{
    float day = daylight(_1088);
    float3 clear = (((mix(float3(0.0280000008642673492431640625, 0.0439999997615814208984375, 0.09399999678134918212890625), float3(0.449999988079071044921875, 0.5299999713897705078125, 0.660000026226043701171875), float3(day)) + (((_1088.duskGlow.xyz * 0.189999997615814208984375) + float3(0.0, 0.0, 0.006000000052154064178466796875)) * dusk(weather, _1088))) + (float3(0.0500000007450580596923828125, 0.092000000178813934326171875, 0.20499999821186065673828125) * twilight(weather, _1088))) + ((_1088.afterglow.xyz * 0.20000000298023223876953125) * late(weather, _1088))) + (float3(0.0500000007450580596923828125, 0.0719999969005584716796875, 0.11200000345706939697265625) * (nightfall(_1088) - moonlight(_1088)));
    float3 cover = mix(float3(0.04500000178813934326171875, 0.056000001728534698486328125, 0.07999999821186065673828125), float3(0.7200000286102294921875, 0.7599999904632568359375, 0.819999992847442626953125), float3(day));
    return ((mix(clear, cover, float3(fast::max(weather.x, 0.699999988079071044921875 * weather.z))) * (1.0 - ((0.2199999988079071044921875 * weather.y) * (1.0 - cold(_1088))))) * gloom(thunder)) + flashLight(_1088);
}

static inline __attribute__((always_inline))
float3 greyColor(constant Frame& _1088)
{
    return mix(float3(0.008000000379979610443115234375, 0.010999999940395355224609375, 0.0170000009238719940185546875), float3(0.569999992847442626953125, 0.62999999523162841796875, 0.680000007152557373046875), float3(daylight(_1088)));
}

static inline __attribute__((always_inline))
float3 horizonColor(thread float4& weather, constant Frame& _1088, thread float& thunder)
{
    float day = daylight(_1088);
    float3 noon = mix(float3(0.579999983310699462890625, 0.920000016689300537109375, 1.2799999713897705078125), float3(0.959999978542327880859375, 1.0, 1.0299999713897705078125), float3(0.5 * _1088.duskGlow.w));
    float3 clear = (mix(float3(0.00650000013411045074462890625, 0.01200000010430812835693359375, 0.02899999916553497314453125), noon, float3(day)) + ((((_1088.duskGlow.xyz * 0.7599999904632568359375) - float3(0.0, 0.0199999995529651641845703125, 0.180000007152557373046875)) * dusk(weather, _1088)) * day)) + (float3(0.0949999988079071044921875, 0.13500000536441802978515625, 0.23499999940395355224609375) * twilight(weather, _1088));
    return (mix(clear, greyColor(_1088), float3(fast::clamp((weather.x * 0.85000002384185791015625) + (weather.z * 0.5), 0.0, 1.0))) * (1.0 - (0.25 * weather.y))) * gloom(thunder);
}

static inline __attribute__((always_inline))
float3 zenithColor(thread float4& weather, constant Frame& _1088, thread float& thunder)
{
    float3 noon = mix(float3(0.02999999932944774627685546875, 0.2150000035762786865234375, 0.7400000095367431640625), float3(0.119999997317790985107421875, 0.3300000131130218505859375, 0.75), float3(0.60000002384185791015625 * _1088.duskGlow.w));
    float3 clear = mix(float3(0.001599999959580600261688232421875, 0.00319999991916120052337646484375, 0.011500000022351741790771484375), fast::max(noon, float3(0.0)), float3(daylight(_1088))) + (float3(0.01200000010430812835693359375, 0.034000001847743988037109375, 0.119999997317790985107421875) * twilight(weather, _1088));
    return mix(clear, horizonColor(weather, _1088, thunder) * 0.89999997615814208984375, float3(fast::max(smoothstep(0.3499999940395355224609375, 1.0, weather.x), 0.800000011920928955078125 * weather.z)));
}

static inline __attribute__((always_inline))
void setDaylight(thread float4& weather, constant Frame& _1088, thread float& thunder, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, thread float3& emberLight)
{
    sunLight = sunColor(weather, _1088);
    domeLight = domeColor(weather, _1088, thunder);
    zenithLight = zenithColor(weather, _1088, thunder);
    float3 _5561 = horizonColor(weather, _1088, thunder);
    airLight = _5561;
    coverLight = _5561;
    lateLight = _1088.afterglow.xyz * late(weather, _1088);
    emberLight = _1088.duskGlow.xyz * late(weather, _1088);
    if (_1088.frontCount == 0)
    {
        return;
    }
    float4 local = weather;
    float loud = thunder;
    weather = _1088.baseWeather;
    thunder = _1088.baseThunder;
    airLight = horizonColor(weather, _1088, thunder);
    lateLight = _1088.afterglow.xyz * late(weather, _1088);
    emberLight = _1088.duskGlow.xyz * late(weather, _1088);
    weather = local;
    thunder = loud;
}

static inline __attribute__((always_inline))
void setDaylight(thread const float2& place, thread float4& weather, constant Frame& _1088, thread float& thunder, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, thread float3& emberLight)
{
    float2 param = place;
    visitWeather(param, weather, _1088, thunder);
    setDaylight(weather, _1088, thunder, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight);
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
    float _3504 = grain(param);
    float3 param_1 = i + float3(1.0, 0.0, 0.0);
    float _3509 = grain(param_1);
    float3 param_2 = i + float3(0.0, 1.0, 0.0);
    float _3514 = grain(param_2);
    float3 param_3 = i + float3(1.0, 1.0, 0.0);
    float _3519 = grain(param_3);
    float4 a = float4(_3504, _3509, _3514, _3519);
    i.z += 1.0;
    float3 param_4 = i;
    float _3528 = grain(param_4);
    float3 param_5 = i + float3(1.0, 0.0, 0.0);
    float _3532 = grain(param_5);
    float3 param_6 = i + float3(0.0, 1.0, 0.0);
    float _3536 = grain(param_6);
    float3 param_7 = i + float3(1.0, 1.0, 0.0);
    float _3540 = grain(param_7);
    float4 b = float4(_3528, _3532, _3536, _3540);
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
float3 shortsColor(thread float3& cloth, constant Draw& _2672, thread float2& uv)
{
    float waist = uv.x;
    float hem = uv.y;
    if (_2672.detail.w == 3.0)
    {
        float param = hem;
        float param_1 = 0.03599999845027923583984375;
        float stripe = smoothstep(-0.1500000059604644775390625, 0.20000000298023223876953125, layerRib(param, param_1));
        cloth = mix(cloth, float3(0.7799999713897705078125, 0.810000002384185791015625, 0.819999992847442626953125), float3(stripe));
    }
    float3 elastic = _2672.colDiffuse.xyz * 0.680000007152557373046875;
    float tape = fast::max(smoothstep(-0.001000000047497451305389404296875, 0.001000000047497451305389404296875, waist), 1.0 - smoothstep(-0.00200000009499490261077880859375, 0.0, hem));
    cloth = mix(cloth, elastic, float3(tape));
    float param_2 = hem - 0.0030000000260770320892333984375;
    float param_3 = 0.0007999999797903001308441162109375;
    float param_4 = waist + 0.0030000000260770320892333984375;
    float param_5 = 0.0007999999797903001308441162109375;
    float seam = layerLine(param_2, param_3) + layerLine(param_4, param_5);
    cloth *= (1.0 - (0.23000000417232513427734375 * seam));
    if (_2672.detail.w != 5.0)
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
float3 sockColor(thread float3& cloth, constant Draw& _2672, thread float2& uv, thread float3& rest)
{
    float band = smoothstep(-0.001000000047497451305389404296875, 0.00200000009499490261077880859375, uv.y);
    float param = rest.x + rest.z;
    float param_1 = 0.0040000001899898052215576171875;
    cloth *= ((1.0 - (0.14000000059604644775390625 * band)) + ((0.07999999821186065673828125 * band) * layerRib(param, param_1)));
    if (_2672.detail.w == 8.0)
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
float3 gloveColor(thread float3& cloth, thread const float& grain_1, constant Frame& _1088, thread float3& position, constant Draw& _2672, thread float2& uv, thread float3& rest, thread float3& normal)
{
    float cuff = 1.0 - smoothstep(-0.0320000015199184417724609375, -0.02999999932944774627685546875, uv.y);
    float param = uv.y + 0.02500000037252902984619140625;
    float param_1 = 0.0013999999500811100006103515625;
    cloth *= ((1.0 - (0.23000000417232513427734375 * cuff)) - (0.2199999988079071044921875 * layerLine(param, param_1)));
    if (_2672.detail.w == 11.0)
    {
        float param_2 = uv.x + (0.449999988079071044921875 * abs(rest.z));
        float param_3 = 0.0030000000260770320892333984375;
        float rib = layerRib(param_2, param_3);
        return cloth * ((1.0 + (0.1500000059604644775390625 * rib)) + (0.2599999904632568359375 * grain_1));
    }
    float grazing = 1.0 - abs(dot(fast::normalize(normal), fast::normalize(float3(_1088.eye) - position)));
    return cloth + ((float3(0.10999999940395355224609375, 0.119999997317790985107421875, 0.12999999523162841796875) * grazing) * grazing);
}

static inline __attribute__((always_inline))
float3 layerColor(constant Frame& _1088, thread float3& position, constant Draw& _2672, thread float2& uv, thread float3& rest, thread float2& secondary, thread float3& normal, texture2d<float> texture0, sampler texture0Smplr)
{
    if (_1088.pass == 1)
    {
        return float3(1.0);
    }
    if (_2672.detail.w >= 12.0)
    {
        float3 leather = texture0.sample(texture0Smplr, uv).xyz;
        bool _4393 = _2672.detail.w == 12.0;
        bool _4400;
        if (!_4393)
        {
            _4400 = secondary.x > 0.5;
        }
        else
        {
            _4400 = _4393;
        }
        if (_4400)
        {
            return leather;
        }
        float light = dot(leather, float3(0.23000000417232513427734375, 0.62999999523162841796875, 0.14000000059604644775390625));
        return _2672.colDiffuse.xyz * (0.5 + (0.4199999868869781494140625 * sqrt(fast::min(1.89999997615814208984375, light * 34.0))));
    }
    float close = 1.0 - smoothstep(0.001000000047497451305389404296875, 0.0040000001899898052215576171875, length(fwidth(rest)));
    float _4431;
    if (close > 0.0)
    {
        float3 param = rest * 770.0;
        _4431 = tissue(param) * close;
    }
    else
    {
        _4431 = 0.0;
    }
    float fiber = _4431;
    float3 cloth = _2672.colDiffuse.xyz * (1.0 + (0.17000000178813934326171875 * fiber));
    if (_2672.detail.w <= 5.0)
    {
        float3 param_1 = cloth;
        float3 _4458 = shortsColor(param_1, _2672, uv);
        return _4458;
    }
    if (_2672.detail.w <= 8.0)
    {
        float3 param_2 = cloth;
        float3 _4467 = sockColor(param_2, _2672, uv, rest);
        return _4467;
    }
    float3 param_3 = cloth;
    float param_4 = fiber;
    float3 _4473 = gloveColor(param_3, param_4, _1088, position, _2672, uv, rest, normal);
    return _4473;
}

static inline __attribute__((always_inline))
int zoneOf(thread const int& role)
{
    if (role >= 14)
    {
        return role - 10;
    }
    if (role == 1)
    {
        return 1;
    }
    if (role == 4)
    {
        return 3;
    }
    bool _9889 = ((role == 2) || (role == 3)) || (role == 5);
    bool _9898;
    if (!_9889)
    {
        _9898 = (role >= 10) && (role <= 13);
    }
    else
    {
        _9898 = _9889;
    }
    return _9898 ? 2 : 0;
}

static inline __attribute__((always_inline))
bool hide(constant Draw& _2672, thread float2& secondary)
{
    bool _7094 = _2672.surface != 15;
    bool _7102;
    if (!_7094)
    {
        _7102 = _2672.detail.w <= 4194304.0;
    }
    else
    {
        _7102 = _7094;
    }
    if (_7102)
    {
        return false;
    }
    int role = int(round(secondary.x));
    int param = role;
    int zone = zoneOf(param);
    if (_2672.zones[zone].w > float(zone == 0))
    {
        return false;
    }
    return (_2672.detail.w <= 5242880.0) || (role != 1);
}

static inline __attribute__((always_inline))
int clothCode(constant Draw& _2672)
{
    int _15327;
    if (_2672.surface == 15)
    {
        _15327 = 255 - int((_2672.colDiffuse.w * 255.0) + 0.5);
    }
    else
    {
        _15327 = 0;
    }
    return _15327;
}

static inline __attribute__((always_inline))
int material(constant Draw& _2672)
{
    return min((clothCode(_2672) & 31), 23);
}

static inline __attribute__((always_inline))
float2 leatherFolds(thread float3& rest)
{
    float3 p = float3(abs(rest.x), rest.y, rest.z);
    float along = dot(p, float3(0.680000007152557373046875, -0.680000007152557373046875, -0.2800000011920928955078125));
    float across = dot(p, float3(0.699999988079071044921875, 0.699999988079071044921875, 0.0));
    float3 param = float3(across * 12.0, along * 8.0, p.z * 12.0) + float3(5.0);
    float bend = tissue(param);
    float3 param_1 = float3((along * 33.0) + (1.5 * bend), across * 8.0, p.z * 9.0);
    float wide = tissue(param_1);
    float3 param_2 = float3((along * 68.0) + (2.400000095367431640625 * bend), across * 15.0, p.z * 16.0) + float3(9.0);
    float narrow = tissue(param_2);
    float sleeve = (1.0499999523162841796875 - (1.39999997615814208984375 * sqrt((wide * wide) + 0.0024000001139938831329345703125))) - (0.89999997615814208984375 * sqrt((narrow * narrow) + 0.0040000001899898052215576171875));
    float3 param_3 = float3(p.x * 9.0, (p.y * 17.0) + (p.x * 8.0), p.z * 9.0) + float3(3.0);
    float body = tissue(param_3);
    float arm = smoothstep(0.1550000011920928955078125, 0.23499999940395355224609375, p.x);
    return float2(arm * smoothstep(0.550000011920928955078125, 0.949999988079071044921875, sleeve), mix(0.0040000001899898052215576171875 * body, (0.006599999964237213134765625 * sleeve) * sleeve, arm));
}

static inline __attribute__((always_inline))
float3 leatherColor(thread const int& role, thread const float3& hide_1, thread float3& rest)
{
    if (role == 4)
    {
        return float3(0.560000002384185791015625, 0.579999983310699462890625, 0.61000001430511474609375);
    }
    float3 param = rest * 23.0;
    float3 param_1 = rest * 71.0;
    float worn = ((1.0 + (0.1599999964237213134765625 * tissue(param))) + (0.100000001490116119384765625 * tissue(param_1))) + (0.2800000011920928955078125 * leatherFolds(rest).x);
    return (hide_1 * worn) * ((role == 0) ? 1.0 : 0.800000011920928955078125);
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
float3 zoneShine(thread const float3& body, thread const float3& light, thread const float& sharpness, thread const float& strength, thread float3& offset, thread float3& normal, thread bool& gl_FrontFacing)
{
    float3 n = fast::normalize(normal);
    float3 v = -fast::normalize(offset);
    if (!gl_FrontFacing)
    {
        n = -n;
    }
    float band = dot(reflect(-v, n), float3(0.819999992847442626953125, 0.180000007152557373046875, 0.540000021457672119140625));
    float edge = 1.0 - fast::clamp(dot(n, v), 0.0, 1.0);
    return mix(body, light, float3(strength * ((1.0 / (1.0 + ((sharpness * band) * band))) + ((0.60000002384185791015625 * edge) * edge))));
}

static inline __attribute__((always_inline))
float3 velvetFinish(thread const float3& cloth, thread const float& facing)
{
    float edge = 1.0 - facing;
    float3 nap = (cloth * 0.4600000083446502685546875) + float3(0.14000000059604644775390625, 0.119999997317790985107421875, 0.14000000059604644775390625);
    return (cloth * (0.64999997615814208984375 + (0.0900000035762786865234375 * edge))) + ((nap * edge) * edge);
}

static inline __attribute__((always_inline))
float3 zoneMetal(thread const float3& dye, thread const bool& polished, thread float3& offset, thread float3& normal, thread bool& gl_FrontFacing)
{
    float3 ray = reflect(fast::normalize(offset), fast::normalize(normal));
    float sky = smoothstep(-0.3499999940395355224609375, 0.64999997615814208984375, ray.y);
    if (!polished)
    {
        float3 param = dye * (0.62000000476837158203125 + (0.23999999463558197021484375 * sky));
        float3 param_1 = mix(dye, float3(1.0), float3(0.449999988079071044921875));
        float param_2 = 5.0;
        float param_3 = 0.4199999868869781494140625;
        return zoneShine(param, param_1, param_2, param_3, offset, normal, gl_FrontFacing);
    }
    float3 param_4 = dye * (0.300000011920928955078125 + (0.660000026226043701171875 * sky));
    float3 param_5 = mix(dye, float3(1.0), float3(0.819999992847442626953125));
    float param_6 = 34.0;
    float param_7 = 0.87999999523162841796875;
    return zoneShine(param_4, param_5, param_6, param_7, offset, normal, gl_FrontFacing);
}

static inline __attribute__((always_inline))
float3 zoneGrain(thread const float3& dye, thread const float& period, thread const float& depth, thread float3& rest)
{
    float wander = 0.0040000001899898052215576171875 * sin((rest.y * 61.0) + (9.0 * rest.x));
    float param = (rest.x + rest.z) + wander;
    float param_1 = period;
    float param_2 = (rest.x - rest.z) + (1.7000000476837158203125 * wander);
    float param_3 = 0.37000000476837158203125 * period;
    float line = layerRib(param, param_1) + (0.5 * layerRib(param_2, param_3));
    return dye * (0.920000016689300537109375 + (depth * line));
}

static inline __attribute__((always_inline))
float3 zoneSolid(thread const int& cloth, thread const float3& dye, thread float3& offset, thread float3& rest, thread float3& normal, thread bool& gl_FrontFacing)
{
    float facing = fast::clamp(abs(dot(fast::normalize(normal), fast::normalize(offset))), 0.0, 1.0);
    if (cloth == 18)
    {
        float3 param = dye * 0.89999997615814208984375;
        float3 param_1 = float3(0.89999997615814208984375, 0.920000016689300537109375, 0.959999978542327880859375);
        float param_2 = 16.0;
        float param_3 = 0.17000000178813934326171875;
        return zoneShine(param, param_1, param_2, param_3, offset, normal, gl_FrontFacing);
    }
    if (cloth == 19)
    {
        float3 param_4 = dye;
        float param_5 = facing;
        return mix(dye, velvetFinish(param_4, param_5), float3(0.449999988079071044921875));
    }
    if (cloth == 20)
    {
        float3 param_6 = dye * 0.800000011920928955078125;
        float3 param_7 = float3(0.949999988079071044921875, 0.9700000286102294921875, 1.0);
        float param_8 = 70.0;
        float param_9 = 0.519999980926513671875;
        return zoneShine(param_6, param_7, param_8, param_9, offset, normal, gl_FrontFacing);
    }
    if ((cloth == 21) || (cloth == 22))
    {
        float3 param_10 = dye;
        bool param_11 = cloth == 21;
        return zoneMetal(param_10, param_11, offset, normal, gl_FrontFacing);
    }
    if (cloth == 23)
    {
        float3 play = float3(0.5) + (cos(float3((7.0 * facing) + (90.0 * rest.y)) - float3(0.0, 2.094399929046630859375, 4.18879985809326171875)) * 0.5);
        float3 param_12 = mix(dye, float3(0.930000007152557373046875, 0.910000026226043701171875, 0.87999999523162841796875) * (float3(0.800000011920928955078125) + (play * 0.300000011920928955078125)), float3(0.579999983310699462890625));
        float3 param_13 = float3(1.0);
        float param_14 = 20.0;
        float param_15 = 0.449999988079071044921875;
        return zoneShine(param_12, param_13, param_14, param_15, offset, normal, gl_FrontFacing);
    }
    if (cloth == 24)
    {
        float3 param_16 = dye;
        float param_17 = 0.004999999888241291046142578125;
        float param_18 = 0.1599999964237213134765625;
        float3 param_19 = zoneGrain(param_16, param_17, param_18, rest);
        float3 param_20 = float3(1.0, 0.9700000286102294921875, 0.89999997615814208984375);
        float param_21 = 40.0;
        float param_22 = 0.300000011920928955078125;
        return zoneShine(param_19, param_20, param_21, param_22, offset, normal, gl_FrontFacing);
    }
    float3 param_23 = dye;
    float param_24 = 0.0035999999381601810455322265625;
    float param_25 = 0.119999997317790985107421875;
    float3 param_26 = zoneGrain(param_23, param_24, param_25, rest);
    float3 param_27 = float3(1.0, 0.949999988079071044921875, 0.86000001430511474609375);
    float param_28 = 9.0;
    float param_29 = 0.07999999821186065673828125;
    return zoneShine(param_26, param_27, param_28, param_29, offset, normal, gl_FrontFacing);
}

static inline __attribute__((always_inline))
float3 satinFinish(thread const float3& cloth, thread const float3& n, thread const float3& v, constant Frame& _1088, thread float3& offset, thread float2& uv)
{
    float3 weft = (dfdy(offset) * dfdx(uv.y)) - (dfdx(offset) * dfdy(uv.y));
    float3 across = weft - (n * dot(n, weft));
    float3 _7663;
    if (_1088.pass >= 2)
    {
        _7663 = float3(0.514933288097381591796875, 0.617919921875, -0.59415376186370849609375);
    }
    else
    {
        _7663 = float3(_1088.sun);
    }
    float3 key = _7663;
    float3 h = fast::normalize(key + v);
    float slope = dot(h, across);
    float band = exp((((-34.0) * slope) * slope) / fast::max(dot(across, across), 1.0000000458137049657431332655433e-18));
    float specular = fast::max(dot(n, h), 0.0);
    float reflection = (0.23999999463558197021484375 * powr(specular, 19.0)) + ((0.2700000107288360595703125 * powr(specular, 6.0)) * band);
    float edge = 1.0 - fast::clamp(dot(n, v), 0.0, 1.0);
    return mix(cloth * 0.87000000476837158203125, float3(1.0, 0.980000019073486328125, 0.949999988079071044921875), float3(reflection + ((0.20999999344348907470703125 * edge) * edge)));
}

static inline __attribute__((always_inline))
float3 fabricDye(thread const int& id, thread const float3& dye, thread const float3& ink)
{
    bool pale = dot(dye, float3(0.2599999904632568359375, 0.62999999523162841796875, 0.10999999940395355224609375)) > 0.519999980926513671875;
    float3 thread0 = select(float3(0.97500002384185791015625, 0.9409999847412109375, 0.84700000286102294921875), float3(0.104999996721744537353515625, 0.17000000178813934326171875, 0.25499999523162841796875), bool3(pale));
    float3 accent = select(float3(0.980000019073486328125, 0.689999997615814208984375, 0.2899999916553497314453125), float3(0.829999983310699462890625, 0.36000001430511474609375, 0.14000000059604644775390625), bool3(pale));
    bool _7477 = (id == 10) || (id == 11);
    bool _7487;
    if (!_7477)
    {
        _7487 = (id >= 37) && (id <= 40);
    }
    else
    {
        _7487 = _7477;
    }
    bool _7498;
    if (!_7487)
    {
        _7498 = (id >= 97) && (id <= 104);
    }
    else
    {
        _7498 = _7487;
    }
    if (_7498)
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
    bool _7567 = (id == 12) || (id == 131);
    bool _7577;
    if (!_7567)
    {
        _7577 = (id >= 17) && (id <= 23);
    }
    else
    {
        _7577 = _7567;
    }
    bool _7588;
    if (!_7577)
    {
        _7588 = (id >= 93) && (id <= 96);
    }
    else
    {
        _7588 = _7577;
    }
    if (_7588)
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
float3 zoneCloth(thread const int& cloth, thread const float3& ground, thread const float2& at, thread const float2& du, thread const float2& dv, constant Frame& _1088, thread float3& offset, thread float2& uv, thread float3& rest, thread float3& normal, texture2d<float> texture0, sampler texture0Smplr, thread bool& gl_FrontFacing)
{
    if (cloth >= 18)
    {
        int param = cloth;
        float3 param_1 = ground;
        return zoneSolid(param, param_1, offset, rest, normal, gl_FrontFacing);
    }
    float3 n = fast::normalize(normal);
    float3 v = -fast::normalize(offset);
    if (!gl_FrontFacing)
    {
        n = -n;
    }
    if (cloth == 15)
    {
        float3 param_2 = ground;
        float3 param_3 = n;
        float3 param_4 = v;
        return satinFinish(param_2, param_3, param_4, _1088, offset, uv);
    }
    if (cloth == 16)
    {
        float3 param_5 = ground;
        float param_6 = fast::clamp(dot(n, v), 0.0, 1.0);
        return velvetFinish(param_5, param_6);
    }
    int id = _10226[cloth - 1];
    float4 tile = _10399[id - 1];
    float4 param_7 = tile;
    float2 param_8 = at * tile.w;
    float2 param_9 = du * tile.w;
    float2 param_10 = dv * tile.w;
    float3 ink = fabricMask(texture0, texture0Smplr, param_7, param_8, param_9, param_10);
    int param_11 = id;
    float3 param_12 = ground;
    float3 param_13 = ink;
    return fast::clamp(fabricDye(param_11, param_12, param_13), float3(0.0), float3(1.0));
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
float3 zoneTrim(thread const float4& zone, thread const int& role, thread const float3& relief, thread const float2& at, thread const float2& du, thread const float2& dv, constant Frame& _1088, thread float3& offset, thread float2& uv, thread float3& rest, thread float2& secondary, thread float3& normal, texture2d<float> texture0, sampler texture0Smplr, thread bool& gl_FrontFacing)
{
    if (zone.w > 1.0)
    {
        int param = int(zone.w);
        float3 param_1 = zone.xyz;
        float2 param_2 = at;
        float2 param_3 = du;
        float2 param_4 = dv;
        return zoneCloth(param, param_1, param_2, param_3, param_4, _1088, offset, uv, rest, normal, texture0, texture0Smplr, gl_FrontFacing);
    }
    if (role == 4)
    {
        float3 param_5 = zone.xyz * 0.920000016689300537109375;
        float3 param_6 = float3(1.0);
        float param_7 = 24.0;
        float param_8 = 0.2800000011920928955078125;
        return zoneShine(param_5, param_6, param_7, param_8, offset, normal, gl_FrontFacing);
    }
    if (role == 5)
    {
        float3 param_9 = zone.xyz;
        float2 param_10 = at;
        float param_11 = secondary.y;
        return sequins(param_9, param_10, param_11, offset, normal);
    }
    return fast::clamp(zone.xyz * ((0.7200000286102294921875 + (0.2800000011920928955078125 * relief.x)) + (0.36000001430511474609375 * relief.z)), float3(0.0), float3(1.0));
}

static inline __attribute__((always_inline))
float3 shiftPanel(thread const int& role, thread const float3& fabric, thread const float& along, constant Draw& _2672, thread float3& rest)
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
        float3 yarn = select(float3(0.839999973773956298828125, 0.100000001490116119384765625, 0.2700000107288360595703125), float3(0.100000001490116119384765625, 0.07999999821186065673828125, 0.14000000059604644775390625), bool3(_2672.colDiffuse.x > 0.4799999892711639404296875));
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
float3 knitSock(thread const int& style, thread float3& cloth, thread const bool& second, constant Draw& _2672, thread float2& uv, thread float3& rest)
{
    float2 radial = float2(abs(rest.x) - (second ? 0.18199999630451202392578125 : 0.203999996185302734375), (second ? 0.120999999344348907470703125 : 0.1369999945163726806640625) - uv.x);
    float u = precise::atan2(radial.x, radial.y) * 0.15915493667125701904296875;
    float h = uv.y;
    float cuff = smoothstep(-0.00200000009499490261077880859375, 0.001000000047497451305389404296875, h);
    float toe = 1.0 - smoothstep(-0.02099999971687793731689453125, -0.017999999225139617919921875, uv.x);
    float heel = smoothstep(0.115000002086162567138671875, 0.119999997317790985107421875, uv.x - (0.540000021457672119140625 * (h + 0.20000000298023223876953125)));
    float3 cream = float3(0.939999997615814208984375, 0.87999999523162841796875, 0.730000019073486328125);
    float3 ink = float3(0.0900000035762786865234375, 0.07999999821186065673828125, 0.14000000059604644775390625);
    float3 yarn = select(cream, ink, bool3(dot(_2672.colDiffuse.xyz, float3(0.2599999904632568359375, 0.62999999523162841796875, 0.10999999940395355224609375)) > 0.519999980926513671875));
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
float3 headline(thread const float3& fabric, thread const bool& second, constant Draw& _2672, thread float3& rest, texture2d<float> fabricSheet, sampler fabricSheetSmplr)
{
    float width = second ? 0.2109999954700469970703125 : 0.22599999606609344482421875;
    float2 p = float2((-rest.x) / width, ((second ? 1.22800004482269287109375 : 1.32799994945526123046875) - rest.y) / 0.20999999344348907470703125);
    float2 st = p + float2(0.5, 0.0);
    float ink = fabricSheet.sample(fabricSheetSmplr, st).x;
    bool _9144 = rest.z > (-0.05099999904632568359375);
    bool _9154;
    if (!_9144)
    {
        _9154 = fast::min(st.x, st.y) < 0.0;
    }
    else
    {
        _9154 = _9144;
    }
    bool _9164;
    if (!_9154)
    {
        _9164 = fast::max(st.x, st.y) > 1.0;
    }
    else
    {
        _9164 = _9154;
    }
    if (_9164)
    {
        return fabric;
    }
    float3 printDye = select(float3(0.939999997615814208984375), float3(0.054999999701976776123046875, 0.0460000000894069671630859375, 0.046999998390674591064453125), bool3(dot(_2672.colDiffuse.xyz, float3(0.319999992847442626953125, 0.579999983310699462890625, 0.100000001490116119384765625)) > 0.4199999868869781494140625));
    return mix(fabric, printDye, float3(ink));
}

static inline __attribute__((always_inline))
float3 polishedHide(thread const float3& dye, thread float3& offset, thread float3& normal)
{
    float3 n = fast::normalize(normal);
    float3 v = -fast::normalize(offset);
    float3 spec = reflect(-v, n);
    float band = dot(spec, float3(0.819999992847442626953125, 0.180000007152557373046875, 0.540000021457672119140625));
    float edge = 1.0 - fast::clamp(abs(dot(n, v)), 0.0, 1.0);
    float light = (0.10999999940395355224609375 / (1.0 + ((26.0 * band) * band))) + (0.1599999964237213134765625 / (1.0 + ((230.0 * band) * band)));
    return mix(dye * 0.790000021457672119140625, float3(0.86000001430511474609375, 0.910000026226043701171875, 1.0), float3(light + ((0.2199999988079071044921875 * edge) * edge)));
}

static inline __attribute__((always_inline))
float3 checkKnit(thread const float3& base, thread const float2& st, thread const bool& vest)
{
    float2 p = st * (vest ? 34.0 : 25.0);
    float2 line = abs(fract(p + float2(0.5)) - float2(0.5));
    float2 pixel = (fwidth(p) * 0.5) + float2(9.9999997473787516355514526367188e-05);
    float2 fine = float2(1.0) - smoothstep(float2(0.02700000070035457611083984375) - pixel, float2(0.02700000070035457611083984375) + pixel, line);
    float2 bar = float2(1.0) - smoothstep(float2(0.180000007152557373046875) - pixel, float2(0.180000007152557373046875) + pixel, line);
    float fade = 1.0 - smoothstep(0.119999997317790985107421875, 0.519999980926513671875, fast::max(pixel.x, pixel.y));
    if (!vest)
    {
        return base * (0.89999997615814208984375 + (((0.100000001490116119384765625 - (0.12999999523162841796875 * (fine.x + fine.y))) - (0.082999996840953826904296875 * (bar.x + bar.y))) * fade));
    }
    float2 cell = fract(p);
    float twill = step(0.5, fract((p.x + p.y) * 2.0));
    float ink = float(((step(0.5, cell.x) + step(0.5, cell.y)) + twill) >= 2.0);
    return mix(base, float3(0.959999978542327880859375, 0.910000026226043701171875, 0.819999992847442626953125), float3(mix(0.5, ink, fade)));
}

static inline __attribute__((always_inline))
float knitCourse(thread const bool& second, thread float3& rest)
{
    float shoulder = second ? 1.35399997234344482421875 : 1.453999996185302734375;
    float width = second ? 0.16300000250339508056640625 : 0.1920000016689300537109375;
    float x = abs(rest.x);
    float drop = shoulder - rest.y;
    if (x < ((width + 0.008000000379979610443115234375) + (0.4199999868869781494140625 * fast::max(0.0, drop))))
    {
        return 0.16500000655651092529296875 * precise::atan2(rest.x, (-0.0199999995529651641845703125) - rest.z);
    }
    float across = (0.7400000095367431640625 * (x - width)) - (0.670000016689300537109375 * drop);
    float bend = fast::max(0.0, ((0.670000016689300537109375 * (x - width)) + (0.7400000095367431640625 * drop)) - 0.23000000417232513427734375);
    return 0.054999999701976776123046875 * precise::atan2(across, ((-0.02199999988079071044921875) - (0.7799999713897705078125 * bend)) - rest.z);
}

static inline __attribute__((always_inline))
float3 slouchKnit(thread const int& role, thread const float3& fabric, thread const bool& second, constant Draw& _2672, thread float3& rest)
{
    if ((role == 2) || (role == 3))
    {
        return float3(0.9900000095367431640625, 0.980000019073486328125, 0.949999988079071044921875);
    }
    bool param = second;
    float course = knitCourse(param, rest);
    if (role == 1)
    {
        float param_1 = course;
        float param_2 = 0.007199999876320362091064453125;
        return _2672.colDiffuse.xyz * (0.89999997615814208984375 + (0.20000000298023223876953125 * layerRib(param_1, param_2)));
    }
    float2 loop = float2(course, rest.y) / float2(0.0041999998502433300018310546875);
    float2 cell = floor(loop);
    float2 part = fract(loop);
    part *= (part * (float2(3.0) - (part * 2.0)));
    float4 tuft = fract(sin((float4(cell.x, cell.x + 1.0, cell.x, cell.x + 1.0) * 12.9899997711181640625) + (float4(cell.y, cell.y, cell.y + 1.0, cell.y + 1.0) * 78.23000335693359375)) * 437.584991455078125);
    float nap = mix(mix(tuft.x, tuft.y, part.x), mix(tuft.z, tuft.w, part.x), part.y) - 0.5;
    nap *= (1.0 - smoothstep(0.3499999940395355224609375, 1.0, fast::max(fwidth(loop.x), fwidth(loop.y))));
    float param_3 = course + (0.001599999959580600261688232421875 * sin(rest.y * 390.0));
    float param_4 = 0.039999999105930328369140625;
    float cable = powr(abs(layerRib(param_3, param_4)), 12.0);
    float param_5 = course;
    float param_6 = 0.008000000379979610443115234375;
    return fabric * (((1.019999980926513671875 + (0.1500000059604644775390625 * nap)) + (0.0350000001490116119384765625 * layerRib(param_5, param_6))) - (0.10999999940395355224609375 * cable));
}

static inline __attribute__((always_inline))
float3 denimWash(thread const float3& dye, thread const int& role, thread const float& along, constant Draw& _2672, thread float3& rest)
{
    if (role == 4)
    {
        return float3(0.829999983310699462890625, 0.60000002384185791015625, 0.36000001430511474609375);
    }
    if (role == 2)
    {
        float param = along;
        float param_1 = 0.008000000379979610443115234375;
        float dash = smoothstep(-0.300000011920928955078125, 0.100000001490116119384765625, layerRib(param, param_1));
        return mix(dye, float3(0.939999997615814208984375, 0.87000000476837158203125, 0.730000019073486328125), float3(0.23999999463558197021484375 + (0.5299999713897705078125 * dash)));
    }
    float param_2 = rest.y + (0.017999999225139617919921875 * sin(21.0 * along));
    float param_3 = 0.0430000014603137969970703125;
    float fade = layerRib(param_2, param_3);
    float param_4 = (along * 0.769999980926513671875) + rest.y;
    float param_5 = 0.0024999999441206455230712890625;
    float slub = layerRib(param_4, param_5);
    float ankle = 1.0 - smoothstep(0.10999999940395355224609375, 0.189999997615814208984375, abs(rest.y - 0.4799999892711639404296875));
    if (role == 1)
    {
        return _2672.colDiffuse.xyz * 0.829999983310699462890625;
    }
    return dye * ((1.019999980926513671875 + (0.119999997317790985107421875 * slub)) + ((0.0439999997615814208984375 * ankle) * fade));
}

static inline __attribute__((always_inline))
float3 boxerPrint(thread const int& choice, thread const int& role, thread const float3& fabric, thread const float& along, thread float3& rest, texture2d<float> fabricSheet, sampler fabricSheetSmplr)
{
    if ((role == 1) || (choice == 1))
    {
        return fabric;
    }
    float2 st = float2(along, -rest.y) * float2(11.0, 11.5);
    float4 ink = fabricSheet.sample(fabricSheetSmplr, st);
    if (choice == 2)
    {
        return mix(fabric, float3(0.86000001430511474609375, 0.0350000001490116119384765625, 0.12999999523162841796875), float3(ink.z));
    }
    if (choice == 3)
    {
        return mix(fabric, float3(0.959999978542327880859375, 0.7400000095367431640625, 0.039999999105930328369140625), float3(ink.w));
    }
    float3 param = fabric;
    float2 param_1 = st * 0.070000000298023223876953125;
    bool param_2 = false;
    return checkKnit(param, param_1, param_2);
}

static inline __attribute__((always_inline))
float3 suitTrim(thread const int& role, thread const float3& trim, constant Draw& _2672)
{
    float3 dye = _2672.colDiffuse.xyz;
    bool pale = dot(dye, float3(0.2599999904632568359375, 0.62999999523162841796875, 0.10999999940395355224609375)) > 0.519999980926513671875;
    if ((role == 0) || pale)
    {
        return trim;
    }
    return mix(dye * 0.86000001430511474609375, trim, float3((role == 1) ? 0.0900000035762786865234375 : 0.2700000107288360595703125));
}

static inline __attribute__((always_inline))
float3 blackFacing(thread const int& role, thread const float3& fabric, thread const float& along, constant Draw& _2672, thread float3& rest)
{
    if (role == 0)
    {
        return fabric;
    }
    if (role == 1)
    {
        return mix(_2672.colDiffuse.xyz, fabric, float3(0.0900000035762786865234375));
    }
    float param = along + rest.y;
    float param_1 = 0.0035999999381601810455322265625;
    float twill = layerRib(param, param_1);
    float3 cloth = float3(0.046999998390674591064453125, 0.0430000014603137969970703125, 0.048000000417232513427734375) * (1.0 + (0.23999999463558197021484375 * twill));
    if (role == 5)
    {
        return cloth;
    }
    float3 _9463;
    if (role == 2)
    {
        _9463 = float3(0.085000000894069671630859375, 0.078000001609325408935546875, 0.08200000226497650146484375);
    }
    else
    {
        _9463 = cloth * 1.7000000476837158203125;
    }
    return _9463;
}

static inline __attribute__((always_inline))
float3 mattHide(thread const int& role, thread const float3& dye, thread float3& offset, thread float3& rest, thread float3& normal)
{
    float3 n = fast::normalize(normal);
    float3 v = -fast::normalize(offset);
    float band = dot(reflect(-v, n), float3(0.819999992847442626953125, 0.180000007152557373046875, 0.540000021457672119140625));
    float edge = 1.0 - fast::clamp(abs(dot(n, v)), 0.0, 1.0);
    if (role == 4)
    {
        return float3(0.36000001430511474609375, 0.37000000476837158203125, 0.38999998569488525390625) + float3(0.3400000035762786865234375 / (1.0 + ((9.0 * band) * band)));
    }
    float close = 1.0 - smoothstep(0.00069999997504055500030517578125, 0.0024000001139938831329345703125, length(fwidth(rest)));
    float _8826;
    if (close > 0.0)
    {
        float3 param = rest * 640.0;
        _8826 = close * tissue(param);
    }
    else
    {
        _8826 = 0.0;
    }
    float grain_1 = _8826;
    float sheen = ((0.054999999701976776123046875 + (0.0500000007450580596923828125 * grain_1)) / (1.0 + ((7.0 * band) * band))) + ((0.070000000298023223876953125 * edge) * edge);
    float3 hide_1 = dye * (0.959999978542327880859375 + (0.2199999988079071044921875 * grain_1));
    float3 _8861;
    if (role == 2)
    {
        _8861 = mix(hide_1, float3(0.62000000476837158203125, 0.61000001430511474609375, 0.60000002384185791015625), float3(0.17000000178813934326171875));
    }
    else
    {
        _8861 = hide_1;
    }
    return mix(_8861, float3(0.800000011920928955078125, 0.819999992847442626953125, 0.86000001430511474609375), float3(sheen));
}

static inline __attribute__((always_inline))
float3 streetFabric(thread const int& style, thread const int& role, thread const int& variant, thread const float3& fabric, thread const float& along, thread float3& offset, constant Draw& _2672, thread float2& uv, thread float3& rest, thread float3& normal, texture2d<float> fabricSheet, sampler fabricSheetSmplr)
{
    if (style == 33)
    {
        float3 param = fabric * ((role == 2) ? 0.64999997615814208984375 : 1.0);
        return polishedHide(param, offset, normal);
    }
    if (style == 34)
    {
        float3 _9494;
        if (role == 0)
        {
            _9494 = fabric;
        }
        else
        {
            _9494 = _2672.colDiffuse.xyz * 0.920000016689300537109375;
        }
        float3 knit = _9494;
        float param_1 = uv.x;
        float param_2 = 0.009200000204145908355712890625;
        return knit * (0.980000019073486328125 + (0.1599999964237213134765625 * layerRib(param_1, param_2)));
    }
    if ((style == 35) && (role == 1))
    {
        return mix(_2672.colDiffuse.xyz, float3(1.0, 0.920000016689300537109375, 0.189999997615814208984375), float3(0.519999980926513671875));
    }
    if (style == 36)
    {
        if (role == 1)
        {
            float param_3 = uv.x;
            float param_4 = 0.004800000227987766265869140625;
            return _2672.colDiffuse.xyz * (0.589999973773956298828125 + (0.12999999523162841796875 * layerRib(param_3, param_4)));
        }
        if (role == 2)
        {
            return float3(0.0570000000298023223876953125, 0.046999998390674591064453125, 0.056000001728534698486328125);
        }
        if (role == 4)
        {
            float param_5 = rest.y;
            float param_6 = 0.006000000052154064178466796875;
            return float3(0.839999973773956298828125, 0.660000026226043701171875, 0.37999999523162841796875) * (0.87999999523162841796875 + (0.189999997615814208984375 * layerRib(param_5, param_6)));
        }
        if (role == 5)
        {
            return float3(0.910000026226043701171875, 0.85000002384185791015625, 0.7599999904632568359375);
        }
        float2 st = float2(along + (0.449999988079071044921875 * rest.z), (-rest.y) + (0.2899999916553497314453125 * rest.z)) * 3.7000000476837158203125;
        float shade = fabricSheet.sample(fabricSheetSmplr, st).y;
        return mix(float3(0.119999997317790985107421875, 0.0240000002086162567138671875, 0.0390000008046627044677734375), fabric, float3(0.070000000298023223876953125 + (0.949999988079071044921875 * shade)));
    }
    if (style == 37)
    {
        float3 param_7 = fabric;
        float2 param_8 = uv;
        bool param_9 = false;
        return checkKnit(param_7, param_8, param_9);
    }
    if (style == 38)
    {
        if (role == 1)
        {
            float param_10 = uv.x;
            float param_11 = 0.004999999888241291046142578125;
            return _2672.colDiffuse.xyz * (1.10000002384185791015625 + (0.1599999964237213134765625 * layerRib(param_10, param_11)));
        }
        if (role >= 2)
        {
            return select(float3(0.9900000095367431640625, 0.980000019073486328125, 0.959999978542327880859375), float3(0.75, 0.689999997615814208984375, 0.61000001430511474609375), bool3(role == 4));
        }
        float3 param_12 = fabric;
        float2 param_13 = uv;
        bool param_14 = true;
        return checkKnit(param_12, param_13, param_14);
    }
    if (style == 39)
    {
        float3 _9663;
        if (role == 1)
        {
            _9663 = _2672.colDiffuse.xyz;
        }
        else
        {
            _9663 = fabric;
        }
        float3 param_15 = _9663;
        return polishedHide(param_15, offset, normal);
    }
    if (style == 40)
    {
        if (role == 4)
        {
            return float3(0.939999997615814208984375, 0.7200000286102294921875, 0.37000000476837158203125);
        }
        if (role == 2)
        {
            return float3(0.0599999986588954925537109375, 0.04500000178813934326171875, 0.0500000007450580596923828125);
        }
        if (role == 1)
        {
            float3 param_16 = _2672.colDiffuse.xyz * 0.87999999523162841796875;
            return polishedHide(param_16, offset, normal);
        }
    }
    if (style == 41)
    {
        int param_17 = role;
        float3 param_18 = fabric;
        bool param_19 = (variant & 32768) != 0;
        return slouchKnit(param_17, param_18, param_19, _2672, rest);
    }
    if ((style == 42) && (role == 0))
    {
        float3 param_20 = fabric;
        bool param_21 = (variant & 32768) != 0;
        return headline(param_20, param_21, _2672, rest, fabricSheet, fabricSheetSmplr);
    }
    if (style == 43)
    {
        float3 param_22 = fabric;
        int param_23 = role;
        float param_24 = along;
        return denimWash(param_22, param_23, param_24, _2672, rest);
    }
    if (style == 44)
    {
        float3 _9751;
        if (role == 4)
        {
            _9751 = float3(0.86000001430511474609375, 0.86000001430511474609375, 0.839999973773956298828125);
        }
        else
        {
            float3 param_25 = fabric;
            _9751 = polishedHide(param_25, offset, normal);
        }
        return _9751;
    }
    if (style == 45)
    {
        int param_26 = 1 + (variant & 127);
        int param_27 = role;
        float3 param_28 = _2672.colDiffuse.xyz;
        float param_29 = along;
        return boxerPrint(param_26, param_27, param_28, param_29, rest, fabricSheet, fabricSheetSmplr);
    }
    if (style == 46)
    {
        bool param_30 = (variant & 32768) != 0;
        float course = knitCourse(param_30, rest);
        float param_31 = course;
        float param_32 = (role == 0) ? 0.0057999999262392520904541015625 : 0.0040000001899898052215576171875;
        float rib = layerRib(param_31, param_32);
        float3 _9802;
        if (role == 0)
        {
            _9802 = fabric;
        }
        else
        {
            _9802 = _2672.colDiffuse.xyz;
        }
        float3 yarn = _9802;
        return yarn * (0.9700000286102294921875 + (0.14000000059604644775390625 * rib));
    }
    if (style == 47)
    {
        int param_33 = role;
        float3 param_34 = fabric;
        return suitTrim(param_33, param_34, _2672);
    }
    if (style == 48)
    {
        int param_35 = role;
        float3 param_36 = fabric;
        float param_37 = along;
        return blackFacing(param_35, param_36, param_37, _2672, rest);
    }
    if (style == 49)
    {
        float3 _9848;
        if (role == 0)
        {
            _9848 = fabric;
        }
        else
        {
            _9848 = _2672.colDiffuse.xyz;
        }
        int param_38 = role;
        float3 param_39 = _9848;
        return mattHide(param_38, param_39, offset, rest, normal);
    }
    return fabric;
}

static inline __attribute__((always_inline))
float3 shirtPrint(thread const float3& fabric, thread const int& index, thread const bool& second, thread const bool& crop, constant Draw& _2672, thread float3& rest, texture2d<float> texture0, sampler texture0Smplr)
{
    float _8099;
    if (crop)
    {
        _8099 = second ? 1.21800005435943603515625 : 1.31700003147125244140625;
    }
    else
    {
        _8099 = second ? 1.17200005054473876953125 : 1.269999980926513671875;
    }
    float middle = _8099;
    float _8114;
    if (crop)
    {
        _8114 = 0.12600000202655792236328125;
    }
    else
    {
        _8114 = second ? 0.21400000154972076416015625 : 0.236000001430511474609375;
    }
    float width = _8114;
    float2 p = float2(-rest.x, middle - rest.y) / float2(width);
    float2 du = dfdx(p);
    float2 dv = dfdy(p);
    bool _8144 = rest.z >= (-0.0199999995529651641845703125);
    bool _8156;
    if (!_8144)
    {
        _8156 = fast::max(abs(p.x), abs(p.y)) > 0.5;
    }
    else
    {
        _8156 = _8144;
    }
    if (_8156)
    {
        return fabric;
    }
    float2 center = (float2(float(spvSMod(index, 8)), float((index / 8) + 5)) * 256.0) + float2(128.0);
    float2 coord = (center + (p * 192.0)) / float2(2048.0, 4096.0);
    float2 span = float2(0.09375, 0.046875);
    float3 ink = texture0.sample(texture0Smplr, coord, gradient2d(span * du, span * dv)).xyz;
    float fade = 1.0 - smoothstep(0.100000001490116119384765625, 0.23999999463558197021484375, fast::max(length(du), length(dv)));
    bool pale = dot(_2672.colDiffuse.xyz, float3(0.2599999904632568359375, 0.62999999523162841796875, 0.10999999940395355224609375)) > 0.519999980926513671875;
    float3 paper = select(float3(0.97500002384185791015625, 0.9409999847412109375, 0.84700000286102294921875), float3(0.104999996721744537353515625, 0.17000000178813934326171875, 0.25499999523162841796875), bool3(pale));
    float3 gold = select(float3(0.980000019073486328125, 0.689999997615814208984375, 0.2899999916553497314453125), float3(0.829999983310699462890625, 0.36000001430511474609375, 0.14000000059604644775390625), bool3(pale));
    float3 edge = select(float3(0.078000001609325408935546875, 0.12899999320507049560546875, 0.21199999749660491943359375), float3(0.412000000476837158203125, 0.72500002384185791015625, 0.717999994754791259765625), bool3(pale));
    float cover = dot(ink, float3(1.0));
    float3 paint = ((paper * ink.x) + (gold * ink.y)) + (edge * ink.z);
    return (fabric * (1.0 - (fast::min(cover, 1.0) * fade))) + (paint * (fade / fast::max(1.0, cover)));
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
    bool _7834 = stitch < 0.14000000059604644775390625;
    bool _7844;
    if (_7834)
    {
        _7844 = fast::min(thread0.x, thread0.y) > threshold;
    }
    else
    {
        _7844 = _7834;
    }
    if (_7844)
    {
        discard_fragment();
    }
    float3 yarn = mix(cloth, float3(1.0, 0.9700000286102294921875, 0.910000026226043701171875), float3(0.119999997317790985107421875));
    float relief = (0.800000011920928955078125 + (0.2599999904632568359375 * smoothstep(0.039999999105930328369140625, 0.4600000083446502685546875, stitch))) + (0.2199999988079071044921875 * (rose.z - 0.5));
    return mix(cloth * 0.730000019073486328125, yarn * relief, float3(smoothstep(0.014999999664723873138427734375, 0.2199999988079071044921875, stitch)));
}

static inline __attribute__((always_inline))
float3 fabricFinish(thread const int& finish, thread const int& role, thread const int& id, thread float3& cloth, constant Frame& _1088, thread float3& offset, constant Draw& _2672, thread float2& uv, thread float3& normal, texture2d<float> texture0, sampler texture0Smplr, thread bool& gl_FrontFacing)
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
        return mix(_2672.colDiffuse.xyz * 0.819999992847442626953125, cloth, float3(0.2199999988079071044921875));
    }
    if (id == 1)
    {
        cloth = mix(_2672.colDiffuse.xyz, cloth, float3(0.36000001430511474609375));
    }
    if (finish == 1)
    {
        float3 param = cloth;
        float3 param_1 = n;
        float3 param_2 = v;
        return satinFinish(param, param_1, param_2, _1088, offset, uv);
    }
    if (finish == 2)
    {
        float3 param_3 = cloth;
        float3 _7968 = floralLace(param_3, uv, texture0, texture0Smplr);
        return _7968;
    }
    float3 param_4 = cloth;
    float param_5 = facing;
    return velvetFinish(param_4, param_5);
}

static inline __attribute__((always_inline))
float3 fabricColor(constant Frame& _1088, thread float3& offset, constant Draw& _2672, thread float2& uv, thread float3& rest, thread float2& secondary, thread float4& tint, thread float3& normal, texture2d<float> texture0, sampler texture0Smplr, thread bool& gl_FrontFacing, texture2d<float> fabricSheet, sampler fabricSheetSmplr)
{
    if (_1088.pass == 1)
    {
        return float3(1.0);
    }
    int variant = max(0, (int(_2672.detail.w) - 1));
    int panel = (variant >> 13) & 3;
    int _10519;
    if (panel != 0)
    {
        _10519 = 0;
    }
    else
    {
        _10519 = int(round(secondary.x));
    }
    int role = _10519;
    bool _10530 = !gl_FrontFacing;
    bool _10554;
    if (_10530)
    {
        bool _10535 = uv.x < (-0.75);
        bool _10553;
        if (!_10535)
        {
            bool _10540 = role <= 2;
            bool _10546;
            if (_10540)
            {
                _10546 = tint.y > 0.0;
            }
            else
            {
                _10546 = _10540;
            }
            bool _10552;
            if (_10546)
            {
                _10552 = tint.y < 1.0;
            }
            else
            {
                _10552 = _10546;
            }
            _10553 = _10552;
        }
        else
        {
            _10553 = _10535;
        }
        _10554 = _10553;
    }
    else
    {
        _10554 = _10530;
    }
    bool reverse = _10554;
    bool _10566;
    if (!reverse)
    {
        bool _10560 = role == 6;
        bool _10565;
        if (_10560)
        {
            _10565 = !hide(_2672, secondary);
        }
        else
        {
            _10565 = _10560;
        }
        _10566 = _10565;
    }
    else
    {
        _10566 = reverse;
    }
    bool _10578;
    if (!_10566)
    {
        bool _10571 = role == 7;
        bool _10577;
        if (_10571)
        {
            _10577 = uv.x < (-0.75);
        }
        else
        {
            _10577 = _10571;
        }
        _10578 = _10577;
    }
    else
    {
        _10578 = _10566;
    }
    if (_10578)
    {
        return _2672.colDiffuse.xyz * 0.439999997615814208984375;
    }
    bool _10586 = hide(_2672, secondary);
    bool _10603;
    if (_10586)
    {
        bool _10590 = role != 0;
        bool _10602;
        if (!_10590)
        {
            bool _10595 = material(_2672) == 0;
            bool _10601;
            if (_10595)
            {
                _10601 = (variant & 127) == 0;
            }
            else
            {
                _10601 = _10595;
            }
            _10602 = _10601;
        }
        else
        {
            _10602 = _10590;
        }
        _10603 = _10602;
    }
    else
    {
        _10603 = _10586;
    }
    if (_10603)
    {
        int param = role;
        float3 param_1 = _2672.colDiffuse.xyz;
        return leatherColor(param, param_1, rest);
    }
    int _10620;
    if ((role >= 1) && (role <= 4))
    {
        _10620 = 128 + role;
    }
    else
    {
        _10620 = 1 + (variant & 127);
    }
    int id = _10620;
    float4 tile = _10399[id - 1];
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
    bool _10712 = role == 3;
    bool _10719;
    if (_10712)
    {
        _10719 = dot(across, across) > 0.0;
    }
    else
    {
        _10719 = _10712;
    }
    if (_10719)
    {
        at.y = 0.9900000095367431640625 - (0.980000019073486328125 * secondary.y);
        du.y = (-0.980000019073486328125) * across.x;
        dv.y = (-0.980000019073486328125) * across.y;
    }
    float4 param_2 = tile;
    float2 param_3 = at;
    float2 param_4 = du;
    float2 param_5 = dv;
    float3 relief = fabricMask(texture0, texture0Smplr, param_2, param_3, param_4, param_5);
    int param_6 = role;
    float4 zone = _2672.zones[zoneOf(param_6)];
    bool _10754 = zone.w > 0.0;
    bool _10761;
    if (_10754)
    {
        int param_7 = role;
        _10761 = zoneOf(param_7) != 0;
    }
    else
    {
        _10761 = _10754;
    }
    if (_10761)
    {
        float4 param_8 = zone;
        int param_9 = role;
        float3 param_10 = relief;
        float2 param_11 = at / float2(tile.w);
        float2 param_12 = du / float2(tile.w);
        float2 param_13 = dv / float2(tile.w);
        return zoneTrim(param_8, param_9, param_10, param_11, param_12, param_13, _1088, offset, uv, rest, secondary, normal, texture0, texture0Smplr, gl_FrontFacing);
    }
    int param_14 = id;
    float3 param_15 = _2672.colDiffuse.xyz;
    float3 param_16 = relief;
    float3 fabric = fast::clamp(fabricDye(param_14, param_15, param_16), float3(0.0), float3(1.0));
    if ((role >= 9) && (role <= 13))
    {
        int param_17 = role;
        float3 param_18 = fabric;
        float param_19 = along;
        return shiftPanel(param_17, param_18, param_19, _2672, rest);
    }
    int sock = (variant >> 17) & 7;
    if ((panel == 1) && (sock != 0))
    {
        int param_20 = sock;
        float3 param_21 = fabric;
        bool param_22 = (variant & 32768) != 0;
        float3 _10837 = knitSock(param_20, param_21, param_22, _2672, uv, rest);
        return _10837;
    }
    int decal = (variant >> 7) & 63;
    if (zone.w > 1.0)
    {
        int param_23 = int(zone.w);
        float3 param_24 = fabric;
        float2 param_25 = at / float2(tile.w);
        float2 param_26 = du / float2(tile.w);
        float2 param_27 = dv / float2(tile.w);
        fabric = zoneCloth(param_23, param_24, param_25, param_26, param_27, _1088, offset, uv, rest, normal, texture0, texture0Smplr, gl_FrontFacing);
        if ((decal == 0) || (decal > 32))
        {
            return fabric;
        }
    }
    bool _10884 = material(_2672) > 0;
    bool _10892;
    if (_10884)
    {
        _10892 = (role == 0) || (role == 8);
    }
    else
    {
        _10892 = _10884;
    }
    bool _10900;
    if (_10892)
    {
        _10900 = (decal == 0) || (decal > 32);
    }
    else
    {
        _10900 = _10892;
    }
    if (_10900)
    {
        float3 _10905;
        if (decal == 42)
        {
            float3 param_28 = fabric;
            bool param_29 = (variant & 32768) != 0;
            _10905 = headline(param_28, param_29, _2672, rest, fabricSheet, fabricSheetSmplr);
        }
        else
        {
            _10905 = fabric;
        }
        return _10905;
    }
    if (decal > 32)
    {
        int param_30 = decal;
        int param_31 = role;
        int param_32 = variant;
        float3 param_33 = fabric;
        float param_34 = along;
        return streetFabric(param_30, param_31, param_32, param_33, param_34, offset, _2672, uv, rest, normal, fabricSheet, fabricSheetSmplr);
    }
    if (((role == 0) && (decal > 0)) && (decal <= 32))
    {
        float3 param_35 = fabric;
        int param_36 = decal - 1;
        bool param_37 = (variant & 32768) != 0;
        bool param_38 = (variant & 65536) != 0;
        return shirtPrint(param_35, param_36, param_37, param_38, _2672, rest, texture0, texture0Smplr);
    }
    if (panel == 2)
    {
        float param_39 = along;
        float param_40 = 0.0040000001899898052215576171875;
        fabric *= (1.0 + (0.12999999523162841796875 * layerRib(param_39, param_40)));
    }
    if (panel == 3)
    {
        float param_41 = along;
        float param_42 = 0.0057999999262392520904541015625;
        float ribs = layerRib(param_41, param_42);
        float param_43 = along;
        float param_44 = 0.011599999852478504180908203125;
        float trough = layerRib(param_43, param_44);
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
        float3 param_45 = fabric;
        float2 param_46 = float2(along, -rest.y);
        float param_47 = secondary.y;
        return sequins(param_45, param_46, param_47, offset, normal);
    }
    int finish = (variant >> 20) & 7;
    if (finish >= 4)
    {
        float3 _11090;
        if (hide(_2672, secondary))
        {
            int param_48 = role;
            float3 param_49 = fabric;
            _11090 = leatherColor(param_48, param_49, rest);
        }
        else
        {
            _11090 = fabric;
        }
        return _11090;
    }
    if (finish != 0)
    {
        int param_50 = finish;
        int param_51 = role;
        int param_52 = id;
        float3 param_53 = fabric;
        float3 _11114 = fabricFinish(param_50, param_51, param_52, param_53, _1088, offset, _2672, uv, normal, texture0, texture0Smplr, gl_FrontFacing);
        return _11114;
    }
    return fabric;
}

static inline __attribute__((always_inline))
float2 leopardSpots(thread float3& p)
{
    p += ((sin(p.yzx * 2.2999999523162841796875) * 0.17000000178813934326171875) + (sin(p.zxy * 7.099999904632568359375) * 0.0599999986588954925537109375));
    float3 base = floor(p - float3(0.5));
    float nearest = 1.0;
    for (int i = 0; i < 8; i++)
    {
        float3 cell = base + float3(float(i & 1), float((i >> 1) & 1), float(i >> 2));
        float4 id = fract(sin(float4(dot(cell, float3(12.9899997711181640625, 78.23000335693359375, 37.720001220703125)), dot(cell, float3(39.34999847412109375, 11.14000034332275390625, 83.160003662109375)), dot(cell, float3(73.160003662109375, 52.240001678466796875, 9.1499996185302734375)), dot(cell, float3(26.6499996185302734375, 61.70999908447265625, 45.43000030517578125)))) * 437.584991455078125);
        float3 from = ((p - cell) - float3(0.5)) - ((id.xyz - float3(0.5)) * 0.439999997615814208984375);
        float along = dot(from, fast::normalize((id.zxy - float3(0.5)) + float3(0.0, 0.00999999977648258209228515625, 0.0)));
        nearest = fast::min(nearest, (sqrt(fast::max(dot(from, from) - ((0.550000011920928955078125 * along) * along), 0.0)) - 0.310000002384185791015625) - (0.1599999964237213134765625 * id.w));
    }
    float soft = fast::clamp(0.699999988079071044921875 * fwidth(nearest), 0.0199999995529651641845703125, 0.4000000059604644775390625);
    return float2(1.0) - smoothstep(float2(-soft, 0.0), float2(soft, 0.4199999868869781494140625), float2(nearest));
}

static inline __attribute__((always_inline))
float3 shoeColor(constant Frame& _1088, constant Draw& _2672, thread float2& uv, thread float3& rest, thread float2& secondary, texture2d<float> texture0, sampler texture0Smplr)
{
    if (_1088.pass == 1)
    {
        return float3(1.0);
    }
    int role = int(round(secondary.x));
    float3 dye = _2672.colDiffuse.xyz;
    float3 accent = _2672.detail.xyz;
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
    if ((int(_2672.detail.w) & 1023) == 257)
    {
        int pattern = int(_2672.detail.w) >> 10;
        bool _11363 = role == 1;
        bool _11369;
        if (_11363)
        {
            _11369 = (pattern & 1) != 0;
        }
        else
        {
            _11369 = _11363;
        }
        if (_11369)
        {
            float4 param_4 = float4(1408.0, 3456.0, 256.0, 3.0);
            float2 param_5 = weave * 1.39999997615814208984375;
            float2 param_6 = dx * 1.39999997615814208984375;
            float2 param_7 = dy * 1.39999997615814208984375;
            float3 ink = fabricMask(texture0, texture0Smplr, param_4, param_5, param_6, param_7);
            return mix(accent, float3(1.0, 0.939999997615814208984375, 0.790000021457672119140625), float3(smoothstep(0.12999999523162841796875, 0.7200000286102294921875, ink.x + ink.y)));
        }
        bool _11396 = role == 0;
        bool _11402;
        if (_11396)
        {
            _11402 = (pattern & 2) != 0;
        }
        else
        {
            _11402 = _11396;
        }
        if (_11402)
        {
            float field = uv.y + (0.0030000000260770320892333984375 * sin((42.0 * uv.x) + (0.25 * sin(75.0 * uv.y))));
            float param_8 = field;
            float param_9 = 0.004999999888241291046142578125;
            float param_10 = field;
            float param_11 = 0.0130000002682209014892578125;
            return dye * ((1.0 + (0.10999999940395355224609375 * layerRib(param_8, param_9))) + (0.070000000298023223876953125 * layerRib(param_10, param_11)));
        }
    }
    if ((int(_2672.detail.w) == 258) && (role < 2))
    {
        float3 param_12 = rest * 56.0;
        float2 _11451 = leopardSpots(param_12);
        float2 spots = _11451;
        float3 pelt = mix(dye, accent, float3(0.300000011920928955078125 + (0.449999988079071044921875 * spots.y))) * (0.939999997615814208984375 + (0.550000011920928955078125 * grain_1));
        return mix(pelt, float3(0.061999998986721038818359375, 0.0390000008046627044677734375, 0.02999999932944774627685546875), float3(spots.x));
    }
    float cut = _2672.detail.w;
    bool _11480 = (cut <= 6.0) || (cut == 26.0);
    bool _11491;
    if (!_11480)
    {
        _11491 = (cut >= 98.0) && (cut <= 115.0);
    }
    else
    {
        _11491 = _11480;
    }
    bool _11502;
    if (!_11491)
    {
        _11502 = (cut >= 175.0) && (cut <= 179.0);
    }
    else
    {
        _11502 = _11491;
    }
    bool canvas = ((_11502 || (cut == 186.0)) || (cut == 187.0)) || (cut == 192.0);
    float _11520;
    if (canvas || (cut == 304.0))
    {
        _11520 = 1.14999997615814208984375;
    }
    else
    {
        _11520 = ((cut == 302.0) || (cut == 303.0)) ? 0.0 : 0.4199999868869781494140625;
    }
    float textureStrength = _11520;
    return select(dye, accent, bool3(role == 1)) * (1.0 + (grain_1 * textureStrength));
}

static inline __attribute__((always_inline))
float3 tuftColor(thread float& opacity, constant Frame& _1088, thread float3& offset, constant Draw& _2672, thread float2& uv, thread float4& tint)
{
    float id = floor(uv.y);
    float along = fast::min(fract(uv.y) / 0.980000019073486328125, 1.0);
    float pixel = fast::max(fwidth(uv.x), 9.9999997473787516355514526367188e-06);
    float clear = 1.0;
    float light = 0.0;
    float sum = 0.0;
    for (int i = 0; i < 5; i++)
    {
        float3 dice = fract(float3(0.75487768650054931640625, 0.56984031200408935546875, 0.414213597774505615234375) * (((id * 5.0) + float(i)) + 1.0));
        float a = dice.x;
        float b = dice.y;
        float c = dice.z;
        float middle = (((float(i) - 2.0) * 0.36000001430511474609375) + ((a - 0.5) * 0.300000011920928955078125)) * (0.62000000476837158203125 + (0.37999999523162841796875 * along));
        middle += (((0.0500000007450580596923828125 + (0.23999999463558197021484375 * _2672.detail.w)) * sqrt(along)) * sin((along * (3.0 + (9.0 * b))) + (6.280000209808349609375 * a)));
        float width = (0.061999998986721038818359375 * sqrt(fast::max(0.0, 1.0 - (along / (0.449999988079071044921875 + (0.550000011920928955078125 * c)))))) * smoothstep(-0.100000001490116119384765625, 0.14000000059604644775390625, along - (0.4199999868869781494140625 * b));
        float cover = fast::clamp(((width - abs(uv.x - middle)) / pixel) + 0.5, 0.0, 1.0) * fast::min(1.0, (2.0 * width) / pixel);
        clear *= (1.0 - cover);
        light += (cover * (0.800000011920928955078125 + (0.4000000059604644775390625 * b)));
        sum += cover;
    }
    opacity = 1.0 - clear;
    if (_1088.pass == 0)
    {
        opacity *= (1.0 - smoothstep(11.0, 14.0, length(offset)));
    }
    if (opacity < 0.00999999977648258209228515625)
    {
        discard_fragment();
    }
    return ((tint.xyz * (0.660000026226043701171875 + (0.3400000035762786865234375 * along))) * light) / float3(fast::max(sum, 9.9999997473787516355514526367188e-05));
}

static inline __attribute__((always_inline))
bool hair(constant Draw& _2672)
{
    bool _4478 = _2672.surface == 2;
    bool _4485;
    if (!_4478)
    {
        _4485 = _2672.surface == 8;
    }
    else
    {
        _4485 = _4478;
    }
    bool _4492;
    if (!_4485)
    {
        _4492 = _2672.surface == 19;
    }
    else
    {
        _4492 = _4485;
    }
    return _4492;
}

static inline __attribute__((always_inline))
float3 smokyEyes(thread float3& base, thread const float2& p, thread const int& shadowIndex, thread const int& style, thread const float& value)
{
    float2 eye = p - float2(34.59999847412109375, 839.5);
    eye.y += (0.100000001490116119384765625 * eye.x);
    float _3012;
    if (eye.y < 0.0)
    {
        _3012 = 13.0;
    }
    else
    {
        _3012 = (style == 3) ? 15.0 : 9.5;
    }
    float reach = _3012;
    float3 param = float3(p * 0.20999999344348907470703125, 3.0);
    float rim = length(eye / float2(19.5, reach)) + (0.100000001490116119384765625 * tissue(param));
    float3 _3042;
    if (shadowIndex > 0)
    {
        _3042 = _2946[shadowIndex - 1];
    }
    else
    {
        _3042 = float3(0.07500000298023223876953125, 0.061999998986721038818359375, 0.07500000298023223876953125);
    }
    float3 pigment = _3042;
    float3 kohl = fast::min(pigment, float3(0.100000001490116119384765625, 0.085000000894069671630859375, 0.100000001490116119384765625));
    base = mix(base, pigment * value, float3(0.86000001430511474609375 * (1.0 - smoothstep(0.519999980926513671875, 1.019999980926513671875, rim))));
    return mix(base, kohl * value, float3(0.800000011920928955078125 * (1.0 - smoothstep(0.4000000059604644775390625, 0.7799999713897705078125, rim))));
}

static inline __attribute__((always_inline))
float3 mascaraTears(thread const float3& base, thread const float2& p, thread const float& side, thread const float& value)
{
    float ink = 0.0;
    for (int i = 0; i < 3; i++)
    {
        float3 seed = float3(float(i), side, 7.0);
        float3 param = seed;
        float _3108 = grain(param);
        float start = (27.0 + (6.19999980926513671875 * float(i))) + (4.19999980926513671875 * (_3108 - 0.5));
        float3 param_1 = seed + float3(0.0, 0.0, 1.0);
        float _3118 = grain(param_1);
        float fall = 13.0 + (36.0 * _3118);
        float t = (p.y - 843.0) / fall;
        if ((t < 0.0) || (t > 1.0))
        {
            continue;
        }
        float path = (start + (1.7999999523162841796875 * t)) + (0.550000011920928955078125 * sin(((p.y * 0.17000000178813934326171875) + (float(i) * 2.099999904632568359375)) + side));
        float width = mix(2.0, 0.75, smoothstep(0.0, 0.699999988079071044921875, t));
        float line = 1.0 - smoothstep(0.1500000059604644775390625 * width, 1.39999997615814208984375 * width, abs(p.x - path));
        float3 param_2 = float3(p * 0.3300000131130218505859375, 11.0);
        ink = fast::max(ink, (line * (1.0 - smoothstep(0.550000011920928955078125, 1.0, t))) * (0.7200000286102294921875 + (0.5 * tissue(param_2))));
    }
    return mix(base, float3(0.0599999986588954925537109375, 0.0500000007450580596923828125, 0.061999998986721038818359375) * value, float3(0.839999973773956298828125 * fast::clamp(ink, 0.0, 1.0)));
}

static inline __attribute__((always_inline))
float linerMask(thread const float& x, thread const float& lid, thread const int& liner, constant Draw& _2672)
{
    float _2794;
    if (liner == 3)
    {
        _2794 = 8.0 * smoothstep(42.0, 53.0, x);
    }
    else
    {
        _2794 = 0.0;
    }
    float wing = _2794;
    float outer = (liner == 3) ? 53.0 : 46.0;
    float side = smoothstep(22.0, 29.0, x) * (1.0 - smoothstep(outer - 4.0, outer, x));
    float width = (liner == 1) ? 1.0 : 1.4500000476837158203125;
    float stretch = 1.0 + ((2.599999904632568359375 * _2672.blend.x) * (1.0 - smoothstep(39.0, 45.0, x)));
    float offset = lid - wing;
    float distanceToLine = abs(fast::max(offset, offset * stretch) - 0.300000011920928955078125);
    return side * (1.0 - smoothstep(width - 0.550000011920928955078125, width + 0.550000011920928955078125, distanceToLine));
}

static inline __attribute__((always_inline))
float3 eyeMakeup(thread float3& base, thread const float2& p, thread const int& shadowIndex, thread const int& liner, thread const float& value, constant Draw& _2672)
{
    float x = p.x - 34.59999847412109375;
    float lid = (834.25 + ((0.0240000002086162567138671875 * x) * x)) - p.y;
    if (shadowIndex > 0)
    {
        float side = smoothstep(18.5, 28.0, p.x) * (1.0 - smoothstep(41.0, 54.0, p.x));
        float shade = smoothstep(-3.2000000476837158203125, 0.0, lid) * (1.0 - smoothstep(1.0, 12.0, lid));
        base = mix(base, _2946[shadowIndex - 1] * value, float3((0.730000019073486328125 * side) * shade));
    }
    if (liner > 0)
    {
        float3 ink = select(float3(0.0419999994337558746337890625, 0.0280000008642673492431640625, 0.0350000001490116119384765625), float3(0.2199999988079071044921875, 0.100000001490116119384765625, 0.064999997615814208984375), bool3(liner == 1));
        float param = p.x;
        float param_1 = lid;
        int param_2 = liner;
        base = mix(base, ink * value, float3(0.930000007152557373046875 * linerMask(param, param_1, param_2, _2672)));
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
float3 cosmetics(thread float3& base, constant Draw& _2672, thread float2& uv, thread float2& secondary, thread float4& tint)
{
    float2 p = float2(abs(uv.y - 0.51683199405670166015625), uv.x) * 1000.0;
    bool _3218 = p.y < 820.0;
    bool _3226;
    if (!_3218)
    {
        _3226 = p.y > 926.0;
    }
    else
    {
        _3226 = _3218;
    }
    bool _3233;
    if (!_3226)
    {
        _3233 = p.x > 90.0;
    }
    else
    {
        _3233 = _3226;
    }
    if (_3233)
    {
        return base;
    }
    int fields = int(_2672.detail.w) >> 6;
    int later = fields >> 10;
    int lip = (fields & 7) + (8 * (later & 1));
    int shadowIndex = ((fields >> 3) & 7) + (4 * (later & 2));
    int style = (later >> 2) + 1;
    int blush = (fields >> 6) & 3;
    float value = 0.36000001430511474609375 + (1.059999942779541015625 * dot(base, float3(0.3499999940395355224609375, 0.540000021457672119140625, 0.10999999940395355224609375)));
    bool _3279 = style > 1;
    bool _3286;
    if (_3279)
    {
        _3286 = p.y < 856.0;
    }
    else
    {
        _3286 = _3279;
    }
    if (_3286)
    {
        float3 param = base;
        float2 param_1 = p;
        int param_2 = shadowIndex;
        int param_3 = style;
        float param_4 = value;
        float3 _3299 = smokyEyes(param, param_1, param_2, param_3, param_4);
        base = _3299;
    }
    if (style == 4)
    {
        float3 param_5 = base;
        float2 param_6 = p;
        float param_7 = (uv.y < 0.51683199405670166015625) ? 0.0 : 1.0;
        float param_8 = value;
        base = mascaraTears(param_5, param_6, param_7, param_8);
    }
    if (p.y < 846.0)
    {
        float3 param_9 = base;
        float2 param_10 = p;
        int param_11 = (style > 1) ? 0 : shadowIndex;
        int param_12 = (fields >> 8) & 3;
        float param_13 = value;
        float3 _3337 = eyeMakeup(param_9, param_10, param_11, param_12, param_13, _2672);
        return _3337;
    }
    bool _3340 = blush > 0;
    bool _3347;
    if (_3340)
    {
        _3347 = p.y < 891.0;
    }
    else
    {
        _3347 = _3340;
    }
    if (_3347)
    {
        float2 cheek = p - float2(49.0, 868.0);
        cheek.y += (0.310000002384185791015625 * cheek.x);
        float falloff = 1.0 - smoothstep(0.0, 1.0, length(cheek / float2(40.0, 21.0)));
        base = mix(base, _3380[blush - 1] * value, float3((0.2199999988079071044921875 * tint.z) * falloff));
    }
    bool _3399 = lip > 0;
    bool _3406;
    if (_3399)
    {
        _3406 = p.y > 892.0;
    }
    else
    {
        _3406 = _3399;
    }
    if (_3406)
    {
        float2 param_14 = p;
        base = mix(base, _3446[lip - 1] * value, float3(0.819999992847442626953125 * lipMask(param_14, secondary)));
    }
    return base;
}

static inline __attribute__((always_inline))
float freckleLayer(thread const float2& p, thread const float& amount)
{
    float footprint = length(fwidth(p));
    float2 cell = floor(p);
    float3 param = float3(cell, 1.0);
    float _3716 = grain(param);
    float3 param_1 = float3(cell, 2.0);
    float _3722 = grain(param_1);
    float2 center = float2(_3716, _3722);
    float2 delta = (fract(p) - float2(0.5)) - ((center - float2(0.5)) * 0.569999992847442626953125);
    float3 param_2 = float3(cell, 3.0);
    float _3743 = grain(param_2);
    float radius = 0.082999996840953826904296875 + (0.125 * _3743);
    float edge = 0.04500000178813934326171875 + (0.37000000476837158203125 * footprint);
    float spot = 1.0 - smoothstep(radius - edge, radius + edge, length(delta));
    float3 param_3 = float3(cell, 4.0);
    float _3768 = grain(param_3);
    float pigment = smoothstep(0.910000026226043701171875, 1.2799999713897705078125, _3768 + (0.1599999964237213134765625 * amount));
    return (spot * pigment) * (1.0 - smoothstep(0.2199999988079071044921875, 0.660000026226043701171875, footprint));
}

static inline __attribute__((always_inline))
float beard(constant Draw& _2672, thread float4& tint)
{
    float _3573;
    if (mod(_2672.detail.w, 8.0) > 0.0)
    {
        _3573 = fast::max(tint.x, tint.y);
    }
    else
    {
        _3573 = 0.0;
    }
    return _3573;
}

static inline __attribute__((always_inline))
float3 stubble(thread const float3& skin, thread const float& density, constant Draw& _2672, thread float2& uv)
{
    float2 p = uv * float2(895.0, 660.0);
    float footprint = length(fwidth(p));
    float fade = 1.0 - smoothstep(0.2599999904632568359375, 1.17999994754791259765625, footprint);
    float2 cell = floor(p);
    float3 param = float3(cell, 0.0);
    float _3609 = grain(param);
    float seed = _3609;
    float3 param_1 = float3(cell, 1.0);
    float _3616 = grain(param_1);
    float3 param_2 = float3(cell, 2.0);
    float _3622 = grain(param_2);
    float2 offset = float2(_3616, _3622) - float2(0.5);
    float2 q = (fract(p) - float2(0.5)) - (offset * float2(0.62000000476837158203125, 0.4600000083446502685546875));
    q.x += ((seed - 0.5) * q.y);
    float width = 0.10999999940395355224609375 + (0.1599999964237213134765625 * footprint);
    float hair_1 = 1.0 - smoothstep(0.119999997317790985107421875 - width, 0.119999997317790985107421875 + width, length(q * float2(1.0, 0.550000011920928955078125)));
    float alpha = (mod(_2672.detail.w, 8.0) == 1.0) ? 0.3300000131130218505859375 : 0.7799999713897705078125;
    float vary = ((seed - 0.5) * hair_1) * fade;
    float coverage = (alpha + ((fade * (hair_1 - 0.100000001490116119384765625)) * 0.589999973773956298828125)) + (0.10999999940395355224609375 * vary);
    float3 tone = _2672.detail.xyz * (0.7799999713897705078125 + (0.62000000476837158203125 * vary));
    return mix(skin, tone, float3(fast::clamp(coverage * density, 0.0, 1.0)));
}

static inline __attribute__((always_inline))
float3 skinColor(thread float3& base, constant Draw& _2672, thread float2& uv, thread float3& rest, thread float2& secondary, thread float4& tint)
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
    if (_2672.detail.w >= 64.0)
    {
        float3 param_2 = base;
        float3 _3876 = cosmetics(param_2, _2672, uv, secondary, tint);
        base = _3876;
    }
    float amount = mod(floor(_2672.detail.w / 8.0), 8.0);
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
    if (mod(_2672.detail.w, 8.0) > 0.0)
    {
        float3 param_7 = base;
        float param_8 = beard(_2672, tint);
        base = stubble(param_7, param_8, _2672, uv);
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
    return fast::min(_12784[finish - 1], 0.0280000008642673492431640625 + (fast::max(top - 0.14200000464916229248046875, 0.0) * 0.550000011920928955078125));
}

static inline __attribute__((always_inline))
float catEars(thread const float& u)
{
    return fast::max(0.0, 0.02700000070035457611083984375 - (1.64999997615814208984375 * abs((0.4600000083446502685546875 * abs(u)) - 0.032999999821186065673828125)));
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
float3 punkKnit(thread const float3& cloth, thread const float2& at, thread const float2& pixel, constant Draw& _2672, thread float3& rest)
{
    float row = (at.y * 10.0) + ((rest.x > 0.0) ? 0.5 : 0.0);
    float param = row;
    float param_1 = 0.2199999988079071044921875;
    float param_2 = pixel.y * 10.0;
    float stripe = stockingStripe(param, param_1, param_2);
    float3 yarn = select(float3(0.839999973773956298828125, 0.100000001490116119384765625, 0.2700000107288360595703125), float3(0.100000001490116119384765625, 0.07999999821186065673828125, 0.14000000059604644775390625), bool3(_2672.detail.x > 0.4799999892711639404296875));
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
float3 stockingBand(thread const int& finish, thread const float3& yarn, thread const float& rib, thread const float& u, thread const float& depth, thread const float& hem, thread const float& width, thread const float2& pixel, constant Draw& _2672)
{
    float v = depth / width;
    float dv = pixel.y / width;
    float3 dye = _2672.detail.xyz;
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
float3 catKnit(thread float3& cloth, thread const float2& at, thread const float2& pixel, thread const float& depth)
{
    float x = 0.4600000083446502685546875 * abs(at.x);
    float w = fast::max(0.4600000083446502685546875 * pixel.x, pixel.y);
    float ear = fast::max(depth - 0.0035000001080334186553955078125, abs(x - 0.032999999821186065673828125) - (0.4900000095367431640625 * (depth + 0.01400000043213367462158203125)));
    float pink = 1.0 - smoothstep(-w, w, ear);
    float2 eye = float2(x - 0.02300000004470348358154296875, depth - 0.0240000002086162567138671875);
    eye.x = 1.37999999523162841796875 * (eye.x + (0.23999999463558197021484375 * eye.y));
    float face = fast::min(length(eye) - 0.0057999999262392520904541015625, length(float2(x, depth - 0.03599999845027923583984375)) - 0.00340000004507601261138916015625);
    float smile = abs(length(float2(x - 0.004999999888241291046142578125, fast::max(0.0, depth - 0.0390000008046627044677734375))) - 0.004999999888241291046142578125);
    float param = smile;
    float param_1 = 0.001599999959580600261688232421875;
    float param_2 = w;
    float mouth = stockingLine(param, param_1, param_2) * smoothstep(0.037000000476837158203125 - w, 0.037000000476837158203125 + w, depth);
    float whisker = (abs(depth - 0.0390000008046627044677734375) - 0.006000000052154064178466796875) - (0.310000002384185791015625 * (x - 0.0350000001490116119384765625));
    float param_3 = x - 0.037000000476837158203125;
    float param_4 = 0.0089999996125698089599609375;
    float param_5 = w;
    float tips = stockingLine(param_3, param_4, param_5);
    float param_6 = whisker;
    float param_7 = 0.0019000000320374965667724609375;
    float param_8 = w;
    float white = fast::max(mouth, fast::max(1.0 - smoothstep(-w, w, face), tips * stockingLine(param_6, param_7, param_8)));
    float param_9 = abs(at.y - 0.2109999954700469970703125) - 0.006000000052154064178466796875;
    float param_10 = 0.003899999894201755523681640625;
    float param_11 = pixel.y;
    float rings = stockingLine(param_9, param_10, param_11);
    cloth = mix(cloth, float3(1.0, 0.63999998569488525390625, 0.699999988079071044921875), float3(pink));
    return mix(cloth, float3(1.0, 0.97500002384185791015625, 0.939999997615814208984375), float3(fast::max(white, rings)));
}

static inline __attribute__((always_inline))
float crossStitch(thread float2& p, thread const float& w)
{
    p.x = abs(p.x);
    float stem = fast::max(p.x, abs(p.y - 0.104999996721744537353515625) - 0.0439999997615814208984375);
    float bar = fast::max(p.x - 0.0199999995529651641845703125, abs(p.y - 0.1270000040531158447265625));
    float2 tip = float2(p.x, abs(abs(p.y - 0.104999996721744537353515625) - 0.05200000107288360595703125));
    float vertical = abs(((1.4500000476837158203125 * tip.x) + tip.y) - 0.0089999996125698089599609375);
    float side = abs((abs(p.x - 0.02500000037252902984619140625) + (1.2999999523162841796875 * abs(p.y - 0.1270000040531158447265625))) - 0.006000000052154064178466796875);
    float outline = fast::min(vertical, side);
    float jewel = length(float2(p.x, p.y - 0.1270000040531158447265625)) - 0.0040000001899898052215576171875;
    float line = fast::min(fast::min(stem, bar) - 0.00200000009499490261077880859375, fast::min(outline - 0.001599999959580600261688232421875, jewel));
    return 1.0 - smoothstep(-w, w, line);
}

static inline __attribute__((always_inline))
float3 crossKnit(thread float3& cloth, thread const float2& at, thread const float2& pixel, thread const float& depth, thread const float& width, thread float& density)
{
    float side = 0.439999997615814208984375 * (at.x - 0.217999994754791259765625);
    float w = fast::max(0.439999997615814208984375 * pixel.x, pixel.y);
    float end = fast::min(depth - fast::max(0.03599999845027923583984375, width), at.y - 0.1360000073909759521484375);
    float panel = smoothstep(-w, w, fast::min(end, 0.0280000008642673492431640625 - abs(side)));
    float weave = 27.0 * at.y;
    float thread0 = 0.06800000369548797607421875;
    float footprint = (27.0 * pixel.y) + (7.9200000762939453125 * pixel.x);
    float param = weave + (18.0 * side);
    float param_1 = thread0;
    float param_2 = footprint;
    float a = stockingStripe(param, param_1, param_2);
    float param_3 = weave - (18.0 * side);
    float param_4 = thread0;
    float param_5 = footprint;
    float b = stockingStripe(param_3, param_4, param_5);
    float laces = a + ((1.0 - a) * b);
    density *= (1.0 - (panel * (1.0 - laces)));
    float param_6 = abs(side) - 0.0309999994933605194091796875;
    float param_7 = 0.00200000009499490261077880859375;
    float param_8 = w;
    float seam = stockingLine(param_6, param_7, param_8) * smoothstep(-w, w, end);
    cloth *= ((1.0 - (0.300000011920928955078125 * seam)) + ((0.1500000059604644775390625 * panel) * a));
    float2 param_9 = float2(0.4600000083446502685546875 * at.x, depth);
    float param_10 = w;
    float _14400 = crossStitch(param_9, param_10);
    float silver = _14400;
    return mix(cloth, float3(0.89999997615814208984375, 0.910000026226043701171875, 0.939999997615814208984375), float3(silver));
}

static inline __attribute__((always_inline))
float3 stockingStraps(thread const float3& cloth, thread const float& u, thread const float& rise, thread const float2& pixel, thread const float& top, thread float& stockingCover, constant Draw& _2672)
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
    float3 tape = _2672.detail.xyz * (0.7200000286102294921875 + (0.300000011920928955078125 * trim));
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
float3 stockingColor(thread const float3& skin, thread float& stockingCover, constant Draw& _2672, thread float3& rest, texture2d<float> fabricSheet, sampler fabricSheetSmplr)
{
    int fields = int((-_2672.detail.w) / 64.0);
    int cut = ((fields & 31) + (((fields >> 20) & 1) * 32)) + 1;
    int pattern = (((fields >> 5) & 15) + (((fields >> 17) & 7) * 16)) + 1;
    bool second = (fields & 512) != 0;
    int weave = ((fields >> 10) & 7) + 1;
    int _14561;
    if ((cut == 22) || (cut == 23))
    {
        _14561 = 16;
    }
    else
    {
        _14561 = ((fields >> 13) & 15) + 1;
    }
    int finish = _14561;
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
    float top = _14649[cut - 2];
    if (cut == 28)
    {
        top += (0.0089999996125698089599609375 * cos(6.283185482025146484375 * u));
    }
    if (cut == 32)
    {
        top -= (0.01200000010430812835693359375 * sin(6.283185482025146484375 * u));
    }
    float _14682;
    if ((cut >= 24) && (finish == 1))
    {
        _14682 = 0.00999999977648258209228515625;
    }
    else
    {
        float param_2 = top;
        int param_3 = finish;
        _14682 = stockingWidth(param_2, param_3);
    }
    float width = _14682;
    if ((cut == 37) && (finish == 1))
    {
        width = 0.03599999845027923583984375;
    }
    float depth = top - p.y;
    if (cut == 2)
    {
        depth -= (0.17000000178813934326171875 * radial.y);
    }
    if (cut == 36)
    {
        float param_4 = u;
        depth += catEars(param_4);
    }
    int param_5 = finish;
    float param_6 = u;
    float2 scallop = stockingScallop(param_5, param_6);
    float fade = 1.0 - smoothstep(0.25, 0.7200000286102294921875, scallop.y * pixel.x);
    float hem = depth - (scallop.x * fade);
    float edge = fast::max(9.9999997473787516355514526367188e-05, 0.64999997615814208984375 * mix(fwidth(depth), fwidth(depth - scallop.x), fade));
    stockingCover = smoothstep(-edge, edge, hem);
    int param_7 = cut;
    float3 param_8 = p;
    bool param_9 = second;
    float param_10 = u;
    float opening = stockingOpening(param_7, param_8, param_9, param_10);
    float openingPixel = fast::max(9.9999997473787516355514526367188e-05, fwidth(opening));
    stockingCover *= smoothstep(-openingPixel, openingPixel, opening);
    float close = 1.0 - smoothstep(0.001000000047497451305389404296875, 0.0040000001899898052215576171875, length(fwidth(rest)));
    float param_11 = p.y;
    float param_12 = 0.0024000001139938831329345703125;
    float knit = layerRib(param_11, param_12);
    float param_13 = radial.x;
    bool param_14 = second;
    float foot = stockingFoot(param_13, param_14, rest);
    if ((stockingCover == 0.0) && (!straps))
    {
        return skin;
    }
    float3 dye = _2672.detail.xyz;
    bool pale = dot(dye, float3(0.2599999904632568359375, 0.62999999523162841796875, 0.10999999940395355224609375)) > 0.519999980926513671875;
    float3 yarn = select(float3(0.97500002384185791015625, 0.9409999847412109375, 0.84700000286102294921875), float3(0.104999996721744537353515625, 0.17000000178813934326171875, 0.25499999523162841796875), bool3(pale));
    float2 at = float2(u, p.y);
    int param_15 = weave;
    float2 param_16 = at;
    float2 param_17 = pixel;
    float density = stockingDensity(param_15, param_16, param_17);
    float3 cloth;
    if (pattern > 16)
    {
        float4 tile = _10399[pattern - 1];
        float2 repeats = float2(fast::max(1.0, round(0.4199999868869781494140625 * tile.w)), tile.w);
        float2 stepSize = pixel * repeats;
        float4 param_18 = tile;
        float2 param_19 = float2(u, -p.y) * repeats;
        float2 param_20 = float2(stepSize.x, 0.0);
        float2 param_21 = float2(0.0, stepSize.y);
        float3 ink = fabricMask(fabricSheet, fabricSheetSmplr, param_18, param_19, param_20, param_21);
        int param_22 = pattern;
        float3 param_23 = dye;
        float3 param_24 = ink;
        cloth = fast::clamp(fabricDye(param_22, param_23, param_24), float3(0.0), float3(1.0));
        bool _14889 = pattern <= 23;
        bool _14898;
        if (!_14889)
        {
            _14898 = (pattern >= 93) && (pattern <= 96);
        }
        else
        {
            _14898 = _14889;
        }
        if (_14898)
        {
            density = mix(density, 1.0, fast::clamp(ink.x + ink.y, 0.0, 1.0));
        }
        else
        {
            bool _14915 = (pattern >= 65) && (pattern <= 72);
            bool _14925;
            if (!_14915)
            {
                _14925 = (pattern >= 89) && (pattern <= 92);
            }
            else
            {
                _14925 = _14915;
            }
            if (_14925)
            {
                density = mix(density, 1.0, ink.x);
            }
        }
    }
    else
    {
        if (pattern >= 13)
        {
            int param_25 = pattern;
            float2 param_26 = at;
            float2 param_27 = pixel;
            float motif = stockingGoth(param_25, param_26, param_27);
            bool sheer = (weave >= 2) && (weave <= 5);
            cloth = mix(dye, yarn, float3(motif * (sheer ? 0.070000000298023223876953125 : 0.689999997615814208984375)));
            density = mix(density, 1.0, motif);
        }
        else
        {
            int param_28 = pattern;
            float3 param_29 = dye;
            float3 param_30 = yarn;
            float2 param_31 = at;
            float2 param_32 = pixel;
            float3 _14973 = stockingPrint(param_28, param_29, param_30, param_31, param_32);
            cloth = _14973;
        }
    }
    if (cut == 24)
    {
        float3 param_33 = cloth;
        float3 param_34 = yarn;
        float2 param_35 = at;
        float2 param_36 = pixel;
        cloth = shinPanel(param_33, param_34, param_35, param_36);
    }
    if (cut == 25)
    {
        float3 param_37 = cloth;
        float2 param_38 = at;
        float2 param_39 = pixel;
        cloth = punkKnit(param_37, param_38, param_39, _2672, rest);
    }
    if (cut == 26)
    {
        float3 param_40 = cloth;
        float2 param_41 = at;
        float2 param_42 = pixel;
        float3 _15009 = clubKnit(param_40, param_41, param_42);
        cloth = _15009;
    }
    if (cut == 27)
    {
        float3 param_43 = cloth;
        float3 param_44 = yarn;
        float2 param_45 = at;
        float2 param_46 = pixel;
        float param_47 = depth;
        float3 _15025 = compressionKnit(param_43, param_44, param_45, param_46, param_47);
        cloth = _15025;
    }
    if ((cut >= 28) && (cut <= 35))
    {
        int param_48 = cut;
        float3 param_49 = cloth;
        float3 param_50 = yarn;
        float2 param_51 = at;
        float2 param_52 = pixel;
        float param_53 = opening;
        float param_54 = openingPixel;
        cloth = backbordKnit(param_48, param_49, param_50, param_51, param_52, param_53, param_54);
    }
    if (((weave == 6) || (cut == 25)) || (cut == 36))
    {
        float2 param_55 = at;
        float2 param_56 = pixel;
        cloth *= stockingKnit(param_55, param_56);
    }
    float param_57 = 64.0 * u;
    float param_58 = 0.2199999988079071044921875;
    float param_59 = 64.0 * pixel.x;
    float rib = stockingStripe(param_57, param_58, param_59) - 0.439999997615814208984375;
    float cuff = 0.0;
    if (width > 0.0)
    {
        cuff = 1.0 - smoothstep(width - pixel.y, width + pixel.y, depth);
        if (cuff > 0.0)
        {
            int param_60 = finish;
            float3 param_61 = yarn;
            float param_62 = rib;
            float param_63 = u;
            float param_64 = depth;
            float param_65 = hem;
            float param_66 = width;
            float2 param_67 = pixel;
            float3 band = stockingBand(param_60, param_61, param_62, param_63, param_64, param_65, param_66, param_67, _2672);
            cloth = mix(cloth, band, float3(cuff));
            float param_68 = (depth - width) + 0.0030000000260770320892333984375;
            float param_69 = 0.0010999999940395355224609375;
            float param_70 = pixel.y;
            cloth *= (1.0 - (0.23000000417232513427734375 * stockingLine(param_68, param_69, param_70)));
        }
    }
    if (cut == 36)
    {
        float3 param_71 = cloth;
        float2 param_72 = at;
        float2 param_73 = pixel;
        float param_74 = top - p.y;
        float3 _15148 = catKnit(param_71, param_72, param_73, param_74);
        cloth = _15148;
    }
    if (cut == 37)
    {
        float3 param_75 = cloth;
        float2 param_76 = at;
        float2 param_77 = pixel;
        float param_78 = depth;
        float param_79 = width;
        float param_80 = density;
        float3 _15165 = crossKnit(param_75, param_76, param_77, param_78, param_79, param_80);
        density = param_80;
        cloth = _15165;
    }
    float shaft = smoothstep(0.05200000107288360595703125, 0.104999996721744537353515625, p.y);
    stockingCover *= mix(1.0, density, shaft * (1.0 - cuff));
    if (straps)
    {
        float3 param_81 = cloth;
        float param_82 = u;
        float param_83 = -depth;
        float2 param_84 = pixel;
        float param_85 = top;
        float3 _15193 = stockingStraps(param_81, param_82, param_83, param_84, param_85, stockingCover, _2672);
        cloth = _15193;
    }
    if (stockingCover == 0.0)
    {
        return skin;
    }
    cloth = mix(dye, cloth, float3(shaft));
    float _15208;
    if (close > 0.0)
    {
        float3 param_86 = rest * 770.0;
        _15208 = tissue(param_86) * close;
    }
    else
    {
        _15208 = 0.0;
    }
    float fibre = _15208;
    cloth *= (foot * ((1.0 + (0.1599999964237213134765625 * fibre)) + (0.032999999821186065673828125 * knit)));
    return mix(skin, cloth, float3(stockingCover));
}

static inline __attribute__((always_inline))
float3 lashColor(thread const float& alpha, thread float& opacity, constant Draw& _2672, thread float2& uv, thread float3& rest)
{
    if (_2672.detail.w == 0.0)
    {
        opacity = alpha * 0.579999983310699462890625;
        return float3(0.104999996721744537353515625, 0.063000001013278961181640625, 0.05099999904632568359375);
    }
    bool upper = uv.y < ((rest.x < 0.0) ? 0.63999998569488525390625 : 0.4000000059604644775390625);
    float _2703;
    if (_2672.detail.w == 1.0)
    {
        _2703 = 1.059999942779541015625;
    }
    else
    {
        _2703 = (_2672.detail.w == 2.0) ? 1.42999994754791259765625 : 1.12999999523162841796875;
    }
    float coat = _2703;
    opacity = fast::min(0.910000026226043701171875, alpha * (upper ? coat : 0.709999978542327880859375));
    return select(float3(0.04500000178813934326171875, 0.0320000015199184417724609375, 0.032999999821186065673828125), float3(0.05900000035762786865234375, 0.034000001847743988037109375, 0.026000000536441802978515625), bool3(_2672.detail.w == 1.0));
}

static inline __attribute__((always_inline))
float fiberNoise(thread const float& x)
{
    float width = fwidth(x);
    float3 seed = float3(floor(x), 1.0, 0.5);
    float3 param = seed;
    float _4505 = grain(param);
    float3 param_1 = seed + float3(1.0, 0.0, 0.0);
    float _4509 = grain(param_1);
    float value = mix(_4505, _4509, smoothstep(0.0, 1.0, fract(x)));
    return (value - 0.5) * (1.0 - smoothstep(0.449999988079071044921875, 1.7000000476837158203125, width));
}

static inline __attribute__((always_inline))
float3 hairDye(thread const float& path, constant Draw& _2672, thread float3& rest, thread float4& tint)
{
    int _length = int(_2672.detail.w);
    if (_length == 0)
    {
        return _2672.colDiffuse.xyz;
    }
    float crown = (_length < 128) ? 1.71000003814697265625 : 1.82000005245208740234375;
    float along = (crown - rest.y) / (0.00999999977648258209228515625 * float(_length & 127));
    float param = path * 95.0;
    float param_1 = path * 390.0;
    along += (((0.1599999964237213134765625 * (1.0 - tint.w)) + (0.12999999523162841796875 * fiberNoise(param))) + (0.0900000035762786865234375 * fiberNoise(param_1)));
    return mix(_2672.colDiffuse.xyz, _2672.detail.xyz, float3(smoothstep(0.439999997615814208984375, 0.839999973773956298828125, along)));
}

static inline __attribute__((always_inline))
float3 hairColor(thread const float4& texel, thread float& opacity, constant Draw& _2672, thread float2& uv, thread float3& rest, thread float2& secondary, thread float4& tint, texture2d<float> texture0, sampler texture0Smplr)
{
    bool _4588 = _2672.surface == 2;
    bool _4594;
    if (_4588)
    {
        _4594 = texel.w < 0.730000019073486328125;
    }
    else
    {
        _4594 = _4588;
    }
    if (_4594)
    {
        discard_fragment();
    }
    bool _4600 = _2672.surface == 8;
    bool _4606;
    if (_4600)
    {
        _4606 = texel.w >= 0.730000019073486328125;
    }
    else
    {
        _4606 = _4600;
    }
    if (_4606)
    {
        discard_fragment();
    }
    float _4613;
    if (_2672.surface == 2)
    {
        _4613 = 1.0;
    }
    else
    {
        _4613 = smoothstep(0.0199999995529651641845703125, 0.730000019073486328125, texel.w);
    }
    opacity = _4613;
    float strand = dot(texel.xyz, float3(0.25, 0.62000000476837158203125, 0.12999999523162841796875));
    float4 smoothSample = texture0.sample(texture0Smplr, uv, bias(1.7999999523162841796875));
    float average = dot(smoothSample.xyz, float3(0.25, 0.62000000476837158203125, 0.12999999523162841796875));
    float coverage = smoothstep(0.699999988079071044921875, 0.99800002574920654296875, texel.w);
    float contrast = (coverage * (strand - average)) / fast::max(0.07500000298023223876953125, average);
    float exposure = (average + 0.017999999225139617919921875) / (fract(_2672.detail.w) + 0.017999999225139617919921875);
    float value = mix(0.87999999523162841796875, 0.670000016689300537109375 + (0.3300000131130218505859375 * fast::min(1.64999997615814208984375, exposure)), coverage);
    if (all(secondary == float2(0.0)))
    {
        float3 param = rest * 245.0;
        float3 param_1 = rest * 632.0;
        float curl = tissue(param) + (0.660000026226043701171875 * tissue(param_1));
        float param_2 = 0.0;
        return hairDye(param_2, _2672, rest, tint) * ((0.62999999523162841796875 + (0.2199999988079071044921875 * value)) + (0.7799999713897705078125 * curl));
    }
    float path = secondary.x + (0.00022000000171829015016555786132812 * sin((secondary.y * 103.0) + (secondary.x * 139.0)));
    float param_3 = path * 460.0;
    float param_4 = path * 1285.0;
    float fibers = (0.2199999988079071044921875 * fiberNoise(param_3)) + (0.38999998569488525390625 * fiberNoise(param_4));
    float light = 0.23999999463558197021484375 + ((0.86000001430511474609375 * value) / (1.0 + (value * 0.319999992847442626953125)));
    float param_5 = secondary.x;
    return (hairDye(param_5, _2672, rest, tint) * light) * ((1.0 + (0.36000001430511474609375 * fast::clamp(contrast, -0.550000011920928955078125, 0.550000011920928955078125))) + fibers);
}

static inline __attribute__((always_inline))
float3 albedo(thread float& opacity, constant Frame& _1088, thread float& stockingCover, thread float3& offset, thread float3& position, constant Draw& _2672, thread float2& uv, thread float3& rest, thread float2& secondary, thread float4& tint, thread float3& normal, texture2d<float> texture0, sampler texture0Smplr, thread bool& gl_FrontFacing, texture2d<float> fabricSheet, sampler fabricSheetSmplr)
{
    opacity = 1.0;
    if (_2672.surface == 14)
    {
        return layerColor(_1088, position, _2672, uv, rest, secondary, normal, texture0, texture0Smplr);
    }
    if (_2672.surface == 15)
    {
        float3 _18631 = fabricColor(_1088, offset, _2672, uv, rest, secondary, tint, normal, texture0, texture0Smplr, gl_FrontFacing, fabricSheet, fabricSheetSmplr);
        return _18631;
    }
    if (_2672.surface == 18)
    {
        return shoeColor(_1088, _2672, uv, rest, secondary, texture0, texture0Smplr);
    }
    if (_2672.surface == 17)
    {
        return texture0.sample(texture0Smplr, uv).xyz;
    }
    if (_2672.surface == 0)
    {
        return tint.xyz;
    }
    if (_2672.surface == 19)
    {
        float param;
        float3 _18664 = tuftColor(param, _1088, offset, _2672, uv, tint);
        opacity = param;
        return _18664;
    }
    float4 texel = texture0.sample(texture0Smplr, uv, bias(hair(_2672) ? (-0.64999997615814208984375) : (-0.1500000059604644775390625)));
    bool _18675 = texel.w < 0.039999999105930328369140625;
    bool _18688;
    if (!_18675)
    {
        bool _18681 = _1088.pass == 1;
        bool _18687;
        if (_18681)
        {
            _18687 = texel.w < 0.5;
        }
        else
        {
            _18687 = _18681;
        }
        _18688 = _18687;
    }
    else
    {
        _18688 = _18675;
    }
    if (_18688)
    {
        discard_fragment();
    }
    bool _18694 = _2672.surface == 1;
    bool _18701;
    if (!_18694)
    {
        _18701 = _2672.surface == 16;
    }
    else
    {
        _18701 = _18694;
    }
    bool _18707;
    if (_18701)
    {
        _18707 = _1088.pass != 1;
    }
    else
    {
        _18707 = _18701;
    }
    if (_18707)
    {
        float3 param_1 = texel.xyz * _2672.colDiffuse.xyz;
        float3 _18718 = skinColor(param_1, _2672, uv, rest, secondary, tint);
        float3 skin = _18718;
        float3 _18722;
        if (_2672.surface == 16)
        {
            float3 param_2 = skin;
            float3 _18727 = stockingColor(param_2, stockingCover, _2672, rest, fabricSheet, fabricSheetSmplr);
            _18722 = _18727;
        }
        else
        {
            _18722 = skin;
        }
        return _18722;
    }
    if (_2672.surface == 9)
    {
        opacity = texel.w;
        bool _18741 = _2672.detail.w == 1.0;
        bool _18747;
        if (_18741)
        {
            _18747 = uv.x > 0.5;
        }
        else
        {
            _18747 = _18741;
        }
        bool _18753;
        if (_18747)
        {
            _18753 = uv.y > 0.5;
        }
        else
        {
            _18753 = _18747;
        }
        if (_18753)
        {
            if (_1088.pass == 1)
            {
                discard_fragment();
            }
            float facing = abs(dot(fast::normalize(normal), fast::normalize(float3(_1088.eye) - position)));
            opacity *= (0.100000001490116119384765625 + (0.550000011920928955078125 * powr(1.0 - fast::min(1.0, facing), 5.0)));
        }
    }
    if (_2672.surface == 3)
    {
        if (texel.w < 0.5)
        {
            discard_fragment();
        }
        return mix(texel.xyz, float3(dot(texel.xyz, float3(0.2599999904632568359375, 0.62999999523162841796875, 0.10999999940395355224609375))), float3(0.23999999463558197021484375));
    }
    if (_2672.surface == 6)
    {
        float param_3 = texel.w;
        float param_4;
        float3 _18809 = lashColor(param_3, param_4, _2672, uv, rest);
        opacity = param_4;
        return _18809;
    }
    if (hair(_2672))
    {
        float4 param_5 = texel;
        float param_6;
        float3 _18818 = hairColor(param_5, param_6, _2672, uv, rest, secondary, tint, texture0, texture0Smplr);
        opacity = param_6;
        return _18818;
    }
    if (_2672.surface == 5)
    {
        float strand = dot(texel.xyz, float3(0.25, 0.62000000476837158203125, 0.12999999523162841796875));
        opacity = fast::min(1.0, texel.w * 1.2999999523162841796875);
        return _2672.colDiffuse.xyz * (0.3300000131130218505859375 + (strand * 2.0));
    }
    if (_2672.surface == 4)
    {
        float shade = dot(texel.xyz, float3(0.23000000417232513427734375, 0.62999999523162841796875, 0.14000000059604644775390625));
        float3 _18855;
        if (secondary.x > 0.5)
        {
            _18855 = _2672.detail.xyz;
        }
        else
        {
            _18855 = _2672.colDiffuse.xyz;
        }
        float3 fabric = _18855;
        if (all(fabric == float3(1.0)))
        {
            return texel.xyz;
        }
        return (fabric * shade) * ((secondary.x > 0.5) ? 1.7799999713897705078125 : 1.41999995708465576171875);
    }
    return texel.xyz * _2672.colDiffuse.xyz;
}

static inline __attribute__((always_inline))
bool skinSurface(thread float& stockingCover, constant Draw& _2672)
{
    bool _11742 = _2672.surface == 1;
    bool _11752;
    if (!_11742)
    {
        _11752 = (_2672.surface == 16) && (stockingCover < 0.5);
    }
    else
    {
        _11752 = _11742;
    }
    return _11752;
}

static inline __attribute__((always_inline))
float3 hollow(thread float& stockingCover, constant Draw& _2672, thread float4& tint)
{
    bool _18894 = _2672.surface == 0;
    bool _18899;
    if (!_18894)
    {
        _18899 = hair(_2672);
    }
    else
    {
        _18899 = _18894;
    }
    if (_18899)
    {
        return float3(1.0);
    }
    return mix(select(float3(0.680000007152557373046875), float3(0.60000002384185791015625, 0.4600000083446502685546875, 0.4099999964237213134765625), bool3(skinSurface(stockingCover, _2672))), float3(1.0), float3(tint.w));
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
float2 strands(thread const float2& p)
{
    float2 i = floor(p);
    float2 f = p - i;
    float2 s = (f * f) * (float2(3.0) - (f * 2.0));
    float3 param = float3(i, 3.7000000476837158203125);
    float _17442 = grain(param);
    float3 param_1 = float3(i + float2(1.0, 0.0), 3.7000000476837158203125);
    float _17449 = grain(param_1);
    float3 param_2 = float3(i + float2(0.0, 1.0), 3.7000000476837158203125);
    float _17457 = grain(param_2);
    float3 param_3 = float3(i + float2(1.0), 3.7000000476837158203125);
    float _17464 = grain(param_3);
    float4 corner = float4(_17442, _17449, _17457, _17464);
    float2 ends = mix(corner.xy, corner.zw, float2(s.y));
    return float2((2.0 * mix(ends.x, ends.y, s.x)) - 1.0, ((12.0 * f.x) * (1.0 - f.x)) * (ends.y - ends.x));
}

static inline __attribute__((always_inline))
float2 pleats(thread const float& across, thread const float& along)
{
    float2 param = float2((0.449999988079071044921875 * across) + (1.7000000476837158203125 * along), 7.0 * along);
    float2 drift = strands(param);
    float turn = 3.141590118408203125 * ((across + (1.14999997615814208984375 * drift.x)) + (0.2199999988079071044921875 * sin(37.0 * along)));
    float wave = sin(turn);
    float height = smoothstep(-0.550000011920928955078125, 0.75, drift.x);
    float ridge = sqrt((wave * wave) + 0.0199999995529651641845703125);
    float slope = (((3.141590118408203125 * cos(turn)) * (1.0 + (0.519999980926513671875 * drift.y))) * wave) / ridge;
    return float2(1.25 * slope, 1.7999999523162841796875 * exp((-5.0) * ridge)) * height;
}

static inline __attribute__((always_inline))
float4 gathered(thread const Crease& crease, thread const float& reach, thread const float& girth, thread const float& slack, constant Draw& _2672, thread float3& rest)
{
    float strength = length(crease.bend.xyz);
    if (strength < 0.0040000001899898052215576171875)
    {
        return float4(0.0);
    }
    float3 p = rest - crease.pivot.xyz;
    float along = dot(p, crease.axis.xyz);
    float3 around = p - (crease.axis.xyz * along);
    float radius = length(around);
    float3 crook = crease.bend.xyz / float3(strength);
    float inside = dot(around, crook) / fast::max(radius, 0.00999999977648258209228515625);
    float share = (((strength / slack) * smoothstep(-0.64999997615814208984375, 0.5, inside)) * (1.0 - smoothstep(0.3499999940395355224609375 * reach, reach, abs(along)))) * (1.0 - smoothstep(0.64999997615814208984375 * girth, girth, radius));
    if (share <= 0.0)
    {
        return float4(0.0);
    }
    float spread = (slack * _2672.foldSize.y) * mix(1.89999997615814208984375, 0.75, smoothstep(-0.60000002384185791015625, 0.89999997615814208984375, inside));
    float param = along / spread;
    float param_1 = dot(around, cross(crease.axis.xyz, crook));
    float2 fold = pleats(param, param_1) * share;
    return float4((crease.axis.xyz * fold.x) / float3(spread), fold.y);
}

static inline __attribute__((always_inline))
float4 twisted(thread const Crease& waist, constant Draw& _2672, thread float3& rest)
{
    float strength = abs(waist.bend.w);
    if (strength < 0.0040000001899898052215576171875)
    {
        return float4(0.0);
    }
    float3 p = rest - waist.pivot.xyz;
    float side = 0.1500000059604644775390625 * precise::atan2(p.x, -p.z);
    float share = (strength * (1.0 - smoothstep(0.0500000007450580596923828125, 0.20000000298023223876953125, abs(p.y)))) * (1.0 - smoothstep(0.20000000298023223876953125, 0.36000001430511474609375, abs(side)));
    if (share <= 0.0)
    {
        return float4(0.0);
    }
    float lean = 0.62000000476837158203125 * sign(waist.bend.w);
    float param = ((0.7799999713897705078125 * p.y) + (lean * side)) / _2672.foldSize.y;
    float param_1 = (0.7799999713897705078125 * side) - (lean * p.y);
    float2 fold = pleats(param, param_1) * share;
    float3 around = fast::normalize(float3(-p.z, 0.0, p.x));
    return float4(((float3(0.0, 0.7799999713897705078125, 0.0) + (around * lean)) * fold.x) / float3(_2672.foldSize.y), fold.y);
}

static inline __attribute__((always_inline))
float4 allFolds(constant Draw& _2672, thread float2& uv, thread float3& rest, constant Folds& _17793)
{
    int side = (rest.x < 0.0) ? 0 : 4;
    float reach = 0.054999999701976776123046875 + (2.599999904632568359375 * _2672.foldSize.y);
    Crease param;
    param.pivot = _17793.creases[side].pivot;
    param.axis = _17793.creases[side].axis;
    param.bend = _17793.creases[side].bend;
    float param_1 = reach;
    float param_2 = 0.1500000059604644775390625;
    float param_3 = 1.39999997615814208984375;
    int _17811 = side + 1;
    Crease param_4;
    param_4.pivot = _17793.creases[_17811].pivot;
    param_4.axis = _17793.creases[_17811].axis;
    param_4.bend = _17793.creases[_17811].bend;
    float param_5 = reach;
    float param_6 = 0.119999997317790985107421875;
    float param_7 = 1.0;
    float4 sum = gathered(param, param_1, param_2, param_3, _2672, rest) + gathered(param_4, param_5, param_6, param_7, _2672, rest);
    Crease param_8;
    param_8.pivot = _17793.creases[8].pivot;
    param_8.axis = _17793.creases[8].axis;
    param_8.bend = _17793.creases[8].bend;
    float param_9 = 0.17000000178813934326171875;
    float param_10 = 0.4000000059604644775390625;
    float param_11 = 1.5;
    Crease param_12;
    param_12.pivot = _17793.creases[8].pivot;
    param_12.axis = _17793.creases[8].axis;
    param_12.bend = _17793.creases[8].bend;
    sum += (gathered(param_8, param_9, param_10, param_11, _2672, rest) + twisted(param_12, _2672, rest));
    bool _17855 = _2672.surface == 15;
    bool _17861;
    if (_17855)
    {
        _17861 = uv.x < (-0.75);
    }
    else
    {
        _17861 = _17855;
    }
    if (_17861)
    {
        return sum;
    }
    int _17867 = side + 2;
    Crease param_13;
    param_13.pivot = _17793.creases[_17867].pivot;
    param_13.axis = _17793.creases[_17867].axis;
    param_13.bend = _17793.creases[_17867].bend;
    float param_14 = reach + 0.0599999986588954925537109375;
    float param_15 = 0.23999999463558197021484375;
    float param_16 = 1.2000000476837158203125;
    sum += (gathered(param_13, param_14, param_15, param_16, _2672, rest) * smoothstep(0.0, 0.0350000001490116119384765625, abs(rest.x)));
    int _17892 = side + 3;
    Crease param_17;
    param_17.pivot = _17793.creases[_17892].pivot;
    param_17.axis = _17793.creases[_17892].axis;
    param_17.bend = _17793.creases[_17892].bend;
    float param_18 = reach;
    float param_19 = 0.1599999964237213134765625;
    float param_20 = 1.0;
    return sum + gathered(param_17, param_18, param_19, param_20, _2672, rest);
}

static inline __attribute__((always_inline))
float3 sloped(thread const float3& n, thread const float2& rise, thread float3& offset)
{
    float3 x = dfdx(offset);
    float3 y = dfdy(offset);
    float3 across = cross(y, n);
    float3 along = cross(n, x);
    float area = dot(x, across);
    float3 slope = ((across * rise.x) + (along * rise.y)) * sign(area);
    return fast::normalize((n * fast::max(abs(area), 9.9999999600419720025001879548654e-13)) - slope);
}

static inline __attribute__((always_inline))
void foldCloth(thread float3& base, thread float3& n, constant Frame& _1088, thread float3& offset, constant Draw& _2672, thread float2& uv, thread float3& rest, constant Folds& _17793)
{
    bool _17912 = _1088.clothFolds == 0.0;
    bool _17919;
    if (!_17912)
    {
        _17919 = _2672.foldSize.x == 0.0;
    }
    else
    {
        _17919 = _17912;
    }
    if (_17919)
    {
        return;
    }
    float3 right = dfdx(rest);
    float3 down = dfdy(rest);
    float near = 1.0 - smoothstep(9.0, 14.0, length(offset));
    if (near == 0.0)
    {
        return;
    }
    float4 fold = allFolds(_2672, uv, rest, _17793) * near;
    float3 param = n;
    float2 param_1 = float2(dot(fold.xyz, right), dot(fold.xyz, down)) * _2672.foldSize.x;
    n = sloped(param, param_1, offset);
    base *= (1.0 - ((0.5 * fast::min(fold.w, 1.0)) * fast::min((5.0 * _2672.foldSize.x) / _2672.foldSize.y, 1.0)));
}

static inline __attribute__((always_inline))
bool leather(constant Draw& _2672, thread float2& secondary)
{
    bool _7135 = hide(_2672, secondary);
    bool _7140;
    if (_7135)
    {
        _7140 = material(_2672) == 0;
    }
    else
    {
        _7140 = _7135;
    }
    return _7140;
}

static inline __attribute__((always_inline))
float3 dented(thread const float3& n, thread const float& height, thread float3& offset)
{
    float3 param = n;
    float2 param_1 = float2(dfdx(height), dfdy(height));
    return sloped(param, param_1, offset);
}

static inline __attribute__((always_inline))
float3 leatherNormal(thread const float3& n, thread float3& offset, thread float3& rest, thread float2& secondary)
{
    if (int(round(secondary.x)) == 4)
    {
        return n;
    }
    float close = 1.0 - smoothstep(0.0005000000237487256526947021484375, 0.001700000022538006305694580078125, length(fwidth(rest)));
    float height = leatherFolds(rest).y;
    if (close > 0.0)
    {
        float3 param = rest * 560.0;
        float3 param_1 = rest * 1130.0;
        height += ((0.0001599999959580600261688232421875 * close) * (tissue(param) + (0.5 * tissue(param_1))));
    }
    float3 param_2 = n;
    float param_3 = height;
    return dented(param_2, param_3, offset);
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
bool openwork(thread const int& cloth)
{
    return ((cloth >= 12) && (cloth <= 19)) || (cloth == 23);
}

static inline __attribute__((always_inline))
bool trimmed(thread float2& secondary)
{
    float role = round(secondary.x);
    return (role >= 1.0) && (role <= 5.0);
}

static inline __attribute__((always_inline))
bool holed(constant Draw& _2672, thread float2& secondary)
{
    int param = material(_2672);
    bool _16813 = openwork(param);
    bool _16818;
    if (_16813)
    {
        _16818 = !trimmed(secondary);
    }
    else
    {
        _16818 = _16813;
    }
    return _16818;
}

static inline __attribute__((always_inline))
float around(thread const float2& axis)
{
    return (sign(axis.x) * fast::min(length(axis), 0.180000007152557373046875)) * precise::atan2(abs(axis.x), fast::max(abs(axis.y), 9.9999997473787516355514526367188e-06));
}

static inline __attribute__((always_inline))
float legShare(thread const float& depth, thread float3& rest)
{
    return (1.0 - smoothstep(0.7400000095367431640625, 0.87999999523162841796875, rest.y)) * (1.0 - smoothstep(0.119999997317790985107421875, 0.17000000178813934326171875, abs(depth)));
}

static inline __attribute__((always_inline))
float2 clothWrap(thread float3& rest)
{
    float side = (rest.x < 0.0) ? (-1.0) : 1.0;
    float3 p = rest;
    float depth = 1.35000002384185791015625;
    bool _16706 = rest.y > 0.980000019073486328125;
    bool _16720;
    if (_16706)
    {
        _16720 = abs(rest.x) >= (0.1829999983310699462890625 + (0.4199999868869781494140625 * fast::max(0.0, 1.4040000438690185546875 - rest.y)));
    }
    else
    {
        _16720 = _16706;
    }
    if (_16720)
    {
        float2 _16742 = float2((((0.7400000095367431640625 * rest.x) * side) + (0.670000016689300537109375 * rest.y)) - 1.0299999713897705078125, (0.7400000095367431640625 * rest.y) - ((0.670000016689300537109375 * rest.x) * side));
        p.x = _16742.x;
        p.y = _16742.y;
        p.x *= side;
        depth = 1.0;
    }
    float2 axis = float2(p.x, depth * (p.z + 0.02500000037252902984619140625));
    float2 inner = float2(fast::min(0.0, ((side * axis.x) - 0.0949999988079071044921875) - (0.115000002086162567138671875 * (0.85000002384185791015625 - rest.y))), axis.y);
    float2 param = inner;
    float param_1 = axis.y;
    float extra = (side * (around(param) - inner.x)) * legShare(param_1, rest);
    float2 param_2 = axis;
    return float2(around(param_2) + extra, p.y);
}

static inline __attribute__((always_inline))
float pixelSize(thread float3& rest)
{
    return fast::max(fast::max(length(dfdx(rest)), length(dfdy(rest))), 9.9999999747524270787835121154785e-07);
}

static inline __attribute__((always_inline))
float drawn(thread const float& away, thread const float& radius, thread float3& rest)
{
    return fast::clamp(((radius - away) / pixelSize(rest)) + 0.5, 0.0, 1.0);
}

static inline __attribute__((always_inline))
float2 rings(thread const float2& p, thread const float& tilt, thread float3& rest)
{
    float2 q = (fract(p / float2(0.010499999858438968658447265625)) - float2(0.5)) * 0.010499999858438968658447265625;
    float away = abs(length(q) - 0.0041999998502433300018310546875) / 0.0010999999940395355224609375;
    float arch = sqrt(fast::max(0.0, 1.0 - (away * away)));
    float param = away * 0.0010999999940395355224609375;
    float param_1 = 0.0010999999940395355224609375;
    return float2((0.0010999999940395355224609375 * arch) + (tilt * q.x), drawn(param, param_1, rest));
}

static inline __attribute__((always_inline))
float resolved(thread const float& size, thread float3& rest)
{
    return 1.0 - smoothstep(0.3499999940395355224609375, 1.0, fast::max(length(dfdx(rest)), length(dfdy(rest))) / size);
}

static inline __attribute__((always_inline))
float3 chainMail(thread const float2& p, thread float3& rest)
{
    float2 param = p;
    float param_1 = 0.2199999988079071044921875;
    float2 a = rings(param, param_1, rest);
    float2 param_2 = p + float2(0.0052499999292194843292236328125);
    float param_3 = -0.2199999988079071044921875;
    float2 b = rings(param_2, param_3, rest);
    float param_4 = 0.010499999858438968658447265625;
    float close = resolved(param_4, rest);
    float2 top = select(b, a, bool2((a.y * (a.x + 0.00999999977648258209228515625)) > (b.y * (b.x + 0.00999999977648258209228515625))));
    float cover = mix(0.800000011920928955078125, fast::max(a.y, b.y), close);
    return float3(((0.60000002384185791015625 * top.x) * top.y) * close, ((330.0 * top.x) - 0.20000000298023223876953125) * close, cover);
}

static inline __attribute__((always_inline))
float fans(thread const float2& p, thread float3& rest)
{
    float2 q = float2(p.x / 0.0240000002086162567138671875, p.y / 0.0130000002682209014892578125);
    float row = floor(q.y);
    float2 at = float2((fract(q.x + (0.5 * mod(row, 2.0))) - 0.5) * 0.0240000002086162567138671875, fract(q.y) * 0.0130000002682209014892578125);
    float r = length(at);
    float angle = precise::atan2(at.x, at.y);
    float param = (abs(sin(4.0 * angle)) * r) * 0.25;
    float param_1 = 0.0008500000112690031528472900390625;
    float ribs = drawn(param, param_1, rest) * step(r, 0.011500000022351741790771484375);
    float param_2 = abs(r - 0.0111999996006488800048828125);
    float param_3 = 0.001300000003539025783538818359375;
    float param_4 = abs(r - 0.006000000052154064178466796875);
    float param_5 = 0.0007999999797903001308441162109375;
    float arcs = fast::max(drawn(param_2, param_3, rest), drawn(param_4, param_5, rest));
    float param_6 = fast::min(at.y, 0.0130000002682209014892578125 - at.y);
    float param_7 = 0.0007999999797903001308441162109375;
    float chain = drawn(param_6, param_7, rest);
    float param_8 = r;
    float param_9 = 0.00260000000707805156707763671875;
    return fast::max(fast::max(ribs, arcs), fast::max(chain, drawn(param_8, param_9, rest)));
}

static inline __attribute__((always_inline))
float tulle(thread const float2& p, thread const float& size)
{
    float2 row = float2(1.0, 1.73205077648162841796875) * size;
    float2 a = mod(p, row) - (row * 0.5);
    float2 b = mod(p + (row * 0.5), row) - (row * 0.5);
    float2 q = abs(select(b, a, bool2(dot(a, a) < dot(b, b))));
    float away = (0.5 * size) - fast::max(q.x, (0.5 * q.x) + (0.866025388240814208984375 * q.y));
    float pixel = fast::max(fast::max(length(dfdx(p)), length(dfdy(p))), 9.9999999747524270787835121154785e-07);
    float radius = 0.064999997615814208984375 * size;
    float yarn = fast::clamp(((radius - away) / pixel) + 0.5, 0.0, fast::min(1.0, (2.0 * radius) / pixel));
    return mix(yarn, 0.23999999463558197021484375, smoothstep(0.23999999463558197021484375, 0.7799999713897705078125, pixel / size));
}

static inline __attribute__((always_inline))
float netting(thread const float2& p, thread const float& size, thread const float& radius, thread float3& rest)
{
    float2 q = float2(p.x + (0.800000011920928955078125 * p.y), p.x - (0.800000011920928955078125 * p.y)) / float2(size);
    float2 away = (abs(fract(q) - float2(0.5)) * size) * 0.7799999713897705078125;
    float param = fast::min(away.x, away.y);
    float param_1 = radius;
    float line = drawn(param, param_1, rest);
    float param_2 = length(away);
    float param_3 = 2.099999904632568359375 * radius;
    float knot = drawn(param_2, param_3, rest);
    float param_4 = size;
    return mix(fast::min(1.0, ((2.599999904632568359375 * radius) / size) * 2.0), fast::max(line, knot), resolved(param_4, rest));
}

static inline __attribute__((always_inline))
float diamonds(thread const float2& p, thread float3& rest)
{
    float2 q = float2(p.x / 0.026000000536441802978515625, p.y / 0.03599999845027923583984375);
    float2 cell = fract(float2(q.x + q.y, q.x - q.y)) - float2(0.5);
    float cord = fast::min(0.5 - abs(cell.x), 0.5 - abs(cell.y)) * 0.02099999971687793731689453125;
    float ring = abs(length(cell) - 0.2700000107288360595703125) * 0.02099999971687793731689453125;
    float spoke = fast::min(abs(cell.x), abs(cell.y)) * 0.02099999971687793731689453125;
    float param = cord;
    float param_1 = 0.0013999999500811100006103515625;
    float param_2 = ring;
    float param_3 = 0.001000000047497451305389404296875;
    float param_4 = spoke;
    float param_5 = 0.0005000000237487256526947021484375;
    float shape = fast::max(drawn(param, param_1, rest), fast::max(drawn(param_2, param_3, rest), drawn(param_4, param_5, rest)));
    float param_6 = length(cell) * 0.02099999971687793731689453125;
    float param_7 = 0.00209999992512166500091552734375;
    return fast::max(shape, drawn(param_6, param_7, rest));
}

static inline __attribute__((always_inline))
float scattered(thread const float2& cell)
{
    return fract(sin(dot(cell, float2(12.98980045318603515625, 78.233001708984375))) * 43758.546875);
}

static inline __attribute__((always_inline))
float rosette(thread const float2& p, thread const float& size, thread const float& turn, thread float3& rest)
{
    float r = length(p) / size;
    if (r > 1.10000002384185791015625)
    {
        return 0.0;
    }
    float angle = precise::atan2(p.y, p.x) + turn;
    float petal = abs(cos(3.0 * angle));
    float edge = 0.4600000083446502685546875 + (0.540000021457672119140625 * sqrt(petal));
    float param = (r - edge) * size;
    float param_1 = 0.0;
    float body = drawn(param, param_1, rest);
    float param_2 = (abs(petal - 0.98500001430511474609375) * 0.119999997317790985107421875) * size;
    float param_3 = 0.00025000001187436282634735107421875;
    float vein = (drawn(param_2, param_3, rest) * step(0.4199999868869781494140625, r)) * step(r, 0.7799999713897705078125);
    float param_4 = ((petal * r) * size) * 0.3300000131130218505859375;
    float param_5 = 0.000349999987520277500152587890625;
    float gap = drawn(param_4, param_5, rest) * step(0.300000011920928955078125, r);
    float param_6 = abs(r - 0.20999999344348907470703125) * size;
    float param_7 = 0.04500000178813934326171875 * size;
    float eyelet = drawn(param_6, param_7, rest);
    return body * (1.0 - fast::max(gap, fast::max(eyelet, 0.699999988079071044921875 * vein)));
}

static inline __attribute__((always_inline))
float florals(thread const float2& p, thread float3& rest)
{
    float2 q = p / float2(0.0460000000894069671630859375);
    float2 a = floor(q);
    float2 b = floor(q + float2(0.5));
    float2 param = a;
    float2 param_1 = ((q - a) - float2(0.5)) * 0.0460000000894069671630859375;
    float param_2 = 0.01750000007450580596923828125;
    float param_3 = 6.280000209808349609375 * scattered(param);
    float large = rosette(param_1, param_2, param_3, rest);
    float2 param_4 = b + float2(17.0);
    float2 param_5 = (q - b) * 0.0460000000894069671630859375;
    float param_6 = 0.012500000186264514923095703125;
    float param_7 = 6.280000209808349609375 * scattered(param_4);
    float small = rosette(param_5, param_6, param_7, rest);
    return fast::max(large, small);
}

static inline __attribute__((always_inline))
float leaf(thread const float2& p, thread const float& size, thread float3& rest)
{
    float along = p.x / size;
    float width = (0.36000001430511474609375 * size) * (1.0 - (along * along));
    float param = abs(p.y) - width;
    float param_1 = 0.0;
    float body = drawn(param, param_1, rest) * step(abs(along), 1.0);
    float param_2 = abs(p.y);
    float param_3 = 0.0003000000142492353916168212890625;
    return body * (1.0 - ((0.800000011920928955078125 * drawn(param_2, param_3, rest)) * step(along, 0.699999988079071044921875)));
}

static inline __attribute__((always_inline))
float vines(thread const float2& p, thread float3& rest)
{
    float column = floor(p.x / 0.0379999987781047821044921875);
    float2 q = float2(p.x - ((column + 0.5) * 0.0379999987781047821044921875), p.y + (0.0309999994933605194091796875 * mod(column, 2.0)));
    float phase = q.y * 101.339996337890625;
    float bend = 0.007199999876320362091064453125 * sin(phase);
    float param = abs(q.x - bend) / sqrt(1.0 + ((0.5299999713897705078125 * cos(phase)) * cos(phase)));
    float param_1 = 0.000899999984540045261383056640625;
    float stem = drawn(param, param_1, rest);
    float turn = floor(q.y / 0.0309999994933605194091796875);
    float side = (mod(turn, 2.0) < 0.5) ? 1.0 : (-1.0);
    float2 at = float2((-side) * q.x, q.y - ((turn + 0.5) * 0.0309999994933605194091796875));
    float2 up = float2(at.x - 0.0035000001080334186553955078125, at.y - 0.0035000001080334186553955078125);
    float2 param_2 = float2((0.550000011920928955078125 * up.x) + (0.834999978542327880859375 * up.y), (0.834999978542327880859375 * up.x) - (0.550000011920928955078125 * up.y));
    float param_3 = 0.00980000011622905731201171875;
    float sprig = leaf(param_2, param_3, rest);
    float2 down = float2(at.x - 0.004999999888241291046142578125, at.y + 0.00850000046193599700927734375);
    float2 param_4 = float2((0.800000011920928955078125 * down.x) - (0.60000002384185791015625 * down.y), (0.60000002384185791015625 * down.x) + (0.800000011920928955078125 * down.y));
    float param_5 = 0.006599999964237213134765625;
    sprig = fast::max(sprig, leaf(param_4, param_5, rest));
    float param_6 = length(float2(at.x + 0.0130000002682209014892578125, at.y));
    float param_7 = 0.0019000000320374965667724609375;
    float berry = drawn(param_6, param_7, rest);
    return fast::max(stem, fast::max(sprig, berry));
}

static inline __attribute__((always_inline))
float dots(thread const float2& p, thread float3& rest)
{
    float2 q = p / float2(0.0130000002682209014892578125);
    float2 near = fast::min(abs(fract(q) - float2(0.5)), float2(1.0));
    float2 other = abs(fract(q + float2(0.5)) - float2(0.5));
    float param = fast::min(length(near), length(other)) * 0.0130000002682209014892578125;
    float param_1 = 0.0019000000320374965667724609375;
    return drawn(param, param_1, rest);
}

static inline __attribute__((always_inline))
float3 openWeave(thread const int& cloth, thread const float2& p, thread float3& rest)
{
    if (cloth == 23)
    {
        float2 param = p;
        return chainMail(param, rest);
    }
    if (cloth == 12)
    {
        float2 param_1 = p;
        float param_2 = 0.0130000002682209014892578125;
        float yarn = mix(0.62000000476837158203125, fans(param_1, rest), resolved(param_2, rest));
        float param_3 = 0.00179999996908009052276611328125;
        float twist = cos((p.x + p.y) * 3600.0) * resolved(param_3, rest);
        float param_4 = 0.006000000052154064178466796875;
        return float3((0.000899999984540045261383056640625 * yarn) * resolved(param_4, rest), (0.100000001490116119384765625 * twist) * yarn, yarn);
    }
    if (cloth == 13)
    {
        float2 param_5 = p;
        float param_6 = 0.00260000000707805156707763671875;
        return float3(0.0, 0.0, tulle(param_5, param_6));
    }
    if (cloth == 14)
    {
        float2 param_7 = p;
        float param_8 = 0.00850000046193599700927734375;
        float param_9 = 0.0004199999966658651828765869140625;
        return float3(0.0, 0.0, netting(param_7, param_8, param_9, rest));
    }
    if (cloth == 15)
    {
        float2 param_10 = p;
        float param_11 = 0.01899999938905239105224609375;
        float param_12 = 0.000750000006519258022308349609375;
        return float3(0.0, 0.0, netting(param_10, param_11, param_12, rest));
    }
    if (cloth == 19)
    {
        float2 param_13 = p;
        float param_14 = 0.02099999971687793731689453125;
        float cord = mix(0.449999988079071044921875, diamonds(param_13, rest), resolved(param_14, rest));
        float param_15 = 0.004999999888241291046142578125;
        return float3((0.0005000000237487256526947021484375 * cord) * resolved(param_15, rest), 0.0, cord);
    }
    float _16309;
    if (cloth == 16)
    {
        float2 param_16 = p;
        _16309 = florals(param_16, rest);
    }
    else
    {
        float _16318;
        if (cloth == 17)
        {
            float2 param_17 = p;
            _16318 = vines(param_17, rest);
        }
        else
        {
            float2 param_18 = p;
            _16318 = dots(param_18, rest);
        }
        _16309 = _16318;
    }
    float motif = _16309;
    float _16333;
    if (cloth == 16)
    {
        _16333 = 0.4799999892711639404296875;
    }
    else
    {
        _16333 = (cloth == 17) ? 0.300000011920928955078125 : 0.12999999523162841796875;
    }
    float mean = _16333;
    float param_19 = (cloth == 18) ? 0.0089999996125698089599609375 : 0.02199999988079071044921875;
    motif = mix(mean, motif, resolved(param_19, rest));
    float param_20 = 0.004999999888241291046142578125;
    float2 param_21 = p;
    float param_22 = 0.0019000000320374965667724609375;
    return float3((0.00039999998989515006542205810546875 * motif) * resolved(param_20, rest), 0.0599999986588954925537109375 * motif, fast::max(0.939999997615814208984375 * motif, tulle(param_21, param_22)));
}

static inline __attribute__((always_inline))
float softNoise(thread const float2& p)
{
    float3 param = float3(p, 7.30000019073486328125);
    return tissue(param);
}

static inline __attribute__((always_inline))
float3 knitted(thread const float2& p, thread const float& size, thread float3& rest)
{
    float2 loop = p / (float2(0.0087999999523162841796875, 0.006599999964237213134765625) * size);
    float across = abs(fract(loop.x) - 0.5) * 2.0;
    float stitch = abs(fract(loop.y + (0.62000000476837158203125 * across)) - 0.5) * 2.0;
    float yarn = sqrt(fast::max(0.0, 1.0 - (across * across)));
    float param = size * 0.006599999964237213134765625;
    float close = resolved(param, rest);
    float column = (0.7200000286102294921875 * yarn) + ((0.2800000011920928955078125 * smoothstep(0.100000001490116119384765625, 0.800000011920928955078125, stitch)) * yarn);
    return float3(((0.00120000005699694156646728515625 * size) * column) * close, close * ((0.3400000035762786865234375 * column) - 0.23999999463558197021484375), 1.0);
}

static inline __attribute__((always_inline))
float3 clothWeave(thread const int& cloth, thread const float2& p, thread float3& rest)
{
    int param = cloth;
    if (openwork(param))
    {
        int param_1 = cloth;
        float2 param_2 = p;
        return openWeave(param_1, param_2, rest);
    }
    if (cloth == 4)
    {
        float2 param_3 = p * float2(900.0, 38.0);
        float2 param_4 = (p.yx * float2(820.0, 34.0)) + float2(5.0);
        float slub = softNoise(param_3) + softNoise(param_4);
        float thread0 = cos(p.x * 3696.0) * cos(p.y * 3696.0);
        float param_5 = 0.001700000022538006305694580078125;
        float param_6 = 0.002799999900162220001220703125;
        return float3((0.00022000000171829015016555786132812 * slub) + ((7.0000001869630068540573120117188e-05 * thread0) * resolved(param_5, rest)), (0.2599999904632568359375 * slub) * resolved(param_6, rest), 1.0);
    }
    if (cloth == 9)
    {
        float2 param_7 = p;
        float param_8 = 0.4199999868869781494140625;
        return knitted(param_7, param_8, rest);
    }
    if (cloth == 10)
    {
        float2 param_9 = p;
        float param_10 = 1.0;
        return knitted(param_9, param_10, rest);
    }
    if (cloth == 11)
    {
        float2 param_11 = p;
        float param_12 = 2.2999999523162841796875;
        return knitted(param_11, param_12, rest);
    }
    if (cloth == 5)
    {
        float param_13 = 0.002199999988079071044921875;
        float twill = cos((p.x + (1.25 * p.y)) * 2900.0) * resolved(param_13, rest);
        float2 param_14 = p * float2(620.0, 21.0);
        float slub_1 = softNoise(param_14);
        float param_15 = 0.00319999991916120052337646484375;
        return float3(5.9999998484272509813308715820312e-05 * twill, (0.100000001490116119384765625 * twill) + ((0.3400000035762786865234375 * slub_1) * resolved(param_15, rest)), 1.0);
    }
    if (cloth == 2)
    {
        float param_16 = 0.00150000001303851604461669921875;
        return float3((float2(3.9999998989515006542205810546875e-05, 0.0500000007450580596923828125) * cos(p.x * 4190.0)) * resolved(param_16, rest), 1.0);
    }
    if (cloth == 20)
    {
        float2 param_17 = p * 420.0;
        float2 param_18 = p * 930.0;
        float grain_1 = abs(softNoise(param_17)) + (0.5 * abs(softNoise(param_18)));
        float2 param_19 = p * float2(38.0, 74.0);
        float crease = softNoise(param_19);
        float param_20 = 0.0024000001139938831329345703125;
        float close = resolved(param_20, rest);
        return float3(((0.0004499999922700226306915283203125 * grain_1) * close) + (0.0010999999940395355224609375 * crease), (0.23999999463558197021484375 * (grain_1 - 0.17000000178813934326171875)) * close, 1.0);
    }
    return float3(0.0, 0.0, 1.0);
}

static inline __attribute__((always_inline))
float2 weaveFolds(thread const int& cloth, thread float3& rest)
{
    if (cloth == 6)
    {
        float3 param = rest * float3(48.0, 21.0, 48.0);
        return float2(0.0, 0.300000011920928955078125 * tissue(param));
    }
    if (cloth == 21)
    {
        float3 param_1 = rest * float3(24.0, 43.0, 24.0);
        return float2(0.0007999999797903001308441162109375 * tissue(param_1), 0.0);
    }
    if (cloth == 3)
    {
        float3 param_2 = rest * float3(61.0, 27.0, 61.0);
        return float2(0.00039999998989515006542205810546875 * tissue(param_2), 0.0);
    }
    if (cloth == 8)
    {
        float3 param_3 = rest * float3(46.0, 15.0, 46.0);
        return float2(0.00069999997504055500030517578125 * tissue(param_3), 0.0);
    }
    return float2(0.0);
}

static inline __attribute__((always_inline))
float luma(thread const float3& color)
{
    return dot(color, float3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));
}

static inline __attribute__((always_inline))
void clothSurface(thread float3& base, thread float3& n, thread float& threads, thread float3& offset, constant Draw& _2672, thread float3& rest, thread float2& secondary)
{
    int cloth = material(_2672);
    bool _16824 = cloth == 0;
    bool _16833;
    if (!_16824)
    {
        _16833 = int(round(secondary.x)) == 4;
    }
    else
    {
        _16833 = _16824;
    }
    bool _16845;
    if (!_16833)
    {
        int param = cloth;
        bool _16839 = openwork(param);
        bool _16844;
        if (_16839)
        {
            _16844 = !holed(_2672, secondary);
        }
        else
        {
            _16844 = _16839;
        }
        _16845 = _16844;
    }
    else
    {
        _16845 = _16833;
    }
    if (_16845)
    {
        return;
    }
    float2 p = clothWrap(rest);
    float3 facing = abs(fast::normalize(cross(dfdx(rest), dfdy(rest)) + float3(9.9999996826552253889678874634872e-21)));
    float level0 = smoothstep(0.800000011920928955078125, 0.86000001430511474609375, facing.y);
    int param_1 = cloth;
    float2 param_2 = p;
    float3 weave = clothWeave(param_1, param_2, rest);
    if (level0 > 0.0)
    {
        int param_3 = cloth;
        float2 param_4 = rest.xz;
        weave = mix(weave, clothWeave(param_3, param_4, rest), float3(level0));
    }
    int param_5 = cloth;
    float3 _16889 = weave;
    float2 _16891 = _16889.xy + weaveFolds(param_5, rest);
    weave.x = _16891.x;
    weave.y = _16891.y;
    threads = weave.z;
    float3 param_6 = n;
    float param_7 = weave.x;
    n = dented(param_6, param_7, offset);
    base *= (1.0 + weave.y);
    if (cloth == 5)
    {
        float3 param_8 = base;
        base = mix(base, (float3(luma(param_8)) * 1.25) + float3(0.0500000007450580596923828125), float3(0.2199999988079071044921875));
    }
    if (cloth == 6)
    {
        base *= 0.800000011920928955078125;
    }
    if ((cloth >= 20) && (cloth <= 22))
    {
        base *= 0.839999973773956298828125;
    }
}

static inline __attribute__((always_inline))
float4 sheerTexel(thread const float2& at, thread const float& view, thread const float& row, thread const float& lod, texture2d<float> fabricSheet, sampler fabricSheetSmplr)
{
    float inset = exp2(lod) / 256.0;
    float2 tile = fast::clamp(at, float2(inset), float2(1.0 - inset));
    return fabricSheet.sample(fabricSheetSmplr, ((tile + float2(view, row)) * 0.5), level(lod));
}

static inline __attribute__((always_inline))
float sheerness(constant Draw& _2672)
{
    return _15348[min((clothCode(_2672) >> 5), 5)];
}

static inline __attribute__((always_inline))
void showBelow(thread float3& base, thread float3& n, thread const float3& v, thread float3& offset, constant Draw& _2672, thread float3& rest, thread float2& secondary, texture2d<float> fabricSheet, sampler fabricSheetSmplr)
{
    bool skin = _2672.surface == 1;
    bool _18291;
    if (skin)
    {
        bool _18282 = rest.y < 0.579999983310699462890625;
        bool _18290;
        if (!_18282)
        {
            _18290 = rest.y > 1.4700000286102294921875;
        }
        else
        {
            _18290 = _18282;
        }
        _18291 = _18290;
    }
    else
    {
        _18291 = skin;
    }
    if (_18291)
    {
        return;
    }
    float2 at = float2((rest.x / 0.88999998569488525390625) + 0.5, (rest.y - 0.579999983310699462890625) / 0.88999998569488525390625);
    float lod = fast::max(0.0, log2(256.0 * fast::max(length(dfdx(at)), length(dfdy(at)))));
    float2 param = at;
    float param_1 = 0.0;
    float param_2 = 0.0;
    float param_3 = lod;
    float4 front = sheerTexel(param, param_1, param_2, param_3, fabricSheet, fabricSheetSmplr);
    float2 param_4 = at;
    float param_5 = 1.0;
    float param_6 = 0.0;
    float param_7 = lod;
    float4 back = sheerTexel(param_4, param_5, param_6, param_7, fabricSheet, fabricSheetSmplr);
    float calm = fast::max(lod, 3.0);
    float2 param_8 = at;
    float param_9 = 0.0;
    float param_10 = 0.0;
    float param_11 = calm;
    float2 param_12 = at;
    float param_13 = 1.0;
    float param_14 = 0.0;
    float param_15 = calm;
    float2 depth = (float2(sheerTexel(param_8, param_9, param_10, param_11, fabricSheet, fabricSheetSmplr).z, sheerTexel(param_12, param_13, param_14, param_15, fabricSheet, fabricSheetSmplr).z) * 0.3499999940395355224609375) + float2(-0.100000001490116119384765625);
    float2 gaps = abs(float2(-rest.z, rest.z) - depth);
    float side = smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, gaps.x / fast::max(gaps.x + gaps.y, 9.9999997473787516355514526367188e-05));
    if (skin)
    {
        float cover = smoothstep(0.3499999940395355224609375, 0.64999997615814208984375, mix(front.x, back.x, side));
        float2 param_16 = at;
        float param_17 = 0.0;
        float param_18 = 1.0;
        float param_19 = lod;
        float2 param_20 = at;
        float param_21 = 1.0;
        float param_22 = 1.0;
        float param_23 = lod;
        float3 dye = mix(sheerTexel(param_16, param_17, param_18, param_19, fabricSheet, fabricSheetSmplr), sheerTexel(param_20, param_21, param_22, param_23, fabricSheet, fabricSheetSmplr), float4(side)).xyz;
        base = mix(base, dye, float3(cover));
        return;
    }
    if (clothCode(_2672) >= 192)
    {
        if (mix(front.w, back.w, side) < 0.5)
        {
            discard_fragment();
        }
        return;
    }
    float flank = (4.0 * side) * (1.0 - side);
    float gap = fast::min(gaps.x, gaps.y) * (1.0 - (0.60000002384185791015625 * flank));
    float soft = fast::max(lod, fast::clamp(log2(1.0 + (130.0 * gap)), 0.0, 3.0) + (2.0 * flank));
    float2 param_24 = at;
    float param_25 = 0.0;
    float param_26 = 1.0;
    float param_27 = soft;
    float2 param_28 = at;
    float param_29 = 1.0;
    float param_30 = 1.0;
    float param_31 = soft;
    float4 below = mix(sheerTexel(param_24, param_25, param_26, param_27, fabricSheet, fabricSheetSmplr), sheerTexel(param_28, param_29, param_30, param_31, fabricSheet, fabricSheetSmplr), float4(side));
    float touch = exp((-gap) / 0.01600000075995922088623046875);
    float facing = fast::clamp(dot(n, v), 0.0, 1.0);
    float seam = trimmed(secondary) ? 0.3499999940395355224609375 : 1.0;
    float open = ((sheerness(_2672) * seam) * mix(0.300000011920928955078125, 1.0, touch)) * smoothstep(0.0, 0.75, facing);
    base = mix(base, base * below.xyz, float3(open));
    float relief = mix(front.y, back.y, side);
    float3 param_32 = n;
    float param_33 = (((0.00200000009499490261077880859375 * relief) * touch) * seam) * (1.0 - flank);
    n = dented(param_32, param_33, offset);
}

static inline __attribute__((always_inline))
float openStitches(thread float3& base, thread float& threads, constant Draw& _2672)
{
    int cloth = material(_2672);
    bool _18232 = cloth == 12;
    bool _18241;
    if (!_18232)
    {
        _18241 = (cloth >= 16) && (cloth <= 19);
    }
    else
    {
        _18241 = _18232;
    }
    bool gauze = _18241;
    float open = (((1.0 - _2672.lodBacking) * sheerness(_2672)) / 0.800000011920928955078125) * (gauze ? 0.7200000286102294921875 : 1.0);
    float cover = mix(1.0, threads, open);
    if (cover <= 0.0)
    {
        discard_fragment();
    }
    base *= mix(0.4199999868869781494140625, 1.0, mix(threads / cover, 1.0, _2672.lodBacking));
    return cover;
}

static inline __attribute__((always_inline))
bool sheer(constant Draw& _2672)
{
    return clothCode(_2672) > 31;
}

static inline __attribute__((always_inline))
float layerAt(thread const float& height)
{
    float fine = 29.25;
    float gap = 3.75;
    return ((fast::min(height, fine) / 1.5) + fast::clamp((height - fine) / gap, 0.0, 1.0)) + (fast::max((height - fine) - gap, 0.0) / 6.0);
}

static inline __attribute__((always_inline))
float2 surroundings(thread const float3& n, constant Frame& _1088, thread float3& position, texture3d<float> skyVolume, sampler skyVolumeSmplr)
{
    if (_1088.skylight.w == 0.0)
    {
        return float2(1.0, 0.0);
    }
    float3 place = (position - _1088.skylight.xyz) + (n * 1.2000000476837158203125);
    float param = place.y;
    float layer = layerAt(param);
    float2 q = place.xz / float2(144.0);
    float2 border = fast::min(q, float2(1.0) - q) * 8.0;
    float inside = fast::clamp(fast::min(fast::min(border.x, border.y), fast::min(layer / 2.0, (36.0 - layer) / 3.0)), 0.0, 1.0);
    return mix(float2(1.0, 0.0), skyVolume.sample(skyVolumeSmplr, float3(q, layer / 36.0)).xy, float2(inside));
}

static inline __attribute__((always_inline))
float3 ambientLight(thread const float3& n, thread const float& open, constant Frame& _1088, thread float3& sunLight, thread float3& domeLight, thread float3& airLight)
{
    float3 ground = mix(float3(0.23000000417232513427734375, 0.20000000298023223876953125, 0.1599999964237213134765625), float3(0.62000000476837158203125, 0.660000026226043701171875, 0.7200000286102294921875), float3(0.89999997615814208984375 * _1088.snow)) * (domeLight + ((sunLight * 0.550000011920928955078125) * fast::max(_1088.sun[1u], 0.0)));
    float3 outside = mix(ground, domeLight, float3(0.5 + (0.5 * n.y)));
    float2 side = fast::normalize(float2(_1088.sun[0], _1088.sun[2]) + float2(9.9999997473787516355514526367188e-05));
    outside += (((sunLight * 0.0599999986588954925537109375) + (airLight * 0.07999999821186065673828125)) * fast::max(dot(n.xz, side), 0.0));
    float3 indoor = (((domeLight * 0.4600000083446502685546875) - (flashLight(_1088) * 0.4000000059604644775390625)) + (sunLight * 0.0949999988079071044921875)) * (0.86000001430511474609375 + (0.14000000059604644775390625 * n.y));
    return mix(indoor, outside, float3(open));
}

static inline __attribute__((always_inline))
float4 inLayer(thread const int& i, thread const float3& n, constant Frame& _1088, thread float3& offset)
{
    if (_1088.cascade[i].w == 0.0)
    {
        return float4(0.0);
    }
    float3 q = (_1088.shadowMatrix[i] * float4(offset + ((n * _1088.cascade[i].x) * 1.5), 1.0)).xyz;
    q.z -= ((_1088.cascade[i].x * 0.699999988079071044921875) / _1088.cascade[i].z);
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
float2 softEdge(thread const spvUnsafeArray<float4, 3>& at, thread float4& weather, constant Frame& _1088, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr)
{
    float wide = _1088.penumbra * (1.0 + (1.5 * fast::max(weather.z, 0.5 * weather.x)));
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
            float2 look = _2145[j] * 8.0;
            float2 param = at[i].xy + (look * _1088.cascade[i].y);
            float2 _2169 = renderUV(param);
            float3 _2174 = float3(_2169, float(i));
            float depth = shadowDepth.sample(shadowDepthSmplr, _2174.xy, uint(rint(_2174.z)), level(0.0)).x;
            float away = (at[i].z - depth) * _1088.cascade[i].z;
            float counts = fast::clamp((((0.5 * wide) * away) / (length(look) * _1088.cascade[i].x)) - 1.0, 0.0, 1.0);
            found += counts;
            nearness += (counts / fast::max(away, 0.00999999977648258209228515625));
            bool _2211 = away > 0.0;
            bool _2222;
            if (_2211)
            {
                _2222 = (wide * away) < (8.0 * _1088.cascade[i].x);
            }
            else
            {
                _2222 = _2211;
            }
            if (_2222)
            {
                blocked++;
            }
        }
    }
    float2 _2233;
    if (found == 0.0)
    {
        _2233 = float2(0.0);
    }
    else
    {
        _2233 = float2((wide * found) / nearness, fast::min(2.0 * found, 1.0));
    }
    return _2233;
}

static inline __attribute__((always_inline))
float tent(thread float3& q, thread const float& layer, thread const float& texel, texture2d_array<float> shadowMap, sampler shadowMapSmplr)
{
    float2 param = q.xy;
    float2 _1823 = renderUV(param);
    q.x = _1823.x;
    q.y = _1823.y;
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
        float4 _1953 = float4(x.x, y[j], layer, q.z);
        float4 _1965 = float4(x.y, y[j], layer, q.z);
        float4 _1977 = float4(x.z, y[j], layer, q.z);
        float3 row = float3(spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _1953.xy, uint(rint(_1953.z)), _1953.w), spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _1965.xy, uint(rint(_1965.z)), _1965.w), spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _1977.xy, uint(rint(_1977.z)), _1977.w));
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
            int _2278 = spvSMod(j + white, 2);
            for (int i = _2278; i < side; i += 2)
            {
                float2 at = (((float2(float(i), float(j)) + float2(0.5)) / float2(float(side))) * 2.0) - float2(1.0);
                float2 weight = float2(1.0) - (at * at);
                float share = weight.x * weight.y;
                float2 param = q.xy + (at * ((0.5 * width) * texel));
                float2 _2326 = renderUV(param);
                float4 _2332 = float4(_2326, layer, q.z);
                sum += (share * spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _2332.xy, uint(rint(_2332.z)), _2332.w));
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
float2 cloudsAlong(thread const float3& ray, thread const float2& from, constant Frame& _1088)
{
    float2 param = from;
    float param_1 = _1088.time;
    return (ray.xz * (1.5499999523162841796875 / (ray.y + 0.100000001490116119384765625))) + cloudDrift(param, param_1);
}

static inline __attribute__((always_inline))
float cloudBody(thread const float2& p, thread const float& level0, thread float2& drift, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float bank = noiseMap.sample(noiseMapSmplr, (p * 0.046999998390674591064453125), level(0.0)).x;
    drift = p + float2(0.550000011920928955078125 * (bank - 0.5));
    float heap = noiseMap.sample(noiseMapSmplr, ((drift * 0.1019999980926513671875) + float2(0.310000002384185791015625)), level(level0)).x;
    float billow = abs((2.0 * noiseMap.sample(noiseMapSmplr, ((drift * 0.09399999678134918212890625) - float2(0.17000000178813934326171875)), level(level0)).w) - 1.0);
    return ((0.5 * bank) + (0.3400000035762786865234375 * heap)) + (0.17000000178813934326171875 * billow);
}

static inline __attribute__((always_inline))
float cloudAt(thread const float2& p, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float2 param = p;
    float param_1 = 0.0;
    float2 param_2;
    float _1711 = cloudBody(param, param_1, param_2, noiseMap, noiseMapSmplr);
    float2 drift = param_2;
    float body = _1711;
    return body + (0.100000001490116119384765625 * noiseMap.sample(noiseMapSmplr, ((drift * 0.38999998569488525390625) + float2(0.62999999523162841796875))).w);
}

static inline __attribute__((always_inline))
float cloudLight(thread float4& weather, constant Frame& _1088, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position)
{
    float open = 1.0 - smoothstep(0.550000011920928955078125, 1.0, weather.x);
    bool _1773 = (_1088.cloudShade * open) <= 0.0;
    bool _1782;
    if (!_1773)
    {
        _1782 = _1088.sun[1u] <= 0.0199999995529651641845703125;
    }
    else
    {
        _1782 = _1773;
    }
    if (_1782)
    {
        return 1.0;
    }
    float edge = cloudEdge(weather);
    float3 param = float3(_1088.sun);
    float2 param_1 = position.xz;
    float2 param_2 = cloudsAlong(param, param_1, _1088);
    float cover = smoothstep(edge - 0.0599999986588954925537109375, edge + 0.070000000298023223876953125, cloudAt(param_2, noiseMap, noiseMapSmplr));
    return 1.0 - (((_1088.cloudShade * open) * smoothstep(0.0199999995529651641845703125, 0.1500000059604644775390625, _1088.sun[1u])) * cover);
}

static inline __attribute__((always_inline))
float sunlight(thread const float3& n, thread float4& weather, constant Frame& _1088, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, texture2d_array<float> shadowMap, sampler shadowMapSmplr, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr)
{
    int param = 0;
    float3 param_1 = n;
    int param_2 = 1;
    float3 param_3 = n;
    int param_4 = 2;
    float3 param_5 = n;
    spvUnsafeArray<float4, 3> _2374 = spvUnsafeArray<float4, 3>({ inLayer(param, param_1, _1088, offset), inLayer(param_2, param_3, _1088, offset), inLayer(param_4, param_5, _1088, offset) });
    spvUnsafeArray<float4, 3> at = _2374;
    bool _2378 = _1088.penumbra > 0.0;
    bool _2387;
    if (_2378)
    {
        _2387 = dot(n, float3(_1088.sun)) > (-0.3499999940395355224609375);
    }
    else
    {
        _2387 = _2378;
    }
    float2 _2388;
    if (_2387)
    {
        spvUnsafeArray<float4, 3> param_6 = at;
        _2388 = softEdge(param_6, weather, _1088, shadowDepth, shadowDepthSmplr);
    }
    else
    {
        _2388 = float2(0.0);
    }
    float2 edge = _2388;
    float light = 0.0;
    float open = 1.0;
    float _2457;
    for (int i = 0; (i < 3) && (open > 0.0040000001899898052215576171875); i++)
    {
        float width = edge.x / fast::max(_1088.cascade[i].x, 9.9999997473787516355514526367188e-05);
        float share = open * at[i].w;
        bool _2424 = i < 2;
        bool _2432;
        if (_2424)
        {
            _2432 = at[i + 1].w > 0.0;
        }
        else
        {
            _2432 = _2424;
        }
        if (_2432)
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
            float param_9 = _1088.cascade[i].y;
            float _2472 = tent(param_7, param_8, param_9, shadowMap, shadowMapSmplr);
            _2457 = _2472;
        }
        else
        {
            _2457 = 0.0;
        }
        float hit = _2457;
        if (soft > 0.0)
        {
            float3 param_10 = at[i].xyz;
            float param_11 = float(i);
            float param_12 = _1088.cascade[i].y;
            float param_13 = fast::min(width, 16.0);
            hit = mix(hit, soften(param_10, param_11, param_12, param_13, shadowMap, shadowMapSmplr), soft);
        }
        light += (share * hit);
        open -= share;
    }
    return (light + open) * cloudLight(weather, _1088, noiseMap, noiseMapSmplr, position);
}

static inline __attribute__((always_inline))
bool submerged(constant Frame& _1088)
{
    return _1088.fogDistance < 0.0;
}

static inline __attribute__((always_inline))
float curtainDensity(constant Frame& _1088)
{
    return mix(0.001550000044517219066619873046875, 0.0062000001780688762664794921875, cold(_1088));
}

static inline __attribute__((always_inline))
float airDensity(thread const float4& sky, constant Frame& _1088)
{
    float _5824;
    if (_1088.fogDistance > 0.0)
    {
        _5824 = _1088.fogDistance;
    }
    else
    {
        _5824 = 3140.0;
    }
    float reach = _5824;
    return (((0.0003600000054575502872467041015625 * (3140.0 / reach)) * (1.0 + (0.699999988079071044921875 * _1088.duskGlow.w))) + (curtainDensity(_1088) * sky.y)) + (((0.02099999971687793731689453125 * sky.z) * sky.z) * sky.z);
}

static inline __attribute__((always_inline))
float2 crossedFronts(thread const float3& ray, thread const float& reach, constant Frame& _1088)
{
    float2 sum = float2(0.0);
    float level0 = fast::max(length(ray.xz), 0.001000000047497451305389404296875);
    float2 ahead = ray.xz / float2(level0);
    float2 roof = float2(1290.0 / (fast::max(ray.y, 0.0) + 0.100000001490116119384765625), 1000000.0);
    float2 floors = float2(0.0);
    if (ray.y > 0.0)
    {
        roof.y = (fast::max(150.0 - _1088.eye[1u], 0.0) / ray.y) * level0;
    }
    else
    {
        floors.y = (fast::max(_1088.eye[1u] - 150.0, 0.0) / fast::max(-ray.y, 9.9999997473787516355514526367188e-05)) * level0;
    }
    float2 last = fast::min(roof, float2(reach * level0));
    for (int i = 0; i < _1088.frontCount; i++)
    {
        float4 spot = _1088.front[3 * i];
        float2 from = (float2(_1088.eye[0], _1088.eye[2]) - spot.xy) / float2(spot.z);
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
        float2 share = _1088.front[(3 * i) + 2].yz;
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
float3 rainbowLight(thread const float3& ray, thread const float& rain, constant Frame& _1088)
{
    if (_1088.rainbow <= 0.0)
    {
        return float3(0.0);
    }
    float away = degrees(acos(fast::clamp(-dot(ray, _1088.skySun.xyz), -1.0, 1.0)));
    if (away > 57.0)
    {
        return float3(0.0);
    }
    float param = (away - 40.59999847412109375) / 1.7999999523162841796875;
    float3 first = bowColors(param) + float3(0.1599999964237213134765625 * (1.0 - smoothstep(39.0, 42.0, away)));
    float param_1 = (53.40000152587890625 - away) / 3.0;
    float3 second = bowColors(param_1) * smoothstep(1.2000000476837158203125, 3.599999904632568359375, rain);
    float param_2 = fast::max(_1088.skySun.y, 0.0);
    return (throughAir(param_2, _1088) * (0.100000001490116119384765625 * _1088.rainbow)) * (first + (second * 0.2599999904632568359375));
}

static inline __attribute__((always_inline))
float veilAlong(thread const float3& ray, thread const float& distanceToEye, constant Frame& _1088, thread float& veil, thread float3& veilLight)
{
    if (_1088.frontCount == 0)
    {
        return 0.0;
    }
    float3 param = ray;
    float param_1 = distanceToEye;
    float2 thick = crossedFronts(param, param_1, _1088) * mix(float2(0.00340000004507601261138916015625, 0.006000000052154064178466796875), float2(curtainDensity(_1088), 0.02099999971687793731689453125), _1088.weatherHere.yz);
    float sum = thick.x + thick.y;
    if (sum < 9.9999997473787516355514526367188e-05)
    {
        return 0.0;
    }
    veilLight = (greyColor(_1088) * ((mix(mix(0.4600000083446502685546875, 0.75, _1088.weatherHere.y), 1.0, cold(_1088)) * thick.x) + (mix(1.4500000476837158203125, 1.10000002384185791015625, _1088.weatherHere.z) * thick.y))) / float3(sum);
    float3 param_2 = ray;
    float param_3 = thick.x;
    veilLight += ((rainbowLight(param_2, param_3, _1088) * thick.x) / float3(sum));
    veil = 1.0 - exp(-sum);
    return sum;
}

static inline __attribute__((always_inline))
float3 hazeAt(thread const float& distanceToEye, constant Frame& _1088, thread float& veil, thread float3& veilLight, thread float3& position)
{
    if (submerged(_1088))
    {
        float d = distanceToEye / (-_1088.fogDistance);
        float3 transmission = exp(float3(-3.900000095367431640625, -1.5, -1.17999994754791259765625) * d);
        return float3(1.0) - (transmission * (1.0 - smoothstep(0.37999999523162841796875, 1.0, d)));
    }
    float fog = _1088.baseWeather.z;
    float _5965;
    if (_1088.fogDistance > 0.0)
    {
        _5965 = _1088.fogDistance;
    }
    else
    {
        _5965 = 3140.0;
    }
    float reach = _5965;
    float4 param = _1088.baseWeather;
    float density = airDensity(param, _1088);
    float2 ends = fast::max(float2(position.y, _1088.eye[1u]), float2(0.0));
    float2 low = exp(ends * (-0.006000000052154064178466796875));
    float layer = ((low.x + low.y) + (4.0 * sqrt(low.x * low.y))) / 6.0;
    density *= mix(1.0, fast::max(0.4199999868869781494140625, layer), fog);
    float3 scatter = mix(float3(0.7200000286102294921875, 1.0, 1.41999995708465576171875), float3(1.0), float3(fast::clamp(fog + _1088.baseWeather.y, 0.0, 1.0)));
    float way = fast::max(0.0, distanceToEye - 3.0);
    float3 param_1 = fast::normalize(position - float3(_1088.eye));
    float param_2 = way;
    float _6034 = veilAlong(param_1, param_2, _1088, veil, veilLight);
    float curtain = _6034;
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
float3 flashGlow(thread const float3& ray, constant Frame& _1088)
{
    if (_1088.storm.z <= 0.0)
    {
        return float3(0.0);
    }
    float3 strike = fast::normalize(float3(_1088.storm.x - _1088.eye[0u], 420.0, _1088.storm.y - _1088.eye[2u]));
    float toward = fast::max(dot(ray, strike), 0.0);
    return flashLight(_1088) * ((0.300000011920928955078125 + ((0.449999988079071044921875 * toward) * toward)) + (1.60000002384185791015625 * powr(toward, 14.0)));
}

static inline __attribute__((always_inline))
float3 airColor(thread const float3& ray, thread float4& weather, constant Frame& _1088, thread float& veil, thread float3& veilLight, thread float3& sunLight, thread float3& airLight, thread float3& emberLight)
{
    if (submerged(_1088))
    {
        float sky = smoothstep(-0.75, 0.949999988079071044921875, ray.y);
        float light = mix(0.0949999988079071044921875, 1.0, daylight(_1088)) * (1.0 - (0.36000001430511474609375 * weather.y));
        float depth = fast::max(0.0, (-_1088.eye[1u]) - 3.0);
        return (mix(float3(0.008000000379979610443115234375, 0.06800000369548797607421875, 0.10999999940395355224609375), float3(0.032999999821186065673828125, 0.319999992847442626953125, 0.3499999940395355224609375), float3(sky)) * light) * exp((-0.078000001609325408935546875) * depth);
    }
    float toward = fast::max(dot(ray, _1088.skySun.xyz), 0.0);
    float glow = (0.054999999701976776123046875 * powr(toward, 5.0)) + (0.12999999523162841796875 * powr(toward, 40.0));
    float param = toward;
    float3 low = ((sunLight * glow) * daylight(_1088)) + embers(param, emberLight);
    float3 param_1 = ray;
    return mix(airLight + low, veilLight, float3(veil)) + flashGlow(param_1, _1088);
}

static inline __attribute__((always_inline))
float3 mannequin(thread const float3& canvas, thread const float3& n, thread const float3& view, thread float4& weather, constant Frame& _1088, thread float& veil, thread float3& veilLight, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, texture2d_array<float> shadowMap, sampler shadowMapSmplr, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr, constant Draw& _2672, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& emberLight, texture3d<float> skyVolume, sampler skyVolumeSmplr)
{
    float3 fill = mix(float3(0.4699999988079071044921875, 0.660000026226043701171875, 0.699999988079071044921875), float3(0.89999997615814208984375, 0.88999998569488525390625, 0.790000021457672119140625), float3(_2672.colDiffuse.y));
    float d = dot(n, fast::normalize(float3(-0.5299999713897705078125, 0.800000011920928955078125, 0.319999992847442626953125) + (view * 0.579999983310699462890625)));
    float band = (0.62000000476837158203125 + (0.20999999344348907470703125 * smoothstep(-0.14000000059604644775390625, -0.100000001490116119384765625, d))) + (0.17000000178813934326171875 * smoothstep(0.4699999988079071044921875, 0.5099999904632568359375, d));
    float3 color = mix(float3(0.12999999523162841796875, 0.20000000298023223876953125, 0.23999999463558197021484375), (fill * canvas) * band, float3(smoothstep(0.100000001490116119384765625, 0.1599999964237213134765625, dot(n, view))));
    if (_1088.pass >= 2)
    {
        return color;
    }
    float3 param = float3(0.0);
    float3 param_1 = n;
    float param_2 = surroundings(param, _1088, position, skyVolume, skyVolumeSmplr).x;
    float3 param_3 = n;
    float3 light = ambientLight(param_1, param_2, _1088, sunLight, domeLight, airLight) + (sunLight * sunlight(param_3, weather, _1088, offset, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr));
    float param_4 = length(offset);
    float3 _19451 = hazeAt(param_4, _1088, veil, veilLight, position);
    float3 haze = _19451;
    float3 param_5 = light;
    float3 param_6 = -view;
    float3 param_7 = airColor(param_6, weather, _1088, veil, veilLight, sunLight, airLight, emberLight);
    return mix(color * fast::min(tone(param_5), float3(1.0499999523162841796875)), display(param_7), haze);
}

static inline __attribute__((always_inline))
float lightCover(thread const float3& shown, thread const float& cover, thread const float& behind)
{
    float3 param = shown;
    float front = luma(param);
    float3 tones = float3(behind, front, mix(behind, front, cover));
    float3 light = -log(float3(1.0) - fast::min(tones * tones, float3(0.995999991893768310546875)));
    float span = light.y - light.x;
    float _5165;
    if (abs(span) < 0.00200000009499490261077880859375)
    {
        _5165 = cover;
    }
    else
    {
        _5165 = fast::clamp((light.z - light.x) / span, 0.0, 1.0);
    }
    return _5165;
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
float4 developed(thread const float3& shown, thread float& cover, thread const float3& air, constant Frame& _1088)
{
    if (_1088.linearTarget == 0.0)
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
float studioShadow(thread const float3& n, thread const float3& key, constant Frame& _1088, thread float3& offset, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr)
{
    float3 shadow = (_1088.shadowMatrix[0] * float4(offset, 1.0)).xyz;
    bool _18538 = _1088.pass != 3;
    bool _18550;
    if (!_18538)
    {
        _18550 = any(abs(shadow.xy - float2(0.5)) > float2(0.4900000095367431640625));
    }
    else
    {
        _18550 = _18538;
    }
    if (_18550)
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
        float2 _18589 = renderUV(param);
        float3 _18592 = float3(_18589, 0.0);
        float depth = shadowDepth.sample(shadowDepthSmplr, _18592.xy, uint(rint(_18592.z))).x;
        result += smoothstep(0.0, 0.001850000000558793544769287109375, (shadow.z - bias0) - depth);
        delta = float2x2(float2(-0.737370014190673828125, 0.67549002170562744140625), float2(-0.67549002170562744140625, -0.737370014190673828125)) * delta;
    }
    return result / 24.0;
}

static inline __attribute__((always_inline))
float3 besideShade(thread const float& share, constant Frame& _1088, thread float& stockingCover, constant Draw& _2672)
{
    bool _2614 = _1088.skinDepth == 0.0;
    bool _2620;
    if (!_2614)
    {
        _2620 = !skinSurface(stockingCover, _2672);
    }
    else
    {
        _2620 = _2614;
    }
    if (_2620)
    {
        return float3(share);
    }
    return float3(share) + ((float3(0.550000011920928955078125, 0.1599999964237213134765625, 0.0500000007450580596923828125) * share) * (1.0 - share));
}

static inline __attribute__((always_inline))
float pores(thread float3& rest)
{
    float close = 1.0 - smoothstep(0.00069999997504055500030517578125, 0.00200000009499490261077880859375, length(fwidth(rest)));
    float _3996;
    if (close > 0.0)
    {
        float3 param = rest * 955.0;
        _3996 = tissue(param) * close;
    }
    else
    {
        _3996 = 0.0;
    }
    return _3996;
}

static inline __attribute__((always_inline))
float3 received(thread const float3& n, thread const float3& l, constant Frame& _1088, thread float3& softness, thread float& stockingCover, constant Draw& _2672)
{
    float facing = dot(n, l);
    if (!skinSurface(stockingCover, _2672))
    {
        return float3(fast::max(facing, 0.0));
    }
    if (_1088.skinDepth == 0.0)
    {
        float3 wrap = float3(0.560000002384185791015625, 0.3300000131130218505859375, 0.2599999904632568359375);
        return fast::max((float3(facing) + wrap) / (float3(1.0) + wrap), float3(0.0));
    }
    float soft = (facing + 0.20000000298023223876953125) / 1.2000000476837158203125;
    return (float3(soft) + sqrt(float3(soft * soft) + (softness * softness))) * 0.5;
}

static inline __attribute__((always_inline))
float3 skinLight(thread float3& base, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& pore, constant Frame& _1088, thread float3& softness, thread float& stockingCover, constant Draw& _2672, thread float2& secondary, thread float4& tint)
{
    float nl = dot(n, l);
    float3 param = n;
    float3 param_1 = l;
    float3 diffuse = received(param, param_1, _1088, softness, stockingCover, _2672);
    if (_1088.skinDepth == 0.0)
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
    specular *= (smoothstep(-0.1500000059604644775390625, 0.4600000083446502685546875, nl) * (1.0 - (beard(_2672, tint) * 0.699999988079071044921875)));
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
float shoeGloss(thread const float3& n, thread const float3& v, thread const float3& l, constant Draw& _2672, thread float2& secondary)
{
    int role = int(round(secondary.x));
    float cut = _2672.detail.w;
    bool harness = (cut >= 301.0) && (cut <= 304.0);
    bool _11567 = (role == 4) || (role == 9);
    bool _11575;
    if (!_11567)
    {
        _11575 = harness && (role == 1);
    }
    else
    {
        _11575 = _11567;
    }
    bool metal = _11575;
    bool boot = (((((cut == 59.0) || (cut == 61.0)) || (cut == 64.0)) || (cut == 65.0)) || (cut == 67.0)) || (cut == 148.0);
    bool _11603 = (cut >= 68.0) && (cut <= 82.0);
    bool _11614;
    if (!_11603)
    {
        _11614 = (cut >= 116.0) && (cut <= 121.0);
    }
    else
    {
        _11614 = _11603;
    }
    bool _11617 = _11614 || (cut == 128.0);
    bool _11628;
    if (!_11617)
    {
        _11628 = (cut >= 165.0) && (cut <= 172.0);
    }
    else
    {
        _11628 = _11617;
    }
    bool dress = _11628;
    bool _11634 = (role < 2) || (role == 8);
    bool _11669;
    if (_11634)
    {
        bool _11639 = boot || dress;
        bool _11647;
        if (!_11639)
        {
            _11647 = harness && (cut != 304.0);
        }
        else
        {
            _11647 = _11639;
        }
        bool _11656;
        if (!_11647)
        {
            _11656 = (cut >= 9.0) && (cut <= 12.0);
        }
        else
        {
            _11656 = _11647;
        }
        bool _11659 = _11656 || (cut == 17.0);
        bool _11668;
        if (!_11659)
        {
            _11668 = (cut >= 27.0) && (cut <= 29.0);
        }
        else
        {
            _11668 = _11659;
        }
        _11669 = _11668;
    }
    else
    {
        _11669 = _11634;
    }
    bool polished = _11669;
    if ((!metal) && (!polished))
    {
        return 0.0;
    }
    float light = fast::clamp(dot(n, l) * 4.0, 0.0, 1.0);
    float reflection = fast::max(dot(n, fast::normalize(l + v)), 0.0);
    bool _11697 = (cut == 168.0) && (role == 0);
    bool _11706;
    if (!_11697)
    {
        _11706 = (cut == 302.0) && (!metal);
    }
    else
    {
        _11706 = _11697;
    }
    if (_11706)
    {
        return (light * 0.4600000083446502685546875) * powr(reflection, 65.0);
    }
    if ((cut == 303.0) && (!metal))
    {
        return (light * 0.3400000035762786865234375) * powr(reflection, 24.0);
    }
    return (light * (metal ? 0.63999998569488525390625 : 0.2199999988079071044921875)) * powr(reflection, metal ? 76.0 : 38.0);
}

static inline __attribute__((always_inline))
float4 optics(constant Draw& _2672)
{
    return _15377[material(_2672)];
}

static inline __attribute__((always_inline))
float3 clothShine(thread const float3& base, thread const float3& n, thread const float3& v, thread const float3& l, thread float& threads, thread float3& offset, constant Draw& _2672, thread float3& rest)
{
    float4 look = optics(_2672);
    if (look.x == 0.0)
    {
        return float3(0.0);
    }
    int cloth = material(_2672);
    float3 h = fast::normalize(l + v);
    float facing = fast::max(dot(n, h), 0.0);
    float spot = powr(facing, look.y);
    if ((cloth == 7) || (cloth == 8))
    {
        float3 weft = (dfdy(offset) * dfdx(rest.y)) - (dfdx(offset) * dfdy(rest.y));
        float3 across = weft - (n * dot(n, weft));
        float slope = dot(h, across);
        float band = exp((((-30.0) * slope) * slope) / fast::max(dot(across, across), 1.0000000458137049657431332655433e-18));
        spot = (0.449999988079071044921875 * spot) + ((0.85000002384185791015625 * powr(facing, 5.0)) * band);
    }
    if ((cloth == 21) || (cloth == 22))
    {
        spot += (0.100000001490116119384765625 * powr(facing, 14.0));
    }
    float3 _17037;
    if (((cloth == 7) || (cloth == 8)) || (cloth == 23))
    {
        _17037 = mix(float3(1.0), base, float3(0.449999988079071044921875));
    }
    else
    {
        _17037 = float3(0.959999978542327880859375, 0.980000019073486328125, 1.0);
    }
    float3 hue = _17037;
    return hue * (((look.x * threads) * spot) * smoothstep(-0.0500000007450580596923828125, 0.25, dot(n, l)));
}

static inline __attribute__((always_inline))
float3 fuzz(thread const float3& base, thread const float3& n, thread const float3& v, thread float& wetness, constant Draw& _2672)
{
    float edge = 1.0 - fast::clamp(dot(n, v), 0.0, 1.0);
    float3 param = base;
    return mix(float3(luma(param)), base, float3(0.60000002384185791015625)) * (((((0.550000011920928955078125 * optics(_2672).w) * (1.0 - wetness)) * edge) * edge) * edge);
}

static inline __attribute__((always_inline))
float clothMirror(thread const float3& n, thread const float3& v, thread float& threads, constant Draw& _2672)
{
    float edge = 1.0 - fast::clamp(dot(n, v), 0.0, 1.0);
    return (threads * optics(_2672).z) * (0.119999997317790985107421875 + (((0.87999999523162841796875 * edge) * edge) * edge));
}

static inline __attribute__((always_inline))
float3 studioMirror(thread const float3& n, thread const float3& v)
{
    float3 ray = reflect(-v, n);
    float left = smoothstep(0.62000000476837158203125, 0.980000019073486328125, dot(ray, float3(0.72260606288909912109375, 0.3010858595371246337890625, -0.6222441196441650390625)));
    float right = smoothstep(0.699999988079071044921875, 0.9900000095367431640625, dot(ray, float3(-0.9630868434906005859375, 0.240771710872650146484375, 0.1203858554363250732421875)));
    float3 room = mix(float3(0.100000001490116119384765625, 0.12999999523162841796875, 0.1500000059604644775390625), float3(0.4199999868869781494140625, 0.5, 0.550000011920928955078125), float3(smoothstep(-0.5, 0.89999997615814208984375, ray.y)));
    return (room + float3((1.2000000476837158203125 * left) * left)) + float3((1.39999997615814208984375 * right) * right);
}

static inline __attribute__((always_inline))
float leatherGloss(thread const float3& n, thread const float3& v, thread const float3& l, thread float2& secondary)
{
    float light = fast::clamp(dot(n, l) * 4.0, 0.0, 1.0);
    float reflection = fast::max(dot(n, fast::normalize(l + v)), 0.0);
    if (int(round(secondary.x)) == 4)
    {
        return (light * 0.7200000286102294921875) * powr(reflection, 64.0);
    }
    return light * ((0.17000000178813934326171875 * powr(reflection, 46.0)) + (0.1500000059604644775390625 * powr(reflection, 9.0)));
}

static inline __attribute__((always_inline))
float3 hairSheen(thread const float3& base, thread const float3& n, thread const float3& v, thread const float3& l, thread float& hairDepth, constant Draw& _2672, thread float2& secondary, thread float3& fiber)
{
    float3 h = fast::normalize(v + l);
    float3 t = fast::normalize(fiber + float3(9.9999997473787516355514526367188e-06));
    float shift = dot(base, float3(0.3300000131130218505859375));
    float primary = dot(fast::normalize(t + (n * (0.07999999821186065673828125 + (0.119999997317790985107421875 * shift)))), h);
    float alternate = dot(fast::normalize(t - (n * 0.2599999904632568359375)), h);
    float facing = smoothstep(-0.1500000059604644775390625, 0.85000002384185791015625, dot(n, l));
    float3 sheen = float3(0.300000011920928955078125, 0.2700000107288360595703125, 0.23999999463558197021484375) * exp(((-56.0) * primary) * primary);
    sheen += ((float3(0.0599999986588954925537109375) + (base * 0.62000000476837158203125)) * exp(((-16.0) * alternate) * alternate));
    bool _5001 = all(secondary == float2(0.0));
    bool _5008;
    if (!_5001)
    {
        _5008 = _2672.surface == 19;
    }
    else
    {
        _5008 = _5001;
    }
    if (_5008)
    {
        sheen *= 0.2199999988079071044921875;
    }
    return ((sheen * facing) * (0.4199999868869781494140625 + (0.519999980926513671875 * shift))) * hairDepth;
}

static inline __attribute__((always_inline))
float3 portrait(thread const float3& base, thread const float3& n, thread const float3& v, constant Frame& _1088, thread float& wetness, thread float3& softness, thread float& hairDepth, thread float& stockingCover, thread float& threads, thread float3& offset, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr, constant Draw& _2672, thread float3& rest, thread float2& secondary, thread float4& tint, thread float3& fiber)
{
    float3 key = float3(0.514933288097381591796875, 0.617919921875, -0.59415376186370849609375);
    float3 rim = float3(-0.6859796047210693359375, 0.407879769802093505859375, 0.60254967212677001953125);
    float3 param = n;
    float3 param_1 = key;
    float param_2 = 1.0 - studioShadow(param, param_1, _1088, offset, shadowDepth, shadowDepthSmplr);
    float3 visibility = float3(1.0) - ((float3(1.0) - besideShade(param_2, _1088, stockingCover, _2672)) * (hair(_2672) ? 0.2700000107288360595703125 : 0.670000016689300537109375));
    float diffuse = fast::max(0.0, (dot(n, key) + 0.12999999523162841796875) / 1.12999999523162841796875);
    float edge = powr(1.0 - fast::clamp(dot(n, v), 0.0, 1.0), 2.0);
    float back = fast::max(0.0, dot(n, rim));
    float3 bounce = float3(0.37999999523162841796875, 0.435000002384185791015625, 0.4900000095367431640625) + float3(0.0949999988079071044921875 * n.y);
    if (skinSurface(stockingCover, _2672))
    {
        float3 fill = float3(0.4199999868869781494140625, 0.449999988079071044921875, 0.5099999904632568359375) + float3(0.0610000006854534149169921875 * n.y);
        float3 param_3 = base;
        float3 param_4 = n;
        float3 param_5 = v;
        float3 param_6 = key;
        float param_7 = pores(rest);
        float3 _19054 = skinLight(param_3, param_4, param_5, param_6, param_7, _1088, softness, stockingCover, _2672, secondary, tint);
        float3 lit = (_19054 * float3(0.709999978542327880859375, 0.670000016689300537109375, 0.62999999523162841796875)) * visibility;
        float3 param_8 = ((base * fill) + lit) + (((base + float3(0.310000002384185791015625 * edge)) * float3(0.4900000095367431640625, 0.670000016689300537109375, 0.7200000286102294921875)) * back);
        return softHighlights(param_8);
    }
    float3 light = bounce + ((float3(0.800000011920928955078125, 0.689999997615814208984375, 0.579999983310699462890625) * diffuse) * visibility);
    light += (float3(0.519999980926513671875, 0.709999978542327880859375, 0.769999980926513671875) * back);
    float gloss = (_2672.surface == 3) ? 0.14000000059604644775390625 : 0.02199999988079071044921875;
    float specular = powr(fast::max(dot(n, fast::normalize(v + key)), 0.0), (_2672.surface == 3) ? 160.0 : 32.0);
    float3 _19111;
    if (hair(_2672))
    {
        _19111 = base * float3(0.23000000417232513427734375, 0.310000002384185791015625, 0.37999999523162841796875);
    }
    else
    {
        _19111 = float3(0.20000000298023223876953125, 0.300000011920928955078125, 0.3300000131130218505859375);
    }
    float3 edgeColor = _19111;
    float3 color = ((base * light) + (visibility * (gloss * specular))) + ((edgeColor * edge) * back);
    if (_2672.surface == 18)
    {
        float3 param_9 = n;
        float3 param_10 = v;
        float3 param_11 = key;
        color += (visibility * shoeGloss(param_9, param_10, param_11, _2672, secondary));
    }
    if (material(_2672) > 0)
    {
        float3 param_12 = base;
        float3 param_13 = n;
        float3 param_14 = v;
        float3 param_15 = key;
        float3 param_16 = base;
        float3 param_17 = n;
        float3 param_18 = v;
        float3 param_19 = rim;
        color += ((clothShine(param_12, param_13, param_14, param_15, threads, offset, _2672, rest) * visibility) + (clothShine(param_16, param_17, param_18, param_19, threads, offset, _2672, rest) * 0.5));
        float3 param_20 = base;
        float3 param_21 = n;
        float3 param_22 = v;
        float3 param_23 = n;
        float3 param_24 = v;
        float3 param_25 = n;
        float3 param_26 = v;
        color += (fuzz(param_20, param_21, param_22, wetness, _2672) + (studioMirror(param_25, param_26) * clothMirror(param_23, param_24, threads, _2672)));
    }
    if (leather(_2672, secondary))
    {
        float3 param_27 = n;
        float3 param_28 = v;
        float3 param_29 = key;
        float3 param_30 = n;
        float3 param_31 = v;
        float3 param_32 = rim;
        color += ((visibility * leatherGloss(param_27, param_28, param_29, secondary)) + float3(0.550000011920928955078125 * leatherGloss(param_30, param_31, param_32, secondary)));
    }
    if (hair(_2672))
    {
        float3 param_33 = base;
        float3 param_34 = n;
        float3 param_35 = v;
        float3 param_36 = key;
        float3 param_37 = base;
        float3 param_38 = n;
        float3 param_39 = v;
        float3 param_40 = rim;
        color += ((hairSheen(param_33, param_34, param_35, param_36, hairDepth, _2672, secondary, fiber) * visibility) + (hairSheen(param_37, param_38, param_39, param_40, hairDepth, _2672, secondary, fiber) * 0.63999998569488525390625));
    }
    float3 _19253;
    if (hair(_2672))
    {
        float3 param_41 = color;
        _19253 = softHighlights(param_41);
    }
    else
    {
        _19253 = color;
    }
    return _19253;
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
bool cloth(thread float& stockingCover, constant Draw& _2672, thread float2& secondary)
{
    bool _15290 = _2672.surface == 4;
    bool _15297;
    if (!_15290)
    {
        _15297 = _2672.surface == 14;
    }
    else
    {
        _15297 = _15290;
    }
    bool _15309;
    if (!_15297)
    {
        bool _15303 = _2672.surface == 15;
        bool _15308;
        if (_15303)
        {
            _15308 = !leather(_2672, secondary);
        }
        else
        {
            _15308 = _15303;
        }
        _15309 = _15308;
    }
    else
    {
        _15309 = _15297;
    }
    bool _15321;
    if (!_15309)
    {
        bool _15315 = _2672.surface == 16;
        bool _15320;
        if (_15315)
        {
            _15320 = !skinSurface(stockingCover, _2672);
        }
        else
        {
            _15320 = _15315;
        }
        _15321 = _15320;
    }
    else
    {
        _15321 = _15309;
    }
    return _15321;
}

static inline __attribute__((always_inline))
void soakSurface(thread float3& base, thread const float3& n, thread float& wetness, thread float& stockingCover, constant Draw& _2672, thread float2& secondary)
{
    bool _17242 = skinSurface(stockingCover, _2672);
    bool _17247;
    if (!_17242)
    {
        _17247 = hair(_2672);
    }
    else
    {
        _17247 = _17242;
    }
    bool _17252;
    if (!_17247)
    {
        _17252 = cloth(stockingCover, _2672, secondary);
    }
    else
    {
        _17252 = _17247;
    }
    bool _17259;
    if (!_17252)
    {
        _17259 = _2672.surface == 18;
    }
    else
    {
        _17259 = _17252;
    }
    bool takesWater = _17259;
    if ((_2672.soak <= 0.0) || (!takesWater))
    {
        return;
    }
    wetness = fast::clamp((1.60000002384185791015625 * _2672.soak) - (0.300000011920928955078125 * (1.0 - n.y)), 0.0, 1.0);
    float _17280;
    if (cloth(stockingCover, _2672, secondary))
    {
        _17280 = 0.699999988079071044921875;
    }
    else
    {
        float _17285;
        if (hair(_2672))
        {
            _17285 = 0.7200000286102294921875;
        }
        else
        {
            _17285 = (_2672.surface == 18) ? 0.839999973773956298828125 : 0.939999997615814208984375;
        }
        _17280 = _17285;
    }
    float darker = _17280;
    base *= mix(1.0, darker, wetness);
}

static inline __attribute__((always_inline))
float3 sunThrough(thread const float3& n, thread float4& weather, constant Frame& _1088, thread float& stockingCover, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, texture2d_array<float> shadowMap, sampler shadowMapSmplr, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr, constant Draw& _2672)
{
    float behind = 0.1500000059604644775390625 - dot(n, float3(_1088.sun));
    bool _2645 = _1088.skinDepth == 0.0;
    bool _2651;
    if (!_2645)
    {
        _2651 = !skinSurface(stockingCover, _2672);
    }
    else
    {
        _2651 = _2645;
    }
    if (_2651 || (behind <= 0.0))
    {
        return float3(0.0);
    }
    float3 param = -n;
    return (float3(0.4000000059604644775390625, 0.100000001490116119384765625, 0.0599999986588954925537109375) * behind) * sunlight(param, weather, _1088, offset, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr);
}

static inline __attribute__((always_inline))
float beads(thread float& wetness, thread float& stockingCover, constant Draw& _2672, thread float3& rest, thread float2& secondary)
{
    bool _17301 = wetness <= 0.0;
    bool _17306;
    if (!_17301)
    {
        _17306 = cloth(stockingCover, _2672, secondary);
    }
    else
    {
        _17306 = _17301;
    }
    bool _17311;
    if (!_17306)
    {
        _17311 = hair(_2672);
    }
    else
    {
        _17311 = _17306;
    }
    if (_17311)
    {
        return 0.0;
    }
    float close = 1.0 - smoothstep(0.000600000028498470783233642578125, 0.00179999996908009052276611328125, length(fwidth(rest)));
    float _17324;
    if (close > 0.0)
    {
        float3 param = rest * 310.0;
        _17324 = (close * wetness) * smoothstep(0.1599999964237213134765625, 0.3400000035762786865234375, tissue(param));
    }
    else
    {
        _17324 = 0.0;
    }
    return _17324;
}

static inline __attribute__((always_inline))
float gorge(thread const float2& around_1, thread const float& dist)
{
    float depth = 1.0 - smoothstep(0.119999997317790985107421875, 0.519999980926513671875, around_1.x);
    return 1.0 - (((0.5 * depth) * (1.0 - around_1.y)) * (1.0 - smoothstep(24.0, 72.0, dist)));
}

static inline __attribute__((always_inline))
float3 lit(thread const float3& base, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& pore, constant Frame& _1088, thread float& wetness, thread float3& softness, thread float& hairDepth, thread float& stockingCover, thread float& threads, thread float3& offset, constant Draw& _2672, thread float3& rest, thread float2& secondary, thread float4& tint, thread float3& fiber)
{
    if (skinSurface(stockingCover, _2672))
    {
        float3 param = base;
        float3 param_1 = n;
        float3 param_2 = v;
        float3 param_3 = l;
        float param_4 = pore;
        float3 _19285 = skinLight(param, param_1, param_2, param_3, param_4, _1088, softness, stockingCover, _2672, secondary, tint);
        return _19285;
    }
    float3 color = base * fast::max(dot(n, l), 0.0);
    if (_2672.surface == 18)
    {
        float3 param_5 = n;
        float3 param_6 = v;
        float3 param_7 = l;
        return color + float3(shoeGloss(param_5, param_6, param_7, _2672, secondary));
    }
    if (leather(_2672, secondary))
    {
        float3 param_8 = n;
        float3 param_9 = v;
        float3 param_10 = l;
        return color + float3(leatherGloss(param_8, param_9, param_10, secondary));
    }
    if (hair(_2672))
    {
        float3 param_11 = base;
        float3 param_12 = n;
        float3 param_13 = v;
        float3 param_14 = l;
        return color + hairSheen(param_11, param_12, param_13, param_14, hairDepth, _2672, secondary, fiber);
    }
    if (!cloth(stockingCover, _2672, secondary))
    {
        return color;
    }
    float3 param_15 = base;
    float3 param_16 = n;
    float3 param_17 = v;
    float3 param_18 = base;
    float3 param_19 = n;
    float3 param_20 = v;
    float3 param_21 = l;
    return (color + ((fuzz(param_15, param_16, param_17, wetness, _2672) * _1088.polish) * fast::max(dot(n, l) + 0.25, 0.0))) + clothShine(param_18, param_19, param_20, param_21, threads, offset, _2672, rest);
}

static inline __attribute__((always_inline))
float wetSheen(thread const float3& n, thread const float3& v, thread const float3& l, thread float& wetness, thread float& stockingCover, constant Draw& _2672, thread float2& secondary)
{
    if (wetness <= 0.0)
    {
        return 0.0;
    }
    float facing = fast::max(dot(n, fast::normalize(v + l)), 0.0);
    float _17356;
    if (cloth(stockingCover, _2672, secondary))
    {
        _17356 = 0.070000000298023223876953125 * powr(facing, 18.0);
    }
    else
    {
        _17356 = (0.100000001490116119384765625 * powr(facing, 40.0)) + (0.3400000035762786865234375 * powr(facing, 260.0));
    }
    float spot = _17356;
    return (wetness * spot) * smoothstep(-0.0500000007450580596923828125, 0.25, dot(n, l));
}

static inline __attribute__((always_inline))
float3 wetMirror(thread const float3& n, thread const float3& v, thread const float& open, constant Frame& _1088, thread float& wetness, thread float& stockingCover, constant Draw& _2672, thread float2& secondary, thread float3& sunLight, thread float3& domeLight, thread float3& airLight)
{
    if (wetness <= 0.0)
    {
        return float3(0.0);
    }
    float edge = 1.0 - fast::clamp(dot(n, v), 0.0, 1.0);
    float share = 0.0199999995529651641845703125 + ((((0.319999992847442626953125 * edge) * edge) * edge) * edge);
    float3 param = reflect(-v, n);
    float param_1 = open;
    return ambientLight(param, param_1, _1088, sunLight, domeLight, airLight) * ((wetness * (cloth(stockingCover, _2672, secondary) ? 0.5 : 1.0)) * share);
}

static inline __attribute__((always_inline))
float3 surroundingGloss(thread const float3& base, thread const float3& n, thread const float3& v, thread const float& open, constant Frame& _1088, thread float& wetness, thread float& hairDepth, thread float& stockingCover, thread float& threads, constant Draw& _2672, thread float2& secondary, thread float3& sunLight, thread float3& domeLight, thread float3& airLight)
{
    float3 param = reflect(-v, n);
    float param_1 = open;
    float3 image = ambientLight(param, param_1, _1088, sunLight, domeLight, airLight);
    if (cloth(stockingCover, _2672, secondary))
    {
        float3 param_2 = base;
        float3 param_3 = n;
        float3 param_4 = v;
        float3 param_5 = n;
        float3 param_6 = v;
        return (fuzz(param_2, param_3, param_4, wetness, _2672) + float3(clothMirror(param_5, param_6, threads, _2672))) * image;
    }
    float edge = 1.0 - fast::clamp(dot(n, v), 0.0, 1.0);
    float squared = edge * edge;
    if (leather(_2672, secondary))
    {
        return image * (0.0500000007450580596923828125 + ((0.300000011920928955078125 * squared) * edge));
    }
    if (skinSurface(stockingCover, _2672))
    {
        return image * (((0.0500000007450580596923828125 + (0.0599999986588954925537109375 * secondary.x)) + (0.119999997317790985107421875 * secondary.y)) + ((0.3400000035762786865234375 * squared) * squared));
    }
    float3 _17225;
    if (hair(_2672))
    {
        _17225 = image * ((0.02999999932944774627685546875 + ((0.119999997317790985107421875 * squared) * edge)) * hairDepth);
    }
    else
    {
        _17225 = float3(0.0);
    }
    return _17225;
}

static inline __attribute__((always_inline))
float4 throughWindows(constant Frame& _1088, thread float3& position, texture3d<float> windowVolume, sampler windowVolumeSmplr)
{
    float3 q = (position - _1088.skylight.xyz) / float3(144.0, 30.0, 144.0);
    float3 border = fast::clamp(float3(16.0, 7.0, 16.0) * fast::min(q, float3(1.0) - q), float3(0.0), float3(1.0));
    float _18009;
    if (q.y < 0.5)
    {
        _18009 = step(0.0, q.y);
    }
    else
    {
        _18009 = border.y;
    }
    float inside = fast::min(border.x, border.z) * _18009;
    float4 _18022;
    if (inside == 0.0)
    {
        _18022 = float4(0.0);
    }
    else
    {
        _18022 = windowVolume.sample(windowVolumeSmplr, float3(q.xz, q.y)) * inside;
    }
    return _18022;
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
LampRay daylightRay(constant Frame& _1088, thread float& sheltered, thread float3& position, thread float3& sunLight, thread float3& domeLight, texture3d<float> windowVolume, sampler windowVolumeSmplr)
{
    LampRay ray = LampRay{ float3(0.0, 1.0, 0.0), float3(0.0), float3(0.0) };
    bool _18131 = (_1088.windowDay * sheltered) == 0.0;
    bool _18138;
    if (!_18131)
    {
        _18138 = _1088.pass > 1;
    }
    else
    {
        _18138 = _18131;
    }
    if (_18138)
    {
        return ray;
    }
    float4 light = throughWindows(_1088, position, windowVolume, windowVolumeSmplr);
    float4 param = light;
    float day = daylightIn(param);
    if (day < 0.0005000000237487256526947021484375)
    {
        return ray;
    }
    float4 param_1 = light;
    float param_2 = day;
    ray.direction = fromWindow(param_1, param_2);
    float straight = fast::max(dot(ray.direction.xz, float2(_1088.sun[0], _1088.sun[2])), 0.0);
    float3 view = domeLight + (sunLight * ((0.1599999964237213134765625 * fast::max(_1088.sun[1u], 0.0)) + (0.2199999988079071044921875 * straight)));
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
uint4 lampCell(thread const int3& cell, thread const int& level0, const device Cells& _6248)
{
    return _6248.lampCells[cell.x + (64 * (cell.z + (64 * (cell.y + (16 * level0)))))];
}

static inline __attribute__((always_inline))
uint4 lampsNearby(thread float3& position, const device Cells& _6248, const device Lamps& _6276)
{
    if (((device float*)&_6276.lampGrid[0])[3u] == 0.0)
    {
        return uint4(4294967295u);
    }
    for (int i = 0; i < 2; i++)
    {
        int3 cell = int3(floor((position - _6276.lampGrid[i].xyz) / float3(((device float*)&_6276.lampGrid[i])[3u])));
        bool _6310 = all(cell >= int3(0));
        bool _6317;
        if (_6310)
        {
            _6317 = all(cell < int3(64, 16, 64));
        }
        else
        {
            _6317 = _6310;
        }
        if (_6317)
        {
            int3 param = cell;
            int param_1 = i;
            return lampCell(param, param_1, _6248);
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
float lampOpen(thread const int& i, thread const float3& n, thread float3& position, const device Lamps& _6276, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float3 ray = position - float3(_6276.lamp[i].position);
    float3 size = abs(ray);
    ray += (n * (0.02999999932944774627685546875 + (0.0199999995529651641845703125 * fast::max(size.x, fast::max(size.y, size.z)))));
    size = abs(ray);
    float3 q = float3(ray.xy, ray.z);
    float face = 4.0;
    bool _6383 = size.x > size.y;
    bool _6391;
    if (_6383)
    {
        _6391 = size.x > size.z;
    }
    else
    {
        _6391 = _6383;
    }
    if (_6391)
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
    float2 place = float2(mod(_6276.lamp[i].place, 12.0), floor(_6276.lamp[i].place / 12.0));
    float compare = 0.5 + ((0.5 * (32.5 - (32.0 / ((depth * 0.9900000095367431640625) - 0.0199999995529651641845703125)))) / 31.5);
    float2 param = uv;
    float2 _6475 = renderUV(param);
    float4 _6483 = float4((place + _6475) / float2(12.0), face, compare);
    return spvDepthCast(lampShadow).sample_compare(lampShadowSmplr, _6483.xy, uint(rint(_6483.z)), _6483.w);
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
    bool _6645 = depth < near;
    bool _6658;
    if (!_6645)
    {
        _6658 = fast::max(abs(at.x), abs(at.y)) > 0.99500000476837158203125;
    }
    else
    {
        _6658 = _6645;
    }
    if (_6658)
    {
        return 1.0;
    }
    float2 place = float2(mod(spot.picture, 2.0), floor(spot.picture / 2.0));
    float compare = (spot.range / (spot.range - near)) * (1.0 - (near / ((depth * 0.99800002574920654296875) - 0.00999999977648258209228515625)));
    float2 param = (at * 0.5) + float2(0.5);
    float2 _6693 = renderUV(param);
    float4 _6700 = float4((place + _6693) / float2(2.0), 6.0, compare);
    return spvDepthCast(lampShadow).sample_compare(lampShadowSmplr, _6700.xy, uint(rint(_6700.z)), _6700.w);
}

static inline __attribute__((always_inline))
float spotShare(thread const int& i, thread const float3& way, thread const float3& n, const device Lamps& _6276, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float3 ray = -way;
    float depth = dot(ray, float3(_6276.spots[i].axis));
    float aside = dot(ray.xz, _6276.spots[i].right);
    bool _6722 = depth <= 0.0199999995529651641845703125;
    bool _6738;
    if (!_6722)
    {
        _6738 = abs(aside) > ((depth * _6276.spots[i].slope) + _6276.spots[i].twin);
    }
    else
    {
        _6738 = _6722;
    }
    if (_6738)
    {
        return 0.0;
    }
    Spot spot;
    spot.axis = float3(_6276.spots[i].axis);
    spot.stop = _6276.spots[i].stop;
    spot.slope = _6276.spots[i].slope;
    spot.lift = _6276.spots[i].lift;
    spot.twin = _6276.spots[i].twin;
    spot.picture = _6276.spots[i].picture;
    spot.shade = _6276.spots[i].shade;
    spot.range = _6276.spots[i].range;
    spot.right = _6276.spots[i].right;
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
    float _6812;
    if (spot.shade > 0.0)
    {
        Spot param_4 = spot;
        float3 param_5 = ray;
        float3 param_6 = n;
        float3 param_7 = right;
        float3 param_8 = up;
        float _6825 = spotOpen(param_4, param_5, param_6, param_7, param_8, lampShadow, lampShadowSmplr);
        _6812 = _6825;
    }
    else
    {
        _6812 = 1.0;
    }
    float open = _6812;
    float walled = 1.0 - smoothstep(spot.stop + 0.300000011920928955078125, spot.stop + 0.60000002384185791015625, depth);
    return light * mix(walled, open, spot.shade);
}

static inline __attribute__((always_inline))
float3 spotTwin(thread const int& i, const device Lamps& _6276)
{
    return float3(((device float*)&_6276.spots[i].right)[0u], 0.0, ((device float*)&_6276.spots[i].right)[1u]) * _6276.spots[i].twin;
}

static inline __attribute__((always_inline))
void aimed(thread const int& i, thread const float3& n, thread float& energy, thread float3& twin, thread float3& position, const device Lamps& _6276, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    bool _6861 = energy <= 0.0;
    bool _6869;
    if (!_6861)
    {
        _6869 = _6276.lamp[i].place > (-1.5);
    }
    else
    {
        _6869 = _6861;
    }
    if (_6869)
    {
        return;
    }
    int spot = int((-1.5) - _6276.lamp[i].place);
    int param = spot;
    float3 param_1 = float3(_6276.lamp[i].position) - position;
    float3 param_2 = n;
    energy *= spotShare(param, param_1, param_2, _6276, lampShadow, lampShadowSmplr);
    int param_3 = spot;
    twin = spotTwin(param_3, _6276);
}

static inline __attribute__((always_inline))
void lampPair(thread const int& a, thread int& b, thread const float3& n, thread LampRay& first, thread LampRay& second, thread float3& position, const device Lamps& _6276, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    bool paired = b != 255;
    if (!paired)
    {
        b = a;
    }
    float3 u = float3(_6276.lamp[a].position) - position;
    float3 w = float3(_6276.lamp[b].position) - position;
    float2 d2 = float2(dot(u, u), dot(w, w));
    float2 edge = d2 * float2(_6276.lamp[a].edge, _6276.lamp[b].edge);
    bool _6945;
    if (paired)
    {
        _6945 = edge.y < 1.0;
    }
    else
    {
        _6945 = paired;
    }
    bool2 valid = bool2(edge.x < 1.0, _6945);
    float2 shade = float2(_6276.lamp[a].shade, _6276.lamp[b].shade);
    bool _6963;
    if (valid.x)
    {
        _6963 = shade.x > 0.0;
    }
    else
    {
        _6963 = valid.x;
    }
    float _6964;
    if (_6963)
    {
        int param = a;
        float3 param_1 = n;
        _6964 = lampOpen(param, param_1, position, _6276, lampShadow, lampShadowSmplr);
    }
    else
    {
        _6964 = 1.0;
    }
    float left = _6964;
    bool _6982;
    if (valid.y)
    {
        _6982 = shade.y > 0.0;
    }
    else
    {
        _6982 = valid.y;
    }
    float _6983;
    if (_6982)
    {
        int param_2 = b;
        float3 param_3 = n;
        _6983 = lampOpen(param_2, param_3, position, _6276, lampShadow, lampShadowSmplr);
    }
    else
    {
        _6983 = 1.0;
    }
    float right = _6983;
    float2 inverseLength = rsqrt(fast::max(d2, float2(9.9999997473787516355514526367188e-05)));
    u *= inverseLength.x;
    w *= inverseLength.y;
    float2 falloff = float2(1.0) - (edge * edge);
    float2 energy = (falloff * falloff) / (float2(1.0) + (d2 * float2(_6276.lamp[a].core, _6276.lamp[b].core)));
    energy *= mix(float2(1.0), float2(left, right), shade);
    energy = select(float2(0.0), energy * 2.0, valid);
    float3 p = float3(0.0);
    float3 q = float3(0.0);
    int param_4 = a;
    float3 param_5 = n;
    float param_6 = energy.x;
    float3 param_7 = p;
    aimed(param_4, param_5, param_6, param_7, position, _6276, lampShadow, lampShadowSmplr);
    energy.x = param_6;
    p = param_7;
    int param_8 = b;
    float3 param_9 = n;
    float param_10 = energy.y;
    float3 param_11 = q;
    aimed(param_8, param_9, param_10, param_11, position, _6276, lampShadow, lampShadowSmplr);
    energy.y = param_10;
    q = param_11;
    first = LampRay{ u, float3(_6276.lamp[a].light) * energy.x, p * inverseLength.x };
    second = LampRay{ w, float3(_6276.lamp[b].light) * energy.y, q * inverseLength.y };
}

static inline __attribute__((always_inline))
void addLamp(thread const LampRay& ray, thread const float3& base, thread const float3& n, thread const float3& v, thread const float& pore, thread float3& total, thread float3& rgb, constant Frame& _1088, thread float& wetness, thread float3& softness, thread float& hairDepth, thread float& stockingCover, thread float& threads, thread float3& offset, constant Draw& _2672, thread float3& rest, thread float2& secondary, thread float4& tint, thread float3& fiber)
{
    float3 param = n;
    float3 param_1 = ray.direction;
    total += (ray.energy * (float3(0.180000007152557373046875) + (received(param, param_1, _1088, softness, stockingCover, _2672) * 0.819999992847442626953125)));
    float3 param_2 = base;
    float3 param_3 = n;
    float3 param_4 = v;
    float3 param_5 = ray.direction;
    float param_6 = pore;
    float3 param_7 = n;
    float3 param_8 = v;
    float3 param_9 = ray.direction;
    rgb += (((base * 0.180000007152557373046875) + ((lit(param_2, param_3, param_4, param_5, param_6, _1088, wetness, softness, hairDepth, stockingCover, threads, offset, _2672, rest, secondary, tint, fiber) + float3(wetSheen(param_7, param_8, param_9, wetness, stockingCover, _2672, secondary))) * 0.819999992847442626953125)) * ray.energy);
}

static inline __attribute__((always_inline))
LampRay windowRay(constant Frame& _1088, thread float3& position, texture3d<float> windowVolume, sampler windowVolumeSmplr)
{
    float night = _1088.windowGlow * (1.0 - smoothstep(-0.119999997317790985107421875, 0.100000001490116119384765625, _1088.skySun.y));
    LampRay ray = LampRay{ float3(0.0, 1.0, 0.0), float3(0.0), float3(0.0) };
    if (night == 0.0)
    {
        return ray;
    }
    float4 light = throughWindows(_1088, position, windowVolume, windowVolumeSmplr);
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
bool unlit(constant Draw& _2672, thread float4& tint)
{
    bool _19377 = _2672.surface == 0;
    bool _19383;
    if (_19377)
    {
        _19383 = tint.w < 0.00999999977648258209228515625;
    }
    else
    {
        _19383 = _19377;
    }
    return _19383;
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _1088 [[buffer(0)]], constant Folds& _17793 [[buffer(1)]], constant Draw& _2672 [[buffer(2)]], const device Lamps& _6276 [[buffer(3)]], const device Cells& _6248 [[buffer(4)]], texture2d<float> texture0 [[texture(0)]], texture2d_array<float> shadowMap [[texture(1)]], texture2d_array<float> shadowDepth [[texture(2)]], texture2d<float> noiseMap [[texture(3)]], texture3d<float> skyVolume [[texture(4)]], texture2d_array<float> lampShadow [[texture(5)]], texture2d<float> fabricSheet [[texture(6)]], texture3d<float> windowVolume [[texture(7)]], sampler texture0Smplr [[sampler(0)]], sampler shadowMapSmplr [[sampler(1)]], sampler shadowDepthSmplr [[sampler(2)]], sampler noiseMapSmplr [[sampler(3)]], sampler skyVolumeSmplr [[sampler(4)]], sampler lampShadowSmplr [[sampler(5)]], sampler fabricSheetSmplr [[sampler(6)]], sampler windowVolumeSmplr [[sampler(7)]], bool gl_FrontFacing [[front_facing]], float4 gl_FragCoord [[position]])
{
    rpc_main_out out = {};
    float4 weather = _1088.weatherHere;
    float thunder = _1088.storm.w;
    float wetness = 0.0;
    float3 softness = float3(0.0);
    float hairDepth = 1.0;
    float veil = 0.0;
    float3 veilLight = float3(0.0);
    float stockingCover = 0.0;
    float threads = 1.0;
    float sheltered = 0.0;
    bool _19542 = _2672.surface == 6;
    float3 position;
    float3 sunLight;
    float3 domeLight;
    float3 zenithLight;
    float3 coverLight;
    float3 airLight;
    float3 lateLight;
    float3 emberLight;
    bool _19549;
    if (!_19542)
    {
        _19549 = _2672.surface == 8;
    }
    else
    {
        _19549 = _19542;
    }
    bool _19556;
    if (!_19549)
    {
        _19556 = _2672.surface == 19;
    }
    else
    {
        _19556 = _19549;
    }
    bool softLayer = _19556;
    bool _19559 = _2672.lodFade != 0.0;
    bool _19571;
    if (_19559)
    {
        bool _19563 = !softLayer;
        bool _19570;
        if (!_19563)
        {
            _19570 = _1088.pass == 1;
        }
        else
        {
            _19570 = _19563;
        }
        _19571 = _19570;
    }
    else
    {
        _19571 = _19559;
    }
    if (_19571)
    {
        lodCoverage(_2672, gl_FragCoord);
    }
    bool param = true;
    bool param_1 = _2672.cameraOwner != 0u;
    recordMotion(param, param_1, _1088, in.offset, in.former, out.finalMotion);
    float3 param_2 = float3(0.0);
    float param_3 = 1.0;
    recordAlbedo(param_2, param_3, out.finalAlbedo);
    position = in.offset + float3(_1088.origin);
    float2 param_4 = position.xz;
    setDaylight(param_4, weather, _1088, thunder, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight);
    float param_5;
    float3 _19596 = albedo(param_5, _1088, stockingCover, in.offset, position, _2672, in.uv, in.rest, in.secondary, in.tint, in.normal, texture0, texture0Smplr, gl_FrontFacing, fabricSheet, fabricSheetSmplr);
    float opacity = param_5;
    float3 base = _19596;
    if (softLayer)
    {
        opacity *= (1.0 - _2672.lodFade);
    }
    if (_1088.pass == 1)
    {
        out.finalColor = float4(1.0);
        return out;
    }
    base *= hollow(stockingCover, _2672, in.tint);
    float3 n = fast::normalize(in.normal);
    bool _19622 = _2672.surface != 0;
    bool _19627;
    if (_19622)
    {
        _19627 = !gl_FrontFacing;
    }
    else
    {
        _19627 = _19622;
    }
    bool _19632;
    if (_19627)
    {
        _19632 = !hair(_2672);
    }
    else
    {
        _19632 = _19627;
    }
    if (_19632)
    {
        n = -n;
    }
    float3 param_6 = n;
    feelSkin(param_6, softness, in.offset);
    float3 param_7 = base;
    float3 param_8 = n;
    foldCloth(param_7, param_8, _1088, in.offset, _2672, in.uv, in.rest, _17793);
    base = param_7;
    n = param_8;
    if (leather(_2672, in.secondary))
    {
        float3 param_9 = n;
        n = leatherNormal(param_9, in.offset, in.rest, in.secondary);
    }
    float3 v = -fast::normalize(in.offset);
    if (hair(_2672))
    {
        float3 param_10 = base;
        float3 param_11 = n;
        float3 param_12 = v;
        shadeHair(param_10, param_11, param_12, hairDepth, in.tint);
        base = param_10;
        n = param_11;
    }
    float3 param_13 = base;
    float3 param_14 = n;
    clothSurface(param_13, param_14, threads, in.offset, _2672, in.rest, in.secondary);
    base = param_13;
    n = param_14;
    bool _19678 = _2672.surface == 1;
    bool _19685;
    if (_19678)
    {
        _19685 = _2672.detail.w == (-64.0);
    }
    else
    {
        _19685 = _19678;
    }
    bool _19691;
    if (!_19685)
    {
        _19691 = clothCode(_2672) >= 192;
    }
    else
    {
        _19691 = _19685;
    }
    if (_19691)
    {
        float3 param_15 = base;
        float3 param_16 = n;
        float3 param_17 = v;
        showBelow(param_15, param_16, param_17, in.offset, _2672, in.rest, in.secondary, fabricSheet, fabricSheetSmplr);
        base = param_15;
        n = param_16;
    }
    else
    {
        if (holed(_2672, in.secondary))
        {
            float3 param_18 = base;
            float _19709 = openStitches(param_18, threads, _2672);
            base = param_18;
            opacity = _19709;
        }
        else
        {
            bool _19712 = sheer(_2672);
            bool _19719;
            if (_19712)
            {
                int param_19 = material(_2672);
                _19719 = !openwork(param_19);
            }
            else
            {
                _19719 = _19712;
            }
            if (_19719)
            {
                float3 param_20 = base;
                float3 param_21 = n;
                float3 param_22 = v;
                showBelow(param_20, param_21, param_22, in.offset, _2672, in.rest, in.secondary, fabricSheet, fabricSheetSmplr);
                base = param_20;
                n = param_21;
            }
        }
    }
    if (_2672.surface == 17)
    {
        float3 param_23 = base;
        float3 param_24 = n;
        float3 param_25 = v;
        float3 _19742 = mannequin(param_23, param_24, param_25, weather, _1088, veil, veilLight, in.offset, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr, _2672, sunLight, domeLight, airLight, emberLight, skyVolume, skyVolumeSmplr);
        float3 param_26 = _19742;
        float param_27 = 1.0;
        float3 param_28 = airLight;
        float4 _19747 = developed(param_26, param_27, param_28, _1088);
        out.finalColor = _19747;
        return out;
    }
    if (_1088.pass >= 2)
    {
        float3 param_29 = base;
        float3 param_30 = n;
        float3 param_31 = v;
        float3 color = portrait(param_29, param_30, param_31, _1088, wetness, softness, hairDepth, stockingCover, threads, in.offset, shadowDepth, shadowDepthSmplr, _2672, in.rest, in.secondary, in.tint, in.fiber);
        if (_2672.surface == 3)
        {
            float3 param_32 = color;
            float3 param_33 = base;
            float3 param_34 = float3(1.0);
            color = eyeLight(param_32, param_33, param_34, in.uv);
        }
        out.finalColor = float4(color, opacity);
        return out;
    }
    float3 param_35 = base;
    float3 param_36 = n;
    soakSurface(param_35, param_36, wetness, stockingCover, _2672, in.secondary);
    base = param_35;
    float3 param_37 = float3(0.0);
    float2 around_1 = surroundings(param_37, _1088, position, skyVolume, skyVolumeSmplr);
    float open = around_1.x;
    sheltered = around_1.y * (1.0 - open);
    float3 param_38 = n;
    float param_39 = sunlight(param_38, weather, _1088, in.offset, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr);
    float3 key = sunLight * besideShade(param_39, _1088, stockingCover, _2672);
    float3 param_40 = n;
    float3 glow = sunLight * sunThrough(param_40, weather, _1088, stockingCover, in.offset, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr, _2672);
    bool _19812 = skinSurface(stockingCover, _2672);
    bool _19817;
    if (!_19812)
    {
        _19817 = cloth(stockingCover, _2672, in.secondary);
    }
    else
    {
        _19817 = _19812;
    }
    float _19818;
    if (_19817)
    {
        _19818 = pores(in.rest);
    }
    else
    {
        _19818 = 0.0;
    }
    float grain_1 = _19818;
    float pore = skinSurface(stockingCover, _2672) ? grain_1 : 0.0;
    bool _19829 = !hair(_2672);
    bool _19837;
    if (_19829)
    {
        _19837 = fast::max(_1088.polish, wetness) > 0.0;
    }
    else
    {
        _19837 = _19829;
    }
    if (_19837)
    {
        float3 param_41 = n;
        float param_42 = ((9.0000001364387571811676025390625e-05 * _1088.polish) * grain_1) + (0.000349999987520277500152587890625 * beads(wetness, stockingCover, _2672, in.rest, in.secondary));
        n = dented(param_41, param_42, in.offset);
    }
    float3 param_43 = n;
    float param_44 = open;
    float2 param_45 = around_1;
    float param_46 = length(in.offset);
    float3 dome = ambientLight(param_43, param_44, _1088, sunLight, domeLight, airLight) * gorge(param_45, param_46);
    float3 param_47 = n;
    float3 param_48 = float3(_1088.sun);
    float3 total = (dome + (key * received(param_47, param_48, _1088, softness, stockingCover, _2672))) + glow;
    float3 param_49 = base;
    float3 param_50 = n;
    float3 param_51 = v;
    float3 param_52 = float3(_1088.sun);
    float param_53 = pore;
    float3 param_54 = n;
    float3 param_55 = v;
    float3 param_56 = float3(_1088.sun);
    float3 param_57 = n;
    float3 param_58 = v;
    float param_59 = open;
    float3 rgb = ((base * (dome + glow)) + ((lit(param_49, param_50, param_51, param_52, param_53, _1088, wetness, softness, hairDepth, stockingCover, threads, in.offset, _2672, in.rest, in.secondary, in.tint, in.fiber) + float3(wetSheen(param_54, param_55, param_56, wetness, stockingCover, _2672, in.secondary))) * key)) + wetMirror(param_57, param_58, param_59, _1088, wetness, stockingCover, _2672, in.secondary, sunLight, domeLight, airLight);
    if (_1088.polish > 0.0)
    {
        float3 param_60 = base;
        float3 param_61 = n;
        float3 param_62 = v;
        float param_63 = open;
        rgb += surroundingGloss(param_60, param_61, param_62, param_63, _1088, wetness, hairDepth, stockingCover, threads, _2672, in.secondary, sunLight, domeLight, airLight);
    }
    LampRay daylight_1 = daylightRay(_1088, sheltered, position, sunLight, domeLight, windowVolume, windowVolumeSmplr);
    LampRay param_64 = daylight_1;
    float lamps = lampsBeside(param_64);
    uint4 nearby = lampsNearby(position, _6248, _6276);
    LampRay param_72;
    LampRay param_73;
    for (int i = 0; i < 16; i += 2)
    {
        uint4 param_65 = nearby;
        int param_66 = i;
        int a = lampAt(param_65, param_66);
        if (a == 255)
        {
            break;
        }
        uint4 param_67 = nearby;
        int param_68 = i + 1;
        int b = lampAt(param_67, param_68);
        int param_69 = a;
        int param_70 = b;
        float3 param_71 = n;
        lampPair(param_69, param_70, param_71, param_72, param_73, position, _6276, lampShadow, lampShadowSmplr);
        LampRay first = param_72;
        LampRay second = param_73;
        first.energy *= lamps;
        second.energy *= lamps;
        LampRay param_74 = first;
        float3 param_75 = base;
        float3 param_76 = n;
        float3 param_77 = v;
        float param_78 = pore;
        float3 param_79 = total;
        float3 param_80 = rgb;
        addLamp(param_74, param_75, param_76, param_77, param_78, param_79, param_80, _1088, wetness, softness, hairDepth, stockingCover, threads, in.offset, _2672, in.rest, in.secondary, in.tint, in.fiber);
        total = param_79;
        rgb = param_80;
        if (b == 255)
        {
            break;
        }
        LampRay param_81 = second;
        float3 param_82 = base;
        float3 param_83 = n;
        float3 param_84 = v;
        float param_85 = pore;
        float3 param_86 = total;
        float3 param_87 = rgb;
        addLamp(param_81, param_82, param_83, param_84, param_85, param_86, param_87, _1088, wetness, softness, hairDepth, stockingCover, threads, in.offset, _2672, in.rest, in.secondary, in.tint, in.fiber);
        total = param_86;
        rgb = param_87;
    }
    LampRay param_88 = windowRay(_1088, position, windowVolume, windowVolumeSmplr);
    float3 param_89 = base;
    float3 param_90 = n;
    float3 param_91 = v;
    float param_92 = pore;
    float3 param_93 = total;
    float3 param_94 = rgb;
    addLamp(param_88, param_89, param_90, param_91, param_92, param_93, param_94, _1088, wetness, softness, hairDepth, stockingCover, threads, in.offset, _2672, in.rest, in.secondary, in.tint, in.fiber);
    total = param_93;
    rgb = param_94;
    LampRay param_95 = daylight_1;
    float3 param_96 = base;
    float3 param_97 = n;
    float3 param_98 = v;
    float param_99 = pore;
    float3 param_100 = total;
    float3 param_101 = rgb;
    addLamp(param_95, param_96, param_97, param_98, param_99, param_100, param_101, _1088, wetness, softness, hairDepth, stockingCover, threads, in.offset, _2672, in.rest, in.secondary, in.tint, in.fiber);
    total = param_100;
    rgb = param_101;
    float3 param_102 = total;
    rgb *= (tone(param_102) / fast::max(total, float3(9.9999997473787516355514526367188e-05)));
    if (unlit(_2672, in.tint))
    {
        rgb = in.tint.xyz;
    }
    bool _20080 = skinSurface(stockingCover, _2672);
    bool _20085;
    if (!_20080)
    {
        _20085 = hair(_2672);
    }
    else
    {
        _20085 = _20080;
    }
    if (_20085)
    {
        float3 param_103 = rgb;
        rgb = softHighlights(param_103);
    }
    if (_2672.surface == 3)
    {
        float3 param_104 = total * 1.60000002384185791015625;
        float3 param_105 = rgb;
        float3 param_106 = base;
        float3 param_107 = mix(float3(1.0), fast::min(tone(param_104), float3(1.0)), float3(_1088.polish));
        rgb = eyeLight(param_105, param_106, param_107, in.uv);
    }
    float param_108 = length(in.offset);
    float3 _20115 = hazeAt(param_108, _1088, veil, veilLight, position);
    float3 haze = _20115;
    if (!unlit(_2672, in.tint))
    {
        float3 param_109 = ((base * 0.800000011920928955078125) * base) * (float3(1.0) - haze);
        float param_110 = opacity;
        recordAlbedo(param_109, param_110, out.finalAlbedo);
    }
    float3 param_111 = -v;
    float3 param_112 = airColor(param_111, weather, _1088, veil, veilLight, sunLight, airLight, emberLight);
    float3 param_113 = mix(rgb, display(param_112), haze);
    float param_114 = opacity;
    float3 param_115 = airLight;
    float4 _20146 = developed(param_113, param_114, param_115, _1088);
    out.finalColor = _20146;
    return out;
}
