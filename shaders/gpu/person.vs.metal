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
    float4 contact[64];
};

struct Draw
{
    float4 blend;
    float4x4 joints[56];
    int surface;
    float4 detail;
    float4x4 matModel;
};

struct rpc_main_out
{
    float3 offset [[user(locn0)]];
    float3 normal [[user(locn1)]];
    float4 tint [[user(locn2)]];
    float2 uv [[user(locn3)]];
    float2 secondary [[user(locn4)]];
    float3 fiber [[user(locn5)]];
    float3 rest [[user(locn6)]];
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
    float3 normalD [[attribute(6)]];
    float4 vertexBoneIndices [[attribute(7)]];
    float4 vertexBoneWeights [[attribute(8)]];
    float4 deltaA [[attribute(9)]];
    float4 deltaB [[attribute(10)]];
    float4 deltaC [[attribute(11)]];
    float4 deltaD [[attribute(12)]];
    float3 normalA [[attribute(13)]];
    float3 normalB [[attribute(14)]];
    float3 normalC [[attribute(15)]];
};

static inline __attribute__((always_inline))
float beardCoverage(thread const float& style, thread const float2& zones, thread const float& x)
{
    if (style == 0.0)
    {
        return 0.0;
    }
    float jaw = zones.x;
    float lip = zones.y;
    if (style == 2.0)
    {
        return lip;
    }
    if (style == 4.0)
    {
        jaw *= (1.0 - smoothstep(0.017999999225139617919921875, 0.0350000001490116119384765625, abs(x)));
    }
    if (style == 5.0)
    {
        return jaw * smoothstep(0.0390000008046627044677734375, 0.0570000000298023223876953125, abs(x));
    }
    return fast::max(jaw, lip);
}

static inline __attribute__((always_inline))
float4 clipPosition(thread float4& p, constant Frame& _53)
{
    if (_53.pass == 1)
    {
        p.z = (p.z + p.w) * 0.5;
    }
    return p;
}

static inline __attribute__((always_inline))
float mirrorDistance(thread const float& height, constant Frame& _53)
{
    bool _78 = _53.pass == 0;
    bool _88;
    if (_78)
    {
        _88 = _53.reflectionPlane.y < 0.0;
    }
    else
    {
        _88 = _78;
    }
    float _89;
    if (_88)
    {
        _89 = height - _53.reflectionPlane.x;
    }
    else
    {
        _89 = 1.0;
    }
    return _89;
}

static inline __attribute__((always_inline))
float3 sunColor(constant Frame& _53)
{
    float height = fast::max(_53.skySun.y, 0.0);
    float path = (1.0 / (height + (0.02500000037252902984619140625 * exp((-11.0) * height)))) - 1.0;
    float3 day = float3(3.0, 2.8599998950958251953125, 2.61999988555908203125) * exp(float3(0.039999999105930328369140625, 0.087999999523162841796875, 0.185000002384185791015625) * (-path));
    float3 key = (day * smoothstep(0.0, 0.07500000298023223876953125, _53.skySun.y)) + (float3(0.0540000014007091522216796875, 0.082999996840953826904296875, 0.14200000464916229248046875) * smoothstep(0.0, 0.14000000059604644775390625, -_53.skySun.y));
    return (key * (1.0 - (0.949999988079071044921875 * _53.weather.x))) * (1.0 - (0.75 * _53.weather.z));
}

static inline __attribute__((always_inline))
float daylight(constant Frame& _53)
{
    return smoothstep(-0.1500000059604644775390625, 0.20999999344348907470703125, _53.skySun.y);
}

static inline __attribute__((always_inline))
float dusk(constant Frame& _53)
{
    return (1.0 - smoothstep(0.0, 0.4600000083446502685546875, abs(_53.skySun.y))) * (1.0 - _53.weather.x);
}

static inline __attribute__((always_inline))
float3 domeColor(constant Frame& _53)
{
    float day = daylight(_53);
    float3 clear = mix(float3(0.0280000008642673492431640625, 0.0439999997615814208984375, 0.09399999678134918212890625), float3(0.449999988079071044921875, 0.5299999713897705078125, 0.660000026226043701171875), float3(day)) + (float3(0.104999996721744537353515625, 0.02999999932944774627685546875, 0.01200000010430812835693359375) * dusk(_53));
    float3 cover = mix(float3(0.04500000178813934326171875, 0.056000001728534698486328125, 0.07999999821186065673828125), float3(0.7200000286102294921875, 0.7599999904632568359375, 0.819999992847442626953125), float3(day));
    return mix(clear, cover, float3(fast::max(_53.weather.x, 0.699999988079071044921875 * _53.weather.z))) * (1.0 - (0.2199999988079071044921875 * _53.weather.y));
}

static inline __attribute__((always_inline))
float3 horizonColor(constant Frame& _53)
{
    float day = daylight(_53);
    float3 clear = mix(float3(0.00650000013411045074462890625, 0.01200000010430812835693359375, 0.02899999916553497314453125), float3(0.579999983310699462890625, 0.920000016689300537109375, 1.2799999713897705078125), float3(day)) + ((float3(0.4199999868869781494140625, 0.100000001490116119384765625, -0.1599999964237213134765625) * dusk(_53)) * day);
    float3 cover = mix(float3(0.008000000379979610443115234375, 0.010999999940395355224609375, 0.0170000009238719940185546875), float3(0.569999992847442626953125, 0.62999999523162841796875, 0.680000007152557373046875), float3(day));
    return mix(clear, cover, float3(fast::clamp((_53.weather.x * 0.85000002384185791015625) + (_53.weather.z * 0.5), 0.0, 1.0))) * (1.0 - (0.25 * _53.weather.y));
}

static inline __attribute__((always_inline))
float3 zenithColor(constant Frame& _53)
{
    float3 clear = mix(float3(0.001599999959580600261688232421875, 0.00319999991916120052337646484375, 0.011500000022351741790771484375), float3(0.02999999932944774627685546875, 0.2150000035762786865234375, 0.7400000095367431640625), float3(daylight(_53)));
    return mix(clear, horizonColor(_53) * 0.89999997615814208984375, float3(fast::max(smoothstep(0.3499999940395355224609375, 1.0, _53.weather.x), 0.800000011920928955078125 * _53.weather.z)));
}

static inline __attribute__((always_inline))
void setDaylight(constant Frame& _53, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& zenithLight)
{
    sunLight = sunColor(_53);
    domeLight = domeColor(_53);
    airLight = horizonColor(_53);
    zenithLight = zenithColor(_53);
}

vertex rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _53 [[buffer(0)]], constant Draw& _396 [[buffer(1)]])
{
    rpc_main_out out = {};
    float4 point = float4(in.vertexPosition, 1.0);
    float3 n = in.vertexNormal;
    out.fiber = float3(0.0);
    if (_396.surface != 0)
    {
        float4 _431 = point;
        float3 _433 = _431.xyz + ((((in.deltaA.xyz * _396.blend.x) + (in.deltaB.xyz * _396.blend.y)) + (in.deltaC.xyz * _396.blend.z)) + (in.deltaD.xyz * _396.blend.w));
        point.x = _433.x;
        point.y = _433.y;
        point.z = _433.z;
        n += ((((in.normalA * _396.blend.x) + (in.normalB * _396.blend.y)) + (in.normalC * _396.blend.z)) + (in.normalD * _396.blend.w));
        if (_396.surface == 11)
        {
            float param = _396.detail.w;
            float2 param_1 = in.vertexColor.xy;
            float param_2 = in.vertexPosition.x;
            float cover = beardCoverage(param, param_1, param_2);
            float chin = 1.0 - smoothstep(0.006000000052154064178466796875, 0.06800000369548797607421875, abs(in.vertexPosition.x));
            float growth = (_396.detail.w == 5.0) ? 0.0030000000260770320892333984375 : 0.00999999977648258209228515625;
            float jaw = (growth * chin) * in.vertexColor.x;
            float4 _519 = point;
            float3 _521 = _519.xyz + (((fast::normalize(n) * (0.0024999999441206455230712890625 + (0.560000002384185791015625 * jaw))) - float3(0.0, jaw, 0.0)) * cover);
            point.x = _521.x;
            point.y = _521.y;
            point.z = _521.z;
        }
        bool _531 = _396.surface == 6;
        bool _537;
        if (_531)
        {
            _537 = _396.detail.w == 3.0;
        }
        else
        {
            _537 = _531;
        }
        if (_537)
        {
            float2 lash = in.vertexTexCoord;
            if (in.vertexPosition.x < 0.0)
            {
                lash += float2(0.004350000061094760894775390625, -0.27011001110076904296875);
            }
            float x = lash.x - 0.36000001430511474609375;
            float tip = 1.0 - smoothstep(0.0350000001490116119384765625, 0.1550000011920928955078125, lash.y - ((1.12999999523162841796875 * x) * x));
            float4 _584 = point;
            float3 _586 = _584.xyz + (float3(0.00120000005699694156646728515625 * sign(in.vertexPosition.x), mix(0.0024999999441206455230712890625, -0.00150000001303851604461669921875, _396.blend.x), -0.001599999959580600261688232421875) * tip);
            point.x = _586.x;
            point.y = _586.y;
            point.z = _586.z;
        }
        int4 bone = int4(in.vertexBoneIndices);
        float4x4 _610 = _396.joints[bone.x] * in.vertexBoneWeights.x;
        float4x4 _617 = _396.joints[bone.y] * in.vertexBoneWeights.y;
        float4x4 _630 = float4x4(_610[0] + _617[0], _610[1] + _617[1], _610[2] + _617[2], _610[3] + _617[3]);
        float4x4 _637 = _396.joints[bone.z] * in.vertexBoneWeights.z;
        float4x4 _650 = float4x4(_630[0] + _637[0], _630[1] + _637[1], _630[2] + _637[2], _630[3] + _637[3]);
        float4x4 _657 = _396.joints[bone.w] * in.vertexBoneWeights.w;
        float4x4 pose = float4x4(_650[0] + _657[0], _650[1] + _657[1], _650[2] + _657[2], _650[3] + _657[3]);
        point = pose * point;
        n = float3x3(pose[0].xyz, pose[1].xyz, pose[2].xyz) * n;
        bool _687 = _396.surface == 2;
        bool _695;
        if (!_687)
        {
            _695 = _396.surface == 8;
        }
        else
        {
            _695 = _687;
        }
        bool _702;
        if (!_695)
        {
            _702 = _396.surface == 10;
        }
        else
        {
            _702 = _695;
        }
        if (_702)
        {
            out.fiber = (float3x3(_396.matModel[0].xyz, _396.matModel[1].xyz, _396.matModel[2].xyz) * float3x3(pose[0].xyz, pose[1].xyz, pose[2].xyz)) * ((in.vertexColor.xyz * 2.0) - float3(1.0));
        }
    }
    out.rest = in.vertexPosition;
    out.offset = float3((_396.matModel * point).xyz);
    out.normal = float3x3(_396.matModel[0].xyz, _396.matModel[1].xyz, _396.matModel[2].xyz) * n;
    out.uv = in.vertexTexCoord;
    out.secondary = in.vertexTexCoord2;
    out.tint = in.vertexColor;
    float4 param_3 = _53.viewProjection * float4(out.offset, 1.0);
    float4 _775 = clipPosition(param_3, _53);
    out.gl_Position = _775;
    float param_4 = (out.offset.y + _53.origin[1u]) - 0.02500000037252902984619140625;
    out.gl_ClipDistance[0] = mirrorDistance(param_4, _53);
    setDaylight(_53, out.sunLight, out.domeLight, out.airLight, out.zenithLight);
    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
    return out;
}
