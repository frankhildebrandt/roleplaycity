#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

// Implementation of signed integer mod accurate to SPIR-V specification
template<typename Tx, typename Ty>
inline Tx spvSMod(Tx x, Ty y)
{
    Tx remainder = x - y * (x / y);
    return select(Tx(remainder + y), remainder, remainder == 0 || (x >= 0) == (y >= 0));
}

struct Draw
{
    float reach;
};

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

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Draw& _45 [[buffer(0)]], texture2d<float> spread [[texture(0)]], texture2d<float> layer [[texture(1)]], sampler spreadSmplr [[sampler(0)]], sampler layerSmplr [[sampler(1)]])
{
    rpc_main_out out = {};
    float2 param = in.fragTexCoord;
    float2 _29 = renderUV(param);
    float2 uv = _29;
    float blur = layer.sample(layerSmplr, uv, level(0.0)).w;
    float _54;
    if (blur < 0.0)
    {
        _54 = 1.0;
    }
    else
    {
        _54 = fast::min(blur, 1.0);
    }
    float radius = _45.reach * _54;
    float2 gap = float2(fast::min(0.12999999523162841796875 * radius, 1.0)) / float2(int2(spread.get_width(), spread.get_height()));
    float4 sum = float4(0.0);
    for (int i = 0; i < 9; i++)
    {
        sum += spread.sample(spreadSmplr, (uv + (gap * (float2(float(spvSMod(i, 3)), float(i / 3)) - float2(1.0)))), level(0.0));
    }
    out.finalColor = sum / float4(9.0);
    return out;
}
