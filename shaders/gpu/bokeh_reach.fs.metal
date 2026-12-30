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

struct rpc_main_out
{
    float4 finalColor [[color(0)]];
};

fragment rpc_main_out rpc_main(texture2d<float> layer [[texture(0)]], sampler layerSmplr [[sampler(0)]], float4 gl_FragCoord [[position]])
{
    rpc_main_out out = {};
    int2 corner = int2(16) * int2(gl_FragCoord.xy);
    int2 last = int2(layer.get_width(), layer.get_height()) - int2(1);
    float blur = 0.0;
    for (int i = 0; i < 256; i++)
    {
        blur = fast::max(blur, -layer.read(uint2(min((corner + int2(spvSMod(i, 16), i / 16)), last)), 0).w);
    }
    out.finalColor = float4(blur);
    return out;
}
