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

// Implementation of signed integer mod accurate to SPIR-V specification
template<typename Tx, typename Ty>
inline Tx spvSMod(Tx x, Ty y)
{
    Tx remainder = x - y * (x / y);
    return select(Tx(remainder + y), remainder, remainder == 0 || (x >= 0) == (y >= 0));
}

struct rpc_main_out
{
    float4 finalColor [[color(0)]];
};

struct rpc_main_in
{
    float2 fragTexCoord [[user(locn0)]];
};

static inline __attribute__((always_inline))
float2 renderUV(thread float2& uv)
{
    uv.y = 1.0 - uv.y;
    return uv;
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], texture2d<float> layer [[texture(0)]], sampler layerSmplr [[sampler(0)]])
{
    rpc_main_out out = {};
    float2 pixel = float2(0.5) / float2(int2(layer.get_width(), layer.get_height()));
    float2 param = in.fragTexCoord;
    float2 _44 = renderUV(param);
    float2 uv = _44;
    float chosen = 2.0;
    spvUnsafeArray<float4, 4> taps;
    for (int i = 0; i < 4; i++)
    {
        taps[i] = layer.sample(layerSmplr, (uv + (pixel * ((float2(float(spvSMod(i, 2)), float(i / 2)) * 2.0) - float2(1.0)))), level(0.0));
        bool _89 = taps[i].w < 1.5;
        bool _105;
        if (_89)
        {
            bool _93 = chosen > 1.5;
            bool _104;
            if (!_93)
            {
                _104 = abs(taps[i].w) > abs(chosen);
            }
            else
            {
                _104 = _93;
            }
            _105 = _104;
        }
        else
        {
            _105 = _89;
        }
        if (_105)
        {
            chosen = taps[i].w;
        }
    }
    float4 sum = float4(0.0);
    for (int i_1 = 0; i_1 < 4; i_1++)
    {
        sum += (float4(taps[i_1].xyz, 1.0) * fast::max(0.0, 1.0 - (4.0 * abs(taps[i_1].w - chosen))));
    }
    float3 _154;
    if (sum.w > 0.0)
    {
        _154 = sum.xyz / float3(sum.w);
    }
    else
    {
        _154 = taps[0].xyz;
    }
    out.finalColor = float4(_154, chosen);
    return out;
}
