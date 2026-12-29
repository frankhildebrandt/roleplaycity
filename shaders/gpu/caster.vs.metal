#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct Frame
{
    float4x4 viewProjection;
    float4x4 shadowMatrix[3];
    float4 cascade[3];
    packed_float3 origin;
    float time;
    packed_float3 eye;
    float fogDistance;
    packed_float3 sun;
    float shadowDetail;
    float4 skySun;
    float4 weather;
    float2 reflectionPlane;
    int contactCount;
    int pass;
    float4 skylight;
    float linearTarget;
    float emission;
    float polish;
    float haloFade;
    float4 contact[64];
};

struct Draw
{
    float4x4 model;
    int surface;
    float4 placement[128];
};

struct rpc_main_out
{
    float3 offset [[user(locn0)]];
    float4 tint [[user(locn2)]];
    float4 gl_Position [[position]];
    float gl_ClipDistance [[clip_distance]] [1];
    float gl_ClipDistance_0 [[user(clip0)]];
};

struct rpc_main_in
{
    float3 vertexPosition [[attribute(0)]];
    float4 vertexColor [[attribute(3)]];
};

static inline __attribute__((always_inline))
float3 turn(thread const float3& point, thread const float4& q)
{
    return point + (cross(q.xyz, cross(q.xyz, point) + (point * q.w)) * 2.0);
}

static inline __attribute__((always_inline))
float3 placedPosition(constant Frame& _34, constant Draw& _79, thread float3& vertexPosition, thread uint& gl_InstanceIndex)
{
    if (_79.surface != 12)
    {
        return float3((_79.model * float4(vertexPosition, 1.0)).xyz);
    }
    float4 place = _79.placement[2 * int(gl_InstanceIndex)];
    float4 rotation = _79.placement[(2 * int(gl_InstanceIndex)) + 1];
    float3 param = vertexPosition;
    float4 param_1 = rotation;
    return (place.xyz - float3(_34.origin)) + (turn(param, param_1) * place.w);
}

static inline __attribute__((always_inline))
float4 clipPosition(thread float4& p, constant Frame& _34)
{
    if (_34.pass == 1)
    {
        p.z = (p.z + p.w) * 0.5;
    }
    return p;
}

vertex rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _34 [[buffer(0)]], constant Draw& _79 [[buffer(1)]], uint gl_InstanceIndex [[instance_id]])
{
    rpc_main_out out = {};
    out.offset = placedPosition(_34, _79, in.vertexPosition, gl_InstanceIndex);
    out.tint = in.vertexColor;
    float4 param = _34.viewProjection * float4(out.offset, 1.0);
    float4 _159 = clipPosition(param, _34);
    out.gl_Position = _159;
    bool _163 = _79.surface == 0;
    bool _175;
    if (_163)
    {
        _175 = int((in.vertexColor.w * 255.0) + 0.5) == 7;
    }
    else
    {
        _175 = _163;
    }
    if (_175)
    {
        out.gl_Position = float4(2.0, 2.0, 2.0, 1.0);
    }
    out.gl_ClipDistance[0] = 1.0;
    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
    return out;
}
