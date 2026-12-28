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
    float4 contact[64];
};

struct Draw
{
    float4x4 model;
    float4 placement[128];
    int surface;
};

struct rpc_main_out
{
    float3 offset [[user(locn0)]];
    float3 normal [[user(locn1)]];
    float4 tint [[user(locn2)]];
    float2 uv [[user(locn3)]];
    float2 secondary [[user(locn4)]];
    float3 screen [[user(locn5)]];
    float3 sunLight [[user(locn7)]];
    float3 domeLight [[user(locn8)]];
    float3 airLight [[user(locn9)]];
    float3 zenithLight [[user(locn10)]];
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
float3 turn(thread const float3& point, thread const float4& q)
{
    return point + (cross(q.xyz, cross(q.xyz, point) + (point * q.w)) * 2.0);
}

static inline __attribute__((always_inline))
float3 raindrop(constant Frame& _58, thread float3& vertexPosition, thread float2& vertexTexCoord2, thread float2& vertexTexCoord)
{
    float3 point = vertexPosition;
    float2 lateral = float2(_58.eye[0], _58.eye[2]) - point.xz;
    float distanceXZ = fast::max(length(lateral), 0.0500000007450580596923828125);
    float seed = vertexTexCoord2.y;
    float height = fract(vertexTexCoord2.x - (_58.time * (0.670000016689300537109375 + (0.180000007152557373046875 * seed)))) * 11.0;
    height += (vertexTexCoord.y * (0.14000000059604644775390625 + (0.12999999523162841796875 * seed)));
    point.y += height;
    float3 _395 = point;
    float2 _397 = _395.xz + (float2(-0.085000000894069671630859375, 0.0240000002086162567138671875) * height);
    point.x = _397.x;
    point.z = _397.y;
    float2 right = float2(lateral.y, -lateral.x) / float2(distanceXZ);
    float3 _422 = point;
    float2 _424 = _422.xz + ((right * vertexTexCoord.x) * (0.00200000009499490261077880859375 + (0.00069999997504055500030517578125 * distanceXZ)));
    point.x = _424.x;
    point.z = _424.y;
    return point - float3(_58.origin);
}

static inline __attribute__((always_inline))
float2 wind(thread const float3& point, constant Frame& _58, thread float2& vertexTexCoord2, thread float2& vertexTexCoord, constant Draw& _460)
{
    float2 root = (vertexTexCoord + _460.model[3].xz) + float2(_58.origin[0], _58.origin[2]);
    float phase = dot(root, float2(0.0439999997615814208984375, -0.0130000002682209014892578125)) + (1.4900000095367431640625 * _58.time);
    float gust = (0.64999997615814208984375 + (0.2199999988079071044921875 * sin(phase))) + (0.12999999523162841796875 * sin((1.730000019073486328125 * phase) - (0.800000011920928955078125 * _58.time)));
    float speed = gust * ((0.319999992847442626953125 + (0.25 * _58.weather.x)) + (0.430000007152557373046875 * _58.weather.y));
    float ripple = sin((dot(point - _460.model[3].xyz, float3(2.7000000476837158203125, 1.309999942779541015625, 4.400000095367431640625)) + phase) + (3.2999999523162841796875 * _58.time));
    return float2((-0.959999978542327880859375) + (0.02999999932944774627685546875 * ripple), 0.2800000011920928955078125 + (0.0900000035762786865234375 * ripple)) * (vertexTexCoord2.x * speed);
}

static inline __attribute__((always_inline))
float4 clipPosition(thread float4& p, constant Frame& _58)
{
    if (_58.pass == 1)
    {
        p.z = (p.z + p.w) * 0.5;
    }
    return p;
}

static inline __attribute__((always_inline))
float mirrorDistance(thread const float& height, constant Frame& _58)
{
    bool _83 = _58.pass == 0;
    bool _93;
    if (_83)
    {
        _93 = _58.reflectionPlane.y < 0.0;
    }
    else
    {
        _93 = _83;
    }
    float _94;
    if (_93)
    {
        _94 = height - _58.reflectionPlane.x;
    }
    else
    {
        _94 = 1.0;
    }
    return _94;
}

static inline __attribute__((always_inline))
float3 sunColor(constant Frame& _58)
{
    float height = fast::max(_58.skySun.y, 0.0);
    float path = (1.0 / (height + (0.02500000037252902984619140625 * exp((-11.0) * height)))) - 1.0;
    float3 day = float3(3.0, 2.8599998950958251953125, 2.61999988555908203125) * exp(float3(0.039999999105930328369140625, 0.087999999523162841796875, 0.185000002384185791015625) * (-path));
    float3 key = (day * smoothstep(0.0, 0.07500000298023223876953125, _58.skySun.y)) + (float3(0.0540000014007091522216796875, 0.082999996840953826904296875, 0.14200000464916229248046875) * smoothstep(0.0, 0.14000000059604644775390625, -_58.skySun.y));
    return (key * (1.0 - (0.949999988079071044921875 * _58.weather.x))) * (1.0 - (0.75 * _58.weather.z));
}

static inline __attribute__((always_inline))
float daylight(constant Frame& _58)
{
    return smoothstep(-0.1500000059604644775390625, 0.20999999344348907470703125, _58.skySun.y);
}

static inline __attribute__((always_inline))
float dusk(constant Frame& _58)
{
    return (1.0 - smoothstep(0.0, 0.4600000083446502685546875, abs(_58.skySun.y))) * (1.0 - _58.weather.x);
}

static inline __attribute__((always_inline))
float3 domeColor(constant Frame& _58)
{
    float day = daylight(_58);
    float3 clear = mix(float3(0.0280000008642673492431640625, 0.0439999997615814208984375, 0.09399999678134918212890625), float3(0.449999988079071044921875, 0.5299999713897705078125, 0.660000026226043701171875), float3(day)) + (float3(0.104999996721744537353515625, 0.02999999932944774627685546875, 0.01200000010430812835693359375) * dusk(_58));
    float3 cover = mix(float3(0.04500000178813934326171875, 0.056000001728534698486328125, 0.07999999821186065673828125), float3(0.7200000286102294921875, 0.7599999904632568359375, 0.819999992847442626953125), float3(day));
    return mix(clear, cover, float3(fast::max(_58.weather.x, 0.699999988079071044921875 * _58.weather.z))) * (1.0 - (0.2199999988079071044921875 * _58.weather.y));
}

static inline __attribute__((always_inline))
float3 horizonColor(constant Frame& _58)
{
    float day = daylight(_58);
    float3 clear = mix(float3(0.00650000013411045074462890625, 0.01200000010430812835693359375, 0.02899999916553497314453125), float3(0.579999983310699462890625, 0.920000016689300537109375, 1.2799999713897705078125), float3(day)) + ((float3(0.4199999868869781494140625, 0.100000001490116119384765625, -0.1599999964237213134765625) * dusk(_58)) * day);
    float3 cover = mix(float3(0.008000000379979610443115234375, 0.010999999940395355224609375, 0.0170000009238719940185546875), float3(0.569999992847442626953125, 0.62999999523162841796875, 0.680000007152557373046875), float3(day));
    return mix(clear, cover, float3(fast::clamp((_58.weather.x * 0.85000002384185791015625) + (_58.weather.z * 0.5), 0.0, 1.0))) * (1.0 - (0.25 * _58.weather.y));
}

static inline __attribute__((always_inline))
float3 zenithColor(constant Frame& _58)
{
    float3 clear = mix(float3(0.001599999959580600261688232421875, 0.00319999991916120052337646484375, 0.011500000022351741790771484375), float3(0.02999999932944774627685546875, 0.2150000035762786865234375, 0.7400000095367431640625), float3(daylight(_58)));
    return mix(clear, horizonColor(_58) * 0.89999997615814208984375, float3(fast::max(smoothstep(0.3499999940395355224609375, 1.0, _58.weather.x), 0.800000011920928955078125 * _58.weather.z)));
}

static inline __attribute__((always_inline))
void setDaylight(constant Frame& _58, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& zenithLight)
{
    sunLight = sunColor(_58);
    domeLight = domeColor(_58);
    airLight = horizonColor(_58);
    zenithLight = zenithColor(_58);
}

vertex rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _58 [[buffer(0)]], constant Draw& _460 [[buffer(1)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])
{
    rpc_main_out out = {};
    float3 point;
    if (_460.surface == 12)
    {
        float4 place = _460.placement[2 * int(gl_InstanceIndex)];
        float4 rotation = _460.placement[(2 * int(gl_InstanceIndex)) + 1];
        float3 param = in.vertexPosition;
        float4 param_1 = rotation;
        point = (place.xyz - float3(_58.origin)) + (turn(param, param_1) * place.w);
        float3 param_2 = in.vertexNormal;
        float4 param_3 = rotation;
        out.normal = turn(param_2, param_3);
    }
    else
    {
        if (_460.surface == 13)
        {
            point = raindrop(_58, in.vertexPosition, in.vertexTexCoord2, in.vertexTexCoord);
            out.normal = in.vertexNormal;
        }
        else
        {
            point = float3((_460.model * float4(in.vertexPosition, 1.0)).xyz);
            out.normal = float3x3(_460.model[0].xyz, _460.model[1].xyz, _460.model[2].xyz) * in.vertexNormal;
        }
    }
    out.offset = point;
    out.uv = in.vertexTexCoord;
    bool _628 = _460.surface == 0;
    bool _635;
    if (_628)
    {
        _635 = in.vertexTexCoord2.y == (-4.0);
    }
    else
    {
        _635 = _628;
    }
    if (_635)
    {
        if (_58.pass == 0)
        {
            float3 param_4 = point;
            float3 _646 = point;
            float2 _648 = _646.xz + wind(param_4, _58, in.vertexTexCoord2, in.vertexTexCoord, _460);
            point.x = _648.x;
            point.z = _648.y;
        }
        int corner = spvSMod(int(gl_VertexIndex), 3);
        out.uv = float2(float(corner == 1), float(corner == 2));
    }
    out.secondary = in.vertexTexCoord2;
    out.tint = in.vertexColor;
    int pane = int((in.vertexColor.w * 255.0) + 0.5) - 25;
    bool _683 = _460.surface == 0;
    bool _689;
    if (_683)
    {
        _689 = _58.pass == 0;
    }
    else
    {
        _689 = _683;
    }
    if ((_689 && (pane >= 0)) && (pane < 4))
    {
        int corner_1 = spvSMod(int(gl_VertexIndex), 3);
        out.uv = float2(float(corner_1 > 0), float(corner_1 == 2));
        if (pane >= 2)
        {
            out.uv = float2(float(corner_1 == 1), float(corner_1 > 0));
        }
        out.tint.w = float(25 + (pane & 1)) / 255.0;
        float3 cornerCell = floor(in.vertexPosition + float3(0.37000000476837158203125)) + round(_460.model[3].xyz + float3(_58.origin));
        float key = mod(dot(cornerCell, float3(432.0, 137.0, 581.0)), 1021.0);
        float2 _751;
        if (corner_1 == 0)
        {
            _751 = float2(key, 1.0);
        }
        else
        {
            _751 = float2(0.0);
        }
        out.secondary = _751;
    }
    float4 param_5 = _58.viewProjection * float4(point, 1.0);
    float4 _772 = clipPosition(param_5, _58);
    out.gl_Position = _772;
    float param_6 = (point.y + _58.origin[1u]) - 0.02500000037252902984619140625;
    out.gl_ClipDistance[0] = mirrorDistance(param_6, _58);
    out.screen = out.gl_Position.xyw;
    setDaylight(_58, out.sunLight, out.domeLight, out.airLight, out.zenithLight);
    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
    return out;
}
