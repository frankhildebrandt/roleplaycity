#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct Ripples
{
    float4 stamps[1];
};

struct Draw
{
    float4 map;
    float time;
};

struct rpc_main_out
{
    float2 spot [[user(locn0)]];
    float4 ring [[user(locn1)]];
    float4 gl_Position [[position]];
};

vertex rpc_main_out rpc_main(constant Draw& _35 [[buffer(0)]], const device Ripples& _13 [[buffer(1)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])
{
    rpc_main_out out = {};
    float4 start = _13.stamps[2 * int(gl_InstanceIndex)];
    float4 look = _13.stamps[(2 * int(gl_InstanceIndex)) + 1];
    float age = _35.time - look.w;
    float left = fast::clamp(1.0 - (age / look.z), 0.0, 1.0);
    float radius = start.z + (0.699999988079071044921875 * age);
    out.ring = float4(radius, look.x, ((start.w * left) * smoothstep(0.0, 0.1500000059604644775390625, age)) * sqrt(start.z / radius), ((look.y * left) * left) * smoothstep(0.0, 0.100000001490116119384765625, age));
    out.spot = ((float2(float(int(gl_VertexIndex) & 1), float(int(gl_VertexIndex) >> 1)) * 2.0) - float2(1.0)) * (radius + (1.60000002384185791015625 * look.x));
    float2 at = ((start.xy + out.spot) - _35.map.xy) / float2(_35.map.z);
    out.gl_Position = float4((2.0 * at.x) - 1.0, 1.0 - (2.0 * at.y), 0.0, 1.0);
    return out;
}
