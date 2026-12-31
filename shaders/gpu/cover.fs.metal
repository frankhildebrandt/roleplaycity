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

constant spvUnsafeArray<float, 16> _124 = spvUnsafeArray<float, 16>({ 0.550000011920928955078125, 0.5, 0.800000011920928955078125, 0.3300000131130218505859375, 0.2800000011920928955078125, 0.62000000476837158203125, 0.4199999868869781494140625, 0.5, 0.5, 0.4199999868869781494140625, 0.62000000476837158203125, 0.699999988079071044921875, 0.449999988079071044921875, 0.550000011920928955078125, 0.12999999523162841796875, 0.800000011920928955078125 });
constant spvUnsafeArray<float, 16> _129 = spvUnsafeArray<float, 16>({ 0.0, 0.01200000010430812835693359375, 0.02999999932944774627685546875, 0.0, 0.039999999105930328369140625, 0.0, 0.0, 0.0, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0 });

struct rpc_main_out
{
    float4 cover [[color(0)]];
};

struct rpc_main_in
{
    float3 offset [[user(locn0)]];
    float4 tint [[user(locn2)]];
    float2 uv [[user(locn3)]];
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
    bool _53 = (_30.surface == 0) && (layer == (-16));
    bool _64;
    if (_53)
    {
        _64 = in.uv.x > 1.2000000476837158203125;
    }
    else
    {
        _64 = _53;
    }
    bool open = _64;
    bool wet = (_30.surface == 0) && (layer == (-29));
    float _83;
    if (leaf)
    {
        _83 = 0.4199999868869781494140625;
    }
    else
    {
        float _89;
        if (open)
        {
            _89 = 0.99800002574920654296875;
        }
        else
        {
            _89 = wet ? 0.99500000476837158203125 : 1.0;
        }
        _83 = _89;
    }
    cover = float2(in.offset.y, _83);
    out.cover.xy = cover;
    return out;
}
