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
    float4 billowView[2];
    float4 contact[64];
};

struct Lamp
{
    float3 position;
    float core;
    float3 light;
    float edge;
    float place;
    float shade;
    float halo;
    float distant;
};

struct Lamp_1
{
    packed_float3 position;
    float core;
    packed_float3 light;
    float edge;
    float place;
    float shade;
    float halo;
    float distant;
};

struct Lamps
{
    float4 lampGrid[2];
    Lamp_1 lamp[1];
};

struct rpc_main_out
{
    float2 corner [[user(locn0)]];
    float3 glow [[user(locn1)]];
    float spread [[user(locn2)]];
    float4 gl_Position [[position]];
    float gl_ClipDistance [[clip_distance]] [1];
    float gl_ClipDistance_0 [[user(clip0)]];
};

static inline __attribute__((always_inline))
bool submerged(constant Frame& _35)
{
    return _35.fogDistance < 0.0;
}

static inline __attribute__((always_inline))
float3 hazeAt(thread const float& distanceToEye, constant Frame& _35, thread float3& position)
{
    if (submerged(_35))
    {
        float d = distanceToEye / (-_35.fogDistance);
        float3 transmission = exp(float3(-3.900000095367431640625, -1.5, -1.17999994754791259765625) * d);
        return float3(1.0) - (transmission * (1.0 - smoothstep(0.37999999523162841796875, 1.0, d)));
    }
    float fog = _35.weather.z;
    float _106;
    if (_35.fogDistance > 0.0)
    {
        _106 = _35.fogDistance;
    }
    else
    {
        _106 = 3140.0;
    }
    float reach = _106;
    float density = ((0.0003600000054575502872467041015625 * (3140.0 / reach)) + (0.001550000044517219066619873046875 * _35.weather.y)) + (((0.02099999971687793731689453125 * fog) * fog) * fog);
    float2 ends = fast::max(float2(position.y, _35.eye[1u]), float2(0.0));
    float2 low = exp(ends * (-0.006000000052154064178466796875));
    float layer = ((low.x + low.y) + (4.0 * sqrt(low.x * low.y))) / 6.0;
    density *= mix(1.0, fast::max(0.4199999868869781494140625, layer), fog);
    float3 scatter = mix(float3(0.7200000286102294921875, 1.0, 1.41999995708465576171875), float3(1.0), float3(fast::clamp(fog + _35.weather.y, 0.0, 1.0)));
    float3 fade = float3(1.0) - exp(scatter * ((-fast::max(0.0, distanceToEye - 3.0)) * density));
    return mix(fade, float3(1.0), float3(smoothstep(0.4600000083446502685546875 * reach, reach, distanceToEye)));
}

static inline __attribute__((always_inline))
float mirrorDistance(thread const float& height, constant Frame& _35)
{
    bool _41 = _35.pass == 0;
    bool _51;
    if (_41)
    {
        _51 = _35.reflectionPlane.y < 0.0;
    }
    else
    {
        _51 = _41;
    }
    float _52;
    if (_51)
    {
        _52 = height - _35.reflectionPlane.x;
    }
    else
    {
        _52 = 1.0;
    }
    return _52;
}

vertex rpc_main_out rpc_main(constant Frame& _35 [[buffer(0)]], const device Lamps& _218 [[buffer(1)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])
{
    rpc_main_out out = {};
    Lamp source;
    source.position = float3(_218.lamp[int(gl_InstanceIndex)].position);
    source.core = _218.lamp[int(gl_InstanceIndex)].core;
    source.light = float3(_218.lamp[int(gl_InstanceIndex)].light);
    source.edge = _218.lamp[int(gl_InstanceIndex)].edge;
    source.place = _218.lamp[int(gl_InstanceIndex)].place;
    source.shade = _218.lamp[int(gl_InstanceIndex)].shade;
    source.halo = _218.lamp[int(gl_InstanceIndex)].halo;
    source.distant = _218.lamp[int(gl_InstanceIndex)].distant;
    out.corner = (float2(float(int(gl_VertexIndex) & 1), float(int(gl_VertexIndex) >> 1)) * 2.0) - float2(1.0);
    float3 position = source.position;
    float3 ray = position - float3(_35.eye);
    float dist = length(ray);
    out.spread = fast::clamp(_35.weather.z + (0.3499999940395355224609375 * _35.weather.y), 0.0, 1.0);
    float size = fast::max(mix(1.2000000476837158203125, 2.599999904632568359375, out.spread), 0.007000000216066837310791015625 * dist) * source.halo;
    float param = dist;
    out.glow = ((source.light * mix(1.0, _35.skySun.w, source.distant)) * (float3(1.0) - hazeAt(param, _35, position))) * fast::min(1.0, 1100.0 / dist);
    float4 center = _35.viewProjection * float4((position - float3(_35.origin)) - ((ray / float3(dist)) * 0.4000000059604644775390625), 1.0);
    float2 focal = float2(length(float3(_35.viewProjection[0].x, _35.viewProjection[1].x, _35.viewProjection[2].x)), length(float3(_35.viewProjection[0].y, _35.viewProjection[1].y, _35.viewProjection[2].y)));
    out.gl_Position = center + float4((out.corner * size) * focal, 0.0, 0.0);
    float param_1 = position.y;
    out.gl_ClipDistance[0] = mirrorDistance(param_1, _35);
    float3 sunLight;
    float3 domeLight;
    float3 airLight;
    float3 zenithLight;
    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
    return out;
}
