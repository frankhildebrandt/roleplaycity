#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct Neons
{
    float4 neons[1];
};

struct Draw
{
    float slice;
};

struct rpc_main_out
{
    float4 place [[user(locn0)]];
    float4 light [[user(locn1)]];
    float4 sides [[user(locn2)]];
    float4 levels [[user(locn3)]];
    float4 gl_Position [[position]];
};

static inline __attribute__((always_inline))
float4 neonHeight(thread const float4& layer)
{
    return float4(4.5) + ((layer + float4(0.5)) * 0.75);
}

vertex rpc_main_out rpc_main(constant Draw& _91 [[buffer(0)]], const device Neons& _29 [[buffer(1)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])
{
    rpc_main_out out = {};
    out.place = _29.neons[4 * int(gl_InstanceIndex)];
    out.light = _29.neons[(4 * int(gl_InstanceIndex)) + 1];
    out.sides = _29.neons[(4 * int(gl_InstanceIndex)) + 2];
    out.levels = _29.neons[(4 * int(gl_InstanceIndex)) + 3];
    float2 corner = (float2(float(int(gl_VertexIndex) & 1), float(int(gl_VertexIndex) >> 1)) * 2.0) - float2(1.0);
    float2 at = out.place.xz + (corner * out.place.w);
    float4 param = float4(_91.slice) + float4(0.0, 1.0, 2.0, 3.0);
    float4 heights = neonHeight(param);
    bool _115 = out.place.y > (heights.x - out.place.w);
    bool _126;
    if (_115)
    {
        _126 = out.place.y < (heights.w + out.place.w);
    }
    else
    {
        _126 = _115;
    }
    bool near = _126;
    float4 _132;
    if (near)
    {
        _132 = float4(((2.0 * at.x) / 144.0) - 1.0, 1.0 - ((2.0 * at.y) / 144.0), 0.5, 1.0);
    }
    else
    {
        _132 = float4(2.0, 2.0, 2.0, 1.0);
    }
    out.gl_Position = _132;
    return out;
}
