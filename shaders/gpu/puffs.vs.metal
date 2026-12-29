#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

template <typename T>
static inline depth2d<T> spvDepthCast(texture2d<T> t)
{
    return reinterpret_cast<thread const depth2d<T> &>(t);
}

template <typename T>
static inline depth2d_array<T> spvDepthCast(texture2d_array<T> t)
{
    return reinterpret_cast<thread const depth2d_array<T> &>(t);
}

template <typename T>
static inline depthcube<T> spvDepthCast(texturecube<T> t)
{
    return reinterpret_cast<thread const depthcube<T> &>(t);
}

template <typename T>
static inline depthcube_array<T> spvDepthCast(texturecube_array<T> t)
{
    return reinterpret_cast<thread const depthcube_array<T> &>(t);
}

struct Spot
{
    float3 axis;
    float stop;
    float slope;
    float lift;
    float twin;
    float picture;
    float shade;
    float range;
    float2 right;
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
    float4 weather;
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
    float4 glass[2];
    float4 billowView[2];
    float4 storm;
    float relief;
    float4 contact[64];
};

struct Spot_1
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

struct Lamp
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
    Spot_1 spots[24];
    Lamp lamp[1];
};

struct Draw
{
    int lampCount;
};

struct Puffs
{
    float4 puffs[1];
};

struct rpc_main_out
{
    float2 corner [[user(locn0)]];
    float2 grain [[user(locn1)]];
    float3 lit [[user(locn2)]];
    float cover [[user(locn3)]];
    float away [[user(locn4)]];
    float depth [[user(locn5)]];
    float grit [[user(locn6)]];
    float near [[user(locn7)]];
    float4 gl_Position [[position]];
    float gl_ClipDistance [[clip_distance]] [1];
    float gl_ClipDistance_0 [[user(clip0)]];
};

static inline __attribute__((always_inline))
float puddleAt(thread const float2& place, constant Frame& _323, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float pool = (0.699999988079071044921875 * noiseMap.sample(noiseMapSmplr, fract(place * 0.05200000107288360595703125), level(2.0)).x) + (0.300000011920928955078125 * noiseMap.sample(noiseMapSmplr, fract(place * 0.17000000178813934326171875), level(2.0)).w);
    return smoothstep(0.4699999988079071044921875, 0.550000011920928955078125, pool) * smoothstep(0.3499999940395355224609375, 1.0, _323.weather.w);
}

static inline __attribute__((always_inline))
float breeze(constant Frame& _323)
{
    return ((0.319999992847442626953125 + (0.25 * _323.weather.x)) + (0.430000007152557373046875 * _323.weather.y)) + (0.550000011920928955078125 * _323.storm.w);
}

static inline __attribute__((always_inline))
float gustPhase(thread const float2& place, thread const float& seconds)
{
    return dot(place, float2(0.0439999997615814208984375, -0.0130000002682209014892578125)) + (1.4900000095367431640625 * seconds);
}

static inline __attribute__((always_inline))
float carried(thread const float2& place, thread const float& now, thread const float& seconds)
{
    float then = now - seconds;
    float2 param = place;
    float param_1 = then;
    float2 param_2 = place;
    float param_3 = now;
    float2 phase = float2(gustPhase(param, param_1), gustPhase(param_2, param_3));
    float2 slow = cos(phase);
    float2 quick = cos((phase * 1.730000019073486328125) - (float2(then, now) * 0.800000011920928955078125));
    return ((0.64999997615814208984375 * seconds) + (0.14765100181102752685546875 * (slow.x - slow.y))) + (0.073128201067447662353515625 * (quick.x - quick.y));
}

static inline __attribute__((always_inline))
float chance(thread const float& seed)
{
    return fract(sin(seed) * 4375.85009765625);
}

static inline __attribute__((always_inline))
float3 sunColor(constant Frame& _323)
{
    float height = fast::max(_323.skySun.y, 0.0);
    float path = (1.0 / (height + (0.02500000037252902984619140625 * exp((-11.0) * height)))) - 1.0;
    float3 day = float3(3.0, 2.8599998950958251953125, 2.61999988555908203125) * exp(float3(0.039999999105930328369140625, 0.087999999523162841796875, 0.185000002384185791015625) * (-path));
    float3 key = (day * smoothstep(0.0, 0.07500000298023223876953125, _323.skySun.y)) + (float3(0.1500000059604644775390625, 0.22200000286102294921875, 0.3449999988079071044921875) * smoothstep(0.0199999995529651641845703125, 0.300000011920928955078125, -_323.skySun.y));
    return (key * (1.0 - (0.949999988079071044921875 * _323.weather.x))) * (1.0 - (0.75 * _323.weather.z));
}

static inline __attribute__((always_inline))
float daylight(constant Frame& _323)
{
    return smoothstep(-0.1500000059604644775390625, 0.20999999344348907470703125, _323.skySun.y);
}

static inline __attribute__((always_inline))
float dusk(constant Frame& _323)
{
    return (1.0 - smoothstep(0.0, (_323.skySun.y > 0.0) ? 0.4600000083446502685546875 : 0.17000000178813934326171875, abs(_323.skySun.y))) * (1.0 - _323.weather.x);
}

static inline __attribute__((always_inline))
float twilight(constant Frame& _323)
{
    return ((1.0 - smoothstep(-0.100000001490116119384765625, 0.100000001490116119384765625, _323.skySun.y)) * smoothstep(-0.37999999523162841796875, -0.07999999821186065673828125, _323.skySun.y)) * (1.0 - _323.weather.z);
}

static inline __attribute__((always_inline))
float gloom(constant Frame& _323)
{
    return 1.0 - (0.449999988079071044921875 * _323.storm.w);
}

static inline __attribute__((always_inline))
float3 flashLight(constant Frame& _323)
{
    return float3(0.4199999868869781494140625, 0.5, 0.7200000286102294921875) * _323.storm.z;
}

static inline __attribute__((always_inline))
float3 domeColor(constant Frame& _323)
{
    float day = daylight(_323);
    float3 clear = (mix(float3(0.0280000008642673492431640625, 0.0439999997615814208984375, 0.09399999678134918212890625), float3(0.449999988079071044921875, 0.5299999713897705078125, 0.660000026226043701171875), float3(day)) + (float3(0.104999996721744537353515625, 0.02999999932944774627685546875, 0.01200000010430812835693359375) * dusk(_323))) + (float3(0.0500000007450580596923828125, 0.092000000178813934326171875, 0.20499999821186065673828125) * twilight(_323));
    float3 cover = mix(float3(0.04500000178813934326171875, 0.056000001728534698486328125, 0.07999999821186065673828125), float3(0.7200000286102294921875, 0.7599999904632568359375, 0.819999992847442626953125), float3(day));
    return ((mix(clear, cover, float3(fast::max(_323.weather.x, 0.699999988079071044921875 * _323.weather.z))) * (1.0 - (0.2199999988079071044921875 * _323.weather.y))) * gloom(_323)) + flashLight(_323);
}

static inline __attribute__((always_inline))
float3 horizonColor(constant Frame& _323)
{
    float day = daylight(_323);
    float3 clear = (mix(float3(0.00650000013411045074462890625, 0.01200000010430812835693359375, 0.02899999916553497314453125), float3(0.579999983310699462890625, 0.920000016689300537109375, 1.2799999713897705078125), float3(day)) + ((float3(0.4199999868869781494140625, 0.100000001490116119384765625, -0.1599999964237213134765625) * dusk(_323)) * day)) + (float3(0.0949999988079071044921875, 0.13500000536441802978515625, 0.23499999940395355224609375) * twilight(_323));
    float3 cover = mix(float3(0.008000000379979610443115234375, 0.010999999940395355224609375, 0.0170000009238719940185546875), float3(0.569999992847442626953125, 0.62999999523162841796875, 0.680000007152557373046875), float3(day));
    return (mix(clear, cover, float3(fast::clamp((_323.weather.x * 0.85000002384185791015625) + (_323.weather.z * 0.5), 0.0, 1.0))) * (1.0 - (0.25 * _323.weather.y))) * gloom(_323);
}

static inline __attribute__((always_inline))
float3 zenithColor(constant Frame& _323)
{
    float3 clear = mix(float3(0.001599999959580600261688232421875, 0.00319999991916120052337646484375, 0.011500000022351741790771484375), float3(0.02999999932944774627685546875, 0.2150000035762786865234375, 0.7400000095367431640625), float3(daylight(_323))) + (float3(0.01200000010430812835693359375, 0.034000001847743988037109375, 0.119999997317790985107421875) * twilight(_323));
    return mix(clear, horizonColor(_323) * 0.89999997615814208984375, float3(fast::max(smoothstep(0.3499999940395355224609375, 1.0, _323.weather.x), 0.800000011920928955078125 * _323.weather.z)));
}

static inline __attribute__((always_inline))
void setDaylight(constant Frame& _323, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& zenithLight)
{
    sunLight = sunColor(_323);
    domeLight = domeColor(_323);
    airLight = horizonColor(_323);
    zenithLight = zenithColor(_323);
}

static inline __attribute__((always_inline))
float layerAt(thread const float& height)
{
    float fine = 29.25;
    float gap = 3.75;
    return ((fast::min(height, fine) / 1.5) + fast::clamp((height - fine) / gap, 0.0, 1.0)) + (fast::max((height - fine) - gap, 0.0) / 6.0);
}

static inline __attribute__((always_inline))
float2 surroundings(thread const float3& n, constant Frame& _323, thread float3& position, texture3d<float> skyVolume, sampler skyVolumeSmplr)
{
    if (_323.skylight.w == 0.0)
    {
        return float2(1.0, 0.0);
    }
    float3 place = (position - _323.skylight.xyz) + (n * 1.2000000476837158203125);
    float param = place.y;
    float layer = layerAt(param);
    float2 q = place.xz / float2(144.0);
    float2 border = fast::min(q, float2(1.0) - q) * 8.0;
    float inside = fast::clamp(fast::min(fast::min(border.x, border.y), fast::min(layer / 2.0, (36.0 - layer) / 3.0)), 0.0, 1.0);
    return mix(float2(1.0, 0.0), skyVolume.sample(skyVolumeSmplr, float3(q, layer / 36.0), level(0.0)).xy, float2(inside));
}

static inline __attribute__((always_inline))
float gorge(thread const float2& around, thread const float& dist)
{
    float depth = 1.0 - smoothstep(0.119999997317790985107421875, 0.519999980926513671875, around.x);
    return 1.0 - (((0.5 * depth) * (1.0 - around.y)) * (1.0 - smoothstep(24.0, 72.0, dist)));
}

static inline __attribute__((always_inline))
float2 renderUV(thread float2& uv)
{
    uv.y = 1.0 - uv.y;
    return uv;
}

static inline __attribute__((always_inline))
float tent(thread float3& q, thread const float& layer, thread const float& texel, texture2d_array<float> shadowMap, sampler shadowMapSmplr)
{
    float2 param = q.xy;
    float2 _842 = renderUV(param);
    q.x = _842.x;
    q.y = _842.y;
    float2 grid = floor((q.xy / float2(texel)) + float2(0.5));
    float2 s = ((q.xy / float2(texel)) + float2(0.5)) - grid;
    float2 corner = (grid - float2(0.5)) * texel;
    float3 wx = float3(4.0 - (3.0 * s.x), 7.0, 1.0 + (3.0 * s.x));
    float3 wy = float3(4.0 - (3.0 * s.y), 7.0, 1.0 + (3.0 * s.y));
    float3 x = (float3(((3.0 - (2.0 * s.x)) / wx.x) - 2.0, (3.0 + s.x) / wx.y, (s.x / wx.z) + 2.0) * texel) + float3(corner.x);
    float3 y = (float3(((3.0 - (2.0 * s.y)) / wy.x) - 2.0, (3.0 + s.y) / wy.y, (s.y / wy.z) + 2.0) * texel) + float3(corner.y);
    float sum = 0.0;
    for (int j = 0; j < 3; j++)
    {
        float4 _973 = float4(x.x, y[j], layer, q.z);
        float4 _985 = float4(x.y, y[j], layer, q.z);
        float4 _997 = float4(x.z, y[j], layer, q.z);
        float3 row = float3(spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _973.xy, uint(rint(_973.z)), _973.w, level(0.0)), spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _985.xy, uint(rint(_985.z)), _985.w, level(0.0)), spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _997.xy, uint(rint(_997.z)), _997.w, level(0.0)));
        sum += (wy[j] * dot(row, wx));
    }
    return sum / 144.0;
}

static inline __attribute__((always_inline))
float cloudEdge(constant Frame& _323)
{
    return mix(0.555000007152557373046875, 0.300000011920928955078125, _323.weather.x);
}

static inline __attribute__((always_inline))
float2 cloudDrift(thread const float2& from, thread const float& moment)
{
    return (from * 0.00120000005699694156646728515625) + (float2(0.01200000010430812835693359375, 0.0040000001899898052215576171875) * moment);
}

static inline __attribute__((always_inline))
float2 cloudsAlong(thread const float3& ray, thread const float2& from, constant Frame& _323)
{
    float2 param = from;
    float param_1 = _323.time;
    return (ray.xz * (1.5499999523162841796875 / (ray.y + 0.100000001490116119384765625))) + cloudDrift(param, param_1);
}

static inline __attribute__((always_inline))
float cloudBody(thread const float2& p, thread float2& drift, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float bank = noiseMap.sample(noiseMapSmplr, (p * 0.046999998390674591064453125), level(0.0)).x;
    drift = p + float2(0.550000011920928955078125 * (bank - 0.5));
    float heap = noiseMap.sample(noiseMapSmplr, ((drift * 0.1019999980926513671875) + float2(0.310000002384185791015625)), level(0.0)).x;
    float billow = abs((2.0 * noiseMap.sample(noiseMapSmplr, ((drift * 0.09399999678134918212890625) - float2(0.17000000178813934326171875)), level(0.0)).w) - 1.0);
    return ((0.5 * bank) + (0.3400000035762786865234375 * heap)) + (0.17000000178813934326171875 * billow);
}

static inline __attribute__((always_inline))
float cloudAt(thread const float2& p, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float2 param = p;
    float2 param_1;
    float _735 = cloudBody(param, param_1, noiseMap, noiseMapSmplr);
    float2 drift = param_1;
    float body = _735;
    return body + (0.100000001490116119384765625 * noiseMap.sample(noiseMapSmplr, ((drift * 0.38999998569488525390625) + float2(0.62999999523162841796875)), level(0.0)).w);
}

static inline __attribute__((always_inline))
float cloudLight(constant Frame& _323, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position)
{
    float open = 1.0 - smoothstep(0.550000011920928955078125, 1.0, _323.weather.x);
    bool _793 = (_323.cloudShade * open) <= 0.0;
    bool _801;
    if (!_793)
    {
        _801 = _323.sun[1u] <= 0.0199999995529651641845703125;
    }
    else
    {
        _801 = _793;
    }
    if (_801)
    {
        return 1.0;
    }
    float edge = cloudEdge(_323);
    float3 param = float3(_323.sun);
    float2 param_1 = position.xz;
    float2 param_2 = cloudsAlong(param, param_1, _323);
    float cover = smoothstep(edge - 0.0599999986588954925537109375, edge + 0.070000000298023223876953125, cloudAt(param_2, noiseMap, noiseMapSmplr));
    return 1.0 - (((_323.cloudShade * open) * smoothstep(0.0199999995529651641845703125, 0.1500000059604644775390625, _323.sun[1u])) * cover);
}

static inline __attribute__((always_inline))
float sunlight(thread const float3& n, constant Frame& _323, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, texture2d_array<float> shadowMap, sampler shadowMapSmplr, thread float3& offset)
{
    float light = 0.0;
    float open = 1.0;
    for (int i = 0; (i < 3) && (open > 0.0040000001899898052215576171875); i++)
    {
        float4 scale = _323.cascade[i];
        if (scale.w == 0.0)
        {
            continue;
        }
        float3 q = (_323.shadowMatrix[i] * float4(offset + ((n * scale.x) * 1.5), 1.0)).xyz;
        float2 border = abs(q.xy - float2(0.5));
        float edge = fast::max(border.x, border.y);
        if (edge > 0.49500000476837158203125)
        {
            continue;
        }
        q.z -= ((scale.x * 0.699999988079071044921875) / scale.z);
        float share = open * (1.0 - smoothstep(0.4199999868869781494140625, 0.4900000095367431640625, edge));
        float3 param = q;
        float param_1 = float(i);
        float param_2 = scale.y;
        float _1107 = tent(param, param_1, param_2, shadowMap, shadowMapSmplr);
        light += (share * _1107);
        open -= share;
    }
    return (light + open) * cloudLight(_323, noiseMap, noiseMapSmplr, position);
}

static inline __attribute__((always_inline))
float3 daylightIn(thread const float3& outward, thread const float3& ray, constant Frame& _323, thread float3& sunLight, thread float3& domeLight, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, texture2d_array<float> shadowMap, sampler shadowMapSmplr, thread float3& offset, texture3d<float> skyVolume, sampler skyVolumeSmplr, thread float& away)
{
    float wrap = 0.62000000476837158203125 + (0.37999999523162841796875 * dot(outward, float3(_323.sun)));
    float through = powr(fast::max(dot(ray, float3(_323.sun)), 0.0), 6.0);
    float3 param = float3(0.0);
    float2 param_1 = surroundings(param, _323, position, skyVolume, skyVolumeSmplr);
    float param_2 = away;
    float3 dome = (domeLight * (0.800000011920928955078125 + (0.20000000298023223876953125 * outward.y))) * gorge(param_1, param_2);
    float3 param_3 = float3(0.0);
    return dome + ((sunLight * sunlight(param_3, _323, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr, offset)) * ((0.62000000476837158203125 * wrap) + (0.449999988079071044921875 * through)));
}

static inline __attribute__((always_inline))
float spotLobe(thread const float3& ray, thread const Spot& spot, thread const float3& right, thread const float3& up)
{
    float depth = dot(ray, spot.axis);
    if (depth <= 0.0199999995529651641845703125)
    {
        return 0.0;
    }
    float2 at = float2(dot(ray, right), dot(ray, up)) / float2(depth);
    float aside = abs(at.x) / spot.slope;
    if (spot.lift > spot.slope)
    {
        float away = length(at) / spot.slope;
        return exp(((-2.0) * away) * away) * (1.0 - smoothstep(0.699999988079071044921875, 1.0, away));
    }
    float below = (spot.lift + (0.2199999988079071044921875 * fast::clamp(at.x, 0.0, 0.23999999463558197021484375))) - at.y;
    float beam = (exp(((-11.0) * fast::max(below, 0.0)) - ((2.2000000476837158203125 * aside) * aside)) * depth) / (depth + 10.0);
    return (smoothstep(-0.0040000001899898052215576171875, 0.01400000043213367462158203125, below) * beam) * (1.0 - smoothstep(0.75, 1.0, aside));
}

static inline __attribute__((always_inline))
float twinLobe(thread const float3& ray, thread const Spot& spot, thread const float3& right, thread const float3& up)
{
    float3 param = ray + (right * spot.twin);
    Spot param_1 = spot;
    float3 param_2 = right;
    float3 param_3 = up;
    float3 param_4 = ray - (right * spot.twin);
    Spot param_5 = spot;
    float3 param_6 = right;
    float3 param_7 = up;
    return 0.5 * (spotLobe(param, param_1, param_2, param_3) + spotLobe(param_4, param_5, param_6, param_7));
}

static inline __attribute__((always_inline))
float coneIn(thread const int& i, thread const float3& path, const device Lamps& _1563)
{
    if (_1563.lamp[i].place > (-1.5))
    {
        return 1.0;
    }
    int _1576 = int((-1.5) - _1563.lamp[i].place);
    Spot spot;
    spot.axis = float3(_1563.spots[_1576].axis);
    spot.stop = _1563.spots[_1576].stop;
    spot.slope = _1563.spots[_1576].slope;
    spot.lift = _1563.spots[_1576].lift;
    spot.twin = _1563.spots[_1576].twin;
    spot.picture = _1563.spots[_1576].picture;
    spot.shade = _1563.spots[_1576].shade;
    spot.range = _1563.spots[_1576].range;
    spot.right = _1563.spots[_1576].right;
    float3 right = float3(spot.right.x, 0.0, spot.right.y);
    float3 up = cross(right, spot.axis);
    float open = 1.0 - smoothstep(spot.stop + 0.300000011920928955078125, spot.stop + 0.60000002384185791015625, dot(path, spot.axis));
    float3 param = path;
    Spot param_1 = spot;
    float3 param_2 = right;
    float3 param_3 = up;
    return open * fast::max(twinLobe(param, param_1, param_2, param_3) - 0.00200000009499490261077880859375, 0.0);
}

static inline __attribute__((always_inline))
float3 lampsIn(thread const float3& outward, thread const float3& ray, thread float3& position, const device Lamps& _1563, constant Draw& _1649)
{
    float3 sum = float3(0.0);
    float _1712;
    for (int i = 0; i < _1649.lampCount; i++)
    {
        float3 path = float3(_1563.lamp[i].position) - position;
        float d2 = dot(path, path);
        float edge = d2 * _1563.lamp[i].edge;
        bool cone = _1563.lamp[i].place < (-1.5);
        bool _1677 = edge >= 1.0;
        bool _1688;
        if (!_1677)
        {
            _1688 = (_1563.lamp[i].halo == 0.0) && (!cone);
        }
        else
        {
            _1688 = _1677;
        }
        if (_1688)
        {
            continue;
        }
        float falloff = 1.0 - (edge * edge);
        float _inverse = rsqrt(fast::max(d2, 9.9999997473787516355514526367188e-05));
        float wrap = 0.62000000476837158203125 + ((0.37999999523162841796875 * dot(outward, path)) * _inverse);
        if (cone)
        {
            _1712 = powr(fast::max(dot(ray, path) * _inverse, 0.0), 6.0);
        }
        else
        {
            _1712 = 0.0;
        }
        float through = _1712;
        int param = i;
        float3 param_1 = -path;
        sum += (float3(_1563.lamp[i].light) * (((((1.60000002384185791015625 * (wrap + through)) * falloff) * falloff) * coneIn(param, param_1, _1563)) / (1.0 + (d2 * _1563.lamp[i].core))));
    }
    return sum;
}

static inline __attribute__((always_inline))
bool submerged(constant Frame& _323)
{
    return _323.fogDistance < 0.0;
}

static inline __attribute__((always_inline))
float3 flashGlow(thread const float3& ray, constant Frame& _323)
{
    if (_323.storm.z <= 0.0)
    {
        return float3(0.0);
    }
    float3 strike = fast::normalize(float3(_323.storm.x - _323.eye[0u], 420.0, _323.storm.y - _323.eye[2u]));
    float toward = fast::max(dot(ray, strike), 0.0);
    return flashLight(_323) * ((0.300000011920928955078125 + ((0.449999988079071044921875 * toward) * toward)) + (1.60000002384185791015625 * powr(toward, 14.0)));
}

static inline __attribute__((always_inline))
float3 airColor(thread const float3& ray, constant Frame& _323, thread float3& sunLight, thread float3& airLight)
{
    if (submerged(_323))
    {
        float sky = smoothstep(-0.75, 0.949999988079071044921875, ray.y);
        float light = mix(0.0949999988079071044921875, 1.0, daylight(_323)) * (1.0 - (0.36000001430511474609375 * _323.weather.y));
        float depth = fast::max(0.0, (-_323.eye[1u]) - 3.0);
        return (mix(float3(0.008000000379979610443115234375, 0.06800000369548797607421875, 0.10999999940395355224609375), float3(0.032999999821186065673828125, 0.319999992847442626953125, 0.3499999940395355224609375), float3(sky)) * light) * exp((-0.078000001609325408935546875) * depth);
    }
    float toward = fast::max(dot(ray, _323.skySun.xyz), 0.0);
    float glow = (0.054999999701976776123046875 * powr(toward, 5.0)) + (0.12999999523162841796875 * powr(toward, 40.0));
    float3 param = ray;
    return (airLight + ((sunLight * glow) * daylight(_323))) + flashGlow(param, _323);
}

static inline __attribute__((always_inline))
float airDensity(constant Frame& _323)
{
    float _1362;
    if (_323.fogDistance > 0.0)
    {
        _1362 = _323.fogDistance;
    }
    else
    {
        _1362 = 3140.0;
    }
    float reach = _1362;
    return ((0.0003600000054575502872467041015625 * (3140.0 / reach)) + (0.001550000044517219066619873046875 * _323.weather.y)) + (((0.02099999971687793731689453125 * _323.weather.z) * _323.weather.z) * _323.weather.z);
}

static inline __attribute__((always_inline))
float3 hazeAt(thread const float& distanceToEye, constant Frame& _323, thread float3& position)
{
    if (submerged(_323))
    {
        float d = distanceToEye / (-_323.fogDistance);
        float3 transmission = exp(float3(-3.900000095367431640625, -1.5, -1.17999994754791259765625) * d);
        return float3(1.0) - (transmission * (1.0 - smoothstep(0.37999999523162841796875, 1.0, d)));
    }
    float fog = _323.weather.z;
    float _1425;
    if (_323.fogDistance > 0.0)
    {
        _1425 = _323.fogDistance;
    }
    else
    {
        _1425 = 3140.0;
    }
    float reach = _1425;
    float density = airDensity(_323);
    float2 ends = fast::max(float2(position.y, _323.eye[1u]), float2(0.0));
    float2 low = exp(ends * (-0.006000000052154064178466796875));
    float layer = ((low.x + low.y) + (4.0 * sqrt(low.x * low.y))) / 6.0;
    density *= mix(1.0, fast::max(0.4199999868869781494140625, layer), fog);
    float3 scatter = mix(float3(0.7200000286102294921875, 1.0, 1.41999995708465576171875), float3(1.0), float3(fast::clamp(fog + _323.weather.y, 0.0, 1.0)));
    float3 fade = float3(1.0) - exp(scatter * ((-fast::max(0.0, distanceToEye - 3.0)) * density));
    return mix(fade, float3(1.0), float3(smoothstep(0.4600000083446502685546875 * reach, reach, distanceToEye)));
}

static inline __attribute__((always_inline))
void billow(thread const float3& middle, thread const float& radius, thread const float3& color, thread const float& spin, thread const float& number, constant Frame& _323, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& zenithLight, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, texture2d_array<float> shadowMap, sampler shadowMapSmplr, thread float3& offset, texture3d<float> skyVolume, sampler skyVolumeSmplr, thread float& away, const device Lamps& _1563, constant Draw& _1649, thread float& depth, thread float2& corner, thread uint& gl_VertexIndex, thread float2& grain, thread float4& gl_Position, thread float (&gl_ClipDistance)[1], thread float3& lit)
{
    float3 ray = middle - float3(_323.eye);
    float3 forward = float3(_323.viewProjection[0].w, _323.viewProjection[1].w, _323.viewProjection[2].w);
    away = dot(forward, ray);
    depth = radius;
    corner = (float2(float(int(gl_VertexIndex) & 1), float(int(gl_VertexIndex) >> 1)) * 2.0) - float2(1.0);
    float param = number + 0.100000001490116119384765625;
    float param_1 = number + 0.89999997615814208984375;
    grain = ((float2x2(float2(cos(spin), sin(spin)), float2(-sin(spin), cos(spin))) * corner) * 0.0900000035762786865234375) + float2(chance(param), chance(param_1));
    float3 upper = float3(_323.viewProjection[0].y, _323.viewProjection[1].y, _323.viewProjection[2].y);
    float3 up = fast::normalize(upper - (forward * dot(upper, forward)));
    float3 right = cross(forward, up);
    float3 outward = (right * corner.x) + (up * corner.y);
    position = middle + (outward * radius);
    offset = position - float3(_323.origin);
    gl_Position = _323.viewProjection * float4(offset, 1.0);
    gl_ClipDistance[0] = 1.0;
    setDaylight(_323, sunLight, domeLight, airLight, zenithLight);
    float3 toward = ray / float3(fast::max(length(ray), 0.001000000047497451305389404296875));
    float3 normal = fast::normalize(outward - (forward * 0.5));
    float3 param_2 = normal;
    float3 param_3 = toward;
    float3 param_4 = normal;
    float3 param_5 = toward;
    lit = color * (daylightIn(param_2, param_3, _323, sunLight, domeLight, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr, offset, skyVolume, skyVolumeSmplr, away) + lampsIn(param_4, param_5, position, _1563, _1649));
    float3 param_6 = toward;
    float param_7 = length(ray);
    lit = mix(lit, airColor(param_6, _323, sunLight, airLight), hazeAt(param_7, _323, position));
}

vertex rpc_main_out rpc_main(constant Frame& _323 [[buffer(0)]], constant Draw& _1649 [[buffer(1)]], const device Lamps& _1563 [[buffer(2)]], const device Puffs& _1941 [[buffer(3)]], texture2d_array<float> shadowMap [[texture(0)]], texture2d<float> noiseMap [[texture(2)]], texture3d<float> skyVolume [[texture(3)]], sampler shadowMapSmplr [[sampler(0)]], sampler noiseMapSmplr [[sampler(2)]], sampler skyVolumeSmplr [[sampler(3)]], uint gl_VertexIndex [[vertex_id]], uint gl_InstanceIndex [[instance_id]])
{
    rpc_main_out out = {};
    float4 place = _1941.puffs[5 * int(gl_InstanceIndex)];
    float4 way = _1941.puffs[(5 * int(gl_InstanceIndex)) + 1];
    float4 look = _1941.puffs[(5 * int(gl_InstanceIndex)) + 2];
    float4 shine = _1941.puffs[(5 * int(gl_InstanceIndex)) + 3];
    float4 form = _1941.puffs[(5 * int(gl_InstanceIndex)) + 4];
    float age = fast::max(_323.time - place.w, 0.0);
    float turn = fast::min(age / way.w, 1.0);
    float number = (61.0 * fract(place.w)) + (13.0 * fract(dot(place.xyz, float3(0.37000000476837158203125, 0.709999978542327880859375, 0.5299999713897705078125))));
    float slowed = (1.0 - exp((-2.599999904632568359375) * age)) / 2.599999904632568359375;
    float2 param = place.xz;
    float puddle = puddleAt(param, _323, noiseMap, noiseMapSmplr);
    float3 middle = place.xyz + (way.xyz * slowed);
    middle.y += (form.z * age);
    float2 param_1 = place.xz;
    float param_2 = _323.time;
    float param_3 = age;
    float3 _2048 = middle;
    float2 _2050 = _2048.xz + (float2(-0.959999978542327880859375, 0.2800000011920928955078125) * ((2.599999904632568359375 * breeze(_323)) * (carried(param_1, param_2, param_3) - (0.64999997615814208984375 * slowed))));
    middle.x = _2050.x;
    middle.z = _2050.y;
    float param_4 = number;
    float radius = ((form.x + (form.y * sqrt(turn))) * (0.75 + (0.5 * chance(param_4)))) * (1.0 + ((0.3499999940395355224609375 * form.w) * puddle));
    out.cover = (((look.w * smoothstep(0.0, 0.0599999986588954925537109375, turn)) * (1.0 - turn)) * sqrt(1.0 - turn)) * mix(1.0, 0.550000011920928955078125 + (0.89999997615814208984375 * puddle), form.w);
    out.grit = shine.w;
    out.near = 3.2000000476837158203125;
    float param_5 = number + 0.300000011920928955078125;
    float param_6 = number + 0.5;
    float3 param_7 = middle;
    float param_8 = radius;
    float3 param_9 = look.xyz;
    float param_10 = (6.283199787139892578125 * chance(param_5)) + ((chance(param_6) - 0.5) * age);
    float param_11 = number;
    float3 sunLight;
    float3 domeLight;
    float3 airLight;
    float3 zenithLight;
    float3 position;
    float3 offset;
    billow(param_7, param_8, param_9, param_10, param_11, _323, sunLight, domeLight, airLight, zenithLight, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr, offset, skyVolume, skyVolumeSmplr, out.away, _1563, _1649, out.depth, out.corner, gl_VertexIndex, out.grain, out.gl_Position, out.gl_ClipDistance, out.lit);
    float3 param_12 = float3(0.0);
    out.cover *= (1.0 - (form.w * surroundings(param_12, _323, position, skyVolume, skyVolumeSmplr).y));
    out.lit += (shine.xyz * powr(form.x / radius, 3.0));
    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
    return out;
}
