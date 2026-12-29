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
void fastenJacket(thread float4& point, thread float3& n, thread float4x4& pose, thread const int4& bone, constant Draw& _187, constant Placement& _825, thread float2& vertexTexCoord, thread float4& vertexColor, thread float4& vertexBoneWeights)
{
    float progress = abs(_825.detail.x);
    float top = abs(_825.detail.y) - 1.0;
    float bottom = abs(_825.detail.z);
    float span = top - bottom;
    float neck = mix(0.300000011920928955078125, 0.07500000298023223876953125, smoothstep(0.02999999932944774627685546875, 0.2199999988079071044921875, span));
    float pull = 0.319999992847442626953125 * abs(point.y - top);
    float amount = smoothstep(pull, 1.0, progress);
    if (_825.detail.z < 0.0)
    {
        float slider = mix(bottom, top + 0.07999999821186065673828125, progress);
        amount = smoothstep(0.0, 0.1599999964237213134765625, progress) * (1.0 - smoothstep(slider - 0.07999999821186065673828125, slider + 0.0949999988079071044921875, point.y));
    }
    amount *= (1.0 - smoothstep(top, top + neck, point.y));
    if (_825.detail.x < 0.0)
    {
        float hem = smoothstep(bottom - 0.079000003635883331298828125, bottom - 0.01200000010430812835693359375, point.y);
        float plain = point.z + (0.07999999821186065673828125 * vertexColor.x);
        point.z = mix(point.z, plain, hem * smoothstep(0.0500000007450580596923828125, 0.819999992847442626953125, amount));
        return;
    }
    amount *= smoothstep(bottom - 0.11900000274181365966796875, bottom, point.y);
    float2 shift = vertexTexCoord * amount;
    if (_825.detail.y < 0.0)
    {
        float tilt = ((point.y - bottom) / span) - 0.5;
        shift.x += (((0.06599999964237213134765625 * tilt) * amount) * smoothstep(0.0, 0.048000000417232513427734375, abs(vertexTexCoord.x)));
    }
    float4 _2077 = point;
    float2 _2079 = _2077.xz + shift;
    point.x = _2079.x;
    point.z = _2079.y;
    n.x -= ((4.0 * shift.x) * n.z);
    bool _2098 = point.y < 1.12999999523162841796875;
    bool _2105;
    if (_2098)
    {
        _2105 = abs(point.x) < 0.07999999821186065673828125;
    }
    else
    {
        _2105 = _2098;
    }
    bool _2113;
    if (_2105)
    {
        _2113 = abs(shift.x) > 0.001000000047497451305389404296875;
    }
    else
    {
        _2113 = _2105;
    }
    if (_2113)
    {
        float seam = amount * (1.0 - smoothstep(0.017999999225139617919921875, 0.07999999821186065673828125, abs(point.x)));
        float4 legs = float4(bone == int4(10)) - float4(bone == int4(18));
        float4x4 _2161 = float4x4(_187.joints[18][0] - _187.joints[10][0], _187.joints[18][1] - _187.joints[10][1], _187.joints[18][2] - _187.joints[10][2], _187.joints[18][3] - _187.joints[10][3]) * ((0.5 * seam) * dot(legs, vertexBoneWeights));
        pose = float4x4(pose[0] + _2161[0], pose[1] + _2161[1], pose[2] + _2161[2], pose[3] + _2161[3]);
    }
}

static inline __attribute__((always_inline))
float skirtKneeLift(thread const float& drop, constant Draw& _187)
{
    float slope = fast::min(_187.joints[10][1].y, _187.joints[18][1].y);
    return fast::max(0.0, 0.119999997317790985107421875 - slope) * fast::max(0.0, 0.25 - drop);
}

static inline __attribute__((always_inline))
float3 skirtCrease(thread const float4& rest, thread float3& point, thread const float& hip, thread const float& seat, constant Draw& _187)
{
    float width = length(float2(0.819999992847442626953125 * rest.x, rest.z));
    float belly = smoothstep(0.13500000536441802978515625, 0.2599999904632568359375, width);
    float front = smoothstep(-0.0199999995529651641845703125, 0.180000007152557373046875, -rest.z) * (1.0 - smoothstep(0.0579999983310699462890625, 0.115000002086162567138671875, hip - rest.y));
    float centre = smoothstep(0.0900000035762786865234375, 0.20999999344348907470703125, fast::max(-point.z, 0.2750000059604644775390625 - abs(rest.x)));
    float param = 0.0;
    float lift = fast::max(0.0, (((hip + 0.125) + (0.056000001728534698486328125 * belly)) + (skirtKneeLift(param, _187) * centre)) - point.y);
    point.y += (((seat * front) * lift) * 0.87999999523162841796875);
    point.y -= (((seat * 0.01200000010430812835693359375) * smoothstep(0.0, 0.0500000007450580596923828125, rest.z)) * smoothstep(0.0, 0.039999999105930328369140625, hip - rest.y));
    return point;
}

static inline __attribute__((always_inline))
DrapePose drapePose(thread const float4& rest, thread const float4x4& left, thread const float4x4& right, thread const float& hip, constant Draw& _187)
{
    float drop = hip - rest.y;
    float halfWidth = hip * 0.115000002086162567138671875;
    DrapePose pose;
    pose.left = (left * float4(-halfWidth, rest.y, -0.0240000002086162567138671875, 1.0)).xyz + float3(halfWidth, 0.0, 0.0);
    pose.right = (right * float4(halfWidth, rest.y, -0.0240000002086162567138671875, 1.0)).xyz - float3(halfWidth, 0.0, 0.0);
    pose.hang = (_187.joints[0] * float4(0.0, hip, -0.0240000002086162567138671875, 1.0)).xyz - float3(0.0, drop, 0.0);
    float2 l = (_187.joints[12] * float4((-0.20000000298023223876953125) * hip, 0.0, 0.0439999997615814208984375, 1.0)).yz;
    float2 r = (_187.joints[20] * float4(0.20000000298023223876953125 * hip, 0.0, 0.0439999997615814208984375, 1.0)).yz;
    pose.heelSide = smoothstep(-0.07999999821186065673828125, 0.07999999821186065673828125, ((r.x + r.y) - l.x) - l.y);
    pose.heel = mix(l, r, float2(pose.heelSide)) - pose.hang.yz;
    return pose;
}

static inline __attribute__((always_inline))
float2 skirtHeel(thread const float2& shift, thread const DrapePose& pose, thread const float2& offset, thread const float& back, thread const float& drop, constant Draw& _187)
{
    bool _252 = back <= 0.0;
    bool _260;
    if (!_252)
    {
        _260 = pose.heel.y <= 0.180000007152557373046875;
    }
    else
    {
        _260 = _252;
    }
    if (_260)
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
    float hinge = mix(_187.joints[10][1].z - _187.joints[11][1].z, _187.joints[18][1].z - _187.joints[19][1].z, pose.heelSide);
    float loose = smoothstep(0.17000000178813934326171875, 0.4600000083446502685546875, hinge) * (1.0 - smoothstep(-0.310000002384185791015625, -0.085000000894069671630859375, heel.x));
    float kick = (smoothstep(0.180000007152557373046875, 0.4199999868869781494140625, heel.y) * smoothstep(0.0199999995529651641845703125, 0.439999997615814208984375, drop)) * (1.0 - (0.62999999523162841796875 * loose));
    float side = mix(-offset.x, offset.x, pose.heelSide);
    return mix(shift, arc, float2((kick * smoothstep(0.0, 0.7799999713897705078125, back)) * smoothstep(-0.310000002384185791015625, 0.02999999932944774627685546875, side)));
}

static inline __attribute__((always_inline))
float3 skirtDrape(thread const float4& rest, thread const DrapePose& pose, thread const float& hip, thread const float2& radial, thread float3& normal, constant Draw& _187, constant Placement& _825)
{
    float drop = hip - rest.y;
    float3 hang = pose.hang;
    float3 a = pose.left - hang;
    float3 b = pose.right - hang;
    float2 offset = rest.xz + float2(0.0, 0.0240000002086162567138671875);
    float below = fast::max(0.0, drop - (0.430000007152557373046875 * hip));
    float release = smoothstep(0.0, 0.1599999964237213134765625, below) * smoothstep(0.0, 0.829999983310699462890625, -radial.y);
    a.z += (((release * below) * fast::min(0.0, _187.joints[11][1].z)) * 0.62000000476837158203125);
    b.z += (((release * below) * fast::min(0.0, _187.joints[19][1].z)) * 0.62000000476837158203125);
    float span = length((b - a).xz);
    float turn = dot((b - a).xz, radial) + (0.519999980926513671875 * rest.x);
    float width = 0.064999997615814208984375 + (0.689999997615814208984375 * span);
    float3 shift = mix(a, b, float3(smoothstep(-width, width, turn)));
    float swing = abs(_187.joints[10][1].z - _187.joints[18][1].z);
    float reach = fast::max(_187.joints[10][1].z, _187.joints[18][1].z);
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
    float splay = fast::max(_187.joints[11][1].x, -_187.joints[19][1].x);
    float pivot = fast::max(fast::max(abs(_187.joints[10][0].z), abs(_187.joints[18][0].z)), 0.12999999523162841796875 + (1.60000002384185791015625 * splay));
    float turnOut = smoothstep(0.04500000178813934326171875, 0.2199999988079071044921875, pivot);
    float room = (0.0040000001899898052215576171875 + (0.01899999938905239105224609375 * smoothstep(0.319999992847442626953125, 0.5299999713897705078125, drop))) + (0.0350000001490116119384765625 * turnOut);
    float edge = fast::clamp(rest.x / 0.1599999964237213134765625, -1.0, 1.0);
    float outward = fast::max(0.0, mix(-a.x, b.x, 0.5 + (0.5 * edge)));
    float brace = fast::max(turnOut, smoothstep(0.039999999105930328369140625, 0.3300000131130218505859375, fast::min(_187.joints[10][1].z, _187.joints[18][1].z)));
    float rear = smoothstep(-0.0199999995529651641845703125, 0.0949999988079071044921875, rest.z);
    shift.z += (rear * (((0.0240000002086162567138671875 * turnOut) - (0.5099999904632568359375 * fast::min(0.0, shift.z))) - ((0.20000000298023223876953125 * (1.0 - thigh)) * fast::max(0.0, shift.z - 0.0900000035762786865234375))));
    float2 param = shift.yz;
    DrapePose param_1 = pose;
    float2 param_2 = offset;
    float param_3 = radial.y;
    float param_4 = drop;
    float2 _795 = skirtHeel(param, param_1, param_2, param_3, param_4, _187);
    shift.y = _795.x;
    shift.z = _795.y;
    offset.x += (((room + ((0.008000000379979610443115234375 + (0.01899999938905239105224609375 * brace)) * stride)) + (0.579999983310699462890625 * outward)) * edge);
    float free = fast::max(0.0, drop - 0.078000001609325408935546875);
    float angle = _825.detail.z * free;
    float2 drift = (_825.detail.xy * free) + (float2(offset.y, -offset.x) * angle);
    float roomInward = 0.0030000000260770320892333984375 + (0.0170000009238719940185546875 * smoothstep(0.21600000560283660888671875, 0.3400000035762786865234375, length(offset)));
    float3 _865 = shift;
    float2 _867 = _865.xz + (drift - (radial * fast::min(0.0, dot(drift, radial) + roomInward)));
    shift.x = _867.x;
    shift.z = _867.y;
    float _874 = normal.z;
    float _876 = normal.x;
    float3 _880 = normal;
    float2 _882 = _880.xz + (float2(_874, -_876) * angle);
    normal.x = _882.x;
    normal.z = _882.y;
    normal.y += (dot(normal.xz, shift.xz) / fast::max(drop, 0.180000007152557373046875));
    return (hang + shift) + float3(offset.x, 0.0, offset.y);
}

static inline __attribute__((always_inline))
float3 freeDrape(thread const float4& rest, thread const DrapePose& pose, thread const float& hip, thread const float2& radial, constant Draw& _187)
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
    float3 _1280 = shift;
    float3 _1287 = shift;
    float2 _1289 = _1287.xz * fast::max(0.2800000011920928955078125, 1.0 - (slack / fast::max(length(_1280.xz), 0.02500000037252902984619140625)));
    shift.x = _1289.x;
    shift.z = _1289.y;
    float front = smoothstep(-0.0199999995529651641845703125, 0.119999997317790985107421875, -offset.z);
    float lift = ((0.02700000070035457611083984375 * smoothstep(0.039999999105930328369140625, 0.25, span)) + (0.0240000002086162567138671875 * thigh)) * front;
    shift.y = ((fast::clamp(shift.y, -0.0199999995529651641845703125, 0.119999997317790985107421875) * 0.4699999988079071044921875) + (0.0199999995529651641845703125 * smoothstep(0.100000001490116119384765625, 0.4000000059604644775390625, length(shift.xz)))) + lift;
    float swing = fast::max(_187.joints[10][1].z, _187.joints[18][1].z);
    float travel = fast::max(swing, -fast::min(_187.joints[11][1].z, _187.joints[19][1].z));
    float lead = front * smoothstep(-0.23999999463558197021484375, 0.01200000010430812835693359375, (_187.joints[18][1].z - _187.joints[10][1].z) * rest.x);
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
    float3 _1472 = shift;
    float2 _1483 = mix(_1472.yz, arc, float2(kick * smoothstep(-0.02999999932944774627685546875, 0.699999988079071044921875, radial.y)));
    shift.y = _1483.x;
    shift.z = _1483.y;
    return (hang + shift) + offset;
}

static inline __attribute__((always_inline))
float3 skirtLap(thread const float4& rest, thread float3& point, thread const float& hip, thread const float& knee, thread const float& seat, thread float3& normal, constant Draw& _187)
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
    float settle = fast::max(0.0, fast::min(_187.joints[10][1].y, _187.joints[18][1].y) - 0.20000000298023223876953125);
    point.z = mix(point.z, (((-0.2800000011920928955078125) * hip) + (0.3400000035762786865234375 * rest.z)) + (0.519999980926513671875 * settle), (0.85000002384185791015625 * back) * smoothstep(0.1500000059604644775390625, 0.430000007152557373046875, drop));
    point.y -= (((0.20999999344348907470703125 * back) * lap) * (1.0 - seat));
    float top = smoothstep(0.039999999105930328369140625, 0.14000000059604644775390625, -rest.z) * lap;
    float peak = fast::clamp((abs(point.x) - 0.11699999868869781494140625) / 0.12999999523162841796875, -1.0, 1.0);
    float ridge = smoothstep(0.1550000011920928955078125, 0.194999992847442626953125, (-rest.z) - (0.2599999904632568359375 * abs(rest.x)));
    float param = drop;
    point.y += (top * ((0.007000000216066837310791015625 - ((0.017999999225139617919921875 * peak) * peak)) + (skirtKneeLift(param, _187) * ridge)));
    normal.x += ((((top * 0.2599999904632568359375) * peak) * side) * normal.y);
    return point;
}

static inline __attribute__((always_inline))
void drape(thread const float4& rest, thread float4& point, thread float3& n, constant Draw& _187, constant Placement& _825, thread float2& vertexTexCoord, thread float3& vertexNormal)
{
    float hip = -vertexTexCoord.x;
    float knee = abs(vertexTexCoord.y);
    float lift = fast::min(_187.joints[10][1].z, _187.joints[18][1].z);
    float _1516;
    if (vertexTexCoord.y < 0.0)
    {
        _1516 = smoothstep(0.64999997615814208984375, 0.9700000286102294921875, lift);
    }
    else
    {
        _1516 = smoothstep(0.37999999523162841796875, 0.790000021457672119140625, lift);
    }
    float seat = _1516;
    if ((vertexTexCoord.y < 0.0) && (seat > 0.0))
    {
        float4 param = rest;
        float3 param_1 = point.xyz;
        float param_2 = hip;
        float param_3 = seat;
        float3 _1544 = skirtCrease(param, param_1, param_2, param_3, _187);
        point.x = _1544.x;
        point.y = _1544.y;
        point.z = _1544.z;
    }
    float support = smoothstep(-0.0199999995529651641845703125, 0.180000007152557373046875, hip - rest.y);
    if (support <= 0.0)
    {
        return;
    }
    float bend = 1.0 - smoothstep(knee - 0.10999999940395355224609375, knee + 0.0900000035762786865234375, rest.y);
    float4x4 _1576 = _187.joints[10] * (1.0 - bend);
    float4x4 _1580 = _187.joints[11] * bend;
    float4x4 left = float4x4(_1576[0] + _1580[0], _1576[1] + _1580[1], _1576[2] + _1580[2], _1576[3] + _1580[3]);
    float4x4 _1599 = _187.joints[18] * (1.0 - bend);
    float4x4 _1603 = _187.joints[19] * bend;
    float4x4 right = float4x4(_1599[0] + _1603[0], _1599[1] + _1603[1], _1599[2] + _1603[2], _1599[3] + _1603[3]);
    float2 radial = float2(rest.x * 0.64999997615814208984375, rest.z + 0.0240000002086162567138671875);
    radial /= float2(fast::max(length(radial), 9.9999997473787516355514526367188e-05));
    float3 normal = vertexNormal;
    float4 param_4 = rest;
    float4x4 param_5 = left;
    float4x4 param_6 = right;
    float param_7 = hip;
    DrapePose pose = drapePose(param_4, param_5, param_6, param_7, _187);
    float3 _1650;
    if (vertexTexCoord.y < 0.0)
    {
        float4 param_8 = rest;
        DrapePose param_9 = pose;
        float param_10 = hip;
        float2 param_11 = radial;
        float3 param_12 = normal;
        float3 _1663 = skirtDrape(param_8, param_9, param_10, param_11, param_12, _187, _825);
        normal = param_12;
        _1650 = _1663;
    }
    else
    {
        float4 param_13 = rest;
        DrapePose param_14 = pose;
        float param_15 = hip;
        float2 param_16 = radial;
        _1650 = freeDrape(param_13, param_14, param_15, param_16, _187);
    }
    float3 target = _1650;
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
        float4x4 _1793 = float4x4(left[0] + right[0], left[1] + right[1], left[2] + right[2], left[3] + right[3]);
        float3 outward = float3x3(_1793[0].xyz, _1793[1].xyz, _1793[2].xyz) * float3(radial.x, 0.0, radial.y);
        float side = (dot(b - a, outward) / fast::max(length(outward), 9.9999997473787516355514526367188e-05)) + (rest.x * 0.4000000059604644775390625);
        float share = smoothstep(-0.12999999523162841796875, 0.12999999523162841796875, side);
        target = mix(target, mix(a, b, float3(share)), float3(seat));
        float lap = smoothstep(0.1500000059604644775390625, 0.2389999926090240478515625, depth) * fast::max(0.0, (rest.y - hip) + 0.4600000083446502685546875);
        float3 _1853 = target;
        float2 _1855 = _1853.yz - (float2(0.09700000286102294921875, 0.60000002384185791015625) * (seat * lap));
        target.y = _1855.x;
        target.z = _1855.y;
        normal = mix(normal, mix(float3x3(left[0].xyz, left[1].xyz, left[2].xyz) * vertexNormal, float3x3(right[0].xyz, right[1].xyz, right[2].xyz) * vertexNormal, float3(share)), float3(seat));
    }
    float4 _1887 = point;
    float3 _1892 = mix(_1887.xyz, target, float3(support));
    point.x = _1892.x;
    point.y = _1892.y;
    point.z = _1892.z;
    if ((vertexTexCoord.y < 0.0) && (seat > 0.0))
    {
        float4 _1907 = point;
        float4 param_17 = rest;
        float3 param_18 = point.xyz;
        float param_19 = hip;
        float param_20 = knee;
        float param_21 = seat;
        float3 param_22 = normal;
        float3 _1922 = skirtLap(param_17, param_18, param_19, param_20, param_21, param_22, _187);
        normal = param_22;
        float3 _1926 = mix(_1907.xyz, _1922, float3(seat));
        point.x = _1926.x;
        point.y = _1926.y;
        point.z = _1926.z;
    }
    n = mix(n, normal, float3(support));
}

static inline __attribute__((always_inline))
float4 clipPosition(thread float4& p, constant Frame& _99)
{
    if (_99.pass == 1)
    {
        p.z = (p.z + p.w) * 0.5;
    }
    return p;
}

static inline __attribute__((always_inline))
float mirrorDistance(thread const float& height, constant Frame& _99)
{
    bool _124 = _99.pass == 0;
    bool _134;
    if (_124)
    {
        _134 = _99.reflectionPlane.y < 0.0;
    }
    else
    {
        _134 = _124;
    }
    float _135;
    if (_134)
    {
        _135 = height - _99.reflectionPlane.x;
    }
    else
    {
        _135 = 1.0;
    }
    return _135;
}

vertex rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _99 [[buffer(0)]], constant Placement& _825 [[buffer(1)]], constant Draw& _187 [[buffer(2)]])
{
    rpc_main_out out = {};
    float4 point = float4(in.vertexPosition, 1.0);
    float3 n = in.vertexNormal;
    out.fiber = float3(0.0);
    out.tint = in.vertexColor;
    if (_825.surface != 0)
    {
        float4 _2223 = point;
        float3 _2225 = _2223.xyz + ((((in.deltaA.xyz * _187.blend.x) + (in.deltaB.xyz * _187.blend.y)) + (in.deltaC.xyz * _187.blend.z)) + (in.deltaD.xyz * _187.blend.w));
        point.x = _2225.x;
        point.y = _2225.y;
        point.z = _2225.z;
        n += ((((in.normalA * _187.blend.x) + (in.normalB * _187.blend.y)) + (in.normalC * _187.blend.z)) + (in.normalD * _187.blend.w));
        bool _2260 = _825.surface == 6;
        bool _2267;
        if (_2260)
        {
            _2267 = _825.detail.w == 3.0;
        }
        else
        {
            _2267 = _2260;
        }
        if (_2267)
        {
            float2 lash = in.vertexTexCoord;
            if (in.vertexPosition.x < 0.0)
            {
                lash += float2(0.004350000061094760894775390625, -0.27011001110076904296875);
            }
            float x = lash.x - 0.36000001430511474609375;
            float tip = 1.0 - smoothstep(0.0350000001490116119384765625, 0.1550000011920928955078125, lash.y - ((1.12999999523162841796875 * x) * x));
            float4 _2311 = point;
            float3 _2313 = _2311.xyz + (float3(0.00120000005699694156646728515625 * sign(in.vertexPosition.x), mix(0.0024999999441206455230712890625, -0.00150000001303851604461669921875, _187.blend.x), -0.001599999959580600261688232421875) * tip);
            point.x = _2313.x;
            point.y = _2313.y;
            point.z = _2313.z;
        }
        int4 bone = int4(in.vertexBoneIndices);
        float4x4 _2332 = _187.joints[bone.x] * in.vertexBoneWeights.x;
        float4x4 _2339 = _187.joints[bone.y] * in.vertexBoneWeights.y;
        float4x4 _2352 = float4x4(_2332[0] + _2339[0], _2332[1] + _2339[1], _2332[2] + _2339[2], _2332[3] + _2339[3]);
        float4x4 _2359 = _187.joints[bone.z] * in.vertexBoneWeights.z;
        float4x4 _2372 = float4x4(_2352[0] + _2359[0], _2352[1] + _2359[1], _2352[2] + _2359[2], _2352[3] + _2359[3]);
        float4x4 _2379 = _187.joints[bone.w] * in.vertexBoneWeights.w;
        float4x4 pose = float4x4(_2372[0] + _2379[0], _2372[1] + _2379[1], _2372[2] + _2379[2], _2372[3] + _2379[3]);
        bool _2396 = _825.surface == 15;
        bool _2403;
        if (_2396)
        {
            _2403 = abs(_825.detail.y) > 1.0;
        }
        else
        {
            _2403 = _2396;
        }
        if (_2403)
        {
            float4 param = point;
            float3 param_1 = n;
            float4x4 param_2 = pose;
            int4 param_3 = bone;
            fastenJacket(param, param_1, param_2, param_3, _187, _825, in.vertexTexCoord, in.vertexColor, in.vertexBoneWeights);
            point = param;
            n = param_1;
            pose = param_2;
        }
        float4 original = point;
        point = pose * point;
        n = float3x3(pose[0].xyz, pose[1].xyz, pose[2].xyz) * n;
        bool _2435 = _825.surface == 15;
        bool _2442;
        if (_2435)
        {
            _2442 = in.vertexTexCoord.x < (-0.75);
        }
        else
        {
            _2442 = _2435;
        }
        if (_2442)
        {
            float4 param_4 = original;
            float4 param_5 = point;
            float3 param_6 = n;
            drape(param_4, param_5, param_6, _187, _825, in.vertexTexCoord, in.vertexNormal);
            point = param_5;
            n = param_6;
        }
        bool _2456 = _825.surface == 2;
        bool _2464;
        if (!_2456)
        {
            _2464 = _825.surface == 8;
        }
        else
        {
            _2464 = _2456;
        }
        if (_2464)
        {
            out.fiber = (float3x3(_825.matModel[0].xyz, _825.matModel[1].xyz, _825.matModel[2].xyz) * float3x3(pose[0].xyz, pose[1].xyz, pose[2].xyz)) * ((in.vertexColor.xyz * 2.0) - float3(1.0));
            out.tint.w = fast::min(1.0, length((in.vertexColor.xyz * 2.0) - float3(1.0)));
        }
    }
    out.rest = in.vertexPosition;
    out.offset = float3((_825.matModel * point).xyz);
    out.normal = float3x3(_825.matModel[0].xyz, _825.matModel[1].xyz, _825.matModel[2].xyz) * n;
    out.uv = in.vertexTexCoord;
    out.secondary = in.vertexTexCoord2;
    float4 param_7 = _99.viewProjection * float4(out.offset, 1.0);
    float4 _2543 = clipPosition(param_7, _99);
    out.gl_Position = _2543;
    float param_8 = (out.offset.y + _99.origin[1u]) - 0.02500000037252902984619140625;
    out.gl_ClipDistance[0] = mirrorDistance(param_8, _99);
    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
    return out;
}
