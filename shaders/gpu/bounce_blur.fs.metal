#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct rpc_main_out
{
    float4 finalColor [[color(0)]];
};

fragment rpc_main_out rpc_main(texture2d<float> texture0 [[texture(0)]], sampler texture0Smplr [[sampler(0)]], float4 gl_FragCoord [[position]])
{
    rpc_main_out out = {};
    int2 place = int2(gl_FragCoord.xy);
    int2 last = int2(texture0.get_width(), texture0.get_height()) - int2(1);
    float depth = texture0.read(uint2(place), 0).w;
    float4 sum = float4(0.0);
    for (int y = -2; y < 2; y++)
    {
        for (int x = -2; x < 2; x++)
        {
            float4 near = texture0.read(uint2(clamp(place + int2(x, y), int2(0), last)), 0);
            sum += (float4(near.xyz, 1.0) * (fast::max(0.0, 1.0 - (abs(near.w - depth) / (0.07999999821186065673828125 * depth))) + 9.9999997473787516355514526367188e-05));
        }
    }
    out.finalColor = float4(sum.xyz / float3(sum.w), depth);
    return out;
}
