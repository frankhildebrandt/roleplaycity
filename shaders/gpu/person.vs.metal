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
float4 clipPosition(thread float4& p, constant Frame& _30)
{
    if (_30.pass == 1)
    {
        p.z = (p.z + p.w) * 0.5;
    }
    return p;
}

static inline __attribute__((always_inline))
float mirrorDistance(thread const float& height, constant Frame& _30)
{
    bool _55 = _30.pass == 0;
    bool _65;
    if (_55)
    {
        _65 = _30.reflectionPlane.y < 0.0;
    }
    else
    {
        _65 = _55;
    }
    float _66;
    if (_65)
    {
        _66 = height - _30.reflectionPlane.x;
    }
    else
    {
        _66 = 1.0;
    }
    return _66;
}

vertex rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _30 [[buffer(0)]], constant Draw& _103 [[buffer(1)]])
{
    rpc_main_out out = {};
    float4 point = float4(in.vertexPosition, 1.0);
    float3 n = in.vertexNormal;
    out.fiber = float3(0.0);
    out.tint = in.vertexColor;
    if (_103.surface != 0)
    {
        float4 _137 = point;
        float3 _139 = _137.xyz + ((((in.deltaA.xyz * _103.blend.x) + (in.deltaB.xyz * _103.blend.y)) + (in.deltaC.xyz * _103.blend.z)) + (in.deltaD.xyz * _103.blend.w));
        point.x = _139.x;
        point.y = _139.y;
        point.z = _139.z;
        n += ((((in.normalA * _103.blend.x) + (in.normalB * _103.blend.y)) + (in.normalC * _103.blend.z)) + (in.normalD * _103.blend.w));
        bool _174 = _103.surface == 6;
        bool _182;
        if (_174)
        {
            _182 = _103.detail.w == 3.0;
        }
        else
        {
            _182 = _174;
        }
        if (_182)
        {
            float2 lash = in.vertexTexCoord;
            if (in.vertexPosition.x < 0.0)
            {
                lash += float2(0.004350000061094760894775390625, -0.27011001110076904296875);
            }
            float x = lash.x - 0.36000001430511474609375;
            float tip = 1.0 - smoothstep(0.0350000001490116119384765625, 0.1550000011920928955078125, lash.y - ((1.12999999523162841796875 * x) * x));
            float4 _233 = point;
            float3 _235 = _233.xyz + (float3(0.00120000005699694156646728515625 * sign(in.vertexPosition.x), mix(0.0024999999441206455230712890625, -0.00150000001303851604461669921875, _103.blend.x), -0.001599999959580600261688232421875) * tip);
            point.x = _235.x;
            point.y = _235.y;
            point.z = _235.z;
        }
        int4 bone = int4(in.vertexBoneIndices);
        float4x4 _259 = _103.joints[bone.x] * in.vertexBoneWeights.x;
        float4x4 _266 = _103.joints[bone.y] * in.vertexBoneWeights.y;
        float4x4 _279 = float4x4(_259[0] + _266[0], _259[1] + _266[1], _259[2] + _266[2], _259[3] + _266[3]);
        float4x4 _286 = _103.joints[bone.z] * in.vertexBoneWeights.z;
        float4x4 _299 = float4x4(_279[0] + _286[0], _279[1] + _286[1], _279[2] + _286[2], _279[3] + _286[3]);
        float4x4 _306 = _103.joints[bone.w] * in.vertexBoneWeights.w;
        float4x4 pose = float4x4(_299[0] + _306[0], _299[1] + _306[1], _299[2] + _306[2], _299[3] + _306[3]);
        point = pose * point;
        n = float3x3(pose[0].xyz, pose[1].xyz, pose[2].xyz) * n;
        bool _336 = _103.surface == 2;
        bool _344;
        if (!_336)
        {
            _344 = _103.surface == 8;
        }
        else
        {
            _344 = _336;
        }
        if (_344)
        {
            out.fiber = (float3x3(_103.matModel[0].xyz, _103.matModel[1].xyz, _103.matModel[2].xyz) * float3x3(pose[0].xyz, pose[1].xyz, pose[2].xyz)) * ((in.vertexColor.xyz * 2.0) - float3(1.0));
            out.tint.w = fast::min(1.0, length((in.vertexColor.xyz * 2.0) - float3(1.0)));
        }
    }
    out.rest = in.vertexPosition;
    out.offset = float3((_103.matModel * point).xyz);
    out.normal = float3x3(_103.matModel[0].xyz, _103.matModel[1].xyz, _103.matModel[2].xyz) * n;
    out.uv = in.vertexTexCoord;
    out.secondary = in.vertexTexCoord2;
    float4 param = _30.viewProjection * float4(out.offset, 1.0);
    float4 _424 = clipPosition(param, _30);
    out.gl_Position = _424;
    float param_1 = (out.offset.y + _30.origin[1u]) - 0.02500000037252902984619140625;
    out.gl_ClipDistance[0] = mirrorDistance(param_1, _30);
    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
    return out;
}
