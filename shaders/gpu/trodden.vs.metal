#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct Treads
{
    float4 treads[1];
};

struct Draw
{
    float4 map;
    float time;
};

struct rpc_main_out
{
    float2 spot [[user(locn0)]];
    float2 way [[user(locn1)]];
    float radius [[user(locn2)]];
    float2 strength [[user(locn3)]];
    float fresh [[user(locn4)]];
    float4 gl_Position [[position]];
};

vertex rpc_main_out rpc_main(constant Draw& _64 [[buffer(0)]], const device Treads& _13 [[buffer(1)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])
{
    rpc_main_out out = {};
    float4 ends = _13.treads[2 * int(gl_InstanceIndex)];
    float4 look = _13.treads[(2 * int(gl_InstanceIndex)) + 1];
    out.way = ends.zw - ends.xy;
    out.radius = look.x;
    out.fresh = (look.z > 0.0) ? 0.0 : 1.0;
    float _59;
    if (look.z > 0.0)
    {
        _59 = 1.0 - smoothstep(0.0, 1.0, (_64.time - look.w) / look.z);
    }
    else
    {
        _59 = 1.0;
    }
    float rest = _59;
    out.strength = float2(1.0, look.y) * rest;
    float size = length(out.way);
    float2 _94;
    if (size > 0.001000000047497451305389404296875)
    {
        _94 = out.way / float2(size);
    }
    else
    {
        _94 = float2(1.0, 0.0);
    }
    float2 along = _94;
    float2 corner = (float2(float(int(gl_VertexIndex) & 1), float(int(gl_VertexIndex) >> 1)) * 2.0) - float2(1.0);
    out.spot = ((out.way * 0.5) + ((along * corner.x) * ((0.5 * size) + out.radius))) + ((float2(-along.y, along.x) * corner.y) * out.radius);
    float2 at = ((ends.xy + out.spot) - _64.map.xy) / float2(_64.map.z);
    out.gl_Position = float4((2.0 * at.x) - 1.0, 1.0 - (2.0 * at.y), 0.0, 1.0);
    return out;
}
