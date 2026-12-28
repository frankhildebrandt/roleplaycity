#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct rpc_main_out
{
    float2 fragTexCoord [[user(locn0)]];
    float4 gl_Position [[position]];
};

vertex rpc_main_out rpc_main(uint gl_VertexIndex [[vertex_id]])
{
    rpc_main_out out = {};
    float2 corner = float2(float(int(gl_VertexIndex) & 1), float(int(gl_VertexIndex) >> 1));
    out.fragTexCoord = corner * 2.0;
    out.gl_Position = float4((corner * 4.0) - float2(1.0), 1.0, 1.0);
    return out;
}
