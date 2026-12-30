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
};

struct Lamp
{
    float3 position;
    float core;
    float3 light;
    float edge;
    float place;
    float shade;
    float halo;
    float distant;
};

struct Spot
{
    packed_float3 axis;
    float stop;
    float slope;
    float lift;
    float twin;
    float picture;
    float shade;
    float range;
    float2 right;
};

struct Lamp_1
{
    packed_float3 position;
    float core;
    packed_float3 light;
    float edge;
    float place;
    float shade;
    float halo;
    float distant;
};

struct Lamps
{
    float4 lampGrid[2];
    Spot spots[24];
    Lamp_1 lamp[1];
};

struct rpc_main_out
{
    float2 corner [[user(locn0)]];
    float3 glow [[user(locn1)]];
    float spread [[user(locn2)]];
    float remote [[user(locn3)]];
    float4 gl_Position [[position]];
    float gl_ClipDistance [[clip_distance]] [1];
    float gl_ClipDistance_0 [[user(clip0)]];
};

static inline __attribute__((always_inline))
bool submerged(constant Frame& _62)
{
    return _62.fogDistance < 0.0;
}

static inline __attribute__((always_inline))
float airDensity(thread const float4& sky, constant Frame& _62)
{
    float _387;
    if (_62.fogDistance > 0.0)
    {
        _387 = _62.fogDistance;
    }
    else
    {
        _387 = 3140.0;
    }
    float reach = _387;
    return (((0.0003600000054575502872467041015625 * (3140.0 / reach)) * (1.0 + (0.699999988079071044921875 * _62.duskGlow.w))) + (0.001550000044517219066619873046875 * sky.y)) + (((0.02099999971687793731689453125 * sky.z) * sky.z) * sky.z);
}

static inline __attribute__((always_inline))
float2 crossedFronts(thread const float3& ray, thread const float& reach, constant Frame& _62)
{
    float2 sum = float2(0.0);
    float level0 = fast::max(length(ray.xz), 0.001000000047497451305389404296875);
    float2 ahead = ray.xz / float2(level0);
    float2 roof = float2(1290.0 / (fast::max(ray.y, 0.0) + 0.100000001490116119384765625), 1000000.0);
    float2 floors = float2(0.0);
    if (ray.y > 0.0)
    {
        roof.y = (fast::max(150.0 - _62.eye[1u], 0.0) / ray.y) * level0;
    }
    else
    {
        floors.y = (fast::max(_62.eye[1u] - 150.0, 0.0) / fast::max(-ray.y, 9.9999997473787516355514526367188e-05)) * level0;
    }
    float2 last = fast::min(roof, float2(reach * level0));
    for (int i = 0; i < _62.frontCount; i++)
    {
        float4 spot = _62.front[3 * i];
        float2 from = (float2(_62.eye[0], _62.eye[2]) - spot.xy) / float2(spot.z);
        float middle = -dot(from, ahead);
        float miss2 = dot(from, from) - (middle * middle);
        if (miss2 >= 1.0)
        {
            continue;
        }
        float wide = sqrt(1.0 - miss2);
        float2 a = fast::clamp(floors / float2(spot.z), float2(middle - wide), float2(middle + wide)) - float2(middle);
        float2 b = fast::clamp(last / float2(spot.z), float2(middle - wide), float2(middle + wide)) - float2(middle);
        float2 depth = (fast::max(((b - a) * (1.0 - miss2)) - ((((b * b) * b) - ((a * a) * a)) / float2(3.0)), float2(0.0)) * spot.z) / float2(level0);
        float distant = fast::max(middle - wide, 0.0) * spot.z;
        float2 share = _62.front[(3 * i) + 2].yz;
        sum += ((float2(share.x, (share.y * share.y) * share.y) * depth) * exp((-0.0001599999959580600261688232421875) * distant));
    }
    return sum;
}

static inline __attribute__((always_inline))
float daylight(constant Frame& _62)
{
    return smoothstep(-0.1500000059604644775390625, 0.20999999344348907470703125, _62.skySun.y);
}

static inline __attribute__((always_inline))
float3 greyColor(constant Frame& _62)
{
    return mix(float3(0.008000000379979610443115234375, 0.010999999940395355224609375, 0.0170000009238719940185546875), float3(0.569999992847442626953125, 0.62999999523162841796875, 0.680000007152557373046875), float3(daylight(_62)));
}

static inline __attribute__((always_inline))
float veilAlong(thread const float3& ray, thread const float& distanceToEye, constant Frame& _62, thread float& veil, thread float3& veilLight)
{
    if (_62.frontCount == 0)
    {
        return 0.0;
    }
    float3 param = ray;
    float param_1 = distanceToEye;
    float2 thick = crossedFronts(param, param_1, _62) * mix(float2(0.00340000004507601261138916015625, 0.006000000052154064178466796875), float2(0.001550000044517219066619873046875, 0.02099999971687793731689453125), _62.weatherHere.yz);
    float sum = thick.x + thick.y;
    if (sum < 9.9999997473787516355514526367188e-05)
    {
        return 0.0;
    }
    veilLight = (greyColor(_62) * ((mix(0.4600000083446502685546875, 0.75, _62.weatherHere.y) * thick.x) + (mix(1.4500000476837158203125, 1.10000002384185791015625, _62.weatherHere.z) * thick.y))) / float3(sum);
    veil = 1.0 - exp(-sum);
    return sum;
}

static inline __attribute__((always_inline))
float3 hazeAt(thread const float& distanceToEye, constant Frame& _62, thread float& veil, thread float3& veilLight, thread float3& position)
{
    if (submerged(_62))
    {
        float d = distanceToEye / (-_62.fogDistance);
        float3 transmission = exp(float3(-3.900000095367431640625, -1.5, -1.17999994754791259765625) * d);
        return float3(1.0) - (transmission * (1.0 - smoothstep(0.37999999523162841796875, 1.0, d)));
    }
    float fog = _62.baseWeather.z;
    float _519;
    if (_62.fogDistance > 0.0)
    {
        _519 = _62.fogDistance;
    }
    else
    {
        _519 = 3140.0;
    }
    float reach = _519;
    float4 param = _62.baseWeather;
    float density = airDensity(param, _62);
    float2 ends = fast::max(float2(position.y, _62.eye[1u]), float2(0.0));
    float2 low = exp(ends * (-0.006000000052154064178466796875));
    float layer = ((low.x + low.y) + (4.0 * sqrt(low.x * low.y))) / 6.0;
    density *= mix(1.0, fast::max(0.4199999868869781494140625, layer), fog);
    float3 scatter = mix(float3(0.7200000286102294921875, 1.0, 1.41999995708465576171875), float3(1.0), float3(fast::clamp(fog + _62.baseWeather.y, 0.0, 1.0)));
    float way = fast::max(0.0, distanceToEye - 3.0);
    float3 param_1 = fast::normalize(position - float3(_62.eye));
    float param_2 = way;
    float _593 = veilAlong(param_1, param_2, _62, veil, veilLight);
    float curtain = _593;
    veil = fast::max(veil, curtain / ((curtain + (way * density)) + 9.9999997473787516355514526367188e-05));
    float3 fade = float3(1.0) - exp((scatter * ((-way) * density)) - float3(curtain));
    return mix(fade, float3(1.0), float3(smoothstep(0.4600000083446502685546875 * reach, reach, distanceToEye)));
}

static inline __attribute__((always_inline))
float mirrorDistance(thread const float3& point, constant Frame& _62)
{
    bool _311 = _62.pass != 0;
    bool _319;
    if (!_311)
    {
        _319 = _62.reflectionPlane.y >= 0.0;
    }
    else
    {
        _319 = _311;
    }
    if (_319)
    {
        return 1.0;
    }
    if (any(_62.glass[0].xy != float2(0.0)))
    {
        return (dot(point.xz, _62.glass[0].xy) - _62.glass[0].z) - 0.0040000001899898052215576171875;
    }
    return ((point.y + _62.origin[1u]) - 0.02500000037252902984619140625) - _62.reflectionPlane.x;
}

vertex rpc_main_out rpc_main(constant Frame& _62 [[buffer(0)]], const device Lamps& _637 [[buffer(1)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])
{
    rpc_main_out out = {};
    float4 weather = _62.weatherHere;
    float thunder = _62.storm.w;
    float veil = 0.0;
    float3 veilLight = float3(0.0);
    Lamp source;
    source.position = float3(_637.lamp[int(gl_InstanceIndex)].position);
    source.core = _637.lamp[int(gl_InstanceIndex)].core;
    source.light = float3(_637.lamp[int(gl_InstanceIndex)].light);
    source.edge = _637.lamp[int(gl_InstanceIndex)].edge;
    source.place = _637.lamp[int(gl_InstanceIndex)].place;
    source.shade = _637.lamp[int(gl_InstanceIndex)].shade;
    source.halo = _637.lamp[int(gl_InstanceIndex)].halo;
    source.distant = _637.lamp[int(gl_InstanceIndex)].distant;
    out.corner = (float2(float(int(gl_VertexIndex) & 1), float(int(gl_VertexIndex) >> 1)) * 2.0) - float2(1.0);
    float3 position = source.position;
    float3 ray = position - float3(_62.eye);
    float dist = length(ray);
    out.spread = fast::clamp(weather.z + (0.3499999940395355224609375 * weather.y), 0.0, 1.0);
    out.remote = smoothstep(70.0, 150.0, dist);
    float size = fast::max(mix(1.2000000476837158203125, 2.599999904632568359375, out.spread), 0.007000000216066837310791015625 * dist) * source.halo;
    float param = dist;
    float3 _724 = hazeAt(param, _62, veil, veilLight, position);
    out.glow = ((source.light * mix(1.0, _62.skySun.w, source.distant)) * (float3(1.0) - _724)) * fast::min(1.0, 1100.0 / dist);
    float4 center = _62.viewProjection * float4((position - float3(_62.origin)) - ((ray / float3(dist)) * 0.4000000059604644775390625), 1.0);
    float2 focal = float2(length(float3(_62.viewProjection[0].x, _62.viewProjection[1].x, _62.viewProjection[2].x)), length(float3(_62.viewProjection[0].y, _62.viewProjection[1].y, _62.viewProjection[2].y)));
    out.gl_Position = center + float4((out.corner * size) * focal, 0.0, 0.0);
    float3 param_1 = position - float3(_62.origin);
    out.gl_ClipDistance[0] = mirrorDistance(param_1, _62);
    float3 sunLight;
    float3 domeLight;
    float3 airLight;
    float3 zenithLight;
    float3 emberLight;
    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
    return out;
}
