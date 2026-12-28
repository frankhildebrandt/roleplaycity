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

struct Draw
{
    int surface;
};

constant spvUnsafeArray<float, 15> _82 = spvUnsafeArray<float, 15>({ 0.550000011920928955078125, 0.5, 0.800000011920928955078125, 0.3300000131130218505859375, 0.2800000011920928955078125, 0.62000000476837158203125, 0.4199999868869781494140625, 0.5, 0.5, 0.4199999868869781494140625, 0.62000000476837158203125, 0.699999988079071044921875, 0.449999988079071044921875, 0.550000011920928955078125, 0.12999999523162841796875 });

struct rpc_main_out
{
    float4 cover [[color(0)]];
};

struct rpc_main_in
{
    float3 offset [[user(locn0)]];
    float4 tint [[user(locn2)]];
};

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Draw& _30 [[buffer(0)]])
{
    rpc_main_out out = {};
    float2 cover = {};
    int layer = int((in.tint.w * 255.0) + 0.5) - 32;
    bool _35 = _30.surface == 0;
    bool _45;
    if (_35)
    {
        _45 = (layer == 12) || (layer == 13);
    }
    else
    {
        _45 = _35;
    }
    bool leaf = _45;
    cover = float2(in.offset.y, leaf ? 0.4199999868869781494140625 : 1.0);
    out.cover.xy = cover;
    return out;
}
