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
    float cloudShade;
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
    float4x4 previousView;
    float2 jitter;
    float previousTime;
    float tracking;
    float skinDepth;
    float mirrors;
    float4 glass[2];
    float4 billowView[2];
    float4 storm;
    float4 contact[64];
};

struct Draw
{
    float4x4 model;
    int surface;
    float4x4 formerModel;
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
float4 placedRotation(constant Draw& _85, thread uint& gl_InstanceIndex)
{
    float4 q = _85.placement[(2 * int(gl_InstanceIndex)) + 1];
    if (abs(q.x) >= 2.0)
    {
        q.x = 0.0;
    }
    return q;
}

static inline __attribute__((always_inline))
float3 turn(thread const float3& point, thread const float4& q)
{
    return point + (cross(q.xyz, cross(q.xyz, point) + (point * q.w)) * 2.0);
}

static inline __attribute__((always_inline))
float3 placedPosition(constant Frame& _40, constant Draw& _85, thread uint& gl_InstanceIndex, thread float3& vertexPosition)
{
    if (_85.surface != 12)
    {
        return float3((_85.model * float4(vertexPosition, 1.0)).xyz);
    }
    float4 place = _85.placement[2 * int(gl_InstanceIndex)];
    float4 rotation = placedRotation(_85, gl_InstanceIndex);
    float3 param = vertexPosition;
    float4 param_1 = rotation;
    return (place.xyz - float3(_40.origin)) + (turn(param, param_1) * place.w);
}

static inline __attribute__((always_inline))
float4 clipPosition(thread float4& p, constant Frame& _40)
{
    if (_40.pass == 1)
    {
        p.z = (p.z + p.w) * 0.5;
    }
    return p;
}

vertex rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _40 [[buffer(0)]], constant Draw& _85 [[buffer(1)]], uint gl_InstanceIndex [[instance_id]])
{
    rpc_main_out out = {};
    out.offset = placedPosition(_40, _85, gl_InstanceIndex, in.vertexPosition);
    out.tint = in.vertexColor;
    float4 param = _40.viewProjection * float4(out.offset, 1.0);
    float4 _178 = clipPosition(param, _40);
    out.gl_Position = _178;
    int _185;
    if (_85.surface == 0)
    {
        _185 = int((in.vertexColor.w * 255.0) + 0.5);
    }
    else
    {
        _185 = 0;
    }
    int tag = _185;
    if ((tag == 7) || (tag == 62))
    {
        out.gl_Position = float4(2.0, 2.0, 2.0, 1.0);
    }
    out.gl_ClipDistance[0] = 1.0;
    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
    return out;
}
