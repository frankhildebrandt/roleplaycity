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
float3 skirtCrease(thread const float4& rest, thread float3& point, thread const float& hip, thread const float& seat)
{
    float width = length(float2(0.819999992847442626953125 * rest.x, rest.z));
    float belly = smoothstep(0.13500000536441802978515625, 0.2599999904632568359375, width);
    float front = smoothstep(-0.0199999995529651641845703125, 0.180000007152557373046875, -rest.z) * (1.0 - smoothstep(0.0579999983310699462890625, 0.115000002086162567138671875, hip - rest.y));
    float lift = fast::max(0.0, ((hip + 0.1180000007152557373046875) + (0.063000001013278961181640625 * belly)) - point.y);
    point.y += (((seat * front) * lift) * 0.87999999523162841796875);
    point.y -= (((seat * 0.01200000010430812835693359375) * smoothstep(0.0, 0.0500000007450580596923828125, rest.z)) * smoothstep(0.0, 0.039999999105930328369140625, hip - rest.y));
    return point;
}

static inline __attribute__((always_inline))
DrapePose drapePose(thread const float4& rest, thread const float4x4& left, thread const float4x4& right, thread const float& hip, constant Draw& _175)
{
    float drop = hip - rest.y;
    float halfWidth = hip * 0.115000002086162567138671875;
    DrapePose pose;
    pose.left = (left * float4(-halfWidth, rest.y, -0.0240000002086162567138671875, 1.0)).xyz + float3(halfWidth, 0.0, 0.0);
    pose.right = (right * float4(halfWidth, rest.y, -0.0240000002086162567138671875, 1.0)).xyz - float3(halfWidth, 0.0, 0.0);
    pose.hang = (_175.joints[0] * float4(0.0, hip, -0.0240000002086162567138671875, 1.0)).xyz - float3(0.0, drop, 0.0);
    float2 l = (_175.joints[12] * float4((-0.20000000298023223876953125) * hip, 0.0, 0.0439999997615814208984375, 1.0)).yz;
    float2 r = (_175.joints[20] * float4(0.20000000298023223876953125 * hip, 0.0, 0.0439999997615814208984375, 1.0)).yz;
    pose.heelSide = smoothstep(-0.07999999821186065673828125, 0.07999999821186065673828125, ((r.x + r.y) - l.x) - l.y);
    pose.heel = mix(l, r, float2(pose.heelSide)) - pose.hang.yz;
    return pose;
}

static inline __attribute__((always_inline))
float2 skirtHeel(thread const float2& shift, thread const DrapePose& pose, thread const float2& offset, thread const float& back, thread const float& drop, constant Draw& _175)
{
    bool _240 = back <= 0.0;
    bool _248;
    if (!_240)
    {
        _248 = pose.heel.y <= 0.180000007152557373046875;
    }
    else
    {
        _248 = _240;
    }
    if (_248)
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
    float hinge = mix(_175.joints[10][1].z - _175.joints[11][1].z, _175.joints[18][1].z - _175.joints[19][1].z, pose.heelSide);
    float loose = smoothstep(0.17000000178813934326171875, 0.4600000083446502685546875, hinge) * (1.0 - smoothstep(-0.310000002384185791015625, -0.085000000894069671630859375, heel.x));
    float kick = (smoothstep(0.180000007152557373046875, 0.4199999868869781494140625, heel.y) * smoothstep(0.0199999995529651641845703125, 0.439999997615814208984375, drop)) * (1.0 - (0.62999999523162841796875 * loose));
    float side = mix(-offset.x, offset.x, pose.heelSide);
    return mix(shift, arc, float2((kick * smoothstep(0.0, 0.7799999713897705078125, back)) * smoothstep(-0.310000002384185791015625, 0.02999999932944774627685546875, side)));
}

static inline __attribute__((always_inline))
float3 skirtDrape(thread const float4& rest, thread const DrapePose& pose, thread const float& hip, thread const float2& radial, thread float3& normal, constant Draw& _175, constant Placement& _813)
{
    float drop = hip - rest.y;
    float3 hang = pose.hang;
    float3 a = pose.left - hang;
    float3 b = pose.right - hang;
    float2 offset = rest.xz + float2(0.0, 0.0240000002086162567138671875);
    float below = fast::max(0.0, drop - (0.430000007152557373046875 * hip));
    float release = smoothstep(0.0, 0.1599999964237213134765625, below) * smoothstep(0.0, 0.829999983310699462890625, -radial.y);
    a.z += (((release * below) * fast::min(0.0, _175.joints[11][1].z)) * 0.62000000476837158203125);
    b.z += (((release * below) * fast::min(0.0, _175.joints[19][1].z)) * 0.62000000476837158203125);
    float span = length((b - a).xz);
    float turn = dot((b - a).xz, radial) + (0.519999980926513671875 * rest.x);
    float width = 0.064999997615814208984375 + (0.689999997615814208984375 * span);
    float3 shift = mix(a, b, float3(smoothstep(-width, width, turn)));
    float swing = abs(_175.joints[10][1].z - _175.joints[18][1].z);
    float reach = fast::max(_175.joints[10][1].z, _175.joints[18][1].z);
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
    float splay = fast::max(_175.joints[11][1].x, -_175.joints[19][1].x);
    float pivot = fast::max(fast::max(abs(_175.joints[10][0].z), abs(_175.joints[18][0].z)), 0.12999999523162841796875 + (1.60000002384185791015625 * splay));
    float turnOut = smoothstep(0.04500000178813934326171875, 0.2199999988079071044921875, pivot);
    float room = (0.0040000001899898052215576171875 + (0.01899999938905239105224609375 * smoothstep(0.319999992847442626953125, 0.5299999713897705078125, drop))) + (0.0350000001490116119384765625 * turnOut);
    float edge = fast::clamp(rest.x / 0.1599999964237213134765625, -1.0, 1.0);
    float outward = fast::max(0.0, mix(-a.x, b.x, 0.5 + (0.5 * edge)));
    float brace = fast::max(turnOut, smoothstep(0.039999999105930328369140625, 0.3300000131130218505859375, fast::min(_175.joints[10][1].z, _175.joints[18][1].z)));
    float rear = smoothstep(-0.0199999995529651641845703125, 0.0949999988079071044921875, rest.z);
    shift.z += (rear * (((0.0240000002086162567138671875 * turnOut) - (0.5099999904632568359375 * fast::min(0.0, shift.z))) - ((0.20000000298023223876953125 * (1.0 - thigh)) * fast::max(0.0, shift.z - 0.0900000035762786865234375))));
    float2 param = shift.yz;
    DrapePose param_1 = pose;
    float2 param_2 = offset;
    float param_3 = radial.y;
    float param_4 = drop;
    float2 _783 = skirtHeel(param, param_1, param_2, param_3, param_4, _175);
    shift.y = _783.x;
    shift.z = _783.y;
    offset.x += (((room + ((0.008000000379979610443115234375 + (0.01899999938905239105224609375 * brace)) * stride)) + (0.579999983310699462890625 * outward)) * edge);
    float free = fast::max(0.0, drop - 0.078000001609325408935546875);
    float angle = _813.detail.z * free;
    float2 drift = (_813.detail.xy * free) + (float2(offset.y, -offset.x) * angle);
    float roomInward = 0.0030000000260770320892333984375 + (0.0170000009238719940185546875 * smoothstep(0.21600000560283660888671875, 0.3400000035762786865234375, length(offset)));
    float3 _853 = shift;
    float2 _855 = _853.xz + (drift - (radial * fast::min(0.0, dot(drift, radial) + roomInward)));
    shift.x = _855.x;
    shift.z = _855.y;
    float _862 = normal.z;
    float _864 = normal.x;
    float3 _868 = normal;
    float2 _870 = _868.xz + (float2(_862, -_864) * angle);
    normal.x = _870.x;
    normal.z = _870.y;
    normal.y += (dot(normal.xz, shift.xz) / fast::max(drop, 0.180000007152557373046875));
    return (hang + shift) + float3(offset.x, 0.0, offset.y);
}

static inline __attribute__((always_inline))
float3 freeDrape(thread const float4& rest, thread const DrapePose& pose, thread const float& hip, thread const float2& radial, constant Draw& _175)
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
    float3 _1218 = shift;
    float3 _1225 = shift;
    float2 _1227 = _1225.xz * fast::max(0.2800000011920928955078125, 1.0 - (slack / fast::max(length(_1218.xz), 0.02500000037252902984619140625)));
    shift.x = _1227.x;
    shift.z = _1227.y;
    float front = smoothstep(-0.0199999995529651641845703125, 0.119999997317790985107421875, -offset.z);
    float lift = ((0.02700000070035457611083984375 * smoothstep(0.039999999105930328369140625, 0.25, span)) + (0.0240000002086162567138671875 * thigh)) * front;
    shift.y = ((fast::clamp(shift.y, -0.0199999995529651641845703125, 0.119999997317790985107421875) * 0.4699999988079071044921875) + (0.0199999995529651641845703125 * smoothstep(0.100000001490116119384765625, 0.4000000059604644775390625, length(shift.xz)))) + lift;
    float swing = fast::max(_175.joints[10][1].z, _175.joints[18][1].z);
    float travel = fast::max(swing, -fast::min(_175.joints[11][1].z, _175.joints[19][1].z));
    float lead = front * smoothstep(-0.23999999463558197021484375, 0.01200000010430812835693359375, (_175.joints[18][1].z - _175.joints[10][1].z) * rest.x);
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
    float3 _1410 = shift;
    float2 _1421 = mix(_1410.yz, arc, float2(kick * smoothstep(-0.02999999932944774627685546875, 0.699999988079071044921875, radial.y)));
    shift.y = _1421.x;
    shift.z = _1421.y;
    return (hang + shift) + offset;
}

static inline __attribute__((always_inline))
float3 skirtLap(thread const float4& rest, thread float3& point, thread const float& hip, thread const float& knee, thread const float& seat, thread float3& normal, constant Draw& _175)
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
    float settle = fast::max(0.0, fast::min(_175.joints[10][1].y, _175.joints[18][1].y) - 0.20000000298023223876953125);
    point.z = mix(point.z, (((-0.3300000131130218505859375) * hip) + (0.3400000035762786865234375 * rest.z)) + (0.519999980926513671875 * settle), (0.85000002384185791015625 * back) * smoothstep(0.1500000059604644775390625, 0.430000007152557373046875, drop));
    point.y -= (((0.20999999344348907470703125 * back) * lap) * (1.0 - seat));
    float top = smoothstep(0.039999999105930328369140625, 0.14000000059604644775390625, -rest.z) * lap;
    float peak = fast::clamp((abs(point.x) - 0.11699999868869781494140625) / 0.12999999523162841796875, -1.0, 1.0);
    point.y += (top * (0.007000000216066837310791015625 - ((0.017999999225139617919921875 * peak) * peak)));
    normal.x += ((((top * 0.2599999904632568359375) * peak) * side) * normal.y);
    return point;
}

static inline __attribute__((always_inline))
void drape(thread const float4& rest, thread float4& point, thread float3& n, constant Draw& _175, constant Placement& _813, thread float2& vertexTexCoord, thread float3& vertexNormal)
{
    float hip = -vertexTexCoord.x;
    float knee = abs(vertexTexCoord.y);
    float lift = fast::min(_175.joints[10][1].z, _175.joints[18][1].z);
    float _1454;
    if (vertexTexCoord.y < 0.0)
    {
        _1454 = smoothstep(0.64999997615814208984375, 0.9700000286102294921875, lift);
    }
    else
    {
        _1454 = smoothstep(0.37999999523162841796875, 0.790000021457672119140625, lift);
    }
    float seat = _1454;
    if ((vertexTexCoord.y < 0.0) && (seat > 0.0))
    {
        float4 param = rest;
        float3 param_1 = point.xyz;
        float param_2 = hip;
        float param_3 = seat;
        float3 _1482 = skirtCrease(param, param_1, param_2, param_3);
        point.x = _1482.x;
        point.y = _1482.y;
        point.z = _1482.z;
    }
    float support = smoothstep(-0.0199999995529651641845703125, 0.180000007152557373046875, hip - rest.y);
    if (support <= 0.0)
    {
        return;
    }
    float bend = 1.0 - smoothstep(knee - 0.10999999940395355224609375, knee + 0.0900000035762786865234375, rest.y);
    float4x4 _1514 = _175.joints[10] * (1.0 - bend);
    float4x4 _1518 = _175.joints[11] * bend;
    float4x4 left = float4x4(_1514[0] + _1518[0], _1514[1] + _1518[1], _1514[2] + _1518[2], _1514[3] + _1518[3]);
    float4x4 _1537 = _175.joints[18] * (1.0 - bend);
    float4x4 _1541 = _175.joints[19] * bend;
    float4x4 right = float4x4(_1537[0] + _1541[0], _1537[1] + _1541[1], _1537[2] + _1541[2], _1537[3] + _1541[3]);
    float2 radial = float2(rest.x * 0.64999997615814208984375, rest.z + 0.0240000002086162567138671875);
    radial /= float2(fast::max(length(radial), 9.9999997473787516355514526367188e-05));
    float3 normal = vertexNormal;
    float4 param_4 = rest;
    float4x4 param_5 = left;
    float4x4 param_6 = right;
    float param_7 = hip;
    DrapePose pose = drapePose(param_4, param_5, param_6, param_7, _175);
    float3 _1588;
    if (vertexTexCoord.y < 0.0)
    {
        float4 param_8 = rest;
        DrapePose param_9 = pose;
        float param_10 = hip;
        float2 param_11 = radial;
        float3 param_12 = normal;
        float3 _1601 = skirtDrape(param_8, param_9, param_10, param_11, param_12, _175, _813);
        normal = param_12;
        _1588 = _1601;
    }
    else
    {
        float4 param_13 = rest;
        DrapePose param_14 = pose;
        float param_15 = hip;
        float2 param_16 = radial;
        _1588 = freeDrape(param_13, param_14, param_15, param_16, _175);
    }
    float3 target = _1588;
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
        float4x4 _1731 = float4x4(left[0] + right[0], left[1] + right[1], left[2] + right[2], left[3] + right[3]);
        float3 outward = float3x3(_1731[0].xyz, _1731[1].xyz, _1731[2].xyz) * float3(radial.x, 0.0, radial.y);
        float side = (dot(b - a, outward) / fast::max(length(outward), 9.9999997473787516355514526367188e-05)) + (rest.x * 0.4000000059604644775390625);
        float share = smoothstep(-0.12999999523162841796875, 0.12999999523162841796875, side);
        target = mix(target, mix(a, b, float3(share)), float3(seat));
        float lap = smoothstep(0.1500000059604644775390625, 0.2389999926090240478515625, depth) * fast::max(0.0, (rest.y - hip) + 0.4600000083446502685546875);
        float3 _1791 = target;
        float2 _1793 = _1791.yz - (float2(0.09700000286102294921875, 0.60000002384185791015625) * (seat * lap));
        target.y = _1793.x;
        target.z = _1793.y;
        normal = mix(normal, mix(float3x3(left[0].xyz, left[1].xyz, left[2].xyz) * vertexNormal, float3x3(right[0].xyz, right[1].xyz, right[2].xyz) * vertexNormal, float3(share)), float3(seat));
    }
    float4 _1825 = point;
    float3 _1830 = mix(_1825.xyz, target, float3(support));
    point.x = _1830.x;
    point.y = _1830.y;
    point.z = _1830.z;
    if ((vertexTexCoord.y < 0.0) && (seat > 0.0))
    {
        float4 _1845 = point;
        float4 param_17 = rest;
        float3 param_18 = point.xyz;
        float param_19 = hip;
        float param_20 = knee;
        float param_21 = seat;
        float3 param_22 = normal;
        float3 _1860 = skirtLap(param_17, param_18, param_19, param_20, param_21, param_22, _175);
        normal = param_22;
        float3 _1864 = mix(_1845.xyz, _1860, float3(seat));
        point.x = _1864.x;
        point.y = _1864.y;
        point.z = _1864.z;
    }
    n = mix(n, normal, float3(support));
}

static inline __attribute__((always_inline))
float4 clipPosition(thread float4& p, constant Frame& _87)
{
    if (_87.pass == 1)
    {
        p.z = (p.z + p.w) * 0.5;
    }
    return p;
}

static inline __attribute__((always_inline))
float mirrorDistance(thread const float& height, constant Frame& _87)
{
    bool _112 = _87.pass == 0;
    bool _122;
    if (_112)
    {
        _122 = _87.reflectionPlane.y < 0.0;
    }
    else
    {
        _122 = _112;
    }
    float _123;
    if (_122)
    {
        _123 = height - _87.reflectionPlane.x;
    }
    else
    {
        _123 = 1.0;
    }
    return _123;
}

vertex rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _87 [[buffer(0)]], constant Placement& _813 [[buffer(1)]], constant Draw& _175 [[buffer(2)]])
{
    rpc_main_out out = {};
    float4 point = float4(in.vertexPosition, 1.0);
    float3 n = in.vertexNormal;
    out.fiber = float3(0.0);
    out.tint = in.vertexColor;
    if (_813.surface != 0)
    {
        float4 _1925 = point;
        float3 _1927 = _1925.xyz + ((((in.deltaA.xyz * _175.blend.x) + (in.deltaB.xyz * _175.blend.y)) + (in.deltaC.xyz * _175.blend.z)) + (in.deltaD.xyz * _175.blend.w));
        point.x = _1927.x;
        point.y = _1927.y;
        point.z = _1927.z;
        n += ((((in.normalA * _175.blend.x) + (in.normalB * _175.blend.y)) + (in.normalC * _175.blend.z)) + (in.normalD * _175.blend.w));
        bool _1962 = _813.surface == 6;
        bool _1969;
        if (_1962)
        {
            _1969 = _813.detail.w == 3.0;
        }
        else
        {
            _1969 = _1962;
        }
        if (_1969)
        {
            float2 lash = in.vertexTexCoord;
            if (in.vertexPosition.x < 0.0)
            {
                lash += float2(0.004350000061094760894775390625, -0.27011001110076904296875);
            }
            float x = lash.x - 0.36000001430511474609375;
            float tip = 1.0 - smoothstep(0.0350000001490116119384765625, 0.1550000011920928955078125, lash.y - ((1.12999999523162841796875 * x) * x));
            float4 _2015 = point;
            float3 _2017 = _2015.xyz + (float3(0.00120000005699694156646728515625 * sign(in.vertexPosition.x), mix(0.0024999999441206455230712890625, -0.00150000001303851604461669921875, _175.blend.x), -0.001599999959580600261688232421875) * tip);
            point.x = _2017.x;
            point.y = _2017.y;
            point.z = _2017.z;
        }
        int4 bone = int4(in.vertexBoneIndices);
        float4x4 _2039 = _175.joints[bone.x] * in.vertexBoneWeights.x;
        float4x4 _2046 = _175.joints[bone.y] * in.vertexBoneWeights.y;
        float4x4 _2059 = float4x4(_2039[0] + _2046[0], _2039[1] + _2046[1], _2039[2] + _2046[2], _2039[3] + _2046[3]);
        float4x4 _2066 = _175.joints[bone.z] * in.vertexBoneWeights.z;
        float4x4 _2079 = float4x4(_2059[0] + _2066[0], _2059[1] + _2066[1], _2059[2] + _2066[2], _2059[3] + _2066[3]);
        float4x4 _2086 = _175.joints[bone.w] * in.vertexBoneWeights.w;
        float4x4 pose = float4x4(_2079[0] + _2086[0], _2079[1] + _2086[1], _2079[2] + _2086[2], _2079[3] + _2086[3]);
        float4 original = point;
        point = pose * point;
        n = float3x3(pose[0].xyz, pose[1].xyz, pose[2].xyz) * n;
        bool _2118 = _813.surface == 15;
        bool _2125;
        if (_2118)
        {
            _2125 = in.vertexTexCoord.x < (-0.75);
        }
        else
        {
            _2125 = _2118;
        }
        if (_2125)
        {
            float4 param = original;
            float4 param_1 = point;
            float3 param_2 = n;
            drape(param, param_1, param_2, _175, _813, in.vertexTexCoord, in.vertexNormal);
            point = param_1;
            n = param_2;
        }
        bool _2139 = _813.surface == 2;
        bool _2147;
        if (!_2139)
        {
            _2147 = _813.surface == 8;
        }
        else
        {
            _2147 = _2139;
        }
        if (_2147)
        {
            out.fiber = (float3x3(_813.matModel[0].xyz, _813.matModel[1].xyz, _813.matModel[2].xyz) * float3x3(pose[0].xyz, pose[1].xyz, pose[2].xyz)) * ((in.vertexColor.xyz * 2.0) - float3(1.0));
            out.tint.w = fast::min(1.0, length((in.vertexColor.xyz * 2.0) - float3(1.0)));
        }
    }
    out.rest = in.vertexPosition;
    out.offset = float3((_813.matModel * point).xyz);
    out.normal = float3x3(_813.matModel[0].xyz, _813.matModel[1].xyz, _813.matModel[2].xyz) * n;
    out.uv = in.vertexTexCoord;
    out.secondary = in.vertexTexCoord2;
    float4 param_3 = _87.viewProjection * float4(out.offset, 1.0);
    float4 _2226 = clipPosition(param_3, _87);
    out.gl_Position = _2226;
    float param_4 = (out.offset.y + _87.origin[1u]) - 0.02500000037252902984619140625;
    out.gl_ClipDistance[0] = mirrorDistance(param_4, _87);
    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
    return out;
}
