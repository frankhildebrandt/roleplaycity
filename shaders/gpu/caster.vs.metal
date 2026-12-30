#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

// Implementation of the GLSL degrees() function
template<typename T>
inline T degrees(T r)
{
    return r * T(57.2957795131);
}

struct Card
{
    float3 middle;
    float3 side;
    float3 up;
    float3 view;
    float height;
};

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
    float4 weatherHere;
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
    float penumbra;
    float windowGlow;
    float4 glass[2];
    float4 billowView[2];
    float4 storm;
    float relief;
    float baseThunder;
    int frontCount;
    float ripples;
    float4 baseWeather;
    float4 duskGlow;
    float4 afterglow;
    float4 front[24];
    float4 contact[64];
    float4 seaWeather;
    int seaFronts;
    float rainbow;
    float milky;
    float snow;
    float4 moon;
    float raindrops;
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
    float2 uv [[user(locn3)]];
    float4 gl_Position [[position]];
    float gl_ClipDistance [[clip_distance]] [1];
    float gl_ClipDistance_0 [[user(clip0)]];
};

struct rpc_main_in
{
    float3 vertexPosition [[attribute(0)]];
    float2 vertexTexCoord [[attribute(1)]];
    float3 vertexNormal [[attribute(2)]];
    float4 vertexColor [[attribute(3)]];
};

static inline __attribute__((always_inline))
float4 placedRotation(constant Draw& _120, thread uint& gl_InstanceIndex)
{
    float4 q = _120.placement[(2 * int(gl_InstanceIndex)) + 1];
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
float3 placedPosition(constant Frame& _66, constant Draw& _120, thread uint& gl_InstanceIndex, thread float3& vertexPosition)
{
    if (_120.surface != 12)
    {
        return float3((_120.model * float4(vertexPosition, 1.0)).xyz);
    }
    float4 place = _120.placement[2 * int(gl_InstanceIndex)];
    float4 rotation = placedRotation(_120, gl_InstanceIndex);
    float3 param = vertexPosition;
    float4 param_1 = rotation;
    return (place.xyz - float3(_66.origin)) + (turn(param, param_1) * place.w);
}

static inline __attribute__((always_inline))
Card cardFacing(thread const float3& point, thread const float3& shape, thread const float& corner, thread const float3& toward)
{
    Card card;
    card.height = shape.x;
    card.middle = point + float3(0.0, (0.4900000095367431640625 - corner) * shape.x, 0.0);
    float3 dir = fast::normalize(toward);
    float level0 = length(dir.xz);
    float3 _215;
    if (level0 > 0.001000000047497451305389404296875)
    {
        _215 = float3(dir.z, 0.0, -dir.x) / float3(level0);
    }
    else
    {
        _215 = float3(1.0, 0.0, 0.0);
    }
    card.side = _215;
    card.up = cross(dir, card.side);
    float around = precise::atan2(dir.x, dir.z) - shape.y;
    float above = degrees(asin(fast::clamp(dir.y, 0.0, 1.0)));
    float _261;
    if (above < 30.0)
    {
        _261 = above / 30.0;
    }
    else
    {
        _261 = 0.5 + (above / 60.0);
    }
    card.view = float3(fract(around / 6.283185482025146484375) * 8.0, _261, shape.z);
    return card;
}

static inline __attribute__((always_inline))
float3 cardCorner(thread const Card& card, thread const float2& corner)
{
    float2 at = ((corner - float2(0.5)) * float2(0.660000026226043701171875, 1.13999998569488525390625)) * card.height;
    return (card.middle + (card.side * at.x)) + (card.up * at.y);
}

static inline __attribute__((always_inline))
float3 cardShadow(thread const Card& card, thread const float2& corner, thread const float3& toward)
{
    float2 _312;
    if (corner.y == corner.x)
    {
        _312 = float2(0.5, corner.y);
    }
    else
    {
        _312 = float2(corner.x, 0.550000011920928955078125);
    }
    float2 crown = _312;
    crown.x = mix(0.5, crown.x, 0.62000000476837158203125);
    Card param = card;
    float2 param_1 = crown;
    return cardCorner(param, param_1) - (fast::normalize(toward) * (0.20000000298023223876953125 * card.height));
}

static inline __attribute__((always_inline))
float4 clipPosition(thread float4& p, constant Frame& _66)
{
    if (_66.pass == 1)
    {
        p.z = (p.z + p.w) * 0.5;
    }
    return p;
}

vertex rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _66 [[buffer(0)]], constant Draw& _120 [[buffer(1)]], uint gl_InstanceIndex [[instance_id]])
{
    rpc_main_out out = {};
    float4 weather = _66.weatherHere;
    float thunder = _66.storm.w;
    out.offset = placedPosition(_66, _120, gl_InstanceIndex, in.vertexPosition);
    out.tint = in.vertexColor;
    out.uv = in.vertexTexCoord;
    int _362;
    if (_120.surface == 0)
    {
        _362 = int((in.vertexColor.w * 255.0) + 0.5);
    }
    else
    {
        _362 = 0;
    }
    int tag = _362;
    if (tag == 47)
    {
        float3 param = out.offset;
        float3 param_1 = in.vertexNormal;
        float param_2 = in.vertexTexCoord.y;
        float3 param_3 = float3(_66.sun);
        Card param_4 = cardFacing(param, param_1, param_2, param_3);
        float2 param_5 = in.vertexTexCoord;
        float3 param_6 = float3(_66.sun);
        out.offset = cardShadow(param_4, param_5, param_6);
    }
    float4 param_7 = _66.viewProjection * float4(out.offset, 1.0);
    float4 _412 = clipPosition(param_7, _66);
    out.gl_Position = _412;
    if ((tag == 7) || (tag == 62))
    {
        out.gl_Position = float4(2.0, 2.0, 2.0, 1.0);
    }
    out.gl_ClipDistance[0] = 1.0;
    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
    return out;
}
