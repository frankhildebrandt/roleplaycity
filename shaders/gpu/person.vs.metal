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
    float2 tip;
    float heelSide;
    float _floor;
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
    float4 trodden[2];
    float4 wakes;
};

struct Placement
{
    packed_float3 fabricMotion;
    int surface;
    float4 detail;
    float4x4 matModel;
    float4x4 formerModel;
};

struct Draw
{
    float4 blend;
    float4x4 joints[56];
};

struct Former
{
    float4 formerBlend;
    float4x4 formerJoints[56];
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
    float3 former [[user(locn8)]];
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
float fastenJacket(thread float4& point, thread float3& n, thread float4x4& pose, thread const int4& bone, thread float4& vertexColor, constant Placement& _244, constant Draw& _356, thread float2& vertexTexCoord, thread float4& vertexBoneWeights)
{
    float progress = abs(_244.detail.x);
    float top = abs(_244.detail.y) - 1.0;
    float bottom = abs(_244.detail.z);
    float span = top - bottom;
    float neck = mix(0.300000011920928955078125, 0.07500000298023223876953125, smoothstep(0.02999999932944774627685546875, 0.2199999988079071044921875, span));
    float pull = 0.319999992847442626953125 * abs(point.y - top);
    float amount = smoothstep(pull, 1.0, progress);
    if (_244.detail.z < 0.0)
    {
        float slider = mix(bottom, top + 0.07999999821186065673828125, progress);
        amount = smoothstep(0.0, 0.1599999964237213134765625, progress) * (1.0 - smoothstep(slider - 0.07999999821186065673828125, slider + 0.0949999988079071044921875, point.y));
    }
    amount *= (1.0 - smoothstep(top, top + neck, point.y));
    if (_244.detail.x < 0.0)
    {
        float hem = smoothstep(bottom - 0.079000003635883331298828125, bottom - 0.01200000010430812835693359375, point.y);
        float plain = point.z + (0.07999999821186065673828125 * vertexColor.x);
        point.z = mix(point.z, plain, hem * smoothstep(0.0500000007450580596923828125, 0.819999992847442626953125, amount));
        return 0.0;
    }
    amount *= smoothstep(bottom - 0.11900000274181365966796875, bottom, point.y);
    float2 shift = vertexTexCoord * amount;
    if (_244.detail.y < 0.0)
    {
        float tilt = ((point.y - bottom) / span) - 0.5;
        shift.x += (((0.06599999964237213134765625 * tilt) * amount) * smoothstep(0.0, 0.048000000417232513427734375, abs(vertexTexCoord.x)));
    }
    float4 _2216 = point;
    float2 _2218 = _2216.xz + shift;
    point.x = _2218.x;
    point.z = _2218.y;
    n.x -= ((4.0 * shift.x) * n.z);
    bool _2237 = point.y < 1.12999999523162841796875;
    bool _2244;
    if (_2237)
    {
        _2244 = abs(point.x) < 0.07999999821186065673828125;
    }
    else
    {
        _2244 = _2237;
    }
    bool _2252;
    if (_2244)
    {
        _2252 = abs(shift.x) > 0.001000000047497451305389404296875;
    }
    else
    {
        _2252 = _2244;
    }
    if (_2252)
    {
        float seam = amount * (1.0 - smoothstep(0.017999999225139617919921875, 0.07999999821186065673828125, abs(point.x)));
        float4 legs = float4(bone == int4(10)) - float4(bone == int4(18));
        float4x4 _2300 = float4x4(_356.joints[18][0] - _356.joints[10][0], _356.joints[18][1] - _356.joints[10][1], _356.joints[18][2] - _356.joints[10][2], _356.joints[18][3] - _356.joints[10][3]) * ((0.5 * seam) * dot(legs, vertexBoneWeights));
        pose = float4x4(pose[0] + _2300[0], pose[1] + _2300[1], pose[2] + _2300[2], pose[3] + _2300[3]);
    }
    float placket = (1.0 - smoothstep(0.017999999225139617919921875, 0.100000001490116119384765625, abs(point.x))) * smoothstep(0.001000000047497451305389404296875, 0.02500000037252902984619140625, abs(shift.x));
    return amount * placket;
}

static inline __attribute__((always_inline))
float skirtKneeLift(thread const float& drop, constant Draw& _356)
{
    float slope = fast::min(_356.joints[10][1].y, _356.joints[18][1].y);
    return fast::max(0.0, 0.119999997317790985107421875 - slope) * fast::max(0.0, 0.25 - drop);
}

static inline __attribute__((always_inline))
float3 skirtCrease(thread const float4& rest, thread float3& point, thread const float& hip, thread const float& seat, constant Draw& _356)
{
    float width = length(float2(0.819999992847442626953125 * rest.x, rest.z));
    float belly = smoothstep(0.13500000536441802978515625, 0.2599999904632568359375, width);
    float front = smoothstep(-0.0199999995529651641845703125, 0.180000007152557373046875, -rest.z) * (1.0 - smoothstep(0.0579999983310699462890625, 0.115000002086162567138671875, hip - rest.y));
    float centre = smoothstep(0.0900000035762786865234375, 0.20999999344348907470703125, fast::max(-point.z, 0.2750000059604644775390625 - abs(rest.x)));
    float param = 0.0;
    float lift = fast::max(0.0, (((hip + 0.11900000274181365966796875) + (0.0540000014007091522216796875 * belly)) + (skirtKneeLift(param, _356) * centre)) - point.y);
    point.y += (((seat * front) * lift) * 0.87999999523162841796875);
    point.y -= (((seat * 0.01200000010430812835693359375) * smoothstep(0.0, 0.0500000007450580596923828125, rest.z)) * smoothstep(0.0, 0.039999999105930328369140625, hip - rest.y));
    return point;
}

static inline __attribute__((always_inline))
DrapePose drapePose(thread const float4& rest, thread const float4x4& left, thread const float4x4& right, thread const float& hip, constant Placement& _244, constant Draw& _356)
{
    float drop = hip - rest.y;
    float halfWidth = hip * 0.115000002086162567138671875;
    DrapePose pose;
    pose.left = (left * float4(-halfWidth, rest.y, -0.0240000002086162567138671875, 1.0)).xyz + float3(halfWidth, 0.0, 0.0);
    pose.right = (right * float4(halfWidth, rest.y, -0.0240000002086162567138671875, 1.0)).xyz - float3(halfWidth, 0.0, 0.0);
    pose.hang = (_356.joints[0] * float4(0.0, hip, -0.0240000002086162567138671875, 1.0)).xyz - float3(0.0, drop, 0.0);
    float4 l = float4((-0.20000000298023223876953125) * hip, 0.0, 0.0439999997615814208984375, 1.0);
    float4 r = float4(0.20000000298023223876953125 * hip, 0.0, 0.0439999997615814208984375, 1.0);
    float lift = fract(_244.detail.w);
    float4 heel = float4(0.0, -lift, (-0.25) * lift, 0.0);
    float2 leftTip = (_356.joints[12] * (l + heel)).yz;
    float2 rightTip = (_356.joints[20] * (r + heel)).yz;
    l = _356.joints[12] * l;
    r = _356.joints[20] * r;
    pose._floor = fast::min(leftTip.x, rightTip.x) + 0.00999999977648258209228515625;
    pose.heelSide = smoothstep(-0.07999999821186065673828125, 0.07999999821186065673828125, ((r.y + r.z) - l.y) - l.z);
    pose.heel = mix(l, r, float4(pose.heelSide)).yz - pose.hang.yz;
    pose.tip = mix(leftTip, rightTip, float2(pose.heelSide)) - pose.hang.yz;
    return pose;
}

static inline __attribute__((always_inline))
float skirtSole(thread const float2& shift, thread const float2& tip, thread const float& drop, thread const float& depth, constant Placement& _244)
{
    float above = shift.x - tip.x;
    float share = fast::clamp((drop - shift.x) / fast::max(0.039999999105930328369140625, drop - tip.x), 0.0, 1.0);
    float room = (0.061999998986721038818359375 + (0.64999997615814208984375 * fract(_244.detail.w))) * (1.0 - smoothstep(0.0, 0.100000001490116119384765625, above));
    return smoothstep(-0.5, -0.300000011920928955078125, above) * fast::max(0.0, ((((share * share) * tip.y) + room) - shift.y) - depth);
}

static inline __attribute__((always_inline))
float2 skirtHeel(thread float2& shift, thread const DrapePose& pose, thread const float2& offset, thread const float& back, thread const float& drop, constant Placement& _244, constant Draw& _356, thread float2& vertexTexCoord)
{
    if (back <= 0.0)
    {
        return shift;
    }
    float kneeDrop = vertexTexCoord.y - vertexTexCoord.x;
    float contact = smoothstep(kneeDrop - 0.104999996721744537353515625, kneeDrop + 0.054999999701976776123046875, drop);
    float2 heel = pose.heel;
    float2 path = float2(heel.x - drop, fast::max(0.0350000001490116119384765625, (heel.y - 0.0430000014603137969970703125) - (fast::max(0.0, offset.y - 0.12999999523162841796875) * 0.64999997615814208984375)));
    float lengthToHeel = fast::max(0.039999999105930328369140625, length(path));
    float fold = fast::max(0.07999999821186065673828125, lengthToHeel - (0.86000001430511474609375 * fast::max(0.0, offset.y - 0.13500000536441802978515625)));
    float curve = fast::max(0.0, 0.14000000059604644775390625 - abs(drop - fold));
    float2 slope = float2(1.0, 0.0) + (path / float2(lengthToHeel));
    float2 arc = slope * (fast::clamp(drop, 0.0, fold) - ((1.82000005245208740234375 * curve) * curve));
    arc += ((float2(slope.y, -slope.x) * fast::min(0.063000001013278961181640625, offset.y)) * smoothstep(0.0599999986588954925537109375, 0.300000011920928955078125, drop));
    arc.x *= mix(0.540000021457672119140625, 1.0, smoothstep(0.0, 0.064999997615814208984375, fract(_244.detail.w)));
    float hinge = mix(_356.joints[10][1].z - _356.joints[11][1].z, _356.joints[18][1].z - _356.joints[19][1].z, pose.heelSide);
    float loose = smoothstep(0.17000000178813934326171875, 0.4600000083446502685546875, hinge) * (1.0 - smoothstep(-0.310000002384185791015625, -0.085000000894069671630859375, heel.x));
    float kick = (smoothstep(0.180000007152557373046875, 0.4199999868869781494140625, heel.y) * smoothstep(0.0199999995529651641845703125, 0.439999997615814208984375, drop)) * (1.0 - (0.62999999523162841796875 * loose));
    float side = mix(-offset.x, offset.x, pose.heelSide);
    float reach = smoothstep(0.0, 0.7799999713897705078125, back) * smoothstep(-0.310000002384185791015625, 0.02999999932944774627685546875, side);
    shift = mix(shift, arc, float2((kick * reach) * contact));
    float shoe = 1.0 - smoothstep(0.039999999105930328369140625, 0.14000000059604644775390625, shift.x - fast::max(heel.x, pose.tip.x));
    float2 param = shift;
    float2 param_1 = pose.tip;
    float param_2 = drop;
    float param_3 = offset.y;
    shift.y += ((fast::max(contact, shoe) * reach) * skirtSole(param, param_1, param_2, param_3, _244));
    return shift;
}

static inline __attribute__((always_inline))
float3 skirtDrape(thread const float4& rest, thread const DrapePose& pose, thread const float& hip, thread const float2& radial, thread float3& normal, constant Placement& _244, constant Draw& _356, thread float2& vertexTexCoord)
{
    float drop = hip - rest.y;
    float3 hang = pose.hang;
    float3 a = pose.left - hang;
    float3 b = pose.right - hang;
    float2 offset = rest.xz + float2(0.0, 0.0240000002086162567138671875);
    float below = fast::max(0.0, drop - (0.430000007152557373046875 * hip));
    float release = smoothstep(0.0, 0.1599999964237213134765625, below) * smoothstep(0.0, 0.829999983310699462890625, -radial.y);
    a.z += (((release * below) * fast::min(0.0, _356.joints[11][1].z)) * 0.519999980926513671875);
    b.z += (((release * below) * fast::min(0.0, _356.joints[19][1].z)) * 0.519999980926513671875);
    float span = length((b - a).xz);
    float turn = dot((b - a).xz, radial) + (0.519999980926513671875 * rest.x);
    float width = 0.064999997615814208984375 + (0.689999997615814208984375 * span);
    float3 shift = mix(a, b, float3(smoothstep(-width, width, turn)));
    float swing = abs(_356.joints[10][1].z - _356.joints[18][1].z);
    float reach = fast::max(_356.joints[10][1].z, _356.joints[18][1].z);
    float travel = fast::max(span, fast::max(0.300000011920928955078125 * swing, 0.4799999892711639404296875 * fast::max(0.0, reach - 0.14000000059604644775390625)));
    float stride = smoothstep(0.0599999986588954925537109375, 0.3499999940395355224609375, travel);
    float thigh = 1.0 - smoothstep(0.2599999904632568359375, 0.5, drop);
    shift.x = mix(shift.x, 0.5 * (a.x + b.x), smoothstep(-0.0199999995529651641845703125, 0.0199999995529651641845703125, a.x - b.x));
    float clearance = 0.02899999916553497314453125 * (1.0 - (0.87000000476837158203125 * stride));
    float slack = (clearance + fast::max(0.0, length(offset) - (0.2109999954700469970703125 + ((0.0430000014603137969970703125 * thigh) * stride)))) * smoothstep(0.1599999964237213134765625, 0.4199999868869781494140625, drop);
    float tension = (stride * smoothstep(0.07999999821186065673828125, 0.23000000417232513427734375, drop)) * thigh;
    slack += (tension * fast::clamp(abs(offset.y) - 0.115000002086162567138671875, 0.0, 0.0599999986588954925537109375));
    shift.z *= fast::max(0.300000011920928955078125, 1.0 - (slack / fast::max(abs(shift.z), 0.02500000037252902984619140625)));
    float front = smoothstep(-0.0199999995529651641845703125, 0.119999997317790985107421875, -offset.y);
    float lift = front * smoothstep(0.070000000298023223876953125, 0.25, travel);
    float back = smoothstep(0.0, 0.100000001490116119384765625, offset.y);
    shift.y = fast::clamp(shift.y, -0.014999999664723873138427734375, 0.14000000059604644775390625 + (0.039999999105930328369140625 * back)) * ((0.5299999713897705078125 + (0.2700000107288360595703125 * front)) + (0.4699999988079071044921875 * back));
    shift.y += (lift * (0.00999999977648258209228515625 + (0.02899999916553497314453125 * thigh)));
    shift.z -= ((0.032999999821186065673828125 * lift) * thigh);
    shift.z += ((0.03599999845027923583984375 * stride) * smoothstep(0.0, 0.07999999821186065673828125, rest.z));
    shift.y -= ((((0.02300000004470348358154296875 * stride) * radial.x) * radial.x) * smoothstep(0.119999997317790985107421875, 0.319999992847442626953125, drop));
    shift.y += (((0.064000003039836883544921875 * front) * smoothstep(0.449999988079071044921875, 0.87000000476837158203125, reach)) * (1.0 - smoothstep(0.10999999940395355224609375, 0.23999999463558197021484375, drop)));
    float splay = fast::max(_356.joints[11][1].x, -_356.joints[19][1].x);
    float pivot = fast::max(fast::max(abs(_356.joints[10][0].z), abs(_356.joints[18][0].z)), 0.12999999523162841796875 + (1.60000002384185791015625 * splay));
    float turnOut = smoothstep(0.04500000178813934326171875, 0.2199999988079071044921875, pivot);
    float room = (0.0040000001899898052215576171875 + (0.01899999938905239105224609375 * smoothstep(0.319999992847442626953125, 0.5299999713897705078125, drop))) + ((0.0350000001490116119384765625 - (0.02099999971687793731689453125 * thigh)) * turnOut);
    float edge = fast::clamp(rest.x / 0.1599999964237213134765625, -1.0, 1.0);
    float outward = fast::max(0.0, mix(-a.x, b.x, 0.5 + (0.5 * edge)));
    float brace = fast::max(turnOut, smoothstep(0.039999999105930328369140625, 0.3300000131130218505859375, fast::min(_356.joints[10][1].z, _356.joints[18][1].z)));
    float rear = smoothstep(-0.0199999995529651641845703125, 0.0949999988079071044921875, rest.z);
    shift.z += (rear * (((0.0240000002086162567138671875 * turnOut) - (0.5099999904632568359375 * fast::min(0.0, shift.z))) - ((0.07999999821186065673828125 * (1.0 - thigh)) * fast::max(0.0, shift.z - 0.0900000035762786865234375))));
    float2 param = shift.yz;
    DrapePose param_1 = pose;
    float2 param_2 = offset;
    float param_3 = radial.y;
    float param_4 = drop;
    float2 _1146 = skirtHeel(param, param_1, param_2, param_3, param_4, _244, _356, vertexTexCoord);
    shift.y = _1146.x;
    shift.z = _1146.y;
    offset.x += (((room + ((0.008000000379979610443115234375 + (0.01899999938905239105224609375 * brace)) * stride)) + (0.579999983310699462890625 * outward)) * edge);
    float free = fast::max(0.0, drop - 0.078000001609325408935546875);
    float angle = _244.fabricMotion[2u] * free;
    float2 drift = (float2(_244.fabricMotion[0], _244.fabricMotion[1]) * free) + (float2(offset.y, -offset.x) * angle);
    float roomInward = 0.0030000000260770320892333984375 + (0.0170000009238719940185546875 * smoothstep(0.21600000560283660888671875, 0.3400000035762786865234375, length(offset)));
    float3 _1214 = shift;
    float2 _1216 = _1214.xz + (drift - (radial * fast::min(0.0, dot(drift, radial) + roomInward)));
    shift.x = _1216.x;
    shift.z = _1216.y;
    float _1223 = normal.z;
    float _1225 = normal.x;
    float3 _1229 = normal;
    float2 _1231 = _1229.xz + (float2(_1223, -_1225) * angle);
    normal.x = _1231.x;
    normal.z = _1231.y;
    normal.y += (dot(normal.xz, shift.xz) / fast::max(drop, 0.180000007152557373046875));
    return (hang + shift) + float3(offset.x, 0.0, offset.y);
}

static inline __attribute__((always_inline))
float lapEdge(thread const float& drop, thread const float& thigh, thread float2& vertexTexCoord2)
{
    float reach = -vertexTexCoord2.y;
    if (reach <= 0.0)
    {
        return 0.0;
    }
    return smoothstep(0.449999988079071044921875 * reach, reach, drop) * (1.0 - smoothstep(0.62000000476837158203125, 0.87999999523162841796875, reach / thigh));
}

static inline __attribute__((always_inline))
float skirtSlack(thread const float3& rest, thread const float& drop, thread const float& hip)
{
    float loose = smoothstep(0.1369999945163726806640625, 0.23700000345706939697265625, ((-rest.z) - 0.0240000002086162567138671875) + (0.20000000298023223876953125 * abs(rest.x)));
    float thigh = smoothstep(0.125, 0.25, drop) * (1.0 - smoothstep(0.2899999916553497314453125, 0.4050000011920928955078125, drop));
    float side = smoothstep(0.1599999964237213134765625, 0.254000008106231689453125, abs(rest.x));
    float middle = 1.0 - smoothstep(0.0, 0.115000002086162567138671875, abs(rest.x));
    float ridge = smoothstep(0.894999980926513671875, 0.980000019073486328125, hip);
    return (loose * thigh) * (((0.01400000043213367462158203125 + (0.02300000004470348358154296875 * middle)) + (0.02700000070035457611083984375 * side)) - (ridge * 0.017999999225139617919921875));
}

static inline __attribute__((always_inline))
float3 skirtLap(thread const float4& rest, thread float3& point, thread const float& hip, thread const float& knee, thread const float& seat, thread const float& edge, thread float3& normal, constant Draw& _356)
{
    float drop = hip - rest.y;
    float bend = smoothstep(0.2199999988079071044921875, 0.430000007152557373046875, drop);
    float side = fast::clamp(rest.x / 0.17000000178813934326171875, -1.0, 1.0);
    float loose = smoothstep(0.20999999344348907470703125, 0.37999999523162841796875, abs(rest.x));
    float lap = smoothstep(0.0, 0.1599999964237213134765625, drop) * smoothstep(-0.1500000059604644775390625, 0.119999997317790985107421875, rest.y - knee);
    point.x += (side * ((bend * (0.0489999987185001373291015625 - (0.070000000298023223876953125 * loose))) - (((0.0489999987185001373291015625 * loose) * lap) * smoothstep(0.100000001490116119384765625, 0.23999999463558197021484375, drop))));
    float back = smoothstep(-0.00999999977648258209228515625, 0.119999997317790985107421875, rest.z);
    float under = (((hip - 0.11900000274181365966796875) - (0.23999999463558197021484375 * rest.z)) - (0.090999998152256011962890625 * drop)) - (fast::max(0.0, (knee - rest.y) - 0.0599999986588954925537109375) * 0.87999999523162841796875);
    point.y = mix(point.y, under, (0.87999999523162841796875 * back) * smoothstep(0.0, 0.100000001490116119384765625, drop));
    float settle = fast::max(0.0, fast::min(_356.joints[10][1].y, _356.joints[18][1].y) - 0.20000000298023223876953125);
    point.z = mix(point.z, (((-0.2800000011920928955078125) * hip) + (0.3400000035762786865234375 * rest.z)) + (0.519999980926513671875 * settle), (0.85000002384185791015625 * back) * smoothstep(0.1500000059604644775390625, 0.430000007152557373046875, drop));
    point.y -= (((0.20999999344348907470703125 * back) * lap) * (1.0 - seat));
    float top = smoothstep(0.039999999105930328369140625, 0.14000000059604644775390625, -rest.z) * lap;
    float peak = fast::clamp((abs(point.x) - 0.11699999868869781494140625) / 0.12999999523162841796875, -1.0, 1.0);
    float ridge = smoothstep(0.1550000011920928955078125, 0.194999992847442626953125, (-rest.z) - (0.2599999904632568359375 * abs(rest.x)));
    float fall = 0.017999999225139617919921875 + (0.02500000037252902984619140625 * edge);
    float param = drop;
    point.y += (top * ((0.007000000216066837310791015625 - ((fall * peak) * peak)) + (skirtKneeLift(param, _356) * ridge)));
    float3 param_1 = rest.xyz;
    float param_2 = drop;
    float param_3 = hip;
    point.y -= skirtSlack(param_1, param_2, param_3);
    normal.x += ((((top * (0.2599999904632568359375 + (0.38999998569488525390625 * edge))) * peak) * side) * normal.y);
    return point;
}

static inline __attribute__((always_inline))
void drape(thread const float4& rest, thread float4& point, thread float3& n, constant Placement& _244, constant Draw& _356, thread float2& vertexTexCoord, thread float2& vertexTexCoord2, thread float3& vertexNormal)
{
    float hip = -vertexTexCoord.x;
    float knee = -vertexTexCoord.y;
    float lift = fast::min(_356.joints[10][1].z, _356.joints[18][1].z);
    float seat = smoothstep(0.300000011920928955078125, 0.9700000286102294921875, lift);
    if (seat > 0.0)
    {
        float4 param = rest;
        float3 param_1 = point.xyz;
        float param_2 = hip;
        float param_3 = seat;
        float3 _1677 = skirtCrease(param, param_1, param_2, param_3, _356);
        point.x = _1677.x;
        point.y = _1677.y;
        point.z = _1677.z;
    }
    float support = smoothstep(-0.0199999995529651641845703125, 0.180000007152557373046875, hip - rest.y);
    if (support <= 0.0)
    {
        return;
    }
    float bend = 1.0 - smoothstep(knee - 0.10999999940395355224609375, knee + 0.0900000035762786865234375, rest.y);
    float4x4 _1709 = _356.joints[10] * (1.0 - bend);
    float4x4 _1713 = _356.joints[11] * bend;
    float4x4 left = float4x4(_1709[0] + _1713[0], _1709[1] + _1713[1], _1709[2] + _1713[2], _1709[3] + _1713[3]);
    float4x4 _1732 = _356.joints[18] * (1.0 - bend);
    float4x4 _1736 = _356.joints[19] * bend;
    float4x4 right = float4x4(_1732[0] + _1736[0], _1732[1] + _1736[1], _1732[2] + _1736[2], _1732[3] + _1736[3]);
    float2 radial = float2(rest.x * 0.64999997615814208984375, rest.z + 0.0240000002086162567138671875);
    radial /= float2(fast::max(length(radial), 9.9999997473787516355514526367188e-05));
    float3 normal = vertexNormal;
    float4 param_4 = rest;
    float4x4 param_5 = left;
    float4x4 param_6 = right;
    float param_7 = hip;
    DrapePose pose = drapePose(param_4, param_5, param_6, param_7, _244, _356);
    float4 param_8 = rest;
    DrapePose param_9 = pose;
    float param_10 = hip;
    float2 param_11 = radial;
    float3 param_12 = normal;
    float3 _1789 = skirtDrape(param_8, param_9, param_10, param_11, param_12, _244, _356, vertexTexCoord);
    normal = param_12;
    float3 target = _1789;
    float edge = 0.0;
    if (seat > 0.0)
    {
        float4 panel = rest;
        float param_13 = hip - rest.y;
        float param_14 = hip - knee;
        edge = lapEdge(param_13, param_14, vertexTexCoord2);
        float thigh = smoothstep(0.0599999986588954925537109375, 0.20999999344348907470703125, hip - rest.y) * smoothstep(knee - 0.070000000298023223876953125, knee + 0.07999999821186065673828125, rest.y);
        float depth = (-panel.z) - 0.0240000002086162567138671875;
        float front = 0.108000002801418304443359375 + (0.04500000178813934326171875 * smoothstep(0.14000000059604644775390625, 0.300000011920928955078125, abs(rest.x)));
        front += (mix(0.04500000178813934326171875, 0.017999999225139617919921875, smoothstep(0.87999999523162841796875, 0.97500002384185791015625, hip)) * smoothstep(0.14300000667572021484375, 0.217999994754791259765625, depth));
        panel.z += (thigh * ((fast::max(depth - front, 0.0) * 0.86000001430511474609375) - (fast::max((-depth) - 0.119999997317790985107421875, 0.0) * 0.819999992847442626953125)));
        float outside = smoothstep(0.100000001490116119384765625, 0.20000000298023223876953125, abs(rest.x));
        panel.x *= (1.0 + (((0.070000000298023223876953125 + (0.0900000035762786865234375 * outside)) * thigh) * (1.0 - edge)));
        float train = smoothstep(0.0199999995529651641845703125, 0.189999997615814208984375, panel.z) * smoothstep(0.0, 0.189999997615814208984375, knee - rest.y);
        panel.z -= (train * 0.07999999821186065673828125);
        float3 a = (left * panel).xyz;
        float3 b = (right * panel).xyz;
        float4x4 _1923 = float4x4(left[0] + right[0], left[1] + right[1], left[2] + right[2], left[3] + right[3]);
        float3 outward = float3x3(_1923[0].xyz, _1923[1].xyz, _1923[2].xyz) * float3(radial.x, 0.0, radial.y);
        float side = (dot(b - a, outward) / fast::max(length(outward), 9.9999997473787516355514526367188e-05)) + (rest.x * 0.4000000059604644775390625);
        float share = smoothstep(-0.12999999523162841796875, 0.12999999523162841796875, side);
        target = mix(target, mix(a, b, float3(share)), float3(seat));
        float lap = smoothstep(0.1500000059604644775390625, 0.2389999926090240478515625, depth) * fast::max(0.0, (rest.y - hip) + 0.4600000083446502685546875);
        lap = fast::max(lap, (edge * 0.10999999940395355224609375) * smoothstep(0.0599999986588954925537109375, 0.1599999964237213134765625, depth));
        float3 _1990 = target;
        float2 _1992 = _1990.yz - (float2(0.09700000286102294921875, 0.60000002384185791015625) * (seat * lap));
        target.y = _1992.x;
        target.z = _1992.y;
        normal = mix(normal, mix(float3x3(left[0].xyz, left[1].xyz, left[2].xyz) * vertexNormal, float3x3(right[0].xyz, right[1].xyz, right[2].xyz) * vertexNormal, float3(share)), float3(seat));
    }
    float4 _2024 = point;
    float3 _2029 = mix(_2024.xyz, target, float3(support));
    point.x = _2029.x;
    point.y = _2029.y;
    point.z = _2029.z;
    if (seat > 0.0)
    {
        float4 _2040 = point;
        float4 param_15 = rest;
        float3 param_16 = point.xyz;
        float param_17 = hip;
        float param_18 = knee;
        float param_19 = seat;
        float param_20 = edge;
        float3 param_21 = normal;
        float3 _2057 = skirtLap(param_15, param_16, param_17, param_18, param_19, param_20, param_21, _356);
        normal = param_21;
        float3 _2061 = mix(_2040.xyz, _2057, float3(seat));
        point.x = _2061.x;
        point.y = _2061.y;
        point.z = _2061.z;
    }
    point.y = fast::max(point.y, pose._floor);
    n = mix(n, normal, float3(support));
}

static inline __attribute__((always_inline))
void hangEdge(thread float3& point, thread float3& n, thread const float3x3& pose, thread const float& freedom, thread float4& vertexColor, constant Placement& _244)
{
    float3 drop = ((vertexColor.xyz * 255.0) - float3(128.0, 0.0, 128.0)) * float3(0.00025000001187436282634735107421875, -0.00025000001187436282634735107421875, 0.00025000001187436282634735107421875);
    float3 carried = pose * drop;
    float span = length(drop);
    float3 down = -fast::normalize(float3(_244.matModel[0].y, _244.matModel[1].y, _244.matModel[2].y));
    float2 lag = float2(_244.fabricMotion[0], _244.fabricMotion[1]) + (float2(point.z, -point.x) * _244.fabricMotion[2u]);
    float3 fall = down + (float3(lag.x, 0.0, lag.y) * 6.0);
    float3 settle = (fall * (span / fast::max(0.00999999977648258209228515625, length(fall)))) - carried;
    settle *= (freedom * fast::min(1.0, (1.2000000476837158203125 * span) / fast::max(9.9999997473787516355514526367188e-05, length(settle))));
    point += settle;
    n -= (carried * (dot(n, settle) / (0.125 * span)));
}

static inline __attribute__((always_inline))
float3 formerPosition(thread float3& rested, thread const float3& folded, thread const int4& bone, constant Placement& _244, constant Draw& _356, thread float4& vertexBoneWeights, constant Former& _2353, thread float4& deltaA, thread float4& deltaB, thread float4& deltaC, thread float4& deltaD)
{
    if (_244.surface == 0)
    {
        return float3((_244.formerModel * float4(rested, 1.0)).xyz);
    }
    float4 shape = _2353.formerBlend - _356.blend;
    rested += ((((deltaA.xyz * shape.x) + (deltaB.xyz * shape.y)) + (deltaC.xyz * shape.z)) + (deltaD.xyz * shape.w));
    float4x4 _2396 = _2353.formerJoints[bone.x] * vertexBoneWeights.x;
    float4x4 _2403 = _2353.formerJoints[bone.y] * vertexBoneWeights.y;
    float4x4 _2416 = float4x4(_2396[0] + _2403[0], _2396[1] + _2403[1], _2396[2] + _2403[2], _2396[3] + _2403[3]);
    float4x4 _2423 = _2353.formerJoints[bone.z] * vertexBoneWeights.z;
    float4x4 _2436 = float4x4(_2416[0] + _2423[0], _2416[1] + _2423[1], _2416[2] + _2423[2], _2416[3] + _2423[3]);
    float4x4 _2443 = _2353.formerJoints[bone.w] * vertexBoneWeights.w;
    float4x4 pose = float4x4(_2436[0] + _2443[0], _2436[1] + _2443[1], _2436[2] + _2443[2], _2436[3] + _2443[3]);
    return float3((_244.formerModel * float4(float3((pose * float4(rested, 1.0)).xyz) + folded, 1.0)).xyz);
}

static inline __attribute__((always_inline))
float4 clipPosition(thread float4& p, constant Frame& _135)
{
    if (_135.pass == 1)
    {
        p.z = (p.z + p.w) * 0.5;
    }
    return p;
}

static inline __attribute__((always_inline))
float mirrorDistance(thread const float3& point, constant Frame& _135)
{
    bool _169 = _135.pass != 0;
    bool _179;
    if (!_169)
    {
        _179 = _135.reflectionPlane.y >= 0.0;
    }
    else
    {
        _179 = _169;
    }
    if (_179)
    {
        return 1.0;
    }
    if (any(_135.glass[0].xy != float2(0.0)))
    {
        return (dot(point.xz, _135.glass[0].xy) - _135.glass[0].z) - 0.0040000001899898052215576171875;
    }
    return ((point.y + _135.origin[1u]) - 0.02500000037252902984619140625) - _135.reflectionPlane.x;
}

vertex rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _135 [[buffer(0)]], constant Placement& _244 [[buffer(1)]], constant Former& _2353 [[buffer(2)]], constant Draw& _356 [[buffer(3)]])
{
    rpc_main_out out = {};
    float4 weather = _135.weatherHere;
    float thunder = _135.storm.w;
    float4 point = float4(in.vertexPosition, 1.0);
    float3 n = in.vertexNormal;
    out.fiber = float3(0.0);
    out.tint = in.vertexColor;
    float3 rested = in.vertexPosition;
    float3 folded = float3(0.0);
    if (_244.surface != 0)
    {
        float4 _2529 = point;
        float3 _2531 = _2529.xyz + ((((in.deltaA.xyz * _356.blend.x) + (in.deltaB.xyz * _356.blend.y)) + (in.deltaC.xyz * _356.blend.z)) + (in.deltaD.xyz * _356.blend.w));
        point.x = _2531.x;
        point.y = _2531.y;
        point.z = _2531.z;
        n += ((((in.normalA * _356.blend.x) + (in.normalB * _356.blend.y)) + (in.normalC * _356.blend.z)) + (in.normalD * _356.blend.w));
        bool _2565 = _244.surface == 6;
        bool _2572;
        if (_2565)
        {
            _2572 = _244.detail.w == 3.0;
        }
        else
        {
            _2572 = _2565;
        }
        if (_2572)
        {
            float2 lash = in.vertexTexCoord;
            if (in.vertexPosition.x < 0.0)
            {
                lash += float2(0.004350000061094760894775390625, -0.27011001110076904296875);
            }
            float x = lash.x - 0.36000001430511474609375;
            float tip = 1.0 - smoothstep(0.0350000001490116119384765625, 0.1550000011920928955078125, lash.y - ((1.12999999523162841796875 * x) * x));
            float4 _2616 = point;
            float3 _2618 = _2616.xyz + (float3(0.00120000005699694156646728515625 * sign(in.vertexPosition.x), mix(0.0024999999441206455230712890625, -0.00150000001303851604461669921875, _356.blend.x), -0.001599999959580600261688232421875) * tip);
            point.x = _2618.x;
            point.y = _2618.y;
            point.z = _2618.z;
        }
        int4 bone = int4(in.vertexBoneIndices);
        float4x4 _2636 = _356.joints[bone.x] * in.vertexBoneWeights.x;
        float4x4 _2643 = _356.joints[bone.y] * in.vertexBoneWeights.y;
        float4x4 _2656 = float4x4(_2636[0] + _2643[0], _2636[1] + _2643[1], _2636[2] + _2643[2], _2636[3] + _2643[3]);
        float4x4 _2663 = _356.joints[bone.z] * in.vertexBoneWeights.z;
        float4x4 _2676 = float4x4(_2656[0] + _2663[0], _2656[1] + _2663[1], _2656[2] + _2663[2], _2656[3] + _2663[3]);
        float4x4 _2683 = _356.joints[bone.w] * in.vertexBoneWeights.w;
        float4x4 pose = float4x4(_2676[0] + _2683[0], _2676[1] + _2683[1], _2676[2] + _2683[2], _2676[3] + _2683[3]);
        float4x4 plain = pose;
        float grip = 0.0;
        bool _2703 = _244.surface == 15;
        bool _2710;
        if (_2703)
        {
            _2710 = abs(_244.detail.y) > 1.0;
        }
        else
        {
            _2710 = _2703;
        }
        if (_2710)
        {
            float4 param = point;
            float3 param_1 = n;
            float4x4 param_2 = pose;
            int4 param_3 = bone;
            float _2721 = fastenJacket(param, param_1, param_2, param_3, in.vertexColor, _244, _356, in.vertexTexCoord, in.vertexBoneWeights);
            point = param;
            n = param_1;
            pose = param_2;
            grip = _2721;
        }
        float4 original = point;
        rested = point.xyz;
        point = pose * point;
        n = float3x3(pose[0].xyz, pose[1].xyz, pose[2].xyz) * n;
        bool _2744 = _244.surface == 15;
        bool _2751;
        if (_2744)
        {
            _2751 = in.vertexTexCoord.x < (-0.75);
        }
        else
        {
            _2751 = _2744;
        }
        if (_2751)
        {
            float4 param_4 = original;
            float4 param_5 = point;
            float3 param_6 = n;
            drape(param_4, param_5, param_6, _244, _356, in.vertexTexCoord, in.vertexTexCoord2, in.vertexNormal);
            point = param_5;
            n = param_6;
        }
        bool _2765 = _244.surface == 15;
        bool _2772;
        if (!_2765)
        {
            _2772 = _244.surface == 4;
        }
        else
        {
            _2772 = _2765;
        }
        bool _2778;
        if (_2772)
        {
            _2778 = in.vertexColor.y > 0.0;
        }
        else
        {
            _2778 = _2772;
        }
        bool _2784;
        if (_2778)
        {
            _2784 = in.vertexColor.y < 1.0;
        }
        else
        {
            _2784 = _2778;
        }
        if (_2784)
        {
            float3 param_7 = point.xyz;
            float3 param_8 = n;
            float3x3 param_9 = float3x3(pose[0].xyz, pose[1].xyz, pose[2].xyz);
            float param_10 = 1.0 - grip;
            hangEdge(param_7, param_8, param_9, param_10, in.vertexColor, _244);
            point.x = param_7.x;
            point.y = param_7.y;
            point.z = param_7.z;
            n = param_8;
        }
        folded = point.xyz - float3((plain * original).xyz);
        bool _2825 = _244.surface == 2;
        bool _2833;
        if (!_2825)
        {
            _2833 = _244.surface == 8;
        }
        else
        {
            _2833 = _2825;
        }
        if (_2833)
        {
            out.fiber = (float3x3(_244.matModel[0].xyz, _244.matModel[1].xyz, _244.matModel[2].xyz) * float3x3(pose[0].xyz, pose[1].xyz, pose[2].xyz)) * ((in.vertexColor.xyz * 2.0) - float3(1.0));
            out.tint.w = fast::min(1.0, length((in.vertexColor.xyz * 2.0) - float3(1.0)));
        }
    }
    out.rest = in.vertexPosition;
    out.offset = float3((_244.matModel * point).xyz);
    out.normal = float3x3(_244.matModel[0].xyz, _244.matModel[1].xyz, _244.matModel[2].xyz) * n;
    float3 _2898;
    if (_135.tracking > 0.0)
    {
        float3 param_11 = rested;
        float3 param_12 = folded;
        int4 param_13 = int4(in.vertexBoneIndices);
        float3 _2908 = formerPosition(param_11, param_12, param_13, _244, _356, in.vertexBoneWeights, _2353, in.deltaA, in.deltaB, in.deltaC, in.deltaD);
        _2898 = _2908;
    }
    else
    {
        _2898 = out.offset;
    }
    out.former = _2898;
    out.uv = in.vertexTexCoord;
    out.secondary = in.vertexTexCoord2;
    float4 param_14 = _135.viewProjection * float4(out.offset, 1.0);
    float4 _2930 = clipPosition(param_14, _135);
    out.gl_Position = _2930;
    float3 param_15 = out.offset;
    out.gl_ClipDistance[0] = mirrorDistance(param_15, _135);
    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
    return out;
}
