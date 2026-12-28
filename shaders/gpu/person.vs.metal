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
    float haloStrength;
    float4 contact[64];
};

struct Placement
{
    int surface;
    float4 detail;
    float4x4 matModel;
};

struct Draw
{
    float4 blend;
    float4x4 joints[56];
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

vertex rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _30 [[buffer(0)]], constant Placement& _101 [[buffer(1)]], constant Draw& _114 [[buffer(2)]])
{
    rpc_main_out out = {};
    float4 point = float4(in.vertexPosition, 1.0);
    float3 n = in.vertexNormal;
    out.fiber = float3(0.0);
    out.tint = in.vertexColor;
    if (_101.surface != 0)
    {
        float4 _139 = point;
        float3 _141 = _139.xyz + ((((in.deltaA.xyz * _114.blend.x) + (in.deltaB.xyz * _114.blend.y)) + (in.deltaC.xyz * _114.blend.z)) + (in.deltaD.xyz * _114.blend.w));
        point.x = _141.x;
        point.y = _141.y;
        point.z = _141.z;
        n += ((((in.normalA * _114.blend.x) + (in.normalB * _114.blend.y)) + (in.normalC * _114.blend.z)) + (in.normalD * _114.blend.w));
        bool _176 = _101.surface == 6;
        bool _183;
        if (_176)
        {
            _183 = _101.detail.w == 3.0;
        }
        else
        {
            _183 = _176;
        }
        if (_183)
        {
            float2 lash = in.vertexTexCoord;
            if (in.vertexPosition.x < 0.0)
            {
                lash += float2(0.004350000061094760894775390625, -0.27011001110076904296875);
            }
            float x = lash.x - 0.36000001430511474609375;
            float tip = 1.0 - smoothstep(0.0350000001490116119384765625, 0.1550000011920928955078125, lash.y - ((1.12999999523162841796875 * x) * x));
            float4 _234 = point;
            float3 _236 = _234.xyz + (float3(0.00120000005699694156646728515625 * sign(in.vertexPosition.x), mix(0.0024999999441206455230712890625, -0.00150000001303851604461669921875, _114.blend.x), -0.001599999959580600261688232421875) * tip);
            point.x = _236.x;
            point.y = _236.y;
            point.z = _236.z;
        }
        int4 bone = int4(in.vertexBoneIndices);
        float4x4 _260 = _114.joints[bone.x] * in.vertexBoneWeights.x;
        float4x4 _267 = _114.joints[bone.y] * in.vertexBoneWeights.y;
        float4x4 _280 = float4x4(_260[0] + _267[0], _260[1] + _267[1], _260[2] + _267[2], _260[3] + _267[3]);
        float4x4 _287 = _114.joints[bone.z] * in.vertexBoneWeights.z;
        float4x4 _300 = float4x4(_280[0] + _287[0], _280[1] + _287[1], _280[2] + _287[2], _280[3] + _287[3]);
        float4x4 _307 = _114.joints[bone.w] * in.vertexBoneWeights.w;
        float4x4 pose = float4x4(_300[0] + _307[0], _300[1] + _307[1], _300[2] + _307[2], _300[3] + _307[3]);
        point = pose * point;
        n = float3x3(pose[0].xyz, pose[1].xyz, pose[2].xyz) * n;
        bool _338 = _101.surface == 2;
        bool _346;
        if (!_338)
        {
            _346 = _101.surface == 8;
        }
        else
        {
            _346 = _338;
        }
        if (_346)
        {
            out.fiber = (float3x3(_101.matModel[0].xyz, _101.matModel[1].xyz, _101.matModel[2].xyz) * float3x3(pose[0].xyz, pose[1].xyz, pose[2].xyz)) * ((in.vertexColor.xyz * 2.0) - float3(1.0));
            out.tint.w = fast::min(1.0, length((in.vertexColor.xyz * 2.0) - float3(1.0)));
        }
    }
    out.rest = in.vertexPosition;
    out.offset = float3((_101.matModel * point).xyz);
    out.normal = float3x3(_101.matModel[0].xyz, _101.matModel[1].xyz, _101.matModel[2].xyz) * n;
    out.uv = in.vertexTexCoord;
    out.secondary = in.vertexTexCoord2;
    float4 param = _30.viewProjection * float4(out.offset, 1.0);
    float4 _425 = clipPosition(param, _30);
    out.gl_Position = _425;
    float param_1 = (out.offset.y + _30.origin[1u]) - 0.02500000037252902984619140625;
    out.gl_ClipDistance[0] = mirrorDistance(param_1, _30);
    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
    return out;
}
