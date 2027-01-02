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
    float neon;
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
bool skirted(constant Placement& _257, thread float2& vertexTexCoord)
{
    bool _2194 = _257.surface == 15;
    bool _2201;
    if (_2194)
    {
        _2201 = vertexTexCoord.x < (-0.75);
    }
    else
    {
        _2201 = _2194;
    }
    return _2201;
}

static inline __attribute__((always_inline))
float fastenJacket(thread float4& point, thread float3& n, thread float4x4& pose, thread const int4& bone, thread float4& vertexColor, constant Placement& _257, constant Draw& _369, thread float2& vertexTexCoord, thread float4& vertexBoneWeights)
{
    float progress = abs(_257.detail.x);
    float top = abs(_257.detail.y) - 1.0;
    float bottom = abs(_257.detail.z);
    float span = top - bottom;
    float neck = mix(0.300000011920928955078125, 0.07500000298023223876953125, smoothstep(0.02999999932944774627685546875, 0.2199999988079071044921875, span));
    float pull = 0.319999992847442626953125 * abs(point.y - top);
    float amount = smoothstep(pull, 1.0, progress);
    if (_257.detail.z < 0.0)
    {
        float slider = mix(bottom, top + 0.07999999821186065673828125, progress);
        amount = smoothstep(0.0, 0.1599999964237213134765625, progress) * (1.0 - smoothstep(slider - 0.07999999821186065673828125, slider + 0.0949999988079071044921875, point.y));
    }
    amount *= (1.0 - smoothstep(top, top + neck, point.y));
    if (_257.detail.x < 0.0)
    {
        float hem = smoothstep(bottom - 0.079000003635883331298828125, bottom - 0.01200000010430812835693359375, point.y);
        float plain = point.z + (0.07999999821186065673828125 * vertexColor.x);
        point.z = mix(point.z, plain, hem * smoothstep(0.0500000007450580596923828125, 0.819999992847442626953125, amount));
        return 0.0;
    }
    amount *= smoothstep(bottom - 0.11900000274181365966796875, bottom, point.y);
    float2 shift = vertexTexCoord * amount;
    if (_257.detail.y < 0.0)
    {
        float tilt = ((point.y - bottom) / span) - 0.5;
        shift.x += (((0.06599999964237213134765625 * tilt) * amount) * smoothstep(0.0, 0.048000000417232513427734375, abs(vertexTexCoord.x)));
    }
    float4 _2341 = point;
    float2 _2343 = _2341.xz + shift;
    point.x = _2343.x;
    point.z = _2343.y;
    n.x -= ((4.0 * shift.x) * n.z);
    bool _2362 = point.y < 1.12999999523162841796875;
    bool _2369;
    if (_2362)
    {
        _2369 = abs(point.x) < 0.07999999821186065673828125;
    }
    else
    {
        _2369 = _2362;
    }
    bool _2377;
    if (_2369)
    {
        _2377 = abs(shift.x) > 0.001000000047497451305389404296875;
    }
    else
    {
        _2377 = _2369;
    }
    if (_2377)
    {
        float seam = amount * (1.0 - smoothstep(0.017999999225139617919921875, 0.07999999821186065673828125, abs(point.x)));
        float4 legs = float4(bone == int4(10)) - float4(bone == int4(18));
        float4x4 _2425 = float4x4(_369.joints[18][0] - _369.joints[10][0], _369.joints[18][1] - _369.joints[10][1], _369.joints[18][2] - _369.joints[10][2], _369.joints[18][3] - _369.joints[10][3]) * ((0.5 * seam) * dot(legs, vertexBoneWeights));
        pose = float4x4(pose[0] + _2425[0], pose[1] + _2425[1], pose[2] + _2425[2], pose[3] + _2425[3]);
    }
    float placket = (1.0 - smoothstep(0.017999999225139617919921875, 0.100000001490116119384765625, abs(point.x))) * smoothstep(0.001000000047497451305389404296875, 0.02500000037252902984619140625, abs(shift.x));
    return amount * placket;
}

static inline __attribute__((always_inline))
float skirtCrossing(constant Draw& _369)
{
    return smoothstep(0.07999999821186065673828125, 0.2800000011920928955078125, _369.joints[10][1].y - _369.joints[18][1].y) * smoothstep(0.300000011920928955078125, 0.699999988079071044921875, _369.joints[0][1].y);
}

static inline __attribute__((always_inline))
float skirtSeat(constant Draw& _369)
{
    float3 upper = _369.joints[18][1].xyz;
    return smoothstep(0.300000011920928955078125, 0.9700000286102294921875, fast::min(_369.joints[10][1].z, mix(upper.z, length(upper.xz), skirtCrossing(_369))));
}

static inline __attribute__((always_inline))
float skirtKneeLift(thread const float& drop, constant Draw& _369)
{
    float slope = mix(fast::min(_369.joints[10][1].y, _369.joints[18][1].y), _369.joints[10][1].y, skirtCrossing(_369));
    return fast::max(0.0, 0.119999997317790985107421875 - slope) * fast::max(0.0, 0.25 - drop);
}

static inline __attribute__((always_inline))
float3 skirtCrease(thread const float4& rest, thread float3& point, thread const float& hip, thread const float& seat, constant Draw& _369)
{
    float width = length(float2(0.819999992847442626953125 * rest.x, rest.z));
    float belly = smoothstep(0.13500000536441802978515625, 0.2599999904632568359375, width);
    float front = smoothstep(-0.0199999995529651641845703125, 0.180000007152557373046875, -rest.z) * (1.0 - smoothstep(0.0579999983310699462890625, 0.115000002086162567138671875, hip - rest.y));
    float centre = smoothstep(0.0900000035762786865234375, 0.20999999344348907470703125, fast::max(-point.z, 0.2750000059604644775390625 - abs(rest.x)));
    float param = 0.0;
    float lift = fast::max(0.0, (((hip + 0.11900000274181365966796875) + (0.0540000014007091522216796875 * belly)) + (skirtKneeLift(param, _369) * centre)) - point.y);
    point.y += (((seat * front) * lift) * 0.87999999523162841796875);
    point.y -= (((seat * 0.01200000010430812835693359375) * smoothstep(0.0, 0.0500000007450580596923828125, rest.z)) * smoothstep(0.0, 0.039999999105930328369140625, hip - rest.y));
    return point;
}

static inline __attribute__((always_inline))
DrapePose drapePose(thread const float4& rest, thread const float4x4& left, thread const float4x4& right, thread const float& hip, constant Placement& _257, constant Draw& _369)
{
    float drop = hip - rest.y;
    float halfWidth = hip * 0.115000002086162567138671875;
    DrapePose pose;
    pose.left = (left * float4(-halfWidth, rest.y, -0.0240000002086162567138671875, 1.0)).xyz + float3(halfWidth, 0.0, 0.0);
    pose.right = (right * float4(halfWidth, rest.y, -0.0240000002086162567138671875, 1.0)).xyz - float3(halfWidth, 0.0, 0.0);
    pose.hang = (_369.joints[0] * float4(0.0, hip, -0.0240000002086162567138671875, 1.0)).xyz - float3(0.0, drop, 0.0);
    float4 l = float4((-0.20000000298023223876953125) * hip, 0.0, 0.0439999997615814208984375, 1.0);
    float4 r = float4(0.20000000298023223876953125 * hip, 0.0, 0.0439999997615814208984375, 1.0);
    float lift = fract(_257.detail.w);
    float4 heel = float4(0.0, -lift, (-0.25) * lift, 0.0);
    float2 leftTip = (_369.joints[12] * (l + heel)).yz;
    float2 rightTip = (_369.joints[20] * (r + heel)).yz;
    l = _369.joints[12] * l;
    r = _369.joints[20] * r;
    pose._floor = fast::min(leftTip.x, rightTip.x) + 0.00999999977648258209228515625;
    pose.heelSide = smoothstep(-0.07999999821186065673828125, 0.07999999821186065673828125, ((r.y + r.z) - l.y) - l.z);
    pose.heel = mix(l, r, float4(pose.heelSide)).yz - pose.hang.yz;
    pose.tip = mix(leftTip, rightTip, float2(pose.heelSide)) - pose.hang.yz;
    return pose;
}

static inline __attribute__((always_inline))
float skirtSole(thread const float2& shift, thread const float2& tip, thread const float& drop, thread const float& depth, constant Placement& _257)
{
    float above = shift.x - tip.x;
    float share = fast::clamp((drop - shift.x) / fast::max(0.039999999105930328369140625, drop - tip.x), 0.0, 1.0);
    float room = (0.061999998986721038818359375 + (0.64999997615814208984375 * fract(_257.detail.w))) * (1.0 - smoothstep(0.0, 0.100000001490116119384765625, above));
    return smoothstep(-0.5, -0.300000011920928955078125, above) * fast::max(0.0, ((((share * share) * tip.y) + room) - shift.y) - depth);
}

static inline __attribute__((always_inline))
float2 skirtHeel(thread float2& shift, thread const DrapePose& pose, thread const float2& offset, thread const float& back, thread const float& drop, constant Placement& _257, constant Draw& _369, thread float2& vertexTexCoord)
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
    arc.x *= mix(0.540000021457672119140625, 1.0, smoothstep(0.0, 0.064999997615814208984375, fract(_257.detail.w)));
    float hinge = mix(_369.joints[10][1].z - _369.joints[11][1].z, _369.joints[18][1].z - _369.joints[19][1].z, pose.heelSide);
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
    shift.y += ((fast::max(contact, shoe) * reach) * skirtSole(param, param_1, param_2, param_3, _257));
    return shift;
}

static inline __attribute__((always_inline))
float3 skirtDrape(thread const float4& rest, thread const DrapePose& pose, thread const float& hip, thread const float2& radial, thread float3& normal, constant Placement& _257, constant Draw& _369, thread float2& vertexTexCoord)
{
    float drop = hip - rest.y;
    float3 hang = pose.hang;
    float3 a = pose.left - hang;
    float3 b = pose.right - hang;
    float2 offset = rest.xz + float2(0.0, 0.0240000002086162567138671875);
    float below = fast::max(0.0, drop - (0.430000007152557373046875 * hip));
    float release = smoothstep(0.0, 0.1599999964237213134765625, below) * smoothstep(0.0, 0.829999983310699462890625, -radial.y);
    a.z += (((release * below) * fast::min(0.0, _369.joints[11][1].z)) * 0.519999980926513671875);
    b.z += (((release * below) * fast::min(0.0, _369.joints[19][1].z)) * 0.519999980926513671875);
    float span = length((b - a).xz);
    float turn = dot((b - a).xz, radial) + (0.519999980926513671875 * rest.x);
    float width = 0.064999997615814208984375 + (0.689999997615814208984375 * span);
    float3 shift = mix(a, b, float3(smoothstep(-width, width, turn)));
    float swing = abs(_369.joints[10][1].z - _369.joints[18][1].z);
    float reach = fast::max(_369.joints[10][1].z, _369.joints[18][1].z);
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
    float splay = fast::max(_369.joints[11][1].x, -_369.joints[19][1].x);
    float pivot = fast::max(fast::max(abs(_369.joints[10][0].z), abs(_369.joints[18][0].z)), 0.12999999523162841796875 + (1.60000002384185791015625 * splay));
    float turnOut = smoothstep(0.04500000178813934326171875, 0.2199999988079071044921875, pivot);
    float room = (0.0040000001899898052215576171875 + (0.01899999938905239105224609375 * smoothstep(0.319999992847442626953125, 0.5299999713897705078125, drop))) + ((0.0350000001490116119384765625 - (0.02099999971687793731689453125 * thigh)) * turnOut);
    float edge = fast::clamp(rest.x / 0.1599999964237213134765625, -1.0, 1.0);
    float outward = fast::max(0.0, mix(-a.x, b.x, 0.5 + (0.5 * edge)));
    float brace = fast::max(turnOut, smoothstep(0.039999999105930328369140625, 0.3300000131130218505859375, fast::min(_369.joints[10][1].z, _369.joints[18][1].z)));
    float rear = smoothstep(-0.0199999995529651641845703125, 0.0949999988079071044921875, rest.z);
    shift.z += (rear * (((0.0240000002086162567138671875 * turnOut) - (0.5099999904632568359375 * fast::min(0.0, shift.z))) - ((0.07999999821186065673828125 * (1.0 - thigh)) * fast::max(0.0, shift.z - 0.0900000035762786865234375))));
    float2 param = shift.yz;
    DrapePose param_1 = pose;
    float2 param_2 = offset;
    float param_3 = radial.y;
    float param_4 = drop;
    float2 _1191 = skirtHeel(param, param_1, param_2, param_3, param_4, _257, _369, vertexTexCoord);
    shift.y = _1191.x;
    shift.z = _1191.y;
    offset.x += (((room + ((0.008000000379979610443115234375 + (0.01899999938905239105224609375 * brace)) * stride)) + (0.579999983310699462890625 * outward)) * edge);
    float free = fast::max(0.0, drop - 0.078000001609325408935546875);
    float angle = _257.fabricMotion[2u] * free;
    float2 drift = (float2(_257.fabricMotion[0], _257.fabricMotion[1]) * free) + (float2(offset.y, -offset.x) * angle);
    float roomInward = 0.0030000000260770320892333984375 + (0.0170000009238719940185546875 * smoothstep(0.21600000560283660888671875, 0.3400000035762786865234375, length(offset)));
    float3 _1259 = shift;
    float2 _1261 = _1259.xz + (drift - (radial * fast::min(0.0, dot(drift, radial) + roomInward)));
    shift.x = _1261.x;
    shift.z = _1261.y;
    float _1268 = normal.z;
    float _1270 = normal.x;
    float3 _1274 = normal;
    float2 _1276 = _1274.xz + (float2(_1268, -_1270) * angle);
    normal.x = _1276.x;
    normal.z = _1276.y;
    normal.y += (dot(normal.xz, shift.xz) / fast::max(drop, 0.180000007152557373046875));
    return (hang + shift) + float3(offset.x, 0.0, offset.y);
}

static inline __attribute__((always_inline))
float3 skirtLap(thread const float4& rest, thread float3& point, thread const float& hip, thread const float& knee, thread const float& seat, thread float3& normal, constant Draw& _369)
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
    float settle = fast::max(0.0, fast::min(_369.joints[10][1].y, _369.joints[18][1].y) - 0.20000000298023223876953125);
    point.z = mix(point.z, (((-0.2800000011920928955078125) * hip) + (0.3400000035762786865234375 * rest.z)) + (0.519999980926513671875 * settle), (0.85000002384185791015625 * back) * smoothstep(0.1500000059604644775390625, 0.430000007152557373046875, drop));
    point.y -= (((0.20999999344348907470703125 * back) * lap) * (1.0 - seat));
    float top = smoothstep(0.039999999105930328369140625, 0.14000000059604644775390625, -rest.z) * lap;
    float peak = fast::clamp((abs(point.x) - 0.11699999868869781494140625) / 0.12999999523162841796875, -1.0, 1.0);
    float ridge = smoothstep(0.1550000011920928955078125, 0.194999992847442626953125, (-rest.z) - (0.2599999904632568359375 * abs(rest.x)));
    float param = drop;
    point.y += (top * ((0.007000000216066837310791015625 - ((0.017999999225139617919921875 * peak) * peak)) + (skirtKneeLift(param, _369) * ridge)));
    normal.x += ((((top * 0.2599999904632568359375) * peak) * side) * normal.y);
    return point;
}

static inline __attribute__((always_inline))
float3 skirtRest(thread const float4& rest, thread const float4x4& left, thread const float4x4& right, thread const float3& point, thread const float& hip, thread const float& knee, thread const float& seat, thread float3& normal, constant Draw& _369, thread float4& deltaA, thread float3& vertexNormal, thread float3& normalA, thread float4& deltaB, thread float4& deltaC, thread float4& deltaD, thread float3& normalC, thread float3& normalB)
{
    float crossing = skirtCrossing(_369);
    float hold = seat * smoothstep(0.0199999995529651641845703125, 0.12999999523162841796875, hip - rest.y);
    hold *= fast::max(crossing, smoothstep(-0.1599999964237213134765625, -0.0199999995529651641845703125, rest.y - knee));
    float4 lap = float4(rest.xyz + deltaA.xyz, 1.0);
    float3 facing = vertexNormal + normalA;
    float share = smoothstep(-0.039999999105930328369140625, 0.039999999105930328369140625, lap.x);
    float3 laid = mix((left * lap).xyz, (right * lap).xyz, float3(share));
    float3 turned = mix(float3x3(left[0].xyz, left[1].xyz, left[2].xyz) * facing, float3x3(right[0].xyz, right[1].xyz, right[2].xyz) * facing, float3(share));
    if (crossing > 0.0)
    {
        float4 upper = float4(rest.xyz + deltaB.xyz, 1.0);
        float4 lower = float4(rest.xyz + deltaC.xyz, 1.0);
        laid = mix(laid, mix((left * lower).xyz, (right * upper).xyz, float3(deltaD.x)), float3(crossing));
        turned = mix(turned, mix(float3x3(left[0].xyz, left[1].xyz, left[2].xyz) * (vertexNormal + normalC), float3x3(right[0].xyz, right[1].xyz, right[2].xyz) * (vertexNormal + normalB), float3(deltaD.x)), float3(crossing));
    }
    normal = mix(normal, turned, float3(hold));
    return mix(point, laid, float3(hold));
}

static inline __attribute__((always_inline))
void drape(thread const float4& rest, thread float4& point, thread float3& n, constant Placement& _257, constant Draw& _369, thread float2& vertexTexCoord, thread float4& deltaA, thread float3& vertexNormal, thread float3& normalA, thread float4& deltaB, thread float4& deltaC, thread float4& deltaD, thread float3& normalC, thread float3& normalB)
{
    float hip = -vertexTexCoord.x;
    float knee = -vertexTexCoord.y;
    float seat = skirtSeat(_369);
    if (seat > 0.0)
    {
        float4 param = rest;
        float3 param_1 = point.xyz;
        float param_2 = hip;
        float param_3 = seat;
        float3 _1785 = skirtCrease(param, param_1, param_2, param_3, _369);
        point.x = _1785.x;
        point.y = _1785.y;
        point.z = _1785.z;
    }
    float support = smoothstep(-0.0199999995529651641845703125, 0.180000007152557373046875, hip - rest.y);
    if (support <= 0.0)
    {
        return;
    }
    float bend = 1.0 - smoothstep(knee - 0.10999999940395355224609375, knee + 0.0900000035762786865234375, rest.y);
    float4x4 _1817 = _369.joints[10] * (1.0 - bend);
    float4x4 _1821 = _369.joints[11] * bend;
    float4x4 left = float4x4(_1817[0] + _1821[0], _1817[1] + _1821[1], _1817[2] + _1821[2], _1817[3] + _1821[3]);
    float4x4 _1840 = _369.joints[18] * (1.0 - bend);
    float4x4 _1844 = _369.joints[19] * bend;
    float4x4 right = float4x4(_1840[0] + _1844[0], _1840[1] + _1844[1], _1840[2] + _1844[2], _1840[3] + _1844[3]);
    float2 radial = float2(rest.x * 0.64999997615814208984375, rest.z + 0.0240000002086162567138671875);
    radial /= float2(fast::max(length(radial), 9.9999997473787516355514526367188e-05));
    float3 normal = vertexNormal;
    float4 param_4 = rest;
    float4x4 param_5 = left;
    float4x4 param_6 = right;
    float param_7 = hip;
    DrapePose pose = drapePose(param_4, param_5, param_6, param_7, _257, _369);
    float4 param_8 = rest;
    DrapePose param_9 = pose;
    float param_10 = hip;
    float2 param_11 = radial;
    float3 param_12 = normal;
    float3 _1895 = skirtDrape(param_8, param_9, param_10, param_11, param_12, _257, _369, vertexTexCoord);
    normal = param_12;
    float3 target = _1895;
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
        float4x4 _2015 = float4x4(left[0] + right[0], left[1] + right[1], left[2] + right[2], left[3] + right[3]);
        float3 outward = float3x3(_2015[0].xyz, _2015[1].xyz, _2015[2].xyz) * float3(radial.x, 0.0, radial.y);
        float side = (dot(b - a, outward) / fast::max(length(outward), 9.9999997473787516355514526367188e-05)) + (rest.x * 0.4000000059604644775390625);
        float share = smoothstep(-0.12999999523162841796875, 0.12999999523162841796875, side);
        target = mix(target, mix(a, b, float3(share)), float3(seat));
        float lap = smoothstep(0.1500000059604644775390625, 0.2389999926090240478515625, depth) * fast::max(0.0, (rest.y - hip) + 0.4600000083446502685546875);
        float3 _2075 = target;
        float2 _2077 = _2075.yz - (float2(0.09700000286102294921875, 0.60000002384185791015625) * (seat * lap));
        target.y = _2077.x;
        target.z = _2077.y;
        normal = mix(normal, mix(float3x3(left[0].xyz, left[1].xyz, left[2].xyz) * vertexNormal, float3x3(right[0].xyz, right[1].xyz, right[2].xyz) * vertexNormal, float3(share)), float3(seat));
    }
    float4 _2109 = point;
    float3 _2114 = mix(_2109.xyz, target, float3(support));
    point.x = _2114.x;
    point.y = _2114.y;
    point.z = _2114.z;
    if (seat > 0.0)
    {
        float4 _2125 = point;
        float4 param_13 = rest;
        float3 param_14 = point.xyz;
        float param_15 = hip;
        float param_16 = knee;
        float param_17 = seat;
        float3 param_18 = normal;
        float3 _2140 = skirtLap(param_13, param_14, param_15, param_16, param_17, param_18, _369);
        normal = param_18;
        float3 _2144 = mix(_2125.xyz, _2140, float3(seat));
        point.x = _2144.x;
        point.y = _2144.y;
        point.z = _2144.z;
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
        float3 _2172 = skirtRest(param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, _369, deltaA, vertexNormal, normalA, deltaB, deltaC, deltaD, normalC, normalB);
        normal = param_26;
        point.x = _2172.x;
        point.y = _2172.y;
        point.z = _2172.z;
    }
    point.y = fast::max(point.y, pose._floor);
    n = mix(n, normal, float3(support));
}

static inline __attribute__((always_inline))
void hangEdge(thread float3& point, thread float3& n, thread const float3x3& pose, thread const float& freedom, thread float4& vertexColor, constant Placement& _257)
{
    float3 drop = ((vertexColor.xyz * 255.0) - float3(128.0, 0.0, 128.0)) * float3(0.00025000001187436282634735107421875, -0.00025000001187436282634735107421875, 0.00025000001187436282634735107421875);
    float3 carried = pose * drop;
    float span = length(drop);
    float3 down = -fast::normalize(float3(_257.matModel[0].y, _257.matModel[1].y, _257.matModel[2].y));
    float2 lag = float2(_257.fabricMotion[0], _257.fabricMotion[1]) + (float2(point.z, -point.x) * _257.fabricMotion[2u]);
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
        float3 _2626 = n;
        float _2632 = n.x;
        float _2636 = n.y;
        float2 _2640 = (float2(1.0) - abs(_2626.yx)) * float2((_2632 < 0.0) ? (-1.0) : 1.0, (_2636 < 0.0) ? (-1.0) : 1.0);
        n.x = _2640.x;
        n.y = _2640.y;
    }
    return fast::normalize(n);
}

static inline __attribute__((always_inline))
float3 formerPosition(thread float3& rested, thread const float3& folded, thread const int4& bone, constant Placement& _257, constant Draw& _369, thread float2& vertexTexCoord, thread float4& deltaA, thread float4& deltaB, thread float4& deltaC, thread float4& deltaD, thread float4& vertexBoneWeights, constant Former& _2478)
{
    if (_257.surface == 0)
    {
        return float3((_257.formerModel * float4(rested, 1.0)).xyz);
    }
    float4 shape = _2478.formerBlend - _369.blend;
    if (!skirted(_257, vertexTexCoord))
    {
        rested += ((((deltaA.xyz * shape.x) + (deltaB.xyz * shape.y)) + (deltaC.xyz * shape.z)) + (deltaD.xyz * shape.w));
    }
    float4x4 _2521 = _2478.formerJoints[bone.x] * vertexBoneWeights.x;
    float4x4 _2528 = _2478.formerJoints[bone.y] * vertexBoneWeights.y;
    float4x4 _2541 = float4x4(_2521[0] + _2528[0], _2521[1] + _2528[1], _2521[2] + _2528[2], _2521[3] + _2528[3]);
    float4x4 _2548 = _2478.formerJoints[bone.z] * vertexBoneWeights.z;
    float4x4 _2561 = float4x4(_2541[0] + _2548[0], _2541[1] + _2548[1], _2541[2] + _2548[2], _2541[3] + _2548[3]);
    float4x4 _2568 = _2478.formerJoints[bone.w] * vertexBoneWeights.w;
    float4x4 pose = float4x4(_2561[0] + _2568[0], _2561[1] + _2568[1], _2561[2] + _2568[2], _2561[3] + _2568[3]);
    return float3((_257.formerModel * float4(float3((pose * float4(rested, 1.0)).xyz) + folded, 1.0)).xyz);
}

static inline __attribute__((always_inline))
void spreadTuft(constant Placement& _257, thread float3& fiber, thread float3& offset, thread float2& uv, thread float3& former, thread float2& secondary)
{
    float3 across = cross(fiber, offset);
    across *= ((uv.x * length(_257.matModel[0].xyz)) / fast::max(length(across), 9.9999997473787516355514526367188e-06));
    offset += across;
    former += across;
    uv.x = (uv.x < 0.0) ? (-1.0) : 1.0;
    secondary = float2(1.0);
}

static inline __attribute__((always_inline))
float4 clipPosition(thread float4& p, constant Frame& _149)
{
    if (_149.pass == 1)
    {
        p.z = (p.z + p.w) * 0.5;
    }
    return p;
}

static inline __attribute__((always_inline))
float mirrorDistance(thread const float3& point, constant Frame& _149)
{
    bool _182 = _149.pass != 0;
    bool _192;
    if (!_182)
    {
        _192 = _149.reflectionPlane.y >= 0.0;
    }
    else
    {
        _192 = _182;
    }
    if (_192)
    {
        return 1.0;
    }
    if (any(_149.glass[0].xy != float2(0.0)))
    {
        return (dot(point.xz, _149.glass[0].xy) - _149.glass[0].z) - 0.0040000001899898052215576171875;
    }
    return ((point.y + _149.origin[1u]) - 0.02500000037252902984619140625) - _149.reflectionPlane.x;
}

vertex rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _149 [[buffer(0)]], constant Placement& _257 [[buffer(1)]], constant Former& _2478 [[buffer(2)]], constant Draw& _369 [[buffer(3)]])
{
    rpc_main_out out = {};
    float4 weather = _149.weatherHere;
    float thunder = _149.storm.w;
    bool _2691 = _257.surface == 1;
    bool _2697;
    if (_2691)
    {
        _2697 = _257.detail.w < 0.0;
    }
    else
    {
        _2697 = _2691;
    }
    bool underNet = _2697;
    bool _2701 = _257.surface == 1;
    bool _2707;
    if (_2701)
    {
        _2707 = _257.detail.x > 0.0;
    }
    else
    {
        _2707 = _2701;
    }
    bool _2715;
    if (_2707)
    {
        _2715 = all(_257.detail.yz == float2(0.0));
    }
    else
    {
        _2715 = _2707;
    }
    bool _2723;
    if (_2715)
    {
        _2723 = abs(in.vertexPosition.x) < 0.2800000011920928955078125;
    }
    else
    {
        _2723 = _2715;
    }
    bool held = _2723;
    float4 point = float4(in.vertexPosition, 1.0);
    float3 n = in.vertexNormal;
    out.fiber = float3(0.0);
    out.tint = in.vertexColor;
    float3 rested = in.vertexPosition;
    float3 folded = float3(0.0);
    if (_257.surface != 0)
    {
        if (!skirted(_257, in.vertexTexCoord))
        {
            float4 _2771 = point;
            float3 _2773 = _2771.xyz + ((((in.deltaA.xyz * _369.blend.x) + (in.deltaB.xyz * _369.blend.y)) + (in.deltaC.xyz * _369.blend.z)) + (in.deltaD.xyz * _369.blend.w));
            point.x = _2773.x;
            point.y = _2773.y;
            point.z = _2773.z;
            n += ((((in.normalA * _369.blend.x) + (in.normalB * _369.blend.y)) + (in.normalC * _369.blend.z)) + (in.normalD * _369.blend.w));
        }
        int _2806;
        if (_257.surface == 6)
        {
            _2806 = int(_257.detail.w);
        }
        else
        {
            _2806 = 0;
        }
        int coat = _2806;
        if ((coat == 3) || (coat > 127))
        {
            float2 lash = in.vertexTexCoord;
            if (in.vertexPosition.x < 0.0)
            {
                lash += float2(0.004350000061094760894775390625, -0.27011001110076904296875);
            }
            float x = lash.x - 0.36000001430511474609375;
            float tip = 1.0 - smoothstep(0.0350000001490116119384765625, 0.1550000011920928955078125, lash.y - ((1.12999999523162841796875 * x) * x));
            float _2852;
            if (coat > 127)
            {
                _2852 = 0.699999988079071044921875 * float(coat >> 7);
            }
            else
            {
                _2852 = 1.0;
            }
            float4 _2876 = point;
            float3 _2878 = _2876.xyz + (float3(0.00120000005699694156646728515625 * sign(in.vertexPosition.x), mix(0.0024999999441206455230712890625, -0.00150000001303851604461669921875, _369.blend.x), -0.001599999959580600261688232421875) * (tip * _2852));
            point.x = _2878.x;
            point.y = _2878.y;
            point.z = _2878.z;
        }
        bool _2896;
        if (underNet)
        {
            _2896 = ((-int(_257.detail.w)) & 255) == 64;
        }
        else
        {
            _2896 = underNet;
        }
        bool _2903;
        if (_2896)
        {
            _2903 = abs(point.x) < 0.2800000011920928955078125;
        }
        else
        {
            _2903 = _2896;
        }
        if (_2903)
        {
            float waist = 1.0 - smoothstep(0.0599999986588954925537109375, 0.20999999344348907470703125, abs(point.y - 0.980000019073486328125));
            float4 _2916 = point;
            float4 _2922 = point;
            float2 _2924 = _2922.xz - ((_2916.xz + float2(0.0, 0.026000000536441802978515625)) * (0.14000000059604644775390625 * waist));
            point.x = _2924.x;
            point.z = _2924.y;
        }
        int4 bone = int4(in.vertexBoneIndices);
        float4x4 _2940 = _369.joints[bone.x] * in.vertexBoneWeights.x;
        float4x4 _2947 = _369.joints[bone.y] * in.vertexBoneWeights.y;
        float4x4 _2960 = float4x4(_2940[0] + _2947[0], _2940[1] + _2947[1], _2940[2] + _2947[2], _2940[3] + _2947[3]);
        float4x4 _2967 = _369.joints[bone.z] * in.vertexBoneWeights.z;
        float4x4 _2980 = float4x4(_2960[0] + _2967[0], _2960[1] + _2967[1], _2960[2] + _2967[2], _2960[3] + _2967[3]);
        float4x4 _2987 = _369.joints[bone.w] * in.vertexBoneWeights.w;
        float4x4 pose = float4x4(_2980[0] + _2987[0], _2980[1] + _2987[1], _2980[2] + _2987[2], _2980[3] + _2987[3]);
        float4x4 plain = pose;
        float grip = 0.0;
        bool _3006 = _257.surface == 15;
        bool _3013;
        if (_3006)
        {
            _3013 = abs(_257.detail.y) > 1.0;
        }
        else
        {
            _3013 = _3006;
        }
        if (_3013)
        {
            float4 param = point;
            float3 param_1 = n;
            float4x4 param_2 = pose;
            int4 param_3 = bone;
            float _3024 = fastenJacket(param, param_1, param_2, param_3, in.vertexColor, _257, _369, in.vertexTexCoord, in.vertexBoneWeights);
            point = param;
            n = param_1;
            pose = param_2;
            grip = _3024;
        }
        float4 original = point;
        rested = point.xyz;
        point = pose * point;
        n = float3x3(pose[0].xyz, pose[1].xyz, pose[2].xyz) * n;
        if (skirted(_257, in.vertexTexCoord))
        {
            float4 param_4 = original;
            float4 param_5 = point;
            float3 param_6 = n;
            drape(param_4, param_5, param_6, _257, _369, in.vertexTexCoord, in.deltaA, in.vertexNormal, in.normalA, in.deltaB, in.deltaC, in.deltaD, in.normalC, in.normalB);
            point = param_5;
            n = param_6;
        }
        bool _3059 = _257.surface == 15;
        bool _3066;
        if (!_3059)
        {
            _3066 = _257.surface == 4;
        }
        else
        {
            _3066 = _3059;
        }
        bool _3072;
        if (_3066)
        {
            _3072 = in.vertexColor.y > 0.0;
        }
        else
        {
            _3072 = _3066;
        }
        bool _3078;
        if (_3072)
        {
            _3078 = in.vertexColor.y < 1.0;
        }
        else
        {
            _3078 = _3072;
        }
        if (_3078)
        {
            float3 param_7 = point.xyz;
            float3 param_8 = n;
            float3x3 param_9 = float3x3(pose[0].xyz, pose[1].xyz, pose[2].xyz);
            float param_10 = 1.0 - grip;
            hangEdge(param_7, param_8, param_9, param_10, in.vertexColor, _257);
            point.x = param_7.x;
            point.y = param_7.y;
            point.z = param_7.z;
            n = param_8;
        }
        folded = point.xyz - float3((plain * original).xyz);
        bool _3119 = _257.surface == 2;
        bool _3127;
        if (!_3119)
        {
            _3127 = _257.surface == 8;
        }
        else
        {
            _3127 = _3119;
        }
        if (_3127)
        {
            out.fiber = (float3x3(_257.matModel[0].xyz, _257.matModel[1].xyz, _257.matModel[2].xyz) * float3x3(pose[0].xyz, pose[1].xyz, pose[2].xyz)) * ((in.vertexColor.xyz * 2.0) - float3(1.0));
            out.tint.w = fast::min(1.0, length((in.vertexColor.xyz * 2.0) - float3(1.0)));
        }
        if (_257.surface == 19)
        {
            float2 param_11 = in.vertexTexCoord2;
            out.fiber = fast::normalize((float3x3(_257.matModel[0].xyz, _257.matModel[1].xyz, _257.matModel[2].xyz) * float3x3(pose[0].xyz, pose[1].xyz, pose[2].xyz)) * tuftDirection(param_11));
        }
    }
    out.rest = in.vertexPosition;
    out.offset = float3((_257.matModel * point).xyz);
    out.normal = float3x3(_257.matModel[0].xyz, _257.matModel[1].xyz, _257.matModel[2].xyz) * n;
    float3 _3218;
    if (_149.tracking > 0.0)
    {
        float3 param_12 = rested;
        float3 param_13 = folded;
        int4 param_14 = int4(in.vertexBoneIndices);
        float3 _3228 = formerPosition(param_12, param_13, param_14, _257, _369, in.vertexTexCoord, in.deltaA, in.deltaB, in.deltaC, in.deltaD, in.vertexBoneWeights, _2478);
        _3218 = _3228;
    }
    else
    {
        _3218 = out.offset;
    }
    out.former = _3218;
    out.uv = in.vertexTexCoord;
    out.secondary = in.vertexTexCoord2;
    if (_257.surface == 19)
    {
        spreadTuft(_257, out.fiber, out.offset, out.uv, out.former, out.secondary);
    }
    float4 param_15 = _149.viewProjection * float4(out.offset, 1.0);
    float4 _3253 = clipPosition(param_15, _149);
    out.gl_Position = _3253;
    bool _3258 = _257.surface == 15;
    bool _3268;
    if (_3258)
    {
        _3268 = all(_257.detail.xyz == float3(1.0, 0.0, 0.0));
    }
    else
    {
        _3268 = _3258;
    }
    bool stitched = _3268;
    bool _3273 = (underNet || stitched) || held;
    bool _3279;
    if (_3273)
    {
        _3279 = _149.pass != 1;
    }
    else
    {
        _3279 = _3273;
    }
    if (_3279)
    {
        float _3284;
        if (held)
        {
            _3284 = 2.0 * _257.detail.x;
        }
        else
        {
            _3284 = 9.0;
        }
        float seam = _3284;
        float _3295;
        if (stitched)
        {
            _3295 = 0.0199999995529651641845703125;
        }
        else
        {
            _3295 = 0.026000000536441802978515625 * (1.0 - smoothstep(seam - 0.02999999932944774627685546875, seam, in.vertexPosition.y));
        }
        float depth = _3295;
        bool _3314;
        if (held)
        {
            _3314 = _257.detail.x == 1.0;
        }
        else
        {
            _3314 = held;
        }
        if (_3314)
        {
            depth *= smoothstep(1.019999980926513671875, 1.10000002384185791015625, in.vertexPosition.y);
        }
        float4 behind = _149.viewProjection * float4(out.offset + (fast::normalize(out.offset) * depth), 1.0);
        out.gl_Position.z = (behind.z * out.gl_Position.w) / behind.w;
    }
    float3 param_16 = out.offset;
    out.gl_ClipDistance[0] = mirrorDistance(param_16, _149);
    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
    return out;
}
