#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct DrapePose
{
    float3 left;
    float3 right;
    float3 hang;
    float2 heel;
    float heelSide;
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
float skirtKneeLift(thread const float& drop, constant Draw& _178)
{
    float slope = fast::min(_178.joints[10][1].y, _178.joints[18][1].y);
    return fast::max(0.0, 0.119999997317790985107421875 - slope) * fast::max(0.0, 0.25 - drop);
}

static inline __attribute__((always_inline))
float3 skirtCrease(thread const float4& rest, thread float3& point, thread const float& hip, thread const float& seat, constant Draw& _178)
{
    float width = length(float2(0.819999992847442626953125 * rest.x, rest.z));
    float belly = smoothstep(0.13500000536441802978515625, 0.2599999904632568359375, width);
    float front = smoothstep(-0.0199999995529651641845703125, 0.180000007152557373046875, -rest.z) * (1.0 - smoothstep(0.0579999983310699462890625, 0.115000002086162567138671875, hip - rest.y));
    float centre = smoothstep(0.0900000035762786865234375, 0.20999999344348907470703125, fast::max(-point.z, 0.2750000059604644775390625 - abs(rest.x)));
    float param = 0.0;
    float lift = fast::max(0.0, (((hip + 0.125) + (0.056000001728534698486328125 * belly)) + (skirtKneeLift(param, _178) * centre)) - point.y);
    point.y += (((seat * front) * lift) * 0.87999999523162841796875);
    point.y -= (((seat * 0.01200000010430812835693359375) * smoothstep(0.0, 0.0500000007450580596923828125, rest.z)) * smoothstep(0.0, 0.039999999105930328369140625, hip - rest.y));
    return point;
}

static inline __attribute__((always_inline))
DrapePose drapePose(thread const float4& rest, thread const float4x4& left, thread const float4x4& right, thread const float& hip, constant Draw& _178)
{
    float drop = hip - rest.y;
    float halfWidth = hip * 0.115000002086162567138671875;
    DrapePose pose;
    pose.left = (left * float4(-halfWidth, rest.y, -0.0240000002086162567138671875, 1.0)).xyz + float3(halfWidth, 0.0, 0.0);
    pose.right = (right * float4(halfWidth, rest.y, -0.0240000002086162567138671875, 1.0)).xyz - float3(halfWidth, 0.0, 0.0);
    pose.hang = (_178.joints[0] * float4(0.0, hip, -0.0240000002086162567138671875, 1.0)).xyz - float3(0.0, drop, 0.0);
    float2 l = (_178.joints[12] * float4((-0.20000000298023223876953125) * hip, 0.0, 0.0439999997615814208984375, 1.0)).yz;
    float2 r = (_178.joints[20] * float4(0.20000000298023223876953125 * hip, 0.0, 0.0439999997615814208984375, 1.0)).yz;
    pose.heelSide = smoothstep(-0.07999999821186065673828125, 0.07999999821186065673828125, ((r.x + r.y) - l.x) - l.y);
    pose.heel = mix(l, r, float2(pose.heelSide)) - pose.hang.yz;
    return pose;
}

static inline __attribute__((always_inline))
float2 skirtHeel(thread const float2& shift, thread const DrapePose& pose, thread const float2& offset, thread const float& back, thread const float& drop, constant Draw& _178)
{
    bool _243 = back <= 0.0;
    bool _251;
    if (!_243)
    {
        _251 = pose.heel.y <= 0.180000007152557373046875;
    }
    else
    {
        _251 = _243;
    }
    if (_251)
    {
        return shift;
    }
    float2 heel = pose.heel;
    float2 path = float2(heel.x - drop, fast::max(0.0350000001490116119384765625, (heel.y - 0.0430000014603137969970703125) - (fast::max(0.0, offset.y - 0.12999999523162841796875) * 0.64999997615814208984375)));
    float lengthToHeel = fast::max(0.039999999105930328369140625, length(path));
    float fold = fast::max(0.07999999821186065673828125, lengthToHeel - (0.86000001430511474609375 * fast::max(0.0, offset.y - 0.13500000536441802978515625)));
    float curve = fast::max(0.0, 0.14000000059604644775390625 - abs(drop - fold));
    float2 slope = float2(1.0, 0.0) + (path / float2(lengthToHeel));
    float2 arc = slope * (fast::clamp(drop, 0.0, fold) - ((1.82000005245208740234375 * curve) * curve));
    arc += ((float2(slope.y, -slope.x) * fast::min(0.063000001013278961181640625, offset.y)) * smoothstep(0.0599999986588954925537109375, 0.300000011920928955078125, drop));
    float hinge = mix(_178.joints[10][1].z - _178.joints[11][1].z, _178.joints[18][1].z - _178.joints[19][1].z, pose.heelSide);
    float loose = smoothstep(0.17000000178813934326171875, 0.4600000083446502685546875, hinge) * (1.0 - smoothstep(-0.310000002384185791015625, -0.085000000894069671630859375, heel.x));
    float kick = (smoothstep(0.180000007152557373046875, 0.4199999868869781494140625, heel.y) * smoothstep(0.0199999995529651641845703125, 0.439999997615814208984375, drop)) * (1.0 - (0.62999999523162841796875 * loose));
    float side = mix(-offset.x, offset.x, pose.heelSide);
    return mix(shift, arc, float2((kick * smoothstep(0.0, 0.7799999713897705078125, back)) * smoothstep(-0.310000002384185791015625, 0.02999999932944774627685546875, side)));
}

static inline __attribute__((always_inline))
float3 skirtDrape(thread const float4& rest, thread const DrapePose& pose, thread const float& hip, thread const float2& radial, thread float3& normal, constant Draw& _178, constant Placement& _816)
{
    float drop = hip - rest.y;
    float3 hang = pose.hang;
    float3 a = pose.left - hang;
    float3 b = pose.right - hang;
    float2 offset = rest.xz + float2(0.0, 0.0240000002086162567138671875);
    float below = fast::max(0.0, drop - (0.430000007152557373046875 * hip));
    float release = smoothstep(0.0, 0.1599999964237213134765625, below) * smoothstep(0.0, 0.829999983310699462890625, -radial.y);
    a.z += (((release * below) * fast::min(0.0, _178.joints[11][1].z)) * 0.62000000476837158203125);
    b.z += (((release * below) * fast::min(0.0, _178.joints[19][1].z)) * 0.62000000476837158203125);
    float span = length((b - a).xz);
    float turn = dot((b - a).xz, radial) + (0.519999980926513671875 * rest.x);
    float width = 0.064999997615814208984375 + (0.689999997615814208984375 * span);
    float3 shift = mix(a, b, float3(smoothstep(-width, width, turn)));
    float swing = abs(_178.joints[10][1].z - _178.joints[18][1].z);
    float reach = fast::max(_178.joints[10][1].z, _178.joints[18][1].z);
    float travel = fast::max(span, fast::max(0.300000011920928955078125 * swing, 0.4799999892711639404296875 * fast::max(0.0, reach - 0.14000000059604644775390625)));
    float stride = smoothstep(0.0599999986588954925537109375, 0.3499999940395355224609375, travel);
    float thigh = 1.0 - smoothstep(0.2599999904632568359375, 0.5, drop);
    shift.x = mix(shift.x, 0.5 * (a.x + b.x), smoothstep(-0.0199999995529651641845703125, 0.0199999995529651641845703125, a.x - b.x));
    float clearance = 0.02899999916553497314453125 * (1.0 - (0.87000000476837158203125 * stride));
    float slack = (clearance + fast::max(0.0, length(offset) - (0.2109999954700469970703125 + ((0.0430000014603137969970703125 * thigh) * stride)))) * smoothstep(0.1599999964237213134765625, 0.4199999868869781494140625, drop);
    shift.z *= fast::max(0.300000011920928955078125, 1.0 - (slack / fast::max(abs(shift.z), 0.02500000037252902984619140625)));
    float front = smoothstep(-0.0199999995529651641845703125, 0.119999997317790985107421875, -offset.y);
    float lift = front * smoothstep(0.070000000298023223876953125, 0.25, travel);
    shift.y = (fast::clamp(shift.y, -0.014999999664723873138427734375, 0.14000000059604644775390625) * (0.5299999713897705078125 + (0.2700000107288360595703125 * front))) + (lift * (0.00999999977648258209228515625 + (0.02899999916553497314453125 * thigh)));
    shift.z -= ((0.032999999821186065673828125 * lift) * thigh);
    shift.z += (((0.008000000379979610443115234375 + (0.0170000009238719940185546875 * thigh)) * stride) * smoothstep(0.0, 0.07999999821186065673828125, rest.z));
    shift.y -= ((((0.02300000004470348358154296875 * stride) * radial.x) * radial.x) * smoothstep(0.119999997317790985107421875, 0.319999992847442626953125, drop));
    shift.y += (((0.064000003039836883544921875 * front) * smoothstep(0.449999988079071044921875, 0.87000000476837158203125, reach)) * (1.0 - smoothstep(0.10999999940395355224609375, 0.23999999463558197021484375, drop)));
    float splay = fast::max(_178.joints[11][1].x, -_178.joints[19][1].x);
    float pivot = fast::max(fast::max(abs(_178.joints[10][0].z), abs(_178.joints[18][0].z)), 0.12999999523162841796875 + (1.60000002384185791015625 * splay));
    float turnOut = smoothstep(0.04500000178813934326171875, 0.2199999988079071044921875, pivot);
    float room = (0.0040000001899898052215576171875 + (0.01899999938905239105224609375 * smoothstep(0.319999992847442626953125, 0.5299999713897705078125, drop))) + (0.0350000001490116119384765625 * turnOut);
    float edge = fast::clamp(rest.x / 0.1599999964237213134765625, -1.0, 1.0);
    float outward = fast::max(0.0, mix(-a.x, b.x, 0.5 + (0.5 * edge)));
    float brace = fast::max(turnOut, smoothstep(0.039999999105930328369140625, 0.3300000131130218505859375, fast::min(_178.joints[10][1].z, _178.joints[18][1].z)));
    float rear = smoothstep(-0.0199999995529651641845703125, 0.0949999988079071044921875, rest.z);
    shift.z += (rear * (((0.0240000002086162567138671875 * turnOut) - (0.5099999904632568359375 * fast::min(0.0, shift.z))) - ((0.20000000298023223876953125 * (1.0 - thigh)) * fast::max(0.0, shift.z - 0.0900000035762786865234375))));
    float2 param = shift.yz;
    DrapePose param_1 = pose;
    float2 param_2 = offset;
    float param_3 = radial.y;
    float param_4 = drop;
    float2 _786 = skirtHeel(param, param_1, param_2, param_3, param_4, _178);
    shift.y = _786.x;
    shift.z = _786.y;
    offset.x += (((room + ((0.008000000379979610443115234375 + (0.01899999938905239105224609375 * brace)) * stride)) + (0.579999983310699462890625 * outward)) * edge);
    float free = fast::max(0.0, drop - 0.078000001609325408935546875);
    float angle = _816.detail.z * free;
    float2 drift = (_816.detail.xy * free) + (float2(offset.y, -offset.x) * angle);
    float roomInward = 0.0030000000260770320892333984375 + (0.0170000009238719940185546875 * smoothstep(0.21600000560283660888671875, 0.3400000035762786865234375, length(offset)));
    float3 _856 = shift;
    float2 _858 = _856.xz + (drift - (radial * fast::min(0.0, dot(drift, radial) + roomInward)));
    shift.x = _858.x;
    shift.z = _858.y;
    float _865 = normal.z;
    float _867 = normal.x;
    float3 _871 = normal;
    float2 _873 = _871.xz + (float2(_865, -_867) * angle);
    normal.x = _873.x;
    normal.z = _873.y;
    normal.y += (dot(normal.xz, shift.xz) / fast::max(drop, 0.180000007152557373046875));
    return (hang + shift) + float3(offset.x, 0.0, offset.y);
}

static inline __attribute__((always_inline))
float3 freeDrape(thread const float4& rest, thread const DrapePose& pose, thread const float& hip, thread const float2& radial, constant Draw& _178)
{
    float drop = hip - rest.y;
    float3 a = pose.left;
    float3 b = pose.right;
    float3 hang = pose.hang;
    float span = length((b - a).xz);
    float turn = dot((b - a).xz, radial) + (0.300000011920928955078125 * rest.x);
    float width = 0.0900000035762786865234375 + (0.800000011920928955078125 * span);
    float3 shift = mix(a, b, float3(smoothstep(-width, width, turn))) - hang;
    float thigh = smoothstep(0.0599999986588954925537109375, 0.319999992847442626953125, span) * (1.0 - smoothstep(0.23000000417232513427734375, 0.37999999523162841796875, drop));
    float3 offset = float3(rest.x * (1.0 + (0.100000001490116119384765625 * thigh)), 0.0, rest.z + 0.0240000002086162567138671875);
    float belowKnee = smoothstep(0.23000000417232513427734375, 0.519999980926513671875, drop);
    float slack = fast::max(0.0, length(offset.xz) - ((0.180000007152557373046875 - (0.054999999701976776123046875 * belowKnee)) + (0.0900000035762786865234375 * thigh)));
    float3 _1271 = shift;
    float3 _1278 = shift;
    float2 _1280 = _1278.xz * fast::max(0.2800000011920928955078125, 1.0 - (slack / fast::max(length(_1271.xz), 0.02500000037252902984619140625)));
    shift.x = _1280.x;
    shift.z = _1280.y;
    float front = smoothstep(-0.0199999995529651641845703125, 0.119999997317790985107421875, -offset.z);
    float lift = ((0.02700000070035457611083984375 * smoothstep(0.039999999105930328369140625, 0.25, span)) + (0.0240000002086162567138671875 * thigh)) * front;
    shift.y = ((fast::clamp(shift.y, -0.0199999995529651641845703125, 0.119999997317790985107421875) * 0.4699999988079071044921875) + (0.0199999995529651641845703125 * smoothstep(0.100000001490116119384765625, 0.4000000059604644775390625, length(shift.xz)))) + lift;
    float swing = fast::max(_178.joints[10][1].z, _178.joints[18][1].z);
    float travel = fast::max(swing, -fast::min(_178.joints[11][1].z, _178.joints[19][1].z));
    float lead = front * smoothstep(-0.23999999463558197021484375, 0.01200000010430812835693359375, (_178.joints[18][1].z - _178.joints[10][1].z) * rest.x);
    float spread = smoothstep(0.1599999964237213134765625, 0.439999997615814208984375, travel) * (1.0 - smoothstep(0.38999998569488525390625, 0.685000002384185791015625, drop));
    shift.y += (((smoothstep(0.449999988079071044921875, 0.87000000476837158203125, swing) * lead) * (0.0320000015199184417724609375 + (0.0570000000298023223876953125 * smoothstep(0.10999999940395355224609375, 0.23000000417232513427734375, -offset.z)))) * (1.0 - smoothstep(0.10999999940395355224609375, 0.23999999463558197021484375, drop)));
    shift.z -= ((0.04500000178813934326171875 * lead) * spread);
    offset.x += ((((0.0460000000894069671630859375 * spread) * smoothstep(0.02500000037252902984619140625, 0.17200000584125518798828125, drop)) * fast::clamp(rest.x / 0.1599999964237213134765625, -1.0, 1.0)) * (1.0 - (0.680000007152557373046875 * smoothstep(0.27799999713897705078125, 0.412000000476837158203125, length(offset.xz)))));
    float2 heel = pose.heel;
    float kick = smoothstep(0.07999999821186065673828125, 0.20999999344348907470703125, heel.y);
    float2 path = float2((heel.x - drop) + 0.01200000010430812835693359375, fast::max(0.0350000001490116119384765625, heel.y - 0.068999998271465301513671875));
    float reach = fast::max(0.039999999105930328369140625, length(path));
    float fold = fast::max(0.07999999821186065673828125, reach - (0.86000001430511474609375 * fast::max(0.0, offset.z - 0.13500000536441802978515625)));
    float curve = fast::max(0.0, 0.14000000059604644775390625 - abs(drop - fold));
    float2 arc = (float2(0.920000016689300537109375, 0.0) + (path / float2(reach))) * (fast::clamp(drop, 0.0, fold) - ((1.82000005245208740234375 * curve) * curve));
    float3 _1463 = shift;
    float2 _1474 = mix(_1463.yz, arc, float2(kick * smoothstep(-0.02999999932944774627685546875, 0.699999988079071044921875, radial.y)));
    shift.y = _1474.x;
    shift.z = _1474.y;
    return (hang + shift) + offset;
}

static inline __attribute__((always_inline))
float3 skirtLap(thread const float4& rest, thread float3& point, thread const float& hip, thread const float& knee, thread const float& seat, thread float3& normal, constant Draw& _178)
{
    float drop = hip - rest.y;
    float bend = smoothstep(0.2199999988079071044921875, 0.430000007152557373046875, drop);
    float side = fast::clamp(rest.x / 0.17000000178813934326171875, -1.0, 1.0);
    float loose = smoothstep(0.20999999344348907470703125, 0.37999999523162841796875, abs(rest.x));
    float lap = smoothstep(0.0, 0.1599999964237213134765625, drop) * smoothstep(-0.1500000059604644775390625, 0.119999997317790985107421875, rest.y - knee);
    point.x += (side * ((bend * (0.0489999987185001373291015625 - (0.070000000298023223876953125 * loose))) - ((0.0489999987185001373291015625 * loose) * lap)));
    float back = smoothstep(-0.00999999977648258209228515625, 0.119999997317790985107421875, rest.z);
    float under = (((hip - 0.11900000274181365966796875) - (0.23999999463558197021484375 * rest.z)) - (0.090999998152256011962890625 * drop)) - (fast::max(0.0, (knee - rest.y) - 0.0599999986588954925537109375) * 0.87999999523162841796875);
    point.y = mix(point.y, under, (0.87999999523162841796875 * back) * smoothstep(0.0, 0.100000001490116119384765625, drop));
    float settle = fast::max(0.0, fast::min(_178.joints[10][1].y, _178.joints[18][1].y) - 0.20000000298023223876953125);
    point.z = mix(point.z, (((-0.2800000011920928955078125) * hip) + (0.3400000035762786865234375 * rest.z)) + (0.519999980926513671875 * settle), (0.85000002384185791015625 * back) * smoothstep(0.1500000059604644775390625, 0.430000007152557373046875, drop));
    point.y -= (((0.20999999344348907470703125 * back) * lap) * (1.0 - seat));
    float top = smoothstep(0.039999999105930328369140625, 0.14000000059604644775390625, -rest.z) * lap;
    float peak = fast::clamp((abs(point.x) - 0.11699999868869781494140625) / 0.12999999523162841796875, -1.0, 1.0);
    float ridge = smoothstep(0.1550000011920928955078125, 0.194999992847442626953125, (-rest.z) - (0.2599999904632568359375 * abs(rest.x)));
    float param = drop;
    point.y += (top * ((0.007000000216066837310791015625 - ((0.017999999225139617919921875 * peak) * peak)) + (skirtKneeLift(param, _178) * ridge)));
    normal.x += ((((top * 0.2599999904632568359375) * peak) * side) * normal.y);
    return point;
}

static inline __attribute__((always_inline))
void drape(thread const float4& rest, thread float4& point, thread float3& n, constant Draw& _178, constant Placement& _816, thread float2& vertexTexCoord, thread float3& vertexNormal)
{
    float hip = -vertexTexCoord.x;
    float knee = abs(vertexTexCoord.y);
    float lift = fast::min(_178.joints[10][1].z, _178.joints[18][1].z);
    float _1507;
    if (vertexTexCoord.y < 0.0)
    {
        _1507 = smoothstep(0.64999997615814208984375, 0.9700000286102294921875, lift);
    }
    else
    {
        _1507 = smoothstep(0.37999999523162841796875, 0.790000021457672119140625, lift);
    }
    float seat = _1507;
    if ((vertexTexCoord.y < 0.0) && (seat > 0.0))
    {
        float4 param = rest;
        float3 param_1 = point.xyz;
        float param_2 = hip;
        float param_3 = seat;
        float3 _1535 = skirtCrease(param, param_1, param_2, param_3, _178);
        point.x = _1535.x;
        point.y = _1535.y;
        point.z = _1535.z;
    }
    float support = smoothstep(-0.0199999995529651641845703125, 0.180000007152557373046875, hip - rest.y);
    if (support <= 0.0)
    {
        return;
    }
    float bend = 1.0 - smoothstep(knee - 0.10999999940395355224609375, knee + 0.0900000035762786865234375, rest.y);
    float4x4 _1567 = _178.joints[10] * (1.0 - bend);
    float4x4 _1571 = _178.joints[11] * bend;
    float4x4 left = float4x4(_1567[0] + _1571[0], _1567[1] + _1571[1], _1567[2] + _1571[2], _1567[3] + _1571[3]);
    float4x4 _1590 = _178.joints[18] * (1.0 - bend);
    float4x4 _1594 = _178.joints[19] * bend;
    float4x4 right = float4x4(_1590[0] + _1594[0], _1590[1] + _1594[1], _1590[2] + _1594[2], _1590[3] + _1594[3]);
    float2 radial = float2(rest.x * 0.64999997615814208984375, rest.z + 0.0240000002086162567138671875);
    radial /= float2(fast::max(length(radial), 9.9999997473787516355514526367188e-05));
    float3 normal = vertexNormal;
    float4 param_4 = rest;
    float4x4 param_5 = left;
    float4x4 param_6 = right;
    float param_7 = hip;
    DrapePose pose = drapePose(param_4, param_5, param_6, param_7, _178);
    float3 _1641;
    if (vertexTexCoord.y < 0.0)
    {
        float4 param_8 = rest;
        DrapePose param_9 = pose;
        float param_10 = hip;
        float2 param_11 = radial;
        float3 param_12 = normal;
        float3 _1654 = skirtDrape(param_8, param_9, param_10, param_11, param_12, _178, _816);
        normal = param_12;
        _1641 = _1654;
    }
    else
    {
        float4 param_13 = rest;
        DrapePose param_14 = pose;
        float param_15 = hip;
        float2 param_16 = radial;
        _1641 = freeDrape(param_13, param_14, param_15, param_16, _178);
    }
    float3 target = _1641;
    if (seat > 0.0)
    {
        float4 panel = rest;
        float thigh = smoothstep(0.0599999986588954925537109375, 0.20999999344348907470703125, hip - rest.y) * smoothstep(knee - 0.070000000298023223876953125, knee + 0.07999999821186065673828125, rest.y);
        float depth = (-panel.z) - 0.0240000002086162567138671875;
        float front = 0.13500000536441802978515625 + (0.02999999932944774627685546875 * smoothstep(0.17000000178813934326171875, 0.3400000035762786865234375, abs(rest.x)));
        front += (mix(0.04500000178813934326171875, 0.017999999225139617919921875, smoothstep(0.87999999523162841796875, 0.97500002384185791015625, hip)) * smoothstep(0.14300000667572021484375, 0.217999994754791259765625, depth));
        panel.z += (thigh * ((fast::max(depth - front, 0.0) * 0.86000001430511474609375) - (fast::max((-depth) - 0.119999997317790985107421875, 0.0) * 0.819999992847442626953125)));
        float outside = smoothstep(0.100000001490116119384765625, 0.20000000298023223876953125, abs(rest.x));
        panel.x *= (1.0 + ((0.070000000298023223876953125 + (0.0900000035762786865234375 * outside)) * thigh));
        float train = smoothstep(0.0199999995529651641845703125, 0.189999997615814208984375, panel.z) * smoothstep(0.0, 0.189999997615814208984375, knee - rest.y);
        panel.z -= (train * 0.07999999821186065673828125);
        float3 a = (left * panel).xyz;
        float3 b = (right * panel).xyz;
        float4x4 _1784 = float4x4(left[0] + right[0], left[1] + right[1], left[2] + right[2], left[3] + right[3]);
        float3 outward = float3x3(_1784[0].xyz, _1784[1].xyz, _1784[2].xyz) * float3(radial.x, 0.0, radial.y);
        float side = (dot(b - a, outward) / fast::max(length(outward), 9.9999997473787516355514526367188e-05)) + (rest.x * 0.4000000059604644775390625);
        float share = smoothstep(-0.12999999523162841796875, 0.12999999523162841796875, side);
        target = mix(target, mix(a, b, float3(share)), float3(seat));
        float lap = smoothstep(0.1500000059604644775390625, 0.2389999926090240478515625, depth) * fast::max(0.0, (rest.y - hip) + 0.4600000083446502685546875);
        float3 _1844 = target;
        float2 _1846 = _1844.yz - (float2(0.09700000286102294921875, 0.60000002384185791015625) * (seat * lap));
        target.y = _1846.x;
        target.z = _1846.y;
        normal = mix(normal, mix(float3x3(left[0].xyz, left[1].xyz, left[2].xyz) * vertexNormal, float3x3(right[0].xyz, right[1].xyz, right[2].xyz) * vertexNormal, float3(share)), float3(seat));
    }
    float4 _1878 = point;
    float3 _1883 = mix(_1878.xyz, target, float3(support));
    point.x = _1883.x;
    point.y = _1883.y;
    point.z = _1883.z;
    if ((vertexTexCoord.y < 0.0) && (seat > 0.0))
    {
        float4 _1898 = point;
        float4 param_17 = rest;
        float3 param_18 = point.xyz;
        float param_19 = hip;
        float param_20 = knee;
        float param_21 = seat;
        float3 param_22 = normal;
        float3 _1913 = skirtLap(param_17, param_18, param_19, param_20, param_21, param_22, _178);
        normal = param_22;
        float3 _1917 = mix(_1898.xyz, _1913, float3(seat));
        point.x = _1917.x;
        point.y = _1917.y;
        point.z = _1917.z;
    }
    n = mix(n, normal, float3(support));
}

static inline __attribute__((always_inline))
float4 clipPosition(thread float4& p, constant Frame& _90)
{
    if (_90.pass == 1)
    {
        p.z = (p.z + p.w) * 0.5;
    }
    return p;
}

static inline __attribute__((always_inline))
float mirrorDistance(thread const float& height, constant Frame& _90)
{
    bool _115 = _90.pass == 0;
    bool _125;
    if (_115)
    {
        _125 = _90.reflectionPlane.y < 0.0;
    }
    else
    {
        _125 = _115;
    }
    float _126;
    if (_125)
    {
        _126 = height - _90.reflectionPlane.x;
    }
    else
    {
        _126 = 1.0;
    }
    return _126;
}

vertex rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _90 [[buffer(0)]], constant Placement& _816 [[buffer(1)]], constant Draw& _178 [[buffer(2)]])
{
    rpc_main_out out = {};
    float4 point = float4(in.vertexPosition, 1.0);
    float3 n = in.vertexNormal;
    out.fiber = float3(0.0);
    out.tint = in.vertexColor;
    if (_816.surface != 0)
    {
        float4 _1978 = point;
        float3 _1980 = _1978.xyz + ((((in.deltaA.xyz * _178.blend.x) + (in.deltaB.xyz * _178.blend.y)) + (in.deltaC.xyz * _178.blend.z)) + (in.deltaD.xyz * _178.blend.w));
        point.x = _1980.x;
        point.y = _1980.y;
        point.z = _1980.z;
        n += ((((in.normalA * _178.blend.x) + (in.normalB * _178.blend.y)) + (in.normalC * _178.blend.z)) + (in.normalD * _178.blend.w));
        bool _2015 = _816.surface == 6;
        bool _2022;
        if (_2015)
        {
            _2022 = _816.detail.w == 3.0;
        }
        else
        {
            _2022 = _2015;
        }
        if (_2022)
        {
            float2 lash = in.vertexTexCoord;
            if (in.vertexPosition.x < 0.0)
            {
                lash += float2(0.004350000061094760894775390625, -0.27011001110076904296875);
            }
            float x = lash.x - 0.36000001430511474609375;
            float tip = 1.0 - smoothstep(0.0350000001490116119384765625, 0.1550000011920928955078125, lash.y - ((1.12999999523162841796875 * x) * x));
            float4 _2067 = point;
            float3 _2069 = _2067.xyz + (float3(0.00120000005699694156646728515625 * sign(in.vertexPosition.x), mix(0.0024999999441206455230712890625, -0.00150000001303851604461669921875, _178.blend.x), -0.001599999959580600261688232421875) * tip);
            point.x = _2069.x;
            point.y = _2069.y;
            point.z = _2069.z;
        }
        int4 bone = int4(in.vertexBoneIndices);
        float4x4 _2091 = _178.joints[bone.x] * in.vertexBoneWeights.x;
        float4x4 _2098 = _178.joints[bone.y] * in.vertexBoneWeights.y;
        float4x4 _2111 = float4x4(_2091[0] + _2098[0], _2091[1] + _2098[1], _2091[2] + _2098[2], _2091[3] + _2098[3]);
        float4x4 _2118 = _178.joints[bone.z] * in.vertexBoneWeights.z;
        float4x4 _2131 = float4x4(_2111[0] + _2118[0], _2111[1] + _2118[1], _2111[2] + _2118[2], _2111[3] + _2118[3]);
        float4x4 _2138 = _178.joints[bone.w] * in.vertexBoneWeights.w;
        float4x4 pose = float4x4(_2131[0] + _2138[0], _2131[1] + _2138[1], _2131[2] + _2138[2], _2131[3] + _2138[3]);
        float4 original = point;
        point = pose * point;
        n = float3x3(pose[0].xyz, pose[1].xyz, pose[2].xyz) * n;
        bool _2170 = _816.surface == 15;
        bool _2177;
        if (_2170)
        {
            _2177 = in.vertexTexCoord.x < (-0.75);
        }
        else
        {
            _2177 = _2170;
        }
        if (_2177)
        {
            float4 param = original;
            float4 param_1 = point;
            float3 param_2 = n;
            drape(param, param_1, param_2, _178, _816, in.vertexTexCoord, in.vertexNormal);
            point = param_1;
            n = param_2;
        }
        bool _2191 = _816.surface == 2;
        bool _2199;
        if (!_2191)
        {
            _2199 = _816.surface == 8;
        }
        else
        {
            _2199 = _2191;
        }
        if (_2199)
        {
            out.fiber = (float3x3(_816.matModel[0].xyz, _816.matModel[1].xyz, _816.matModel[2].xyz) * float3x3(pose[0].xyz, pose[1].xyz, pose[2].xyz)) * ((in.vertexColor.xyz * 2.0) - float3(1.0));
            out.tint.w = fast::min(1.0, length((in.vertexColor.xyz * 2.0) - float3(1.0)));
        }
    }
    out.rest = in.vertexPosition;
    out.offset = float3((_816.matModel * point).xyz);
    out.normal = float3x3(_816.matModel[0].xyz, _816.matModel[1].xyz, _816.matModel[2].xyz) * n;
    out.uv = in.vertexTexCoord;
    out.secondary = in.vertexTexCoord2;
    float4 param_3 = _90.viewProjection * float4(out.offset, 1.0);
    float4 _2278 = clipPosition(param_3, _90);
    out.gl_Position = _2278;
    float param_4 = (out.offset.y + _90.origin[1u]) - 0.02500000037252902984619140625;
    out.gl_ClipDistance[0] = mirrorDistance(param_4, _90);
    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
    return out;
}
