#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct Draw
{
    float4x4 clip;
};

struct rpc_main_out
{
    float2 inkUV [[user(locn0)]];
    float4 inkTint [[user(locn1)]];
    float4 gl_Position [[position]];
};

struct rpc_main_in
{
    float3 vertexPosition [[attribute(0)]];
    float2 vertexTexCoord [[attribute(1)]];
    float4 vertexColor [[attribute(3)]];
};

vertex rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Draw& _19 [[buffer(0)]])
{
    rpc_main_out out = {};
    out.gl_Position = _19.clip * float4(in.vertexPosition, 1.0);
    out.inkUV = in.vertexTexCoord;
    out.inkTint = in.vertexColor;
    out.gl_Position.z = (out.gl_Position.z + out.gl_Position.w) * 0.5;
    return out;
}
