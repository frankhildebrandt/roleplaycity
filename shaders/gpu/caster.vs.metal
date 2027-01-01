#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()
template<typename Tx, typename Ty>
inline Tx mod(Tx x, Ty y)
{
    return x - y * floor(x / y);
}

// Implementation of the GLSL degrees() function
template<typename T>
inline T degrees(T r)
{
    return r * T(57.2957795131);
}

struct Sway
{
    float3 shift;
    float3 lean;
    float3 across;
};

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
    float windowDay;
    float2 heat;
    float clothFolds;
    float neon;
    float4 trodden[2];
    float4 wakes;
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
    float2 vertexTexCoord2 [[attribute(5)]];
};

static inline __attribute__((always_inline))
float4 placedRotation(constant Draw& _167, thread uint& gl_InstanceIndex)
{
    float4 q = _167.placement[(2 * int(gl_InstanceIndex)) + 1];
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
float3 placedPosition(constant Frame& _114, constant Draw& _167, thread uint& gl_InstanceIndex, thread float3& vertexPosition)
{
    if (_167.surface != 12)
    {
        return float3((_167.model * float4(vertexPosition, 1.0)).xyz);
    }
    float4 place = _167.placement[2 * int(gl_InstanceIndex)];
    float4 rotation = placedRotation(_167, gl_InstanceIndex);
    float3 param = vertexPosition;
    float4 param_1 = rotation;
    return (place.xyz - float3(_114.origin)) + (turn(param, param_1) * place.w);
}

static inline __attribute__((always_inline))
bool isCloth(thread const float2& held)
{
    return held.y <= (-8.0);
}

static inline __attribute__((always_inline))
float3 placedDirection(thread const float3& v, constant Draw& _167, thread uint& gl_InstanceIndex)
{
    float3 _533;
    if (_167.surface == 12)
    {
        float3 param = v;
        float4 param_1 = placedRotation(_167, gl_InstanceIndex);
        _533 = turn(param, param_1);
    }
    else
    {
        _533 = fast::normalize(float3x3(_167.model[0].xyz, _167.model[1].xyz, _167.model[2].xyz) * v);
    }
    return _533;
}

static inline __attribute__((always_inline))
float breeze(constant Frame& _114)
{
    return ((0.319999992847442626953125 + (0.25 * _114.weatherHere.x)) + (0.430000007152557373046875 * _114.weatherHere.y)) + (0.550000011920928955078125 * _114.storm.w);
}

static inline __attribute__((always_inline))
float gustPhase(thread const float2& place, thread const float& seconds)
{
    return dot(place, float2(0.0439999997615814208984375, -0.0130000002682209014892578125)) + (1.4900000095367431640625 * seconds);
}

static inline __attribute__((always_inline))
float gust(thread const float& phase, thread const float& seconds)
{
    return (0.64999997615814208984375 + (0.2199999988079071044921875 * sin(phase))) + (0.12999999523162841796875 * sin((1.730000019073486328125 * phase) - (0.800000011920928955078125 * seconds)));
}

static inline __attribute__((always_inline))
Sway flagSway(thread const float& loose, thread const float3& along, thread const float3& across, thread const float2& place, thread const float& seconds, constant Frame& _114)
{
    float2 pole = place - (along.xz * loose);
    float2 param = pole;
    float param_1 = seconds;
    float param_2 = gustPhase(param, param_1);
    float param_3 = seconds;
    float speed = breeze(_114) * gust(param_2, param_3);
    float full = fast::min(speed, 1.0);
    float sag = 1.25 * exp((-3.599999904632568359375) * speed);
    float start = dot(pole, float2(1.7000000476837158203125, 2.2999999523162841796875));
    float slow = ((4.599999904632568359375 * loose) - (6.099999904632568359375 * seconds)) + start;
    float quick = ((8.30000019073486328125 * loose) - (13.69999980926513671875 * seconds)) + (1.60000002384185791015625 * start);
    float grown = 1.0 - exp((-1.2999999523162841796875) * loose);
    float swing = (0.23999999463558197021484375 * full) * dot(across.xz, float2(-0.959999978542327880859375, 0.2800000011920928955078125));
    float2 height = float2(0.070000000298023223876953125 + (0.0599999986588954925537109375 * full), 0.04500000178813934326171875 * full);
    float wave = dot(height, float2(sin(slow), sin(quick)));
    float slope = (swing + (grown * dot(height * float2(4.599999904632568359375, 8.30000019073486328125), float2(cos(slow), cos(quick))))) + ((1.2999999523162841796875 * (1.0 - grown)) * wave);
    float3 shift = (((along * (cos(sag) - 1.0)) - float3(0.0, sin(sag), 0.0)) * loose) + (across * ((loose * swing) + (grown * wave)));
    return Sway{ shift, along * (-slope), across };
}

static inline __attribute__((always_inline))
Sway hemSway(thread const float& loose, thread const bool& sheet, thread const float3& along, thread const float3& across, thread const float2& place, thread const float& seconds, constant Frame& _114)
{
    float2 param = place;
    float param_1 = seconds;
    float param_2 = gustPhase(param, param_1);
    float param_3 = seconds;
    float speed = breeze(_114) * gust(param_2, param_3);
    float phase = ((sheet ? 0.20000000298023223876953125 : 3.099999904632568359375) * dot(place, along.xz)) - ((sheet ? 2.599999904632568359375 : 4.69999980926513671875) * seconds);
    float flutter = (0.699999988079071044921875 * sin(phase)) + (0.300000011920928955078125 * sin(((sheet ? 1.0 : 2.2999999523162841796875) * phase) - (3.099999904632568359375 * seconds)));
    float push = (sheet ? 0.60000002384185791015625 : 1.0) * (((0.449999988079071044921875 * speed) * dot(across.xz, float2(-0.959999978542327880859375, 0.2800000011920928955078125))) + ((0.0500000007450580596923828125 + (0.2599999904632568359375 * speed)) * flutter));
    float swing = push / sqrt(1.0 + ((1.7999999523162841796875 * push) * push));
    return Sway{ ((across * swing) + float3(0.0, 1.0 - sqrt(1.0 - (swing * swing)), 0.0)) * loose, float3(0.0, swing, 0.0), across };
}

static inline __attribute__((always_inline))
Sway placedSway(thread const float3& point, thread const float& seconds, constant Frame& _114, constant Draw& _167, thread uint& gl_InstanceIndex, thread float2& vertexTexCoord2)
{
    float _packed = -vertexTexCoord2.y;
    float heading = mod(_packed, 8.0);
    float _573;
    if (_167.surface == 12)
    {
        _573 = _167.placement[2 * int(gl_InstanceIndex)].w;
    }
    else
    {
        _573 = length(float3x3(_167.model[0].xyz, _167.model[1].xyz, _167.model[2].xyz)[0]);
    }
    float size = _573;
    float loose = vertexTexCoord2.x * size;
    float3 param = float3(cos(heading), 0.0, sin(heading));
    float3 along = placedDirection(param, _167, gl_InstanceIndex);
    float3 param_1 = float3(-sin(heading), 0.0, cos(heading));
    float3 across = placedDirection(param_1, _167, gl_InstanceIndex);
    float2 place = point.xz + float2(_114.origin[0], _114.origin[2]);
    Sway _626;
    if (_packed < 16.0)
    {
        float param_2 = loose;
        float3 param_3 = along;
        float3 param_4 = across;
        float2 param_5 = place;
        float param_6 = seconds;
        _626 = flagSway(param_2, param_3, param_4, param_5, param_6, _114);
    }
    else
    {
        float param_7 = loose;
        bool param_8 = _packed >= 24.0;
        float3 param_9 = along;
        float3 param_10 = across;
        float2 param_11 = place;
        float param_12 = seconds;
        _626 = hemSway(param_7, param_8, param_9, param_10, param_11, param_12, _114);
    }
    return _626;
}

static inline __attribute__((always_inline))
Card cardFacing(thread const float3& point, thread const float3& shape, thread const float& corner, thread const float3& toward)
{
    Card card;
    card.height = shape.x;
    card.middle = point + float3(0.0, (0.4900000095367431640625 - corner) * shape.x, 0.0);
    float3 dir = fast::normalize(toward);
    float level0 = length(dir.xz);
    float3 _684;
    if (level0 > 0.001000000047497451305389404296875)
    {
        _684 = float3(dir.z, 0.0, -dir.x) / float3(level0);
    }
    else
    {
        _684 = float3(1.0, 0.0, 0.0);
    }
    card.side = _684;
    card.up = cross(dir, card.side);
    float around = precise::atan2(dir.x, dir.z) - shape.y;
    float above = degrees(asin(fast::clamp(dir.y, 0.0, 1.0)));
    float _728;
    if (above < 30.0)
    {
        _728 = above / 30.0;
    }
    else
    {
        _728 = 0.5 + (above / 60.0);
    }
    card.view = float3(fract(around / 6.283185482025146484375) * 8.0, _728, shape.z);
    return card;
}

static inline __attribute__((always_inline))
float3 cardCorner(thread const Card& card, thread const float2& corner)
{
    float2 at = ((corner - float2(0.5)) * float2(0.660000026226043701171875, 1.13999998569488525390625)) * card.height;
    return (card.middle + (card.side * at.x)) + (card.up * at.y);
}

static inline __attribute__((always_inline))
float3 cardShadow(thread const Card& card, thread const float2& corner, thread const float2& crown, thread const float3& toward)
{
    float2 _779;
    if (corner.y == corner.x)
    {
        _779 = float2(0.0, corner.y - 0.5);
    }
    else
    {
        _779 = float2((corner.x * 2.0) - 1.0, 0.0);
    }
    float2 at = _779;
    if (corner.y != corner.x)
    {
        at = float2(at.x * crown.x, crown.y - 0.4900000095367431640625) / float2(0.660000026226043701171875, 1.13999998569488525390625);
    }
    Card param = card;
    float2 param_1 = at + float2(0.5);
    return cardCorner(param, param_1) - (fast::normalize(toward) * (0.20000000298023223876953125 * card.height));
}

static inline __attribute__((always_inline))
float4 clipPosition(thread float4& p, constant Frame& _114)
{
    if (_114.pass == 1)
    {
        p.z = (p.z + p.w) * 0.5;
    }
    return p;
}

vertex rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _114 [[buffer(0)]], constant Draw& _167 [[buffer(1)]], uint gl_InstanceIndex [[instance_id]])
{
    rpc_main_out out = {};
    float4 weather = _114.weatherHere;
    float thunder = _114.storm.w;
    out.offset = placedPosition(_114, _167, gl_InstanceIndex, in.vertexPosition);
    float2 param = in.vertexTexCoord2;
    if (isCloth(param))
    {
        float3 param_1 = out.offset;
        float param_2 = _114.time;
        out.offset += placedSway(param_1, param_2, _114, _167, gl_InstanceIndex, in.vertexTexCoord2).shift;
    }
    out.tint = in.vertexColor;
    out.uv = in.vertexTexCoord;
    int _857;
    if (_167.surface == 0)
    {
        _857 = int((in.vertexColor.w * 255.0) + 0.5);
    }
    else
    {
        _857 = 0;
    }
    int tag = _857;
    if (tag == 47)
    {
        float3 param_3 = out.offset;
        float3 param_4 = in.vertexNormal;
        float param_5 = in.vertexTexCoord.y;
        float3 param_6 = float3(_114.sun);
        Card param_7 = cardFacing(param_3, param_4, param_5, param_6);
        float2 param_8 = in.vertexTexCoord;
        float2 param_9 = in.vertexColor.xy;
        float3 param_10 = float3(_114.sun);
        out.offset = cardShadow(param_7, param_8, param_9, param_10);
    }
    float4 param_11 = _114.viewProjection * float4(out.offset, 1.0);
    float4 _909 = clipPosition(param_11, _114);
    out.gl_Position = _909;
    if ((tag == 7) || (tag == 62))
    {
        out.gl_Position = float4(2.0, 2.0, 2.0, 1.0);
    }
    out.gl_ClipDistance[0] = 1.0;
    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
    return out;
}
