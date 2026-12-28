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

// Implementation of signed integer mod accurate to SPIR-V specification
template<typename Tx, typename Ty>
inline Tx spvSMod(Tx x, Ty y)
{
    Tx remainder = x - y * (x / y);
    return select(Tx(remainder + y), remainder, remainder == 0 || (x >= 0) == (y >= 0));
}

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
    float haloStrength;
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
    float3 normal [[user(locn1)]];
    float4 tint [[user(locn2)]];
    float2 uv [[user(locn3)]];
    float2 secondary [[user(locn4)]];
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
float3 raindrop(constant Frame& _45, thread float3& vertexPosition, thread float2& vertexTexCoord2, thread float2& vertexTexCoord)
{
    float3 point = vertexPosition;
    float2 lateral = float2(_45.eye[0], _45.eye[2]) - point.xz;
    float distanceXZ = fast::max(length(lateral), 0.0500000007450580596923828125);
    float seed = vertexTexCoord2.y;
    float height = fract(vertexTexCoord2.x - (_45.time * (0.670000016689300537109375 + (0.180000007152557373046875 * seed)))) * 11.0;
    height += (vertexTexCoord.y * (0.14000000059604644775390625 + (0.12999999523162841796875 * seed)));
    point.y += height;
    float3 _231 = point;
    float2 _233 = _231.xz + (float2(-0.085000000894069671630859375, 0.0240000002086162567138671875) * height);
    point.x = _233.x;
    point.z = _233.y;
    float2 right = float2(lateral.y, -lateral.x) / float2(distanceXZ);
    float3 _258 = point;
    float2 _260 = _258.xz + ((right * vertexTexCoord.x) * (0.00200000009499490261077880859375 + (0.00069999997504055500030517578125 * distanceXZ)));
    point.x = _260.x;
    point.z = _260.y;
    return point - float3(_45.origin);
}

static inline __attribute__((always_inline))
float3 turn(thread const float3& point, thread const float4& q)
{
    return point + (cross(q.xyz, cross(q.xyz, point) + (point * q.w)) * 2.0);
}

static inline __attribute__((always_inline))
float3 placedPosition(constant Frame& _45, constant Draw& _116, thread float3& vertexPosition, thread uint& gl_InstanceIndex)
{
    if (_116.surface != 12)
    {
        return float3((_116.model * float4(vertexPosition, 1.0)).xyz);
    }
    float4 place = _116.placement[2 * int(gl_InstanceIndex)];
    float4 rotation = _116.placement[(2 * int(gl_InstanceIndex)) + 1];
    float3 param = vertexPosition;
    float4 param_1 = rotation;
    return (place.xyz - float3(_45.origin)) + (turn(param, param_1) * place.w);
}

static inline __attribute__((always_inline))
float2 wind(thread const float3& point, constant Frame& _45, constant Draw& _116, thread float2& vertexTexCoord2, thread float2& vertexTexCoord)
{
    float2 root = (vertexTexCoord + _116.model[3].xz) + float2(_45.origin[0], _45.origin[2]);
    float phase = dot(root, float2(0.0439999997615814208984375, -0.0130000002682209014892578125)) + (1.4900000095367431640625 * _45.time);
    float gust = (0.64999997615814208984375 + (0.2199999988079071044921875 * sin(phase))) + (0.12999999523162841796875 * sin((1.730000019073486328125 * phase) - (0.800000011920928955078125 * _45.time)));
    float speed = gust * ((0.319999992847442626953125 + (0.25 * _45.weather.x)) + (0.430000007152557373046875 * _45.weather.y));
    float ripple = sin((dot(point - _116.model[3].xyz, float3(2.7000000476837158203125, 1.309999942779541015625, 4.400000095367431640625)) + phase) + (3.2999999523162841796875 * _45.time));
    return float2((-0.959999978542327880859375) + (0.02999999932944774627685546875 * ripple), 0.2800000011920928955078125 + (0.0900000035762786865234375 * ripple)) * (vertexTexCoord2.x * speed);
}

static inline __attribute__((always_inline))
float4 clipPosition(thread float4& p, constant Frame& _45)
{
    if (_45.pass == 1)
    {
        p.z = (p.z + p.w) * 0.5;
    }
    return p;
}

static inline __attribute__((always_inline))
float mirrorDistance(thread const float& height, constant Frame& _45)
{
    bool _70 = _45.pass == 0;
    bool _80;
    if (_70)
    {
        _80 = _45.reflectionPlane.y < 0.0;
    }
    else
    {
        _80 = _70;
    }
    float _81;
    if (_80)
    {
        _81 = height - _45.reflectionPlane.x;
    }
    else
    {
        _81 = 1.0;
    }
    return _81;
}

vertex rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _45 [[buffer(0)]], constant Draw& _116 [[buffer(1)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])
{
    rpc_main_out out = {};
    float3 _366;
    if (_116.surface == 13)
    {
        _366 = raindrop(_45, in.vertexPosition, in.vertexTexCoord2, in.vertexTexCoord);
    }
    else
    {
        _366 = placedPosition(_45, _116, in.vertexPosition, gl_InstanceIndex);
    }
    float3 point = _366;
    float3 _378;
    if (_116.surface == 12)
    {
        float3 param = in.vertexNormal;
        float4 param_1 = _116.placement[(2 * int(gl_InstanceIndex)) + 1];
        _378 = turn(param, param_1);
    }
    else
    {
        float3 _395;
        if (_116.surface == 13)
        {
            _395 = in.vertexNormal;
        }
        else
        {
            _395 = float3x3(_116.model[0].xyz, _116.model[1].xyz, _116.model[2].xyz) * in.vertexNormal;
        }
        _378 = _395;
    }
    out.normal = _378;
    out.offset = point;
    out.uv = in.vertexTexCoord;
    bool _421 = _116.surface == 0;
    bool _428;
    if (_421)
    {
        _428 = in.vertexTexCoord2.y == (-4.0);
    }
    else
    {
        _428 = _421;
    }
    if (_428)
    {
        if (_45.pass == 0)
        {
            float3 param_2 = point;
            float3 _439 = point;
            float2 _441 = _439.xz + wind(param_2, _45, _116, in.vertexTexCoord2, in.vertexTexCoord);
            point.x = _441.x;
            point.z = _441.y;
        }
        int corner = spvSMod(int(gl_VertexIndex), 3);
        out.uv = float2(float(corner == 1), float(corner == 2));
    }
    out.secondary = in.vertexTexCoord2;
    out.tint = in.vertexColor;
    int pane = int((in.vertexColor.w * 255.0) + 0.5) - 25;
    bool _476 = _116.surface == 0;
    bool _482;
    if (_476)
    {
        _482 = _45.pass == 0;
    }
    else
    {
        _482 = _476;
    }
    if ((_482 && (pane >= 0)) && (pane < 4))
    {
        int corner_1 = spvSMod(int(gl_VertexIndex), 3);
        out.uv = float2(float(corner_1 > 0), float(corner_1 == 2));
        if (pane >= 2)
        {
            out.uv = float2(float(corner_1 == 1), float(corner_1 > 0));
        }
        out.tint.w = float(25 + (pane & 1)) / 255.0;
        float3 cornerCell = floor(in.vertexPosition + float3(0.37000000476837158203125)) + round(_116.model[3].xyz + float3(_45.origin));
        float key = mod(dot(cornerCell, float3(432.0, 137.0, 581.0)), 1021.0);
        float2 _544;
        if (corner_1 == 0)
        {
            _544 = float2(key, 1.0);
        }
        else
        {
            _544 = float2(0.0);
        }
        out.secondary = _544;
    }
    float4 param_3 = _45.viewProjection * float4(point, 1.0);
    float4 _565 = clipPosition(param_3, _45);
    out.gl_Position = _565;
    float param_4 = (point.y + _45.origin[1u]) - 0.02500000037252902984619140625;
    out.gl_ClipDistance[0] = mirrorDistance(param_4, _45);
    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
    return out;
}
