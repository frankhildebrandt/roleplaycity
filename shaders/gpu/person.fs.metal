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

struct LampView
{
    float texel;
    float eye2;
    short reduced;
};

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
    float neon;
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
    float mover;
};

struct Lamps
{
    float4 lampGrid[2];
    Spot_1 spots[24];
    uint4 moverCells[48];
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

constant spvUnsafeArray<float2, 12> _2419 = spvUnsafeArray<float2, 12>({ float2(0.1599999964237213134765625, 0.100000001490116119384765625), float2(-0.20999999344348907470703125, 0.25), float2(-0.119999997317790985107421875, -0.37000000476837158203125), float2(0.4600000083446502685546875, -0.119999997317790985107421875), float2(0.2700000107288360595703125, 0.5299999713897705078125), float2(-0.589999973773956298828125, -0.119999997317790985107421875), float2(-0.449999988079071044921875, 0.60000002384185791015625), float2(0.36000001430511474609375, -0.660000026226043701171875), float2(0.800000011920928955078125, 0.20999999344348907470703125), float2(-0.5099999904632568359375, -0.689999997615814208984375), float2(0.0500000007450580596923828125, 0.930000007152557373046875), float2(0.7799999713897705078125, -0.569999992847442626953125) });
constant spvUnsafeArray<float4, 31> _3386 = spvUnsafeArray<float4, 31>({ float4(1.10000002384185791015625, 1.2999999523162841796875, 1.2000000476837158203125, 24.0), float4(1.2999999523162841796875, 1.7000000476837158203125, 1.7000000476837158203125, 24.0), float4(1.0, 1.7000000476837158203125, 2.2000000476837158203125, 24.0), float4(0.60000002384185791015625, 0.89999997615814208984375, 0.89999997615814208984375, 23.0), float4(0.800000011920928955078125, 1.60000002384185791015625, 2.599999904632568359375, 24.0), float4(0.699999988079071044921875, 1.10000002384185791015625, 1.2999999523162841796875, 24.0), float4(0.800000011920928955078125, 1.2999999523162841796875, 1.60000002384185791015625, 24.0), float4(0.89999997615814208984375, 1.60000002384185791015625, 1.89999997615814208984375, 24.0), float4(1.5, 3.5, 4.400000095367431640625, 22.0), float4(1.60000002384185791015625, 3.7000000476837158203125, 3.599999904632568359375, 22.0), float4(0.89999997615814208984375, 2.0, 3.0, 24.0), float4(0.800000011920928955078125, 1.60000002384185791015625, 2.400000095367431640625, 24.0), float4(1.2999999523162841796875, 2.2000000476837158203125, 2.599999904632568359375, 21.0), float4(1.10000002384185791015625, 1.89999997615814208984375, 2.2000000476837158203125, 22.0), float4(0.800000011920928955078125, 1.60000002384185791015625, 2.2000000476837158203125, 23.0), float4(0.89999997615814208984375, 1.39999997615814208984375, 1.5, 23.0), float4(0.699999988079071044921875, 1.5, 2.7999999523162841796875, 26.0), float4(0.800000011920928955078125, 1.7000000476837158203125, 2.900000095367431640625, 25.0), float4(0.60000002384185791015625, 1.60000002384185791015625, 3.0, 26.0), float4(0.60000002384185791015625, 1.5, 2.900000095367431640625, 26.0), float4(0.5, 1.39999997615814208984375, 4.0, 26.0), float4(0.60000002384185791015625, 1.2000000476837158203125, 1.7000000476837158203125, 24.0), float4(1.10000002384185791015625, 1.89999997615814208984375, 2.099999904632568359375, 21.0), float4(0.60000002384185791015625, 1.39999997615814208984375, 3.400000095367431640625, 25.0), float4(0.800000011920928955078125, 1.60000002384185791015625, 2.599999904632568359375, 25.0), float4(1.60000002384185791015625, 2.599999904632568359375, 3.0, 20.0), float4(0.699999988079071044921875, 1.10000002384185791015625, 1.39999997615814208984375, 24.0), float4(1.2000000476837158203125, 1.2000000476837158203125, 0.89999997615814208984375, 20.0), float4(1.10000002384185791015625, 1.2999999523162841796875, 1.39999997615814208984375, 21.0), float4(0.800000011920928955078125, 1.2999999523162841796875, 1.60000002384185791015625, 24.0), float4(0.800000011920928955078125, 1.2000000476837158203125, 1.7999999523162841796875, 21.0) });
constant spvUnsafeArray<float4, 31> _3447 = spvUnsafeArray<float4, 31>({ float4(0.0), float4(0.0), float4(11.0, 5.400000095367431640625, 0.0, 0.699999988079071044921875), float4(5.0, 1.2999999523162841796875, 0.0, 0.0), float4(13.0, 4.19999980926513671875, 0.0, 0.5), float4(11.0, 3.7999999523162841796875, 0.0, 0.5), float4(11.0, -0.699999988079071044921875, 0.0, -0.5), float4(13.0, 6.0, 0.0, 0.60000002384185791015625), float4(17.0, 6.599999904632568359375, 0.0, 0.4000000059604644775390625), float4(11.0, 5.400000095367431640625, 0.0, 0.300000011920928955078125), float4(4.5, 1.7000000476837158203125, 0.800000011920928955078125, 0.0), float4(13.0, 4.19999980926513671875, 0.0, 0.4000000059604644775390625), float4(13.0, 4.400000095367431640625, 0.0, 0.5), float4(12.0, 3.7999999523162841796875, 0.0, 0.4000000059604644775390625), float4(18.0, 0.300000011920928955078125, 0.0, -0.100000001490116119384765625), float4(3.0, 0.20000000298023223876953125, 0.300000011920928955078125, 0.0), float4(10.0, -2.0, 0.699999988079071044921875, -0.4000000059604644775390625), float4(12.0, 3.400000095367431640625, 0.20000000298023223876953125, 0.0), float4(15.0, 3.599999904632568359375, 0.0, 0.20000000298023223876953125), float4(10.0, 2.7000000476837158203125, 1.2999999523162841796875, 0.0), float4(19.0, 7.400000095367431640625, 0.0, 0.0), float4(12.0, 1.2999999523162841796875, 0.0, -0.20000000298023223876953125), float4(9.0, -1.7999999523162841796875, 0.0, -0.60000002384185791015625), float4(17.0, 4.599999904632568359375, 0.0, -0.300000011920928955078125), float4(10.0, 3.2000000476837158203125, 0.0, 0.0), float4(4.0, 1.0, 0.800000011920928955078125, 0.0), float4(12.0, 4.0, 0.0, 0.5), float4(0.0), float4(2.0, 0.5, 0.300000011920928955078125, 0.0), float4(10.0, 3.400000095367431640625, 0.0, 0.4000000059604644775390625), float4(17.0, 3.400000095367431640625, 0.0, 0.300000011920928955078125) });
constant spvUnsafeArray<float4, 31> _3467 = spvUnsafeArray<float4, 31>({ float4(0.0), float4(0.0), float4(0.0), float4(26.0, 0.4000000059604644775390625, 0.60000002384185791015625, 0.0), float4(0.0), float4(0.0), float4(0.0), float4(0.0), float4(0.0), float4(0.0), float4(0.0), float4(33.0, 0.300000011920928955078125, 0.800000011920928955078125, 0.0), float4(21.0, 1.2000000476837158203125, 1.60000002384185791015625, 1.0), float4(23.0, 0.89999997615814208984375, 1.10000002384185791015625, 1.0), float4(33.0, 0.4000000059604644775390625, 1.7000000476837158203125, 1.0), float4(31.0, 0.5, 2.599999904632568359375, 1.0), float4(0.0), float4(32.0, 0.300000011920928955078125, 2.900000095367431640625, 1.0), float4(0.0), float4(0.0), float4(0.0), float4(0.0), float4(0.0), float4(0.0), float4(33.0, 0.5, 1.5, 1.0), float4(20.0, 1.60000002384185791015625, 2.2000000476837158203125, 1.0), float4(0.0), float4(20.0, 1.10000002384185791015625, 0.0, 0.0), float4(21.0, 1.10000002384185791015625, 1.39999997615814208984375, 1.0), float4(0.0), float4(36.0, 0.300000011920928955078125, 0.800000011920928955078125, 1.0) });
constant spvUnsafeArray<float3, 31> _3488 = spvUnsafeArray<float3, 31>({ float3(0.0), float3(0.0), float3(0.0), float3(0.0), float3(0.0), float3(0.0), float3(0.0), float3(0.0, 0.0, 4.0), float3(0.0), float3(0.0), float3(0.0), float3(0.0, 0.0, 10.0), float3(0.0, 6.0, 0.0), float3(0.0, 0.0, 6.0), float3(0.0), float3(0.0), float3(0.0), float3(0.0), float3(0.0, 0.0, 1.0), float3(0.0), float3(0.0, 0.0, 2.0), float3(0.0), float3(0.0, 4.5, 0.0), float3(0.0, 0.0, 5.0), float3(1.89999997615814208984375, 0.0, 0.0), float3(1.5, 0.0, 7.0), float3(0.0, 0.0, 8.0), float3(0.0, 7.0, 0.0), float3(0.60000002384185791015625, 0.0, 0.0), float3(0.0, 0.0, 9.0), float3(0.0, 7.0, 0.0) });
constant spvUnsafeArray<float4, 20> _4191 = spvUnsafeArray<float4, 20>({ float4(0.550000011920928955078125, 5.0, 11.0, 20.0), float4(0.5, 4.0, 10.0, 20.0), float4(0.85000002384185791015625, 5.0, 10.0, 17.0), float4(0.449999988079071044921875, 6.0, 12.0, 24.0), float4(0.5, 7.0, 13.0, 24.0), float4(0.75, 6.0, 10.0, 28.0), float4(0.939999997615814208984375, 6.0, 12.0, 16.0), float4(0.7200000286102294921875, 5.0, 11.0, 18.0), float4(0.4000000059604644775390625, 4.0, 8.0, 21.0), float4(0.920000016689300537109375, 1.0, 9.0, 18.0), float4(0.449999988079071044921875, 4.0, 9.0, 20.0), float4(0.4000000059604644775390625, 5.0, 10.0, 20.0), float4(0.699999988079071044921875, 6.0, 12.0, 16.0), float4(0.2199999988079071044921875, 4.0, 9.0, 21.0), float4(0.800000011920928955078125, 5.0, 11.0, 18.0), float4(0.3499999940395355224609375, 8.0, 13.0, 20.0), float4(0.4000000059604644775390625, 4.0, 8.0, 28.0), float4(0.4000000059604644775390625, 4.0, 8.0, 20.0), float4(0.920000016689300537109375, 6.0, 11.0, 17.0), float4(0.85000002384185791015625, 9.0, 16.0, 17.0) });
constant spvUnsafeArray<float4, 20> _4216 = spvUnsafeArray<float4, 20>({ float4(0.550000011920928955078125, 33.0, 9.0, 5.0), float4(0.699999988079071044921875, 31.0, 10.0, 5.0), float4(0.949999988079071044921875, 33.0, 4.5, 6.0), float4(0.920000016689300537109375, 27.0, 11.0, 4.30000019073486328125), float4(1.0, 32.0, 15.0, 4.30000019073486328125), float4(0.85000002384185791015625, 25.0, 10.0, 9.0), float4(0.0), float4(0.0), float4(0.449999988079071044921875, 30.0, 9.0, 4.599999904632568359375), float4(0.0), float4(0.85000002384185791015625, 26.0, 9.0, 5.5), float4(0.89999997615814208984375, 33.0, 12.0, 5.0), float4(0.0), float4(0.0), float4(0.3499999940395355224609375, 30.0, 8.0, 4.80000019073486328125), float4(0.4000000059604644775390625, 32.0, 11.0, 6.0), float4(0.0), float4(0.25, 30.0, 9.0, 4.599999904632568359375), float4(0.0), float4(0.64999997615814208984375, 26.0, 9.0, 8.0) });
constant spvUnsafeArray<float4, 20> _4238 = spvUnsafeArray<float4, 20>({ float4(0.3499999940395355224609375, 1.7999999523162841796875, 5.19999980926513671875, 0.300000011920928955078125), float4(0.550000011920928955078125, 1.89999997615814208984375, 5.400000095367431640625, 0.3499999940395355224609375), float4(0.449999988079071044921875, 1.60000002384185791015625, 5.599999904632568359375, 0.449999988079071044921875), float4(0.87999999523162841796875, 0.800000011920928955078125, 4.900000095367431640625, 0.550000011920928955078125), float4(0.949999988079071044921875, 1.10000002384185791015625, 5.19999980926513671875, 0.449999988079071044921875), float4(0.0), float4(0.0), float4(0.0), float4(0.60000002384185791015625, 1.5, 5.400000095367431640625, 0.60000002384185791015625), float4(0.0), float4(0.25, 1.60000002384185791015625, 5.400000095367431640625, 0.300000011920928955078125), float4(0.449999988079071044921875, 1.60000002384185791015625, 5.599999904632568359375, 0.300000011920928955078125), float4(0.0), float4(0.5, 1.89999997615814208984375, 5.400000095367431640625, 0.25), float4(0.3499999940395355224609375, 1.7999999523162841796875, 5.400000095367431640625, 0.20000000298023223876953125), float4(0.85000002384185791015625, 1.2999999523162841796875, 7.599999904632568359375, 0.449999988079071044921875), float4(0.0), float4(0.0), float4(0.0), float4(0.0) });
constant spvUnsafeArray<float4, 20> _4262 = spvUnsafeArray<float4, 20>({ float4(0.3499999940395355224609375, 37.0, 6.0, 0.5), float4(0.60000002384185791015625, 37.0, 8.0, 0.449999988079071044921875), float4(0.550000011920928955078125, 37.0, 8.0, 0.5), float4(0.75, 35.0, 6.0, 0.4000000059604644775390625), float4(0.800000011920928955078125, 40.0, 8.0, 0.449999988079071044921875), float4(0.89999997615814208984375, 36.0, 9.0, 0.5), float4(0.0), float4(0.0), float4(0.920000016689300537109375, 37.0, 7.0, 0.7200000286102294921875), float4(0.0), float4(0.920000016689300537109375, 38.0, 10.0, 0.680000007152557373046875), float4(0.449999988079071044921875, 38.0, 7.0, 0.449999988079071044921875), float4(0.0), float4(0.25, 38.0, 6.0, 0.4000000059604644775390625), float4(0.4000000059604644775390625, 38.0, 7.0, 0.300000011920928955078125), float4(0.550000011920928955078125, 38.0, 9.0, 0.5), float4(0.920000016689300537109375, 38.0, 5.0, 0.60000002384185791015625), float4(0.3499999940395355224609375, 38.0, 6.0, 0.4000000059604644775390625), float4(0.0), float4(0.449999988079071044921875, 40.0, 10.0, 0.3499999940395355224609375) });
constant spvUnsafeArray<float4, 20> _4287 = spvUnsafeArray<float4, 20>({ float4(0.550000011920928955078125, 2.0, 0.0, 1.0), float4(0.4000000059604644775390625, 1.60000002384185791015625, 0.3499999940395355224609375, 4.0), float4(0.300000011920928955078125, 1.39999997615814208984375, 0.4000000059604644775390625, 4.0), float4(0.300000011920928955078125, 1.39999997615814208984375, 0.0, 1.0), float4(0.699999988079071044921875, 1.7000000476837158203125, 0.25, 3.0), float4(0.3499999940395355224609375, 1.5, 0.3499999940395355224609375, 4.0), float4(0.60000002384185791015625, 2.0, 0.699999988079071044921875, 6.0), float4(0.60000002384185791015625, 2.400000095367431640625, 0.60000002384185791015625, 6.0), float4(0.550000011920928955078125, 1.7999999523162841796875, 0.25, 3.0), float4(0.699999988079071044921875, 2.599999904632568359375, 0.3499999940395355224609375, 4.0), float4(0.3499999940395355224609375, 1.5, 0.0, 1.0), float4(0.449999988079071044921875, 1.5, 0.25, 3.0), float4(0.3499999940395355224609375, 1.7000000476837158203125, 0.75, 6.0), float4(0.3499999940395355224609375, 1.2999999523162841796875, 0.0, 1.0), float4(0.3499999940395355224609375, 1.39999997615814208984375, 0.449999988079071044921875, 5.0), float4(0.3499999940395355224609375, 1.5, 0.0, 1.0), float4(0.60000002384185791015625, 1.5, 0.449999988079071044921875, 4.0), float4(0.3499999940395355224609375, 1.5, 0.949999988079071044921875, 6.0), float4(0.60000002384185791015625, 2.0, 0.949999988079071044921875, 6.0), float4(0.3499999940395355224609375, 1.5, 0.5, 6.0) });
constant spvUnsafeArray<float4, 20> _4309 = spvUnsafeArray<float4, 20>({ float4(0.0), float4(0.60000002384185791015625, 0.4000000059604644775390625, 0.0, 0.0), float4(0.0, 0.20000000298023223876953125, 0.300000011920928955078125, 0.0), float4(0.0, 0.20000000298023223876953125, 0.0, 0.0), float4(0.0, 0.5, 0.0, 0.0), float4(0.5, 0.0, 0.0, 0.0), float4(0.0, 0.0, 0.62000000476837158203125, 0.0), float4(0.0, 0.0, 0.25, 0.0), float4(0.0, 0.20000000298023223876953125, 0.0, 0.0), float4(0.0, 0.0, 0.449999988079071044921875, 0.0), float4(1.0, 0.4000000059604644775390625, 0.0, 0.0), float4(1.0, 0.800000011920928955078125, 0.0, 1.0), float4(0.0), float4(0.0), float4(0.60000002384185791015625, 0.300000011920928955078125, 0.0, 0.0), float4(0.20000000298023223876953125, 0.300000011920928955078125, 0.0, 0.0), float4(0.0), float4(0.300000011920928955078125, 0.0, 0.100000001490116119384765625, 0.0), float4(0.0, 0.0, 0.699999988079071044921875, 1.0), float4(0.0, 0.60000002384185791015625, 0.0, 1.0) });
constant spvUnsafeArray<float3, 5> _4912 = spvUnsafeArray<float3, 5>({ float3(3.7000000476837158203125, 0.0, 5.0), float3(3.0, 1.2000000476837158203125, 4.19999980926513671875), float3(2.099999904632568359375, 3.0, 4.400000095367431640625), float3(4.80000019073486328125, 0.20000000298023223876953125, 5.599999904632568359375), float3(4.69999980926513671875, 1.2000000476837158203125, 5.0) });
constant spvUnsafeArray<float4, 3> _11167 = spvUnsafeArray<float4, 3>({ float4(-226.0, 11869.0, 29.700000762939453125, 0.1500000059604644775390625), float4(292.0, 11965.0, 22.700000762939453125, 1.0), float4(428.5, 12349.0, 22.700000762939453125, 1.0) });
constant spvUnsafeArray<int, 17> _17363 = spvUnsafeArray<int, 17>({ 1, 1, 81, 82, 83, 84, 85, 86, 87, 88, 73, 74, 75, 76, 1, 1, 33 });
constant spvUnsafeArray<float4, 132> _17527 = spvUnsafeArray<float4, 132>({ float4(64.0, 64.0, 128.0, 10.0), float4(192.0, 64.0, 128.0, 10.0), float4(64.0, 192.0, 128.0, 12.0), float4(192.0, 192.0, 128.0, 10.0), float4(896.0, 128.0, 256.0, 4.0), float4(320.0, 64.0, 128.0, 10.0), float4(448.0, 64.0, 128.0, 10.0), float4(320.0, 192.0, 128.0, 10.0), float4(128.0, 384.0, 256.0, 5.0), float4(384.0, 384.0, 256.0, 4.5), float4(640.0, 384.0, 256.0, 4.0), float4(768.0, 768.0, 512.0, 7.0), float4(128.0, 640.0, 256.0, 6.0), float4(384.0, 640.0, 256.0, 5.0), float4(128.0, 896.0, 256.0, 6.0), float4(384.0, 896.0, 256.0, 5.0), float4(1152.0, 128.0, 256.0, 6.0), float4(1408.0, 128.0, 256.0, 6.0), float4(1664.0, 128.0, 256.0, 6.0), float4(1920.0, 128.0, 256.0, 6.0), float4(1152.0, 384.0, 256.0, 6.0), float4(1408.0, 384.0, 256.0, 6.0), float4(1664.0, 384.0, 256.0, 7.0), float4(64.0, 1088.0, 128.0, 3.0), float4(192.0, 1088.0, 128.0, 3.0), float4(320.0, 1088.0, 128.0, 5.0), float4(448.0, 1088.0, 128.0, 4.0), float4(576.0, 1088.0, 128.0, 5.0), float4(704.0, 1088.0, 128.0, 6.0), float4(832.0, 1088.0, 128.0, 7.0), float4(960.0, 1088.0, 128.0, 4.0), float4(1088.0, 1088.0, 128.0, 6.0), float4(1216.0, 1088.0, 128.0, 8.0), float4(1344.0, 1088.0, 128.0, 5.0), float4(1472.0, 1088.0, 128.0, 7.0), float4(1600.0, 1088.0, 128.0, 5.0), float4(1920.0, 384.0, 256.0, 5.0), float4(1152.0, 640.0, 256.0, 6.0), float4(1408.0, 640.0, 256.0, 5.0), float4(1664.0, 640.0, 256.0, 4.0), float4(1728.0, 1088.0, 128.0, 5.0), float4(1856.0, 1088.0, 128.0, 6.0), float4(1984.0, 1088.0, 128.0, 7.0), float4(64.0, 1216.0, 128.0, 5.0), float4(192.0, 1216.0, 128.0, 6.0), float4(320.0, 1216.0, 128.0, 6.0), float4(448.0, 1216.0, 128.0, 5.0), float4(576.0, 1216.0, 128.0, 5.0), float4(704.0, 1216.0, 128.0, 6.0), float4(832.0, 1216.0, 128.0, 5.0), float4(1920.0, 640.0, 256.0, 7.0), float4(1152.0, 896.0, 256.0, 5.0), float4(1408.0, 896.0, 256.0, 5.0), float4(1664.0, 896.0, 256.0, 6.0), float4(1920.0, 896.0, 256.0, 5.0), float4(960.0, 1216.0, 128.0, 5.0), float4(1088.0, 1216.0, 128.0, 6.0), float4(1216.0, 1216.0, 128.0, 5.0), float4(1344.0, 1216.0, 128.0, 6.0), float4(1472.0, 1216.0, 128.0, 6.0), float4(1600.0, 1216.0, 128.0, 5.0), float4(1728.0, 1216.0, 128.0, 5.0), float4(1856.0, 1216.0, 128.0, 7.0), float4(1984.0, 1216.0, 128.0, 6.0), float4(128.0, 2432.0, 256.0, 5.5), float4(384.0, 2432.0, 256.0, 6.0), float4(640.0, 2432.0, 256.0, 6.0), float4(896.0, 2432.0, 256.0, 5.5), float4(1152.0, 2432.0, 256.0, 4.5), float4(1408.0, 2432.0, 256.0, 6.0), float4(1664.0, 2432.0, 256.0, 5.5), float4(1920.0, 2432.0, 256.0, 5.0), float4(128.0, 2688.0, 256.0, 7.0), float4(384.0, 2688.0, 256.0, 3.0), float4(640.0, 2688.0, 256.0, 5.0), float4(896.0, 2688.0, 256.0, 2.7000000476837158203125), float4(1152.0, 2688.0, 256.0, 2.5), float4(1408.0, 2688.0, 256.0, 2.599999904632568359375), float4(1664.0, 2688.0, 256.0, 2.7999999523162841796875), float4(1920.0, 2688.0, 256.0, 3.5), float4(64.0, 3904.0, 128.0, 10.0), float4(192.0, 3904.0, 128.0, 10.0), float4(320.0, 3904.0, 128.0, 8.0), float4(448.0, 3904.0, 128.0, 9.0), float4(576.0, 3904.0, 128.0, 8.0), float4(704.0, 3904.0, 128.0, 8.0), float4(832.0, 3904.0, 128.0, 6.0), float4(960.0, 3904.0, 128.0, 5.0), float4(128.0, 2944.0, 256.0, 6.0), float4(384.0, 2944.0, 256.0, 5.0), float4(640.0, 2944.0, 256.0, 5.0), float4(896.0, 2944.0, 256.0, 5.0), float4(1152.0, 2944.0, 256.0, 7.0), float4(1408.0, 2944.0, 256.0, 6.0), float4(1664.0, 2944.0, 256.0, 5.0), float4(1920.0, 2944.0, 256.0, 5.0), float4(128.0, 3200.0, 256.0, 5.0), float4(384.0, 3200.0, 256.0, 4.5), float4(640.0, 3200.0, 256.0, 4.0), float4(896.0, 3200.0, 256.0, 5.0), float4(1152.0, 3200.0, 256.0, 3.5), float4(1408.0, 3200.0, 256.0, 4.0), float4(1664.0, 3200.0, 256.0, 5.0), float4(1920.0, 3200.0, 256.0, 5.0), float4(64.0, 4032.0, 128.0, 3.5), float4(192.0, 4032.0, 128.0, 5.0), float4(320.0, 4032.0, 128.0, 4.0), float4(448.0, 4032.0, 128.0, 3.5), float4(576.0, 4032.0, 128.0, 4.0), float4(704.0, 4032.0, 128.0, 4.0), float4(832.0, 4032.0, 128.0, 4.0), float4(960.0, 4032.0, 128.0, 5.0), float4(128.0, 3456.0, 256.0, 2.0), float4(384.0, 3456.0, 256.0, 3.0), float4(640.0, 3456.0, 256.0, 2.0), float4(896.0, 3456.0, 256.0, 3.0), float4(1152.0, 3456.0, 256.0, 4.0), float4(1408.0, 3456.0, 256.0, 3.0), float4(1664.0, 3456.0, 256.0, 2.2000000476837158203125), float4(1920.0, 3456.0, 256.0, 3.5), float4(128.0, 3712.0, 256.0, 3.0), float4(384.0, 3712.0, 256.0, 3.5), float4(640.0, 3712.0, 256.0, 3.5), float4(896.0, 3712.0, 256.0, 3.5), float4(1152.0, 3712.0, 256.0, 3.0), float4(1408.0, 3712.0, 256.0, 3.5), float4(1664.0, 3712.0, 256.0, 3.5), float4(1920.0, 3712.0, 256.0, 4.0), float4(448.0, 192.0, 128.0, 12.0), float4(576.0, 64.0, 128.0, 12.0), float4(896.0, 384.0, 256.0, 12.0), float4(704.0, 64.0, 128.0, 28.0) });
constant spvUnsafeArray<float, 16> _19903 = spvUnsafeArray<float, 16>({ 0.017999999225139617919921875, 0.0419999994337558746337890625, 0.0280000008642673492431640625, 0.0570000000298023223876953125, 0.061999998986721038818359375, 0.0719999969005584716796875, 0.07400000095367431640625, 0.0379999987781047821044921875, 0.0599999986588954925537109375, 0.02199999988079071044921875, 0.054999999701976776123046875, 0.0460000000894069671630859375, 0.0320000015199184417724609375, 0.0430000014603137969970703125, 0.06599999964237213134765625, 0.0 });
constant spvUnsafeArray<float, 36> _21765 = spvUnsafeArray<float, 36>({ 0.14200000464916229248046875, 0.254000008106231689453125, 0.361999988555908203125, 0.430000007152557373046875, 0.500999987125396728515625, 0.568000018596649169921875, 0.614000022411346435546875, 0.711000025272369384765625, 0.662000000476837158203125, 0.68599998950958251953125, 0.591000020503997802734375, 0.790000021457672119140625, 0.1739999949932098388671875, 0.21199999749660491943359375, 0.3079999983310699462890625, 0.397000014781951904296875, 0.46700000762939453125, 0.537000000476837158203125, 0.638000011444091796875, 0.7469999790191650390625, 1.08000004291534423828125, 1.08000004291534423828125, 0.4839999973773956298828125, 0.60399997234344482421875, 0.412000000476837158203125, 0.4930000007152557373046875, 0.453000009059906005859375, 0.323000013828277587890625, 0.566999971866607666015625, 0.513000011444091796875, 0.472999989986419677734375, 0.52600002288818359375, 0.462999999523162841796875, 0.6549999713897705078125, 0.694999992847442626953125, 0.75 });
constant spvUnsafeArray<float, 6> _22464 = spvUnsafeArray<float, 6>({ 0.0, 0.1500000059604644775390625, 0.300000011920928955078125, 0.449999988079071044921875, 0.60000002384185791015625, 0.800000011920928955078125 });
constant spvUnsafeArray<float4, 24> _22491 = spvUnsafeArray<float4, 24>({ float4(0.0, 1.0, 0.0, 1.0), float4(0.039999999105930328369140625, 12.0, 0.0, 0.5), float4(0.0, 1.0, 0.0, 1.0), float4(0.12999999523162841796875, 26.0, 0.0500000007450580596923828125, 0.0), float4(0.0, 1.0, 0.0, 1.0), float4(0.0199999995529651641845703125, 9.0, 0.0, 0.60000002384185791015625), float4(0.0, 1.0, 0.0, 3.400000095367431640625), float4(0.3400000035762786865234375, 16.0, 0.100000001490116119384765625, 0.0), float4(0.17000000178813934326171875, 9.0, 0.0500000007450580596923828125, 0.300000011920928955078125), float4(0.0, 1.0, 0.0, 1.2999999523162841796875), float4(0.0, 1.0, 0.0, 1.7000000476837158203125), float4(0.0, 1.0, 0.0, 2.2000000476837158203125), float4(0.0, 1.0, 0.0, 1.0), float4(0.0500000007450580596923828125, 20.0, 0.0, 0.0), float4(0.0500000007450580596923828125, 20.0, 0.0, 0.0), float4(0.0500000007450580596923828125, 20.0, 0.0, 0.0), float4(0.070000000298023223876953125, 18.0, 0.0, 0.20000000298023223876953125), float4(0.070000000298023223876953125, 18.0, 0.0, 0.20000000298023223876953125), float4(0.070000000298023223876953125, 18.0, 0.0, 0.20000000298023223876953125), float4(0.070000000298023223876953125, 18.0, 0.0, 0.20000000298023223876953125), float4(0.2599999904632568359375, 22.0, 0.1599999964237213134765625, 0.0), float4(1.10000002384185791015625, 210.0, 0.62000000476837158203125, 0.0), float4(0.62000000476837158203125, 64.0, 0.36000001430511474609375, 0.0), float4(1.2999999523162841796875, 46.0, 0.550000011920928955078125, 0.0) });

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
void lodCoverage(constant Draw& _3106, thread float4& gl_FragCoord)
{
    float rank = fract(52.98291778564453125 * fract(dot(floor(gl_FragCoord.xy), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));
    if ((rank < abs(_3106.lodFade)) == (_3106.lodFade > 0.0))
    {
        discard_fragment();
    }
}

static inline __attribute__((always_inline))
void recordMotion(thread const bool& lasting, thread const bool& cameraOwner, constant Frame& _1357, thread float3& offset, thread float3& former, thread float4& finalMotion)
{
    float4 now = _1357.viewProjection * float4(offset, 1.0);
    float4 before = _1357.previousView * float4(former, 1.0);
    bool _1867 = _1357.tracking > 0.0;
    bool _1874;
    if (_1867)
    {
        _1874 = before.w > 0.00999999977648258209228515625;
    }
    else
    {
        _1874 = _1867;
    }
    bool known = _1874;
    float2 _1877;
    if (known)
    {
        _1877 = (((now.xy / float2(now.w)) - _1357.jitter) - (before.xy / float2(before.w))) * 0.5;
    }
    else
    {
        _1877 = float2(0.0);
    }
    float2 travel = _1877;
    float mask = float(cameraOwner);
    float4 _1910;
    if (_1357.tracking > 0.0)
    {
        _1910 = float4(select(float2(4.0), travel, bool2(lasting)), mask, 1.0);
    }
    else
    {
        _1910 = float4(mask);
    }
    finalMotion = _1910;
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
    float _1467;
    if (lag > 0.0)
    {
        _1467 = sqrt(aside2 + chord2);
    }
    else
    {
        _1467 = _distance;
    }
    float nearest = _1467;
    float param = (spot.w - lag) / 90.0;
    float _1486 = ease(param);
    float param_1 = nearest / spot.z;
    return ((way.w * _1486) * fast::max(1.0 - ((lag + way.z) / 240.0), 0.0)) * withinFront(param_1).y;
}

static inline __attribute__((always_inline))
void crossCells(thread const int& count, thread const float2& place, thread float4& air, thread float& storms, constant Frame& _1357)
{
    for (int i = 0; i < count; i++)
    {
        float4 spot = _1357.front[3 * i];
        float4 way = _1357.front[(3 * i) + 1];
        float2 from = place - spot.xy;
        float _distance = length(from);
        if (_distance > ((1.60000002384185791015625 * spot.z) + (240.0 * length(way.xy))))
        {
            continue;
        }
        float param = _distance / spot.z;
        float4 share = _1357.front[(3 * i) + 2] * withinFront(param);
        float4 param_1 = spot;
        float4 param_2 = way;
        float2 param_3 = from;
        float param_4 = _distance;
        air = fast::max(air, float4(share.xyz, frontMoisture(param_1, param_2, param_3, param_4)));
        storms = fast::max(storms, share.w);
    }
}

static inline __attribute__((always_inline))
void visitWeather(thread const float2& place, thread float4& weather, constant Frame& _1357, thread float& thunder)
{
    if (_1357.frontCount == 0)
    {
        return;
    }
    weather = _1357.baseWeather;
    thunder = _1357.baseThunder;
    int param = _1357.frontCount;
    float2 param_1 = place;
    float4 param_2 = weather;
    float param_3 = thunder;
    crossCells(param, param_1, param_2, param_3, _1357);
    weather = param_2;
    thunder = param_3;
}

static inline __attribute__((always_inline))
float3 throughAir(thread const float& height, constant Frame& _1357)
{
    float path = (1.0 / (height + (0.02500000037252902984619140625 * exp((-11.0) * height)))) - 1.0;
    return float3(3.0, 2.8599998950958251953125, 2.61999988555908203125) * exp(float3(0.039999999105930328369140625, 0.087999999523162841796875, 0.185000002384185791015625) * ((-path) * (1.0 + (0.449999988079071044921875 * _1357.duskGlow.w))));
}

static inline __attribute__((always_inline))
float nightfall(constant Frame& _1357)
{
    return smoothstep(0.0199999995529651641845703125, 0.300000011920928955078125, -_1357.skySun.y);
}

static inline __attribute__((always_inline))
float moonlight(constant Frame& _1357)
{
    return nightfall(_1357) * _1357.moon.w;
}

static inline __attribute__((always_inline))
float3 sunColor(thread float4& weather, constant Frame& _1357)
{
    float param = fast::max(_1357.skySun.y, 0.0);
    float3 key = (throughAir(param, _1357) * smoothstep(0.0, 0.07500000298023223876953125, _1357.skySun.y)) + (float3(0.1500000059604644775390625, 0.22200000286102294921875, 0.3449999988079071044921875) * moonlight(_1357));
    return (key * (1.0 - (0.949999988079071044921875 * weather.x))) * (1.0 - (0.75 * weather.z));
}

static inline __attribute__((always_inline))
float daylight(constant Frame& _1357)
{
    return smoothstep(-0.1500000059604644775390625, 0.20999999344348907470703125, _1357.skySun.y);
}

static inline __attribute__((always_inline))
float dusk(thread float4& weather, constant Frame& _1357)
{
    return (1.0 - smoothstep(0.0, (_1357.skySun.y > 0.0) ? 0.4600000083446502685546875 : 0.17000000178813934326171875, abs(_1357.skySun.y))) * (1.0 - weather.x);
}

static inline __attribute__((always_inline))
float twilight(thread float4& weather, constant Frame& _1357)
{
    return ((1.0 - smoothstep(-0.100000001490116119384765625, 0.100000001490116119384765625, _1357.skySun.y)) * smoothstep(-0.37999999523162841796875, -0.07999999821186065673828125, _1357.skySun.y)) * (1.0 - weather.z);
}

static inline __attribute__((always_inline))
float late(thread float4& weather, constant Frame& _1357)
{
    return (smoothstep(-0.20999999344348907470703125, -0.039999999105930328369140625, _1357.skySun.y) * (1.0 - smoothstep(0.02999999932944774627685546875, 0.2599999904632568359375, _1357.skySun.y))) * (1.0 - weather.x);
}

static inline __attribute__((always_inline))
float cold(constant Frame& _1357)
{
    return fast::clamp(12.0 * _1357.snow, 0.0, 1.0);
}

static inline __attribute__((always_inline))
float gloom(thread float& thunder)
{
    return 1.0 - (0.449999988079071044921875 * thunder);
}

static inline __attribute__((always_inline))
float3 flashLight(constant Frame& _1357)
{
    return float3(0.4199999868869781494140625, 0.5, 0.7200000286102294921875) * _1357.storm.z;
}

static inline __attribute__((always_inline))
float3 domeColor(thread float4& weather, constant Frame& _1357, thread float& thunder)
{
    float day = daylight(_1357);
    float3 clear = (((mix(float3(0.0280000008642673492431640625, 0.0439999997615814208984375, 0.09399999678134918212890625), float3(0.449999988079071044921875, 0.5299999713897705078125, 0.660000026226043701171875), float3(day)) + (((_1357.duskGlow.xyz * 0.189999997615814208984375) + float3(0.0, 0.0, 0.006000000052154064178466796875)) * dusk(weather, _1357))) + (float3(0.0500000007450580596923828125, 0.092000000178813934326171875, 0.20499999821186065673828125) * twilight(weather, _1357))) + ((_1357.afterglow.xyz * 0.20000000298023223876953125) * late(weather, _1357))) + (float3(0.0500000007450580596923828125, 0.0719999969005584716796875, 0.11200000345706939697265625) * (nightfall(_1357) - moonlight(_1357)));
    float3 cover = mix(float3(0.04500000178813934326171875, 0.056000001728534698486328125, 0.07999999821186065673828125), float3(0.7200000286102294921875, 0.7599999904632568359375, 0.819999992847442626953125), float3(day));
    return ((mix(clear, cover, float3(fast::max(weather.x, 0.699999988079071044921875 * weather.z))) * (1.0 - ((0.2199999988079071044921875 * weather.y) * (1.0 - cold(_1357))))) * gloom(thunder)) + flashLight(_1357);
}

static inline __attribute__((always_inline))
float3 greyColor(constant Frame& _1357)
{
    return mix(float3(0.008000000379979610443115234375, 0.010999999940395355224609375, 0.0170000009238719940185546875), float3(0.569999992847442626953125, 0.62999999523162841796875, 0.680000007152557373046875), float3(daylight(_1357)));
}

static inline __attribute__((always_inline))
float3 horizonColor(thread float4& weather, constant Frame& _1357, thread float& thunder)
{
    float day = daylight(_1357);
    float3 noon = mix(float3(0.579999983310699462890625, 0.920000016689300537109375, 1.2799999713897705078125), float3(0.959999978542327880859375, 1.0, 1.0299999713897705078125), float3(0.5 * _1357.duskGlow.w));
    float3 clear = (mix(float3(0.00650000013411045074462890625, 0.01200000010430812835693359375, 0.02899999916553497314453125), noon, float3(day)) + ((((_1357.duskGlow.xyz * 0.7599999904632568359375) - float3(0.0, 0.0199999995529651641845703125, 0.180000007152557373046875)) * dusk(weather, _1357)) * day)) + (float3(0.0949999988079071044921875, 0.13500000536441802978515625, 0.23499999940395355224609375) * twilight(weather, _1357));
    return (mix(clear, greyColor(_1357), float3(fast::clamp((weather.x * 0.85000002384185791015625) + (weather.z * 0.5), 0.0, 1.0))) * (1.0 - (0.25 * weather.y))) * gloom(thunder);
}

static inline __attribute__((always_inline))
float3 zenithColor(thread float4& weather, constant Frame& _1357, thread float& thunder)
{
    float3 noon = mix(float3(0.02999999932944774627685546875, 0.2150000035762786865234375, 0.7400000095367431640625), float3(0.119999997317790985107421875, 0.3300000131130218505859375, 0.75), float3(0.60000002384185791015625 * _1357.duskGlow.w));
    float3 clear = mix(float3(0.001599999959580600261688232421875, 0.00319999991916120052337646484375, 0.011500000022351741790771484375), fast::max(noon, float3(0.0)), float3(daylight(_1357))) + (float3(0.01200000010430812835693359375, 0.034000001847743988037109375, 0.119999997317790985107421875) * twilight(weather, _1357));
    return mix(clear, horizonColor(weather, _1357, thunder) * 0.89999997615814208984375, float3(fast::max(smoothstep(0.3499999940395355224609375, 1.0, weather.x), 0.800000011920928955078125 * weather.z)));
}

static inline __attribute__((always_inline))
void setDaylight(thread float4& weather, constant Frame& _1357, thread float& thunder, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, thread float3& emberLight)
{
    sunLight = sunColor(weather, _1357);
    domeLight = domeColor(weather, _1357, thunder);
    zenithLight = zenithColor(weather, _1357, thunder);
    float3 _11087 = horizonColor(weather, _1357, thunder);
    airLight = _11087;
    coverLight = _11087;
    lateLight = _1357.afterglow.xyz * late(weather, _1357);
    emberLight = _1357.duskGlow.xyz * late(weather, _1357);
    if (_1357.frontCount == 0)
    {
        return;
    }
    float4 local = weather;
    float loud = thunder;
    weather = _1357.baseWeather;
    thunder = _1357.baseThunder;
    airLight = horizonColor(weather, _1357, thunder);
    lateLight = _1357.afterglow.xyz * late(weather, _1357);
    emberLight = _1357.duskGlow.xyz * late(weather, _1357);
    weather = local;
    thunder = loud;
}

static inline __attribute__((always_inline))
void setDaylight(thread const float2& place, thread float4& weather, constant Frame& _1357, thread float& thunder, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, thread float3& emberLight)
{
    float2 param = place;
    visitWeather(param, weather, _1357, thunder);
    setDaylight(weather, _1357, thunder, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight);
}

static inline __attribute__((always_inline))
void dimHalls(constant Frame& _1357, thread float3& position, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& airLight)
{
    bool _11134 = position.y > 3.900000095367431640625;
    bool _11141;
    if (!_11134)
    {
        _11141 = position.y < (-0.5);
    }
    else
    {
        _11141 = _11134;
    }
    if (_11141)
    {
        return;
    }
    float dark = 0.0;
    float share = 1.0;
    for (int i = 0; i < 3; i++)
    {
        float depth = _11167[i].y - position.z;
        bool _11184 = abs(position.x - _11167[i].x) < 7.099999904632568359375;
        bool _11193;
        if (_11184)
        {
            _11193 = depth < _11167[i].z;
        }
        else
        {
            _11193 = _11184;
        }
        if (_11193)
        {
            dark = fast::max(dark, fast::clamp(depth / 3.0, 0.0, 1.0));
            share = _11167[i].w;
        }
    }
    float3 night = float3(0.070000000298023223876953125, 0.0900000035762786865234375, 0.14000000059604644775390625) * share;
    float3 flash = flashLight(_1357);
    domeLight = mix(domeLight, fast::min(domeLight - flash, night) + flash, float3(dark));
    airLight = mix(airLight, fast::min(airLight, night), float3(dark));
    zenithLight = mix(zenithLight, fast::min(zenithLight, night), float3(dark));
    sunLight *= (1.0 - dark);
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
    float _9036 = grain(param);
    float3 param_1 = i + float3(1.0, 0.0, 0.0);
    float _9041 = grain(param_1);
    float3 param_2 = i + float3(0.0, 1.0, 0.0);
    float _9046 = grain(param_2);
    float3 param_3 = i + float3(1.0, 1.0, 0.0);
    float _9051 = grain(param_3);
    float4 a = float4(_9036, _9041, _9046, _9051);
    i.z += 1.0;
    float3 param_4 = i;
    float _9060 = grain(param_4);
    float3 param_5 = i + float3(1.0, 0.0, 0.0);
    float _9064 = grain(param_5);
    float3 param_6 = i + float3(0.0, 1.0, 0.0);
    float _9068 = grain(param_6);
    float3 param_7 = i + float3(1.0, 1.0, 0.0);
    float _9072 = grain(param_7);
    float4 b = float4(_9060, _9064, _9068, _9072);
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
float3 shortsColor(thread float3& cloth, constant Draw& _3106, thread float2& uv)
{
    float waist = uv.x;
    float hem = uv.y;
    if (_3106.detail.w == 3.0)
    {
        float param = hem;
        float param_1 = 0.03599999845027923583984375;
        float stripe = smoothstep(-0.1500000059604644775390625, 0.20000000298023223876953125, layerRib(param, param_1));
        cloth = mix(cloth, float3(0.7799999713897705078125, 0.810000002384185791015625, 0.819999992847442626953125), float3(stripe));
    }
    float3 elastic = _3106.colDiffuse.xyz * 0.680000007152557373046875;
    float tape = fast::max(smoothstep(-0.001000000047497451305389404296875, 0.001000000047497451305389404296875, waist), 1.0 - smoothstep(-0.00200000009499490261077880859375, 0.0, hem));
    cloth = mix(cloth, elastic, float3(tape));
    float param_2 = hem - 0.0030000000260770320892333984375;
    float param_3 = 0.0007999999797903001308441162109375;
    float param_4 = waist + 0.0030000000260770320892333984375;
    float param_5 = 0.0007999999797903001308441162109375;
    float seam = layerLine(param_2, param_3) + layerLine(param_4, param_5);
    cloth *= (1.0 - (0.23000000417232513427734375 * seam));
    if (_3106.detail.w != 5.0)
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
float3 sockColor(thread float3& cloth, constant Draw& _3106, thread float2& uv, thread float3& rest)
{
    float band = smoothstep(-0.001000000047497451305389404296875, 0.00200000009499490261077880859375, uv.y);
    float param = rest.x + rest.z;
    float param_1 = 0.0040000001899898052215576171875;
    cloth *= ((1.0 - (0.14000000059604644775390625 * band)) + ((0.07999999821186065673828125 * band) * layerRib(param, param_1)));
    if (_3106.detail.w == 8.0)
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
float3 gloveColor(thread float3& cloth, thread const float& grain_1, constant Frame& _1357, thread float3& position, constant Draw& _3106, thread float2& uv, thread float3& rest, thread float3& normal)
{
    float cuff = 1.0 - smoothstep(-0.0320000015199184417724609375, -0.02999999932944774627685546875, uv.y);
    float param = uv.y + 0.02500000037252902984619140625;
    float param_1 = 0.0013999999500811100006103515625;
    cloth *= ((1.0 - (0.23000000417232513427734375 * cuff)) - (0.2199999988079071044921875 * layerLine(param, param_1)));
    if (_3106.detail.w == 11.0)
    {
        float param_2 = uv.x + (0.449999988079071044921875 * abs(rest.z));
        float param_3 = 0.0030000000260770320892333984375;
        float rib = layerRib(param_2, param_3);
        return cloth * ((1.0 + (0.1500000059604644775390625 * rib)) + (0.2599999904632568359375 * grain_1));
    }
    float grazing = 1.0 - abs(dot(fast::normalize(normal), fast::normalize(float3(_1357.eye) - position)));
    return cloth + ((float3(0.10999999940395355224609375, 0.119999997317790985107421875, 0.12999999523162841796875) * grazing) * grazing);
}

static inline __attribute__((always_inline))
float3 layerColor(constant Frame& _1357, thread float3& position, constant Draw& _3106, thread float2& uv, thread float3& rest, thread float2& secondary, texture2d<float> texture0, sampler texture0Smplr, thread float3& normal)
{
    if (_1357.pass == 1)
    {
        return float3(1.0);
    }
    if (_3106.detail.w >= 12.0)
    {
        float3 leather = texture0.sample(texture0Smplr, uv).xyz;
        bool _9930 = _3106.detail.w == 12.0;
        bool _9937;
        if (!_9930)
        {
            _9937 = secondary.x > 0.5;
        }
        else
        {
            _9937 = _9930;
        }
        if (_9937)
        {
            return leather;
        }
        float light = dot(leather, float3(0.23000000417232513427734375, 0.62999999523162841796875, 0.14000000059604644775390625));
        return _3106.colDiffuse.xyz * (0.5 + (0.4199999868869781494140625 * sqrt(fast::min(1.89999997615814208984375, light * 34.0))));
    }
    float close = 1.0 - smoothstep(0.001000000047497451305389404296875, 0.0040000001899898052215576171875, length(fwidth(rest)));
    float _9966;
    if (close > 0.0)
    {
        float3 param = rest * 770.0;
        _9966 = tissue(param) * close;
    }
    else
    {
        _9966 = 0.0;
    }
    float fiber = _9966;
    float3 cloth = _3106.colDiffuse.xyz * (1.0 + (0.17000000178813934326171875 * fiber));
    if (_3106.detail.w <= 5.0)
    {
        float3 param_1 = cloth;
        float3 _9993 = shortsColor(param_1, _3106, uv);
        return _9993;
    }
    if (_3106.detail.w <= 8.0)
    {
        float3 param_2 = cloth;
        float3 _10002 = sockColor(param_2, _3106, uv, rest);
        return _10002;
    }
    float3 param_3 = cloth;
    float param_4 = fiber;
    float3 _10008 = gloveColor(param_3, param_4, _1357, position, _3106, uv, rest, normal);
    return _10008;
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
    bool _17030 = ((role == 2) || (role == 3)) || (role == 5);
    bool _17039;
    if (!_17030)
    {
        _17039 = (role >= 10) && (role <= 13);
    }
    else
    {
        _17039 = _17030;
    }
    return _17039 ? 2 : 0;
}

static inline __attribute__((always_inline))
bool hide(constant Draw& _3106, thread float2& secondary)
{
    bool _13685 = _3106.surface != 15;
    bool _13693;
    if (!_13685)
    {
        _13693 = _3106.detail.w <= 4194304.0;
    }
    else
    {
        _13693 = _13685;
    }
    if (_13693)
    {
        return false;
    }
    int role = int(round(secondary.x));
    int param = role;
    int zone = zoneOf(param);
    if (_3106.zones[zone].w > float(zone == 0))
    {
        return false;
    }
    return (_3106.detail.w <= 5242880.0) || (role != 1);
}

static inline __attribute__((always_inline))
int clothCode(constant Draw& _3106)
{
    int _22443;
    if (_3106.surface == 15)
    {
        _22443 = 255 - int((_3106.colDiffuse.w * 255.0) + 0.5);
    }
    else
    {
        _22443 = 0;
    }
    return _22443;
}

static inline __attribute__((always_inline))
int material(constant Draw& _3106)
{
    return min((clothCode(_3106) & 31), 23);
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
float3 satinFinish(thread const float3& cloth, thread const float3& n, thread const float3& v, constant Frame& _1357, thread float3& offset, thread float2& uv)
{
    float3 weft = (dfdy(offset) * dfdx(uv.y)) - (dfdx(offset) * dfdy(uv.y));
    float3 across = weft - (n * dot(n, weft));
    float3 _14252;
    if (_1357.pass >= 2)
    {
        _14252 = float3(0.514933288097381591796875, 0.617919921875, -0.59415376186370849609375);
    }
    else
    {
        _14252 = float3(_1357.sun);
    }
    float3 key = _14252;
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
    bool _14065 = (id == 10) || (id == 11);
    bool _14075;
    if (!_14065)
    {
        _14075 = (id >= 37) && (id <= 40);
    }
    else
    {
        _14075 = _14065;
    }
    bool _14086;
    if (!_14075)
    {
        _14086 = (id >= 97) && (id <= 104);
    }
    else
    {
        _14086 = _14075;
    }
    if (_14086)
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
    bool _14156 = (id == 12) || (id == 131);
    bool _14165;
    if (!_14156)
    {
        _14165 = (id >= 17) && (id <= 23);
    }
    else
    {
        _14165 = _14156;
    }
    bool _14176;
    if (!_14165)
    {
        _14176 = (id >= 93) && (id <= 96);
    }
    else
    {
        _14176 = _14165;
    }
    if (_14176)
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
float3 zoneCloth(thread const int& cloth, thread const float3& ground, thread const float2& at, thread const float2& du, thread const float2& dv, constant Frame& _1357, thread float3& offset, thread float2& uv, thread float3& rest, texture2d<float> texture0, sampler texture0Smplr, thread float3& normal, thread bool& gl_FrontFacing)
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
        return satinFinish(param_2, param_3, param_4, _1357, offset, uv);
    }
    if (cloth == 16)
    {
        float3 param_5 = ground;
        float param_6 = fast::clamp(dot(n, v), 0.0, 1.0);
        return velvetFinish(param_5, param_6);
    }
    int id = _17363[cloth - 1];
    float4 tile = _17527[id - 1];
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
float3 zoneTrim(thread const float4& zone, thread const int& role, thread const float3& relief, thread const float2& at, thread const float2& du, thread const float2& dv, constant Frame& _1357, thread float3& offset, thread float2& uv, thread float3& rest, thread float2& secondary, texture2d<float> texture0, sampler texture0Smplr, thread float3& normal, thread bool& gl_FrontFacing)
{
    if (zone.w > 1.0)
    {
        int param = int(zone.w);
        float3 param_1 = zone.xyz;
        float2 param_2 = at;
        float2 param_3 = du;
        float2 param_4 = dv;
        return zoneCloth(param, param_1, param_2, param_3, param_4, _1357, offset, uv, rest, texture0, texture0Smplr, normal, gl_FrontFacing);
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
float3 shiftPanel(thread const int& role, thread const float3& fabric, thread const float& along, constant Draw& _3106, thread float3& rest)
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
        float3 yarn = select(float3(0.839999973773956298828125, 0.100000001490116119384765625, 0.2700000107288360595703125), float3(0.100000001490116119384765625, 0.07999999821186065673828125, 0.14000000059604644775390625), bool3(_3106.colDiffuse.x > 0.4799999892711639404296875));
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
float3 knitSock(thread const int& style, thread float3& cloth, thread const bool& second, constant Draw& _3106, thread float2& uv, thread float3& rest)
{
    float2 radial = float2(abs(rest.x) - (second ? 0.18199999630451202392578125 : 0.203999996185302734375), (second ? 0.120999999344348907470703125 : 0.1369999945163726806640625) - uv.x);
    float u = precise::atan2(radial.x, radial.y) * 0.15915493667125701904296875;
    float h = uv.y;
    float cuff = smoothstep(-0.00200000009499490261077880859375, 0.001000000047497451305389404296875, h);
    float toe = 1.0 - smoothstep(-0.02099999971687793731689453125, -0.017999999225139617919921875, uv.x);
    float heel = smoothstep(0.115000002086162567138671875, 0.119999997317790985107421875, uv.x - (0.540000021457672119140625 * (h + 0.20000000298023223876953125)));
    float3 cream = float3(0.939999997615814208984375, 0.87999999523162841796875, 0.730000019073486328125);
    float3 ink = float3(0.0900000035762786865234375, 0.07999999821186065673828125, 0.14000000059604644775390625);
    float3 yarn = select(cream, ink, bool3(dot(_3106.colDiffuse.xyz, float3(0.2599999904632568359375, 0.62999999523162841796875, 0.10999999940395355224609375)) > 0.519999980926513671875));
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
float3 headline(thread const float3& fabric, thread const bool& second, constant Draw& _3106, thread float3& rest, texture2d<float> fabricSheet, sampler fabricSheetSmplr)
{
    float width = second ? 0.2109999954700469970703125 : 0.22599999606609344482421875;
    float2 p = float2((-rest.x) / width, ((second ? 1.22800004482269287109375 : 1.32799994945526123046875) - rest.y) / 0.20999999344348907470703125);
    float2 st = p + float2(0.5, 0.0);
    float ink = fabricSheet.sample(fabricSheetSmplr, st).x;
    bool _15746 = rest.z > (-0.05099999904632568359375);
    bool _15756;
    if (!_15746)
    {
        _15756 = fast::min(st.x, st.y) < 0.0;
    }
    else
    {
        _15756 = _15746;
    }
    bool _15766;
    if (!_15756)
    {
        _15766 = fast::max(st.x, st.y) > 1.0;
    }
    else
    {
        _15766 = _15756;
    }
    if (_15766)
    {
        return fabric;
    }
    float3 printDye = select(float3(0.939999997615814208984375), float3(0.054999999701976776123046875, 0.0460000000894069671630859375, 0.046999998390674591064453125), bool3(dot(_3106.colDiffuse.xyz, float3(0.319999992847442626953125, 0.579999983310699462890625, 0.100000001490116119384765625)) > 0.4199999868869781494140625));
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
float3 slouchKnit(thread const int& role, thread const float3& fabric, thread const bool& second, constant Draw& _3106, thread float3& rest)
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
        return _3106.colDiffuse.xyz * (0.89999997615814208984375 + (0.20000000298023223876953125 * layerRib(param_1, param_2)));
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
float3 denimWash(thread const float3& dye, thread const int& role, thread const float& along, constant Draw& _3106, thread float3& rest)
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
        return _3106.colDiffuse.xyz * 0.829999983310699462890625;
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
float3 suitTrim(thread const int& role, thread const float3& trim, constant Draw& _3106)
{
    float3 dye = _3106.colDiffuse.xyz;
    bool pale = dot(dye, float3(0.2599999904632568359375, 0.62999999523162841796875, 0.10999999940395355224609375)) > 0.519999980926513671875;
    if ((role == 0) || pale)
    {
        return trim;
    }
    return mix(dye * 0.86000001430511474609375, trim, float3((role == 1) ? 0.0900000035762786865234375 : 0.2700000107288360595703125));
}

static inline __attribute__((always_inline))
float3 blackFacing(thread const int& role, thread const float3& fabric, thread const float& along, constant Draw& _3106, thread float3& rest)
{
    if (role == 0)
    {
        return fabric;
    }
    if (role == 1)
    {
        return mix(_3106.colDiffuse.xyz, fabric, float3(0.0900000035762786865234375));
    }
    float param = along + rest.y;
    float param_1 = 0.0035999999381601810455322265625;
    float twill = layerRib(param, param_1);
    float3 cloth = float3(0.046999998390674591064453125, 0.0430000014603137969970703125, 0.048000000417232513427734375) * (1.0 + (0.23999999463558197021484375 * twill));
    if (role == 5)
    {
        return cloth;
    }
    float3 _16518;
    if (role == 2)
    {
        _16518 = float3(0.085000000894069671630859375, 0.078000001609325408935546875, 0.08200000226497650146484375);
    }
    else
    {
        _16518 = cloth * 1.7000000476837158203125;
    }
    return _16518;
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
    float _15431;
    if (close > 0.0)
    {
        float3 param = rest * 640.0;
        _15431 = close * tissue(param);
    }
    else
    {
        _15431 = 0.0;
    }
    float grain_1 = _15431;
    float sheen = ((0.054999999701976776123046875 + (0.0500000007450580596923828125 * grain_1)) / (1.0 + ((7.0 * band) * band))) + ((0.070000000298023223876953125 * edge) * edge);
    float3 hide_1 = dye * (0.959999978542327880859375 + (0.2199999988079071044921875 * grain_1));
    float3 _15466;
    if (role == 2)
    {
        _15466 = mix(hide_1, float3(0.62000000476837158203125, 0.61000001430511474609375, 0.60000002384185791015625), float3(0.17000000178813934326171875));
    }
    else
    {
        _15466 = hide_1;
    }
    return mix(_15466, float3(0.800000011920928955078125, 0.819999992847442626953125, 0.86000001430511474609375), float3(sheen));
}

static inline __attribute__((always_inline))
float grain(thread const float2& p)
{
    float3 q = fract(p.xyx * float3(0.103100001811981201171875, 0.10300000011920928955078125, 0.097300000488758087158203125));
    q += float3(dot(q, q.yzx + float3(33.3300018310546875)));
    return fract((q.x + q.y) * q.z);
}

static inline __attribute__((always_inline))
float lint(thread const float2& p)
{
    float2 cell = floor(p);
    float2 part = fract(p);
    part *= (part * (float2(3.0) - (part * 2.0)));
    float2 param = cell;
    float2 param_1 = cell + float2(1.0, 0.0);
    float2 param_2 = cell + float2(0.0, 1.0);
    float2 param_3 = cell + float2(1.0);
    return mix(mix(grain(param), grain(param_1), part.x), mix(grain(param_2), grain(param_3), part.x), part.y);
}

static inline __attribute__((always_inline))
float3 stonewash(thread const float3& dye, thread const float& blur, thread float2& uv)
{
    float2 param = uv * float2(34.0, 13.0);
    float cloud = lint(param) - 0.5;
    float2 param_1 = uv * float2(260.0, 170.0);
    float mottle = lint(param_1) - 0.5;
    float2 param_2 = uv * float2(900.0, 120.0);
    float slub = (lint(param_2) - 0.5) * (1.0 - smoothstep(0.0007999999797903001308441162109375, 0.0035000001080334186553955078125, blur));
    float param_3 = uv.x + (0.60000002384185791015625 * uv.y);
    float param_4 = 0.0019000000320374965667724609375;
    float twill = layerRib(param_3, param_4) * (1.0 - smoothstep(0.0003000000142492353916168212890625, 0.000899999984540045261383056640625, blur));
    float thigh = (exp(-powr((uv.x + 0.07500000298023223876953125) / 0.04500000178813934326171875, 2.0)) * smoothstep(0.0199999995529651641845703125, 0.1599999964237213134765625, uv.y)) * (1.0 - smoothstep(0.4199999868869781494140625, 0.680000007152557373046875, uv.y));
    float2 param_5 = uv * float2(40.0, 60.0);
    float fan = (uv.y + (0.550000011920928955078125 * uv.x)) + (0.01200000010430812835693359375 * lint(param_5));
    float lap = ((smoothstep(-0.20000000298023223876953125, -0.119999997317790985107421875, uv.x) * (1.0 - smoothstep(-0.0599999986588954925537109375, -0.014999999664723873138427734375, uv.x))) * smoothstep(-0.0599999986588954925537109375, -0.0199999995529651641845703125, uv.y)) * (1.0 - smoothstep(0.0500000007450580596923828125, 0.119999997317790985107421875, uv.y));
    float param_6 = fan;
    float param_7 = 0.0240000002086162567138671875;
    float crease = lap * (powr(0.5 + (0.5 * layerRib(param_6, param_7)), 3.0) - 0.300000011920928955078125);
    return dye * ((((((0.800000011920928955078125 + (0.23999999463558197021484375 * cloud)) + (0.3400000035762786865234375 * mottle)) + (0.300000011920928955078125 * slub)) + (0.0500000007450580596923828125 * twill)) + (0.2599999904632568359375 * thigh)) + (0.23999999463558197021484375 * crease));
}

static inline __attribute__((always_inline))
float heartEdge(thread float2& p)
{
    p.x = abs(p.x);
    if ((p.x + p.y) > 1.0)
    {
        return length(p - float2(0.25, 0.75)) - 0.3535499870777130126953125;
    }
    float2 a = p - float2(0.0, 1.0);
    float2 b = p - float2(0.5 * fast::max(p.x + p.y, 0.0));
    return sqrt(fast::min(dot(a, a), dot(b, b))) * sign(p.x - p.y);
}

static inline __attribute__((always_inline))
float3 heartDenim(thread float3& dye, thread const int& role, thread const float& along, constant Draw& _3106, thread float2& uv, thread float3& rest)
{
    if (role == 4)
    {
        return float3(0.800000011920928955078125, 0.810000002384185791015625, 0.819999992847442626953125);
    }
    if (role == 2)
    {
        float param = along;
        float param_1 = 0.008000000379979610443115234375;
        return _3106.colDiffuse.xyz * (0.519999980926513671875 + (0.3400000035762786865234375 * smoothstep(-0.300000011920928955078125, 0.100000001490116119384765625, layerRib(param, param_1))));
    }
    float blur = fwidth(uv.x) + fwidth(uv.y);
    float3 _16277;
    if (role == 0)
    {
        _16277 = dye;
    }
    else
    {
        _16277 = _3106.colDiffuse.xyz;
    }
    float3 param_2 = _16277;
    float param_3 = blur;
    dye = stonewash(param_2, param_3, uv);
    if (role == 1)
    {
        float2 param_4 = uv * float2(210.0, 90.0);
        return dye * (0.930000007152557373046875 + (0.1599999964237213134765625 * lint(param_4)));
    }
    float left = step(0.0, rest.x);
    float row = floor(((uv.y - 0.0350000001490116119384765625) - (0.04500000178813934326171875 * left)) / 0.1319999992847442626953125);
    if ((row < 0.0) || (row > 5.0))
    {
        return dye;
    }
    float odd = mod(row + left, 2.0);
    float2 middle = float2(mix(-0.08200000226497650146484375, -0.02199999988079071044921875, odd), (0.101000003516674041748046875 + (0.04500000178813934326171875 * left)) + (0.1319999992847442626953125 * row));
    float2 param_5 = float2(row + 3.0, left + 7.0);
    float turn = mix(-0.300000011920928955078125, 0.3400000035762786865234375, odd) + (0.23999999463558197021484375 * (grain(param_5) - 0.5));
    float2 at = (uv - middle) * float2((rest.x < 0.0) ? (-1.0) : 1.0, -1.0);
    at = float2((cos(turn) * at.x) - (sin(turn) * at.y), (sin(turn) * at.x) + (cos(turn) * at.y));
    float2 param_6 = float2(row, left);
    float size = 0.092000000178813934326171875 + (0.01400000043213367462158203125 * grain(param_6));
    float2 param_7 = (at / float2(size)) + float2(0.0, 0.519999980926513671875);
    float _16408 = heartEdge(param_7);
    float edge = size * _16408;
    float2 param_8 = uv * 1500.0;
    float2 param_9 = uv * 330.0;
    float fray = (0.00439999997615814208984375 * (lint(param_8) - 0.5)) + (0.008399999700486660003662109375 * (lint(param_9) - 0.5));
    float soft = 0.0007999999797903001308441162109375 + (0.699999988079071044921875 * blur);
    float thread0 = 1.0 - smoothstep(0.0052000000141561031341552734375 - soft, 0.0052000000141561031341552734375 + soft, abs(edge + fray));
    float inside = 1.0 - smoothstep(-soft, soft, edge);
    float2 param_10 = float2((3.0 * row) + 1.0, (5.0 * left) + 2.0);
    float backed = step(0.5, grain(param_10));
    dye *= (1.0 - (inside * mix(0.100000001490116119384765625, 0.660000026226043701171875, backed)));
    return mix(dye, float3(0.89999997615814208984375, 0.88999998569488525390625, 0.86000001430511474609375), float3(0.920000016689300537109375 * thread0));
}

static inline __attribute__((always_inline))
float3 streetFabric(thread const int& style, thread const int& role, thread const int& variant, thread const float3& fabric, thread const float& along, thread float3& offset, constant Draw& _3106, thread float2& uv, thread float3& rest, thread float3& normal, texture2d<float> fabricSheet, sampler fabricSheetSmplr)
{
    if (style == 33)
    {
        float3 param = fabric * ((role == 2) ? 0.64999997615814208984375 : 1.0);
        return polishedHide(param, offset, normal);
    }
    if (style == 34)
    {
        float3 _16549;
        if (role == 0)
        {
            _16549 = fabric;
        }
        else
        {
            _16549 = _3106.colDiffuse.xyz * 0.920000016689300537109375;
        }
        float3 knit = _16549;
        float param_1 = uv.x;
        float param_2 = 0.009200000204145908355712890625;
        return knit * (0.980000019073486328125 + (0.1599999964237213134765625 * layerRib(param_1, param_2)));
    }
    if ((style == 35) && (role == 1))
    {
        return mix(_3106.colDiffuse.xyz, float3(1.0, 0.920000016689300537109375, 0.189999997615814208984375), float3(0.519999980926513671875));
    }
    if (style == 36)
    {
        if (role == 1)
        {
            float param_3 = uv.x;
            float param_4 = 0.004800000227987766265869140625;
            return _3106.colDiffuse.xyz * (0.589999973773956298828125 + (0.12999999523162841796875 * layerRib(param_3, param_4)));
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
            return _3106.colDiffuse.xyz * (1.10000002384185791015625 + (0.1599999964237213134765625 * layerRib(param_10, param_11)));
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
        float3 _16716;
        if (role == 1)
        {
            _16716 = _3106.colDiffuse.xyz;
        }
        else
        {
            _16716 = fabric;
        }
        float3 param_15 = _16716;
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
            float3 param_16 = _3106.colDiffuse.xyz * 0.87999999523162841796875;
            return polishedHide(param_16, offset, normal);
        }
    }
    if (style == 41)
    {
        int param_17 = role;
        float3 param_18 = fabric;
        bool param_19 = (variant & 32768) != 0;
        return slouchKnit(param_17, param_18, param_19, _3106, rest);
    }
    if ((style == 42) && (role == 0))
    {
        float3 param_20 = fabric;
        bool param_21 = (variant & 32768) != 0;
        return headline(param_20, param_21, _3106, rest, fabricSheet, fabricSheetSmplr);
    }
    if (style == 43)
    {
        float3 param_22 = fabric;
        int param_23 = role;
        float param_24 = along;
        return denimWash(param_22, param_23, param_24, _3106, rest);
    }
    if (style == 44)
    {
        float3 _16804;
        if (role == 4)
        {
            _16804 = float3(0.86000001430511474609375, 0.86000001430511474609375, 0.839999973773956298828125);
        }
        else
        {
            float3 param_25 = fabric;
            _16804 = polishedHide(param_25, offset, normal);
        }
        return _16804;
    }
    if (style == 45)
    {
        int param_26 = 1 + (variant & 127);
        int param_27 = role;
        float3 param_28 = _3106.colDiffuse.xyz;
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
        float3 _16855;
        if (role == 0)
        {
            _16855 = fabric;
        }
        else
        {
            _16855 = _3106.colDiffuse.xyz;
        }
        float3 yarn = _16855;
        return yarn * (0.9700000286102294921875 + (0.14000000059604644775390625 * rib));
    }
    if (style == 47)
    {
        int param_33 = role;
        float3 param_34 = fabric;
        return suitTrim(param_33, param_34, _3106);
    }
    if (style == 48)
    {
        int param_35 = role;
        float3 param_36 = fabric;
        float param_37 = along;
        return blackFacing(param_35, param_36, param_37, _3106, rest);
    }
    if (style == 49)
    {
        float3 _16901;
        if (role == 0)
        {
            _16901 = fabric;
        }
        else
        {
            _16901 = _3106.colDiffuse.xyz;
        }
        int param_38 = role;
        float3 param_39 = _16901;
        return mattHide(param_38, param_39, offset, rest, normal);
    }
    if (style == 51)
    {
        bool param_40 = (variant & 32768) != 0;
        float course_1 = knitCourse(param_40, rest);
        float2 param_41 = float2(course_1 * 160.0, rest.y * 34.0);
        float param_42 = course_1 + (0.0010999999940395355224609375 * lint(param_41));
        float param_43 = 0.0046999999321997165679931640625;
        float rib_1 = layerRib(param_42, param_43);
        float2 param_44 = float2(course_1 * 210.0, rest.y * 95.0);
        float loops = 0.550000011920928955078125 + (0.89999997615814208984375 * lint(param_44));
        float3 _16957;
        if (role == 0)
        {
            _16957 = fabric;
        }
        else
        {
            _16957 = _3106.colDiffuse.xyz;
        }
        float3 yarn_1 = _16957;
        float3 _16968;
        if (role == 0)
        {
            _16968 = (yarn_1 * (1.0 + ((0.300000011920928955078125 * rib_1) * loops))) + float3((0.00850000046193599700927734375 * (1.0 + rib_1)) * loops);
        }
        else
        {
            _16968 = yarn_1;
        }
        return _16968;
    }
    if (style == 50)
    {
        float3 param_45 = fabric;
        int param_46 = role;
        float param_47 = along;
        float3 _17001 = heartDenim(param_45, param_46, param_47, _3106, uv, rest);
        return _17001;
    }
    return fabric;
}

static inline __attribute__((always_inline))
float3 shirtPrint(thread const float3& fabric, thread const int& index, thread const bool& second, thread const bool& crop, constant Draw& _3106, thread float3& rest, texture2d<float> texture0, sampler texture0Smplr)
{
    float _14680;
    if (crop)
    {
        _14680 = second ? 1.21800005435943603515625 : 1.31700003147125244140625;
    }
    else
    {
        _14680 = second ? 1.17200005054473876953125 : 1.269999980926513671875;
    }
    float middle = _14680;
    float _14695;
    if (crop)
    {
        _14695 = 0.12600000202655792236328125;
    }
    else
    {
        _14695 = second ? 0.21400000154972076416015625 : 0.236000001430511474609375;
    }
    float width = _14695;
    float2 p = float2(-rest.x, middle - rest.y) / float2(width);
    float2 du = dfdx(p);
    float2 dv = dfdy(p);
    bool _14725 = rest.z >= (-0.0199999995529651641845703125);
    bool _14737;
    if (!_14725)
    {
        _14737 = fast::max(abs(p.x), abs(p.y)) > 0.5;
    }
    else
    {
        _14737 = _14725;
    }
    if (_14737)
    {
        return fabric;
    }
    float2 center = (float2(float(spvSMod(index, 8)), float((index / 8) + 5)) * 256.0) + float2(128.0);
    float2 coord = (center + (p * 192.0)) / float2(2048.0, 4096.0);
    float2 span = float2(0.09375, 0.046875);
    float3 ink = texture0.sample(texture0Smplr, coord, gradient2d(span * du, span * dv)).xyz;
    float fade = 1.0 - smoothstep(0.100000001490116119384765625, 0.23999999463558197021484375, fast::max(length(du), length(dv)));
    bool pale = dot(_3106.colDiffuse.xyz, float3(0.2599999904632568359375, 0.62999999523162841796875, 0.10999999940395355224609375)) > 0.519999980926513671875;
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
    bool _14420 = stitch < 0.14000000059604644775390625;
    bool _14430;
    if (_14420)
    {
        _14430 = fast::min(thread0.x, thread0.y) > threshold;
    }
    else
    {
        _14430 = _14420;
    }
    if (_14430)
    {
        discard_fragment();
    }
    float3 yarn = mix(cloth, float3(1.0, 0.9700000286102294921875, 0.910000026226043701171875), float3(0.119999997317790985107421875));
    float relief = (0.800000011920928955078125 + (0.2599999904632568359375 * smoothstep(0.039999999105930328369140625, 0.4600000083446502685546875, stitch))) + (0.2199999988079071044921875 * (rose.z - 0.5));
    return mix(cloth * 0.730000019073486328125, yarn * relief, float3(smoothstep(0.014999999664723873138427734375, 0.2199999988079071044921875, stitch)));
}

static inline __attribute__((always_inline))
float3 fabricFinish(thread const int& finish, thread const int& role, thread const int& id, thread float3& cloth, constant Frame& _1357, thread float3& offset, constant Draw& _3106, thread float2& uv, texture2d<float> texture0, sampler texture0Smplr, thread float3& normal, thread bool& gl_FrontFacing)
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
        return mix(_3106.colDiffuse.xyz * 0.819999992847442626953125, cloth, float3(0.2199999988079071044921875));
    }
    if (id == 1)
    {
        cloth = mix(_3106.colDiffuse.xyz, cloth, float3(0.36000001430511474609375));
    }
    if (finish == 1)
    {
        float3 param = cloth;
        float3 param_1 = n;
        float3 param_2 = v;
        return satinFinish(param, param_1, param_2, _1357, offset, uv);
    }
    if (finish == 2)
    {
        float3 param_3 = cloth;
        float3 _14552 = floralLace(param_3, uv, texture0, texture0Smplr);
        return _14552;
    }
    float3 param_4 = cloth;
    float param_5 = facing;
    return velvetFinish(param_4, param_5);
}

static inline __attribute__((always_inline))
float3 fabricColor(constant Frame& _1357, thread float3& offset, constant Draw& _3106, thread float2& uv, thread float3& rest, thread float2& secondary, thread float4& tint, texture2d<float> texture0, sampler texture0Smplr, thread float3& normal, thread bool& gl_FrontFacing, texture2d<float> fabricSheet, sampler fabricSheetSmplr)
{
    if (_1357.pass == 1)
    {
        return float3(1.0);
    }
    int variant = max(0, (int(_3106.detail.w) - 1));
    int panel = (variant >> 13) & 3;
    int _17647;
    if (panel != 0)
    {
        _17647 = 0;
    }
    else
    {
        _17647 = int(round(secondary.x));
    }
    int role = _17647;
    bool _17658 = !gl_FrontFacing;
    bool _17682;
    if (_17658)
    {
        bool _17663 = uv.x < (-0.75);
        bool _17681;
        if (!_17663)
        {
            bool _17668 = role <= 2;
            bool _17674;
            if (_17668)
            {
                _17674 = tint.y > 0.0;
            }
            else
            {
                _17674 = _17668;
            }
            bool _17680;
            if (_17674)
            {
                _17680 = tint.y < 1.0;
            }
            else
            {
                _17680 = _17674;
            }
            _17681 = _17680;
        }
        else
        {
            _17681 = _17663;
        }
        _17682 = _17681;
    }
    else
    {
        _17682 = _17658;
    }
    bool reverse = _17682;
    bool _17694;
    if (!reverse)
    {
        bool _17688 = role == 6;
        bool _17693;
        if (_17688)
        {
            _17693 = !hide(_3106, secondary);
        }
        else
        {
            _17693 = _17688;
        }
        _17694 = _17693;
    }
    else
    {
        _17694 = reverse;
    }
    bool _17706;
    if (!_17694)
    {
        bool _17699 = role == 7;
        bool _17705;
        if (_17699)
        {
            _17705 = uv.x < (-0.75);
        }
        else
        {
            _17705 = _17699;
        }
        _17706 = _17705;
    }
    else
    {
        _17706 = _17694;
    }
    if (_17706)
    {
        return _3106.colDiffuse.xyz * 0.439999997615814208984375;
    }
    bool _17714 = hide(_3106, secondary);
    bool _17731;
    if (_17714)
    {
        bool _17718 = role != 0;
        bool _17730;
        if (!_17718)
        {
            bool _17723 = material(_3106) == 0;
            bool _17729;
            if (_17723)
            {
                _17729 = (variant & 127) == 0;
            }
            else
            {
                _17729 = _17723;
            }
            _17730 = _17729;
        }
        else
        {
            _17730 = _17718;
        }
        _17731 = _17730;
    }
    else
    {
        _17731 = _17714;
    }
    if (_17731)
    {
        int param = role;
        float3 param_1 = _3106.colDiffuse.xyz;
        return leatherColor(param, param_1, rest);
    }
    int _17748;
    if ((role >= 1) && (role <= 4))
    {
        _17748 = 128 + role;
    }
    else
    {
        _17748 = 1 + (variant & 127);
    }
    int id = _17748;
    float4 tile = _17527[id - 1];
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
    bool _17839 = role == 3;
    bool _17846;
    if (_17839)
    {
        _17846 = dot(across, across) > 0.0;
    }
    else
    {
        _17846 = _17839;
    }
    if (_17846)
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
    float4 zone = _3106.zones[zoneOf(param_6)];
    bool _17881 = zone.w > 0.0;
    bool _17888;
    if (_17881)
    {
        int param_7 = role;
        _17888 = zoneOf(param_7) != 0;
    }
    else
    {
        _17888 = _17881;
    }
    if (_17888)
    {
        float4 param_8 = zone;
        int param_9 = role;
        float3 param_10 = relief;
        float2 param_11 = at / float2(tile.w);
        float2 param_12 = du / float2(tile.w);
        float2 param_13 = dv / float2(tile.w);
        return zoneTrim(param_8, param_9, param_10, param_11, param_12, param_13, _1357, offset, uv, rest, secondary, texture0, texture0Smplr, normal, gl_FrontFacing);
    }
    int param_14 = id;
    float3 param_15 = _3106.colDiffuse.xyz;
    float3 param_16 = relief;
    float3 fabric = fast::clamp(fabricDye(param_14, param_15, param_16), float3(0.0), float3(1.0));
    if ((role >= 9) && (role <= 13))
    {
        int param_17 = role;
        float3 param_18 = fabric;
        float param_19 = along;
        return shiftPanel(param_17, param_18, param_19, _3106, rest);
    }
    int sock = (variant >> 17) & 7;
    if ((panel == 1) && (sock != 0))
    {
        int param_20 = sock;
        float3 param_21 = fabric;
        bool param_22 = (variant & 32768) != 0;
        float3 _17964 = knitSock(param_20, param_21, param_22, _3106, uv, rest);
        return _17964;
    }
    int decal = (variant >> 7) & 63;
    if (zone.w > 1.0)
    {
        int param_23 = int(zone.w);
        float3 param_24 = fabric;
        float2 param_25 = at / float2(tile.w);
        float2 param_26 = du / float2(tile.w);
        float2 param_27 = dv / float2(tile.w);
        fabric = zoneCloth(param_23, param_24, param_25, param_26, param_27, _1357, offset, uv, rest, texture0, texture0Smplr, normal, gl_FrontFacing);
        if ((decal == 0) || (decal > 32))
        {
            return fabric;
        }
    }
    bool _18011 = material(_3106) > 0;
    bool _18019;
    if (_18011)
    {
        _18019 = (role == 0) || (role == 8);
    }
    else
    {
        _18019 = _18011;
    }
    bool _18027;
    if (_18019)
    {
        _18027 = (decal == 0) || (decal > 32);
    }
    else
    {
        _18027 = _18019;
    }
    if (_18027)
    {
        float3 _18032;
        if (decal == 42)
        {
            float3 param_28 = fabric;
            bool param_29 = (variant & 32768) != 0;
            _18032 = headline(param_28, param_29, _3106, rest, fabricSheet, fabricSheetSmplr);
        }
        else
        {
            _18032 = fabric;
        }
        return _18032;
    }
    if (decal > 32)
    {
        int param_30 = decal;
        int param_31 = role;
        int param_32 = variant;
        float3 param_33 = fabric;
        float param_34 = along;
        return streetFabric(param_30, param_31, param_32, param_33, param_34, offset, _3106, uv, rest, normal, fabricSheet, fabricSheetSmplr);
    }
    if (((role == 0) && (decal > 0)) && (decal <= 32))
    {
        float3 param_35 = fabric;
        int param_36 = decal - 1;
        bool param_37 = (variant & 32768) != 0;
        bool param_38 = (variant & 65536) != 0;
        return shirtPrint(param_35, param_36, param_37, param_38, _3106, rest, texture0, texture0Smplr);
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
        float3 _18217;
        if (hide(_3106, secondary))
        {
            int param_48 = role;
            float3 param_49 = fabric;
            _18217 = leatherColor(param_48, param_49, rest);
        }
        else
        {
            _18217 = fabric;
        }
        return _18217;
    }
    if (finish != 0)
    {
        int param_50 = finish;
        int param_51 = role;
        int param_52 = id;
        float3 param_53 = fabric;
        float3 _18241 = fabricFinish(param_50, param_51, param_52, param_53, _1357, offset, _3106, uv, texture0, texture0Smplr, normal, gl_FrontFacing);
        return _18241;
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
float3 shoeColor(constant Frame& _1357, constant Draw& _3106, thread float2& uv, thread float3& rest, thread float2& secondary, texture2d<float> texture0, sampler texture0Smplr)
{
    if (_1357.pass == 1)
    {
        return float3(1.0);
    }
    int role = int(round(secondary.x));
    float3 dye = _3106.colDiffuse.xyz;
    float3 accent = _3106.detail.xyz;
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
    if ((int(_3106.detail.w) & 1023) == 257)
    {
        int pattern = int(_3106.detail.w) >> 10;
        bool _18488 = role == 1;
        bool _18494;
        if (_18488)
        {
            _18494 = (pattern & 1) != 0;
        }
        else
        {
            _18494 = _18488;
        }
        if (_18494)
        {
            float4 param_4 = float4(1408.0, 3456.0, 256.0, 3.0);
            float2 param_5 = weave * 1.39999997615814208984375;
            float2 param_6 = dx * 1.39999997615814208984375;
            float2 param_7 = dy * 1.39999997615814208984375;
            float3 ink = fabricMask(texture0, texture0Smplr, param_4, param_5, param_6, param_7);
            return mix(accent, float3(1.0, 0.939999997615814208984375, 0.790000021457672119140625), float3(smoothstep(0.12999999523162841796875, 0.7200000286102294921875, ink.x + ink.y)));
        }
        bool _18521 = role == 0;
        bool _18527;
        if (_18521)
        {
            _18527 = (pattern & 2) != 0;
        }
        else
        {
            _18527 = _18521;
        }
        if (_18527)
        {
            float field = uv.y + (0.0030000000260770320892333984375 * sin((42.0 * uv.x) + (0.25 * sin(75.0 * uv.y))));
            float param_8 = field;
            float param_9 = 0.004999999888241291046142578125;
            float param_10 = field;
            float param_11 = 0.0130000002682209014892578125;
            return dye * ((1.0 + (0.10999999940395355224609375 * layerRib(param_8, param_9))) + (0.070000000298023223876953125 * layerRib(param_10, param_11)));
        }
    }
    if ((int(_3106.detail.w) == 258) && (role < 2))
    {
        float3 param_12 = rest * 56.0;
        float2 _18575 = leopardSpots(param_12);
        float2 spots = _18575;
        float3 pelt = mix(dye, accent, float3(0.300000011920928955078125 + (0.449999988079071044921875 * spots.y))) * (0.939999997615814208984375 + (0.550000011920928955078125 * grain_1));
        return mix(pelt, float3(0.061999998986721038818359375, 0.0390000008046627044677734375, 0.02999999932944774627685546875), float3(spots.x));
    }
    float cut = _3106.detail.w;
    bool _18604 = (cut <= 6.0) || (cut == 26.0);
    bool _18614;
    if (!_18604)
    {
        _18614 = (cut >= 98.0) && (cut <= 115.0);
    }
    else
    {
        _18614 = _18604;
    }
    bool _18625;
    if (!_18614)
    {
        _18625 = (cut >= 175.0) && (cut <= 179.0);
    }
    else
    {
        _18625 = _18614;
    }
    bool canvas = ((_18625 || (cut == 186.0)) || (cut == 187.0)) || (cut == 192.0);
    float _18643;
    if (canvas || (cut == 304.0))
    {
        _18643 = 1.14999997615814208984375;
    }
    else
    {
        _18643 = ((cut == 302.0) || (cut == 303.0)) ? 0.0 : 0.4199999868869781494140625;
    }
    float textureStrength = _18643;
    return select(dye, accent, bool3(role == 1)) * (1.0 + (grain_1 * textureStrength));
}

static inline __attribute__((always_inline))
float3 tuftColor(thread float& opacity, constant Frame& _1357, thread float3& offset, constant Draw& _3106, thread float2& uv, thread float4& tint)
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
        middle += (((0.0500000007450580596923828125 + (0.23999999463558197021484375 * _3106.detail.w)) * sqrt(along)) * sin((along * (3.0 + (9.0 * b))) + (6.280000209808349609375 * a)));
        float width = (0.061999998986721038818359375 * sqrt(fast::max(0.0, 1.0 - (along / (0.449999988079071044921875 + (0.550000011920928955078125 * c)))))) * smoothstep(-0.100000001490116119384765625, 0.14000000059604644775390625, along - (0.4199999868869781494140625 * b));
        float cover = fast::clamp(((width - abs(uv.x - middle)) / pixel) + 0.5, 0.0, 1.0) * fast::min(1.0, (2.0 * width) / pixel);
        clear *= (1.0 - cover);
        light += (cover * (0.800000011920928955078125 + (0.4000000059604644775390625 * b)));
        sum += cover;
    }
    opacity = 1.0 - clear;
    if (_1357.pass == 0)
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
bool hair(constant Draw& _3106)
{
    bool _10013 = _3106.surface == 2;
    bool _10020;
    if (!_10013)
    {
        _10020 = _3106.surface == 8;
    }
    else
    {
        _10020 = _10013;
    }
    bool _10027;
    if (!_10020)
    {
        _10027 = _3106.surface == 19;
    }
    else
    {
        _10027 = _10020;
    }
    return _10027;
}

static inline __attribute__((always_inline))
int fieldCode(constant Draw& _3106)
{
    return int(floor(_3106.detail.w + 0.5));
}

static inline __attribute__((always_inline))
float lipEdge(thread const float2& p)
{
    float bow = 2.5 * (1.0 - smoothstep(0.0, 5.80000019073486328125, p.x));
    float upper = (894.79998779296875 + bow) + ((0.0234999991953372955322265625 * p.x) * p.x);
    float lower = 924.0999755859375 - ((0.026000000536441802978515625 * p.x) * p.x);
    return fast::min(p.y - upper, lower - p.y);
}

static inline __attribute__((always_inline))
float spot(thread const float2& p, thread const float2& center, thread const float2& radius)
{
    return 1.0 - smoothstep(0.0, 1.0, length((p - center) / radius));
}

static inline __attribute__((always_inline))
void shine(thread const float& amount, thread const float& cover, thread float& gleam)
{
    gleam = fast::max(gleam, amount * cover);
}

static inline __attribute__((always_inline))
float3 foundation(thread float3& base, thread const float2& p, thread const int& style, thread float& gleam, thread float& matte, thread float2& uv, thread float4& tint, texture2d<float> texture0, sampler texture0Smplr)
{
    float face = ((1.0 - smoothstep(96.0, 122.0, p.x)) * smoothstep(735.0, 765.0, p.y)) * (1.0 - smoothstep(960.0, 985.0, p.y));
    float2 param = p;
    float bare = face * (1.0 - smoothstep(-2.5, 0.5, lipEdge(param)));
    if (style == 6)
    {
        float2 param_1 = p;
        float2 param_2 = float2(33.0, 849.0);
        float2 param_3 = float2(20.0, 11.0);
        float tired = spot(param_1, param_2, param_3);
        return base * (float3(1.0) + (float3(0.1599999964237213134765625, 0.20000000298023223876953125, 0.20000000298023223876953125) * tired));
    }
    float3 soft = texture0.sample(texture0Smplr, uv, bias(3.0)).xyz;
    float3 sharp = texture0.sample(texture0Smplr, uv, bias(-0.1500000059604644775390625)).xyz;
    base *= mix(float3(1.0), fast::clamp(soft / fast::max(sharp, float3(0.02999999932944774627685546875)), float3(0.60000002384185791015625), float3(1.60000002384185791015625)), float3(0.699999988079071044921875 * bare));
    base *= (float3(1.0) + ((float3(-0.02999999932944774627685546875, 0.070000000298023223876953125, 0.07999999821186065673828125) * tint.z) * bare));
    if (style == 2)
    {
        matte = fast::max(matte, bare);
    }
    if (style == 3)
    {
        base = mix(base, (float3(dot(base, float3(0.3499999940395355224609375, 0.540000021457672119140625, 0.10999999940395355224609375))) * float3(1.21000003814697265625, 1.059999942779541015625, 0.9700000286102294921875)) + float3(0.0500000007450580596923828125, 0.0350000001490116119384765625, 0.02999999932944774627685546875), float3(0.4199999868869781494140625 * bare));
    }
    if (style == 4)
    {
        float param_4 = 0.60000002384185791015625;
        float param_5 = bare;
        shine(param_4, param_5, gleam);
    }
    if (style == 5)
    {
        base = mix(base, float3(1.0, 0.9700000286102294921875, 0.949999988079071044921875) * (0.550000011920928955078125 + (0.4199999868869781494140625 * dot(base, float3(0.3499999940395355224609375, 0.540000021457672119140625, 0.10999999940395355224609375)))), float3(0.800000011920928955078125 * face));
        matte = fast::max(matte, 0.699999988079071044921875 * face);
    }
    return base;
}

static inline __attribute__((always_inline))
float stroke(thread const float2& p, thread const float2& a, thread const float2& b, thread const float& from, thread const float& to)
{
    float2 way = b - a;
    float t = fast::clamp(dot(p - a, way) / dot(way, way), 0.0, 1.0);
    return length((p - a) - (way * t)) - mix(from, to, t);
}

static inline __attribute__((always_inline))
float between(thread const float& x, thread const float& a, thread const float& b, thread const float& c, thread const float& d)
{
    return smoothstep(a, b, x) * (1.0 - smoothstep(c, d, x));
}

static inline __attribute__((always_inline))
float3 contour(thread const float3& base, thread const float2& p, thread const int& style)
{
    float2 param = p;
    float2 param_1 = float2(46.0, 885.0);
    float2 param_2 = float2(90.0, 864.0);
    float param_3 = 0.0;
    float param_4 = 5.0;
    float cheek = 0.85000002384185791015625 * (1.0 - smoothstep(-2.0, 13.0, stroke(param, param_1, param_2, param_3, param_4)));
    float jaw = smoothstep(944.0, 960.0, p.y + (0.1599999964237213134765625 * p.x)) * (1.0 - smoothstep(972.0, 990.0, p.y));
    float brow = smoothstep(56.0, 80.0, p.x + (0.449999988079071044921875 * (806.0 - p.y))) * (1.0 - smoothstep(806.0, 822.0, p.y));
    float param_5 = p.x;
    float param_6 = 2.0;
    float param_7 = 7.5;
    float param_8 = 8.5;
    float param_9 = 16.0;
    float param_10 = p.y;
    float param_11 = 828.0;
    float param_12 = 842.0;
    float param_13 = 866.0;
    float param_14 = 878.0;
    float2 param_15 = p;
    float2 param_16 = float2(0.0, 880.0);
    float2 param_17 = float2(9.0, 5.0);
    float nose = ((0.800000011920928955078125 * between(param_5, param_6, param_7, param_8, param_9)) * between(param_10, param_11, param_12, param_13, param_14)) + (0.60000002384185791015625 * spot(param_15, param_16, param_17));
    if (style == 4)
    {
        brow = 0.0;
        jaw = 0.0;
        nose = 0.0;
    }
    if (style == 5)
    {
        brow = 0.0;
        jaw = 0.0;
        cheek = 0.0;
    }
    if (style == 6)
    {
        float2 param_18 = p;
        float2 param_19 = float2(60.0, 862.0);
        float2 param_20 = float2(34.0, 20.0);
        float sun = fast::max(fast::max(cheek, brow), fast::max(0.699999988079071044921875 * jaw, spot(param_18, param_19, param_20)));
        return base * mix(float3(1.0), float3(0.87999999523162841796875, 0.7400000095367431640625, 0.62000000476837158203125), float3(0.75 * fast::max(sun, 0.5 * nose)));
    }
    float _5717;
    if (style == 1)
    {
        _5717 = 0.449999988079071044921875;
    }
    else
    {
        _5717 = (style == 3) ? 1.0 : 0.7200000286102294921875;
    }
    float amount = _5717;
    return base * mix(float3(1.0), float3(0.63999998569488525390625, 0.560000002384185791015625, 0.540000021457672119140625), float3(amount * fast::clamp(fast::max(fast::max(cheek, 0.800000011920928955078125 * jaw), fast::max(0.699999988079071044921875 * brow, 0.75 * nose)), 0.0, 1.0)));
}

static inline __attribute__((always_inline))
float3 blusher(thread const float3& base, thread const float2& p, thread const int& style, thread const float& value, constant Draw& _3106, thread float4& tint)
{
    float mask = 0.0;
    if (style == 0)
    {
        float2 cheek = p - float2(49.0, 868.0);
        cheek.y += (0.310000002384185791015625 * cheek.x);
        bool _5387 = p.y > 846.0;
        bool _5394;
        if (_5387)
        {
            _5394 = p.y < 891.0;
        }
        else
        {
            _5394 = _5387;
        }
        float _5395;
        if (_5394)
        {
            _5395 = (0.2199999988079071044921875 * tint.z) * (1.0 - smoothstep(0.0, 1.0, length(cheek / float2(40.0, 21.0))));
        }
        else
        {
            _5395 = 0.0;
        }
        mask = _5395;
    }
    if (style == 1)
    {
        float2 param = p;
        float2 param_1 = float2(43.0, 868.0);
        float2 param_2 = float2(20.0, 17.0);
        mask = 0.519999980926513671875 * spot(param, param_1, param_2);
    }
    if (style == 2)
    {
        float2 param_3 = p;
        float2 param_4 = float2(48.0, 864.0);
        float2 param_5 = float2(80.0, 826.0);
        float param_6 = 0.0;
        float param_7 = 3.0;
        mask = 0.4600000083446502685546875 * (1.0 - smoothstep(0.0, 13.0, stroke(param_3, param_4, param_5, param_6, param_7)));
    }
    if (style == 3)
    {
        mask = (0.4799999892711639404296875 * (1.0 - smoothstep(0.0, 1.0, abs(p.y - 859.0) / 15.0))) * (1.0 - smoothstep(48.0, 72.0, p.x));
    }
    if (style == 4)
    {
        float2 param_8 = p;
        float2 param_9 = float2(43.0, 854.0);
        float2 param_10 = float2(27.0, 9.5);
        mask = 0.519999980926513671875 * spot(param_8, param_9, param_10);
    }
    if (style == 5)
    {
        float2 param_11 = p;
        float2 param_12 = float2(40.0, 852.0);
        float2 param_13 = float2(24.0, 9.5);
        float2 param_14 = p;
        float2 param_15 = float2(0.0, 872.0);
        float2 param_16 = float2(9.0, 8.0);
        float2 param_17 = p;
        float2 param_18 = float2(0.0, 943.0);
        float2 param_19 = float2(16.0, 10.0);
        mask = fast::max(0.4600000083446502685546875 * spot(param_11, param_12, param_13), fast::max(0.3400000035762786865234375 * spot(param_14, param_15, param_16), 0.300000011920928955078125 * spot(param_17, param_18, param_19)));
    }
    if (style == 6)
    {
        float2 param_20 = p;
        float2 param_21 = float2(54.0, 860.0);
        float2 param_22 = float2(82.0, 842.0);
        float param_23 = 0.0;
        float param_24 = 1.0;
        mask = 0.5 * (1.0 - smoothstep(0.0, 8.5, stroke(param_20, param_21, param_22, param_23, param_24)));
    }
    if (style == 7)
    {
        float2 param_25 = p;
        float2 param_26 = float2(40.0, 862.0);
        float2 param_27 = float2(26.0, 15.0);
        float2 param_28 = p;
        float2 param_29 = float2(0.0, 866.0);
        float2 param_30 = float2(16.0, 11.0);
        mask = fast::max(0.62000000476837158203125 * spot(param_25, param_26, param_27), 0.519999980926513671875 * spot(param_28, param_29, param_30));
    }
    if (style == 8)
    {
        mask = 0.62000000476837158203125 * (1.0 - smoothstep(0.62000000476837158203125, 1.0, length((p - float2(44.0, 870.0)) / float2(13.0))));
    }
    if (style == 9)
    {
        float2 param_31 = p;
        float2 param_32 = float2(44.0, 880.0);
        float2 param_33 = float2(82.0, 858.0);
        float param_34 = 0.0;
        float param_35 = 2.0;
        mask = 0.4799999892711639404296875 * (1.0 - smoothstep(0.0, 9.0, stroke(param_31, param_32, param_33, param_34, param_35)));
    }
    return mix(base, _3106.zones[4].xyz * value, float3(mask));
}

static inline __attribute__((always_inline))
float3 highlighter(thread const float3& base, thread const float2& p, thread const int& style, thread const float& value, thread float& gleam)
{
    float2 param = p;
    float2 param_1 = float2(56.0, 857.0);
    float2 param_2 = float2(76.0, 842.0);
    float param_3 = 0.0;
    float param_4 = 1.0;
    float bone = 1.0 - smoothstep(-1.0, 9.5, stroke(param, param_1, param_2, param_3, param_4));
    float param_5 = p.y;
    float param_6 = 838.0;
    float param_7 = 846.0;
    float param_8 = 866.0;
    float param_9 = 874.0;
    float nose = (1.0 - smoothstep(0.0, 4.400000095367431640625, p.x)) * between(param_5, param_6, param_7, param_8, param_9);
    float2 param_10 = p;
    float2 param_11 = float2(2.5, 893.0);
    float2 param_12 = float2(5.0, 3.400000095367431640625);
    float2 param_13 = p;
    float2 param_14 = float2(46.0, 826.5);
    float2 param_15 = float2(12.0, 3.0);
    float2 param_16 = p;
    float2 param_17 = float2(0.0, 940.0);
    float2 param_18 = float2(9.0, 7.0);
    float rest = fast::max(spot(param_10, param_11, param_12), fast::max(0.699999988079071044921875 * spot(param_13, param_14, param_15), 0.5 * spot(param_16, param_17, param_18)));
    float mask = fast::max(bone, fast::max(0.800000011920928955078125 * nose, 0.800000011920928955078125 * rest));
    if (style == 6)
    {
        float param_19 = 1.10000002384185791015625;
        float param_20 = fast::max(mask, 0.4199999868869781494140625 * (1.0 - smoothstep(60.0, 100.0, p.x)));
        shine(param_19, param_20, gleam);
        return base * (1.0 + (0.100000001490116119384765625 * mask));
    }
    float3 _5838;
    if (style == 3)
    {
        _5838 = float3(0.86000001430511474609375, 0.930000007152557373046875, 1.0);
    }
    else
    {
        float3 _5845;
        if (style == 4)
        {
            _5845 = float3(1.0, 0.819999992847442626953125, 0.4799999892711639404296875);
        }
        else
        {
            _5845 = select(float3(1.0, 0.920000016689300537109375, 0.800000011920928955078125), float3(1.0, 0.7599999904632568359375, 0.7599999904632568359375), bool3(style == 5));
        }
        _5838 = _5845;
    }
    float3 pearl = _5838;
    float param_21 = (style == 1) ? 0.699999988079071044921875 : 1.5;
    float param_22 = mask;
    shine(param_21, param_22, gleam);
    return mix(base, (pearl * 1.14999997615814208984375) * value, float3(((style == 1) ? 0.1599999964237213134765625 : 0.36000001430511474609375) * mask));
}

static inline __attribute__((always_inline))
float brushed(thread const float2& q)
{
    float face = ((1.0 - smoothstep(88.0, 108.0, abs(q.x))) * smoothstep(745.0, 768.0, q.y)) * (1.0 - smoothstep(955.0, 972.0, q.y));
    float3 param = float3(q * float2(0.10999999940395355224609375, 0.550000011920928955078125), 4.0);
    return face * (0.89999997615814208984375 + (0.2199999988079071044921875 * tissue(param)));
}

static inline __attribute__((always_inline))
float3 cover(thread const float3& base, thread const float3& paint, thread const float& mask)
{
    return mix(base, paint, float3(0.930000007152557373046875 * fast::clamp(mask, 0.0, 1.0)));
}

static inline __attribute__((always_inline))
float fill(thread const float& distanceToEdge, thread float& fine)
{
    return 1.0 - smoothstep(-fine, fine, distanceToEdge);
}

static inline __attribute__((always_inline))
float crack(thread float2& p, thread const float2& a, thread const float2& b, thread const float2& c, thread const float2& d, thread const float& width)
{
    float3 param = float3(p * 0.300000011920928955078125, 1.0);
    float3 param_1 = float3(p * 0.300000011920928955078125, 9.0);
    p += (float2(tissue(param), tissue(param_1)) * 0.89999997615814208984375);
    float2 param_2 = p;
    float2 param_3 = a;
    float2 param_4 = b;
    float param_5 = width;
    float param_6 = 0.800000011920928955078125 * width;
    float2 param_7 = p;
    float2 param_8 = b;
    float2 param_9 = c;
    float param_10 = 0.800000011920928955078125 * width;
    float param_11 = 0.550000011920928955078125 * width;
    float2 param_12 = p;
    float2 param_13 = c;
    float2 param_14 = d;
    float param_15 = 0.550000011920928955078125 * width;
    float param_16 = 0.0500000007450580596923828125;
    return fast::min(stroke(param_2, param_3, param_4, param_5, param_6), fast::min(stroke(param_7, param_8, param_9, param_10, param_11), stroke(param_12, param_13, param_14, param_15, param_16)));
}

static inline __attribute__((always_inline))
float3 skull(thread float3& base, thread const float2& p, thread const float2& q, thread const float& value, thread float& fine)
{
    float2 param = q;
    float bone = brushed(param);
    float3 paint = float3(0.930000007152557373046875, 0.920000016689300537109375, 0.89999997615814208984375) * value;
    float2 param_1 = p;
    float2 param_2 = float2(38.0, 896.0);
    float2 param_3 = float2(78.0, 868.0);
    float param_4 = 4.0;
    float param_5 = 7.0;
    paint *= (1.0 - (0.550000011920928955078125 * (1.0 - smoothstep(0.0, 11.0, stroke(param_1, param_2, param_3, param_4, param_5)))));
    paint *= (1.0 - ((0.4000000059604644775390625 * smoothstep(60.0, 88.0, p.x)) * (1.0 - smoothstep(800.0, 850.0, p.y))));
    float3 param_6 = base;
    float3 param_7 = paint;
    float param_8 = bone;
    base = cover(param_6, param_7, param_8);
    float3 param_9 = float3(p * 0.119999997317790985107421875, 2.0);
    float param_10 = (length((p - float2(33.0, 837.0)) / float2(1.0, 0.86000001430511474609375)) - 19.5) - (2.0 * tissue(param_9));
    float dark = fill(param_10, fine);
    float2 param_11 = p;
    float2 param_12 = float2(4.5, 868.0);
    float2 param_13 = float2(5.5, 879.0);
    float param_14 = 2.0;
    float param_15 = 5.400000095367431640625;
    float param_16 = fast::max(stroke(param_11, param_12, param_13, param_14, param_15), 1.39999997615814208984375 - p.x);
    dark = fast::max(dark, fill(param_16, fine));
    float bite = 902.0 - ((0.0040000001899898052215576171875 * p.x) * p.x);
    float away = p.y - bite;
    float reach = 1.0 - smoothstep(50.0, 56.0, p.x);
    float tall = mix(13.0, 6.0, smoothstep(0.0, 52.0, p.x));
    float gap = abs(fract((p.x / 6.400000095367431640625) + 0.5) - 0.5) * 6.400000095367431640625;
    float param_17 = fast::max(abs(away) - tall, (gap - 0.550000011920928955078125) - (0.0500000007450580596923828125 * abs(away)));
    dark = fast::max(dark, reach * fill(param_17, fine));
    float param_18 = abs(away) - 0.89999997615814208984375;
    dark = fast::max(dark, reach * fill(param_18, fine));
    float2 param_19 = q;
    float2 param_20 = float2(9.0, 762.0);
    float2 param_21 = float2(5.0, 778.0);
    float2 param_22 = float2(12.0, 788.0);
    float2 param_23 = float2(8.0, 802.0);
    float param_24 = 0.699999988079071044921875;
    float _6492 = crack(param_19, param_20, param_21, param_22, param_23, param_24);
    float param_25 = _6492;
    dark = fast::max(dark, fill(param_25, fine));
    float2 param_26 = q;
    float2 param_27 = float2(-62.0, 790.0);
    float2 param_28 = float2(-54.0, 800.0);
    float2 param_29 = float2(-58.0, 810.0);
    float2 param_30 = float2(-50.0, 816.0);
    float param_31 = 0.60000002384185791015625;
    float _6515 = crack(param_26, param_27, param_28, param_29, param_30, param_31);
    float param_32 = _6515;
    dark = fast::max(dark, fill(param_32, fine));
    float3 param_33 = base;
    float3 param_34 = float3(0.04500000178813934326171875, 0.0350000001490116119384765625, 0.0419999994337558746337890625) * value;
    float param_35 = dark * smoothstep(0.20000000298023223876953125, 0.60000002384185791015625, bone);
    return cover(param_33, param_34, param_35);
}

static inline __attribute__((always_inline))
float3 stone(thread const float3& base, thread const float2& p, thread const float2& at, thread const float& radius, thread const float3& tone, thread float& gleam, thread float3& sparkle, thread float& glitter, thread float& fine)
{
    float2 q = p - at;
    float d = length(q) - radius;
    if (d > fine)
    {
        return base;
    }
    float facet = floor((precise::atan2(q.y, q.x) + 3.141590118408203125) * 1.27323949337005615234375);
    float3 param = float3(facet, at);
    float _6237 = grain(param);
    float glow = (0.550000011920928955078125 + (0.75 * _6237)) + (0.5 * step(length(q), 0.4199999868869781494140625 * radius));
    float param_1 = d;
    float cover_1 = fill(param_1, fine);
    gleam = fast::max(gleam, 2.400000095367431640625 * cover_1);
    if (cover_1 > glitter)
    {
        glitter = cover_1;
        float3 param_2 = float3(facet, at.yx);
        float _6268 = grain(param_2);
        float3 param_3 = float3(at, facet);
        float _6275 = grain(param_3);
        sparkle = float3(_6268, _6275, 0.5) - float3(0.5);
    }
    return mix(base, tone * glow, float3(cover_1));
}

static inline __attribute__((always_inline))
float lowerRim(thread const float& x)
{
    return 841.79998779296875 - ((0.01200000010430812835693359375 * (x - 33.0)) * (x - 33.0));
}

static inline __attribute__((always_inline))
void flakes(thread const float2& p, thread const float& density, thread float& cover_1, thread float& gleam, thread float3& sparkle, thread float& glitter, thread float& fine)
{
    float3 param = float3(p * 0.699999988079071044921875, 2.0);
    float3 param_1 = float3(p * 0.699999988079071044921875, 8.0);
    float2 at = (p * density) + (float2(tissue(param), tissue(param_1)) * 0.60000002384185791015625);
    float2 cell = floor(at);
    float near = 1.0 - smoothstep(0.3499999940395355224609375, 1.10000002384185791015625, (2.0 * fine) * density);
    float3 param_2 = float3(cell, 1.0);
    float _3051 = grain(param_2);
    float3 param_3 = float3(cell, 2.0);
    float _3057 = grain(param_3);
    float3 param_4 = float3(cell, 3.0);
    float _3063 = grain(param_4);
    float3 tilt = float3(_3051, _3057, _3063) - float3(0.5);
    cover_1 *= (1.0 - (smoothstep(0.2800000011920928955078125, 0.5, length((fract(at) - float2(0.5)) - (tilt.yz * 0.300000011920928955078125))) * near));
    if ((cover_1 * near) > glitter)
    {
        glitter = cover_1 * near;
        sparkle = tilt;
    }
    float param_5 = 0.550000011920928955078125;
    float param_6 = cover_1 * (1.0 - (0.5 * near));
    shine(param_5, param_6, gleam);
}

static inline __attribute__((always_inline))
float star(thread const float2& p, thread const float& radius)
{
    float angle = precise::atan2(p.x, -p.y);
    angle = abs(mod(angle + 0.6283185482025146484375, 1.256637096405029296875) - 0.6283185482025146484375);
    float2 q = (float2(sin(angle), cos(angle)) * length(p)) - float2(0.0, radius);
    float2 way = (float2(0.5877850055694580078125, 0.809017002582550048828125) * (0.4199999868869781494140625 * radius)) - float2(0.0, radius);
    return dot(q, fast::normalize(float2(-way.y, way.x)));
}

static inline __attribute__((always_inline))
float heart(thread float2& p, thread const float& size)
{
    p = (float2(abs(p.x), -p.y) / float2(size)) + float2(0.0, 0.3499999940395355224609375);
    float _6087;
    if ((p.x + p.y) > 1.0)
    {
        _6087 = length(p - float2(0.25, 0.75)) - 0.353552997112274169921875;
    }
    else
    {
        _6087 = fast::min(length(p - float2(0.0, 1.0)), length(p - float2(0.5 * fast::max(p.x + p.y, 0.0)))) * sign(p.x - p.y);
    }
    float d = _6087;
    return d * size;
}

static inline __attribute__((always_inline))
float diamond(thread float2& p, thread const float2& radius)
{
    p = abs(p) / radius;
    return (((p.x + p.y) - 1.0) * fast::min(radius.x, radius.y)) * 0.800000011920928955078125;
}

static inline __attribute__((always_inline))
float3 facePaint(thread float3& base, thread const float2& p, thread const int& motif, thread const float& side, thread const float& value, thread const int& layer, thread float& gleam, thread float3& sparkle, thread float& glitter, thread float& fine, constant Draw& _3106)
{
    float2 q = float2(side * p.x, p.y);
    float3 paint = _3106.zones[5].xyz * value;
    bool left = side > 0.0;
    if (layer == 0)
    {
        if (motif == 8)
        {
            float2 param = q;
            float3 param_1 = base;
            float3 param_2 = float3(0.930000007152557373046875, 0.920000016689300537109375, 0.89999997615814208984375) * value;
            float param_3 = brushed(param);
            base = cover(param_1, param_2, param_3);
        }
        if (motif == 9)
        {
            float2 param_4 = q;
            float3 param_5 = base;
            float3 param_6 = float3(0.930000007152557373046875, 0.920000016689300537109375, 0.89999997615814208984375) * value;
            float param_7 = brushed(param_4);
            base = cover(param_5, param_6, param_7);
            float2 grid = float2((p.x / 13.0) + (p.y / 21.0), (p.x / 13.0) - (p.y / 21.0));
            float check = mod(floor(grid.x) + floor(grid.y), 2.0);
            if (left)
            {
                float2 param_8 = q;
                float3 param_9 = base;
                float3 param_10 = mix(paint, float3(0.04500000178813934326171875, 0.0350000001490116119384765625, 0.0419999994337558746337890625) * value, float3(check));
                float param_11 = brushed(param_8);
                base = cover(param_9, param_10, param_11);
            }
        }
        bool _6627 = motif == 10;
        bool _6635;
        if (!_6627)
        {
            _6635 = (motif == 11) && left;
        }
        else
        {
            _6635 = _6627;
        }
        if (_6635)
        {
            float3 param_12 = base;
            float2 param_13 = p;
            float2 param_14 = q;
            float param_15 = value;
            float3 _6646 = skull(param_12, param_13, param_14, param_15, fine);
            base = _6646;
        }
        if (motif == 12)
        {
            float2 param_16 = q;
            float3 param_17 = base;
            float3 param_18 = float3(0.930000007152557373046875, 0.920000016689300537109375, 0.89999997615814208984375) * value;
            float param_19 = brushed(param_16);
            base = cover(param_17, param_18, param_19);
            float eye = length((p - float2(34.0, 838.0)) / float2(1.0, 0.7200000286102294921875)) - 17.0;
            float3 param_20 = float3(p * 0.1599999964237213134765625, 6.0);
            float ragged = 2.0 * tissue(param_20);
            float2 param_21 = p;
            float2 param_22 = float2(33.0, 838.0);
            float2 param_23 = float2(36.0, 794.0);
            float param_24 = 10.0;
            float param_25 = 0.100000001490116119384765625;
            eye = fast::min(eye, stroke(param_21, param_22, param_23, param_24, param_25));
            float2 param_26 = p;
            float2 param_27 = float2(36.0, 840.0);
            float2 param_28 = float2(41.0, 893.0);
            float param_29 = 9.0;
            float param_30 = 0.100000001490116119384765625;
            eye = fast::min(eye, stroke(param_26, param_27, param_28, param_29, param_30));
            float2 param_31 = p;
            float2 param_32 = float2(42.0, 838.0);
            float2 param_33 = float2(80.0, 826.0);
            float param_34 = 8.0;
            float param_35 = 0.100000001490116119384765625;
            eye = fast::min(eye, stroke(param_31, param_32, param_33, param_34, param_35));
            float param_36 = eye + ragged;
            float3 param_37 = base;
            float3 param_38 = float3(0.04500000178813934326171875, 0.0350000001490116119384765625, 0.0419999994337558746337890625) * value;
            float param_39 = fill(param_36, fine);
            base = cover(param_37, param_38, param_39);
        }
        if (motif == 15)
        {
            float2 d = (p - float2(44.0, 838.0)) * float2(mix(0.550000011920928955078125, 1.0, smoothstep(44.0, 70.0, p.x)), 1.0);
            float r = length(d);
            float angle = (precise::atan2(d.y, d.x) * 12.0) / 6.283185482025146484375;
            float spoke = abs(fract(angle) - 0.5);
            float ring = (r / (1.0 + (0.0900000035762786865234375 * cos(fract(angle) * 6.283185482025146484375)))) / 7.5;
            float line = fast::min((r * (0.5 - spoke)) * 0.52359998226165771484375, (abs(fract(ring) - 0.5) * 7.5) + ((ring < 0.699999988079071044921875) ? 9.0 : 0.0));
            float shape = step(-0.4000000059604644775390625, d.x + (0.60000002384185791015625 * abs(d.y))) * (1.0 - smoothstep(38.0, 41.0, r));
            if (left)
            {
                float param_40 = line - 0.36000001430511474609375;
                float3 param_41 = base;
                float3 param_42 = paint;
                float param_43 = shape * fill(param_40, fine);
                base = cover(param_41, param_42, param_43);
            }
        }
        if (motif == 17)
        {
            float2 grid_1 = (float2x2(float2(0.707099974155426025390625, -0.707099974155426025390625), float2(0.707099974155426025390625)) * q) / float2(4.599999904632568359375);
            float param_44 = (length(fract(grid_1) - float2(0.5)) - 0.300000011920928955078125) * 4.599999904632568359375;
            float dots = fill(param_44, fine) * (1.0 - smoothstep(0.5, 1.39999997615814208984375, fine));
            float2 param_45 = p;
            float shade = smoothstep(8.0, 34.0, p.x) * (1.0 - smoothstep(-3.0, 0.0, lipEdge(param_45)));
            float3 param_46 = base;
            float3 param_47 = paint;
            float param_48 = (((0.85000002384185791015625 * dots) * shade) * step(p.y, 952.0)) * step(760.0, p.y);
            base = cover(param_46, param_47, param_48);
        }
        if (motif == 19)
        {
            float2 cell = p / float2(7.0, 5.19999980926513671875);
            float odd = mod(floor(cell.y), 2.0);
            float2 local = float2(fract(cell.x + (0.5 * odd)) - 0.5, fract(cell.y));
            float rim = length(float2(local.x * 7.0, (local.y * 5.19999980926513671875) - 1.0));
            float place = fast::max(smoothstep(48.0, 62.0, p.x + ((0.3499999940395355224609375 * abs(p.y - 846.0)) * step(p.y, 846.0))) * (1.0 - smoothstep(878.0, 896.0, p.y + (0.20000000298023223876953125 * (p.x - 60.0)))), 0.0);
            float3 param_49 = float3(floor(cell), 3.0);
            float _6944 = grain(param_49);
            place *= (smoothstep(772.0, 790.0, p.y) * smoothstep(-0.3499999940395355224609375, 0.25, place - (0.5 * _6944)));
            float3 param_50 = float3(floor(cell + float2(0.5 * odd, 0.0)), 8.0);
            float _6968 = grain(param_50);
            float3 tone = mix(paint, _3106.zones[5].zyx * value, float3(0.3499999940395355224609375 * _6968));
            float3 param_51 = base;
            float3 param_52 = tone * (0.64999997615814208984375 + (0.119999997317790985107421875 * rim));
            float param_53 = 0.85000002384185791015625 * place;
            base = cover(param_51, param_52, param_53);
            float param_54 = 1.7999999523162841796875;
            float param_55 = place;
            shine(param_54, param_55, gleam);
        }
        if (motif == 22)
        {
            float upper = length(((p - float2(56.0, 822.0)) * float2x2(float2(0.86000001430511474609375, -0.5), float2(0.5, 0.86000001430511474609375))) / float2(1.0, 0.560000002384185791015625)) - 27.0;
            float lower = length(((p - float2(50.0, 858.0)) * float2x2(float2(0.86000001430511474609375, 0.5), float2(-0.5, 0.86000001430511474609375))) / float2(1.0, 0.62000000476837158203125)) - 16.0;
            float wing = fast::min(upper, lower);
            float rim_1 = wing + 3.400000095367431640625;
            float vein = (abs(fract(precise::atan2(p.y - 840.0, p.x - 22.0) * 4.599999904632568359375) - 0.5) * length(p - float2(22.0, 840.0))) * 0.2199999988079071044921875;
            float param_56 = wing;
            float3 param_57 = base;
            float3 param_58 = mix(paint, (paint * 0.3499999940395355224609375) + (float3(0.604499995708465576171875, 0.597999989986419677734375, 0.584999978542327880859375) * value), float3(smoothstep(-26.0, -6.0, wing) * 0.60000002384185791015625));
            float param_59 = fill(param_56, fine);
            base = cover(param_57, param_58, param_59);
            float param_60 = wing;
            float param_61 = -rim_1;
            float param_62 = vein - 0.4199999868869781494140625;
            float dark = fill(param_60, fine) * fast::max(fill(param_61, fine), fill(param_62, fine) * step(-24.0, wing));
            float3 param_63 = base;
            float3 param_64 = float3(0.04500000178813934326171875, 0.0350000001490116119384765625, 0.0419999994337558746337890625) * value;
            float param_65 = dark;
            base = cover(param_63, param_64, param_65);
            float param_66 = wing;
            float param_67 = (length(fract(p / float2(5.0)) - float2(0.5)) - 0.1599999964237213134765625) * 5.0;
            float3 param_68 = base;
            float3 param_69 = float3(0.930000007152557373046875, 0.920000016689300537109375, 0.89999997615814208984375) * value;
            float param_70 = ((fill(param_66, fine) * fill(param_67, fine)) * smoothstep(-3.0, -2.599999904632568359375, wing)) * step(wing, -0.89999997615814208984375);
            base = cover(param_68, param_69, param_70);
            float param_71 = wing;
            float param_72 = 0.60000002384185791015625;
            float param_73 = fill(param_71, fine);
            shine(param_72, param_73, gleam);
        }
        return base;
    }
    if (motif == 1)
    {
        for (int i = 0; i < 6; i++)
        {
            float t = float(i) / 5.0;
            float x = mix(26.0, 53.0, t);
            float3 param_74 = base;
            float2 param_75 = p;
            float2 param_76 = float2(x, (847.5 - ((7.0 * t) * t)) + (2.400000095367431640625 * sin(3.141590118408203125 * t)));
            float param_77 = (i == 2) ? 1.5 : 1.10000002384185791015625;
            float3 param_78 = _3106.zones[5].xyz;
            float3 _7175 = stone(param_74, param_75, param_76, param_77, param_78, gleam, sparkle, glitter, fine);
            base = _7175;
        }
        float3 param_79 = base;
        float2 param_80 = p;
        float2 param_81 = float2(20.0, 843.0);
        float param_82 = 1.2999999523162841796875;
        float3 param_83 = _3106.zones[5].xyz;
        float3 _7189 = stone(param_79, param_80, param_81, param_82, param_83, gleam, sparkle, glitter, fine);
        base = _7189;
        float3 param_84 = base;
        float2 param_85 = p;
        float2 param_86 = float2(59.0, 836.0);
        float param_87 = 1.7000000476837158203125;
        float3 param_88 = _3106.zones[5].xyz;
        float3 _7203 = stone(param_84, param_85, param_86, param_87, param_88, gleam, sparkle, glitter, fine);
        base = _7203;
    }
    if (motif == 2)
    {
        float param_89 = fast::clamp(p.x, 20.0, 44.0);
        float below = p.y - lowerRim(param_89);
        float param_90 = p.x;
        float param_91 = 20.0;
        float param_92 = 28.0;
        float param_93 = 44.0;
        float param_94 = 52.0;
        float3 param_95 = float3(p.x * 0.4000000059604644775390625, 0.0, 2.0);
        float fall = (between(param_90, param_91, param_92, param_93, param_94) * smoothstep(0.0, 2.0, below)) * (1.0 - smoothstep(4.0, 34.0, below + (9.0 * tissue(param_95))));
        float2 cell_1 = floor(p * 0.89999997615814208984375);
        float3 param_96 = float3(cell_1, 5.0);
        float _7254 = grain(param_96);
        float flake = step(1.0 - (0.949999988079071044921875 * fall), _7254);
        float2 param_97 = p;
        float param_98 = 0.89999997615814208984375;
        float param_99 = flake * step(0.0199999995529651641845703125, fall);
        flakes(param_97, param_98, param_99, gleam, sparkle, glitter, fine);
        float3 param_100 = float3(cell_1, 6.0);
        float _7271 = grain(param_100);
        float3 param_101 = base;
        float3 param_102 = paint * (0.800000011920928955078125 + (0.60000002384185791015625 * _7271));
        float param_103 = 0.949999988079071044921875 * flake;
        base = cover(param_101, param_102, param_103);
    }
    if (motif == 3)
    {
        float2 param_104 = p - float2(54.0, 855.0);
        float param_105 = 6.0;
        float2 param_106 = p - float2(65.0, 846.0);
        float param_107 = 4.19999980926513671875;
        float2 param_108 = p - float2(43.0, 859.0);
        float param_109 = 3.400000095367431640625;
        float d_1 = fast::min(star(param_104, param_105), fast::min(star(param_106, param_107), star(param_108, param_109)));
        float param_110 = d_1;
        float3 param_111 = base;
        float3 param_112 = paint;
        float param_113 = fill(param_110, fine);
        base = cover(param_111, param_112, param_113);
        float param_114 = d_1;
        float param_115 = 0.699999988079071044921875;
        float param_116 = fill(param_114, fine);
        shine(param_115, param_116, gleam);
    }
    if (motif == 4)
    {
        float2 param_117 = p - float2(54.0, 857.0);
        float param_118 = 7.0;
        float _7334 = heart(param_117, param_118);
        float d_2 = _7334;
        float param_119 = d_2;
        float3 param_120 = base;
        float3 param_121 = paint;
        float param_122 = fill(param_119, fine);
        base = cover(param_120, param_121, param_122);
    }
    if (motif == 5)
    {
        float2 cell_2 = floor(p / float2(5.0));
        float3 param_123 = float3(cell_2, 1.0 + side);
        float _7364 = grain(param_123);
        float3 param_124 = float3(cell_2, 2.0);
        float _7370 = grain(param_124);
        float2 at = ((cell_2 + float2(0.25)) + (float2(_7364, _7370) * 0.5)) * 5.0;
        float place_1 = 1.0 - smoothstep(0.75, 1.0, length((p - float2(22.0, 858.0)) / float2(46.0, 14.0)));
        float3 param_125 = float3(cell_2, 4.0);
        float _7391 = grain(param_125);
        float size = 0.550000011920928955078125 + (0.699999988079071044921875 * _7391);
        float param_126 = length(p - at) - size;
        float3 param_127 = float3(cell_2, 7.0);
        float _7408 = grain(param_127);
        float _dot = (fill(param_126, fine) * step(0.3499999940395355224609375, _7408)) * step(0.300000011920928955078125, place_1);
        float3 param_128 = base;
        float3 param_129 = paint;
        float param_130 = _dot;
        base = cover(param_128, param_129, param_130);
        float param_131 = 1.2000000476837158203125;
        float param_132 = _dot;
        shine(param_131, param_132, gleam);
    }
    if (motif == 6)
    {
        float3 param_133 = float3(p * 0.5, 1.0);
        float param_134 = fast::max((abs((p.y - 855.0) - (0.100000001490116119384765625 * (p.x - 42.0))) - 4.19999980926513671875) - (0.699999988079071044921875 * tissue(param_133)), abs(p.x - 43.0) - 15.0);
        float3 param_135 = base;
        float3 param_136 = paint;
        float param_137 = fill(param_134, fine);
        base = cover(param_135, param_136, param_137);
    }
    if (motif == 7)
    {
        float3 param_138 = float3(p * float2(0.0500000007450580596923828125, 0.4000000059604644775390625), 1.0);
        float ragged_1 = 5.0 * tissue(param_138);
        float param_139 = fast::max((abs((p.y - 837.0) + (0.0500000007450580596923828125 * p.x)) - 14.0) + (0.4000000059604644775390625 * ragged_1), (p.x - 84.0) + (3.0 * ragged_1));
        float3 param_140 = base;
        float3 param_141 = paint;
        float param_142 = fill(param_139, fine);
        base = cover(param_140, param_141, param_142);
    }
    if (motif == 8)
    {
        float2 param_143 = p - float2(34.0, 838.0);
        float2 param_144 = float2(9.0, 36.0);
        float _7514 = diamond(param_143, param_144);
        float eye_1 = fast::min(_7514, 9.0);
        float param_145 = eye_1;
        float3 param_146 = base;
        float3 param_147 = paint;
        float param_148 = fill(param_145, fine);
        base = cover(param_146, param_147, param_148);
        float3 red = float3(0.800000011920928955078125, 0.070000000298023223876953125, 0.07999999821186065673828125) * value;
        float nose = length((p - float2(0.0, 871.0)) / float2(1.0, 0.920000016689300537109375)) - 13.0;
        float param_149 = nose;
        float3 param_150 = base;
        float3 param_151 = red;
        float param_152 = fill(param_149, fine);
        base = cover(param_150, param_151, param_152);
        float param_153 = nose;
        float param_154 = 1.60000002384185791015625;
        float param_155 = fill(param_153, fine);
        shine(param_154, param_155, gleam);
        float smile = length((p - float2(0.0, 908.0 - ((0.00650000013411045074462890625 * p.x) * p.x))) / float2(1.0, 0.36000001430511474609375)) - 42.0;
        float param_156 = smile;
        float2 param_157 = p;
        float param_158 = abs(lipEdge(param_157)) - 0.5;
        float3 param_159 = base;
        float3 param_160 = red;
        float param_161 = fill(param_156, fine) * (1.0 - fill(param_158, fine));
        base = cover(param_159, param_160, param_161);
        float param_162 = abs(smile) - 0.60000002384185791015625;
        float2 param_163 = p;
        float param_164 = abs(lipEdge(param_163)) - 0.4000000059604644775390625;
        float3 param_165 = base;
        float3 param_166 = float3(0.04500000178813934326171875, 0.0350000001490116119384765625, 0.0419999994337558746337890625) * value;
        float param_167 = fast::max(fill(param_162, fine), 0.89999997615814208984375 * fill(param_164, fine));
        base = cover(param_165, param_166, param_167);
    }
    if (motif == 9)
    {
        float2 param_168 = p;
        float2 param_169 = float2(34.0, 851.0);
        float2 param_170 = float2(34.0, 860.0);
        float param_171 = 0.20000000298023223876953125;
        float param_172 = 2.7999999523162841796875;
        float tear = stroke(param_168, param_169, param_170, param_171, param_172);
        if (!left)
        {
            float param_173 = tear;
            float2 param_174 = p - float2(34.0, 838.0);
            float2 param_175 = float2(6.0, 30.0);
            float _7638 = diamond(param_174, param_175);
            float param_176 = _7638;
            float2 param_177 = p - float2(34.0, 838.0);
            float2 param_178 = float2(4.599999904632568359375, 27.0);
            float _7646 = diamond(param_177, param_178);
            float param_179 = _7646;
            float3 param_180 = base;
            float3 param_181 = float3(0.04500000178813934326171875, 0.0350000001490116119384765625, 0.0419999994337558746337890625) * value;
            float param_182 = fast::max(fill(param_173, fine), fill(param_176, fine) * (1.0 - fill(param_179, fine)));
            base = cover(param_180, param_181, param_182);
        }
        float2 param_183 = p;
        float3 param_184 = base;
        float3 param_185 = select(float3(0.7200000286102294921875, 0.0500000007450580596923828125, 0.0900000035762786865234375), float3(0.04500000178813934326171875, 0.0350000001490116119384765625, 0.0419999994337558746337890625), bool3(left)) * value;
        float param_186 = smoothstep(-0.60000002384185791015625, 0.60000002384185791015625, lipEdge(param_183));
        base = cover(param_184, param_185, param_186);
    }
    if (motif == 12)
    {
        float2 param_187 = p;
        float2 param_188 = p;
        float2 param_189 = float2(17.0, 903.0);
        float2 param_190 = float2(34.0, 918.0);
        float param_191 = 2.400000095367431640625;
        float param_192 = 0.100000001490116119384765625;
        float mouth = fast::min(-lipEdge(param_187), stroke(param_188, param_189, param_190, param_191, param_192));
        float2 param_193 = p;
        float2 param_194 = float2(12.0, 918.0);
        float2 param_195 = float2(13.0, 936.0);
        float param_196 = 2.0;
        float param_197 = 0.100000001490116119384765625;
        float param_198 = fast::min(mouth, stroke(param_193, param_194, param_195, param_196, param_197));
        float3 param_199 = base;
        float3 param_200 = float3(0.04500000178813934326171875, 0.0350000001490116119384765625, 0.0419999994337558746337890625) * value;
        float param_201 = fill(param_198, fine);
        base = cover(param_199, param_200, param_201);
    }
    if (motif == 13)
    {
        float nose_1 = fast::max(length((p - float2(0.0, 873.0)) / float2(1.25, 1.0)) - 7.5, ((0.62000000476837158203125 * p.x) + p.y) - 881.5);
        float param_202 = nose_1;
        float param_203 = fast::max(p.x - 0.550000011920928955078125, abs(p.y - 887.0) - 7.5);
        float ink = fast::max(fill(param_202, fine), fill(param_203, fine));
        for (int i_1 = 0; i_1 < 3; i_1++)
        {
            float y = 884.0 + (5.0 * float(i_1));
            float2 param_204 = p;
            float2 param_205 = float2(29.0, y);
            float2 param_206 = float2(74.0, (y - 13.0) + (9.0 * float(i_1)));
            float param_207 = 0.75;
            float param_208 = 0.0500000007450580596923828125;
            float param_209 = stroke(param_204, param_205, param_206, param_207, param_208);
            ink = fast::max(ink, fill(param_209, fine));
            float param_210 = length(p - float2(17.0 + (4.0 * float(spvSMod(i_1, 2))), 882.5 + (3.7999999523162841796875 * float(i_1)))) - 0.85000002384185791015625;
            ink = fast::max(ink, fill(param_210, fine));
        }
        float3 param_211 = base;
        float3 param_212 = paint;
        float param_213 = ink;
        base = cover(param_211, param_212, param_213);
    }
    if (motif == 14)
    {
        float row = floor(p.y / 10.0);
        float3 param_214 = float3(row, 1.0, 4.0);
        float _7836 = grain(param_214);
        float shift = (0.5 * mod(row, 2.0)) + (0.25 * _7836);
        float2 cell_3 = float2(floor((p.x / 11.5) + shift), row);
        float3 param_215 = float3(cell_3, 1.0);
        float _7858 = grain(param_215);
        float3 param_216 = float3(cell_3, 2.0);
        float _7864 = grain(param_216);
        float2 at_1 = (((cell_3 + float2(0.36000001430511474609375, 0.3400000035762786865234375)) + (float2(0.2800000011920928955078125, 0.319999992847442626953125) * float2(_7858, _7864))) - float2(shift, 0.0)) * float2(11.5, 10.0);
        float2 d_3 = p - at_1;
        float place_2 = ((fast::max(smoothstep(50.0, 66.0, p.x), 1.0 - smoothstep(786.0, 802.0, p.y - (0.1500000059604644775390625 * p.x))) * step(762.0, p.y)) * step(p.y, 920.0)) * step(p.x, 104.0);
        float3 param_217 = float3(cell_3, 3.0);
        float _7912 = grain(param_217);
        float size_1 = 2.099999904632568359375 + (1.89999997615814208984375 * _7912);
        float3 param_218 = float3(p * 0.4199999868869781494140625, 5.0);
        float r_1 = length(d_3 * float2(1.0, 1.25)) + (1.10000002384185791015625 * tissue(param_218));
        float3 param_219 = float3(cell_3, 9.0);
        float _7942 = grain(param_219);
        float gap = step(0.0, sin((3.0 * precise::atan2(d_3.y, d_3.x)) + (6.30000019073486328125 * _7942)) + 0.62000000476837158203125);
        float3 param_220 = float3(cell_3, 6.0);
        float _7955 = grain(param_220);
        float shown = step(0.5, place_2 * (0.550000011920928955078125 + (0.60000002384185791015625 * _7955)));
        float param_221 = r_1 - size_1;
        float3 param_222 = base;
        float3 param_223 = paint;
        float param_224 = (0.75 * shown) * fill(param_221, fine);
        base = cover(param_222, param_223, param_224);
        float param_225 = abs(r_1 - size_1) - 0.85000002384185791015625;
        float3 param_226 = base;
        float3 param_227 = float3(0.04500000178813934326171875, 0.0350000001490116119384765625, 0.0419999994337558746337890625) * value;
        float param_228 = (shown * gap) * fill(param_225, fine);
        base = cover(param_226, param_227, param_228);
    }
    if ((motif == 15) && left)
    {
        float param_229 = fast::max(p.x - 60.90000152587890625, fast::max(60.299999237060546875 - p.x, abs(p.y - 884.0) - 9.0));
        float ink_1 = fill(param_229, fine);
        float2 body = p - float2(60.59999847412109375, 896.0);
        float param_230 = length(body / float2(0.85000002384185791015625, 1.0)) - 2.900000095367431640625;
        float param_231 = length(body + float2(0.0, -3.7000000476837158203125)) - 1.60000002384185791015625;
        ink_1 = fast::max(ink_1, fast::max(fill(param_230, fine), fill(param_231, fine)));
        for (int i_2 = 0; i_2 < 4; i_2++)
        {
            float a = (-2.599999904632568359375) + (1.89999997615814208984375 * float(i_2));
            float x_1 = abs(body.x);
            float2 param_232 = float2(x_1, body.y);
            float2 param_233 = float2(1.0, 1.39999997615814208984375);
            float2 param_234 = float2(5.19999980926513671875, a);
            float param_235 = 0.3499999940395355224609375;
            float param_236 = 0.300000011920928955078125;
            float2 param_237 = float2(x_1, body.y);
            float2 param_238 = float2(5.19999980926513671875, a);
            float2 param_239 = float2(7.0, a + 3.2000000476837158203125);
            float param_240 = 0.300000011920928955078125;
            float param_241 = 0.0500000007450580596923828125;
            float param_242 = fast::min(stroke(param_232, param_233, param_234, param_235, param_236), stroke(param_237, param_238, param_239, param_240, param_241));
            ink_1 = fast::max(ink_1, fill(param_242, fine));
        }
        float3 param_243 = base;
        float3 param_244 = paint;
        float param_245 = ink_1;
        base = cover(param_243, param_244, param_245);
    }
    if (motif == 16)
    {
        float line_1 = 902.5 - ((0.0041999998502433300018310546875 * p.x) * p.x);
        float param_246 = fast::max(abs(p.y - line_1) - 0.75, p.x - 54.0);
        float ink_2 = fill(param_246, fine);
        float gap_1 = (abs(fract((p.x / 7.5) + 0.5) - 0.5) * 7.5) + (0.100000001490116119384765625 * abs(p.y - line_1));
        float param_247 = fast::max(fast::max(gap_1 - 0.550000011920928955078125, abs(p.y - line_1) - 6.5), p.x - 52.0);
        ink_2 = fast::max(ink_2, fill(param_247, fine));
        base *= mix(float3(1.0), float3(0.86000001430511474609375, 0.60000002384185791015625, 0.579999983310699462890625), float3(0.699999988079071044921875 * (1.0 - smoothstep(0.0, 9.0, fast::max(abs(p.y - line_1) - 1.0, p.x - 52.0)))));
        float3 param_248 = base;
        float3 param_249 = paint;
        float param_250 = ink_2;
        base = cover(param_248, param_249, param_250);
    }
    if (motif == 17)
    {
        float param_251 = abs(length((p - float2(-6.0, 852.0)) / float2(0.819999992847442626953125, 1.0)) - 98.0) - 1.2000000476837158203125;
        float ink_3 = fill(param_251, fine) * step(872.0, p.y);
        float _8206;
        if (left)
        {
            float2 param_252 = p;
            float2 param_253 = float2(9.0, 846.0);
            float2 param_254 = float2(13.0, 872.0);
            float param_255 = 0.20000000298023223876953125;
            float param_256 = 0.89999997615814208984375;
            float param_257 = stroke(param_252, param_253, param_254, param_255, param_256);
            _8206 = fill(param_257, fine);
        }
        else
        {
            _8206 = 0.0;
        }
        ink_3 = fast::max(ink_3, _8206);
        float2 param_258 = p;
        float param_259 = abs(lipEdge(param_258)) - 0.60000002384185791015625;
        ink_3 = fast::max(ink_3, fill(param_259, fine));
        float3 param_260 = base;
        float3 param_261 = float3(0.04500000178813934326171875, 0.0350000001490116119384765625, 0.0419999994337558746337890625) * value;
        float param_262 = ink_3;
        base = cover(param_260, param_261, param_262);
        if (left)
        {
            float2 param_263 = p;
            float2 param_264 = float2(37.0, 847.0);
            float2 param_265 = float2(38.0, 862.0);
            float param_266 = 0.20000000298023223876953125;
            float param_267 = 4.400000095367431640625;
            float tear_1 = fast::min(stroke(param_263, param_264, param_265, param_266, param_267), length(p - float2(38.0, 863.0)) - 4.400000095367431640625);
            float param_268 = tear_1;
            float3 param_269 = base;
            float3 param_270 = float3(0.4199999868869781494140625, 0.7400000095367431640625, 0.949999988079071044921875) * value;
            float param_271 = fill(param_268, fine);
            base = cover(param_269, param_270, param_271);
            float param_272 = abs(tear_1) - 0.550000011920928955078125;
            float3 param_273 = base;
            float3 param_274 = float3(0.04500000178813934326171875, 0.0350000001490116119384765625, 0.0419999994337558746337890625) * value;
            float param_275 = fill(param_272, fine);
            base = cover(param_273, param_274, param_275);
            float param_276 = length(p - float2(39.799999237060546875, 861.5)) - 1.0;
            float3 param_277 = base;
            float3 param_278 = float3(0.930000007152557373046875, 0.920000016689300537109375, 0.89999997615814208984375) * value;
            float param_279 = fill(param_276, fine);
            base = cover(param_277, param_278, param_279);
            float param_280 = tear_1;
            float param_281 = 1.2000000476837158203125;
            float param_282 = fill(param_280, fine);
            shine(param_281, param_282, gleam);
        }
    }
    if (motif == 18)
    {
        float2 param_283 = q;
        float2 param_284 = float2(24.0, 758.0);
        float2 param_285 = float2(16.0, 786.0);
        float2 param_286 = float2(26.0, 806.0);
        float2 param_287 = float2(13.0, 832.0);
        float param_288 = 1.10000002384185791015625;
        float _8325 = crack(param_283, param_284, param_285, param_286, param_287, param_288);
        float seam = _8325;
        float2 param_289 = q;
        float2 param_290 = float2(13.0, 828.0);
        float2 param_291 = float2(18.0, 850.0);
        float2 param_292 = float2(38.0, 866.0);
        float2 param_293 = float2(34.0, 890.0);
        float param_294 = 0.949999988079071044921875;
        float _8339 = crack(param_289, param_290, param_291, param_292, param_293, param_294);
        seam = fast::min(seam, _8339);
        float2 param_295 = q;
        float2 param_296 = float2(33.0, 862.0);
        float2 param_297 = float2(56.0, 860.0);
        float2 param_298 = float2(70.0, 874.0);
        float2 param_299 = float2(90.0, 868.0);
        float param_300 = 0.85000002384185791015625;
        float _8353 = crack(param_295, param_296, param_297, param_298, param_299, param_300);
        seam = fast::min(seam, _8353);
        float2 param_301 = q;
        float2 param_302 = float2(20.0, 796.0);
        float2 param_303 = float2(38.0, 800.0);
        float2 param_304 = float2(54.0, 788.0);
        float2 param_305 = float2(74.0, 794.0);
        float param_306 = 0.75;
        float _8368 = crack(param_301, param_302, param_303, param_304, param_305, param_306);
        seam = fast::min(seam, _8368);
        float2 param_307 = q;
        float2 param_308 = float2(-70.0, 912.0);
        float2 param_309 = float2(-48.0, 904.0);
        float2 param_310 = float2(-38.0, 918.0);
        float2 param_311 = float2(-20.0, 936.0);
        float param_312 = 0.89999997615814208984375;
        float _8388 = crack(param_307, param_308, param_309, param_310, param_311, param_312);
        seam = fast::min(seam, _8388);
        base *= (1.0 - (0.3499999940395355224609375 * (1.0 - smoothstep(0.20000000298023223876953125, 1.60000002384185791015625, seam))));
        float3 param_313 = float3(p * 0.60000002384185791015625, 3.0);
        float param_314 = seam;
        float3 param_315 = base;
        float3 param_316 = paint * (1.0 + (0.5 * tissue(param_313)));
        float param_317 = fill(param_314, fine);
        base = cover(param_315, param_316, param_317);
        float param_318 = seam;
        float param_319 = 2.400000095367431640625;
        float param_320 = fill(param_318, fine);
        shine(param_319, param_320, gleam);
    }
    if (motif == 20)
    {
        float drop = left ? 33.0 : 19.0;
        float2 param_321 = p;
        float2 param_322 = float2(19.0, 905.0);
        float2 param_323 = float2(21.0, 912.0 + drop);
        float param_324 = 0.550000011920928955078125;
        float param_325 = 0.949999988079071044921875;
        float run = fast::min(stroke(param_321, param_322, param_323, param_324, param_325), length(p - float2(21.0, 912.0 + drop)) - 1.35000002384185791015625);
        float2 param_326 = p;
        float2 param_327 = float2(10.0, 921.0);
        float2 param_328 = float2(10.5, 921.0 + (left ? 9.0 : 16.0));
        float param_329 = 0.5;
        float param_330 = 0.800000011920928955078125;
        run = fast::min(run, stroke(param_326, param_327, param_328, param_329, param_330));
        float param_331 = run;
        float2 param_332 = p;
        float3 param_333 = base;
        float3 param_334 = paint;
        float param_335 = fast::max(fill(param_331, fine), 0.85000002384185791015625 * smoothstep(-0.800000011920928955078125, 1.2000000476837158203125, lipEdge(param_332)));
        base = cover(param_333, param_334, param_335);
        float param_336 = run;
        float param_337 = 1.7999999523162841796875;
        float param_338 = fill(param_336, fine);
        shine(param_337, param_338, gleam);
        float2 param_339 = p;
        float2 param_340 = float2(34.0, 845.0);
        float2 param_341 = float2(22.0, 13.0);
        base *= mix(float3(1.0), float3(0.62000000476837158203125, 0.4000000059604644775390625, 0.4199999868869781494140625), float3(0.75 * spot(param_339, param_340, param_341)));
    }
    if ((motif == 21) && left)
    {
        float2 b = p - float2(38.0, 838.0);
        float _8518;
        if (b.y < (-6.0))
        {
            _8518 = 5.0;
        }
        else
        {
            _8518 = (b.y < 12.0) ? 0.0 : (-5.0);
        }
        float shift_1 = _8518;
        float _8541;
        if (b.y < (-6.0))
        {
            _8541 = mix(9.0, 6.0, (b.y + 60.0) / 54.0);
        }
        else
        {
            float _8553;
            if (b.y < 12.0)
            {
                _8553 = 7.5;
            }
            else
            {
                _8553 = mix(6.0, 0.0, (b.y - 12.0) / 38.0);
            }
            _8541 = _8553;
        }
        float line_2 = abs((b.x + (0.4199999868869781494140625 * b.y)) + shift_1) - _8541;
        float bolt = fast::max(0.89999997615814208984375 * line_2, fast::max(((-52.0) - b.y) - (0.300000011920928955078125 * b.x), b.y - 48.0));
        float param_342 = bolt - 2.0;
        float3 param_343 = base;
        float3 param_344 = float3(0.1599999964237213134765625, 0.4199999868869781494140625, 0.7799999713897705078125) * value;
        float param_345 = fill(param_342, fine);
        base = cover(param_343, param_344, param_345);
        float param_346 = bolt;
        float3 param_347 = base;
        float3 param_348 = paint;
        float param_349 = fill(param_346, fine);
        base = cover(param_347, param_348, param_349);
        float param_350 = bolt;
        float param_351 = 0.60000002384185791015625;
        float param_352 = fill(param_350, fine);
        shine(param_351, param_352, gleam);
    }
    if (motif == 23)
    {
        float t_1 = ((p.y - 862.0) + (0.119999997317790985107421875 * (p.x - 52.0))) / 5.0;
        float bar = floor(t_1 + 1.5);
        float3 param_353 = float3(p * 0.699999988079071044921875, 2.0);
        float param_354 = ((fast::max(abs(t_1) - 1.5, 0.0) * 5.0) + fast::max((abs(p.x - 54.0) - 12.0) - (0.800000011920928955078125 * tissue(param_353)), 0.0)) - 0.100000001490116119384765625;
        float shape_1 = fill(param_354, fine);
        float3 _8653;
        if (bar == 1.0)
        {
            _8653 = float3(0.930000007152557373046875, 0.920000016689300537109375, 0.89999997615814208984375) * value;
        }
        else
        {
            _8653 = paint;
        }
        float3 param_355 = base;
        float3 param_356 = _8653;
        float param_357 = shape_1;
        base = cover(param_355, param_356, param_357);
    }
    return base;
}

static inline __attribute__((always_inline))
float upperRim(thread const float& x)
{
    float inner = fast::min(x, 43.200000762939453125) - 34.59999847412109375;
    float drop = fast::clamp(x - 40.0, 0.0, 3.2000000476837158203125);
    return (834.25 + ((0.0240000002086162567138671875 * inner) * inner)) + ((0.2700000107288360595703125 * drop) * drop);
}

static inline __attribute__((always_inline))
void finished(thread const float2& p, thread const int& finish, thread const float& cover_1, thread float& gleam, thread float& matte, thread float3& sparkle, thread float& glitter, thread float& fine)
{
    if (finish == 0)
    {
        matte = fast::max(matte, 0.800000011920928955078125 * cover_1);
    }
    if (finish == 1)
    {
        float param = 0.300000011920928955078125;
        float param_1 = cover_1;
        shine(param, param_1, gleam);
    }
    if (finish == 2)
    {
        float param_2 = 1.0;
        float param_3 = cover_1;
        shine(param_2, param_3, gleam);
    }
    if (finish == 3)
    {
        float2 param_4 = p;
        float param_5 = 2.599999904632568359375;
        float param_6 = cover_1;
        flakes(param_4, param_5, param_6, gleam, sparkle, glitter, fine);
    }
}

static inline __attribute__((always_inline))
float3 eyeShadow(thread float3& base, thread const float2& p, thread const int& style, thread const float& value, thread float& gleam, thread float& matte, thread float3& sparkle, thread float& glitter, thread float& fine, constant Draw& _3106)
{
    float3 pigment = _3106.zones[0].xyz;
    float3 light = _3106.zones[1].xyz;
    float3 deep = pigment * float3(0.23999999463558197021484375, 0.20000000298023223876953125, 0.20999999344348907470703125);
    int finish = int(_3106.zones[1].w);
    float past = fast::max(0.0, p.x - 43.0);
    float param = fast::min(p.x, 41.0);
    float rise = ((upperRim(param) + (1.60000002384185791015625 * smoothstep(40.0, 43.5, p.x))) - (0.23999999463558197021484375 * past)) - p.y;
    float outside = 1.0 - smoothstep(48.0, 58.0, p.x);
    float above = smoothstep(-2.0, 0.5, rise) * step(p.y, 839.5999755859375 - (0.14000000059604644775390625 * past));
    float4 wash = _4191[style];
    float4 accent = _4216[style];
    float4 fold = _4238[style];
    float4 corner = _4262[style];
    float4 root = _4287[style];
    float4 glow = _4309[style];
    float cover_1 = (((wash.x * above) * (1.0 - smoothstep(wash.y, wash.z - (0.3499999940395355224609375 * past), rise))) * smoothstep(wash.w, wash.w + 8.0, p.x)) * outside;
    base = mix(base, mix(pigment, deep, float3(glow.z)) * value, float3(cover_1));
    float outer = (((corner.x * above) * smoothstep(corner.y, corner.y + 7.0, p.x)) * outside) * (1.0 - smoothstep(0.449999988079071044921875 * corner.z, corner.z - (0.20000000298023223876953125 * past), rise));
    base = mix(base, mix(pigment, deep, float3(corner.w)) * value, float3(outer));
    if (accent.x > 0.0)
    {
        float crisp = (accent.x > 0.89999997615814208984375) ? 0.25 : 1.39999997615814208984375;
        float lit = ((accent.x * above) * (1.0 - smoothstep(0.449999988079071044921875, 1.0, abs(p.x - accent.y) / accent.z))) * (1.0 - smoothstep(accent.w - crisp, accent.w + crisp, rise));
        base = mix(base, (light * value) * 1.08000004291534423828125, float3(lit));
        cover_1 = fast::max(cover_1, lit);
        float param_1 = 0.3499999940395355224609375;
        float param_2 = lit;
        shine(param_1, param_2, gleam);
    }
    if (fold.x > 0.0)
    {
        float d = (rise - fold.z) / fold.y;
        float param_3 = p.x;
        float param_4 = 21.0;
        float param_5 = 27.0;
        float param_6 = 46.0;
        float param_7 = 55.0;
        float line = exp((-d) * d) * between(param_3, param_4, param_5, param_6, param_7);
        base = mix(base, mix(pigment, deep, float3(fold.w)) * value, float3(fold.x * line));
    }
    float param_8 = p.x;
    float param_9 = 22.0;
    float param_10 = 28.0;
    float param_11 = 46.0;
    float param_12 = 53.0;
    float lash = ((root.x * above) * (1.0 - smoothstep(0.300000011920928955078125 * root.y, root.y, rise))) * between(param_8, param_9, param_10, param_11, param_12);
    base = mix(base, (deep * 0.60000002384185791015625) * value, float3(lash));
    float param_13 = p.x;
    float below = p.y - lowerRim(param_13);
    float param_14 = p.x;
    float param_15 = 19.0;
    float param_16 = 26.0;
    float param_17 = 43.0;
    float param_18 = 51.0;
    float under = (((root.z * smoothstep(-2.5, -0.5, below)) * step(839.4000244140625, p.y)) * (1.0 - smoothstep(0.300000011920928955078125, root.w, below))) * between(param_14, param_15, param_16, param_17, param_18);
    base = mix(base, mix(mix(pigment, deep, float3(0.75 * glow.z)), light, float3(glow.w)) * value, float3(under));
    float2 param_19 = p;
    int param_20 = finish;
    float param_21 = fast::max(fast::max(cover_1, outer), under);
    finished(param_19, param_20, param_21, gleam, matte, sparkle, glitter, fine);
    float3 pearl = mix(float3(1.0, 0.920000016689300537109375, 0.819999992847442626953125), light, float3(0.3499999940395355224609375)) * value;
    float2 param_22 = p;
    float2 param_23 = float2(23.0, 839.0);
    float2 param_24 = float2(6.5, 5.0);
    float inner = glow.x * spot(param_22, param_23, param_24);
    float2 param_25 = p;
    float2 param_26 = float2(45.0, 826.20001220703125);
    float2 param_27 = float2(13.0, 3.400000095367431640625);
    float bone = glow.y * spot(param_25, param_26, param_27);
    base = mix(base, pearl * 1.12000000476837158203125, float3((0.7200000286102294921875 * inner) + (0.4199999868869781494140625 * bone)));
    float param_28 = 0.800000011920928955078125;
    float param_29 = fast::max(inner, bone);
    shine(param_28, param_29, gleam);
    return base;
}

static inline __attribute__((always_inline))
float3 smokyEyes(thread float3& base, thread const float2& p, thread const int& style, thread const float& value, thread float& gleam, thread float& matte, thread float3& sparkle, thread float& glitter, thread float& fine, constant Draw& _3106)
{
    float2 eye = p - float2(34.59999847412109375, 839.5);
    eye.y += (0.100000001490116119384765625 * eye.x);
    float _4715;
    if (eye.y < 0.0)
    {
        _4715 = 13.0;
    }
    else
    {
        _4715 = (style == 3) ? 15.0 : 9.5;
    }
    float reach = _4715;
    float3 param = float3(p * 0.20999999344348907470703125, 3.0);
    float rim = length(eye / float2(19.5, reach)) + (0.100000001490116119384765625 * tissue(param));
    float3 pigment = _3106.zones[0].xyz;
    float3 kohl = fast::min(pigment, float3(0.100000001490116119384765625, 0.085000000894069671630859375, 0.100000001490116119384765625));
    float wash = 1.0 - smoothstep(0.519999980926513671875, 1.019999980926513671875, rim);
    if (_3106.zones[1].w > 0.0)
    {
        float2 param_1 = p;
        int param_2 = int(_3106.zones[1].w);
        float param_3 = wash;
        finished(param_1, param_2, param_3, gleam, matte, sparkle, glitter, fine);
    }
    base = mix(base, pigment * value, float3(0.86000001430511474609375 * wash));
    return mix(base, kohl * value, float3(0.800000011920928955078125 * (1.0 - smoothstep(0.4000000059604644775390625, 0.7799999713897705078125, rim))));
}

static inline __attribute__((always_inline))
float3 plainShadow(thread const float3& base, thread const float2& p, thread const float& value, thread float& gleam, thread float& matte, thread float3& sparkle, thread float& glitter, thread float& fine, constant Draw& _3106)
{
    float x = p.x - 34.59999847412109375;
    float lid = (834.25 + ((0.0240000002086162567138671875 * x) * x)) - p.y;
    float side = smoothstep(18.5, 28.0, p.x) * (1.0 - smoothstep(41.0, 54.0, p.x));
    float shade = (side * smoothstep(-3.2000000476837158203125, 0.0, lid)) * (1.0 - smoothstep(1.0, 12.0, lid));
    if (_3106.zones[1].w > 0.0)
    {
        float2 param = p;
        int param_1 = int(_3106.zones[1].w);
        float param_2 = shade;
        finished(param, param_1, param_2, gleam, matte, sparkle, glitter, fine);
    }
    return mix(base, _3106.zones[0].xyz * value, float3(0.730000019073486328125 * shade));
}

static inline __attribute__((always_inline))
float3 mascaraTears(thread const float3& base, thread const float2& p, thread const float& side, thread const float& value)
{
    float ink = 0.0;
    for (int i = 0; i < 3; i++)
    {
        float3 seed = float3(float(i), side, 7.0);
        float3 param = seed;
        float _4811 = grain(param);
        float start = (27.0 + (6.19999980926513671875 * float(i))) + (4.19999980926513671875 * (_4811 - 0.5));
        float3 param_1 = seed + float3(0.0, 0.0, 1.0);
        float _4819 = grain(param_1);
        float fall = 13.0 + (36.0 * _4819);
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
float3 lips(thread const float3& base, thread const float2& p, thread const int& style, thread const bool& painted, thread const float& value, thread float& gleam, thread float& matte, thread float3& sparkle, thread float& glitter, thread float& fine, constant Draw& _3106, thread float2& secondary)
{
    float2 param = p;
    float _5170;
    if (style == 6)
    {
        _5170 = 1.89999997615814208984375 * (1.0 - smoothstep(8.0, 19.0, p.x));
    }
    else
    {
        _5170 = 0.0;
    }
    float edge = lipEdge(param) + _5170;
    float wet = 0.85000002384185791015625 + (0.1500000059604644775390625 * secondary.y);
    float mask = smoothstep(-1.39999997615814208984375, 1.7999999523162841796875, edge) * wet;
    float depth = smoothstep(0.5, 6.0, edge);
    float3 _5198;
    if (painted)
    {
        _5198 = _3106.zones[3].xyz * value;
    }
    else
    {
        _5198 = base * float3(1.0, 0.86000001430511474609375, 0.87999999523162841796875);
    }
    float3 rouge = _5198;
    float3 pencil = rouge * float3(0.519999980926513671875, 0.4199999868869781494140625, 0.439999997615814208984375);
    float strength = painted ? 0.819999992847442626953125 : 0.300000011920928955078125;
    if ((style == 0) && (!painted))
    {
        return base;
    }
    if (style == 1)
    {
        matte = fast::max(matte, mask);
        strength = fast::max(strength, 0.4000000059604644775390625) + 0.07999999821186065673828125;
    }
    if (style == 2)
    {
        float param_1 = 1.2999999523162841796875;
        float param_2 = mask;
        shine(param_1, param_2, gleam);
    }
    if (style == 3)
    {
        rouge = mix(pencil, (rouge * 1.14999997615814208984375) + float3(0.039999999105930328369140625 * value), float3(depth));
        strength = 0.86000001430511474609375;
    }
    if (style == 4)
    {
        rouge = mix((pencil * 0.5) + (float3(0.10999999940395355224609375, 0.0500000007450580596923828125, 0.0350000001490116119384765625) * value), rouge * 1.08000004291534423828125, float3(smoothstep(0.800000011920928955078125, 3.0, edge)));
        strength = 0.86000001430511474609375;
    }
    if (style == 5)
    {
        mask = smoothstep(-3.0, 6.0, edge) * wet;
        matte = fast::max(matte, 0.800000011920928955078125 * mask);
    }
    if (style == 7)
    {
        float param_3 = 2.2000000476837158203125;
        float param_4 = mask;
        shine(param_3, param_4, gleam);
        rouge *= 0.86000001430511474609375;
        strength = fast::max(strength, 0.89999997615814208984375);
    }
    if (style == 8)
    {
        float param_5 = 1.60000002384185791015625;
        float param_6 = mask;
        shine(param_5, param_6, gleam);
        rouge = mix(rouge, float3(dot(rouge, float3(0.3499999940395355224609375, 0.540000021457672119140625, 0.10999999940395355224609375))), float3(0.25)) * 1.17999994754791259765625;
    }
    if (style == 9)
    {
        float2 param_7 = p;
        float param_8 = 2.599999904632568359375;
        float param_9 = mask;
        flakes(param_7, param_8, param_9, gleam, sparkle, glitter, fine);
        float param_10 = 0.800000011920928955078125;
        float param_11 = mask;
        shine(param_10, param_11, gleam);
    }
    if (style == 10)
    {
        mask *= (1.0 - smoothstep(1.2000000476837158203125, 2.599999904632568359375, edge));
        rouge = pencil;
        strength = 0.85000002384185791015625;
    }
    if (style == 11)
    {
        mask *= smoothstep(2.0, 9.0, edge);
    }
    return mix(base, rouge, float3(strength * mask));
}

static inline __attribute__((always_inline))
float drawnLashes(thread const float2& p, thread const int& kind, thread float& fine)
{
    int _3235;
    if (kind == 1)
    {
        _3235 = 3;
    }
    else
    {
        _3235 = (kind == 2) ? 6 : 9;
    }
    int count = _3235;
    float _3248;
    if (kind == 1)
    {
        _3248 = 37.5;
    }
    else
    {
        _3248 = (kind == 2) ? 26.0 : 32.0;
    }
    float from = _3248;
    float ink = 0.0;
    float _3303;
    for (int i = 0; i < count; i++)
    {
        float t = float(i) / float(count - 1);
        float x = mix(from, 43.40000152587890625, t);
        float param = x;
        float2 root = float2(x, lowerRim(param) + 0.300000011920928955078125);
        float2 wide = float2(mix(1.7999999523162841796875, 0.60000002384185791015625, smoothstep(38.0, 45.0, x)), 1.0);
        if (kind == 3)
        {
            _3303 = 3.0;
        }
        else
        {
            _3303 = 3.400000095367431640625 - (0.89999997615814208984375 * t);
        }
        float2 lean = float2(0.5 + (2.099999904632568359375 * t), _3303);
        float2 param_1 = (p - root) * wide;
        float2 param_2 = float2(0.0);
        float2 param_3 = lean;
        float param_4 = 0.5;
        float param_5 = 0.0199999995529651641845703125;
        float param_6 = stroke(param_1, param_2, param_3, param_4, param_5);
        ink = fast::max(ink, fill(param_6, fine));
    }
    return ink;
}

static inline __attribute__((always_inline))
float linerMask(thread const float2& p, thread const int& style, thread float& fine, constant Draw& _3106)
{
    float4 lid = _3386[style];
    float4 wing = _3447[style];
    float4 under = _3467[style];
    float soft = _3488[style].x;
    float reach = _3488[style].y;
    float x = p.x;
    float edge = fast::max(fine, 0.119999997317790985107421875) + soft;
    int ornament = int(_3488[style].z);
    float tip = 42.799999237060546875 + wing.x;
    float thick = mix(mix(lid.x, lid.y, smoothstep(lid.w, 34.0, x)), lid.z, smoothstep(34.0, 40.0, x));
    thick *= (smoothstep(lid.w - 2.0, lid.w + 4.0, x) / (1.0 + ((2.599999904632568359375 * _3106.blend.x) * (1.0 - smoothstep(39.0, 45.0, x)))));
    float param = x;
    float top = upperRim(param) - thick;
    float bottom = 839.4000244140625;
    float past = 1.0;
    float ink;
    if (wing.x > 0.0)
    {
        float way = fast::clamp((x - 40.0) / (tip - 40.0), 0.0, 1.0);
        float end = 838.79998779296875 - wing.y;
        if (x > 40.0)
        {
            float param_1 = 40.0;
            top = mix(upperRim(param_1) - (lid.z / (1.0 + (2.4200000762939453125 * _3106.blend.x))), end - wing.z, way) + (((wing.w * 4.0) * way) * (1.0 - way));
        }
        way = fast::clamp((x - 42.799999237060546875) / wing.x, 0.0, 1.0);
        float _3621;
        if (under.w > 0.0)
        {
            float param_2 = 42.799999237060546875;
            _3621 = lowerRim(param_2) + under.z;
        }
        else
        {
            _3621 = 839.0;
        }
        float corner = _3621;
        if (x > 42.799999237060546875)
        {
            bottom = mix(corner, end + wing.z, way) + ((((0.60000002384185791015625 * wing.w) * 4.0) * way) * (1.0 - way));
        }
        float _3663;
        if (wing.z > 0.60000002384185791015625)
        {
            _3663 = 0.89999997615814208984375 * (p.y - end);
        }
        else
        {
            _3663 = 0.0;
        }
        past = 1.0 - smoothstep(tip - edge, tip + edge, x + _3663);
        float depth = fast::min(p.y - top, bottom - p.y);
        ink = past * smoothstep(-edge, edge, depth);
        if (ornament == 5)
        {
            ink *= (1.0 - (smoothstep(42.799999237060546875, 44.0, x) * smoothstep(0.449999988079071044921875, 0.60000002384185791015625, fast::min(depth, 0.3499999940395355224609375 * ((tip - 3.0) - x)))));
        }
    }
    else
    {
        ink = smoothstep(-edge, edge, fast::min(p.y - top, bottom - p.y)) * (1.0 - smoothstep(42.0, 44.0, x));
    }
    ink *= smoothstep(lid.w - 2.5, lid.w, x);
    if (ornament == 6)
    {
        float param_3 = x;
        float param_4 = 30.6000003814697265625;
        float param_5 = 30.799999237060546875;
        float param_6 = 36.200000762939453125;
        float param_7 = 36.40000152587890625;
        ink *= fast::max(1.0 - between(param_3, param_4, param_5, param_6, param_7), step(0.7200000286102294921875, fract((x - 30.700000762939453125) * 0.550000011920928955078125)));
    }
    bool _3771 = under.x > 0.0;
    bool _3777;
    if (_3771)
    {
        _3777 = p.y > 839.4000244140625;
    }
    else
    {
        _3777 = _3771;
    }
    if (_3777 && (x < 43.40000152587890625))
    {
        float below = mix(under.y, under.z, smoothstep(under.x, 42.0, x)) * smoothstep(under.x - 2.0, under.x + 4.0, x);
        float param_8 = x;
        ink = fast::max(ink, step(0.0199999995529651641845703125, below) * smoothstep(-edge, edge, (lowerRim(param_8) + below) - p.y));
    }
    if ((reach > 0.0) && (x < 24.5))
    {
        float t = (24.5 - x) / reach;
        float param_9 = 24.5;
        float upper = mix(upperRim(param_9) - thick, 841.0, sqrt(fast::clamp(t, 0.0, 1.0)));
        ink = step(t, 1.0) * smoothstep(-edge, edge, fast::min(p.y - upper, mix((under.x > 0.0) ? 842.20001220703125 : 840.20001220703125, 841.4000244140625, t) - p.y));
    }
    float2 q = float2(0.5 * x, p.y);
    if ((ornament == 1) || (ornament == 2))
    {
        float2 param_10 = p;
        int param_11 = ornament;
        ink = fast::max(ink, drawnLashes(param_10, param_11, fine));
    }
    if (ornament == 5)
    {
        float2 param_12 = p;
        int param_13 = 3;
        ink = fast::max(ink, drawnLashes(param_12, param_13, fine));
    }
    if (ornament == 4)
    {
        float2 param_14 = q;
        float2 param_15 = float2(21.299999237060546875, 837.79998779296875);
        float2 param_16 = float2(27.3999996185302734375, 835.4000244140625);
        float param_17 = 0.75;
        float param_18 = 0.0199999995529651641845703125;
        float param_19 = stroke(param_14, param_15, param_16, param_17, param_18);
        ink = fast::max(ink, fill(param_19, fine));
    }
    if (ornament == 10)
    {
        float2 param_20 = q;
        float2 param_21 = float2(20.3999996185302734375, 841.5999755859375);
        float2 param_22 = float2(24.799999237060546875, 841.0);
        float param_23 = 0.699999988079071044921875;
        float param_24 = 0.0199999995529651641845703125;
        float param_25 = stroke(param_20, param_21, param_22, param_23, param_24);
        ink = fast::max(ink, fill(param_25, fine));
    }
    if (ornament == 8)
    {
        float line = (((829.0 + (0.0199999995529651641845703125 * powr(abs(x - 33.0), 2.0))) - (0.3400000035762786865234375 * fast::max(0.0, x - 41.0))) - (0.01600000075995922088623046875 * powr(fast::max(0.0, x - 41.0), 2.0))) - (0.89999997615814208984375 * exp(((-0.04500000178813934326171875) * (x - 44.0)) * (x - 44.0)));
        float param_26 = x;
        float param_27 = 21.0;
        float param_28 = 27.0;
        float param_29 = 46.0;
        float param_30 = 55.0;
        float param_31 = abs(p.y - line) - (0.4199999868869781494140625 * between(param_26, param_27, param_28, param_29, param_30));
        float param_32 = x;
        float param_33 = 21.0;
        float param_34 = 22.0;
        float param_35 = 54.0;
        float param_36 = 55.0;
        ink = fast::max(ink, fill(param_31, fine) * between(param_32, param_33, param_34, param_35, param_36));
    }
    if (ornament == 9)
    {
        float t_1 = fast::clamp(floor((x - 25.0) / 4.5), 0.0, 4.0);
        float at = 27.200000762939453125 + (4.5 * t_1);
        float param_37 = at;
        float param_38 = length((p - float2(at, lowerRim(param_37) + 3.400000095367431640625)) * float2(mix(1.89999997615814208984375, 0.699999988079071044921875, t_1 / 4.0), 1.0)) - 0.949999988079071044921875;
        ink = fast::max(ink, fill(param_38, fine));
    }
    if (ornament == 7)
    {
        float2 eye = (p - float2(34.5, 839.0)) / float2(18.0, 11.0);
        float3 param_39 = float3(p * 0.300000011920928955078125, 5.0);
        ink = fast::max(ink, 0.89999997615814208984375 * (1.0 - smoothstep(0.519999980926513671875, 1.0, length(eye) + (0.119999997317790985107421875 * tissue(param_39)))));
    }
    return ink;
}

static inline __attribute__((always_inline))
float3 browPaint(thread const float3& base, thread const float2& p, thread const int& style, thread const int& form, thread const float& side, thread const float& value, constant Draw& _3106)
{
    float3 shape = _4912[form];
    if (style == 7)
    {
        shape = float3(1.0, shape.y + 1.39999997615814208984375, shape.z);
    }
    if (style == 3)
    {
        shape.x += 0.699999988079071044921875;
    }
    float along = fast::clamp((p.x - 10.0) / 44.0, 0.0, 1.0);
    float peak = (p.x - 40.0) / ((p.x < 40.0) ? 30.0 : 15.0);
    float _4959;
    if (p.x < 40.0)
    {
        _4959 = 3.599999904632568359375;
    }
    else
    {
        _4959 = shape.z;
    }
    float line = (822.5999755859375 - shape.y) + ((_4959 * peak) * peak);
    float across = (2.599999904632568359375 * p.x) + (((style == 3) ? 0.89999997615814208984375 : 1.60000002384185791015625) * (p.y - line));
    float width = fwidth(across);
    float cell = floor(across);
    float3 param = float3(cell, 3.0, 7.0);
    float _4994 = grain(param);
    float3 param_1 = float3(cell + 1.0, 3.0, 7.0);
    float _4999 = grain(param_1);
    float strand = mix(_4994, _4999, smoothstep(0.0, 1.0, fract(across))) - 0.5;
    strand *= (1.0 - smoothstep(0.5, 1.5, width));
    float _5016;
    if ((style == 2) || (style == 7))
    {
        _5016 = 0.1500000059604644775390625;
    }
    else
    {
        _5016 = (style == 3) ? 2.400000095367431640625 : 1.2999999523162841796875;
    }
    float rough = _5016;
    float height = (shape.x + (rough * strand)) * (1.0 - (0.7400000095367431640625 * smoothstep(0.519999980926513671875, 1.0, along)));
    float edge = ((style == 2) || (style == 7)) ? 0.3499999940395355224609375 : 0.800000011920928955078125;
    float ends = smoothstep((style == 2) ? 10.0 : 8.0, (style == 2) ? 11.5 : 13.0, p.x + (0.3499999940395355224609375 * (p.y - line))) * (1.0 - smoothstep(52.0, 57.0, p.x));
    float mask = ends * (1.0 - smoothstep(height - edge, height + (0.5 * edge), abs(p.y - line)));
    if ((style == 5) && (side > 0.0))
    {
        mask *= smoothstep(0.699999988079071044921875, 1.10000002384185791015625, abs((p.x - 46.0) + (0.5 * (p.y - line))));
    }
    return mix(base, (_3106.zones[6].xyz * (0.60000002384185791015625 + (((style == 3) ? 0.699999988079071044921875 : 0.449999988079071044921875) * strand))) * value, float3(0.89999997615814208984375 * mask));
}

static inline __attribute__((always_inline))
float3 cosmetics(thread float3& base, thread float& gleam, thread float& matte, thread float3& sparkle, thread float& glitter, thread float& fine, constant Draw& _3106, thread float2& uv, thread float2& secondary, thread float4& tint, texture2d<float> texture0, sampler texture0Smplr)
{
    float2 p = float2(abs(uv.y - 0.51683199405670166015625), uv.x) * 1000.0;
    fine = 0.5 * length(fwidth(p));
    bool _8687 = p.y < 735.0;
    bool _8694;
    if (!_8687)
    {
        _8694 = p.y > 985.0;
    }
    else
    {
        _8694 = _8687;
    }
    bool _8701;
    if (!_8694)
    {
        _8701 = p.x > 122.0;
    }
    else
    {
        _8701 = _8694;
    }
    if (_8701)
    {
        return base;
    }
    float side = (uv.y < 0.51683199405670166015625) ? (-1.0) : 1.0;
    int skin = int(_3106.zones[7].w);
    int brow = int(_3106.zones[6].w);
    if ((skin & 7) > 0)
    {
        float3 param = base;
        float2 param_1 = p;
        int param_2 = skin & 7;
        float3 _8731 = foundation(param, param_1, param_2, gleam, matte, uv, tint, texture0, texture0Smplr);
        base = _8731;
    }
    if (((skin >> 3) & 7) > 0)
    {
        float3 param_3 = base;
        float2 param_4 = p;
        int param_5 = (skin >> 3) & 7;
        base = contour(param_3, param_4, param_5);
    }
    float value = 0.36000001430511474609375 + (1.059999942779541015625 * dot(base, float3(0.3499999940395355224609375, 0.540000021457672119140625, 0.10999999940395355224609375)));
    int cheek = int(_3106.zones[4].w);
    int mouth = int(_3106.zones[3].w);
    int motif = int(_3106.zones[5].w);
    int liner = int(_3106.zones[2].w);
    if (cheek > 0)
    {
        float3 param_6 = base;
        float2 param_7 = p;
        int param_8 = cheek - 1;
        float param_9 = value;
        base = blusher(param_6, param_7, param_8, param_9, _3106, tint);
    }
    if (((skin >> 6) & 7) > 0)
    {
        float3 param_10 = base;
        float2 param_11 = p;
        int param_12 = (skin >> 6) & 7;
        float param_13 = value;
        float3 _8798 = highlighter(param_10, param_11, param_12, param_13, gleam);
        base = _8798;
    }
    bool _8803 = p.y > 815.0;
    bool _8809;
    if (_8803)
    {
        _8809 = p.y < 858.0;
    }
    else
    {
        _8809 = _8803;
    }
    bool _8815;
    if (_8809)
    {
        _8815 = p.x < 66.0;
    }
    else
    {
        _8815 = _8809;
    }
    bool eyes = _8815;
    if (motif > 0)
    {
        float3 param_14 = base;
        float2 param_15 = p;
        int param_16 = motif;
        float param_17 = side;
        float param_18 = value;
        int param_19 = 0;
        float3 _8831 = facePaint(param_14, param_15, param_16, param_17, param_18, param_19, gleam, sparkle, glitter, fine, _3106);
        base = _8831;
    }
    int lid = int(_3106.zones[0].w);
    if ((lid > 0) && eyes)
    {
        if (lid >= 5)
        {
            float3 param_20 = base;
            float2 param_21 = p;
            int param_22 = lid - 5;
            float param_23 = value;
            float3 _8855 = eyeShadow(param_20, param_21, param_22, param_23, gleam, matte, sparkle, glitter, fine, _3106);
            base = _8855;
        }
        else
        {
            if (lid > 1)
            {
                float3 param_24 = base;
                float2 param_25 = p;
                int param_26 = lid;
                float param_27 = value;
                float3 _8869 = smokyEyes(param_24, param_25, param_26, param_27, gleam, matte, sparkle, glitter, fine, _3106);
                base = _8869;
            }
            else
            {
                float3 param_28 = base;
                float2 param_29 = p;
                float param_30 = value;
                float3 _8877 = plainShadow(param_28, param_29, param_30, gleam, matte, sparkle, glitter, fine, _3106);
                base = _8877;
            }
        }
    }
    bool _8879 = lid == 4;
    bool _8885;
    if (_8879)
    {
        _8885 = p.y > 843.0;
    }
    else
    {
        _8885 = _8879;
    }
    if (_8885)
    {
        float3 param_31 = base;
        float2 param_32 = p;
        float param_33 = fast::max(side, 0.0);
        float param_34 = value;
        base = mascaraTears(param_31, param_32, param_33, param_34);
    }
    if ((mouth & 31) > 0)
    {
        float3 param_35 = base;
        float2 param_36 = p;
        int param_37 = mouth & 15;
        bool param_38 = (mouth & 16) != 0;
        float param_39 = value;
        float3 _8916 = lips(param_35, param_36, param_37, param_38, param_39, gleam, matte, sparkle, glitter, fine, _3106, secondary);
        base = _8916;
    }
    if (motif > 0)
    {
        float3 param_40 = base;
        float2 param_41 = p;
        int param_42 = motif;
        float param_43 = side;
        float param_44 = value;
        int param_45 = 1;
        float3 _8932 = facePaint(param_40, param_41, param_42, param_43, param_44, param_45, gleam, sparkle, glitter, fine, _3106);
        base = _8932;
    }
    if ((liner > 0) && eyes)
    {
        float2 param_46 = p;
        int param_47 = liner - 1;
        base = mix(base, _3106.zones[2].xyz * value, float3(0.939999997615814208984375 * linerMask(param_46, param_47, fine, _3106)));
    }
    bool _8956 = (brow & 7) > 0;
    bool _8963;
    if (_8956)
    {
        _8963 = p.y > 808.0;
    }
    else
    {
        _8963 = _8956;
    }
    bool _8969;
    if (_8963)
    {
        _8969 = p.y < 836.0;
    }
    else
    {
        _8969 = _8963;
    }
    bool _8975;
    if (_8969)
    {
        _8975 = p.x < 60.0;
    }
    else
    {
        _8975 = _8969;
    }
    if (_8975)
    {
        float3 param_48 = base;
        float2 param_49 = p;
        int param_50 = brow & 7;
        int param_51 = brow >> 3;
        float param_52 = side;
        float param_53 = value;
        base = browPaint(param_48, param_49, param_50, param_51, param_52, param_53, _3106);
    }
    return base;
}

static inline __attribute__((always_inline))
float freckleLayer(thread const float2& p, thread const float& amount)
{
    float footprint = length(fwidth(p));
    float2 cell = floor(p);
    float3 param = float3(cell, 1.0);
    float _9245 = grain(param);
    float3 param_1 = float3(cell, 2.0);
    float _9251 = grain(param_1);
    float2 center = float2(_9245, _9251);
    float2 delta = (fract(p) - float2(0.5)) - ((center - float2(0.5)) * 0.569999992847442626953125);
    float3 param_2 = float3(cell, 3.0);
    float _9272 = grain(param_2);
    float radius = 0.082999996840953826904296875 + (0.125 * _9272);
    float edge = 0.04500000178813934326171875 + (0.37000000476837158203125 * footprint);
    float spot_1 = 1.0 - smoothstep(radius - edge, radius + edge, length(delta));
    float3 param_3 = float3(cell, 4.0);
    float _9298 = grain(param_3);
    float pigment = smoothstep(0.910000026226043701171875, 1.2799999713897705078125, _9298 + (0.1599999964237213134765625 * amount));
    return (spot_1 * pigment) * (1.0 - smoothstep(0.2199999988079071044921875, 0.660000026226043701171875, footprint));
}

static inline __attribute__((always_inline))
float beard(constant Draw& _3106, thread float4& tint)
{
    float _9104;
    if ((fieldCode(_3106) & 7) > 0)
    {
        _9104 = fast::max(tint.x, tint.y);
    }
    else
    {
        _9104 = 0.0;
    }
    return _9104;
}

static inline __attribute__((always_inline))
float3 stubble(thread const float3& skin, thread const float& density, constant Draw& _3106, thread float2& uv)
{
    float2 p = uv * float2(895.0, 660.0);
    float footprint = length(fwidth(p));
    float fade = 1.0 - smoothstep(0.2599999904632568359375, 1.17999994754791259765625, footprint);
    float2 cell = floor(p);
    float3 param = float3(cell, 0.0);
    float _9140 = grain(param);
    float seed = _9140;
    float3 param_1 = float3(cell, 1.0);
    float _9147 = grain(param_1);
    float3 param_2 = float3(cell, 2.0);
    float _9153 = grain(param_2);
    float2 offset = float2(_9147, _9153) - float2(0.5);
    float2 q = (fract(p) - float2(0.5)) - (offset * float2(0.62000000476837158203125, 0.4600000083446502685546875));
    q.x += ((seed - 0.5) * q.y);
    float width = 0.10999999940395355224609375 + (0.1599999964237213134765625 * footprint);
    float hair_1 = 1.0 - smoothstep(0.119999997317790985107421875 - width, 0.119999997317790985107421875 + width, length(q * float2(1.0, 0.550000011920928955078125)));
    float alpha = ((fieldCode(_3106) & 7) == 1) ? 0.3300000131130218505859375 : 0.7799999713897705078125;
    float vary = ((seed - 0.5) * hair_1) * fade;
    float coverage = (alpha + ((fade * (hair_1 - 0.100000001490116119384765625)) * 0.589999973773956298828125)) + (0.10999999940395355224609375 * vary);
    float3 tone = _3106.detail.xyz * (0.7799999713897705078125 + (0.62000000476837158203125 * vary));
    return mix(skin, tone, float3(fast::clamp(coverage * density, 0.0, 1.0)));
}

static inline __attribute__((always_inline))
float3 skinColor(thread float3& base, thread float& gleam, thread float& matte, thread float3& sparkle, thread float& glitter, thread float& fine, constant Draw& _3106, thread float2& uv, thread float3& rest, thread float2& secondary, thread float4& tint, texture2d<float> texture0, sampler texture0Smplr)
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
    bool _9401 = _3106.detail.w > 0.0;
    bool _9408;
    if (_9401)
    {
        _9408 = (fieldCode(_3106) & 64) != 0;
    }
    else
    {
        _9408 = _9401;
    }
    if (_9408)
    {
        float3 param_2 = base;
        float3 _9413 = cosmetics(param_2, gleam, matte, sparkle, glitter, fine, _3106, uv, secondary, tint, texture0, texture0Smplr);
        base = _9413;
    }
    float amount = float((fieldCode(_3106) >> 3) & 7);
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
    if ((fieldCode(_3106) & 7) > 0)
    {
        float3 param_7 = base;
        float param_8 = beard(_3106, tint);
        base = stubble(param_7, param_8, _3106, uv);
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
    return fast::min(_19903[finish - 1], 0.0280000008642673492431640625 + (fast::max(top - 0.14200000464916229248046875, 0.0) * 0.550000011920928955078125));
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
    float star_1 = ((0.4199999868869781494140625 * (s.x + s.y)) + (1.62000000476837158203125 * fast::min(s.x, s.y))) - 0.0599999986588954925537109375;
    return 1.0 - smoothstep(-pixel, pixel, fast::min(disc, star_1));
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
    float3 heart_1 = select(float3(0.959999978542327880859375, 0.3499999940395355224609375, 0.319999992847442626953125), float3(1.0, 0.7200000286102294921875, 0.2800000011920928955078125), bool3(dye.x > (dye.z + 0.119999997317790985107421875)));
    return mix(petals, heart_1, float3(pollen * fade));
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
float3 punkKnit(thread const float3& cloth, thread const float2& at, thread const float2& pixel, constant Draw& _3106, thread float3& rest)
{
    float row = (at.y * 10.0) + ((rest.x > 0.0) ? 0.5 : 0.0);
    float param = row;
    float param_1 = 0.2199999988079071044921875;
    float param_2 = pixel.y * 10.0;
    float stripe = stockingStripe(param, param_1, param_2);
    float3 yarn = select(float3(0.839999973773956298828125, 0.100000001490116119384765625, 0.2700000107288360595703125), float3(0.100000001490116119384765625, 0.07999999821186065673828125, 0.14000000059604644775390625), bool3(_3106.detail.x > 0.4799999892711639404296875));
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
float3 stockingBand(thread const int& finish, thread const float3& yarn, thread const float& rib, thread const float& u, thread const float& depth, thread const float& hem, thread const float& width, thread const float2& pixel, constant Draw& _3106)
{
    float v = depth / width;
    float dv = pixel.y / width;
    float3 dye = _3106.detail.xyz;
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
                                                    float diamond_1 = abs(fract(14.0 * u) - 0.5) + abs(v - 0.5);
                                                    float w_2 = (14.0 * pixel.x) + dv;
                                                    float param_39 = diamond_1 - 0.37000000476837158203125;
                                                    float param_40 = 0.04500000178813934326171875;
                                                    float param_41 = w_2;
                                                    float ink = stockingLine(param_39, param_40, param_41) + (0.4099999964237213134765625 * (1.0 - smoothstep(0.14000000059604644775390625 - w_2, 0.14000000059604644775390625 + w_2, diamond_1)));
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
    float _21515 = crossStitch(param_9, param_10);
    float silver = _21515;
    return mix(cloth, float3(0.89999997615814208984375, 0.910000026226043701171875, 0.939999997615814208984375), float3(silver));
}

static inline __attribute__((always_inline))
float3 stockingStraps(thread const float3& cloth, thread const float& u, thread const float& rise, thread const float2& pixel, thread const float& top, thread float& stockingCover, constant Draw& _3106)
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
    float3 tape = _3106.detail.xyz * (0.7200000286102294921875 + (0.300000011920928955078125 * trim));
    float param_12 = clip + 0.00200000009499490261077880859375;
    float param_13 = 0.00179999996908009052276611328125;
    float param_14 = width;
    float param_15 = rise - 0.00200000009499490261077880859375;
    float param_16 = 0.00200000009499490261077880859375;
    float param_17 = width;
    float metal = fast::max(stockingLine(param_12, param_13, param_14), stockingLine(param_15, param_16, param_17)) * buckle;
    float cover_1 = fast::max(ribbon, buckle);
    stockingCover = fast::max(stockingCover, cover_1);
    return mix(mix(cloth, tape, float3(cover_1)), float3(0.87999999523162841796875, 0.75, 0.5099999904632568359375), float3(metal));
}

static inline __attribute__((always_inline))
float3 stockingColor(thread const float3& skin, thread float& stockingCover, constant Draw& _3106, thread float3& rest, texture2d<float> fabricSheet, sampler fabricSheetSmplr)
{
    int fields = int((-_3106.detail.w) / 64.0);
    int cut = ((fields & 31) + (((fields >> 20) & 1) * 32)) + 1;
    int pattern = (((fields >> 5) & 15) + (((fields >> 17) & 7) * 16)) + 1;
    bool second = (fields & 512) != 0;
    int weave = ((fields >> 10) & 7) + 1;
    int _21676;
    if ((cut == 22) || (cut == 23))
    {
        _21676 = 16;
    }
    else
    {
        _21676 = ((fields >> 13) & 15) + 1;
    }
    int finish = _21676;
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
    float top = _21765[cut - 2];
    if (cut == 28)
    {
        top += (0.0089999996125698089599609375 * cos(6.283185482025146484375 * u));
    }
    if (cut == 32)
    {
        top -= (0.01200000010430812835693359375 * sin(6.283185482025146484375 * u));
    }
    float _21798;
    if ((cut >= 24) && (finish == 1))
    {
        _21798 = 0.00999999977648258209228515625;
    }
    else
    {
        float param_2 = top;
        int param_3 = finish;
        _21798 = stockingWidth(param_2, param_3);
    }
    float width = _21798;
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
    float3 dye = _3106.detail.xyz;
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
        float4 tile = _17527[pattern - 1];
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
        bool _22005 = pattern <= 23;
        bool _22014;
        if (!_22005)
        {
            _22014 = (pattern >= 93) && (pattern <= 96);
        }
        else
        {
            _22014 = _22005;
        }
        if (_22014)
        {
            density = mix(density, 1.0, fast::clamp(ink.x + ink.y, 0.0, 1.0));
        }
        else
        {
            bool _22031 = (pattern >= 65) && (pattern <= 72);
            bool _22041;
            if (!_22031)
            {
                _22041 = (pattern >= 89) && (pattern <= 92);
            }
            else
            {
                _22041 = _22031;
            }
            if (_22041)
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
            float3 _22089 = stockingPrint(param_28, param_29, param_30, param_31, param_32);
            cloth = _22089;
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
        cloth = punkKnit(param_37, param_38, param_39, _3106, rest);
    }
    if (cut == 26)
    {
        float3 param_40 = cloth;
        float2 param_41 = at;
        float2 param_42 = pixel;
        float3 _22125 = clubKnit(param_40, param_41, param_42);
        cloth = _22125;
    }
    if (cut == 27)
    {
        float3 param_43 = cloth;
        float3 param_44 = yarn;
        float2 param_45 = at;
        float2 param_46 = pixel;
        float param_47 = depth;
        float3 _22141 = compressionKnit(param_43, param_44, param_45, param_46, param_47);
        cloth = _22141;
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
            float3 band = stockingBand(param_60, param_61, param_62, param_63, param_64, param_65, param_66, param_67, _3106);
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
        float3 _22264 = catKnit(param_71, param_72, param_73, param_74);
        cloth = _22264;
    }
    if (cut == 37)
    {
        float3 param_75 = cloth;
        float2 param_76 = at;
        float2 param_77 = pixel;
        float param_78 = depth;
        float param_79 = width;
        float param_80 = density;
        float3 _22281 = crossKnit(param_75, param_76, param_77, param_78, param_79, param_80);
        density = param_80;
        cloth = _22281;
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
        float3 _22309 = stockingStraps(param_81, param_82, param_83, param_84, param_85, stockingCover, _3106);
        cloth = _22309;
    }
    if (stockingCover == 0.0)
    {
        return skin;
    }
    cloth = mix(dye, cloth, float3(shaft));
    float _22324;
    if (close > 0.0)
    {
        float3 param_86 = rest * 770.0;
        _22324 = tissue(param_86) * close;
    }
    else
    {
        _22324 = 0.0;
    }
    float fibre = _22324;
    cloth *= (foot * ((1.0 + (0.1599999964237213134765625 * fibre)) + (0.032999999821186065673828125 * knit)));
    return mix(skin, cloth, float3(stockingCover));
}

static inline __attribute__((always_inline))
float3 lashColor(thread const float& alpha, thread float& opacity, constant Draw& _3106, thread float2& uv, thread float3& rest)
{
    int code = fieldCode(_3106);
    int coat = code & 15;
    bool upper = uv.y < ((rest.x < 0.0) ? 0.63999998569488525390625 : 0.4000000059604644775390625);
    if (((code >> 5) & (upper ? 1 : 2)) != 0)
    {
        opacity = 0.0;
        return float3(0.0);
    }
    if ((code & 16) != 0)
    {
        opacity = 0.9700000286102294921875 * smoothstep(0.0500000007450580596923828125, 0.60000002384185791015625, alpha);
        return _3106.detail.xyz;
    }
    if (coat == 0)
    {
        opacity = alpha * 0.579999983310699462890625;
        return float3(0.104999996721744537353515625, 0.063000001013278961181640625, 0.05099999904632568359375);
    }
    float _3171;
    if (coat == 1)
    {
        _3171 = 1.059999942779541015625;
    }
    else
    {
        _3171 = (coat == 2) ? 1.42999994754791259765625 : 1.12999999523162841796875;
    }
    float cover_1 = _3171;
    opacity = fast::min(0.910000026226043701171875, alpha * (upper ? cover_1 : 0.709999978542327880859375));
    return _3106.detail.xyz;
}

static inline __attribute__((always_inline))
float fiberNoise(thread const float& x)
{
    float width = fwidth(x);
    float3 seed = float3(floor(x), 1.0, 0.5);
    float3 param = seed;
    float _10040 = grain(param);
    float3 param_1 = seed + float3(1.0, 0.0, 0.0);
    float _10044 = grain(param_1);
    float value = mix(_10040, _10044, smoothstep(0.0, 1.0, fract(x)));
    return (value - 0.5) * (1.0 - smoothstep(0.449999988079071044921875, 1.7000000476837158203125, width));
}

static inline __attribute__((always_inline))
float3 hairDye(thread const float& path, constant Draw& _3106, thread float3& rest, thread float4& tint)
{
    int _length = int(_3106.detail.w);
    if (_length == 0)
    {
        return _3106.colDiffuse.xyz;
    }
    float crown = (_length < 128) ? 1.71000003814697265625 : 1.82000005245208740234375;
    float along = (crown - rest.y) / (0.00999999977648258209228515625 * float(_length & 127));
    float param = path * 95.0;
    float param_1 = path * 390.0;
    along += (((0.1599999964237213134765625 * (1.0 - tint.w)) + (0.12999999523162841796875 * fiberNoise(param))) + (0.0900000035762786865234375 * fiberNoise(param_1)));
    return mix(_3106.colDiffuse.xyz, _3106.detail.xyz, float3(smoothstep(0.439999997615814208984375, 0.839999973773956298828125, along)));
}

static inline __attribute__((always_inline))
float3 hairColor(thread const float4& texel, thread float& opacity, constant Draw& _3106, thread float2& uv, thread float3& rest, thread float2& secondary, thread float4& tint, texture2d<float> texture0, sampler texture0Smplr)
{
    bool _10121 = _3106.surface == 2;
    bool _10127;
    if (_10121)
    {
        _10127 = texel.w < 0.730000019073486328125;
    }
    else
    {
        _10127 = _10121;
    }
    if (_10127)
    {
        discard_fragment();
    }
    bool _10133 = _3106.surface == 8;
    bool _10139;
    if (_10133)
    {
        _10139 = texel.w >= 0.730000019073486328125;
    }
    else
    {
        _10139 = _10133;
    }
    if (_10139)
    {
        discard_fragment();
    }
    float _10146;
    if (_3106.surface == 2)
    {
        _10146 = 1.0;
    }
    else
    {
        _10146 = smoothstep(0.0199999995529651641845703125, 0.730000019073486328125, texel.w);
    }
    opacity = _10146;
    float strand = dot(texel.xyz, float3(0.25, 0.62000000476837158203125, 0.12999999523162841796875));
    float4 smoothSample = texture0.sample(texture0Smplr, uv, bias(1.7999999523162841796875));
    float average = dot(smoothSample.xyz, float3(0.25, 0.62000000476837158203125, 0.12999999523162841796875));
    float coverage = smoothstep(0.699999988079071044921875, 0.99800002574920654296875, texel.w);
    float contrast = (coverage * (strand - average)) / fast::max(0.07500000298023223876953125, average);
    float exposure = (average + 0.017999999225139617919921875) / (fract(_3106.detail.w) + 0.017999999225139617919921875);
    float value = mix(0.87999999523162841796875, 0.670000016689300537109375 + (0.3300000131130218505859375 * fast::min(1.64999997615814208984375, exposure)), coverage);
    if (all(secondary == float2(0.0)))
    {
        float3 param = rest * 245.0;
        float3 param_1 = rest * 632.0;
        float curl = tissue(param) + (0.660000026226043701171875 * tissue(param_1));
        float param_2 = 0.0;
        return hairDye(param_2, _3106, rest, tint) * ((0.62999999523162841796875 + (0.2199999988079071044921875 * value)) + (0.7799999713897705078125 * curl));
    }
    float path = secondary.x + (0.00022000000171829015016555786132812 * sin((secondary.y * 103.0) + (secondary.x * 139.0)));
    float param_3 = path * 460.0;
    float param_4 = path * 1285.0;
    float fibers = (0.2199999988079071044921875 * fiberNoise(param_3)) + (0.38999998569488525390625 * fiberNoise(param_4));
    float light = 0.23999999463558197021484375 + ((0.86000001430511474609375 * value) / (1.0 + (value * 0.319999992847442626953125)));
    float param_5 = secondary.x;
    return (hairDye(param_5, _3106, rest, tint) * light) * ((1.0 + (0.36000001430511474609375 * fast::clamp(contrast, -0.550000011920928955078125, 0.550000011920928955078125))) + fibers);
}

static inline __attribute__((always_inline))
float3 albedo(thread float& opacity, constant Frame& _1357, thread float& gleam, thread float& matte, thread float3& sparkle, thread float& glitter, thread float& fine, thread float& stockingCover, thread float3& offset, thread float3& position, constant Draw& _3106, thread float2& uv, thread float3& rest, thread float2& secondary, thread float4& tint, texture2d<float> texture0, sampler texture0Smplr, thread float3& normal, thread bool& gl_FrontFacing, texture2d<float> fabricSheet, sampler fabricSheetSmplr)
{
    opacity = 1.0;
    if (_3106.surface == 14)
    {
        return layerColor(_1357, position, _3106, uv, rest, secondary, texture0, texture0Smplr, normal);
    }
    if (_3106.surface == 15)
    {
        float3 _26060 = fabricColor(_1357, offset, _3106, uv, rest, secondary, tint, texture0, texture0Smplr, normal, gl_FrontFacing, fabricSheet, fabricSheetSmplr);
        return _26060;
    }
    if (_3106.surface == 18)
    {
        return shoeColor(_1357, _3106, uv, rest, secondary, texture0, texture0Smplr);
    }
    if (_3106.surface == 17)
    {
        return texture0.sample(texture0Smplr, uv).xyz;
    }
    if (_3106.surface == 0)
    {
        return tint.xyz;
    }
    if (_3106.surface == 19)
    {
        float param;
        float3 _26093 = tuftColor(param, _1357, offset, _3106, uv, tint);
        opacity = param;
        return _26093;
    }
    float4 texel = texture0.sample(texture0Smplr, uv, bias(hair(_3106) ? (-0.64999997615814208984375) : (-0.1500000059604644775390625)));
    bool _26104 = texel.w < 0.039999999105930328369140625;
    bool _26117;
    if (!_26104)
    {
        bool _26110 = _1357.pass == 1;
        bool _26116;
        if (_26110)
        {
            _26116 = texel.w < 0.5;
        }
        else
        {
            _26116 = _26110;
        }
        _26117 = _26116;
    }
    else
    {
        _26117 = _26104;
    }
    if (_26117)
    {
        discard_fragment();
    }
    bool _26123 = _3106.surface == 1;
    bool _26130;
    if (!_26123)
    {
        _26130 = _3106.surface == 16;
    }
    else
    {
        _26130 = _26123;
    }
    bool _26136;
    if (_26130)
    {
        _26136 = _1357.pass != 1;
    }
    else
    {
        _26136 = _26130;
    }
    if (_26136)
    {
        float3 param_1 = texel.xyz * _3106.colDiffuse.xyz;
        float3 _26147 = skinColor(param_1, gleam, matte, sparkle, glitter, fine, _3106, uv, rest, secondary, tint, texture0, texture0Smplr);
        float3 skin = _26147;
        float3 _26151;
        if (_3106.surface == 16)
        {
            float3 param_2 = skin;
            float3 _26156 = stockingColor(param_2, stockingCover, _3106, rest, fabricSheet, fabricSheetSmplr);
            _26151 = _26156;
        }
        else
        {
            _26151 = skin;
        }
        return _26151;
    }
    if (_3106.surface == 9)
    {
        opacity = texel.w;
        bool _26170 = _3106.detail.w == 1.0;
        bool _26176;
        if (_26170)
        {
            _26176 = uv.x > 0.5;
        }
        else
        {
            _26176 = _26170;
        }
        bool _26182;
        if (_26176)
        {
            _26182 = uv.y > 0.5;
        }
        else
        {
            _26182 = _26176;
        }
        if (_26182)
        {
            if (_1357.pass == 1)
            {
                discard_fragment();
            }
            float facing = abs(dot(fast::normalize(normal), fast::normalize(float3(_1357.eye) - position)));
            opacity *= (0.100000001490116119384765625 + (0.550000011920928955078125 * powr(1.0 - fast::min(1.0, facing), 5.0)));
        }
    }
    if (_3106.surface == 3)
    {
        if (texel.w < 0.5)
        {
            discard_fragment();
        }
        return mix(texel.xyz, float3(dot(texel.xyz, float3(0.2599999904632568359375, 0.62999999523162841796875, 0.10999999940395355224609375))), float3(0.23999999463558197021484375));
    }
    if (_3106.surface == 6)
    {
        float param_3 = texel.w;
        float param_4;
        float3 _26238 = lashColor(param_3, param_4, _3106, uv, rest);
        opacity = param_4;
        return _26238;
    }
    if (hair(_3106))
    {
        float4 param_5 = texel;
        float param_6;
        float3 _26247 = hairColor(param_5, param_6, _3106, uv, rest, secondary, tint, texture0, texture0Smplr);
        opacity = param_6;
        return _26247;
    }
    if (_3106.surface == 5)
    {
        float strand = dot(texel.xyz, float3(0.25, 0.62000000476837158203125, 0.12999999523162841796875));
        opacity = fast::min(1.0, texel.w * ((_3106.detail.w > 0.0) ? 0.62000000476837158203125 : 1.2999999523162841796875));
        return _3106.colDiffuse.xyz * (0.3300000131130218505859375 + (strand * 2.0));
    }
    if (_3106.surface == 4)
    {
        float shade = dot(texel.xyz, float3(0.23000000417232513427734375, 0.62999999523162841796875, 0.14000000059604644775390625));
        float3 _26288;
        if (secondary.x > 0.5)
        {
            _26288 = _3106.detail.xyz;
        }
        else
        {
            _26288 = _3106.colDiffuse.xyz;
        }
        float3 fabric = _26288;
        if (all(fabric == float3(1.0)))
        {
            return texel.xyz;
        }
        return (fabric * shade) * ((secondary.x > 0.5) ? 1.7799999713897705078125 : 1.41999995708465576171875);
    }
    return texel.xyz * _3106.colDiffuse.xyz;
}

static inline __attribute__((always_inline))
bool skinSurface(thread float& stockingCover, constant Draw& _3106)
{
    bool _18861 = _3106.surface == 1;
    bool _18871;
    if (!_18861)
    {
        _18871 = (_3106.surface == 16) && (stockingCover < 0.5);
    }
    else
    {
        _18871 = _18861;
    }
    return _18871;
}

static inline __attribute__((always_inline))
float3 hollow(thread float& stockingCover, constant Draw& _3106, thread float4& tint)
{
    bool _26327 = _3106.surface == 0;
    bool _26332;
    if (!_26327)
    {
        _26332 = hair(_3106);
    }
    else
    {
        _26332 = _26327;
    }
    if (_26332)
    {
        return float3(1.0);
    }
    return mix(select(float3(0.680000007152557373046875), float3(0.60000002384185791015625, 0.4600000083446502685546875, 0.4099999964237213134765625), bool3(skinSurface(stockingCover, _3106))), float3(1.0), float3(tint.w));
}

static inline __attribute__((always_inline))
float bell(thread float& d, thread const float& width)
{
    d /= width;
    return exp((-d) * d);
}

static inline __attribute__((always_inline))
float throat(thread float3& p, thread const float& scale)
{
    p.x = abs(p.x);
    p /= float3(scale);
    float along = p.x - 0.017999999225139617919921875;
    float line = (0.001000000047497451305389404296875 + (0.12999999523162841796875 * along)) - (0.00449999980628490447998046875 * sin(48.0 * along));
    float bone = smoothstep(-0.008000000379979610443115234375, 0.006000000052154064178466796875, along) * (1.0 - smoothstep(0.0949999988079071044921875, 0.1500000059604644775390625, along));
    float d = p.y - line;
    float param = d;
    float param_1 = 0.00850000046193599700927734375;
    float _25113 = bell(param, param_1);
    float param_2 = length(float2(along - 0.0040000001899898052215576171875, d));
    float param_3 = 0.010999999940395355224609375;
    float _25122 = bell(param_2, param_3);
    float height = ((0.004999999888241291046142578125 * bone) * _25113) + (0.001599999959580600261688232421875 * _25122);
    float param_4 = d + 0.02199999988079071044921875;
    float param_5 = 0.01600000075995922088623046875;
    float _25134 = bell(param_4, param_5);
    height -= (((0.0030000000260770320892333984375 * smoothstep(-0.014999999664723873138427734375, 0.0500000007450580596923828125, along)) * bone) * _25134);
    float param_6 = d - 0.0240000002086162567138671875;
    float param_7 = 0.01600000075995922088623046875;
    float _25147 = bell(param_6, param_7);
    height -= (((0.0062000001780688762664794921875 * smoothstep(0.017999999225139617919921875, 0.04500000178813934326171875, along)) * bone) * _25147);
    float param_8 = length(float2(p.x, 0.800000011920928955078125 * (p.y - 0.00999999977648258209228515625)));
    float param_9 = 0.0130000002682209014892578125;
    float _25162 = bell(param_8, param_9);
    height -= (0.0054999999701976776123046875 * _25162);
    float t = dot(p - float3(0.01600000075995922088623046875, 0.006000000052154064178466796875, -0.08900000154972076416015625), float3(0.0500000007450580596923828125, 0.1500000059604644775390625, 0.082999996840953826904296875)) / 0.031888999044895172119140625;
    float cord = length((p - float3(0.01600000075995922088623046875, 0.006000000052154064178466796875, -0.08900000154972076416015625)) - (float3(0.0500000007450580596923828125, 0.1500000059604644775390625, 0.082999996840953826904296875) * fast::clamp(t, 0.0, 1.0)));
    float param_10 = cord;
    float param_11 = mix(0.0089999996125698089599609375, 0.014999999664723873138427734375, t);
    float _25196 = bell(param_10, param_11);
    height += (((0.0046000001020729541778564453125 * smoothstep(-0.0199999995529651641845703125, 0.100000001490116119384765625, t)) * (1.0 - smoothstep(0.60000002384185791015625, 1.0, t))) * _25196);
    return height;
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
void showBones(thread float3& base, thread float3& n, thread float3& offset, constant Draw& _3106, thread float3& rest)
{
    bool _25205 = _3106.surface != 1;
    bool _25212;
    if (!_25205)
    {
        _25212 = fieldCode(_3106) < 1048576;
    }
    else
    {
        _25212 = _25205;
    }
    if (_25212)
    {
        return;
    }
    int code = fieldCode(_3106) >> 20;
    bool man = (code & 8) != 0;
    float3 p = rest - float3(0.0, man ? 1.4839999675750732421875 : 1.37000000476837158203125, 0.0);
    float front = 1.0 - smoothstep(-0.02999999932944774627685546875, 0.00999999977648258209228515625, p.z);
    bool _25237 = front == 0.0;
    bool _25245;
    if (!_25237)
    {
        _25245 = p.y < (-0.07500000298023223876953125);
    }
    else
    {
        _25245 = _25237;
    }
    bool _25252;
    if (!_25245)
    {
        _25252 = p.y > 0.17000000178813934326171875;
    }
    else
    {
        _25252 = _25245;
    }
    if (_25252)
    {
        return;
    }
    float near = ((front * (1.0 - smoothstep(6.0, 10.0, length(offset)))) * float(code & 7)) / 7.0;
    if (near == 0.0)
    {
        return;
    }
    float scale = man ? 1.09000003337860107421875 : 1.0;
    float3 param = p;
    float param_1 = scale;
    float _25282 = throat(param, param_1);
    float here = _25282;
    float3 param_2 = p + dfdx(rest);
    float param_3 = scale;
    float _25293 = throat(param_2, param_3);
    float3 param_4 = p + dfdy(rest);
    float param_5 = scale;
    float _25303 = throat(param_4, param_5);
    float3 param_6 = n;
    float2 param_7 = float2(_25293 - here, _25303 - here) * (near * scale);
    n = sloped(param_6, param_7, offset);
    base *= (float3(1.0) - (float3(0.800000011920928955078125, 1.0, 1.0) * (near * fast::clamp((-55.0) * here, 0.0, 0.3400000035762786865234375))));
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
    float _24535 = grain(param);
    float3 param_1 = float3(i + float2(1.0, 0.0), 3.7000000476837158203125);
    float _24542 = grain(param_1);
    float3 param_2 = float3(i + float2(0.0, 1.0), 3.7000000476837158203125);
    float _24549 = grain(param_2);
    float3 param_3 = float3(i + float2(1.0), 3.7000000476837158203125);
    float _24556 = grain(param_3);
    float4 corner = float4(_24535, _24542, _24549, _24556);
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
float4 gathered(thread const Crease& crease, thread const float& reach, thread const float& girth, thread const float& slack, constant Draw& _3106, thread float3& rest)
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
    float spread = (slack * _3106.foldSize.y) * mix(1.89999997615814208984375, 0.75, smoothstep(-0.60000002384185791015625, 0.89999997615814208984375, inside));
    float param = along / spread;
    float param_1 = dot(around, cross(crease.axis.xyz, crook));
    float2 fold = pleats(param, param_1) * share;
    return float4((crease.axis.xyz * fold.x) / float3(spread), fold.y);
}

static inline __attribute__((always_inline))
float4 twisted(thread const Crease& waist, constant Draw& _3106, thread float3& rest)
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
    float param = ((0.7799999713897705078125 * p.y) + (lean * side)) / _3106.foldSize.y;
    float param_1 = (0.7799999713897705078125 * side) - (lean * p.y);
    float2 fold = pleats(param, param_1) * share;
    float3 around = fast::normalize(float3(-p.z, 0.0, p.x));
    return float4(((float3(0.0, 0.7799999713897705078125, 0.0) + (around * lean)) * fold.x) / float3(_3106.foldSize.y), fold.y);
}

static inline __attribute__((always_inline))
float4 allFolds(constant Draw& _3106, thread float2& uv, thread float3& rest, constant Folds& _24882)
{
    int side = (rest.x < 0.0) ? 0 : 4;
    float reach = 0.054999999701976776123046875 + (2.599999904632568359375 * _3106.foldSize.y);
    Crease param;
    param.pivot = _24882.creases[side].pivot;
    param.axis = _24882.creases[side].axis;
    param.bend = _24882.creases[side].bend;
    float param_1 = reach;
    float param_2 = 0.1500000059604644775390625;
    float param_3 = 1.39999997615814208984375;
    int _24900 = side + 1;
    Crease param_4;
    param_4.pivot = _24882.creases[_24900].pivot;
    param_4.axis = _24882.creases[_24900].axis;
    param_4.bend = _24882.creases[_24900].bend;
    float param_5 = reach;
    float param_6 = 0.119999997317790985107421875;
    float param_7 = 1.0;
    float4 sum = gathered(param, param_1, param_2, param_3, _3106, rest) + gathered(param_4, param_5, param_6, param_7, _3106, rest);
    Crease param_8;
    param_8.pivot = _24882.creases[8].pivot;
    param_8.axis = _24882.creases[8].axis;
    param_8.bend = _24882.creases[8].bend;
    float param_9 = 0.17000000178813934326171875;
    float param_10 = 0.4000000059604644775390625;
    float param_11 = 1.5;
    Crease param_12;
    param_12.pivot = _24882.creases[8].pivot;
    param_12.axis = _24882.creases[8].axis;
    param_12.bend = _24882.creases[8].bend;
    sum += (gathered(param_8, param_9, param_10, param_11, _3106, rest) + twisted(param_12, _3106, rest));
    bool _24944 = _3106.surface == 15;
    bool _24950;
    if (_24944)
    {
        _24950 = uv.x < (-0.75);
    }
    else
    {
        _24950 = _24944;
    }
    if (_24950)
    {
        return sum;
    }
    int _24956 = side + 2;
    Crease param_13;
    param_13.pivot = _24882.creases[_24956].pivot;
    param_13.axis = _24882.creases[_24956].axis;
    param_13.bend = _24882.creases[_24956].bend;
    float param_14 = reach + 0.0599999986588954925537109375;
    float param_15 = 0.23999999463558197021484375;
    float param_16 = 1.2000000476837158203125;
    sum += (gathered(param_13, param_14, param_15, param_16, _3106, rest) * smoothstep(0.0, 0.0350000001490116119384765625, abs(rest.x)));
    int _24981 = side + 3;
    Crease param_17;
    param_17.pivot = _24882.creases[_24981].pivot;
    param_17.axis = _24882.creases[_24981].axis;
    param_17.bend = _24882.creases[_24981].bend;
    float param_18 = reach;
    float param_19 = 0.1599999964237213134765625;
    float param_20 = 1.0;
    return sum + gathered(param_17, param_18, param_19, param_20, _3106, rest);
}

static inline __attribute__((always_inline))
void foldCloth(thread float3& base, thread float3& n, constant Frame& _1357, thread float3& offset, constant Draw& _3106, thread float2& uv, thread float3& rest, constant Folds& _24882)
{
    bool _25001 = _1357.clothFolds == 0.0;
    bool _25008;
    if (!_25001)
    {
        _25008 = _3106.foldSize.x == 0.0;
    }
    else
    {
        _25008 = _25001;
    }
    if (_25008)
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
    float4 fold = allFolds(_3106, uv, rest, _24882) * near;
    float3 param = n;
    float2 param_1 = float2(dot(fold.xyz, right), dot(fold.xyz, down)) * _3106.foldSize.x;
    n = sloped(param, param_1, offset);
    base *= (1.0 - ((0.5 * fast::min(fold.w, 1.0)) * fast::min((5.0 * _3106.foldSize.x) / _3106.foldSize.y, 1.0)));
}

static inline __attribute__((always_inline))
bool leather(constant Draw& _3106, thread float2& secondary)
{
    bool _13725 = hide(_3106, secondary);
    bool _13730;
    if (_13725)
    {
        _13730 = material(_3106) == 0;
    }
    else
    {
        _13730 = _13725;
    }
    return _13730;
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
bool holed(constant Draw& _3106, thread float2& secondary)
{
    int param = material(_3106);
    bool _23919 = openwork(param);
    bool _23924;
    if (_23919)
    {
        _23924 = !trimmed(secondary);
    }
    else
    {
        _23924 = _23919;
    }
    return _23924;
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
    bool _23812 = rest.y > 0.980000019073486328125;
    bool _23826;
    if (_23812)
    {
        _23826 = abs(rest.x) >= (0.1829999983310699462890625 + (0.4199999868869781494140625 * fast::max(0.0, 1.4040000438690185546875 - rest.y)));
    }
    else
    {
        _23826 = _23812;
    }
    if (_23826)
    {
        float2 _23848 = float2((((0.7400000095367431640625 * rest.x) * side) + (0.670000016689300537109375 * rest.y)) - 1.0299999713897705078125, (0.7400000095367431640625 * rest.y) - ((0.670000016689300537109375 * rest.x) * side));
        p.x = _23848.x;
        p.y = _23848.y;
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
    float cover_1 = mix(0.800000011920928955078125, fast::max(a.y, b.y), close);
    return float3(((0.60000002384185791015625 * top.x) * top.y) * close, ((330.0 * top.x) - 0.20000000298023223876953125) * close, cover_1);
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
    float _23419;
    if (cloth == 16)
    {
        float2 param_16 = p;
        _23419 = florals(param_16, rest);
    }
    else
    {
        float _23428;
        if (cloth == 17)
        {
            float2 param_17 = p;
            _23428 = vines(param_17, rest);
        }
        else
        {
            float2 param_18 = p;
            _23428 = dots(param_18, rest);
        }
        _23419 = _23428;
    }
    float motif = _23419;
    float _23443;
    if (cloth == 16)
    {
        _23443 = 0.4799999892711639404296875;
    }
    else
    {
        _23443 = (cloth == 17) ? 0.300000011920928955078125 : 0.12999999523162841796875;
    }
    float mean = _23443;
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
void clothSurface(thread float3& base, thread float3& n, thread float& threads, thread float3& offset, constant Draw& _3106, thread float3& rest, thread float2& secondary)
{
    int cloth = material(_3106);
    bool _23930 = cloth == 0;
    bool _23939;
    if (!_23930)
    {
        _23939 = int(round(secondary.x)) == 4;
    }
    else
    {
        _23939 = _23930;
    }
    bool _23951;
    if (!_23939)
    {
        int param = cloth;
        bool _23945 = openwork(param);
        bool _23950;
        if (_23945)
        {
            _23950 = !holed(_3106, secondary);
        }
        else
        {
            _23950 = _23945;
        }
        _23951 = _23950;
    }
    else
    {
        _23951 = _23939;
    }
    if (_23951)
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
    float3 _23995 = weave;
    float2 _23997 = _23995.xy + weaveFolds(param_5, rest);
    weave.x = _23997.x;
    weave.y = _23997.y;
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
float sheerness(constant Draw& _3106)
{
    return _22464[min((clothCode(_3106) >> 5), 5)];
}

static inline __attribute__((always_inline))
void showBelow(thread float3& base, thread float3& n, thread const float3& v, thread float3& offset, constant Draw& _3106, thread float3& rest, thread float2& secondary, texture2d<float> fabricSheet, sampler fabricSheetSmplr)
{
    bool skin = _3106.surface == 1;
    bool _25720;
    if (skin)
    {
        bool _25711 = rest.y < 0.579999983310699462890625;
        bool _25719;
        if (!_25711)
        {
            _25719 = rest.y > 1.4700000286102294921875;
        }
        else
        {
            _25719 = _25711;
        }
        _25720 = _25719;
    }
    else
    {
        _25720 = skin;
    }
    if (_25720)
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
        float cover_1 = smoothstep(0.3499999940395355224609375, 0.64999997615814208984375, mix(front.x, back.x, side));
        float2 param_16 = at;
        float param_17 = 0.0;
        float param_18 = 1.0;
        float param_19 = lod;
        float2 param_20 = at;
        float param_21 = 1.0;
        float param_22 = 1.0;
        float param_23 = lod;
        float3 dye = mix(sheerTexel(param_16, param_17, param_18, param_19, fabricSheet, fabricSheetSmplr), sheerTexel(param_20, param_21, param_22, param_23, fabricSheet, fabricSheetSmplr), float4(side)).xyz;
        base = mix(base, dye, float3(cover_1));
        return;
    }
    if (clothCode(_3106) >= 192)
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
    float open = ((sheerness(_3106) * seam) * mix(0.300000011920928955078125, 1.0, touch)) * smoothstep(0.0, 0.75, facing);
    base = mix(base, base * below.xyz, float3(open));
    float relief = mix(front.y, back.y, side);
    float3 param_32 = n;
    float param_33 = (((0.00200000009499490261077880859375 * relief) * touch) * seam) * (1.0 - flank);
    n = dented(param_32, param_33, offset);
}

static inline __attribute__((always_inline))
float openStitches(thread float3& base, thread float& threads, constant Draw& _3106)
{
    int cloth = material(_3106);
    bool _25661 = cloth == 12;
    bool _25670;
    if (!_25661)
    {
        _25670 = (cloth >= 16) && (cloth <= 19);
    }
    else
    {
        _25670 = _25661;
    }
    bool gauze = _25670;
    float open = (((1.0 - _3106.lodBacking) * sheerness(_3106)) / 0.800000011920928955078125) * (gauze ? 0.7200000286102294921875 : 1.0);
    float cover_1 = mix(1.0, threads, open);
    if (cover_1 <= 0.0)
    {
        discard_fragment();
    }
    base *= mix(0.4199999868869781494140625, 1.0, mix(threads / cover_1, 1.0, _3106.lodBacking));
    return cover_1;
}

static inline __attribute__((always_inline))
bool sheer(constant Draw& _3106)
{
    return clothCode(_3106) > 31;
}

static inline __attribute__((always_inline))
float layerAt(thread const float& height)
{
    float fine = 29.25;
    float gap = 3.75;
    return ((fast::min(height, fine) / 1.5) + fast::clamp((height - fine) / gap, 0.0, 1.0)) + (fast::max((height - fine) - gap, 0.0) / 6.0);
}

static inline __attribute__((always_inline))
float2 surroundings(thread const float3& n, constant Frame& _1357, thread float3& position, texture3d<float> skyVolume, sampler skyVolumeSmplr)
{
    if (_1357.skylight.w == 0.0)
    {
        return float2(1.0, 0.0);
    }
    float3 place = (position - _1357.skylight.xyz) + (n * 1.2000000476837158203125);
    float param = place.y;
    float layer = layerAt(param);
    float2 q = place.xz / float2(144.0);
    float2 border = fast::min(q, float2(1.0) - q) * 8.0;
    float inside = fast::clamp(fast::min(fast::min(border.x, border.y), fast::min(layer / 2.0, (36.0 - layer) / 3.0)), 0.0, 1.0);
    return mix(float2(1.0, 0.0), skyVolume.sample(skyVolumeSmplr, float3(q, layer / 36.0)).xy, float2(inside));
}

static inline __attribute__((always_inline))
float3 ambientLight(thread const float3& n, thread const float& open, constant Frame& _1357, thread float3& sunLight, thread float3& domeLight, thread float3& airLight)
{
    float3 ground = mix(float3(0.23000000417232513427734375, 0.20000000298023223876953125, 0.1599999964237213134765625), float3(0.62000000476837158203125, 0.660000026226043701171875, 0.7200000286102294921875), float3(0.89999997615814208984375 * _1357.snow)) * (domeLight + ((sunLight * 0.550000011920928955078125) * fast::max(_1357.sun[1u], 0.0)));
    float3 outside = mix(ground, domeLight, float3(0.5 + (0.5 * n.y)));
    float2 side = fast::normalize(float2(_1357.sun[0], _1357.sun[2]) + float2(9.9999997473787516355514526367188e-05));
    outside += (((sunLight * 0.0599999986588954925537109375) + (airLight * 0.07999999821186065673828125)) * fast::max(dot(n.xz, side), 0.0));
    float3 indoor = (((domeLight * 0.1500000059604644775390625) - (flashLight(_1357) * 0.20000000298023223876953125)) + (sunLight * 0.0500000007450580596923828125)) * (0.86000001430511474609375 + (0.14000000059604644775390625 * n.y));
    return mix(indoor, outside * (1.0 - (0.20000000298023223876953125 * smoothstep(0.60000002384185791015625, 1.0, daylight(_1357)))), float3(open));
}

static inline __attribute__((always_inline))
float4 inLayer(thread const int& i, thread const float3& n, constant Frame& _1357, thread float3& offset)
{
    if (_1357.cascade[i].w == 0.0)
    {
        return float4(0.0);
    }
    float3 q = (_1357.shadowMatrix[i] * float4(offset + ((n * _1357.cascade[i].x) * 1.5), 1.0)).xyz;
    q.z -= ((_1357.cascade[i].x * 0.699999988079071044921875) / _1357.cascade[i].z);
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
float2 softEdge(thread const spvUnsafeArray<float4, 3>& at, thread float4& weather, constant Frame& _1357, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr)
{
    float wide = _1357.penumbra * (1.0 + (1.5 * fast::max(weather.z, 0.5 * weather.x)));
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
            float2 look = _2419[j] * 8.0;
            float2 param = at[i].xy + (look * _1357.cascade[i].y);
            float2 _2443 = renderUV(param);
            float3 _2448 = float3(_2443, float(i));
            float depth = shadowDepth.sample(shadowDepthSmplr, _2448.xy, uint(rint(_2448.z)), level(0.0)).x;
            float away = (at[i].z - depth) * _1357.cascade[i].z;
            float counts = fast::clamp((((0.5 * wide) * away) / (length(look) * _1357.cascade[i].x)) - 1.0, 0.0, 1.0);
            found += counts;
            nearness += (counts / fast::max(away, 0.00999999977648258209228515625));
            bool _2485 = away > 0.0;
            bool _2496;
            if (_2485)
            {
                _2496 = (wide * away) < (8.0 * _1357.cascade[i].x);
            }
            else
            {
                _2496 = _2485;
            }
            if (_2496)
            {
                blocked++;
            }
        }
    }
    float2 _2507;
    if (found == 0.0)
    {
        _2507 = float2(0.0);
    }
    else
    {
        _2507 = float2((wide * found) / nearness, fast::min(2.0 * found, 1.0));
    }
    return _2507;
}

static inline __attribute__((always_inline))
float tent(thread float3& q, thread const float& layer, thread const float& texel, texture2d_array<float> shadowMap, sampler shadowMapSmplr)
{
    float2 param = q.xy;
    float2 _2097 = renderUV(param);
    q.x = _2097.x;
    q.y = _2097.y;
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
        float4 _2227 = float4(x.x, y[j], layer, q.z);
        float4 _2239 = float4(x.y, y[j], layer, q.z);
        float4 _2251 = float4(x.z, y[j], layer, q.z);
        float3 row = float3(spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _2227.xy, uint(rint(_2227.z)), _2227.w), spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _2239.xy, uint(rint(_2239.z)), _2239.w), spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _2251.xy, uint(rint(_2251.z)), _2251.w));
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
            int _2552 = spvSMod(j + white, 2);
            for (int i = _2552; i < side; i += 2)
            {
                float2 at = (((float2(float(i), float(j)) + float2(0.5)) / float2(float(side))) * 2.0) - float2(1.0);
                float2 weight = float2(1.0) - (at * at);
                float share = weight.x * weight.y;
                float2 param = q.xy + (at * ((0.5 * width) * texel));
                float2 _2600 = renderUV(param);
                float4 _2606 = float4(_2600, layer, q.z);
                sum += (share * spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _2606.xy, uint(rint(_2606.z)), _2606.w));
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
float2 cloudsAlong(thread const float3& ray, thread const float2& from, constant Frame& _1357)
{
    float2 param = from;
    float param_1 = _1357.time;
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
    float _1985 = cloudBody(param, param_1, param_2, noiseMap, noiseMapSmplr);
    float2 drift = param_2;
    float body = _1985;
    return body + (0.100000001490116119384765625 * noiseMap.sample(noiseMapSmplr, ((drift * 0.38999998569488525390625) + float2(0.62999999523162841796875))).w);
}

static inline __attribute__((always_inline))
float cloudLight(thread float4& weather, constant Frame& _1357, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position)
{
    float open = 1.0 - smoothstep(0.550000011920928955078125, 1.0, weather.x);
    bool _2047 = (_1357.cloudShade * open) <= 0.0;
    bool _2056;
    if (!_2047)
    {
        _2056 = _1357.sun[1u] <= 0.0199999995529651641845703125;
    }
    else
    {
        _2056 = _2047;
    }
    if (_2056)
    {
        return 1.0;
    }
    float edge = cloudEdge(weather);
    float3 param = float3(_1357.sun);
    float2 param_1 = position.xz;
    float2 param_2 = cloudsAlong(param, param_1, _1357);
    float cover_1 = smoothstep(edge - 0.0599999986588954925537109375, edge + 0.070000000298023223876953125, cloudAt(param_2, noiseMap, noiseMapSmplr));
    return 1.0 - (((_1357.cloudShade * open) * smoothstep(0.0199999995529651641845703125, 0.1500000059604644775390625, _1357.sun[1u])) * cover_1);
}

static inline __attribute__((always_inline))
float sunlight(thread const float3& n, thread float4& weather, constant Frame& _1357, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, texture2d_array<float> shadowMap, sampler shadowMapSmplr, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr)
{
    int param = 0;
    float3 param_1 = n;
    int param_2 = 1;
    float3 param_3 = n;
    int param_4 = 2;
    float3 param_5 = n;
    spvUnsafeArray<float4, 3> _2648 = spvUnsafeArray<float4, 3>({ inLayer(param, param_1, _1357, offset), inLayer(param_2, param_3, _1357, offset), inLayer(param_4, param_5, _1357, offset) });
    spvUnsafeArray<float4, 3> at = _2648;
    bool _2652 = _1357.penumbra > 0.0;
    bool _2659;
    if (_2652)
    {
        _2659 = weather.x < 0.9900000095367431640625;
    }
    else
    {
        _2659 = _2652;
    }
    bool _2668;
    if (_2659)
    {
        _2668 = dot(n, float3(_1357.sun)) > (-0.3499999940395355224609375);
    }
    else
    {
        _2668 = _2659;
    }
    float2 _2669;
    if (_2668)
    {
        spvUnsafeArray<float4, 3> param_6 = at;
        _2669 = softEdge(param_6, weather, _1357, shadowDepth, shadowDepthSmplr);
    }
    else
    {
        _2669 = float2(0.0);
    }
    float2 edge = _2669;
    float light = 0.0;
    float open = 1.0;
    float _2738;
    for (int i = 0; (i < 3) && (open > 0.0040000001899898052215576171875); i++)
    {
        float width = edge.x / fast::max(_1357.cascade[i].x, 9.9999997473787516355514526367188e-05);
        float share = open * at[i].w;
        bool _2705 = i < 2;
        bool _2713;
        if (_2705)
        {
            _2713 = at[i + 1].w > 0.0;
        }
        else
        {
            _2713 = _2705;
        }
        if (_2713)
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
            float param_9 = _1357.cascade[i].y;
            float _2753 = tent(param_7, param_8, param_9, shadowMap, shadowMapSmplr);
            _2738 = _2753;
        }
        else
        {
            _2738 = 0.0;
        }
        float hit = _2738;
        if (soft > 0.0)
        {
            float3 param_10 = at[i].xyz;
            float param_11 = float(i);
            float param_12 = _1357.cascade[i].y;
            float param_13 = fast::min(width, 16.0);
            hit = mix(hit, soften(param_10, param_11, param_12, param_13, shadowMap, shadowMapSmplr), soft);
        }
        light += (share * hit);
        open -= share;
    }
    return (light + open) * cloudLight(weather, _1357, noiseMap, noiseMapSmplr, position);
}

static inline __attribute__((always_inline))
bool submerged(constant Frame& _1357)
{
    return _1357.fogDistance < 0.0;
}

static inline __attribute__((always_inline))
float curtainDensity(constant Frame& _1357)
{
    return mix(0.001550000044517219066619873046875, 0.0062000001780688762664794921875, cold(_1357));
}

static inline __attribute__((always_inline))
float airDensity(thread const float4& sky, constant Frame& _1357)
{
    float _11460;
    if (_1357.fogDistance > 0.0)
    {
        _11460 = _1357.fogDistance;
    }
    else
    {
        _11460 = 3140.0;
    }
    float reach = _11460;
    float damp = 1.9999999494757503271102905273438e-05 + ((0.00018000000272877514362335205078125 * sky.x) * sky.x);
    return ((((0.0003600000054575502872467041015625 * (3140.0 / reach)) + damp) * (1.0 + (0.699999988079071044921875 * _1357.duskGlow.w))) + (curtainDensity(_1357) * sky.y)) + (((0.02099999971687793731689453125 * sky.z) * sky.z) * sky.z);
}

static inline __attribute__((always_inline))
float2 crossedFronts(thread const float3& ray, thread const float& reach, constant Frame& _1357)
{
    float2 sum = float2(0.0);
    float level0 = fast::max(length(ray.xz), 0.001000000047497451305389404296875);
    float2 ahead = ray.xz / float2(level0);
    float2 roof = float2(1290.0 / (fast::max(ray.y, 0.0) + 0.100000001490116119384765625), 1000000.0);
    float2 floors = float2(0.0);
    if (ray.y > 0.0)
    {
        roof.y = (fast::max(150.0 - _1357.eye[1u], 0.0) / ray.y) * level0;
    }
    else
    {
        floors.y = (fast::max(_1357.eye[1u] - 150.0, 0.0) / fast::max(-ray.y, 9.9999997473787516355514526367188e-05)) * level0;
    }
    float2 last = fast::min(roof, float2(reach * level0));
    for (int i = 0; i < _1357.frontCount; i++)
    {
        float4 spot_1 = _1357.front[3 * i];
        float2 from = (float2(_1357.eye[0], _1357.eye[2]) - spot_1.xy) / float2(spot_1.z);
        float middle = -dot(from, ahead);
        float miss2 = dot(from, from) - (middle * middle);
        if (miss2 >= 1.0)
        {
            continue;
        }
        float wide = sqrt(1.0 - miss2);
        float2 a = fast::clamp(floors / float2(spot_1.z), float2(middle - wide), float2(middle + wide)) - float2(middle);
        float2 b = fast::clamp(last / float2(spot_1.z), float2(middle - wide), float2(middle + wide)) - float2(middle);
        float2 depth = (fast::max(((b - a) * (1.0 - miss2)) - ((((b * b) * b) - ((a * a) * a)) / float2(3.0)), float2(0.0)) * spot_1.z) / float2(level0);
        float distant = fast::max(middle - wide, 0.0) * spot_1.z;
        float2 share = _1357.front[(3 * i) + 2].yz;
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
float3 rainbowLight(thread const float3& ray, thread const float& rain, constant Frame& _1357)
{
    if (_1357.rainbow <= 0.0)
    {
        return float3(0.0);
    }
    float away = degrees(acos(fast::clamp(-dot(ray, _1357.skySun.xyz), -1.0, 1.0)));
    if (away > 57.0)
    {
        return float3(0.0);
    }
    float param = (away - 40.59999847412109375) / 1.7999999523162841796875;
    float3 first = bowColors(param) + float3(0.1599999964237213134765625 * (1.0 - smoothstep(39.0, 42.0, away)));
    float param_1 = (53.40000152587890625 - away) / 3.0;
    float3 second = bowColors(param_1) * smoothstep(1.2000000476837158203125, 3.599999904632568359375, rain);
    float param_2 = fast::max(_1357.skySun.y, 0.0);
    return (throughAir(param_2, _1357) * (0.100000001490116119384765625 * _1357.rainbow)) * (first + (second * 0.2599999904632568359375));
}

static inline __attribute__((always_inline))
float veilAlong(thread const float3& ray, thread const float& distanceToEye, constant Frame& _1357, thread float& veil, thread float3& veilLight)
{
    if (_1357.frontCount == 0)
    {
        return 0.0;
    }
    float3 param = ray;
    float param_1 = distanceToEye;
    float2 thick = crossedFronts(param, param_1, _1357) * mix(float2(0.00340000004507601261138916015625, 0.006000000052154064178466796875), float2(curtainDensity(_1357), 0.02099999971687793731689453125), _1357.weatherHere.yz);
    float sum = thick.x + thick.y;
    if (sum < 9.9999997473787516355514526367188e-05)
    {
        return 0.0;
    }
    veilLight = (greyColor(_1357) * ((mix(mix(0.4600000083446502685546875, 0.75, _1357.weatherHere.y), 1.0, cold(_1357)) * thick.x) + (mix(1.4500000476837158203125, 1.10000002384185791015625, _1357.weatherHere.z) * thick.y))) / float3(sum);
    float3 param_2 = ray;
    float param_3 = thick.x;
    veilLight += ((rainbowLight(param_2, param_3, _1357) * thick.x) / float3(sum));
    veil = 1.0 - exp(-sum);
    return sum;
}

static inline __attribute__((always_inline))
float3 hazeAt(thread const float& distanceToEye, constant Frame& _1357, thread float& veil, thread float3& veilLight, thread float3& position)
{
    if (submerged(_1357))
    {
        float d = distanceToEye / (-_1357.fogDistance);
        float3 transmission = exp(float3(-3.900000095367431640625, -1.5, -1.17999994754791259765625) * d);
        return float3(1.0) - (transmission * (1.0 - smoothstep(0.37999999523162841796875, 1.0, d)));
    }
    float fog = _1357.baseWeather.z;
    float _11612;
    if (_1357.fogDistance > 0.0)
    {
        _11612 = _1357.fogDistance;
    }
    else
    {
        _11612 = 3140.0;
    }
    float reach = _11612;
    float4 param = _1357.baseWeather;
    float density = airDensity(param, _1357);
    float2 ends = fast::max(float2(position.y, _1357.eye[1u]), float2(0.0));
    float2 low = exp(ends * (-0.006000000052154064178466796875));
    float layer = ((low.x + low.y) + (4.0 * sqrt(low.x * low.y))) / 6.0;
    density *= mix(1.0, fast::max(0.4199999868869781494140625, layer), fog);
    float3 scatter = mix(float3(0.7200000286102294921875, 1.0, 1.41999995708465576171875), float3(1.0), float3(fast::clamp(fog + _1357.baseWeather.y, 0.0, 1.0)));
    float way = fast::max(0.0, distanceToEye - 3.0);
    float3 param_1 = fast::normalize(position - float3(_1357.eye));
    float param_2 = way;
    float _11680 = veilAlong(param_1, param_2, _1357, veil, veilLight);
    float curtain = _11680;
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
float3 flashGlow(thread const float3& ray, constant Frame& _1357)
{
    if (_1357.storm.z <= 0.0)
    {
        return float3(0.0);
    }
    float3 strike = fast::normalize(float3(_1357.storm.x - _1357.eye[0u], 420.0, _1357.storm.y - _1357.eye[2u]));
    float toward = fast::max(dot(ray, strike), 0.0);
    return flashLight(_1357) * ((0.300000011920928955078125 + ((0.449999988079071044921875 * toward) * toward)) + (1.60000002384185791015625 * powr(toward, 14.0)));
}

static inline __attribute__((always_inline))
float3 airColor(thread const float3& ray, thread float4& weather, constant Frame& _1357, thread float& veil, thread float3& veilLight, thread float3& sunLight, thread float3& airLight, thread float3& emberLight)
{
    if (submerged(_1357))
    {
        float sky = smoothstep(-0.75, 0.949999988079071044921875, ray.y);
        float light = mix(0.0949999988079071044921875, 1.0, daylight(_1357)) * (1.0 - (0.36000001430511474609375 * weather.y));
        float depth = fast::max(0.0, (-_1357.eye[1u]) - 3.0);
        return (mix(float3(0.008000000379979610443115234375, 0.06800000369548797607421875, 0.10999999940395355224609375), float3(0.032999999821186065673828125, 0.319999992847442626953125, 0.3499999940395355224609375), float3(sky)) * light) * exp((-0.078000001609325408935546875) * depth);
    }
    float toward = fast::max(dot(ray, _1357.skySun.xyz), 0.0);
    float glow = (0.054999999701976776123046875 * powr(toward, 5.0)) + (0.12999999523162841796875 * powr(toward, 40.0));
    float param = toward;
    float3 low = ((sunLight * glow) * daylight(_1357)) + embers(param, emberLight);
    float3 param_1 = ray;
    return mix(airLight + low, veilLight, float3(veil)) + flashGlow(param_1, _1357);
}

static inline __attribute__((always_inline))
float3 mannequin(thread const float3& canvas, thread const float3& n, thread const float3& view, thread float4& weather, constant Frame& _1357, thread float& veil, thread float3& veilLight, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, texture2d_array<float> shadowMap, sampler shadowMapSmplr, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr, constant Draw& _3106, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& emberLight, texture3d<float> skyVolume, sampler skyVolumeSmplr)
{
    float3 fill_1 = mix(float3(0.4699999988079071044921875, 0.660000026226043701171875, 0.699999988079071044921875), float3(0.89999997615814208984375, 0.88999998569488525390625, 0.790000021457672119140625), float3(_3106.colDiffuse.y));
    float d = dot(n, fast::normalize(float3(-0.5299999713897705078125, 0.800000011920928955078125, 0.319999992847442626953125) + (view * 0.579999983310699462890625)));
    float band = (0.62000000476837158203125 + (0.20999999344348907470703125 * smoothstep(-0.14000000059604644775390625, -0.100000001490116119384765625, d))) + (0.17000000178813934326171875 * smoothstep(0.4699999988079071044921875, 0.5099999904632568359375, d));
    float3 color = mix(float3(0.12999999523162841796875, 0.20000000298023223876953125, 0.23999999463558197021484375), (fill_1 * canvas) * band, float3(smoothstep(0.100000001490116119384765625, 0.1599999964237213134765625, dot(n, view))));
    if (_1357.pass >= 2)
    {
        return color;
    }
    float3 param = float3(0.0);
    float3 param_1 = n;
    float param_2 = surroundings(param, _1357, position, skyVolume, skyVolumeSmplr).x;
    float3 param_3 = n;
    float3 light = ambientLight(param_1, param_2, _1357, sunLight, domeLight, airLight) + (sunLight * sunlight(param_3, weather, _1357, offset, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr));
    float param_4 = length(offset);
    float3 _26884 = hazeAt(param_4, _1357, veil, veilLight, position);
    float3 haze = _26884;
    float3 param_5 = light;
    float3 param_6 = -view;
    float3 param_7 = airColor(param_6, weather, _1357, veil, veilLight, sunLight, airLight, emberLight);
    return mix(color * fast::min(tone(param_5), float3(1.0499999523162841796875)), display(param_7), haze);
}

static inline __attribute__((always_inline))
float lightCover(thread const float3& shown, thread const float& cover_1, thread const float& behind)
{
    float3 param = shown;
    float front = luma(param);
    float3 tones = float3(behind, front, mix(behind, front, cover_1));
    float3 light = -log(float3(1.0) - fast::min(tones * tones, float3(0.995999991893768310546875)));
    float span = light.y - light.x;
    float _10695;
    if (abs(span) < 0.00200000009499490261077880859375)
    {
        _10695 = cover_1;
    }
    else
    {
        _10695 = fast::clamp((light.z - light.x) / span, 0.0, 1.0);
    }
    return _10695;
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
float4 developed(thread const float3& shown, thread float& cover_1, thread const float3& air, constant Frame& _1357)
{
    if (_1357.linearTarget == 0.0)
    {
        return float4(shown, cover_1);
    }
    if (cover_1 < 1.0)
    {
        float3 param = air * 0.60000002384185791015625;
        float3 param_1 = display(param);
        float3 param_2 = shown;
        float param_3 = cover_1;
        float param_4 = luma(param_1);
        cover_1 = lightCover(param_2, param_3, param_4);
    }
    float3 param_5 = shown;
    return float4(fast::min(undisplay(param_5), float3(3.0)), cover_1);
}

static inline __attribute__((always_inline))
float studioShadow(thread const float3& n, thread const float3& key, constant Frame& _1357, thread float3& offset, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr)
{
    float3 shadow = (_1357.shadowMatrix[0] * float4(offset, 1.0)).xyz;
    bool _25967 = _1357.pass != 3;
    bool _25979;
    if (!_25967)
    {
        _25979 = any(abs(shadow.xy - float2(0.5)) > float2(0.4900000095367431640625));
    }
    else
    {
        _25979 = _25967;
    }
    if (_25979)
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
        float2 _26018 = renderUV(param);
        float3 _26021 = float3(_26018, 0.0);
        float depth = shadowDepth.sample(shadowDepthSmplr, _26021.xy, uint(rint(_26021.z))).x;
        result += smoothstep(0.0, 0.001850000000558793544769287109375, (shadow.z - bias0) - depth);
        delta = float2x2(float2(-0.737370014190673828125, 0.67549002170562744140625), float2(-0.67549002170562744140625, -0.737370014190673828125)) * delta;
    }
    return result / 24.0;
}

static inline __attribute__((always_inline))
float3 besideShade(thread const float& share, constant Frame& _1357, thread float& stockingCover, constant Draw& _3106)
{
    bool _2893 = _1357.skinDepth == 0.0;
    bool _2899;
    if (!_2893)
    {
        _2899 = !skinSurface(stockingCover, _3106);
    }
    else
    {
        _2899 = _2893;
    }
    if (_2899)
    {
        return float3(share);
    }
    return float3(share) + ((float3(0.550000011920928955078125, 0.1599999964237213134765625, 0.0500000007450580596923828125) * share) * (1.0 - share));
}

static inline __attribute__((always_inline))
float pores(thread float3& rest)
{
    float close = 1.0 - smoothstep(0.00069999997504055500030517578125, 0.00200000009499490261077880859375, length(fwidth(rest)));
    float _9533;
    if (close > 0.0)
    {
        float3 param = rest * 955.0;
        _9533 = tissue(param) * close;
    }
    else
    {
        _9533 = 0.0;
    }
    return _9533;
}

static inline __attribute__((always_inline))
float3 received(thread const float3& n, thread const float3& l, constant Frame& _1357, thread float3& softness, thread float& stockingCover, constant Draw& _3106)
{
    float facing = dot(n, l);
    if (!skinSurface(stockingCover, _3106))
    {
        return float3(fast::max(facing, 0.0));
    }
    if (_1357.skinDepth == 0.0)
    {
        float3 wrap = float3(0.36000001430511474609375, 0.319999992847442626953125, 0.300000011920928955078125);
        return fast::max((float3(facing) + wrap) / (float3(1.0) + wrap), float3(0.0));
    }
    float soft = (facing + 0.20000000298023223876953125) / 1.2000000476837158203125;
    return (float3(soft) + sqrt(float3(soft * soft) + (softness * softness))) * 0.5;
}

static inline __attribute__((always_inline))
float3 skinLight(thread float3& base, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& pore, constant Frame& _1357, thread float3& softness, thread float& gleam, thread float& matte, thread float3& sparkle, thread float& glitter, thread float& stockingCover, constant Draw& _3106, thread float2& secondary, thread float4& tint)
{
    float nl = dot(n, l);
    float3 param = n;
    float3 param_1 = l;
    float3 diffuse = received(param, param_1, _1357, softness, stockingCover, _3106);
    float nh = fast::max(0.0, dot(n, fast::normalize(v + l)));
    float wet = (secondary.y * (1.0 - matte)) + gleam;
    float oil = (secondary.x * (1.0 - matte)) + gleam;
    float specular = (0.0280000008642673492431640625 + (0.0540000014007091522216796875 * oil)) * powr(nh, 24.0);
    specular += (((0.0170000009238719940185546875 + (0.06800000369548797607421875 * oil)) + (0.20000000298023223876953125 * wet)) * powr(nh, 119.0));
    if (glitter > 0.0)
    {
        specular += ((1.60000002384185791015625 * glitter) * powr(fast::max(0.0, dot(fast::normalize(n + (sparkle * 0.89999997615814208984375)), fast::normalize(v + l))), 60.0));
    }
    base *= (1.0 + (0.0949999988079071044921875 * pore));
    specular *= (1.0 + (0.709999978542327880859375 * pore));
    specular *= (smoothstep(-0.1500000059604644775390625, 0.4600000083446502685546875, nl) * (1.0 - (beard(_3106, tint) * 0.699999988079071044921875)));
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
float shoeGloss(thread const float3& n, thread const float3& v, thread const float3& l, constant Draw& _3106, thread float2& secondary)
{
    int role = int(round(secondary.x));
    float cut = _3106.detail.w;
    bool harness = (cut >= 301.0) && (cut <= 304.0);
    bool _18689 = (role == 4) || (role == 9);
    bool _18697;
    if (!_18689)
    {
        _18697 = harness && (role == 1);
    }
    else
    {
        _18697 = _18689;
    }
    bool metal = _18697;
    bool boot = (((((cut == 59.0) || (cut == 61.0)) || (cut == 64.0)) || (cut == 65.0)) || (cut == 67.0)) || (cut == 148.0);
    bool _18723 = (cut >= 68.0) && (cut <= 82.0);
    bool _18734;
    if (!_18723)
    {
        _18734 = (cut >= 116.0) && (cut <= 121.0);
    }
    else
    {
        _18734 = _18723;
    }
    bool _18737 = _18734 || (cut == 128.0);
    bool _18748;
    if (!_18737)
    {
        _18748 = (cut >= 165.0) && (cut <= 172.0);
    }
    else
    {
        _18748 = _18737;
    }
    bool dress = _18748;
    bool _18754 = (role < 2) || (role == 8);
    bool _18789;
    if (_18754)
    {
        bool _18759 = boot || dress;
        bool _18767;
        if (!_18759)
        {
            _18767 = harness && (cut != 304.0);
        }
        else
        {
            _18767 = _18759;
        }
        bool _18776;
        if (!_18767)
        {
            _18776 = (cut >= 9.0) && (cut <= 12.0);
        }
        else
        {
            _18776 = _18767;
        }
        bool _18779 = _18776 || (cut == 17.0);
        bool _18788;
        if (!_18779)
        {
            _18788 = (cut >= 27.0) && (cut <= 29.0);
        }
        else
        {
            _18788 = _18779;
        }
        _18789 = _18788;
    }
    else
    {
        _18789 = _18754;
    }
    bool polished = _18789;
    if ((!metal) && (!polished))
    {
        return 0.0;
    }
    float light = fast::clamp(dot(n, l) * 4.0, 0.0, 1.0);
    float reflection = fast::max(dot(n, fast::normalize(l + v)), 0.0);
    bool _18817 = (cut == 168.0) && (role == 0);
    bool _18826;
    if (!_18817)
    {
        _18826 = (cut == 302.0) && (!metal);
    }
    else
    {
        _18826 = _18817;
    }
    if (_18826)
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
float4 optics(constant Draw& _3106)
{
    return _22491[material(_3106)];
}

static inline __attribute__((always_inline))
float3 clothShine(thread const float3& base, thread const float3& n, thread const float3& v, thread const float3& l, thread float& threads, constant Draw& _3106, thread float3& clothWeft)
{
    float4 look = optics(_3106);
    if (look.x == 0.0)
    {
        return float3(0.0);
    }
    int cloth = material(_3106);
    float3 h = fast::normalize(l + v);
    float facing = fast::max(dot(n, h), 0.0);
    float spot_1 = powr(facing, look.y);
    if ((cloth == 7) || (cloth == 8))
    {
        float3 across = clothWeft - (n * dot(n, clothWeft));
        float slope = dot(h, across);
        float band = exp((((-30.0) * slope) * slope) / fast::max(dot(across, across), 1.0000000458137049657431332655433e-18));
        spot_1 = (0.449999988079071044921875 * spot_1) + ((0.85000002384185791015625 * powr(facing, 5.0)) * band);
    }
    if ((cloth == 21) || (cloth == 22))
    {
        spot_1 += (0.100000001490116119384765625 * powr(facing, 14.0));
    }
    float3 _24130;
    if (((cloth == 7) || (cloth == 8)) || (cloth == 23))
    {
        _24130 = mix(float3(1.0), base, float3(0.449999988079071044921875));
    }
    else
    {
        _24130 = float3(0.959999978542327880859375, 0.980000019073486328125, 1.0);
    }
    float3 hue = _24130;
    return hue * (((look.x * threads) * spot_1) * smoothstep(-0.0500000007450580596923828125, 0.25, dot(n, l)));
}

static inline __attribute__((always_inline))
float3 fuzz(thread const float3& base, thread const float3& n, thread const float3& v, thread float& wetness, constant Draw& _3106)
{
    float edge = 1.0 - fast::clamp(dot(n, v), 0.0, 1.0);
    float3 param = base;
    return mix(float3(luma(param)), base, float3(0.60000002384185791015625)) * (((((0.550000011920928955078125 * optics(_3106).w) * (1.0 - wetness)) * edge) * edge) * edge);
}

static inline __attribute__((always_inline))
float clothMirror(thread const float3& n, thread const float3& v, thread float& threads, constant Draw& _3106)
{
    float edge = 1.0 - fast::clamp(dot(n, v), 0.0, 1.0);
    return (threads * optics(_3106).z) * (0.119999997317790985107421875 + (((0.87999999523162841796875 * edge) * edge) * edge));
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
float3 hairSheen(thread const float3& base, thread const float3& n, thread const float3& v, thread const float3& l, thread float& hairDepth, constant Draw& _3106, thread float2& secondary, thread float3& fiber)
{
    float3 h = fast::normalize(v + l);
    float3 t = fast::normalize(fiber + float3(9.9999997473787516355514526367188e-06));
    float shift = dot(base, float3(0.3300000131130218505859375));
    float primary = dot(fast::normalize(t + (n * (0.07999999821186065673828125 + (0.119999997317790985107421875 * shift)))), h);
    float alternate = dot(fast::normalize(t - (n * 0.2599999904632568359375)), h);
    float facing = smoothstep(-0.1500000059604644775390625, 0.85000002384185791015625, dot(n, l));
    float3 sheen = float3(0.300000011920928955078125, 0.2700000107288360595703125, 0.23999999463558197021484375) * exp(((-56.0) * primary) * primary);
    sheen += ((float3(0.0599999986588954925537109375) + (base * 0.62000000476837158203125)) * exp(((-16.0) * alternate) * alternate));
    bool _10531 = all(secondary == float2(0.0));
    bool _10538;
    if (!_10531)
    {
        _10538 = _3106.surface == 19;
    }
    else
    {
        _10538 = _10531;
    }
    if (_10538)
    {
        sheen *= 0.2199999988079071044921875;
    }
    return ((sheen * facing) * (0.4199999868869781494140625 + (0.519999980926513671875 * shift))) * hairDepth;
}

static inline __attribute__((always_inline))
float3 portrait(thread const float3& base, thread const float3& n, thread const float3& v, constant Frame& _1357, thread float& wetness, thread float3& softness, thread float& gleam, thread float& matte, thread float3& sparkle, thread float& glitter, thread float& hairDepth, thread float& stockingCover, thread float& threads, thread float3& offset, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr, constant Draw& _3106, thread float3& rest, thread float2& secondary, thread float4& tint, thread float3& fiber, thread float3& clothWeft)
{
    float3 key = float3(0.514933288097381591796875, 0.617919921875, -0.59415376186370849609375);
    float3 rim = float3(-0.6859796047210693359375, 0.407879769802093505859375, 0.60254967212677001953125);
    float3 param = n;
    float3 param_1 = key;
    float param_2 = 1.0 - studioShadow(param, param_1, _1357, offset, shadowDepth, shadowDepthSmplr);
    float3 visibility = float3(1.0) - ((float3(1.0) - besideShade(param_2, _1357, stockingCover, _3106)) * (hair(_3106) ? 0.2700000107288360595703125 : 0.670000016689300537109375));
    float diffuse = fast::max(0.0, (dot(n, key) + 0.12999999523162841796875) / 1.12999999523162841796875);
    float edge = powr(1.0 - fast::clamp(dot(n, v), 0.0, 1.0), 2.0);
    float back = fast::max(0.0, dot(n, rim));
    float3 bounce = float3(0.37999999523162841796875, 0.435000002384185791015625, 0.4900000095367431640625) + float3(0.0949999988079071044921875 * n.y);
    if (skinSurface(stockingCover, _3106))
    {
        float3 fill_1 = float3(0.4199999868869781494140625, 0.449999988079071044921875, 0.5099999904632568359375) + float3(0.0610000006854534149169921875 * n.y);
        float3 param_3 = base;
        float3 param_4 = n;
        float3 param_5 = v;
        float3 param_6 = key;
        float param_7 = pores(rest);
        float3 _26488 = skinLight(param_3, param_4, param_5, param_6, param_7, _1357, softness, gleam, matte, sparkle, glitter, stockingCover, _3106, secondary, tint);
        float3 lit = (_26488 * float3(0.709999978542327880859375, 0.670000016689300537109375, 0.62999999523162841796875)) * visibility;
        float3 param_8 = ((base * fill_1) + lit) + (((base + float3(0.310000002384185791015625 * edge)) * float3(0.4900000095367431640625, 0.670000016689300537109375, 0.7200000286102294921875)) * back);
        return softHighlights(param_8);
    }
    float3 light = bounce + ((float3(0.800000011920928955078125, 0.689999997615814208984375, 0.579999983310699462890625) * diffuse) * visibility);
    light += (float3(0.519999980926513671875, 0.709999978542327880859375, 0.769999980926513671875) * back);
    float gloss = (_3106.surface == 3) ? 0.14000000059604644775390625 : 0.02199999988079071044921875;
    float specular = powr(fast::max(dot(n, fast::normalize(v + key)), 0.0), (_3106.surface == 3) ? 160.0 : 32.0);
    float3 _26544;
    if (hair(_3106))
    {
        _26544 = base * float3(0.23000000417232513427734375, 0.310000002384185791015625, 0.37999999523162841796875);
    }
    else
    {
        _26544 = float3(0.20000000298023223876953125, 0.300000011920928955078125, 0.3300000131130218505859375);
    }
    float3 edgeColor = _26544;
    float3 color = ((base * light) + (visibility * (gloss * specular))) + ((edgeColor * edge) * back);
    if (_3106.surface == 18)
    {
        float3 param_9 = n;
        float3 param_10 = v;
        float3 param_11 = key;
        color += (visibility * shoeGloss(param_9, param_10, param_11, _3106, secondary));
    }
    if (material(_3106) > 0)
    {
        float3 param_12 = base;
        float3 param_13 = n;
        float3 param_14 = v;
        float3 param_15 = key;
        float3 param_16 = base;
        float3 param_17 = n;
        float3 param_18 = v;
        float3 param_19 = rim;
        color += ((clothShine(param_12, param_13, param_14, param_15, threads, _3106, clothWeft) * visibility) + (clothShine(param_16, param_17, param_18, param_19, threads, _3106, clothWeft) * 0.5));
        float3 param_20 = base;
        float3 param_21 = n;
        float3 param_22 = v;
        float3 param_23 = n;
        float3 param_24 = v;
        float3 param_25 = n;
        float3 param_26 = v;
        color += (fuzz(param_20, param_21, param_22, wetness, _3106) + (studioMirror(param_25, param_26) * clothMirror(param_23, param_24, threads, _3106)));
    }
    if (leather(_3106, secondary))
    {
        float3 param_27 = n;
        float3 param_28 = v;
        float3 param_29 = key;
        float3 param_30 = n;
        float3 param_31 = v;
        float3 param_32 = rim;
        color += ((visibility * leatherGloss(param_27, param_28, param_29, secondary)) + float3(0.550000011920928955078125 * leatherGloss(param_30, param_31, param_32, secondary)));
    }
    if (hair(_3106))
    {
        float3 param_33 = base;
        float3 param_34 = n;
        float3 param_35 = v;
        float3 param_36 = key;
        float3 param_37 = base;
        float3 param_38 = n;
        float3 param_39 = v;
        float3 param_40 = rim;
        color += ((hairSheen(param_33, param_34, param_35, param_36, hairDepth, _3106, secondary, fiber) * visibility) + (hairSheen(param_37, param_38, param_39, param_40, hairDepth, _3106, secondary, fiber) * 0.63999998569488525390625));
    }
    float3 _26686;
    if (hair(_3106))
    {
        float3 param_41 = color;
        _26686 = softHighlights(param_41);
    }
    else
    {
        _26686 = color;
    }
    return _26686;
}

static inline __attribute__((always_inline))
float3 eyeLight(thread const float3& rgb, thread const float3& base, thread const float3& shine_1, thread float2& uv)
{
    float2 pupil = select(float2(0.2949999868869781494140625, 0.70200002193450927734375), float2(0.704999983310699462890625, 0.296999990940093994140625), bool2(uv.x > 0.5));
    float2 iris = uv - pupil;
    float glint = 1.0 - smoothstep(0.004999999888241291046142578125, 0.017999999225139617919921875, length(iris - float2(-0.03599999845027923583984375, -0.037000000476837158203125)));
    glint += (0.319999992847442626953125 * (1.0 - smoothstep(0.0030000000260770320892333984375, 0.01200000010430812835693359375, length(iris - float2(0.05099999904632568359375, -0.01400000043213367462158203125)))));
    float radius = length(iris);
    float3 color = mix(rgb, base, float3(0.14000000059604644775390625)) * (0.569999992847442626953125 + (0.38999998569488525390625 * smoothstep(-0.06599999964237213134765625, 0.0089999996125698089599609375, iris.y)));
    color *= (1.0 + (0.14000000059604644775390625 * (1.0 - smoothstep(0.0599999986588954925537109375, 0.10999999940395355224609375, radius))));
    color = mix(float3(0.026000000536441802978515625, 0.0199999995529651641845703125, 0.0170000009238719940185546875), color, float3(smoothstep(0.0320000015199184417724609375, 0.046999998390674591064453125, radius)));
    return color + ((float3(0.810000002384185791015625, 0.86000001430511474609375, 0.939999997615814208984375) * glint) * shine_1);
}

static inline __attribute__((always_inline))
bool cloth(thread float& stockingCover, constant Draw& _3106, thread float2& secondary)
{
    bool _22406 = _3106.surface == 4;
    bool _22413;
    if (!_22406)
    {
        _22413 = _3106.surface == 14;
    }
    else
    {
        _22413 = _22406;
    }
    bool _22425;
    if (!_22413)
    {
        bool _22419 = _3106.surface == 15;
        bool _22424;
        if (_22419)
        {
            _22424 = !leather(_3106, secondary);
        }
        else
        {
            _22424 = _22419;
        }
        _22425 = _22424;
    }
    else
    {
        _22425 = _22413;
    }
    bool _22437;
    if (!_22425)
    {
        bool _22431 = _3106.surface == 16;
        bool _22436;
        if (_22431)
        {
            _22436 = !skinSurface(stockingCover, _3106);
        }
        else
        {
            _22436 = _22431;
        }
        _22437 = _22436;
    }
    else
    {
        _22437 = _22425;
    }
    return _22437;
}

static inline __attribute__((always_inline))
void soakSurface(thread float3& base, thread const float3& n, thread float& wetness, thread float& stockingCover, constant Draw& _3106, thread float2& secondary)
{
    bool _24336 = skinSurface(stockingCover, _3106);
    bool _24341;
    if (!_24336)
    {
        _24341 = hair(_3106);
    }
    else
    {
        _24341 = _24336;
    }
    bool _24346;
    if (!_24341)
    {
        _24346 = cloth(stockingCover, _3106, secondary);
    }
    else
    {
        _24346 = _24341;
    }
    bool _24353;
    if (!_24346)
    {
        _24353 = _3106.surface == 18;
    }
    else
    {
        _24353 = _24346;
    }
    bool takesWater = _24353;
    if ((_3106.soak <= 0.0) || (!takesWater))
    {
        return;
    }
    wetness = fast::clamp((1.60000002384185791015625 * _3106.soak) - (0.300000011920928955078125 * (1.0 - n.y)), 0.0, 1.0);
    float _24374;
    if (cloth(stockingCover, _3106, secondary))
    {
        _24374 = 0.699999988079071044921875;
    }
    else
    {
        float _24379;
        if (hair(_3106))
        {
            _24379 = 0.7200000286102294921875;
        }
        else
        {
            _24379 = (_3106.surface == 18) ? 0.839999973773956298828125 : 0.939999997615814208984375;
        }
        _24374 = _24379;
    }
    float darker = _24374;
    base *= mix(1.0, darker, wetness);
}

static inline __attribute__((always_inline))
float3 sunThrough(thread const float3& n, thread float4& weather, constant Frame& _1357, thread float& stockingCover, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, texture2d_array<float> shadowMap, sampler shadowMapSmplr, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr, constant Draw& _3106)
{
    float behind = 0.1500000059604644775390625 - dot(n, float3(_1357.sun));
    bool _2924 = _1357.skinDepth == 0.0;
    bool _2930;
    if (!_2924)
    {
        _2930 = !skinSurface(stockingCover, _3106);
    }
    else
    {
        _2930 = _2924;
    }
    if (_2930 || (behind <= 0.0))
    {
        return float3(0.0);
    }
    float3 param = -n;
    return (float3(0.4000000059604644775390625, 0.100000001490116119384765625, 0.0599999986588954925537109375) * behind) * sunlight(param, weather, _1357, offset, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr);
}

static inline __attribute__((always_inline))
float beads(thread float& wetness, thread float& stockingCover, constant Draw& _3106, thread float3& rest, thread float2& secondary)
{
    bool _24395 = wetness <= 0.0;
    bool _24400;
    if (!_24395)
    {
        _24400 = cloth(stockingCover, _3106, secondary);
    }
    else
    {
        _24400 = _24395;
    }
    bool _24405;
    if (!_24400)
    {
        _24405 = hair(_3106);
    }
    else
    {
        _24405 = _24400;
    }
    if (_24405)
    {
        return 0.0;
    }
    float close = 1.0 - smoothstep(0.000600000028498470783233642578125, 0.00179999996908009052276611328125, length(fwidth(rest)));
    float _24418;
    if (close > 0.0)
    {
        float3 param = rest * 310.0;
        _24418 = (close * wetness) * smoothstep(0.1599999964237213134765625, 0.3400000035762786865234375, tissue(param));
    }
    else
    {
        _24418 = 0.0;
    }
    return _24418;
}

static inline __attribute__((always_inline))
float gorge(thread const float2& around_1, thread const float& dist)
{
    float depth = 1.0 - smoothstep(0.119999997317790985107421875, 0.519999980926513671875, around_1.x);
    return 1.0 - (((0.5 * depth) * (1.0 - around_1.y)) * (1.0 - smoothstep(24.0, 72.0, dist)));
}

static inline __attribute__((always_inline))
float3 lit(thread const float3& base, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& pore, constant Frame& _1357, thread float& wetness, thread float3& softness, thread float& gleam, thread float& matte, thread float3& sparkle, thread float& glitter, thread float& hairDepth, thread float& stockingCover, thread float& threads, constant Draw& _3106, thread float2& secondary, thread float4& tint, thread float3& fiber, thread float3& clothWeft)
{
    if (skinSurface(stockingCover, _3106))
    {
        float3 param = base;
        float3 param_1 = n;
        float3 param_2 = v;
        float3 param_3 = l;
        float param_4 = pore;
        float3 _26718 = skinLight(param, param_1, param_2, param_3, param_4, _1357, softness, gleam, matte, sparkle, glitter, stockingCover, _3106, secondary, tint);
        return _26718;
    }
    float3 color = base * fast::max(dot(n, l), 0.0);
    if (_3106.surface == 18)
    {
        float3 param_5 = n;
        float3 param_6 = v;
        float3 param_7 = l;
        return color + float3(shoeGloss(param_5, param_6, param_7, _3106, secondary));
    }
    if (leather(_3106, secondary))
    {
        float3 param_8 = n;
        float3 param_9 = v;
        float3 param_10 = l;
        return color + float3(leatherGloss(param_8, param_9, param_10, secondary));
    }
    if (hair(_3106))
    {
        float3 param_11 = base;
        float3 param_12 = n;
        float3 param_13 = v;
        float3 param_14 = l;
        return color + hairSheen(param_11, param_12, param_13, param_14, hairDepth, _3106, secondary, fiber);
    }
    if (!cloth(stockingCover, _3106, secondary))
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
    return (color + ((fuzz(param_15, param_16, param_17, wetness, _3106) * _1357.polish) * fast::max(dot(n, l) + 0.25, 0.0))) + clothShine(param_18, param_19, param_20, param_21, threads, _3106, clothWeft);
}

static inline __attribute__((always_inline))
float wetSheen(thread const float3& n, thread const float3& v, thread const float3& l, thread float& wetness, thread float& stockingCover, constant Draw& _3106, thread float2& secondary)
{
    if (wetness <= 0.0)
    {
        return 0.0;
    }
    float facing = fast::max(dot(n, fast::normalize(v + l)), 0.0);
    float _24450;
    if (cloth(stockingCover, _3106, secondary))
    {
        _24450 = 0.070000000298023223876953125 * powr(facing, 18.0);
    }
    else
    {
        _24450 = (0.100000001490116119384765625 * powr(facing, 40.0)) + (0.3400000035762786865234375 * powr(facing, 260.0));
    }
    float spot_1 = _24450;
    return (wetness * spot_1) * smoothstep(-0.0500000007450580596923828125, 0.25, dot(n, l));
}

static inline __attribute__((always_inline))
float3 wetMirror(thread const float3& n, thread const float3& v, thread const float& open, constant Frame& _1357, thread float& wetness, thread float& stockingCover, constant Draw& _3106, thread float2& secondary, thread float3& sunLight, thread float3& domeLight, thread float3& airLight)
{
    if (wetness <= 0.0)
    {
        return float3(0.0);
    }
    float edge = 1.0 - fast::clamp(dot(n, v), 0.0, 1.0);
    float share = 0.0199999995529651641845703125 + ((((0.319999992847442626953125 * edge) * edge) * edge) * edge);
    float3 param = reflect(-v, n);
    float param_1 = open;
    return ambientLight(param, param_1, _1357, sunLight, domeLight, airLight) * ((wetness * (cloth(stockingCover, _3106, secondary) ? 0.5 : 1.0)) * share);
}

static inline __attribute__((always_inline))
float3 surroundingGloss(thread const float3& base, thread const float3& n, thread const float3& v, thread const float& open, constant Frame& _1357, thread float& wetness, thread float& gleam, thread float& hairDepth, thread float& stockingCover, thread float& threads, constant Draw& _3106, thread float2& secondary, thread float3& sunLight, thread float3& domeLight, thread float3& airLight)
{
    float3 param = reflect(-v, n);
    float param_1 = open;
    float3 image = ambientLight(param, param_1, _1357, sunLight, domeLight, airLight);
    if (cloth(stockingCover, _3106, secondary))
    {
        float3 param_2 = base;
        float3 param_3 = n;
        float3 param_4 = v;
        float3 param_5 = n;
        float3 param_6 = v;
        return (fuzz(param_2, param_3, param_4, wetness, _3106) + float3(clothMirror(param_5, param_6, threads, _3106))) * image;
    }
    float edge = 1.0 - fast::clamp(dot(n, v), 0.0, 1.0);
    float squared = edge * edge;
    if (leather(_3106, secondary))
    {
        return image * (0.0500000007450580596923828125 + ((0.300000011920928955078125 * squared) * edge));
    }
    if (skinSurface(stockingCover, _3106))
    {
        return image * (((0.0500000007450580596923828125 + (0.0599999986588954925537109375 * secondary.x)) + (0.119999997317790985107421875 * (secondary.y + gleam))) + ((0.3400000035762786865234375 * squared) * squared));
    }
    float3 _24319;
    if (hair(_3106))
    {
        _24319 = image * ((0.02999999932944774627685546875 + ((0.119999997317790985107421875 * squared) * edge)) * hairDepth);
    }
    else
    {
        _24319 = float3(0.0);
    }
    return _24319;
}

static inline __attribute__((always_inline))
float4 throughWindows(constant Frame& _1357, thread float3& position, texture3d<float> windowVolume, sampler windowVolumeSmplr)
{
    float3 q = (position - _1357.skylight.xyz) / float3(144.0, 30.0, 144.0);
    float3 border = fast::clamp(float3(16.0, 7.0, 16.0) * fast::min(q, float3(1.0) - q), float3(0.0), float3(1.0));
    float _25358;
    if (q.y < 0.5)
    {
        _25358 = step(0.0, q.y);
    }
    else
    {
        _25358 = border.y;
    }
    float inside = fast::min(border.x, border.z) * _25358;
    float layer = fast::clamp(q.y * 20.0, 0.5, 19.5);
    float4 _25376;
    if (inside == 0.0)
    {
        _25376 = float4(0.0);
    }
    else
    {
        _25376 = windowVolume.sample(windowVolumeSmplr, float3(q.xz, layer / 44.0)) * inside;
    }
    return _25376;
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
LampRay daylightRay(constant Frame& _1357, thread float& sheltered, thread float3& position, thread float3& sunLight, thread float3& domeLight, texture3d<float> windowVolume, sampler windowVolumeSmplr)
{
    LampRay ray = LampRay{ float3(0.0, 1.0, 0.0), float3(0.0), float3(0.0) };
    bool _25556 = (_1357.windowDay * sheltered) == 0.0;
    bool _25563;
    if (!_25556)
    {
        _25563 = _1357.pass > 1;
    }
    else
    {
        _25563 = _25556;
    }
    if (_25563)
    {
        return ray;
    }
    float4 light = throughWindows(_1357, position, windowVolume, windowVolumeSmplr);
    float4 param = light;
    float day = daylightIn(param);
    if (day < 0.0005000000237487256526947021484375)
    {
        return ray;
    }
    float4 param_1 = light;
    float param_2 = day;
    ray.direction = fromWindow(param_1, param_2);
    float straight = fast::max(dot(ray.direction.xz, float2(_1357.sun[0], _1357.sun[2])), 0.0);
    float3 view = domeLight + (sunLight * ((0.1599999964237213134765625 * fast::max(_1357.sun[1u], 0.0)) + (0.2199999988079071044921875 * straight)));
    ray.energy = view * ((1.2999999523162841796875 * sheltered) * day);
    return ray;
}

static inline __attribute__((always_inline))
float lampsBeside(thread const LampRay& daylight_1, thread float& sheltered)
{
    float3 param = daylight_1.energy;
    return (1.0 - (0.60000002384185791015625 * sheltered)) * (1.0 - (0.85000002384185791015625 * smoothstep(0.0, 0.550000011920928955078125, luma(param))));
}

static inline __attribute__((always_inline))
uint4 lampCell(thread const int3& cell, thread const int& level0, const device Cells& _11897)
{
    return _11897.lampCells[cell.x + (64 * (cell.z + (64 * (cell.y + (16 * level0)))))];
}

static inline __attribute__((always_inline))
uint4 lampsNearby(thread float3& position, const device Cells& _11897, const device Lamps& _11925)
{
    if (((device float*)&_11925.lampGrid[0])[3u] == 0.0)
    {
        return uint4(4294967295u);
    }
    for (int i = 0; i < 2; i++)
    {
        int3 cell = int3(floor((position - _11925.lampGrid[i].xyz) / float3(((device float*)&_11925.lampGrid[i])[3u])));
        bool _11959 = all(cell >= int3(0));
        bool _11966;
        if (_11959)
        {
            _11966 = all(cell < int3(64, 16, 64));
        }
        else
        {
            _11966 = _11959;
        }
        if (_11966)
        {
            int3 param = cell;
            int param_1 = i;
            return lampCell(param, param_1, _11897);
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
LampView lampView(thread float3& offset, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float extent = fast::max(float(int3(lampShadow.get_width(), lampShadow.get_height(), lampShadow.get_array_size()).x), 1.0);
    return LampView{ 12.0 / extent, dot(offset, offset), short(extent < 1536.0) };
}

static inline __attribute__((always_inline))
float lampDepth(thread const float& depth)
{
    return fast::clamp(0.5 + ((0.5 * (32.5 - (32.0 / fast::max(depth, 0.5)))) / 31.5), 0.0, 1.0);
}

static inline __attribute__((always_inline))
float4 lampFace(thread float3& q, thread float& face, thread const bool& fine)
{
    if (q.z < 0.0)
    {
        face += 1.0;
    }
    else
    {
        q.x = -q.x;
    }
    float depth = abs(q.z);
    float _12043;
    if (fine)
    {
        _12043 = depth - 0.0030000000260770320892333984375;
    }
    else
    {
        _12043 = (depth * 0.9900000095367431640625) - 0.0199999995529651641845703125;
    }
    float param = _12043;
    float compare = lampDepth(param);
    return float4((q.xy * (0.5 / depth)) + float2(0.5), face, compare);
}

static inline __attribute__((always_inline))
float lampTap(thread const float2& tile, thread const float& texel, thread float4& p, thread const float2& delta, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float2 uv = fast::clamp(p.xy + delta, float2(0.500999987125396728515625 * texel), float2(1.0 - (0.500999987125396728515625 * texel)));
    float2 param = uv;
    float2 _12086 = renderUV(param);
    float2 _12089 = (tile + _12086) / float2(12.0);
    p.x = _12089.x;
    p.y = _12089.y;
    return spvDepthCast(lampShadow).sample_compare(lampShadowSmplr, p.xy, uint(rint(p.z)), p.w);
}

static inline __attribute__((always_inline))
float2 lampBand(thread const float2& tile, thread const float& texel, thread float4& p, thread const float2& delta, thread const float& other, thread const float& bound, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float2 param = tile;
    float param_1 = texel;
    float4 param_2 = p;
    float2 param_3 = delta;
    float _12109 = lampTap(param, param_1, param_2, param_3, lampShadow, lampShadowSmplr);
    float first = _12109;
    if (first == bound)
    {
        return float2(first);
    }
    p.w = other;
    float2 param_4 = tile;
    float param_5 = texel;
    float4 param_6 = p;
    float2 param_7 = delta;
    float _12129 = lampTap(param_4, param_5, param_6, param_7, lampShadow, lampShadowSmplr);
    return float2(first, _12129);
}

static inline __attribute__((always_inline))
float lampFilter(thread const float2& tile, thread const float& texel, thread float4& p, thread const float& depth, thread const float& open, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float z = depth * 38.59999847412109375;
    float base = floor(z);
    float certain = float(open > 0.5);
    float param = ((base - 1.0) + certain) / 40.0;
    p.w = lampDepth(param);
    float param_1 = (base - certain) / 40.0;
    float other = lampDepth(param_1);
    float2 _12162;
    if (open < 1.0)
    {
        float2 param_2 = tile;
        float param_3 = texel;
        float4 param_4 = p;
        float2 param_5 = float2(0.0);
        float param_6 = other;
        float param_7 = fast::max(open, certain);
        float2 _12178 = lampBand(param_2, param_3, param_4, param_5, param_6, param_7, lampShadow, lampShadowSmplr);
        _12162 = _12178;
    }
    else
    {
        _12162 = float2(1.0);
    }
    float2 centre = _12162;
    bool _12183 = open == 0.0;
    bool _12189;
    if (_12183)
    {
        _12189 = centre.y == 1.0;
    }
    else
    {
        _12189 = _12183;
    }
    if (_12189)
    {
        return 0.0;
    }
    float solid = smoothstep(0.0, 0.5, abs(open - 0.5));
    float radius = fast::min(0.5 * texel, 0.005859375) * (1.0 - (0.1500000059604644775390625 * solid));
    float2 a = float2(radius);
    float2 b = float2(-radius, radius);
    float2 param_8 = tile;
    float param_9 = texel;
    float4 param_10 = p;
    float2 param_11 = a;
    float param_12 = other;
    float param_13 = certain;
    float2 _12228 = lampBand(param_8, param_9, param_10, param_11, param_12, param_13, lampShadow, lampShadowSmplr);
    float2 param_14 = tile;
    float param_15 = texel;
    float4 param_16 = p;
    float2 param_17 = -a;
    float param_18 = other;
    float param_19 = certain;
    float2 _12242 = lampBand(param_14, param_15, param_16, param_17, param_18, param_19, lampShadow, lampShadowSmplr);
    float2 param_20 = tile;
    float param_21 = texel;
    float4 param_22 = p;
    float2 param_23 = b;
    float param_24 = other;
    float param_25 = certain;
    float2 _12256 = lampBand(param_20, param_21, param_22, param_23, param_24, param_25, lampShadow, lampShadowSmplr);
    float2 param_26 = tile;
    float param_27 = texel;
    float4 param_28 = p;
    float2 param_29 = -b;
    float param_30 = other;
    float param_31 = certain;
    float2 _12271 = lampBand(param_26, param_27, param_28, param_29, param_30, param_31, lampShadow, lampShadowSmplr);
    float2 sum = ((_12228 + _12242) + _12256) + _12271;
    float2 result = ((sum + centre) * 0.20000000298023223876953125) - smoothstep(float2(0.0), float2(1.0), centre - float2(open));
    float t = smoothstep(base, base + 1.0, z);
    float _12300;
    if (certain > 0.0)
    {
        _12300 = 1.0 - t;
    }
    else
    {
        _12300 = t;
    }
    return mix(fast::max(0.0, result.x), fast::max(0.0, result.y), _12300);
}

static inline __attribute__((always_inline))
float lampTent(thread const float2& tile, thread const float& texel, thread const float4& p, thread const float& open, thread const float& share, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float edge = share * smoothstep(0.0, 0.3499999940395355224609375, fast::min(open, 1.0 - open));
    if (edge == 0.0)
    {
        return open;
    }
    float2 a = float2(0.75, 0.25) * texel;
    float2 b = float2(-0.25, 0.75) * texel;
    float2 param = tile;
    float param_1 = texel;
    float4 param_2 = p;
    float2 param_3 = a;
    float _12343 = lampTap(param, param_1, param_2, param_3, lampShadow, lampShadowSmplr);
    float2 param_4 = tile;
    float param_5 = texel;
    float4 param_6 = p;
    float2 param_7 = -a;
    float _12353 = lampTap(param_4, param_5, param_6, param_7, lampShadow, lampShadowSmplr);
    float2 param_8 = tile;
    float param_9 = texel;
    float4 param_10 = p;
    float2 param_11 = b;
    float _12363 = lampTap(param_8, param_9, param_10, param_11, lampShadow, lampShadowSmplr);
    float2 param_12 = tile;
    float param_13 = texel;
    float4 param_14 = p;
    float2 param_15 = -b;
    float _12374 = lampTap(param_12, param_13, param_14, param_15, lampShadow, lampShadowSmplr);
    float sum = ((_12343 + _12353) + _12363) + _12374;
    return mix(open, 0.25 * sum, edge);
}

static inline __attribute__((always_inline))
float lampCube(thread const float3& ray, thread const float2& tile, thread const float& texel, thread const bool& fine, thread const float& tent_1, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float3 size = abs(ray);
    float3 q = ray;
    float face = 4.0;
    bool _12393 = size.x > size.y;
    bool _12401;
    if (_12393)
    {
        _12401 = size.x > size.z;
    }
    else
    {
        _12401 = _12393;
    }
    if (_12401)
    {
        q = ray.yzx;
        face = 0.0;
    }
    else
    {
        if (size.y > size.z)
        {
            q = ray.zxy;
            face = 2.0;
        }
    }
    float depth = abs(q.z);
    if (depth <= 0.5)
    {
        return 1.0;
    }
    float3 param = q;
    float param_1 = face;
    bool param_2 = fine;
    float4 _12432 = lampFace(param, param_1, param_2);
    float4 p = _12432;
    float2 param_3 = tile;
    float param_4 = texel;
    float4 param_5 = p;
    float2 param_6 = float2(0.0);
    float _12441 = lampTap(param_3, param_4, param_5, param_6, lampShadow, lampShadowSmplr);
    float open = _12441;
    float2 border = float2(depth) - abs(q.xy);
    float rim = fast::min(border.x, border.y);
    if (rim < (depth * texel))
    {
        float2 w = float2(1.0) - smoothstep(float2(0.0), float2(depth * texel), border);
        if (w.x > 0.0)
        {
            float3 param_7 = q.yzx;
            float param_8 = mod(face + 2.0, 6.0);
            bool param_9 = fine;
            float4 _12488 = lampFace(param_7, param_8, param_9);
            float2 param_10 = tile;
            float param_11 = texel;
            float4 param_12 = _12488;
            float2 param_13 = float2(0.0);
            float _12495 = lampTap(param_10, param_11, param_12, param_13, lampShadow, lampShadowSmplr);
            open += (w.x * _12495);
        }
        if (w.y > 0.0)
        {
            float3 param_14 = q.zxy;
            float param_15 = mod(face + 4.0, 6.0);
            bool param_16 = fine;
            float4 _12515 = lampFace(param_14, param_15, param_16);
            float2 param_17 = tile;
            float param_18 = texel;
            float4 param_19 = _12515;
            float2 param_20 = float2(0.0);
            float _12522 = lampTap(param_17, param_18, param_19, param_20, lampShadow, lampShadowSmplr);
            open += (w.y * _12522);
        }
        return fast::clamp(open / ((1.0 + w.x) + w.y), 0.0, 1.0);
    }
    float interior = smoothstep(depth * texel, (3.0 * depth) * texel, rim);
    float _12548;
    if (fine)
    {
        float2 param_21 = tile;
        float param_22 = texel;
        float4 param_23 = p;
        float param_24 = depth;
        float param_25 = open;
        float _12561 = lampFilter(param_21, param_22, param_23, param_24, param_25, lampShadow, lampShadowSmplr);
        _12548 = _12561;
    }
    else
    {
        float2 param_26 = tile;
        float param_27 = texel;
        float4 param_28 = p;
        float param_29 = open;
        float param_30 = tent_1;
        _12548 = lampTent(param_26, param_27, param_28, param_29, param_30, lampShadow, lampShadowSmplr);
    }
    return mix(open, _12548, interior);
}

static inline __attribute__((always_inline))
float lampOpen(thread const int& i, thread const float3& n, thread const float& d2, thread const LampView& view, constant Frame& _1357, thread float3& offset, const device Lamps& _11925, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float3 ray = (float3(_1357.origin) - float3(_11925.lamp[i].position)) + offset;
    float3 size = abs(ray);
    float depth = fast::max(size.x, fast::max(size.y, size.z));
    bool _12601 = depth <= 0.5;
    bool _12609;
    if (!_12601)
    {
        _12609 = _11925.lamp[i].place < 0.0;
    }
    else
    {
        _12609 = _12601;
    }
    if (_12609)
    {
        return 1.0;
    }
    float2 tile = float2(mod(_11925.lamp[i].place, 12.0), floor(_11925.lamp[i].place / 12.0));
    float span = (2.0 * depth) * view.texel;
    float range2 = fast::max(view.eye2, d2);
    float fine = 0.0;
    if (range2 < 12.25)
    {
        fine = (1.0 - smoothstep(4.0, 12.25, range2)) * smoothstep(0.449999988079071044921875, 0.85000002384185791015625, (-dot(n, ray)) / depth);
    }
    float open = 1.0;
    if (fine < 1.0)
    {
        float coarse = 0.02999999932944774627685546875 + (0.0199999995529651641845703125 * depth);
        if (bool(view.reduced))
        {
            coarse = fast::max(coarse, 1.5499999523162841796875 * span);
        }
        float _12672;
        if (bool(view.reduced))
        {
            _12672 = 0.0;
        }
        else
        {
            _12672 = 1.0 - smoothstep(0.0, 0.300000011920928955078125, fine);
        }
        float tent_1 = _12672;
        float3 param = ray + (n * coarse);
        float2 param_1 = tile;
        float param_2 = view.texel;
        bool param_3 = false;
        float param_4 = tent_1;
        open = lampCube(param, param_1, param_2, param_3, param_4, lampShadow, lampShadowSmplr);
    }
    if (fine == 0.0)
    {
        return open;
    }
    float3 across = float3(1.0) - smoothstep(float3(0.0), float3(4.0 * span), size - fast::max(size.yzx, size.zxy));
    float bias0 = 0.001000000047497451305389404296875 + (span * (0.300000011920928955078125 + dot(across, abs(n))));
    float3 param_5 = ray + (n * bias0);
    float2 param_6 = tile;
    float param_7 = view.texel;
    bool param_8 = true;
    float param_9 = 0.0;
    return mix(open, lampCube(param_5, param_6, param_7, param_8, param_9, lampShadow, lampShadowSmplr), fine);
}

static inline __attribute__((always_inline))
float4 moverPlace(thread float3& ray)
{
    float3 size = abs(ray);
    float face = 4.0;
    bool _12754 = size.x > size.y;
    bool _12762;
    if (_12754)
    {
        _12762 = size.x > size.z;
    }
    else
    {
        _12762 = _12754;
    }
    if (_12762)
    {
        ray = ray.yzx;
        face = 0.0;
    }
    else
    {
        if (size.y > size.z)
        {
            ray = ray.zxy;
            face = 2.0;
        }
    }
    float3 param = ray;
    float param_1 = face;
    bool param_2 = true;
    float4 _12782 = lampFace(param, param_1, param_2);
    return float4(_12782.xyz, abs(ray.z));
}

static inline __attribute__((always_inline))
bool moverBefore(thread const float3& ray, thread const int& row, const device Lamps& _11925)
{
    float3 param = ray;
    float4 _12796 = moverPlace(param);
    float4 p = _12796;
    int2 cell = min(int2(p.xy * 16.0), int2(15));
    int bit = ((((row * 6) + int(p.z)) * 256) + (cell.y * 16)) + cell.x;
    return (((device uint*)&_11925.moverCells[bit >> 7])[(bit >> 5) & 3] & (1u << uint(bit & 31))) != 0u;
}

static inline __attribute__((always_inline))
float moverTap(thread const float3& ray, thread const float& row, thread const float& texel, thread const float& lift, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float3 param = ray;
    float4 _12841 = moverPlace(param);
    float4 p = _12841;
    float2 uv = fast::clamp(p.xy, float2(0.500999987125396728515625 * texel), float2(1.0 - (0.500999987125396728515625 * texel)));
    float2 param_1 = uv;
    float2 _12860 = renderUV(param_1);
    float param_2 = p.w - lift;
    float4 _12872 = float4((float2(p.z, row) + _12860) / float2(6.0), 7.0, lampDepth(param_2));
    return spvDepthCast(lampShadow).sample_compare(lampShadowSmplr, _12872.xy, uint(rint(_12872.z)), _12872.w);
}

static inline __attribute__((always_inline))
float moverRing(thread const float3& ray, thread const float3& a, thread const float3& b, thread const float& row, thread const float& texel, thread const float& lift, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float3 param = ray + a;
    float param_1 = row;
    float param_2 = texel;
    float param_3 = lift;
    float3 param_4 = ray - a;
    float param_5 = row;
    float param_6 = texel;
    float param_7 = lift;
    float3 param_8 = ray + b;
    float param_9 = row;
    float param_10 = texel;
    float param_11 = lift;
    float3 param_12 = ray - b;
    float param_13 = row;
    float param_14 = texel;
    float param_15 = lift;
    return 0.25 * (((moverTap(param, param_1, param_2, param_3, lampShadow, lampShadowSmplr) + moverTap(param_4, param_5, param_6, param_7, lampShadow, lampShadowSmplr)) + moverTap(param_8, param_9, param_10, param_11, lampShadow, lampShadowSmplr)) + moverTap(param_12, param_13, param_14, param_15, lampShadow, lampShadowSmplr));
}

static inline __attribute__((always_inline))
float moverOpen(thread const int& i, thread const float3& n, thread const float& light, thread const LampView& view, constant Frame& _1357, thread float3& offset, const device Lamps& _11925, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float strength = fract(_11925.lamp[i].mover) * smoothstep(0.0500000007450580596923828125, 0.100000001490116119384765625, light);
    if (strength == 0.0)
    {
        return 1.0;
    }
    float3 ray = (float3(_1357.origin) - float3(_11925.lamp[i].position)) + offset;
    float dist = length(ray);
    if (dist < 0.5)
    {
        return 1.0;
    }
    float row = floor(_11925.lamp[i].mover);
    float3 param = ray;
    int param_1 = int(row);
    if (!moverBefore(param, param_1, _11925))
    {
        return 1.0;
    }
    float texel = 0.5 * view.texel;
    float span = (2.0 * dist) * texel;
    float slant = 1.0 - fast::clamp((-dot(n, ray)) / dist, 0.0, 1.0);
    ray += (n * (0.006000000052154064178466796875 + (span * (0.4000000059604644775390625 + (1.2000000476837158203125 * slant)))));
    float3 _13005;
    if (abs(n.y) > 0.699999988079071044921875)
    {
        _13005 = float3(0.0, n.z, -n.y);
    }
    else
    {
        _13005 = float3(n.z, 0.0, -n.x);
    }
    float3 a = fast::normalize(_13005);
    float3 b = cross(n, a);
    float nearby = fast::max(0.02999999932944774627685546875, span);
    float3 param_2 = ray;
    float3 param_3 = a * nearby;
    float3 param_4 = b * nearby;
    float param_5 = row;
    float param_6 = texel;
    float param_7 = 0.00999999977648258209228515625;
    return mix(1.0, moverRing(param_2, param_3, param_4, param_5, param_6, param_7, lampShadow, lampShadowSmplr), strength);
}

static inline __attribute__((always_inline))
float spotLobe(thread const float3& ray, thread const Spot& spot_1, thread const float3& right, thread const float3& up)
{
    float depth = dot(ray, spot_1.axis);
    if (depth <= 0.0199999995529651641845703125)
    {
        return 0.0;
    }
    float2 at = float2(dot(ray, right), dot(ray, up)) / float2(depth);
    float aside = abs(at.x) / spot_1.slope;
    if (spot_1.lift > spot_1.slope)
    {
        float away = length(at) / spot_1.slope;
        return exp(((-2.0) * away) * away) * (1.0 - smoothstep(0.699999988079071044921875, 1.0, away));
    }
    float below = (spot_1.lift + (0.2199999988079071044921875 * fast::clamp(at.x, 0.0, 0.23999999463558197021484375))) - at.y;
    float beam = (exp(((-11.0) * fast::max(below, 0.0)) - ((2.2000000476837158203125 * aside) * aside)) * depth) / (depth + 10.0);
    return (smoothstep(-0.0040000001899898052215576171875, 0.01400000043213367462158203125, below) * beam) * (1.0 - smoothstep(0.75, 1.0, aside));
}

static inline __attribute__((always_inline))
float twinLobe(thread const float3& ray, thread const Spot& spot_1, thread const float3& right, thread const float3& up)
{
    float3 param = ray + (right * spot_1.twin);
    Spot param_1 = spot_1;
    float3 param_2 = right;
    float3 param_3 = up;
    float3 param_4 = ray - (right * spot_1.twin);
    Spot param_5 = spot_1;
    float3 param_6 = right;
    float3 param_7 = up;
    return 0.5 * (spotLobe(param, param_1, param_2, param_3) + spotLobe(param_4, param_5, param_6, param_7));
}

static inline __attribute__((always_inline))
float spotOpen(thread const Spot& spot_1, thread float3& ray, thread const float3& n, thread const float3& right, thread const float3& up, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float near = 0.300000011920928955078125;
    float depth = dot(ray, spot_1.axis);
    ray += (n * (0.01200000010430812835693359375 + (0.0040000001899898052215576171875 * depth)));
    depth = dot(ray, spot_1.axis);
    float2 at = float2(dot(ray, right), dot(ray, up)) / float2(depth * spot_1.slope);
    bool _13204 = depth < near;
    bool _13217;
    if (!_13204)
    {
        _13217 = fast::max(abs(at.x), abs(at.y)) > 0.99500000476837158203125;
    }
    else
    {
        _13217 = _13204;
    }
    if (_13217)
    {
        return 1.0;
    }
    float2 place = float2(mod(spot_1.picture, 2.0), floor(spot_1.picture / 2.0));
    float compare = (spot_1.range / (spot_1.range - near)) * (1.0 - (near / ((depth * 0.99800002574920654296875) - 0.00999999977648258209228515625)));
    float2 param = (at * 0.5) + float2(0.5);
    float2 _13252 = renderUV(param);
    float4 _13259 = float4((place + _13252) / float2(2.0), 6.0, compare);
    return spvDepthCast(lampShadow).sample_compare(lampShadowSmplr, _13259.xy, uint(rint(_13259.z)), _13259.w);
}

static inline __attribute__((always_inline))
float spotShare(thread const int& i, thread const float3& way, thread const float3& n, const device Lamps& _11925, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float3 ray = -way;
    float depth = dot(ray, float3(_11925.spots[i].axis));
    float aside = dot(ray.xz, _11925.spots[i].right);
    bool _13281 = depth <= 0.0199999995529651641845703125;
    bool _13297;
    if (!_13281)
    {
        _13297 = abs(aside) > ((depth * _11925.spots[i].slope) + _11925.spots[i].twin);
    }
    else
    {
        _13297 = _13281;
    }
    if (_13297)
    {
        return 0.0;
    }
    Spot spot_1;
    spot_1.axis = float3(_11925.spots[i].axis);
    spot_1.stop = _11925.spots[i].stop;
    spot_1.slope = _11925.spots[i].slope;
    spot_1.lift = _11925.spots[i].lift;
    spot_1.twin = _11925.spots[i].twin;
    spot_1.picture = _11925.spots[i].picture;
    spot_1.shade = _11925.spots[i].shade;
    spot_1.range = _11925.spots[i].range;
    spot_1.right = _11925.spots[i].right;
    float3 right = float3(spot_1.right.x, 0.0, spot_1.right.y);
    float3 up = cross(right, spot_1.axis);
    if (dot(ray, up) > (depth * (fast::min(spot_1.lift, spot_1.slope) + 0.0599999986588954925537109375)))
    {
        return 0.0;
    }
    float3 param = ray;
    Spot param_1 = spot_1;
    float3 param_2 = right;
    float3 param_3 = up;
    float light = fast::max(twinLobe(param, param_1, param_2, param_3) - 0.00200000009499490261077880859375, 0.0);
    if (light == 0.0)
    {
        return 0.0;
    }
    float _13371;
    if (spot_1.shade > 0.0)
    {
        Spot param_4 = spot_1;
        float3 param_5 = ray;
        float3 param_6 = n;
        float3 param_7 = right;
        float3 param_8 = up;
        float _13384 = spotOpen(param_4, param_5, param_6, param_7, param_8, lampShadow, lampShadowSmplr);
        _13371 = _13384;
    }
    else
    {
        _13371 = 1.0;
    }
    float open = _13371;
    float walled = 1.0 - smoothstep(spot_1.stop + 0.300000011920928955078125, spot_1.stop + 0.60000002384185791015625, depth);
    return light * mix(walled, open, spot_1.shade);
}

static inline __attribute__((always_inline))
float3 spotTwin(thread const int& i, const device Lamps& _11925)
{
    return float3(((device float*)&_11925.spots[i].right)[0u], 0.0, ((device float*)&_11925.spots[i].right)[1u]) * _11925.spots[i].twin;
}

static inline __attribute__((always_inline))
void aimed(thread const int& i, thread const float3& n, thread float& energy, thread float3& twin, thread float3& position, const device Lamps& _11925, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    bool _13420 = energy <= 0.0;
    bool _13428;
    if (!_13420)
    {
        _13428 = _11925.lamp[i].place > (-1.5);
    }
    else
    {
        _13428 = _13420;
    }
    if (_13428)
    {
        return;
    }
    int spot_1 = int((-1.5) - _11925.lamp[i].place);
    int param = spot_1;
    float3 param_1 = float3(_11925.lamp[i].position) - position;
    float3 param_2 = n;
    energy *= spotShare(param, param_1, param_2, _11925, lampShadow, lampShadowSmplr);
    int param_3 = spot_1;
    twin = spotTwin(param_3, _11925);
}

static inline __attribute__((always_inline))
void lampPair(thread const int& a, thread int& b, thread const float3& n, thread const LampView& view, thread LampRay& first, thread LampRay& second, constant Frame& _1357, thread float3& offset, thread float3& position, const device Lamps& _11925, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    bool paired = b != 255;
    if (!paired)
    {
        b = a;
    }
    float3 u = float3(_11925.lamp[a].position) - position;
    float3 w = float3(_11925.lamp[b].position) - position;
    float2 d2 = float2(dot(u, u), dot(w, w));
    float2 edge = d2 * float2(_11925.lamp[a].edge, _11925.lamp[b].edge);
    bool _13504;
    if (paired)
    {
        _13504 = edge.y < 1.0;
    }
    else
    {
        _13504 = paired;
    }
    bool2 valid = bool2(edge.x < 1.0, _13504);
    float2 shade = float2(_11925.lamp[a].shade, _11925.lamp[b].shade);
    float2 falloff = float2(1.0) - (edge * edge);
    float2 energy = (falloff * falloff) / (float2(1.0) + (d2 * float2(_11925.lamp[a].core, _11925.lamp[b].core)));
    float2 open = float2(1.0);
    for (int j = 0; j < 2; j++)
    {
        if (!valid[j])
        {
            continue;
        }
        int i = (j == 0) ? a : b;
        if (shade[j] > 0.0)
        {
            int param = i;
            float3 param_1 = n;
            float param_2 = d2[j];
            LampView param_3 = view;
            open[j] = mix(1.0, lampOpen(param, param_1, param_2, param_3, _1357, offset, _11925, lampShadow, lampShadowSmplr), shade[j]);
        }
        bool _13584 = _11925.lamp[i].mover >= 0.0;
        bool _13591;
        if (_13584)
        {
            _13591 = open[j] > 0.0;
        }
        else
        {
            _13591 = _13584;
        }
        if (_13591)
        {
            int param_4 = i;
            float3 param_5 = n;
            float param_6 = energy[j];
            LampView param_7 = view;
            open[j] *= moverOpen(param_4, param_5, param_6, param_7, _1357, offset, _11925, lampShadow, lampShadowSmplr);
        }
    }
    float2 inverseLength = rsqrt(fast::max(d2, float2(9.9999997473787516355514526367188e-05)));
    u *= inverseLength.x;
    w *= inverseLength.y;
    energy = select(float2(0.0), (energy * 2.0) * open, valid);
    float3 p = float3(0.0);
    float3 q = float3(0.0);
    int param_8 = a;
    float3 param_9 = n;
    float param_10 = energy.x;
    float3 param_11 = p;
    aimed(param_8, param_9, param_10, param_11, position, _11925, lampShadow, lampShadowSmplr);
    energy.x = param_10;
    p = param_11;
    int param_12 = b;
    float3 param_13 = n;
    float param_14 = energy.y;
    float3 param_15 = q;
    aimed(param_12, param_13, param_14, param_15, position, _11925, lampShadow, lampShadowSmplr);
    energy.y = param_14;
    q = param_15;
    first = LampRay{ u, float3(_11925.lamp[a].light) * energy.x, p * inverseLength.x };
    second = LampRay{ w, float3(_11925.lamp[b].light) * energy.y, q * inverseLength.y };
}

static inline __attribute__((always_inline))
void addLamp(thread const LampRay& ray, thread const float3& base, thread const float3& n, thread const float3& v, thread const float& pore, thread float3& total, thread float3& rgb, constant Frame& _1357, thread float& wetness, thread float3& softness, thread float& gleam, thread float& matte, thread float3& sparkle, thread float& glitter, thread float& hairDepth, thread float& stockingCover, thread float& threads, constant Draw& _3106, thread float2& secondary, thread float4& tint, thread float3& fiber, thread float3& clothWeft)
{
    if (all(ray.energy == float3(0.0)))
    {
        return;
    }
    float3 param = n;
    float3 param_1 = ray.direction;
    total += (ray.energy * (float3(0.180000007152557373046875) + (received(param, param_1, _1357, softness, stockingCover, _3106) * 0.819999992847442626953125)));
    float3 param_2 = base;
    float3 param_3 = n;
    float3 param_4 = v;
    float3 param_5 = ray.direction;
    float param_6 = pore;
    float3 param_7 = n;
    float3 param_8 = v;
    float3 param_9 = ray.direction;
    rgb += (((base * 0.180000007152557373046875) + ((lit(param_2, param_3, param_4, param_5, param_6, _1357, wetness, softness, gleam, matte, sparkle, glitter, hairDepth, stockingCover, threads, _3106, secondary, tint, fiber, clothWeft) + float3(wetSheen(param_7, param_8, param_9, wetness, stockingCover, _3106, secondary))) * 0.819999992847442626953125)) * ray.energy);
}

static inline __attribute__((always_inline))
LampRay windowRay(constant Frame& _1357, thread float3& position, texture3d<float> windowVolume, sampler windowVolumeSmplr)
{
    float night = _1357.windowGlow * (1.0 - smoothstep(-0.119999997317790985107421875, 0.100000001490116119384765625, _1357.skySun.y));
    LampRay ray = LampRay{ float3(0.0, 1.0, 0.0), float3(0.0), float3(0.0) };
    if (night == 0.0)
    {
        return ray;
    }
    float4 light = throughWindows(_1357, position, windowVolume, windowVolumeSmplr);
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
float3 neonLight(thread const float3& n, constant Frame& _1357, thread float3& position, texture3d<float> windowVolume, sampler windowVolumeSmplr)
{
    float night = _1357.neon * _1357.skySun.w;
    if (night == 0.0)
    {
        return float3(0.0);
    }
    float3 q = (((position + (n * 0.60000002384185791015625)) - _1357.skylight.xyz) - float3(0.0, 4.5, 0.0)) / float3(144.0, 18.0, 144.0);
    float3 border = fast::clamp(float3(16.0, 7.0, 16.0) * fast::min(q, float3(1.0) - q), float3(0.0), float3(1.0));
    float inside = (border.x * border.y) * border.z;
    if (inside == 0.0)
    {
        return float3(0.0);
    }
    float layer = 20.0 + fast::clamp(q.y * 24.0, 0.5, 23.5);
    return windowVolume.sample(windowVolumeSmplr, float3(q.xz, layer / 44.0)).xyz * ((5.0 * night) * inside);
}

static inline __attribute__((always_inline))
bool unlit(constant Draw& _3106, thread float4& tint)
{
    bool _26810 = _3106.surface == 0;
    bool _26816;
    if (_26810)
    {
        _26816 = tint.w < 0.00999999977648258209228515625;
    }
    else
    {
        _26816 = _26810;
    }
    return _26816;
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _1357 [[buffer(0)]], constant Folds& _24882 [[buffer(1)]], constant Draw& _3106 [[buffer(2)]], const device Lamps& _11925 [[buffer(3)]], const device Cells& _11897 [[buffer(4)]], texture2d<float> texture0 [[texture(0)]], texture2d_array<float> shadowMap [[texture(1)]], texture2d_array<float> shadowDepth [[texture(2)]], texture2d<float> noiseMap [[texture(3)]], texture3d<float> skyVolume [[texture(4)]], texture2d_array<float> lampShadow [[texture(5)]], texture2d<float> fabricSheet [[texture(6)]], texture3d<float> windowVolume [[texture(7)]], sampler texture0Smplr [[sampler(0)]], sampler shadowMapSmplr [[sampler(1)]], sampler shadowDepthSmplr [[sampler(2)]], sampler noiseMapSmplr [[sampler(3)]], sampler skyVolumeSmplr [[sampler(4)]], sampler lampShadowSmplr [[sampler(5)]], sampler fabricSheetSmplr [[sampler(6)]], sampler windowVolumeSmplr [[sampler(7)]], bool gl_FrontFacing [[front_facing]], float4 gl_FragCoord [[position]])
{
    rpc_main_out out = {};
    float4 weather = _1357.weatherHere;
    float thunder = _1357.storm.w;
    float wetness = 0.0;
    float3 softness = float3(0.0);
    float gleam = 0.0;
    float matte = 0.0;
    float3 sparkle = float3(0.0);
    float glitter = 0.0;
    float fine = 0.100000001490116119384765625;
    float hairDepth = 1.0;
    float veil = 0.0;
    float3 veilLight = float3(0.0);
    float stockingCover = 0.0;
    float threads = 1.0;
    float sheltered = 0.0;
    float3 clothWeft = (dfdy(in.offset) * dfdx(in.rest.y)) - (dfdx(in.offset) * dfdy(in.rest.y));
    bool _26995 = _3106.surface == 6;
    float3 position;
    float3 sunLight;
    float3 domeLight;
    float3 zenithLight;
    float3 coverLight;
    float3 airLight;
    float3 lateLight;
    float3 emberLight;
    bool _27002;
    if (!_26995)
    {
        _27002 = _3106.surface == 8;
    }
    else
    {
        _27002 = _26995;
    }
    bool _27009;
    if (!_27002)
    {
        _27009 = _3106.surface == 19;
    }
    else
    {
        _27009 = _27002;
    }
    bool softLayer = _27009;
    bool _27012 = _3106.lodFade != 0.0;
    bool _27024;
    if (_27012)
    {
        bool _27016 = !softLayer;
        bool _27023;
        if (!_27016)
        {
            _27023 = _1357.pass == 1;
        }
        else
        {
            _27023 = _27016;
        }
        _27024 = _27023;
    }
    else
    {
        _27024 = _27012;
    }
    if (_27024)
    {
        lodCoverage(_3106, gl_FragCoord);
    }
    bool param = true;
    bool param_1 = _3106.cameraOwner != 0u;
    recordMotion(param, param_1, _1357, in.offset, in.former, out.finalMotion);
    float3 param_2 = float3(0.0);
    float param_3 = 1.0;
    recordAlbedo(param_2, param_3, out.finalAlbedo);
    position = in.offset + float3(_1357.origin);
    float2 param_4 = position.xz;
    setDaylight(param_4, weather, _1357, thunder, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight);
    dimHalls(_1357, position, sunLight, domeLight, zenithLight, airLight);
    float param_5;
    float3 _27049 = albedo(param_5, _1357, gleam, matte, sparkle, glitter, fine, stockingCover, in.offset, position, _3106, in.uv, in.rest, in.secondary, in.tint, texture0, texture0Smplr, in.normal, gl_FrontFacing, fabricSheet, fabricSheetSmplr);
    float opacity = param_5;
    float3 base = _27049;
    if (softLayer)
    {
        opacity *= (1.0 - _3106.lodFade);
    }
    if (_1357.pass == 1)
    {
        out.finalColor = float4(1.0);
        return out;
    }
    base *= hollow(stockingCover, _3106, in.tint);
    float3 n = fast::normalize(in.normal);
    bool _27075 = _3106.surface != 0;
    bool _27080;
    if (_27075)
    {
        _27080 = !gl_FrontFacing;
    }
    else
    {
        _27080 = _27075;
    }
    bool _27085;
    if (_27080)
    {
        _27085 = !hair(_3106);
    }
    else
    {
        _27085 = _27080;
    }
    if (_27085)
    {
        n = -n;
    }
    float3 param_6 = base;
    float3 param_7 = n;
    showBones(param_6, param_7, in.offset, _3106, in.rest);
    base = param_6;
    n = param_7;
    float3 param_8 = n;
    feelSkin(param_8, softness, in.offset);
    float3 param_9 = base;
    float3 param_10 = n;
    foldCloth(param_9, param_10, _1357, in.offset, _3106, in.uv, in.rest, _24882);
    base = param_9;
    n = param_10;
    if (leather(_3106, in.secondary))
    {
        float3 param_11 = n;
        n = leatherNormal(param_11, in.offset, in.rest, in.secondary);
    }
    float3 v = -fast::normalize(in.offset);
    if (hair(_3106))
    {
        float3 param_12 = base;
        float3 param_13 = n;
        float3 param_14 = v;
        shadeHair(param_12, param_13, param_14, hairDepth, in.tint);
        base = param_12;
        n = param_13;
    }
    float3 param_15 = base;
    float3 param_16 = n;
    clothSurface(param_15, param_16, threads, in.offset, _3106, in.rest, in.secondary);
    base = param_15;
    n = param_16;
    bool _27138 = _3106.surface == 1;
    bool _27153;
    if (_27138)
    {
        bool _27144 = _3106.detail.w == (-64.0);
        bool _27152;
        if (!_27144)
        {
            _27152 = _3106.detail.w == (-128.0);
        }
        else
        {
            _27152 = _27144;
        }
        _27153 = _27152;
    }
    else
    {
        _27153 = _27138;
    }
    bool _27159;
    if (!_27153)
    {
        _27159 = clothCode(_3106) >= 192;
    }
    else
    {
        _27159 = _27153;
    }
    if (_27159)
    {
        float3 param_17 = base;
        float3 param_18 = n;
        float3 param_19 = v;
        showBelow(param_17, param_18, param_19, in.offset, _3106, in.rest, in.secondary, fabricSheet, fabricSheetSmplr);
        base = param_17;
        n = param_18;
    }
    else
    {
        if (holed(_3106, in.secondary))
        {
            float3 param_20 = base;
            float _27177 = openStitches(param_20, threads, _3106);
            base = param_20;
            opacity = _27177;
        }
        else
        {
            bool _27180 = sheer(_3106);
            bool _27187;
            if (_27180)
            {
                int param_21 = material(_3106);
                _27187 = !openwork(param_21);
            }
            else
            {
                _27187 = _27180;
            }
            if (_27187)
            {
                float3 param_22 = base;
                float3 param_23 = n;
                float3 param_24 = v;
                showBelow(param_22, param_23, param_24, in.offset, _3106, in.rest, in.secondary, fabricSheet, fabricSheetSmplr);
                base = param_22;
                n = param_23;
            }
        }
    }
    if (_3106.surface == 17)
    {
        float3 param_25 = base;
        float3 param_26 = n;
        float3 param_27 = v;
        float3 _27210 = mannequin(param_25, param_26, param_27, weather, _1357, veil, veilLight, in.offset, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr, _3106, sunLight, domeLight, airLight, emberLight, skyVolume, skyVolumeSmplr);
        float3 param_28 = _27210;
        float param_29 = 1.0;
        float3 param_30 = airLight;
        float4 _27215 = developed(param_28, param_29, param_30, _1357);
        out.finalColor = _27215;
        return out;
    }
    if (_1357.pass >= 2)
    {
        float3 param_31 = base;
        float3 param_32 = n;
        float3 param_33 = v;
        float3 color = portrait(param_31, param_32, param_33, _1357, wetness, softness, gleam, matte, sparkle, glitter, hairDepth, stockingCover, threads, in.offset, shadowDepth, shadowDepthSmplr, _3106, in.rest, in.secondary, in.tint, in.fiber, clothWeft);
        if (_3106.surface == 3)
        {
            float3 param_34 = color;
            float3 param_35 = base;
            float3 param_36 = float3(1.0);
            color = eyeLight(param_34, param_35, param_36, in.uv);
        }
        out.finalColor = float4(color, opacity);
        return out;
    }
    float3 param_37 = base;
    float3 param_38 = n;
    soakSurface(param_37, param_38, wetness, stockingCover, _3106, in.secondary);
    base = param_37;
    float3 param_39 = float3(0.0);
    float2 around_1 = surroundings(param_39, _1357, position, skyVolume, skyVolumeSmplr);
    float open = around_1.x;
    sheltered = around_1.y * (1.0 - open);
    float3 param_40 = n;
    float param_41 = sunlight(param_40, weather, _1357, in.offset, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr);
    float3 key = sunLight * besideShade(param_41, _1357, stockingCover, _3106);
    float3 param_42 = n;
    float3 glow = sunLight * sunThrough(param_42, weather, _1357, stockingCover, in.offset, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr, _3106);
    bool _27280 = skinSurface(stockingCover, _3106);
    bool _27285;
    if (!_27280)
    {
        _27285 = cloth(stockingCover, _3106, in.secondary);
    }
    else
    {
        _27285 = _27280;
    }
    float _27286;
    if (_27285)
    {
        _27286 = pores(in.rest);
    }
    else
    {
        _27286 = 0.0;
    }
    float grain_1 = _27286;
    float pore = skinSurface(stockingCover, _3106) ? grain_1 : 0.0;
    bool _27297 = !hair(_3106);
    bool _27305;
    if (_27297)
    {
        _27305 = fast::max(_1357.polish, wetness) > 0.0;
    }
    else
    {
        _27305 = _27297;
    }
    if (_27305)
    {
        float3 param_43 = n;
        float param_44 = ((9.0000001364387571811676025390625e-05 * _1357.polish) * grain_1) + (0.000349999987520277500152587890625 * beads(wetness, stockingCover, _3106, in.rest, in.secondary));
        n = dented(param_43, param_44, in.offset);
    }
    float3 param_45 = n;
    float param_46 = open;
    float2 param_47 = around_1;
    float param_48 = length(in.offset);
    float3 dome = ambientLight(param_45, param_46, _1357, sunLight, domeLight, airLight) * gorge(param_47, param_48);
    float3 param_49 = n;
    float3 param_50 = float3(_1357.sun);
    float3 total = (dome + (key * received(param_49, param_50, _1357, softness, stockingCover, _3106))) + glow;
    float3 param_51 = base;
    float3 param_52 = n;
    float3 param_53 = v;
    float3 param_54 = float3(_1357.sun);
    float param_55 = pore;
    float3 param_56 = n;
    float3 param_57 = v;
    float3 param_58 = float3(_1357.sun);
    float3 param_59 = n;
    float3 param_60 = v;
    float param_61 = open;
    float3 rgb = ((base * (dome + glow)) + ((lit(param_51, param_52, param_53, param_54, param_55, _1357, wetness, softness, gleam, matte, sparkle, glitter, hairDepth, stockingCover, threads, _3106, in.secondary, in.tint, in.fiber, clothWeft) + float3(wetSheen(param_56, param_57, param_58, wetness, stockingCover, _3106, in.secondary))) * key)) + wetMirror(param_59, param_60, param_61, _1357, wetness, stockingCover, _3106, in.secondary, sunLight, domeLight, airLight);
    if (_1357.polish > 0.0)
    {
        float3 param_62 = base;
        float3 param_63 = n;
        float3 param_64 = v;
        float param_65 = open;
        rgb += surroundingGloss(param_62, param_63, param_64, param_65, _1357, wetness, gleam, hairDepth, stockingCover, threads, _3106, in.secondary, sunLight, domeLight, airLight);
    }
    LampRay daylight_1 = daylightRay(_1357, sheltered, position, sunLight, domeLight, windowVolume, windowVolumeSmplr);
    LampRay param_66 = daylight_1;
    float lamps = lampsBeside(param_66, sheltered);
    uint4 nearby = lampsNearby(position, _11897, _11925);
    uint4 param_67 = nearby;
    int param_68 = 0;
    if (lampAt(param_67, param_68) != 255)
    {
        LampView view = lampView(in.offset, lampShadow, lampShadowSmplr);
        LampRay param_77;
        LampRay param_78;
        for (int i = 0; i < 16; i += 2)
        {
            uint4 param_69 = nearby;
            int param_70 = i;
            int a = lampAt(param_69, param_70);
            if (a == 255)
            {
                break;
            }
            uint4 param_71 = nearby;
            int param_72 = i + 1;
            int b = lampAt(param_71, param_72);
            int param_73 = a;
            int param_74 = b;
            float3 param_75 = n;
            LampView param_76 = view;
            lampPair(param_73, param_74, param_75, param_76, param_77, param_78, _1357, in.offset, position, _11925, lampShadow, lampShadowSmplr);
            LampRay first = param_77;
            LampRay second = param_78;
            first.energy *= lamps;
            second.energy *= lamps;
            LampRay param_79 = first;
            float3 param_80 = base;
            float3 param_81 = n;
            float3 param_82 = v;
            float param_83 = pore;
            float3 param_84 = total;
            float3 param_85 = rgb;
            addLamp(param_79, param_80, param_81, param_82, param_83, param_84, param_85, _1357, wetness, softness, gleam, matte, sparkle, glitter, hairDepth, stockingCover, threads, _3106, in.secondary, in.tint, in.fiber, clothWeft);
            total = param_84;
            rgb = param_85;
            if (b == 255)
            {
                break;
            }
            LampRay param_86 = second;
            float3 param_87 = base;
            float3 param_88 = n;
            float3 param_89 = v;
            float param_90 = pore;
            float3 param_91 = total;
            float3 param_92 = rgb;
            addLamp(param_86, param_87, param_88, param_89, param_90, param_91, param_92, _1357, wetness, softness, gleam, matte, sparkle, glitter, hairDepth, stockingCover, threads, _3106, in.secondary, in.tint, in.fiber, clothWeft);
            total = param_91;
            rgb = param_92;
        }
    }
    LampRay param_93 = windowRay(_1357, position, windowVolume, windowVolumeSmplr);
    float3 param_94 = base;
    float3 param_95 = n;
    float3 param_96 = v;
    float param_97 = pore;
    float3 param_98 = total;
    float3 param_99 = rgb;
    addLamp(param_93, param_94, param_95, param_96, param_97, param_98, param_99, _1357, wetness, softness, gleam, matte, sparkle, glitter, hairDepth, stockingCover, threads, _3106, in.secondary, in.tint, in.fiber, clothWeft);
    total = param_98;
    rgb = param_99;
    LampRay param_100 = daylight_1;
    float3 param_101 = base;
    float3 param_102 = n;
    float3 param_103 = v;
    float param_104 = pore;
    float3 param_105 = total;
    float3 param_106 = rgb;
    addLamp(param_100, param_101, param_102, param_103, param_104, param_105, param_106, _1357, wetness, softness, gleam, matte, sparkle, glitter, hairDepth, stockingCover, threads, _3106, in.secondary, in.tint, in.fiber, clothWeft);
    total = param_105;
    rgb = param_106;
    float3 param_107 = n;
    LampRay param_108 = LampRay{ n, neonLight(param_107, _1357, position, windowVolume, windowVolumeSmplr), float3(0.0) };
    float3 param_109 = base;
    float3 param_110 = n;
    float3 param_111 = v;
    float param_112 = pore;
    float3 param_113 = total;
    float3 param_114 = rgb;
    addLamp(param_108, param_109, param_110, param_111, param_112, param_113, param_114, _1357, wetness, softness, gleam, matte, sparkle, glitter, hairDepth, stockingCover, threads, _3106, in.secondary, in.tint, in.fiber, clothWeft);
    total = param_113;
    rgb = param_114;
    float3 param_115 = total;
    rgb *= (tone(param_115) / fast::max(total, float3(9.9999997473787516355514526367188e-05)));
    if (unlit(_3106, in.tint))
    {
        rgb = in.tint.xyz;
    }
    bool _27580 = skinSurface(stockingCover, _3106);
    bool _27585;
    if (!_27580)
    {
        _27585 = hair(_3106);
    }
    else
    {
        _27585 = _27580;
    }
    if (_27585)
    {
        float3 param_116 = rgb;
        rgb = softHighlights(param_116);
    }
    if (_3106.surface == 3)
    {
        float3 param_117 = total * 1.60000002384185791015625;
        float3 param_118 = rgb;
        float3 param_119 = base;
        float3 param_120 = mix(float3(1.0), fast::min(tone(param_117), float3(1.0)), float3(_1357.polish));
        rgb = eyeLight(param_118, param_119, param_120, in.uv);
    }
    float param_121 = length(in.offset);
    float3 _27615 = hazeAt(param_121, _1357, veil, veilLight, position);
    float3 haze = _27615;
    if (!unlit(_3106, in.tint))
    {
        float3 param_122 = ((base * 0.800000011920928955078125) * base) * (float3(1.0) - haze);
        float param_123 = opacity;
        recordAlbedo(param_122, param_123, out.finalAlbedo);
    }
    float3 param_124 = -v;
    float3 param_125 = airColor(param_124, weather, _1357, veil, veilLight, sunLight, airLight, emberLight);
    float3 param_126 = mix(rgb, display(param_125), haze);
    float param_127 = opacity;
    float3 param_128 = airLight;
    float4 _27646 = developed(param_126, param_127, param_128, _1357);
    out.finalColor = _27646;
    return out;
}
