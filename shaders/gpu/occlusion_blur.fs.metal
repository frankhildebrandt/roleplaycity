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
    float depth = texture0.read(uint2(place), 0).y;
    float3 sum = float3(0.0);
    for (int y = -2; y < 2; y++)
    {
        for (int x = -2; x < 2; x++)
        {
            float3 near = texture0.read(uint2(clamp(place + int2(x, y), int2(0), last)), 0).xyz;
            float weight = fast::max(0.0, 1.0 - (abs(near.y - depth) / (0.0500000007450580596923828125 * depth))) + 9.9999997473787516355514526367188e-05;
            sum += (float3(near.xz, 1.0) * weight);
        }
    }
    out.finalColor = float4(sum.x / sum.z, depth, sum.y / sum.z, 1.0);
    return out;
}
