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
    float4 blend;
    float4x4 joints[56];
};

struct Placement
{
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
float3 freeDrape(thread const float4& rest, thread const float4x4& left, thread const float4x4& right, thread const float& hip, thread const float2& radial, constant Draw& _134)
{
    float drop = hip - rest.y;
    float halfWidth = hip * 0.115000002086162567138671875;
    float3 a = (left * float4(-halfWidth, rest.y, -0.0240000002086162567138671875, 1.0)).xyz + float3(halfWidth, 0.0, 0.0);
    float3 b = (right * float4(halfWidth, rest.y, -0.0240000002086162567138671875, 1.0)).xyz - float3(halfWidth, 0.0, 0.0);
    float3 hang = (_134.joints[0] * float4(0.0, hip, -0.0240000002086162567138671875, 1.0)).xyz - float3(0.0, drop, 0.0);
    float span = length((b - a).xz);
    float turn = dot((b - a).xz, radial) + (0.300000011920928955078125 * rest.x);
    float width = 0.0900000035762786865234375 + (0.800000011920928955078125 * span);
    float3 shift = mix(a, b, float3(smoothstep(-width, width, turn))) - hang;
    float thigh = smoothstep(0.0599999986588954925537109375, 0.319999992847442626953125, span) * (1.0 - smoothstep(0.23000000417232513427734375, 0.37999999523162841796875, drop));
    float3 offset = float3(rest.x * (1.0 + (0.2199999988079071044921875 * thigh)), 0.0, rest.z + 0.0240000002086162567138671875);
    float belowKnee = smoothstep(0.23000000417232513427734375, 0.519999980926513671875, drop);
    float slack = fast::max(0.0, length(offset.xz) - ((0.180000007152557373046875 - (0.054999999701976776123046875 * belowKnee)) + (0.0900000035762786865234375 * thigh)));
    float3 _225 = shift;
    float3 _233 = shift;
    float2 _235 = _233.xz * fast::max(0.2800000011920928955078125, 1.0 - (slack / fast::max(length(_225.xz), 0.02500000037252902984619140625)));
    shift.x = _235.x;
    shift.z = _235.y;
    float lift = ((0.02700000070035457611083984375 * smoothstep(0.039999999105930328369140625, 0.25, span)) + (0.03599999845027923583984375 * thigh)) * smoothstep(-0.0199999995529651641845703125, 0.119999997317790985107421875, -offset.z);
    shift.y = ((fast::clamp(shift.y, -0.0199999995529651641845703125, 0.12999999523162841796875) * 0.7400000095367431640625) + (0.0390000008046627044677734375 * smoothstep(0.100000001490116119384765625, 0.4000000059604644775390625, length(shift.xz)))) + lift;
    return (hang + shift) + offset;
}

static inline __attribute__((always_inline))
void drape(thread const float4& rest, thread float4& point, thread float3& n, constant Draw& _134, thread float2& vertexTexCoord, thread float3& vertexNormal)
{
    float hip = -vertexTexCoord.x;
    float knee = vertexTexCoord.y;
    float support = smoothstep(-0.0199999995529651641845703125, 0.180000007152557373046875, hip - rest.y);
    if (support <= 0.0)
    {
        return;
    }
    float bend = 1.0 - smoothstep(knee - 0.10999999940395355224609375, knee + 0.0900000035762786865234375, rest.y);
    float4x4 _320 = _134.joints[10] * (1.0 - bend);
    float4x4 _324 = _134.joints[11] * bend;
    float4x4 left = float4x4(_320[0] + _324[0], _320[1] + _324[1], _320[2] + _324[2], _320[3] + _324[3]);
    float4x4 _344 = _134.joints[18] * (1.0 - bend);
    float4x4 _349 = _134.joints[19] * bend;
    float4x4 right = float4x4(_344[0] + _349[0], _344[1] + _349[1], _344[2] + _349[2], _344[3] + _349[3]);
    float2 radial = float2(rest.x * 0.64999997615814208984375, rest.z + 0.0240000002086162567138671875);
    radial /= float2(fast::max(length(radial), 9.9999997473787516355514526367188e-05));
    float4 param = rest;
    float4x4 param_1 = left;
    float4x4 param_2 = right;
    float param_3 = hip;
    float2 param_4 = radial;
    float3 target = freeDrape(param, param_1, param_2, param_3, param_4, _134);
    float3 normal = vertexNormal;
    float seat = smoothstep(0.37999999523162841796875, 0.790000021457672119140625, fast::min(_134.joints[10][1].z, _134.joints[18][1].z));
    if (seat > 0.0)
    {
        float4 panel = rest;
        float thigh = smoothstep(0.0599999986588954925537109375, 0.20999999344348907470703125, hip - rest.y) * smoothstep(knee - 0.070000000298023223876953125, knee + 0.07999999821186065673828125, rest.y);
        float depth = (-panel.z) - 0.0240000002086162567138671875;
        float front = 0.13500000536441802978515625 + (0.02999999932944774627685546875 * smoothstep(0.17000000178813934326171875, 0.3400000035762786865234375, abs(rest.x)));
        panel.z += (thigh * ((fast::max(depth - front, 0.0) * 0.86000001430511474609375) - (fast::max((-depth) - 0.119999997317790985107421875, 0.0) * 0.819999992847442626953125)));
        float outside = smoothstep(0.100000001490116119384765625, 0.20000000298023223876953125, abs(rest.x));
        panel.x *= (1.0 + ((0.070000000298023223876953125 + (0.0900000035762786865234375 * outside)) * thigh));
        float train = smoothstep(0.0199999995529651641845703125, 0.189999997615814208984375, panel.z) * smoothstep(0.0, 0.189999997615814208984375, knee - rest.y);
        panel.z -= (train * 0.07999999821186065673828125);
        float3 a = (left * panel).xyz;
        float3 b = (right * panel).xyz;
        float4x4 _520 = float4x4(left[0] + right[0], left[1] + right[1], left[2] + right[2], left[3] + right[3]);
        float3 outward = float3x3(_520[0].xyz, _520[1].xyz, _520[2].xyz) * float3(radial.x, 0.0, radial.y);
        float side = (dot(b - a, outward) / fast::max(length(outward), 9.9999997473787516355514526367188e-05)) + (rest.x * 0.4000000059604644775390625);
        float share = smoothstep(-0.12999999523162841796875, 0.12999999523162841796875, side);
        target = mix(target, mix(a, b, float3(share)), float3(seat));
        normal = mix(normal, mix(float3x3(left[0].xyz, left[1].xyz, left[2].xyz) * vertexNormal, float3x3(right[0].xyz, right[1].xyz, right[2].xyz) * vertexNormal, float3(share)), float3(seat));
    }
    float4 _589 = point;
    float3 _594 = mix(_589.xyz, target, float3(support));
    point.x = _594.x;
    point.y = _594.y;
    point.z = _594.z;
    n = mix(n, normal, float3(support));
}

static inline __attribute__((always_inline))
float4 clipPosition(thread float4& p, constant Frame& _47)
{
    if (_47.pass == 1)
    {
        p.z = (p.z + p.w) * 0.5;
    }
    return p;
}

static inline __attribute__((always_inline))
float mirrorDistance(thread const float& height, constant Frame& _47)
{
    bool _72 = _47.pass == 0;
    bool _82;
    if (_72)
    {
        _82 = _47.reflectionPlane.y < 0.0;
    }
    else
    {
        _82 = _72;
    }
    float _83;
    if (_82)
    {
        _83 = height - _47.reflectionPlane.x;
    }
    else
    {
        _83 = 1.0;
    }
    return _83;
}

vertex rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _47 [[buffer(0)]], constant Placement& _625 [[buffer(1)]], constant Draw& _134 [[buffer(2)]])
{
    rpc_main_out out = {};
    float4 point = float4(in.vertexPosition, 1.0);
    float3 n = in.vertexNormal;
    out.fiber = float3(0.0);
    out.tint = in.vertexColor;
    if (_625.surface != 0)
    {
        float4 _658 = point;
        float3 _660 = _658.xyz + ((((in.deltaA.xyz * _134.blend.x) + (in.deltaB.xyz * _134.blend.y)) + (in.deltaC.xyz * _134.blend.z)) + (in.deltaD.xyz * _134.blend.w));
        point.x = _660.x;
        point.y = _660.y;
        point.z = _660.z;
        n += ((((in.normalA * _134.blend.x) + (in.normalB * _134.blend.y)) + (in.normalC * _134.blend.z)) + (in.normalD * _134.blend.w));
        bool _695 = _625.surface == 6;
        bool _702;
        if (_695)
        {
            _702 = _625.detail.w == 3.0;
        }
        else
        {
            _702 = _695;
        }
        if (_702)
        {
            float2 lash = in.vertexTexCoord;
            if (in.vertexPosition.x < 0.0)
            {
                lash += float2(0.004350000061094760894775390625, -0.27011001110076904296875);
            }
            float x = lash.x - 0.36000001430511474609375;
            float tip = 1.0 - smoothstep(0.0350000001490116119384765625, 0.1550000011920928955078125, lash.y - ((1.12999999523162841796875 * x) * x));
            float4 _749 = point;
            float3 _751 = _749.xyz + (float3(0.00120000005699694156646728515625 * sign(in.vertexPosition.x), mix(0.0024999999441206455230712890625, -0.00150000001303851604461669921875, _134.blend.x), -0.001599999959580600261688232421875) * tip);
            point.x = _751.x;
            point.y = _751.y;
            point.z = _751.z;
        }
        int4 bone = int4(in.vertexBoneIndices);
        float4x4 _773 = _134.joints[bone.x] * in.vertexBoneWeights.x;
        float4x4 _780 = _134.joints[bone.y] * in.vertexBoneWeights.y;
        float4x4 _793 = float4x4(_773[0] + _780[0], _773[1] + _780[1], _773[2] + _780[2], _773[3] + _780[3]);
        float4x4 _800 = _134.joints[bone.z] * in.vertexBoneWeights.z;
        float4x4 _813 = float4x4(_793[0] + _800[0], _793[1] + _800[1], _793[2] + _800[2], _793[3] + _800[3]);
        float4x4 _820 = _134.joints[bone.w] * in.vertexBoneWeights.w;
        float4x4 pose = float4x4(_813[0] + _820[0], _813[1] + _820[1], _813[2] + _820[2], _813[3] + _820[3]);
        float4 original = point;
        point = pose * point;
        n = float3x3(pose[0].xyz, pose[1].xyz, pose[2].xyz) * n;
        bool _852 = _625.surface == 15;
        bool _859;
        if (_852)
        {
            _859 = in.vertexTexCoord.x < (-0.75);
        }
        else
        {
            _859 = _852;
        }
        if (_859)
        {
            float4 param = original;
            float4 param_1 = point;
            float3 param_2 = n;
            drape(param, param_1, param_2, _134, in.vertexTexCoord, in.vertexNormal);
            point = param_1;
            n = param_2;
        }
        bool _874 = _625.surface == 2;
        bool _882;
        if (!_874)
        {
            _882 = _625.surface == 8;
        }
        else
        {
            _882 = _874;
        }
        if (_882)
        {
            out.fiber = (float3x3(_625.matModel[0].xyz, _625.matModel[1].xyz, _625.matModel[2].xyz) * float3x3(pose[0].xyz, pose[1].xyz, pose[2].xyz)) * ((in.vertexColor.xyz * 2.0) - float3(1.0));
            out.tint.w = fast::min(1.0, length((in.vertexColor.xyz * 2.0) - float3(1.0)));
        }
    }
    out.rest = in.vertexPosition;
    out.offset = float3((_625.matModel * point).xyz);
    out.normal = float3x3(_625.matModel[0].xyz, _625.matModel[1].xyz, _625.matModel[2].xyz) * n;
    out.uv = in.vertexTexCoord;
    out.secondary = in.vertexTexCoord2;
    float4 param_3 = _47.viewProjection * float4(out.offset, 1.0);
    float4 _961 = clipPosition(param_3, _47);
    out.gl_Position = _961;
    float param_4 = (out.offset.y + _47.origin[1u]) - 0.02500000037252902984619140625;
    out.gl_ClipDistance[0] = mirrorDistance(param_4, _47);
    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
    return out;
}
