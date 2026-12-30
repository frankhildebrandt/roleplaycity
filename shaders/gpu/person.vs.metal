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
bool skirted(constant Placement& _252, thread float2& vertexTexCoord)
{
    bool _2075 = _252.surface == 15;
    bool _2082;
    if (_2075)
    {
        _2082 = vertexTexCoord.x < (-0.75);
    }
    else
    {
        _2082 = _2075;
    }
    return _2082;
}

static inline __attribute__((always_inline))
float fastenJacket(thread float4& point, thread float3& n, thread float4x4& pose, thread const int4& bone, thread float4& vertexColor, constant Placement& _252, constant Draw& _364, thread float2& vertexTexCoord, thread float4& vertexBoneWeights)
{
    float progress = abs(_252.detail.x);
    float top = abs(_252.detail.y) - 1.0;
    float bottom = abs(_252.detail.z);
    float span = top - bottom;
    float neck = mix(0.300000011920928955078125, 0.07500000298023223876953125, smoothstep(0.02999999932944774627685546875, 0.2199999988079071044921875, span));
    float pull = 0.319999992847442626953125 * abs(point.y - top);
    float amount = smoothstep(pull, 1.0, progress);
    if (_252.detail.z < 0.0)
    {
        float slider = mix(bottom, top + 0.07999999821186065673828125, progress);
        amount = smoothstep(0.0, 0.1599999964237213134765625, progress) * (1.0 - smoothstep(slider - 0.07999999821186065673828125, slider + 0.0949999988079071044921875, point.y));
    }
    amount *= (1.0 - smoothstep(top, top + neck, point.y));
    if (_252.detail.x < 0.0)
    {
        float hem = smoothstep(bottom - 0.079000003635883331298828125, bottom - 0.01200000010430812835693359375, point.y);
        float plain = point.z + (0.07999999821186065673828125 * vertexColor.x);
        point.z = mix(point.z, plain, hem * smoothstep(0.0500000007450580596923828125, 0.819999992847442626953125, amount));
        return 0.0;
    }
    amount *= smoothstep(bottom - 0.11900000274181365966796875, bottom, point.y);
    float2 shift = vertexTexCoord * amount;
    if (_252.detail.y < 0.0)
    {
        float tilt = ((point.y - bottom) / span) - 0.5;
        shift.x += (((0.06599999964237213134765625 * tilt) * amount) * smoothstep(0.0, 0.048000000417232513427734375, abs(vertexTexCoord.x)));
    }
    float4 _2222 = point;
    float2 _2224 = _2222.xz + shift;
    point.x = _2224.x;
    point.z = _2224.y;
    n.x -= ((4.0 * shift.x) * n.z);
    bool _2243 = point.y < 1.12999999523162841796875;
    bool _2250;
    if (_2243)
    {
        _2250 = abs(point.x) < 0.07999999821186065673828125;
    }
    else
    {
        _2250 = _2243;
    }
    bool _2258;
    if (_2250)
    {
        _2258 = abs(shift.x) > 0.001000000047497451305389404296875;
    }
    else
    {
        _2258 = _2250;
    }
    if (_2258)
    {
        float seam = amount * (1.0 - smoothstep(0.017999999225139617919921875, 0.07999999821186065673828125, abs(point.x)));
        float4 legs = float4(bone == int4(10)) - float4(bone == int4(18));
        float4x4 _2306 = float4x4(_364.joints[18][0] - _364.joints[10][0], _364.joints[18][1] - _364.joints[10][1], _364.joints[18][2] - _364.joints[10][2], _364.joints[18][3] - _364.joints[10][3]) * ((0.5 * seam) * dot(legs, vertexBoneWeights));
        pose = float4x4(pose[0] + _2306[0], pose[1] + _2306[1], pose[2] + _2306[2], pose[3] + _2306[3]);
    }
    float placket = (1.0 - smoothstep(0.017999999225139617919921875, 0.100000001490116119384765625, abs(point.x))) * smoothstep(0.001000000047497451305389404296875, 0.02500000037252902984619140625, abs(shift.x));
    return amount * placket;
}

static inline __attribute__((always_inline))
float skirtKneeLift(thread const float& drop, constant Draw& _364)
{
    float slope = fast::min(_364.joints[10][1].y, _364.joints[18][1].y);
    return fast::max(0.0, 0.119999997317790985107421875 - slope) * fast::max(0.0, 0.25 - drop);
}

static inline __attribute__((always_inline))
float3 skirtCrease(thread const float4& rest, thread float3& point, thread const float& hip, thread const float& seat, constant Draw& _364)
{
    float width = length(float2(0.819999992847442626953125 * rest.x, rest.z));
    float belly = smoothstep(0.13500000536441802978515625, 0.2599999904632568359375, width);
    float front = smoothstep(-0.0199999995529651641845703125, 0.180000007152557373046875, -rest.z) * (1.0 - smoothstep(0.0579999983310699462890625, 0.115000002086162567138671875, hip - rest.y));
    float centre = smoothstep(0.0900000035762786865234375, 0.20999999344348907470703125, fast::max(-point.z, 0.2750000059604644775390625 - abs(rest.x)));
    float param = 0.0;
    float lift = fast::max(0.0, (((hip + 0.11900000274181365966796875) + (0.0540000014007091522216796875 * belly)) + (skirtKneeLift(param, _364) * centre)) - point.y);
    point.y += (((seat * front) * lift) * 0.87999999523162841796875);
    point.y -= (((seat * 0.01200000010430812835693359375) * smoothstep(0.0, 0.0500000007450580596923828125, rest.z)) * smoothstep(0.0, 0.039999999105930328369140625, hip - rest.y));
    return point;
}

static inline __attribute__((always_inline))
DrapePose drapePose(thread const float4& rest, thread const float4x4& left, thread const float4x4& right, thread const float& hip, constant Placement& _252, constant Draw& _364)
{
    float drop = hip - rest.y;
    float halfWidth = hip * 0.115000002086162567138671875;
    DrapePose pose;
    pose.left = (left * float4(-halfWidth, rest.y, -0.0240000002086162567138671875, 1.0)).xyz + float3(halfWidth, 0.0, 0.0);
    pose.right = (right * float4(halfWidth, rest.y, -0.0240000002086162567138671875, 1.0)).xyz - float3(halfWidth, 0.0, 0.0);
    pose.hang = (_364.joints[0] * float4(0.0, hip, -0.0240000002086162567138671875, 1.0)).xyz - float3(0.0, drop, 0.0);
    float4 l = float4((-0.20000000298023223876953125) * hip, 0.0, 0.0439999997615814208984375, 1.0);
    float4 r = float4(0.20000000298023223876953125 * hip, 0.0, 0.0439999997615814208984375, 1.0);
    float lift = fract(_252.detail.w);
    float4 heel = float4(0.0, -lift, (-0.25) * lift, 0.0);
    float2 leftTip = (_364.joints[12] * (l + heel)).yz;
    float2 rightTip = (_364.joints[20] * (r + heel)).yz;
    l = _364.joints[12] * l;
    r = _364.joints[20] * r;
    pose._floor = fast::min(leftTip.x, rightTip.x) + 0.00999999977648258209228515625;
    pose.heelSide = smoothstep(-0.07999999821186065673828125, 0.07999999821186065673828125, ((r.y + r.z) - l.y) - l.z);
    pose.heel = mix(l, r, float4(pose.heelSide)).yz - pose.hang.yz;
    pose.tip = mix(leftTip, rightTip, float2(pose.heelSide)) - pose.hang.yz;
    return pose;
}

static inline __attribute__((always_inline))
float skirtSole(thread const float2& shift, thread const float2& tip, thread const float& drop, thread const float& depth, constant Placement& _252)
{
    float above = shift.x - tip.x;
    float share = fast::clamp((drop - shift.x) / fast::max(0.039999999105930328369140625, drop - tip.x), 0.0, 1.0);
    float room = (0.061999998986721038818359375 + (0.64999997615814208984375 * fract(_252.detail.w))) * (1.0 - smoothstep(0.0, 0.100000001490116119384765625, above));
    return smoothstep(-0.5, -0.300000011920928955078125, above) * fast::max(0.0, ((((share * share) * tip.y) + room) - shift.y) - depth);
}

static inline __attribute__((always_inline))
float2 skirtHeel(thread float2& shift, thread const DrapePose& pose, thread const float2& offset, thread const float& back, thread const float& drop, constant Placement& _252, constant Draw& _364, thread float2& vertexTexCoord)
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
    arc.x *= mix(0.540000021457672119140625, 1.0, smoothstep(0.0, 0.064999997615814208984375, fract(_252.detail.w)));
    float hinge = mix(_364.joints[10][1].z - _364.joints[11][1].z, _364.joints[18][1].z - _364.joints[19][1].z, pose.heelSide);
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
    shift.y += ((fast::max(contact, shoe) * reach) * skirtSole(param, param_1, param_2, param_3, _252));
    return shift;
}

static inline __attribute__((always_inline))
float3 skirtDrape(thread const float4& rest, thread const DrapePose& pose, thread const float& hip, thread const float2& radial, thread float3& normal, constant Placement& _252, constant Draw& _364, thread float2& vertexTexCoord)
{
    float drop = hip - rest.y;
    float3 hang = pose.hang;
    float3 a = pose.left - hang;
    float3 b = pose.right - hang;
    float2 offset = rest.xz + float2(0.0, 0.0240000002086162567138671875);
    float below = fast::max(0.0, drop - (0.430000007152557373046875 * hip));
    float release = smoothstep(0.0, 0.1599999964237213134765625, below) * smoothstep(0.0, 0.829999983310699462890625, -radial.y);
    a.z += (((release * below) * fast::min(0.0, _364.joints[11][1].z)) * 0.519999980926513671875);
    b.z += (((release * below) * fast::min(0.0, _364.joints[19][1].z)) * 0.519999980926513671875);
    float span = length((b - a).xz);
    float turn = dot((b - a).xz, radial) + (0.519999980926513671875 * rest.x);
    float width = 0.064999997615814208984375 + (0.689999997615814208984375 * span);
    float3 shift = mix(a, b, float3(smoothstep(-width, width, turn)));
    float swing = abs(_364.joints[10][1].z - _364.joints[18][1].z);
    float reach = fast::max(_364.joints[10][1].z, _364.joints[18][1].z);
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
    float splay = fast::max(_364.joints[11][1].x, -_364.joints[19][1].x);
    float pivot = fast::max(fast::max(abs(_364.joints[10][0].z), abs(_364.joints[18][0].z)), 0.12999999523162841796875 + (1.60000002384185791015625 * splay));
    float turnOut = smoothstep(0.04500000178813934326171875, 0.2199999988079071044921875, pivot);
    float room = (0.0040000001899898052215576171875 + (0.01899999938905239105224609375 * smoothstep(0.319999992847442626953125, 0.5299999713897705078125, drop))) + ((0.0350000001490116119384765625 - (0.02099999971687793731689453125 * thigh)) * turnOut);
    float edge = fast::clamp(rest.x / 0.1599999964237213134765625, -1.0, 1.0);
    float outward = fast::max(0.0, mix(-a.x, b.x, 0.5 + (0.5 * edge)));
    float brace = fast::max(turnOut, smoothstep(0.039999999105930328369140625, 0.3300000131130218505859375, fast::min(_364.joints[10][1].z, _364.joints[18][1].z)));
    float rear = smoothstep(-0.0199999995529651641845703125, 0.0949999988079071044921875, rest.z);
    shift.z += (rear * (((0.0240000002086162567138671875 * turnOut) - (0.5099999904632568359375 * fast::min(0.0, shift.z))) - ((0.07999999821186065673828125 * (1.0 - thigh)) * fast::max(0.0, shift.z - 0.0900000035762786865234375))));
    float2 param = shift.yz;
    DrapePose param_1 = pose;
    float2 param_2 = offset;
    float param_3 = radial.y;
    float param_4 = drop;
    float2 _1154 = skirtHeel(param, param_1, param_2, param_3, param_4, _252, _364, vertexTexCoord);
    shift.y = _1154.x;
    shift.z = _1154.y;
    offset.x += (((room + ((0.008000000379979610443115234375 + (0.01899999938905239105224609375 * brace)) * stride)) + (0.579999983310699462890625 * outward)) * edge);
    float free = fast::max(0.0, drop - 0.078000001609325408935546875);
    float angle = _252.fabricMotion[2u] * free;
    float2 drift = (float2(_252.fabricMotion[0], _252.fabricMotion[1]) * free) + (float2(offset.y, -offset.x) * angle);
    float roomInward = 0.0030000000260770320892333984375 + (0.0170000009238719940185546875 * smoothstep(0.21600000560283660888671875, 0.3400000035762786865234375, length(offset)));
    float3 _1222 = shift;
    float2 _1224 = _1222.xz + (drift - (radial * fast::min(0.0, dot(drift, radial) + roomInward)));
    shift.x = _1224.x;
    shift.z = _1224.y;
    float _1231 = normal.z;
    float _1233 = normal.x;
    float3 _1237 = normal;
    float2 _1239 = _1237.xz + (float2(_1231, -_1233) * angle);
    normal.x = _1239.x;
    normal.z = _1239.y;
    normal.y += (dot(normal.xz, shift.xz) / fast::max(drop, 0.180000007152557373046875));
    return (hang + shift) + float3(offset.x, 0.0, offset.y);
}

static inline __attribute__((always_inline))
float3 skirtLap(thread const float4& rest, thread float3& point, thread const float& hip, thread const float& knee, thread const float& seat, thread float3& normal, constant Draw& _364)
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
    float settle = fast::max(0.0, fast::min(_364.joints[10][1].y, _364.joints[18][1].y) - 0.20000000298023223876953125);
    point.z = mix(point.z, (((-0.2800000011920928955078125) * hip) + (0.3400000035762786865234375 * rest.z)) + (0.519999980926513671875 * settle), (0.85000002384185791015625 * back) * smoothstep(0.1500000059604644775390625, 0.430000007152557373046875, drop));
    point.y -= (((0.20999999344348907470703125 * back) * lap) * (1.0 - seat));
    float top = smoothstep(0.039999999105930328369140625, 0.14000000059604644775390625, -rest.z) * lap;
    float peak = fast::clamp((abs(point.x) - 0.11699999868869781494140625) / 0.12999999523162841796875, -1.0, 1.0);
    float ridge = smoothstep(0.1550000011920928955078125, 0.194999992847442626953125, (-rest.z) - (0.2599999904632568359375 * abs(rest.x)));
    float param = drop;
    point.y += (top * ((0.007000000216066837310791015625 - ((0.017999999225139617919921875 * peak) * peak)) + (skirtKneeLift(param, _364) * ridge)));
    normal.x += ((((top * 0.2599999904632568359375) * peak) * side) * normal.y);
    return point;
}

static inline __attribute__((always_inline))
float3 skirtRest(thread const float4& rest, thread const float4x4& left, thread const float4x4& right, thread const float3& point, thread const float& hip, thread const float& knee, thread const float& seat, thread float3& normal, thread float4& deltaA, thread float3& vertexNormal, thread float3& normalA)
{
    float hold = (seat * smoothstep(0.0199999995529651641845703125, 0.12999999523162841796875, hip - rest.y)) * smoothstep(-0.1599999964237213134765625, -0.0199999995529651641845703125, rest.y - knee);
    float4 lap = float4(rest.xyz + deltaA.xyz, 1.0);
    float3 facing = vertexNormal + normalA;
    float share = smoothstep(-0.039999999105930328369140625, 0.039999999105930328369140625, lap.x);
    normal = mix(normal, mix(float3x3(left[0].xyz, left[1].xyz, left[2].xyz) * facing, float3x3(right[0].xyz, right[1].xyz, right[2].xyz) * facing, float3(share)), float3(hold));
    return mix(point, mix((left * lap).xyz, (right * lap).xyz, float3(share)), float3(hold));
}

static inline __attribute__((always_inline))
void drape(thread const float4& rest, thread float4& point, thread float3& n, constant Placement& _252, constant Draw& _364, thread float2& vertexTexCoord, thread float4& deltaA, thread float3& vertexNormal, thread float3& normalA)
{
    float hip = -vertexTexCoord.x;
    float knee = -vertexTexCoord.y;
    float lift = fast::min(_364.joints[10][1].z, _364.joints[18][1].z);
    float seat = smoothstep(0.300000011920928955078125, 0.9700000286102294921875, lift);
    if (seat > 0.0)
    {
        float4 param = rest;
        float3 param_1 = point.xyz;
        float param_2 = hip;
        float param_3 = seat;
        float3 _1666 = skirtCrease(param, param_1, param_2, param_3, _364);
        point.x = _1666.x;
        point.y = _1666.y;
        point.z = _1666.z;
    }
    float support = smoothstep(-0.0199999995529651641845703125, 0.180000007152557373046875, hip - rest.y);
    if (support <= 0.0)
    {
        return;
    }
    float bend = 1.0 - smoothstep(knee - 0.10999999940395355224609375, knee + 0.0900000035762786865234375, rest.y);
    float4x4 _1698 = _364.joints[10] * (1.0 - bend);
    float4x4 _1702 = _364.joints[11] * bend;
    float4x4 left = float4x4(_1698[0] + _1702[0], _1698[1] + _1702[1], _1698[2] + _1702[2], _1698[3] + _1702[3]);
    float4x4 _1721 = _364.joints[18] * (1.0 - bend);
    float4x4 _1725 = _364.joints[19] * bend;
    float4x4 right = float4x4(_1721[0] + _1725[0], _1721[1] + _1725[1], _1721[2] + _1725[2], _1721[3] + _1725[3]);
    float2 radial = float2(rest.x * 0.64999997615814208984375, rest.z + 0.0240000002086162567138671875);
    radial /= float2(fast::max(length(radial), 9.9999997473787516355514526367188e-05));
    float3 normal = vertexNormal;
    float4 param_4 = rest;
    float4x4 param_5 = left;
    float4x4 param_6 = right;
    float param_7 = hip;
    DrapePose pose = drapePose(param_4, param_5, param_6, param_7, _252, _364);
    float4 param_8 = rest;
    DrapePose param_9 = pose;
    float param_10 = hip;
    float2 param_11 = radial;
    float3 param_12 = normal;
    float3 _1776 = skirtDrape(param_8, param_9, param_10, param_11, param_12, _252, _364, vertexTexCoord);
    normal = param_12;
    float3 target = _1776;
    if (seat > 0.0)
    {
        float4 panel = rest;
        float thigh = smoothstep(0.0599999986588954925537109375, 0.20999999344348907470703125, hip - rest.y) * smoothstep(knee - 0.070000000298023223876953125, knee + 0.07999999821186065673828125, rest.y);
        float depth = (-panel.z) - 0.0240000002086162567138671875;
        float front = 0.108000002801418304443359375 + (0.04500000178813934326171875 * smoothstep(0.14000000059604644775390625, 0.300000011920928955078125, abs(rest.x)));
        front += (mix(0.04500000178813934326171875, 0.017999999225139617919921875, smoothstep(0.87999999523162841796875, 0.97500002384185791015625, hip)) * smoothstep(0.14300000667572021484375, 0.217999994754791259765625, depth));
        panel.z += (thigh * ((fast::max(depth - front, 0.0) * 0.86000001430511474609375) - (fast::max((-depth) - 0.119999997317790985107421875, 0.0) * 0.819999992847442626953125)));
        float outside = smoothstep(0.100000001490116119384765625, 0.20000000298023223876953125, abs(rest.x));
        panel.x *= (1.0 + ((0.070000000298023223876953125 + (0.0900000035762786865234375 * outside)) * thigh));
        float train = smoothstep(0.0199999995529651641845703125, 0.189999997615814208984375, panel.z) * smoothstep(0.0, 0.189999997615814208984375, knee - rest.y);
        panel.z -= (train * 0.07999999821186065673828125);
        float3 a = (left * panel).xyz;
        float3 b = (right * panel).xyz;
        float4x4 _1896 = float4x4(left[0] + right[0], left[1] + right[1], left[2] + right[2], left[3] + right[3]);
        float3 outward = float3x3(_1896[0].xyz, _1896[1].xyz, _1896[2].xyz) * float3(radial.x, 0.0, radial.y);
        float side = (dot(b - a, outward) / fast::max(length(outward), 9.9999997473787516355514526367188e-05)) + (rest.x * 0.4000000059604644775390625);
        float share = smoothstep(-0.12999999523162841796875, 0.12999999523162841796875, side);
        target = mix(target, mix(a, b, float3(share)), float3(seat));
        float lap = smoothstep(0.1500000059604644775390625, 0.2389999926090240478515625, depth) * fast::max(0.0, (rest.y - hip) + 0.4600000083446502685546875);
        float3 _1956 = target;
        float2 _1958 = _1956.yz - (float2(0.09700000286102294921875, 0.60000002384185791015625) * (seat * lap));
        target.y = _1958.x;
        target.z = _1958.y;
        normal = mix(normal, mix(float3x3(left[0].xyz, left[1].xyz, left[2].xyz) * vertexNormal, float3x3(right[0].xyz, right[1].xyz, right[2].xyz) * vertexNormal, float3(share)), float3(seat));
    }
    float4 _1990 = point;
    float3 _1995 = mix(_1990.xyz, target, float3(support));
    point.x = _1995.x;
    point.y = _1995.y;
    point.z = _1995.z;
    if (seat > 0.0)
    {
        float4 _2006 = point;
        float4 param_13 = rest;
        float3 param_14 = point.xyz;
        float param_15 = hip;
        float param_16 = knee;
        float param_17 = seat;
        float3 param_18 = normal;
        float3 _2021 = skirtLap(param_13, param_14, param_15, param_16, param_17, param_18, _364);
        normal = param_18;
        float3 _2025 = mix(_2006.xyz, _2021, float3(seat));
        point.x = _2025.x;
        point.y = _2025.y;
        point.z = _2025.z;
    }
    if (seat > 0.0)
    {
        float4 param_19 = rest;
        float4x4 param_20 = left;
        float4x4 param_21 = right;
        float3 param_22 = point.xyz;
        float param_23 = hip;
        float param_24 = knee;
        float param_25 = seat;
        float3 param_26 = normal;
        float3 _2053 = skirtRest(param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, deltaA, vertexNormal, normalA);
        normal = param_26;
        point.x = _2053.x;
        point.y = _2053.y;
        point.z = _2053.z;
    }
    point.y = fast::max(point.y, pose._floor);
    n = mix(n, normal, float3(support));
}

static inline __attribute__((always_inline))
void hangEdge(thread float3& point, thread float3& n, thread const float3x3& pose, thread const float& freedom, thread float4& vertexColor, constant Placement& _252)
{
    float3 drop = ((vertexColor.xyz * 255.0) - float3(128.0, 0.0, 128.0)) * float3(0.00025000001187436282634735107421875, -0.00025000001187436282634735107421875, 0.00025000001187436282634735107421875);
    float3 carried = pose * drop;
    float span = length(drop);
    float3 down = -fast::normalize(float3(_252.matModel[0].y, _252.matModel[1].y, _252.matModel[2].y));
    float2 lag = float2(_252.fabricMotion[0], _252.fabricMotion[1]) + (float2(point.z, -point.x) * _252.fabricMotion[2u]);
    float3 fall = down + (float3(lag.x, 0.0, lag.y) * 6.0);
    float3 settle = (fall * (span / fast::max(0.00999999977648258209228515625, length(fall)))) - carried;
    settle *= (freedom * fast::min(1.0, (1.2000000476837158203125 * span) / fast::max(9.9999997473787516355514526367188e-05, length(settle))));
    point += settle;
    n -= (carried * (dot(n, settle) / (0.125 * span)));
}

static inline __attribute__((always_inline))
float3 tuftDirection(thread const float2& p)
{
    float3 n = float3(p, (1.0 - abs(p.x)) - abs(p.y));
    if (n.z < 0.0)
    {
        float3 _2510 = n;
        float _2516 = n.x;
        float _2520 = n.y;
        float2 _2524 = (float2(1.0) - abs(_2510.yx)) * float2((_2516 < 0.0) ? (-1.0) : 1.0, (_2520 < 0.0) ? (-1.0) : 1.0);
        n.x = _2524.x;
        n.y = _2524.y;
    }
    return fast::normalize(n);
}

static inline __attribute__((always_inline))
float3 formerPosition(thread float3& rested, thread const float3& folded, thread const int4& bone, constant Placement& _252, constant Draw& _364, thread float2& vertexTexCoord, thread float4& deltaA, thread float4& vertexBoneWeights, constant Former& _2359, thread float4& deltaB, thread float4& deltaC, thread float4& deltaD)
{
    if (_252.surface == 0)
    {
        return float3((_252.formerModel * float4(rested, 1.0)).xyz);
    }
    float4 shape = _2359.formerBlend - _364.blend;
    if (!skirted(_252, vertexTexCoord))
    {
        rested += ((((deltaA.xyz * shape.x) + (deltaB.xyz * shape.y)) + (deltaC.xyz * shape.z)) + (deltaD.xyz * shape.w));
    }
    float4x4 _2405 = _2359.formerJoints[bone.x] * vertexBoneWeights.x;
    float4x4 _2412 = _2359.formerJoints[bone.y] * vertexBoneWeights.y;
    float4x4 _2425 = float4x4(_2405[0] + _2412[0], _2405[1] + _2412[1], _2405[2] + _2412[2], _2405[3] + _2412[3]);
    float4x4 _2432 = _2359.formerJoints[bone.z] * vertexBoneWeights.z;
    float4x4 _2445 = float4x4(_2425[0] + _2432[0], _2425[1] + _2432[1], _2425[2] + _2432[2], _2425[3] + _2432[3]);
    float4x4 _2452 = _2359.formerJoints[bone.w] * vertexBoneWeights.w;
    float4x4 pose = float4x4(_2445[0] + _2452[0], _2445[1] + _2452[1], _2445[2] + _2452[2], _2445[3] + _2452[3]);
    return float3((_252.formerModel * float4(float3((pose * float4(rested, 1.0)).xyz) + folded, 1.0)).xyz);
}

static inline __attribute__((always_inline))
void spreadTuft(constant Placement& _252, thread float3& fiber, thread float3& offset, thread float2& uv, thread float3& former, thread float2& secondary)
{
    float3 across = cross(fiber, offset);
    across *= ((uv.x * length(_252.matModel[0].xyz)) / fast::max(length(across), 9.9999997473787516355514526367188e-06));
    offset += across;
    former += across;
    uv.x = (uv.x < 0.0) ? (-1.0) : 1.0;
    secondary = float2(1.0);
}

static inline __attribute__((always_inline))
float4 clipPosition(thread float4& p, constant Frame& _144)
{
    if (_144.pass == 1)
    {
        p.z = (p.z + p.w) * 0.5;
    }
    return p;
}

static inline __attribute__((always_inline))
float mirrorDistance(thread const float3& point, constant Frame& _144)
{
    bool _177 = _144.pass != 0;
    bool _187;
    if (!_177)
    {
        _187 = _144.reflectionPlane.y >= 0.0;
    }
    else
    {
        _187 = _177;
    }
    if (_187)
    {
        return 1.0;
    }
    if (any(_144.glass[0].xy != float2(0.0)))
    {
        return (dot(point.xz, _144.glass[0].xy) - _144.glass[0].z) - 0.0040000001899898052215576171875;
    }
    return ((point.y + _144.origin[1u]) - 0.02500000037252902984619140625) - _144.reflectionPlane.x;
}

vertex rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _144 [[buffer(0)]], constant Placement& _252 [[buffer(1)]], constant Former& _2359 [[buffer(2)]], constant Draw& _364 [[buffer(3)]])
{
    rpc_main_out out = {};
    float4 weather = _144.weatherHere;
    float thunder = _144.storm.w;
    bool _2575 = _252.surface == 1;
    bool _2582;
    if (_2575)
    {
        _2582 = _252.detail.w == (-64.0);
    }
    else
    {
        _2582 = _2575;
    }
    bool underNet = _2582;
    float4 point = float4(in.vertexPosition, 1.0);
    float3 n = in.vertexNormal;
    out.fiber = float3(0.0);
    out.tint = in.vertexColor;
    float3 rested = in.vertexPosition;
    float3 folded = float3(0.0);
    if (_252.surface != 0)
    {
        if (!skirted(_252, in.vertexTexCoord))
        {
            float4 _2631 = point;
            float3 _2633 = _2631.xyz + ((((in.deltaA.xyz * _364.blend.x) + (in.deltaB.xyz * _364.blend.y)) + (in.deltaC.xyz * _364.blend.z)) + (in.deltaD.xyz * _364.blend.w));
            point.x = _2633.x;
            point.y = _2633.y;
            point.z = _2633.z;
            n += ((((in.normalA * _364.blend.x) + (in.normalB * _364.blend.y)) + (in.normalC * _364.blend.z)) + (in.normalD * _364.blend.w));
        }
        bool _2666 = _252.surface == 6;
        bool _2673;
        if (_2666)
        {
            _2673 = _252.detail.w == 3.0;
        }
        else
        {
            _2673 = _2666;
        }
        if (_2673)
        {
            float2 lash = in.vertexTexCoord;
            if (in.vertexPosition.x < 0.0)
            {
                lash += float2(0.004350000061094760894775390625, -0.27011001110076904296875);
            }
            float x = lash.x - 0.36000001430511474609375;
            float tip = 1.0 - smoothstep(0.0350000001490116119384765625, 0.1550000011920928955078125, lash.y - ((1.12999999523162841796875 * x) * x));
            float4 _2717 = point;
            float3 _2719 = _2717.xyz + (float3(0.00120000005699694156646728515625 * sign(in.vertexPosition.x), mix(0.0024999999441206455230712890625, -0.00150000001303851604461669921875, _364.blend.x), -0.001599999959580600261688232421875) * tip);
            point.x = _2719.x;
            point.y = _2719.y;
            point.z = _2719.z;
        }
        bool _2734;
        if (underNet)
        {
            _2734 = abs(point.x) < 0.2800000011920928955078125;
        }
        else
        {
            _2734 = underNet;
        }
        if (_2734)
        {
            float waist = 1.0 - smoothstep(0.0599999986588954925537109375, 0.20999999344348907470703125, abs(point.y - 0.980000019073486328125));
            float4 _2747 = point;
            float4 _2753 = point;
            float2 _2755 = _2753.xz - ((_2747.xz + float2(0.0, 0.026000000536441802978515625)) * (0.14000000059604644775390625 * waist));
            point.x = _2755.x;
            point.z = _2755.y;
        }
        int4 bone = int4(in.vertexBoneIndices);
        float4x4 _2771 = _364.joints[bone.x] * in.vertexBoneWeights.x;
        float4x4 _2778 = _364.joints[bone.y] * in.vertexBoneWeights.y;
        float4x4 _2791 = float4x4(_2771[0] + _2778[0], _2771[1] + _2778[1], _2771[2] + _2778[2], _2771[3] + _2778[3]);
        float4x4 _2798 = _364.joints[bone.z] * in.vertexBoneWeights.z;
        float4x4 _2811 = float4x4(_2791[0] + _2798[0], _2791[1] + _2798[1], _2791[2] + _2798[2], _2791[3] + _2798[3]);
        float4x4 _2818 = _364.joints[bone.w] * in.vertexBoneWeights.w;
        float4x4 pose = float4x4(_2811[0] + _2818[0], _2811[1] + _2818[1], _2811[2] + _2818[2], _2811[3] + _2818[3]);
        float4x4 plain = pose;
        float grip = 0.0;
        bool _2837 = _252.surface == 15;
        bool _2844;
        if (_2837)
        {
            _2844 = abs(_252.detail.y) > 1.0;
        }
        else
        {
            _2844 = _2837;
        }
        if (_2844)
        {
            float4 param = point;
            float3 param_1 = n;
            float4x4 param_2 = pose;
            int4 param_3 = bone;
            float _2855 = fastenJacket(param, param_1, param_2, param_3, in.vertexColor, _252, _364, in.vertexTexCoord, in.vertexBoneWeights);
            point = param;
            n = param_1;
            pose = param_2;
            grip = _2855;
        }
        float4 original = point;
        rested = point.xyz;
        point = pose * point;
        n = float3x3(pose[0].xyz, pose[1].xyz, pose[2].xyz) * n;
        if (skirted(_252, in.vertexTexCoord))
        {
            float4 param_4 = original;
            float4 param_5 = point;
            float3 param_6 = n;
            drape(param_4, param_5, param_6, _252, _364, in.vertexTexCoord, in.deltaA, in.vertexNormal, in.normalA);
            point = param_5;
            n = param_6;
        }
        bool _2890 = _252.surface == 15;
        bool _2897;
        if (!_2890)
        {
            _2897 = _252.surface == 4;
        }
        else
        {
            _2897 = _2890;
        }
        bool _2903;
        if (_2897)
        {
            _2903 = in.vertexColor.y > 0.0;
        }
        else
        {
            _2903 = _2897;
        }
        bool _2909;
        if (_2903)
        {
            _2909 = in.vertexColor.y < 1.0;
        }
        else
        {
            _2909 = _2903;
        }
        if (_2909)
        {
            float3 param_7 = point.xyz;
            float3 param_8 = n;
            float3x3 param_9 = float3x3(pose[0].xyz, pose[1].xyz, pose[2].xyz);
            float param_10 = 1.0 - grip;
            hangEdge(param_7, param_8, param_9, param_10, in.vertexColor, _252);
            point.x = param_7.x;
            point.y = param_7.y;
            point.z = param_7.z;
            n = param_8;
        }
        folded = point.xyz - float3((plain * original).xyz);
        bool _2950 = _252.surface == 2;
        bool _2958;
        if (!_2950)
        {
            _2958 = _252.surface == 8;
        }
        else
        {
            _2958 = _2950;
        }
        if (_2958)
        {
            out.fiber = (float3x3(_252.matModel[0].xyz, _252.matModel[1].xyz, _252.matModel[2].xyz) * float3x3(pose[0].xyz, pose[1].xyz, pose[2].xyz)) * ((in.vertexColor.xyz * 2.0) - float3(1.0));
            out.tint.w = fast::min(1.0, length((in.vertexColor.xyz * 2.0) - float3(1.0)));
        }
        if (_252.surface == 19)
        {
            float2 param_11 = in.vertexTexCoord2;
            out.fiber = fast::normalize((float3x3(_252.matModel[0].xyz, _252.matModel[1].xyz, _252.matModel[2].xyz) * float3x3(pose[0].xyz, pose[1].xyz, pose[2].xyz)) * tuftDirection(param_11));
        }
    }
    out.rest = in.vertexPosition;
    out.offset = float3((_252.matModel * point).xyz);
    out.normal = float3x3(_252.matModel[0].xyz, _252.matModel[1].xyz, _252.matModel[2].xyz) * n;
    float3 _3049;
    if (_144.tracking > 0.0)
    {
        float3 param_12 = rested;
        float3 param_13 = folded;
        int4 param_14 = int4(in.vertexBoneIndices);
        float3 _3059 = formerPosition(param_12, param_13, param_14, _252, _364, in.vertexTexCoord, in.deltaA, in.vertexBoneWeights, _2359, in.deltaB, in.deltaC, in.deltaD);
        _3049 = _3059;
    }
    else
    {
        _3049 = out.offset;
    }
    out.former = _3049;
    out.uv = in.vertexTexCoord;
    out.secondary = in.vertexTexCoord2;
    if (_252.surface == 19)
    {
        spreadTuft(_252, out.fiber, out.offset, out.uv, out.former, out.secondary);
    }
    float4 param_15 = _144.viewProjection * float4(out.offset, 1.0);
    float4 _3084 = clipPosition(param_15, _144);
    out.gl_Position = _3084;
    bool _3092;
    if (underNet)
    {
        _3092 = _144.pass != 1;
    }
    else
    {
        _3092 = underNet;
    }
    if (_3092)
    {
        float4 behind = _144.viewProjection * float4(out.offset + (fast::normalize(out.offset) * 0.026000000536441802978515625), 1.0);
        out.gl_Position.z = (behind.z * out.gl_Position.w) / behind.w;
    }
    float3 param_16 = out.offset;
    out.gl_ClipDistance[0] = mirrorDistance(param_16, _144);
    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
    return out;
}
