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
    int2 size = int2(texture0.get_width(), texture0.get_height());
    float4 center = texture0.read(uint2(place), 0);
    if (center.w == 0.0)
    {
        out.finalColor = float4(center.xyz, 1.0);
        return out;
    }
    float2 surface = abs(center.yw);
    float2 scale = float2(1.0) / (surface * 0.0040000001899898052215576171875);
    float radius = (5.656854152679443359375 * scale.y) / float(size.y);
    float3 sum = float3(0.0);
    for (int y = -2; y < 2; y++)
    {
        for (int x = -2; x < 2; x++)
        {
            int2 at = clamp(place + int2(x, y), int2(0), size - int2(1));
            float4 near = texture0.read(uint2(at), 0);
            float2 gap = abs(abs(near.yw) - surface) * scale;
            float weight = 1.0 - smoothstep(1.0, 1.5, fast::max(gap.y, gap.x - (radius * near.y)));
            sum += (float3(near.xz, 1.0) * weight);
        }
    }
    float _162;
    if (center.w > 0.0)
    {
        _162 = sum.y / sum.z;
    }
    else
    {
        _162 = 0.0;
    }
    out.finalColor = float4(sum.x / sum.z, center.y, _162, 1.0);
    return out;
}
