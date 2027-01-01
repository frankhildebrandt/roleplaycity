#pragma clang diagnostic ignored "-Wmissing-prototypes"
#pragma clang diagnostic ignored "-Wmissing-braces"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

template<typename T, uint Num>
struct spvUnsafeArray
{
    T elements[Num ? Num : 1];

    thread T& operator [] (size_t pos) thread
    {
        return elements[pos];
    }
    constexpr const thread T& operator [] (size_t pos) const thread
    {
        return elements[pos];
    }

    device T& operator [] (size_t pos) device
    {
        return elements[pos];
    }
    constexpr const device T& operator [] (size_t pos) const device
    {
        return elements[pos];
    }

    constexpr const constant T& operator [] (size_t pos) const constant
    {
        return elements[pos];
    }

    threadgroup T& operator [] (size_t pos) threadgroup
    {
        return elements[pos];
    }
    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup
    {
        return elements[pos];
    }
};

// Implementation of signed integer mod accurate to SPIR-V specification
template<typename Tx, typename Ty>
inline Tx spvSMod(Tx x, Ty y)
{
    Tx remainder = x - y * (x / y);
    return select(Tx(remainder + y), remainder, remainder == 0 || (x >= 0) == (y >= 0));
}

// Implementation of the GLSL degrees() function
template<typename T>
inline T degrees(T r)
{
    return r * T(57.2957795131);
}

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

struct Puddle
{
    float depth;
    float line;
    float edge;
    float pool;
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
    float mover;
};

struct Lamps
{
    float4 lampGrid[2];
    Spot_1 spots[24];
    uint4 moverCells[48];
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

constant spvUnsafeArray<float2, 12> _1852 = spvUnsafeArray<float2, 12>({ float2(0.1599999964237213134765625, 0.100000001490116119384765625), float2(-0.20999999344348907470703125, 0.25), float2(-0.119999997317790985107421875, -0.37000000476837158203125), float2(0.4600000083446502685546875, -0.119999997317790985107421875), float2(0.2700000107288360595703125, 0.5299999713897705078125), float2(-0.589999973773956298828125, -0.119999997317790985107421875), float2(-0.449999988079071044921875, 0.60000002384185791015625), float2(0.36000001430511474609375, -0.660000026226043701171875), float2(0.800000011920928955078125, 0.20999999344348907470703125), float2(-0.5099999904632568359375, -0.689999997615814208984375), float2(0.0500000007450580596923828125, 0.930000007152557373046875), float2(0.7799999713897705078125, -0.569999992847442626953125) });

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
float4 withinFront(thread const float& _distance)
{
    float4 t = fast::clamp((float4(1.60000002384185791015625, 1.0, 1.2000000476837158203125, 0.800000011920928955078125) - float4(_distance)) / float4(0.699999988079071044921875, 0.4000000059604644775390625, 0.800000011920928955078125, 0.4000000059604644775390625), float4(0.0), float4(1.0));
    return (t * t) * (float4(3.0) - (t * 2.0));
}

static inline __attribute__((always_inline))
float ease(thread float& t)
{
    t = fast::clamp(t, 0.0, 1.0);
    return (t * t) * (3.0 - (2.0 * t));
}

static inline __attribute__((always_inline))
float frontMoisture(thread const float4& spot, thread const float4& way, thread const float2& from, thread const float& _distance)
{
    float speed = length(way.xy);
    float ahead = dot(from, way.xy) / speed;
    float aside2 = fast::max((_distance * _distance) - (ahead * ahead), 0.0);
    float chord2 = fast::max(((0.36000001430511474609375 * spot.z) * spot.z) - aside2, 0.0);
    float lag = fast::max((-ahead) - sqrt(chord2), 0.0) / speed;
    float _373;
    if (lag > 0.0)
    {
        _373 = sqrt(aside2 + chord2);
    }
    else
    {
        _373 = _distance;
    }
    float nearest = _373;
    float param = (spot.w - lag) / 90.0;
    float _392 = ease(param);
    float param_1 = nearest / spot.z;
    return ((way.w * _392) * fast::max(1.0 - ((lag + way.z) / 240.0), 0.0)) * withinFront(param_1).y;
}

static inline __attribute__((always_inline))
void crossCells(thread const int& count, thread const float2& place, thread float4& air, thread float& storms, constant Frame& _275)
{
    for (int i = 0; i < count; i++)
    {
        float4 spot = _275.front[3 * i];
        float4 way = _275.front[(3 * i) + 1];
        float2 from = place - spot.xy;
        float _distance = length(from);
        if (_distance > ((1.60000002384185791015625 * spot.z) + (240.0 * length(way.xy))))
        {
            continue;
        }
        float param = _distance / spot.z;
        float4 share = _275.front[(3 * i) + 2] * withinFront(param);
        float4 param_1 = spot;
        float4 param_2 = way;
        float2 param_3 = from;
        float param_4 = _distance;
        air = fast::max(air, float4(share.xyz, frontMoisture(param_1, param_2, param_3, param_4)));
        storms = fast::max(storms, share.w);
    }
}

static inline __attribute__((always_inline))
void visitWeather(thread const float2& place, thread float4& weather, constant Frame& _275, thread float& thunder)
{
    if (_275.frontCount == 0)
    {
        return;
    }
    weather = _275.baseWeather;
    thunder = _275.baseThunder;
    int param = _275.frontCount;
    float2 param_1 = place;
    float4 param_2 = weather;
    float param_3 = thunder;
    crossCells(param, param_1, param_2, param_3, _275);
    weather = param_2;
    thunder = param_3;
}

static inline __attribute__((always_inline))
float layerAt(thread const float& height)
{
    float fine = 29.25;
    float gap = 3.75;
    return ((fast::min(height, fine) / 1.5) + fast::clamp((height - fine) / gap, 0.0, 1.0)) + (fast::max((height - fine) - gap, 0.0) / 6.0);
}

static inline __attribute__((always_inline))
float2 surroundings(thread const float3& n, constant Frame& _275, thread float3& position, texture3d<float> skyVolume, sampler skyVolumeSmplr)
{
    if (_275.skylight.w == 0.0)
    {
        return float2(1.0, 0.0);
    }
    float3 place = (position - _275.skylight.xyz) + (n * 1.2000000476837158203125);
    float param = place.y;
    float layer = layerAt(param);
    float2 q = place.xz / float2(144.0);
    float2 border = fast::min(q, float2(1.0) - q) * 8.0;
    float inside = fast::clamp(fast::min(fast::min(border.x, border.y), fast::min(layer / 2.0, (36.0 - layer) / 3.0)), 0.0, 1.0);
    return mix(float2(1.0, 0.0), skyVolume.sample(skyVolumeSmplr, float3(q, layer / 36.0), level(0.0)).xy, float2(inside));
}

static inline __attribute__((always_inline))
float cold(constant Frame& _275)
{
    return fast::clamp(12.0 * _275.snow, 0.0, 1.0);
}

static inline __attribute__((always_inline))
float moisture(thread const float& salted, thread float4& weather, constant Frame& _275)
{
    float _3244;
    if (_275.snow > 0.0)
    {
        _3244 = mix(weather.w, fast::max(0.550000011920928955078125 * salted, 0.5 * weather.w), cold(_275));
    }
    else
    {
        _3244 = weather.w;
    }
    return _3244;
}

static inline __attribute__((always_inline))
Puddle fillPuddle(thread const float4& bed, thread const float4& detail, thread const float& soak, thread const float& drainage, thread const float& pixel, constant Frame& _275)
{
    float depth = ((((0.699999988079071044921875 * bed.x) + (0.17000000178813934326171875 * bed.w)) + (0.12999999523162841796875 * detail.w)) - 0.5) - drainage;
    float line = (depth - 0.054999999701976776123046875) - (0.319999992847442626953125 * (1.0 - soak));
    float edge = 0.02500000037252902984619140625 + fast::min(0.07999999821186065673828125, 0.36000001430511474609375 * pixel);
    float pool = smoothstep(-edge, edge, line) * smoothstep(0.449999988079071044921875, 0.699999988079071044921875, soak);
    return Puddle{ depth, line, edge, pool * (1.0 - cold(_275)) };
}

static inline __attribute__((always_inline))
float sprayAt(thread const float3& contactPoint, thread float& puddle, thread float4& weather, constant Frame& _275, thread float& thunder, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, texture3d<float> skyVolume, sampler skyVolumeSmplr)
{
    position = contactPoint;
    float2 param = position.xz;
    visitWeather(param, weather, _275, thunder);
    float3 param_1 = float3(0.0, 1.0, 0.0);
    float exposed = 1.0 - surroundings(param_1, _275, position, skyVolume, skyVolumeSmplr).y;
    float film = smoothstep(0.3499999940395355224609375, 0.449999988079071044921875, weather.w * exposed);
    float4 bed = noiseMap.sample(noiseMapSmplr, fract(position.xz * 0.05200000107288360595703125), level(0.0));
    float4 detail = noiseMap.sample(noiseMapSmplr, fract(position.xz * 0.17000000178813934326171875), level(0.0));
    float param_2 = 1.0;
    float4 param_3 = bed;
    float4 param_4 = detail;
    float param_5 = moisture(param_2, weather, _275) * exposed;
    float param_6 = 0.0350000001490116119384765625;
    float param_7 = 0.0;
    puddle = film * fillPuddle(param_3, param_4, param_5, param_6, param_7, _275).pool;
    return ((0.550000011920928955078125 * film) * (1.0 - cold(_275))) + (0.89999997615814208984375 * puddle);
}

static inline __attribute__((always_inline))
float breeze(constant Frame& _275)
{
    return ((0.319999992847442626953125 + (0.25 * _275.weatherHere.x)) + (0.430000007152557373046875 * _275.weatherHere.y)) + (0.550000011920928955078125 * _275.storm.w);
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
float3 throughAir(thread const float& height, constant Frame& _275)
{
    float path = (1.0 / (height + (0.02500000037252902984619140625 * exp((-11.0) * height)))) - 1.0;
    return float3(3.0, 2.8599998950958251953125, 2.61999988555908203125) * exp(float3(0.039999999105930328369140625, 0.087999999523162841796875, 0.185000002384185791015625) * ((-path) * (1.0 + (0.449999988079071044921875 * _275.duskGlow.w))));
}

static inline __attribute__((always_inline))
float nightfall(constant Frame& _275)
{
    return smoothstep(0.0199999995529651641845703125, 0.300000011920928955078125, -_275.skySun.y);
}

static inline __attribute__((always_inline))
float moonlight(constant Frame& _275)
{
    return nightfall(_275) * _275.moon.w;
}

static inline __attribute__((always_inline))
float3 sunColor(thread float4& weather, constant Frame& _275)
{
    float param = fast::max(_275.skySun.y, 0.0);
    float3 key = (throughAir(param, _275) * smoothstep(0.0, 0.07500000298023223876953125, _275.skySun.y)) + (float3(0.1500000059604644775390625, 0.22200000286102294921875, 0.3449999988079071044921875) * moonlight(_275));
    return (key * (1.0 - (0.949999988079071044921875 * weather.x))) * (1.0 - (0.75 * weather.z));
}

static inline __attribute__((always_inline))
float daylight(constant Frame& _275)
{
    return smoothstep(-0.1500000059604644775390625, 0.20999999344348907470703125, _275.skySun.y);
}

static inline __attribute__((always_inline))
float dusk(thread float4& weather, constant Frame& _275)
{
    return (1.0 - smoothstep(0.0, (_275.skySun.y > 0.0) ? 0.4600000083446502685546875 : 0.17000000178813934326171875, abs(_275.skySun.y))) * (1.0 - weather.x);
}

static inline __attribute__((always_inline))
float twilight(thread float4& weather, constant Frame& _275)
{
    return ((1.0 - smoothstep(-0.100000001490116119384765625, 0.100000001490116119384765625, _275.skySun.y)) * smoothstep(-0.37999999523162841796875, -0.07999999821186065673828125, _275.skySun.y)) * (1.0 - weather.z);
}

static inline __attribute__((always_inline))
float late(thread float4& weather, constant Frame& _275)
{
    return (smoothstep(-0.20999999344348907470703125, -0.039999999105930328369140625, _275.skySun.y) * (1.0 - smoothstep(0.02999999932944774627685546875, 0.2599999904632568359375, _275.skySun.y))) * (1.0 - weather.x);
}

static inline __attribute__((always_inline))
float gloom(thread float& thunder)
{
    return 1.0 - (0.449999988079071044921875 * thunder);
}

static inline __attribute__((always_inline))
float3 flashLight(constant Frame& _275)
{
    return float3(0.4199999868869781494140625, 0.5, 0.7200000286102294921875) * _275.storm.z;
}

static inline __attribute__((always_inline))
float3 domeColor(thread float4& weather, constant Frame& _275, thread float& thunder)
{
    float day = daylight(_275);
    float3 clear = (((mix(float3(0.0280000008642673492431640625, 0.0439999997615814208984375, 0.09399999678134918212890625), float3(0.449999988079071044921875, 0.5299999713897705078125, 0.660000026226043701171875), float3(day)) + (((_275.duskGlow.xyz * 0.189999997615814208984375) + float3(0.0, 0.0, 0.006000000052154064178466796875)) * dusk(weather, _275))) + (float3(0.0500000007450580596923828125, 0.092000000178813934326171875, 0.20499999821186065673828125) * twilight(weather, _275))) + ((_275.afterglow.xyz * 0.20000000298023223876953125) * late(weather, _275))) + (float3(0.0500000007450580596923828125, 0.0719999969005584716796875, 0.11200000345706939697265625) * (nightfall(_275) - moonlight(_275)));
    float3 cover = mix(float3(0.04500000178813934326171875, 0.056000001728534698486328125, 0.07999999821186065673828125), float3(0.7200000286102294921875, 0.7599999904632568359375, 0.819999992847442626953125), float3(day));
    return ((mix(clear, cover, float3(fast::max(weather.x, 0.699999988079071044921875 * weather.z))) * (1.0 - ((0.2199999988079071044921875 * weather.y) * (1.0 - cold(_275))))) * gloom(thunder)) + flashLight(_275);
}

static inline __attribute__((always_inline))
float3 greyColor(constant Frame& _275)
{
    return mix(float3(0.008000000379979610443115234375, 0.010999999940395355224609375, 0.0170000009238719940185546875), float3(0.569999992847442626953125, 0.62999999523162841796875, 0.680000007152557373046875), float3(daylight(_275)));
}

static inline __attribute__((always_inline))
float3 horizonColor(thread float4& weather, constant Frame& _275, thread float& thunder)
{
    float day = daylight(_275);
    float3 noon = mix(float3(0.579999983310699462890625, 0.920000016689300537109375, 1.2799999713897705078125), float3(0.959999978542327880859375, 1.0, 1.0299999713897705078125), float3(0.5 * _275.duskGlow.w));
    float3 clear = (mix(float3(0.00650000013411045074462890625, 0.01200000010430812835693359375, 0.02899999916553497314453125), noon, float3(day)) + ((((_275.duskGlow.xyz * 0.7599999904632568359375) - float3(0.0, 0.0199999995529651641845703125, 0.180000007152557373046875)) * dusk(weather, _275)) * day)) + (float3(0.0949999988079071044921875, 0.13500000536441802978515625, 0.23499999940395355224609375) * twilight(weather, _275));
    return (mix(clear, greyColor(_275), float3(fast::clamp((weather.x * 0.85000002384185791015625) + (weather.z * 0.5), 0.0, 1.0))) * (1.0 - (0.25 * weather.y))) * gloom(thunder);
}

static inline __attribute__((always_inline))
float3 zenithColor(thread float4& weather, constant Frame& _275, thread float& thunder)
{
    float3 noon = mix(float3(0.02999999932944774627685546875, 0.2150000035762786865234375, 0.7400000095367431640625), float3(0.119999997317790985107421875, 0.3300000131130218505859375, 0.75), float3(0.60000002384185791015625 * _275.duskGlow.w));
    float3 clear = mix(float3(0.001599999959580600261688232421875, 0.00319999991916120052337646484375, 0.011500000022351741790771484375), fast::max(noon, float3(0.0)), float3(daylight(_275))) + (float3(0.01200000010430812835693359375, 0.034000001847743988037109375, 0.119999997317790985107421875) * twilight(weather, _275));
    return mix(clear, horizonColor(weather, _275, thunder) * 0.89999997615814208984375, float3(fast::max(smoothstep(0.3499999940395355224609375, 1.0, weather.x), 0.800000011920928955078125 * weather.z)));
}

static inline __attribute__((always_inline))
void setDaylight(thread float4& weather, constant Frame& _275, thread float& thunder, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, thread float3& emberLight)
{
    sunLight = sunColor(weather, _275);
    domeLight = domeColor(weather, _275, thunder);
    zenithLight = zenithColor(weather, _275, thunder);
    float3 _1328 = horizonColor(weather, _275, thunder);
    airLight = _1328;
    coverLight = _1328;
    lateLight = _275.afterglow.xyz * late(weather, _275);
    emberLight = _275.duskGlow.xyz * late(weather, _275);
    if (_275.frontCount == 0)
    {
        return;
    }
    float4 local = weather;
    float loud = thunder;
    weather = _275.baseWeather;
    thunder = _275.baseThunder;
    airLight = horizonColor(weather, _275, thunder);
    lateLight = _275.afterglow.xyz * late(weather, _275);
    emberLight = _275.duskGlow.xyz * late(weather, _275);
    weather = local;
    thunder = loud;
}

static inline __attribute__((always_inline))
void setDaylight(thread const float2& place, thread float4& weather, constant Frame& _275, thread float& thunder, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, thread float3& emberLight)
{
    float2 param = place;
    visitWeather(param, weather, _275, thunder);
    setDaylight(weather, _275, thunder, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight);
}

static inline __attribute__((always_inline))
float gorge(thread const float2& around, thread const float& dist)
{
    float depth = 1.0 - smoothstep(0.119999997317790985107421875, 0.519999980926513671875, around.x);
    return 1.0 - (((0.5 * depth) * (1.0 - around.y)) * (1.0 - smoothstep(24.0, 72.0, dist)));
}

static inline __attribute__((always_inline))
float4 inLayer(thread const int& i, thread const float3& n, constant Frame& _275, thread float3& offset)
{
    if (_275.cascade[i].w == 0.0)
    {
        return float4(0.0);
    }
    float3 q = (_275.shadowMatrix[i] * float4(offset + ((n * _275.cascade[i].x) * 1.5), 1.0)).xyz;
    q.z -= ((_275.cascade[i].x * 0.699999988079071044921875) / _275.cascade[i].z);
    float2 border = abs(q.xy - float2(0.5));
    return float4(q, 1.0 - smoothstep(0.4199999868869781494140625, 0.4900000095367431640625, fast::max(border.x, border.y)));
}

static inline __attribute__((always_inline))
float2 renderUV(thread float2& uv)
{
    uv.y = 1.0 - uv.y;
    return uv;
}

static inline __attribute__((always_inline))
float2 softEdge(thread const spvUnsafeArray<float4, 3>& at, thread float4& weather, constant Frame& _275, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr)
{
    float wide = _275.penumbra * (1.0 + (1.5 * fast::max(weather.z, 0.5 * weather.x)));
    float found = 0.0;
    float nearness = 0.0;
    int first = (at[0].w > 0.0) ? 0 : 1;
    int blocked = 0;
    for (int i = first; (i < min((first + 2), 3)) && (blocked < 12); i++)
    {
        if (at[i].w == 0.0)
        {
            continue;
        }
        blocked = 0;
        for (int j = 0; j < 12; j++)
        {
            float2 look = _1852[j] * 8.0;
            float2 param = at[i].xy + (look * _275.cascade[i].y);
            float2 _1876 = renderUV(param);
            float3 _1881 = float3(_1876, float(i));
            float depth = shadowDepth.sample(shadowDepthSmplr, _1881.xy, uint(rint(_1881.z)), level(0.0)).x;
            float away = (at[i].z - depth) * _275.cascade[i].z;
            float counts = fast::clamp((((0.5 * wide) * away) / (length(look) * _275.cascade[i].x)) - 1.0, 0.0, 1.0);
            found += counts;
            nearness += (counts / fast::max(away, 0.00999999977648258209228515625));
            bool _1919 = away > 0.0;
            bool _1930;
            if (_1919)
            {
                _1930 = (wide * away) < (8.0 * _275.cascade[i].x);
            }
            else
            {
                _1930 = _1919;
            }
            if (_1930)
            {
                blocked++;
            }
        }
    }
    float2 _1941;
    if (found == 0.0)
    {
        _1941 = float2(0.0);
    }
    else
    {
        _1941 = float2((wide * found) / nearness, fast::min(2.0 * found, 1.0));
    }
    return _1941;
}

static inline __attribute__((always_inline))
float tent(thread float3& q, thread const float& layer, thread const float& texel, texture2d_array<float> shadowMap, sampler shadowMapSmplr)
{
    float2 param = q.xy;
    float2 _1535 = renderUV(param);
    q.x = _1535.x;
    q.y = _1535.y;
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
        float4 _1666 = float4(x.x, y[j], layer, q.z);
        float4 _1678 = float4(x.y, y[j], layer, q.z);
        float4 _1690 = float4(x.z, y[j], layer, q.z);
        float3 row = float3(spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _1666.xy, uint(rint(_1666.z)), _1666.w, level(0.0)), spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _1678.xy, uint(rint(_1678.z)), _1678.w, level(0.0)), spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _1690.xy, uint(rint(_1690.z)), _1690.w, level(0.0)));
        sum += (wy[j] * dot(row, wx));
    }
    return sum / 144.0;
}

static inline __attribute__((always_inline))
float soften(thread const float3& q, thread const float& layer, thread const float& texel, thread const float& width, texture2d_array<float> shadowMap, sampler shadowMapSmplr)
{
    int side = int(fast::clamp(ceil(0.5 * width), 3.0, 8.0));
    float sum = 0.0;
    float total = 0.0;
    for (int white = 0; white < 2; white++)
    {
        for (int j = 0; j < side; j++)
        {
            int _1986 = spvSMod(j + white, 2);
            for (int i = _1986; i < side; i += 2)
            {
                float2 at = (((float2(float(i), float(j)) + float2(0.5)) / float2(float(side))) * 2.0) - float2(1.0);
                float2 weight = float2(1.0) - (at * at);
                float share = weight.x * weight.y;
                float2 param = q.xy + (at * ((0.5 * width) * texel));
                float2 _2034 = renderUV(param);
                float4 _2040 = float4(_2034, layer, q.z);
                sum += (share * spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _2040.xy, uint(rint(_2040.z)), _2040.w, level(0.0)));
                total += share;
            }
        }
        if ((sum == 0.0) || (sum == total))
        {
            break;
        }
    }
    return sum / total;
}

static inline __attribute__((always_inline))
float cloudEdge(thread float4& weather)
{
    return mix(0.555000007152557373046875, 0.300000011920928955078125, weather.x);
}

static inline __attribute__((always_inline))
float2 cloudDrift(thread const float2& from, thread const float& moment)
{
    return (from * 0.00120000005699694156646728515625) + (float2(0.01200000010430812835693359375, 0.0040000001899898052215576171875) * moment);
}

static inline __attribute__((always_inline))
float2 cloudsAlong(thread const float3& ray, thread const float2& from, constant Frame& _275)
{
    float2 param = from;
    float param_1 = _275.time;
    return (ray.xz * (1.5499999523162841796875 / (ray.y + 0.100000001490116119384765625))) + cloudDrift(param, param_1);
}

static inline __attribute__((always_inline))
float cloudBody(thread const float2& p, thread const float& level0, thread float2& drift, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float bank = noiseMap.sample(noiseMapSmplr, (p * 0.046999998390674591064453125), level(0.0)).x;
    drift = p + float2(0.550000011920928955078125 * (bank - 0.5));
    float heap = noiseMap.sample(noiseMapSmplr, ((drift * 0.1019999980926513671875) + float2(0.310000002384185791015625)), level(level0)).x;
    float billow = abs((2.0 * noiseMap.sample(noiseMapSmplr, ((drift * 0.09399999678134918212890625) - float2(0.17000000178813934326171875)), level(level0)).w) - 1.0);
    return ((0.5 * bank) + (0.3400000035762786865234375 * heap)) + (0.17000000178813934326171875 * billow);
}

static inline __attribute__((always_inline))
float cloudAt(thread const float2& p, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float2 param = p;
    float param_1 = 0.0;
    float2 param_2;
    float _1429 = cloudBody(param, param_1, param_2, noiseMap, noiseMapSmplr);
    float2 drift = param_2;
    float body = _1429;
    return body + (0.100000001490116119384765625 * noiseMap.sample(noiseMapSmplr, ((drift * 0.38999998569488525390625) + float2(0.62999999523162841796875)), level(0.0)).w);
}

static inline __attribute__((always_inline))
float cloudLight(thread float4& weather, constant Frame& _275, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position)
{
    float open = 1.0 - smoothstep(0.550000011920928955078125, 1.0, weather.x);
    bool _1487 = (_275.cloudShade * open) <= 0.0;
    bool _1495;
    if (!_1487)
    {
        _1495 = _275.sun[1u] <= 0.0199999995529651641845703125;
    }
    else
    {
        _1495 = _1487;
    }
    if (_1495)
    {
        return 1.0;
    }
    float edge = cloudEdge(weather);
    float3 param = float3(_275.sun);
    float2 param_1 = position.xz;
    float2 param_2 = cloudsAlong(param, param_1, _275);
    float cover = smoothstep(edge - 0.0599999986588954925537109375, edge + 0.070000000298023223876953125, cloudAt(param_2, noiseMap, noiseMapSmplr));
    return 1.0 - (((_275.cloudShade * open) * smoothstep(0.0199999995529651641845703125, 0.1500000059604644775390625, _275.sun[1u])) * cover);
}

static inline __attribute__((always_inline))
float sunlight(thread const float3& n, thread float4& weather, constant Frame& _275, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, texture2d_array<float> shadowMap, sampler shadowMapSmplr, thread float3& offset, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr)
{
    int param = 0;
    float3 param_1 = n;
    int param_2 = 1;
    float3 param_3 = n;
    int param_4 = 2;
    float3 param_5 = n;
    spvUnsafeArray<float4, 3> _2082 = spvUnsafeArray<float4, 3>({ inLayer(param, param_1, _275, offset), inLayer(param_2, param_3, _275, offset), inLayer(param_4, param_5, _275, offset) });
    spvUnsafeArray<float4, 3> at = _2082;
    bool _2086 = _275.penumbra > 0.0;
    bool _2093;
    if (_2086)
    {
        _2093 = weather.x < 0.9900000095367431640625;
    }
    else
    {
        _2093 = _2086;
    }
    bool _2102;
    if (_2093)
    {
        _2102 = dot(n, float3(_275.sun)) > (-0.3499999940395355224609375);
    }
    else
    {
        _2102 = _2093;
    }
    float2 _2103;
    if (_2102)
    {
        spvUnsafeArray<float4, 3> param_6 = at;
        _2103 = softEdge(param_6, weather, _275, shadowDepth, shadowDepthSmplr);
    }
    else
    {
        _2103 = float2(0.0);
    }
    float2 edge = _2103;
    float light = 0.0;
    float open = 1.0;
    float _2171;
    for (int i = 0; (i < 3) && (open > 0.0040000001899898052215576171875); i++)
    {
        float width = edge.x / fast::max(_275.cascade[i].x, 9.9999997473787516355514526367188e-05);
        float share = open * at[i].w;
        bool _2139 = i < 2;
        bool _2147;
        if (_2139)
        {
            _2147 = at[i + 1].w > 0.0;
        }
        else
        {
            _2147 = _2139;
        }
        if (_2147)
        {
            share *= (1.0 - smoothstep(12.0, 16.0, width));
        }
        if (share == 0.0)
        {
            continue;
        }
        float soft = edge.y * smoothstep(5.0, 8.0, width);
        if (soft < 1.0)
        {
            float3 param_7 = at[i].xyz;
            float param_8 = float(i);
            float param_9 = _275.cascade[i].y;
            float _2186 = tent(param_7, param_8, param_9, shadowMap, shadowMapSmplr);
            _2171 = _2186;
        }
        else
        {
            _2171 = 0.0;
        }
        float hit = _2171;
        if (soft > 0.0)
        {
            float3 param_10 = at[i].xyz;
            float param_11 = float(i);
            float param_12 = _275.cascade[i].y;
            float param_13 = fast::min(width, 16.0);
            hit = mix(hit, soften(param_10, param_11, param_12, param_13, shadowMap, shadowMapSmplr), soft);
        }
        light += (share * hit);
        open -= share;
    }
    return (light + open) * cloudLight(weather, _275, noiseMap, noiseMapSmplr, position);
}

static inline __attribute__((always_inline))
float3 daylightIn(thread const float3& outward, thread const float3& ray, thread float4& weather, constant Frame& _275, thread float3& sunLight, thread float3& domeLight, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, texture2d_array<float> shadowMap, sampler shadowMapSmplr, thread float3& offset, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr, texture3d<float> skyVolume, sampler skyVolumeSmplr, thread float& away)
{
    float wrap = 0.62000000476837158203125 + (0.37999999523162841796875 * dot(outward, float3(_275.sun)));
    float through = powr(fast::max(dot(ray, float3(_275.sun)), 0.0), 6.0);
    float3 param = float3(0.0);
    float2 param_1 = surroundings(param, _275, position, skyVolume, skyVolumeSmplr);
    float param_2 = away;
    float3 dome = (domeLight * (0.800000011920928955078125 + (0.20000000298023223876953125 * outward.y))) * gorge(param_1, param_2);
    float3 param_3 = float3(0.0);
    return dome + ((sunLight * sunlight(param_3, weather, _275, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr, offset, shadowDepth, shadowDepthSmplr)) * ((0.62000000476837158203125 * wrap) + (0.449999988079071044921875 * through)));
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
float coneIn(thread const int& i, thread const float3& path, const device Lamps& _2892)
{
    if (_2892.lamp[i].place > (-1.5))
    {
        return 1.0;
    }
    int _2905 = int((-1.5) - _2892.lamp[i].place);
    Spot spot;
    spot.axis = float3(_2892.spots[_2905].axis);
    spot.stop = _2892.spots[_2905].stop;
    spot.slope = _2892.spots[_2905].slope;
    spot.lift = _2892.spots[_2905].lift;
    spot.twin = _2892.spots[_2905].twin;
    spot.picture = _2892.spots[_2905].picture;
    spot.shade = _2892.spots[_2905].shade;
    spot.range = _2892.spots[_2905].range;
    spot.right = _2892.spots[_2905].right;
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
float3 lampsIn(thread const float3& outward, thread const float3& ray, thread float3& position, const device Lamps& _2892, constant Draw& _2977)
{
    float3 sum = float3(0.0);
    float _3038;
    for (int i = 0; i < _2977.lampCount; i++)
    {
        float3 path = float3(_2892.lamp[i].position) - position;
        float d2 = dot(path, path);
        float edge = d2 * _2892.lamp[i].edge;
        bool cone = _2892.lamp[i].place < (-1.5);
        bool _3004 = edge >= 1.0;
        bool _3015;
        if (!_3004)
        {
            _3015 = (_2892.lamp[i].halo == 0.0) && (!cone);
        }
        else
        {
            _3015 = _3004;
        }
        if (_3015)
        {
            continue;
        }
        float falloff = 1.0 - (edge * edge);
        float _inverse = rsqrt(fast::max(d2, 9.9999997473787516355514526367188e-05));
        float wrap = 0.62000000476837158203125 + ((0.37999999523162841796875 * dot(outward, path)) * _inverse);
        if (cone)
        {
            _3038 = powr(fast::max(dot(ray, path) * _inverse, 0.0), 6.0);
        }
        else
        {
            _3038 = 0.0;
        }
        float through = _3038;
        int param = i;
        float3 param_1 = -path;
        sum += (float3(_2892.lamp[i].light) * (((((1.60000002384185791015625 * (wrap + through)) * falloff) * falloff) * coneIn(param, param_1, _2892)) / (1.0 + (d2 * _2892.lamp[i].core))));
    }
    return sum;
}

static inline __attribute__((always_inline))
bool submerged(constant Frame& _275)
{
    return _275.fogDistance < 0.0;
}

static inline __attribute__((always_inline))
float curtainDensity(constant Frame& _275)
{
    return mix(0.001550000044517219066619873046875, 0.0062000001780688762664794921875, cold(_275));
}

static inline __attribute__((always_inline))
float airDensity(thread const float4& sky, constant Frame& _275)
{
    float _2573;
    if (_275.fogDistance > 0.0)
    {
        _2573 = _275.fogDistance;
    }
    else
    {
        _2573 = 3140.0;
    }
    float reach = _2573;
    float damp = 1.9999999494757503271102905273438e-05 + ((0.00018000000272877514362335205078125 * sky.x) * sky.x);
    return ((((0.0003600000054575502872467041015625 * (3140.0 / reach)) + damp) * (1.0 + (0.699999988079071044921875 * _275.duskGlow.w))) + (curtainDensity(_275) * sky.y)) + (((0.02099999971687793731689453125 * sky.z) * sky.z) * sky.z);
}

static inline __attribute__((always_inline))
float2 crossedFronts(thread const float3& ray, thread const float& reach, constant Frame& _275)
{
    float2 sum = float2(0.0);
    float level0 = fast::max(length(ray.xz), 0.001000000047497451305389404296875);
    float2 ahead = ray.xz / float2(level0);
    float2 roof = float2(1290.0 / (fast::max(ray.y, 0.0) + 0.100000001490116119384765625), 1000000.0);
    float2 floors = float2(0.0);
    if (ray.y > 0.0)
    {
        roof.y = (fast::max(150.0 - _275.eye[1u], 0.0) / ray.y) * level0;
    }
    else
    {
        floors.y = (fast::max(_275.eye[1u] - 150.0, 0.0) / fast::max(-ray.y, 9.9999997473787516355514526367188e-05)) * level0;
    }
    float2 last = fast::min(roof, float2(reach * level0));
    for (int i = 0; i < _275.frontCount; i++)
    {
        float4 spot = _275.front[3 * i];
        float2 from = (float2(_275.eye[0], _275.eye[2]) - spot.xy) / float2(spot.z);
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
        float2 share = _275.front[(3 * i) + 2].yz;
        sum += ((float2(share.x, (share.y * share.y) * share.y) * depth) * exp((-0.0001599999959580600261688232421875) * distant));
    }
    return sum;
}

static inline __attribute__((always_inline))
float3 bowColors(thread const float& place)
{
    float3 from = (float3(place) - float3(0.920000016689300537109375, 0.550000011920928955078125, 0.07999999821186065673828125)) / float3(0.4000000059604644775390625, 0.3300000131130218505859375, 0.36000001430511474609375);
    return exp((-from) * from);
}

static inline __attribute__((always_inline))
float3 rainbowLight(thread const float3& ray, thread const float& rain, constant Frame& _275)
{
    if (_275.rainbow <= 0.0)
    {
        return float3(0.0);
    }
    float away = degrees(acos(fast::clamp(-dot(ray, _275.skySun.xyz), -1.0, 1.0)));
    if (away > 57.0)
    {
        return float3(0.0);
    }
    float param = (away - 40.59999847412109375) / 1.7999999523162841796875;
    float3 first = bowColors(param) + float3(0.1599999964237213134765625 * (1.0 - smoothstep(39.0, 42.0, away)));
    float param_1 = (53.40000152587890625 - away) / 3.0;
    float3 second = bowColors(param_1) * smoothstep(1.2000000476837158203125, 3.599999904632568359375, rain);
    float param_2 = fast::max(_275.skySun.y, 0.0);
    return (throughAir(param_2, _275) * (0.100000001490116119384765625 * _275.rainbow)) * (first + (second * 0.2599999904632568359375));
}

static inline __attribute__((always_inline))
float veilAlong(thread const float3& ray, thread const float& distanceToEye, constant Frame& _275, thread float& veil, thread float3& veilLight)
{
    if (_275.frontCount == 0)
    {
        return 0.0;
    }
    float3 param = ray;
    float param_1 = distanceToEye;
    float2 thick = crossedFronts(param, param_1, _275) * mix(float2(0.00340000004507601261138916015625, 0.006000000052154064178466796875), float2(curtainDensity(_275), 0.02099999971687793731689453125), _275.weatherHere.yz);
    float sum = thick.x + thick.y;
    if (sum < 9.9999997473787516355514526367188e-05)
    {
        return 0.0;
    }
    veilLight = (greyColor(_275) * ((mix(mix(0.4600000083446502685546875, 0.75, _275.weatherHere.y), 1.0, cold(_275)) * thick.x) + (mix(1.4500000476837158203125, 1.10000002384185791015625, _275.weatherHere.z) * thick.y))) / float3(sum);
    float3 param_2 = ray;
    float param_3 = thick.x;
    veilLight += ((rainbowLight(param_2, param_3, _275) * thick.x) / float3(sum));
    veil = 1.0 - exp(-sum);
    return sum;
}

static inline __attribute__((always_inline))
float3 hazeAt(thread const float& distanceToEye, constant Frame& _275, thread float& veil, thread float3& veilLight, thread float3& position)
{
    if (submerged(_275))
    {
        float d = distanceToEye / (-_275.fogDistance);
        float3 transmission = exp(float3(-3.900000095367431640625, -1.5, -1.17999994754791259765625) * d);
        return float3(1.0) - (transmission * (1.0 - smoothstep(0.37999999523162841796875, 1.0, d)));
    }
    float fog = _275.baseWeather.z;
    float _2727;
    if (_275.fogDistance > 0.0)
    {
        _2727 = _275.fogDistance;
    }
    else
    {
        _2727 = 3140.0;
    }
    float reach = _2727;
    float4 param = _275.baseWeather;
    float density = airDensity(param, _275);
    float2 ends = fast::max(float2(position.y, _275.eye[1u]), float2(0.0));
    float2 low = exp(ends * (-0.006000000052154064178466796875));
    float layer = ((low.x + low.y) + (4.0 * sqrt(low.x * low.y))) / 6.0;
    density *= mix(1.0, fast::max(0.4199999868869781494140625, layer), fog);
    float3 scatter = mix(float3(0.7200000286102294921875, 1.0, 1.41999995708465576171875), float3(1.0), float3(fast::clamp(fog + _275.baseWeather.y, 0.0, 1.0)));
    float way = fast::max(0.0, distanceToEye - 3.0);
    float3 param_1 = fast::normalize(position - float3(_275.eye));
    float param_2 = way;
    float _2796 = veilAlong(param_1, param_2, _275, veil, veilLight);
    float curtain = _2796;
    veil = fast::max(veil, curtain / ((curtain + (way * density)) + 9.9999997473787516355514526367188e-05));
    float3 fade = float3(1.0) - exp((scatter * ((-way) * density)) - float3(curtain));
    return mix(fade, float3(1.0), float3(smoothstep(0.4600000083446502685546875 * reach, reach, distanceToEye)));
}

static inline __attribute__((always_inline))
float3 embers(thread const float& toward, thread float3& emberLight)
{
    return emberLight * (float3(0.89999997615814208984375 * powr(toward, 3.0)) + (float3(1.0, 1.4500000476837158203125, 0.800000011920928955078125) * (1.5 * powr(toward, 14.0))));
}

static inline __attribute__((always_inline))
float3 flashGlow(thread const float3& ray, constant Frame& _275)
{
    if (_275.storm.z <= 0.0)
    {
        return float3(0.0);
    }
    float3 strike = fast::normalize(float3(_275.storm.x - _275.eye[0u], 420.0, _275.storm.y - _275.eye[2u]));
    float toward = fast::max(dot(ray, strike), 0.0);
    return flashLight(_275) * ((0.300000011920928955078125 + ((0.449999988079071044921875 * toward) * toward)) + (1.60000002384185791015625 * powr(toward, 14.0)));
}

static inline __attribute__((always_inline))
float3 airColor(thread const float3& ray, thread float4& weather, constant Frame& _275, thread float& veil, thread float3& veilLight, thread float3& sunLight, thread float3& airLight, thread float3& emberLight)
{
    if (submerged(_275))
    {
        float sky = smoothstep(-0.75, 0.949999988079071044921875, ray.y);
        float light = mix(0.0949999988079071044921875, 1.0, daylight(_275)) * (1.0 - (0.36000001430511474609375 * weather.y));
        float depth = fast::max(0.0, (-_275.eye[1u]) - 3.0);
        return (mix(float3(0.008000000379979610443115234375, 0.06800000369548797607421875, 0.10999999940395355224609375), float3(0.032999999821186065673828125, 0.319999992847442626953125, 0.3499999940395355224609375), float3(sky)) * light) * exp((-0.078000001609325408935546875) * depth);
    }
    float toward = fast::max(dot(ray, _275.skySun.xyz), 0.0);
    float glow = (0.054999999701976776123046875 * powr(toward, 5.0)) + (0.12999999523162841796875 * powr(toward, 40.0));
    float param = toward;
    float3 low = ((sunLight * glow) * daylight(_275)) + embers(param, emberLight);
    float3 param_1 = ray;
    return mix(airLight + low, veilLight, float3(veil)) + flashGlow(param_1, _275);
}

static inline __attribute__((always_inline))
void billow(thread const float3& middle, thread const float& radius, thread const float3& color, thread const float& spin, thread const float& number, thread float4& weather, constant Frame& _275, thread float& thunder, thread float& veil, thread float3& veilLight, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, thread float3& emberLight, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, texture2d_array<float> shadowMap, sampler shadowMapSmplr, thread float3& offset, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr, texture3d<float> skyVolume, sampler skyVolumeSmplr, thread float& away, const device Lamps& _2892, constant Draw& _2977, thread float& depth, thread float2& corner, thread uint& gl_VertexIndex, thread float2& grain, thread float4& gl_Position, thread float (&gl_ClipDistance)[1], thread float3& lit)
{
    float3 ray = middle - float3(_275.eye);
    float3 forward = float3(_275.viewProjection[0].w, _275.viewProjection[1].w, _275.viewProjection[2].w);
    away = dot(forward, ray);
    depth = radius;
    corner = (float2(float(int(gl_VertexIndex) & 1), float(int(gl_VertexIndex) >> 1)) * 2.0) - float2(1.0);
    float param = number + 0.100000001490116119384765625;
    float param_1 = number + 0.89999997615814208984375;
    grain = ((float2x2(float2(cos(spin), sin(spin)), float2(-sin(spin), cos(spin))) * corner) * 0.0900000035762786865234375) + float2(chance(param), chance(param_1));
    float3 upper = float3(_275.viewProjection[0].y, _275.viewProjection[1].y, _275.viewProjection[2].y);
    float3 up = fast::normalize(upper - (forward * dot(upper, forward)));
    float3 right = cross(forward, up);
    float3 outward = (right * corner.x) + (up * corner.y);
    position = middle + (outward * radius);
    offset = position - float3(_275.origin);
    gl_Position = _275.viewProjection * float4(offset, 1.0);
    gl_ClipDistance[0] = 1.0;
    float2 param_2 = position.xz;
    setDaylight(param_2, weather, _275, thunder, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight);
    float3 toward = ray / float3(fast::max(length(ray), 0.001000000047497451305389404296875));
    float3 normal = fast::normalize(outward - (forward * 0.5));
    float3 param_3 = normal;
    float3 param_4 = toward;
    float3 param_5 = normal;
    float3 param_6 = toward;
    lit = color * (daylightIn(param_3, param_4, weather, _275, sunLight, domeLight, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr, offset, shadowDepth, shadowDepthSmplr, skyVolume, skyVolumeSmplr, away) + lampsIn(param_5, param_6, position, _2892, _2977));
    float param_7 = length(ray);
    float3 _3234 = hazeAt(param_7, _275, veil, veilLight, position);
    float3 haze = _3234;
    float3 param_8 = toward;
    lit = mix(lit, airColor(param_8, weather, _275, veil, veilLight, sunLight, airLight, emberLight), haze);
}

vertex rpc_main_out rpc_main(constant Frame& _275 [[buffer(0)]], constant Draw& _2977 [[buffer(1)]], const device Lamps& _2892 [[buffer(2)]], const device Puffs& _3371 [[buffer(3)]], texture2d_array<float> shadowMap [[texture(0)]], texture2d_array<float> shadowDepth [[texture(1)]], texture2d<float> noiseMap [[texture(2)]], texture3d<float> skyVolume [[texture(3)]], sampler shadowMapSmplr [[sampler(0)]], sampler shadowDepthSmplr [[sampler(1)]], sampler noiseMapSmplr [[sampler(2)]], sampler skyVolumeSmplr [[sampler(3)]], uint gl_VertexIndex [[vertex_id]], uint gl_InstanceIndex [[instance_id]])
{
    rpc_main_out out = {};
    float4 weather = _275.weatherHere;
    float thunder = _275.storm.w;
    float veil = 0.0;
    float3 veilLight = float3(0.0);
    float4 place = _3371.puffs[5 * int(gl_InstanceIndex)];
    float4 way = _3371.puffs[(5 * int(gl_InstanceIndex)) + 1];
    float4 look = _3371.puffs[(5 * int(gl_InstanceIndex)) + 2];
    float4 shine = _3371.puffs[(5 * int(gl_InstanceIndex)) + 3];
    float4 form = _3371.puffs[(5 * int(gl_InstanceIndex)) + 4];
    float age = fast::max(_275.time - place.w, 0.0);
    float turn = fast::min(age / way.w, 1.0);
    float number = (61.0 * fract(place.w)) + (13.0 * fract(dot(place.xyz, float3(0.37000000476837158203125, 0.709999978542327880859375, 0.5299999713897705078125))));
    float slowed = (1.0 - exp((-2.599999904632568359375) * age)) / 2.599999904632568359375;
    float puddle = 0.0;
    float spray = 1.0;
    float3 sunLight;
    float3 domeLight;
    float3 zenithLight;
    float3 coverLight;
    float3 airLight;
    float3 lateLight;
    float3 emberLight;
    float3 position;
    float3 offset;
    if (form.w > 0.0)
    {
        float3 param = place.xyz;
        float param_1;
        float _3449 = sprayAt(param, param_1, weather, _275, thunder, noiseMap, noiseMapSmplr, position, skyVolume, skyVolumeSmplr);
        puddle = param_1;
        spray = _3449;
    }
    float3 middle = place.xyz + (way.xyz * slowed);
    middle.y += (((0.699999988079071044921875 * form.x) * form.w) + (form.z * age));
    float2 param_2 = place.xz;
    float param_3 = _275.time;
    float param_4 = age;
    float3 _3493 = middle;
    float2 _3495 = _3493.xz + (float2(-0.959999978542327880859375, 0.2800000011920928955078125) * ((2.599999904632568359375 * breeze(_275)) * (carried(param_2, param_3, param_4) - (0.64999997615814208984375 * slowed))));
    middle.x = _3495.x;
    middle.z = _3495.y;
    float param_5 = number;
    float radius = ((form.x + (form.y * sqrt(turn))) * (0.75 + (0.5 * chance(param_5)))) * (1.0 + ((0.3499999940395355224609375 * form.w) * puddle));
    out.cover = (((look.w * smoothstep(0.0, 0.0599999986588954925537109375, turn)) * (1.0 - turn)) * sqrt(1.0 - turn)) * mix(1.0, spray, form.w);
    out.grit = shine.w;
    out.near = fast::clamp(9.0 * (form.x + form.y), 0.60000002384185791015625, 3.2000000476837158203125);
    if (form.w > 0.0)
    {
        position = middle;
        float3 param_6 = float3(0.0);
        out.cover *= (1.0 - (form.w * surroundings(param_6, _275, position, skyVolume, skyVolumeSmplr).y));
    }
    float param_7 = number + 0.300000011920928955078125;
    float param_8 = number + 0.5;
    float3 param_9 = middle;
    float param_10 = radius;
    float3 param_11 = look.xyz;
    float param_12 = (6.283199787139892578125 * chance(param_7)) + ((chance(param_8) - 0.5) * age);
    float param_13 = number;
    billow(param_9, param_10, param_11, param_12, param_13, weather, _275, thunder, veil, veilLight, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr, offset, shadowDepth, shadowDepthSmplr, skyVolume, skyVolumeSmplr, out.away, _2892, _2977, out.depth, out.corner, gl_VertexIndex, out.grain, out.gl_Position, out.gl_ClipDistance, out.lit);
    out.lit += (shine.xyz * powr(form.x / radius, 3.0));
    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
    return out;
}
