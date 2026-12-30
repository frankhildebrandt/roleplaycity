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

// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()
template<typename Tx, typename Ty>
inline Tx mod(Tx x, Ty y)
{
    return x - y * floor(x / y);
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

struct Face
{
    float3 side;
    float3 up;
};

struct Grain
{
    float3 tone;
    float2 slope;
    float height;
    float gloss;
    float open;
};

struct Finish
{
    float3 normal;
    float gloss;
    float open;
};

struct Surf
{
    float height;
    float slope;
    float broken;
    float phase;
    float front;
};

struct Swash
{
    float level0;
    float damp;
    float rush;
    float mark;
};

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

struct LampRay
{
    float3 direction;
    float3 energy;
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

struct Cells
{
    uint4 lampCells[1];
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
    float4 colDiffuse;
    packed_float3 glow;
    int surface;
    float4 body;
};

constant spvUnsafeArray<float, 15> _2780 = spvUnsafeArray<float, 15>({ 0.0, 0.01200000010430812835693359375, 0.02999999932944774627685546875, 0.0, 0.039999999105930328369140625, 0.0, 0.0, 0.0, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0 });
constant spvUnsafeArray<float, 15> _2838 = spvUnsafeArray<float, 15>({ 0.550000011920928955078125, 0.5, 0.800000011920928955078125, 0.3300000131130218505859375, 0.2800000011920928955078125, 0.62000000476837158203125, 0.4199999868869781494140625, 0.5, 0.5, 0.4199999868869781494140625, 0.62000000476837158203125, 0.699999988079071044921875, 0.449999988079071044921875, 0.550000011920928955078125, 0.12999999523162841796875 });
constant spvUnsafeArray<float4, 5> _9701 = spvUnsafeArray<float4, 5>({ float4(-0.959999978542327880859375, 0.2800000011920928955078125, 0.12080000340938568115234375, 1.0887000560760498046875), float4(-0.998899996280670166015625, -0.0478000007569789886474609375, 0.19040000438690185546875, 1.36670005321502685546875), float4(-0.71619999408721923828125, 0.697899997234344482421875, 0.3307000100612640380859375, 1.8011000156402587890625), float4(-0.8931000232696533203125, -0.4499000012874603271484375, 0.50269997119903564453125, 2.2205998897552490234375), float4(-0.28799998760223388671875, 0.95759999752044677734375, 0.757000029087066650390625, 2.725100040435791015625) });
constant spvUnsafeArray<float2, 5> _9714 = spvUnsafeArray<float2, 5>({ float2(0.4199999868869781494140625, 0.1599999964237213134765625), float2(0.23999999463558197021484375, 0.17000000178813934326171875), float2(0.0599999986588954925537109375, 0.2700000107288360595703125), float2(0.0, 0.189999997615814208984375), float2(0.0, 0.119999997317790985107421875) });

struct rpc_main_out
{
    float4 finalColor [[color(0)]];
    float4 finalMotion [[color(1)]];
    float4 finalAlbedo [[color(2)]];
};

struct rpc_main_in
{
    float3 offset [[user(locn0)]];
    float3 normal [[user(locn1)]];
    float4 tint [[user(locn2)]];
    float2 uv [[user(locn3)]];
    float2 secondary [[user(locn4)]];
    float lodStep [[user(locn5), flat]];
    float3 former [[user(locn7)]];
};

static inline __attribute__((always_inline))
void recordMotion(thread const bool& lasting, thread const bool& cameraOwner, constant Frame& _895, thread float3& offset, thread float3& former, thread float4& finalMotion)
{
    float4 now = _895.viewProjection * float4(offset, 1.0);
    float4 before = _895.previousView * float4(former, 1.0);
    bool _1383 = _895.tracking > 0.0;
    bool _1390;
    if (_1383)
    {
        _1390 = before.w > 0.00999999977648258209228515625;
    }
    else
    {
        _1390 = _1383;
    }
    bool known = _1390;
    float2 _1393;
    if (known)
    {
        _1393 = (((now.xy / float2(now.w)) - _895.jitter) - (before.xy / float2(before.w))) * 0.5;
    }
    else
    {
        _1393 = float2(0.0);
    }
    float2 travel = _1393;
    float mask = float(cameraOwner);
    float4 _1426;
    if (_895.tracking > 0.0)
    {
        _1426 = float4(select(float2(4.0), travel, bool2(lasting)), mask, 1.0);
    }
    else
    {
        _1426 = float4(mask);
    }
    finalMotion = _1426;
}

static inline __attribute__((always_inline))
void recordAlbedo(thread const float3& reflected, thread const float& cover, thread float4& finalAlbedo)
{
    finalAlbedo = float4(sqrt(fast::clamp(reflected, float3(0.0), float3(1.0))), cover);
}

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
    float _993;
    if (lag > 0.0)
    {
        _993 = sqrt(aside2 + chord2);
    }
    else
    {
        _993 = _distance;
    }
    float nearest = _993;
    float param = (spot.w - lag) / 90.0;
    float _1012 = ease(param);
    float param_1 = nearest / spot.z;
    return ((way.w * _1012) * fast::max(1.0 - ((lag + way.z) / 240.0), 0.0)) * withinFront(param_1).y;
}

static inline __attribute__((always_inline))
void visitWeather(thread const float2& place, thread float4& weather, constant Frame& _895, thread float& thunder)
{
    if (_895.frontCount == 0)
    {
        return;
    }
    weather = _895.baseWeather;
    thunder = _895.baseThunder;
    for (int i = 0; i < _895.frontCount; i++)
    {
        float4 spot = _895.front[3 * i];
        float4 way = _895.front[(3 * i) + 1];
        float2 from = place - spot.xy;
        float _distance = length(from);
        if (_distance > ((1.60000002384185791015625 * spot.z) + (240.0 * length(way.xy))))
        {
            continue;
        }
        float param = _distance / spot.z;
        float4 share = _895.front[(3 * i) + 2] * withinFront(param);
        float4 param_1 = spot;
        float4 param_2 = way;
        float2 param_3 = from;
        float param_4 = _distance;
        weather = fast::max(weather, float4(share.xyz, frontMoisture(param_1, param_2, param_3, param_4)));
        thunder = fast::max(thunder, share.w);
    }
}

static inline __attribute__((always_inline))
float3 throughAir(thread const float& height, constant Frame& _895)
{
    float path = (1.0 / (height + (0.02500000037252902984619140625 * exp((-11.0) * height)))) - 1.0;
    return float3(3.0, 2.8599998950958251953125, 2.61999988555908203125) * exp(float3(0.039999999105930328369140625, 0.087999999523162841796875, 0.185000002384185791015625) * ((-path) * (1.0 + (0.449999988079071044921875 * _895.duskGlow.w))));
}

static inline __attribute__((always_inline))
float3 sunColor(thread float4& weather, constant Frame& _895)
{
    float param = fast::max(_895.skySun.y, 0.0);
    float3 key = (throughAir(param, _895) * smoothstep(0.0, 0.07500000298023223876953125, _895.skySun.y)) + (float3(0.1500000059604644775390625, 0.22200000286102294921875, 0.3449999988079071044921875) * smoothstep(0.0199999995529651641845703125, 0.300000011920928955078125, -_895.skySun.y));
    return (key * (1.0 - (0.949999988079071044921875 * weather.x))) * (1.0 - (0.75 * weather.z));
}

static inline __attribute__((always_inline))
float daylight(constant Frame& _895)
{
    return smoothstep(-0.1500000059604644775390625, 0.20999999344348907470703125, _895.skySun.y);
}

static inline __attribute__((always_inline))
float dusk(thread float4& weather, constant Frame& _895)
{
    return (1.0 - smoothstep(0.0, (_895.skySun.y > 0.0) ? 0.4600000083446502685546875 : 0.17000000178813934326171875, abs(_895.skySun.y))) * (1.0 - weather.x);
}

static inline __attribute__((always_inline))
float twilight(thread float4& weather, constant Frame& _895)
{
    return ((1.0 - smoothstep(-0.100000001490116119384765625, 0.100000001490116119384765625, _895.skySun.y)) * smoothstep(-0.37999999523162841796875, -0.07999999821186065673828125, _895.skySun.y)) * (1.0 - weather.z);
}

static inline __attribute__((always_inline))
float late(thread float4& weather, constant Frame& _895)
{
    return (smoothstep(-0.20999999344348907470703125, -0.039999999105930328369140625, _895.skySun.y) * (1.0 - smoothstep(0.02999999932944774627685546875, 0.2599999904632568359375, _895.skySun.y))) * (1.0 - weather.x);
}

static inline __attribute__((always_inline))
float gloom(thread float& thunder)
{
    return 1.0 - (0.449999988079071044921875 * thunder);
}

static inline __attribute__((always_inline))
float3 flashLight(constant Frame& _895)
{
    return float3(0.4199999868869781494140625, 0.5, 0.7200000286102294921875) * _895.storm.z;
}

static inline __attribute__((always_inline))
float3 domeColor(thread float4& weather, constant Frame& _895, thread float& thunder)
{
    float day = daylight(_895);
    float3 clear = ((mix(float3(0.0280000008642673492431640625, 0.0439999997615814208984375, 0.09399999678134918212890625), float3(0.449999988079071044921875, 0.5299999713897705078125, 0.660000026226043701171875), float3(day)) + (((_895.duskGlow.xyz * 0.189999997615814208984375) + float3(0.0, 0.0, 0.006000000052154064178466796875)) * dusk(weather, _895))) + (float3(0.0500000007450580596923828125, 0.092000000178813934326171875, 0.20499999821186065673828125) * twilight(weather, _895))) + ((_895.afterglow.xyz * 0.20000000298023223876953125) * late(weather, _895));
    float3 cover = mix(float3(0.04500000178813934326171875, 0.056000001728534698486328125, 0.07999999821186065673828125), float3(0.7200000286102294921875, 0.7599999904632568359375, 0.819999992847442626953125), float3(day));
    return ((mix(clear, cover, float3(fast::max(weather.x, 0.699999988079071044921875 * weather.z))) * (1.0 - (0.2199999988079071044921875 * weather.y))) * gloom(thunder)) + flashLight(_895);
}

static inline __attribute__((always_inline))
float3 greyColor(constant Frame& _895)
{
    return mix(float3(0.008000000379979610443115234375, 0.010999999940395355224609375, 0.0170000009238719940185546875), float3(0.569999992847442626953125, 0.62999999523162841796875, 0.680000007152557373046875), float3(daylight(_895)));
}

static inline __attribute__((always_inline))
float3 horizonColor(thread float4& weather, constant Frame& _895, thread float& thunder)
{
    float day = daylight(_895);
    float3 noon = mix(float3(0.579999983310699462890625, 0.920000016689300537109375, 1.2799999713897705078125), float3(0.959999978542327880859375, 1.0, 1.0299999713897705078125), float3(0.5 * _895.duskGlow.w));
    float3 clear = (mix(float3(0.00650000013411045074462890625, 0.01200000010430812835693359375, 0.02899999916553497314453125), noon, float3(day)) + ((((_895.duskGlow.xyz * 0.7599999904632568359375) - float3(0.0, 0.0199999995529651641845703125, 0.180000007152557373046875)) * dusk(weather, _895)) * day)) + (float3(0.0949999988079071044921875, 0.13500000536441802978515625, 0.23499999940395355224609375) * twilight(weather, _895));
    return (mix(clear, greyColor(_895), float3(fast::clamp((weather.x * 0.85000002384185791015625) + (weather.z * 0.5), 0.0, 1.0))) * (1.0 - (0.25 * weather.y))) * gloom(thunder);
}

static inline __attribute__((always_inline))
float3 zenithColor(thread float4& weather, constant Frame& _895, thread float& thunder)
{
    float3 noon = mix(float3(0.02999999932944774627685546875, 0.2150000035762786865234375, 0.7400000095367431640625), float3(0.119999997317790985107421875, 0.3300000131130218505859375, 0.75), float3(0.60000002384185791015625 * _895.duskGlow.w));
    float3 clear = mix(float3(0.001599999959580600261688232421875, 0.00319999991916120052337646484375, 0.011500000022351741790771484375), fast::max(noon, float3(0.0)), float3(daylight(_895))) + (float3(0.01200000010430812835693359375, 0.034000001847743988037109375, 0.119999997317790985107421875) * twilight(weather, _895));
    return mix(clear, horizonColor(weather, _895, thunder) * 0.89999997615814208984375, float3(fast::max(smoothstep(0.3499999940395355224609375, 1.0, weather.x), 0.800000011920928955078125 * weather.z)));
}

static inline __attribute__((always_inline))
void setDaylight(thread float4& weather, constant Frame& _895, thread float& thunder, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, thread float3& emberLight)
{
    sunLight = sunColor(weather, _895);
    domeLight = domeColor(weather, _895, thunder);
    zenithLight = zenithColor(weather, _895, thunder);
    float3 _2045 = horizonColor(weather, _895, thunder);
    airLight = _2045;
    coverLight = _2045;
    lateLight = _895.afterglow.xyz * late(weather, _895);
    emberLight = _895.duskGlow.xyz * late(weather, _895);
    if (_895.frontCount == 0)
    {
        return;
    }
    float4 local = weather;
    float loud = thunder;
    weather = _895.baseWeather;
    thunder = _895.baseThunder;
    airLight = horizonColor(weather, _895, thunder);
    lateLight = _895.afterglow.xyz * late(weather, _895);
    emberLight = _895.duskGlow.xyz * late(weather, _895);
    weather = local;
    thunder = loud;
}

static inline __attribute__((always_inline))
void setDaylight(thread const float2& place, thread float4& weather, constant Frame& _895, thread float& thunder, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, thread float3& emberLight)
{
    float2 param = place;
    visitWeather(param, weather, _895, thunder);
    setDaylight(weather, _895, thunder, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight);
}

static inline __attribute__((always_inline))
bool submerged(constant Frame& _895)
{
    return _895.fogDistance < 0.0;
}

static inline __attribute__((always_inline))
int tag()
{
    return 62;
}

static inline __attribute__((always_inline))
bool tagged(thread const int& value)
{
    return tag() == value;
}

static inline __attribute__((always_inline))
float3 embers(thread const float& toward, thread float3& emberLight)
{
    return emberLight * (float3(0.89999997615814208984375 * powr(toward, 3.0)) + (float3(1.0, 1.4500000476837158203125, 0.800000011920928955078125) * (1.5 * powr(toward, 14.0))));
}

static inline __attribute__((always_inline))
float3 flashGlow(thread const float3& ray, constant Frame& _895)
{
    if (_895.storm.z <= 0.0)
    {
        return float3(0.0);
    }
    float3 strike = fast::normalize(float3(_895.storm.x - _895.eye[0u], 420.0, _895.storm.y - _895.eye[2u]));
    float toward = fast::max(dot(ray, strike), 0.0);
    return flashLight(_895) * ((0.300000011920928955078125 + ((0.449999988079071044921875 * toward) * toward)) + (1.60000002384185791015625 * powr(toward, 14.0)));
}

static inline __attribute__((always_inline))
float3 airColor(thread const float3& ray, thread float4& weather, constant Frame& _895, thread float& veil, thread float3& veilLight, thread float3& sunLight, thread float3& airLight, thread float3& emberLight)
{
    if (submerged(_895))
    {
        float sky = smoothstep(-0.75, 0.949999988079071044921875, ray.y);
        float light = mix(0.0949999988079071044921875, 1.0, daylight(_895)) * (1.0 - (0.36000001430511474609375 * weather.y));
        float depth = fast::max(0.0, (-_895.eye[1u]) - 3.0);
        return (mix(float3(0.008000000379979610443115234375, 0.06800000369548797607421875, 0.10999999940395355224609375), float3(0.032999999821186065673828125, 0.319999992847442626953125, 0.3499999940395355224609375), float3(sky)) * light) * exp((-0.078000001609325408935546875) * depth);
    }
    float toward = fast::max(dot(ray, _895.skySun.xyz), 0.0);
    float glow = (0.054999999701976776123046875 * powr(toward, 5.0)) + (0.12999999523162841796875 * powr(toward, 40.0));
    float param = toward;
    float3 low = ((sunLight * glow) * daylight(_895)) + embers(param, emberLight);
    float3 param_1 = ray;
    return mix(airLight + low, veilLight, float3(veil)) + flashGlow(param_1, _895);
}

static inline __attribute__((always_inline))
float2 tiled(thread const float2& near, thread const float2& start, thread const float& scale)
{
    return (near * scale) + fract(start * scale);
}

static inline __attribute__((always_inline))
float2 ground(thread const float& scale, constant Frame& _895, thread float3& offset)
{
    float2 param = offset.xz;
    float2 param_1 = float2(_895.origin[0], _895.origin[2]);
    float param_2 = scale;
    return tiled(param, param_1, param_2);
}

static inline __attribute__((always_inline))
float airDensity(thread const float4& sky, constant Frame& _895)
{
    float _5196;
    if (_895.fogDistance > 0.0)
    {
        _5196 = _895.fogDistance;
    }
    else
    {
        _5196 = 3140.0;
    }
    float reach = _5196;
    return (((0.0003600000054575502872467041015625 * (3140.0 / reach)) * (1.0 + (0.699999988079071044921875 * _895.duskGlow.w))) + (0.001550000044517219066619873046875 * sky.y)) + (((0.02099999971687793731689453125 * sky.z) * sky.z) * sky.z);
}

static inline __attribute__((always_inline))
float2 crossedFronts(thread const float3& ray, thread const float& reach, constant Frame& _895)
{
    float2 sum = float2(0.0);
    float level0 = fast::max(length(ray.xz), 0.001000000047497451305389404296875);
    float2 ahead = ray.xz / float2(level0);
    float2 roof = float2(1290.0 / (fast::max(ray.y, 0.0) + 0.100000001490116119384765625), 1000000.0);
    float2 floors = float2(0.0);
    if (ray.y > 0.0)
    {
        roof.y = (fast::max(150.0 - _895.eye[1u], 0.0) / ray.y) * level0;
    }
    else
    {
        floors.y = (fast::max(_895.eye[1u] - 150.0, 0.0) / fast::max(-ray.y, 9.9999997473787516355514526367188e-05)) * level0;
    }
    float2 last = fast::min(roof, float2(reach * level0));
    for (int i = 0; i < _895.frontCount; i++)
    {
        float4 spot = _895.front[3 * i];
        float2 from = (float2(_895.eye[0], _895.eye[2]) - spot.xy) / float2(spot.z);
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
        float2 share = _895.front[(3 * i) + 2].yz;
        sum += ((float2(share.x, (share.y * share.y) * share.y) * depth) * exp((-0.0001599999959580600261688232421875) * distant));
    }
    return sum;
}

static inline __attribute__((always_inline))
float veilAlong(thread const float3& ray, thread const float& distanceToEye, constant Frame& _895, thread float& veil, thread float3& veilLight)
{
    if (_895.frontCount == 0)
    {
        return 0.0;
    }
    float3 param = ray;
    float param_1 = distanceToEye;
    float2 thick = crossedFronts(param, param_1, _895) * mix(float2(0.00340000004507601261138916015625, 0.006000000052154064178466796875), float2(0.001550000044517219066619873046875, 0.02099999971687793731689453125), _895.weatherHere.yz);
    float sum = thick.x + thick.y;
    if (sum < 9.9999997473787516355514526367188e-05)
    {
        return 0.0;
    }
    veilLight = (greyColor(_895) * ((mix(0.4600000083446502685546875, 0.75, _895.weatherHere.y) * thick.x) + (mix(1.4500000476837158203125, 1.10000002384185791015625, _895.weatherHere.z) * thick.y))) / float3(sum);
    veil = 1.0 - exp(-sum);
    return sum;
}

static inline __attribute__((always_inline))
float3 hazeAt(thread const float& distanceToEye, constant Frame& _895, thread float& veil, thread float3& veilLight, thread float3& position)
{
    if (submerged(_895))
    {
        float d = distanceToEye / (-_895.fogDistance);
        float3 transmission = exp(float3(-3.900000095367431640625, -1.5, -1.17999994754791259765625) * d);
        return float3(1.0) - (transmission * (1.0 - smoothstep(0.37999999523162841796875, 1.0, d)));
    }
    float fog = _895.baseWeather.z;
    float _5319;
    if (_895.fogDistance > 0.0)
    {
        _5319 = _895.fogDistance;
    }
    else
    {
        _5319 = 3140.0;
    }
    float reach = _5319;
    float4 param = _895.baseWeather;
    float density = airDensity(param, _895);
    float2 ends = fast::max(float2(position.y, _895.eye[1u]), float2(0.0));
    float2 low = exp(ends * (-0.006000000052154064178466796875));
    float layer = ((low.x + low.y) + (4.0 * sqrt(low.x * low.y))) / 6.0;
    density *= mix(1.0, fast::max(0.4199999868869781494140625, layer), fog);
    float3 scatter = mix(float3(0.7200000286102294921875, 1.0, 1.41999995708465576171875), float3(1.0), float3(fast::clamp(fog + _895.baseWeather.y, 0.0, 1.0)));
    float way = fast::max(0.0, distanceToEye - 3.0);
    float3 param_1 = fast::normalize(position - float3(_895.eye));
    float param_2 = way;
    float _5387 = veilAlong(param_1, param_2, _895, veil, veilLight);
    float curtain = _5387;
    veil = fast::max(veil, curtain / ((curtain + (way * density)) + 9.9999997473787516355514526367188e-05));
    float3 fade = float3(1.0) - exp((scatter * ((-way) * density)) - float3(curtain));
    return mix(fade, float3(1.0), float3(smoothstep(0.4600000083446502685546875 * reach, reach, distanceToEye)));
}

static inline __attribute__((always_inline))
float3 underside(thread const float3& ray, thread const float& dist, thread float4& weather, constant Frame& _895, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& emberLight, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position)
{
    float3 param = ray;
    float3 deep = airColor(param, weather, _895, veil, veilLight, sunLight, airLight, emberLight);
    float param_1 = 0.0570000000298023223876953125;
    float2 a = noiseMap.sample(noiseMapSmplr, (ground(param_1, _895, offset) + (float2(0.01899999938905239105224609375, 0.006000000052154064178466796875) * _895.time))).xw;
    float param_2 = 0.12399999797344207763671875;
    float2 b = noiseMap.sample(noiseMapSmplr, (ground(param_2, _895, offset) + (float2(-0.0130000002682209014892578125, -0.017999999225139617919921875) * _895.time))).wx;
    float3 ripple = fast::normalize(ray + (float3(a.x - b.x, 0.0, a.y - b.y) * 0.300000011920928955078125));
    float cone = smoothstep(0.569999992847442626953125, 0.730000019073486328125, ripple.y);
    float flash = powr(fast::max(0.0, dot(ripple, fast::normalize(_895.skySun.xyz + float3(0.0, 0.540000021457672119140625, 0.0)))), 38.0);
    float3 light = (domeLight * (0.7400000095367431640625 + (0.36000001430511474609375 * b.y))) + ((sunLight * flash) * daylight(_895));
    float3 ceiling = mix(deep * (0.730000019073486328125 + (0.800000011920928955078125 * a.x)), float3(0.430000007152557373046875, 0.87000000476837158203125, 0.959999978542327880859375) * light, float3(cone));
    float param_3 = dist * 0.7200000286102294921875;
    float3 _13194 = hazeAt(param_3, _895, veil, veilLight, position);
    return mix(ceiling, deep, _13194);
}

static inline __attribute__((always_inline))
float3 display(thread const float3& light)
{
    float3 x = light * 1.08000004291534423828125;
    float peak = fast::max(fast::max(x.x, x.y), fast::max(x.z, 9.9999997473787516355514526367188e-05));
    return sqrt(mix(x * ((1.0 - exp(-peak)) / peak), float3(1.0) - exp(-x), float3(0.4000000059604644775390625)));
}

static inline __attribute__((always_inline))
float3 exposed(thread const float3& light, constant Frame& _895)
{
    float3 _1623;
    if (_895.linearTarget > 0.0)
    {
        _1623 = light;
    }
    else
    {
        float3 param = light;
        _1623 = display(param);
    }
    return _1623;
}

static inline __attribute__((always_inline))
float2 cloudDrift(thread const float2& from, thread const float& moment)
{
    return (from * 0.00120000005699694156646728515625) + (float2(0.01200000010430812835693359375, 0.0040000001899898052215576171875) * moment);
}

static inline __attribute__((always_inline))
float3 beforeDrift(thread const float3& ray, thread const float4& view, constant Frame& _895)
{
    float2 param = float2(_895.eye[0], _895.eye[2]);
    float param_1 = _895.time;
    float2 param_2 = view.xy;
    float param_3 = view.z;
    float2 moved = (cloudDrift(param, param_1) - cloudDrift(param_2, param_3)) / float2(1.5499999523162841796875);
    float2 place = (ray.xz / float2(ray.y + 0.100000001490116119384765625)) + moved;
    float square = dot(place, place);
    float height = (sqrt(1.0 + (0.9900000095367431640625 * square)) - (0.100000001490116119384765625 * square)) / (1.0 + square);
    return float3(place.x * (height + 0.100000001490116119384765625), height, place.y * (height + 0.100000001490116119384765625));
}

static inline __attribute__((always_inline))
float2 domePlace(thread const float3& ray)
{
    float level0 = length(ray.xz);
    float2 _5581;
    if (level0 > 0.0)
    {
        _5581 = ray.xz / float2(level0);
    }
    else
    {
        _5581 = float2(0.0);
    }
    float2 way = _5581;
    return float2(0.5) + ((way * 0.5) * sqrt(1.0 - fast::clamp(ray.y, 0.0, 1.0)));
}

static inline __attribute__((always_inline))
float4 billows(thread const float3& ray, constant Frame& _895, texture2d<float> billowOld, sampler billowOldSmplr, texture2d<float> billowNew, sampler billowNewSmplr)
{
    float3 param = ray;
    float4 param_1 = _895.billowView[0];
    float3 param_2 = beforeDrift(param, param_1, _895);
    float3 param_3 = ray;
    float4 param_4 = _895.billowView[1];
    float3 param_5 = beforeDrift(param_3, param_4, _895);
    return (billowOld.sample(billowOldSmplr, domePlace(param_2), level(0.0)) * _895.billowView[0].w) + (billowNew.sample(billowNewSmplr, domePlace(param_5), level(0.0)) * _895.billowView[1].w);
}

static inline __attribute__((always_inline))
float grain(thread const float2& p)
{
    float3 q = fract(p.xyx * float3(0.103100001811981201171875, 0.10300000011920928955078125, 0.097300000488758087158203125));
    q += float3(dot(q, q.yzx + float3(33.3300018310546875)));
    return fract((q.x + q.y) * q.z);
}

static inline __attribute__((always_inline))
float stars(thread const float3& ray)
{
    float2 p = ray.xz * (255.0 / (0.85000002384185791015625 + ray.y));
    float2 cell = floor(p);
    float2 param = cell;
    float2 param_1 = cell + float2(71.90000152587890625);
    float2 jitter = float2(grain(param), grain(param_1));
    float spot = 1.0 - smoothstep(0.006000000052154064178466796875, 0.054999999701976776123046875, dot(fract(p) - jitter, fract(p) - jitter));
    float2 param_2 = cell + float2(39.200000762939453125);
    return spot * smoothstep(0.9769999980926513671875, 1.0, grain(param_2));
}

static inline __attribute__((always_inline))
float3 lateSky(thread const float3& ray, constant Frame& _895, thread float3& lateLight)
{
    float west = 0.5 + (0.5 * dot(fast::normalize(ray.xz + float2(9.9999997473787516355514526367188e-05)), fast::normalize(_895.skySun.xz + float2(9.9999997473787516355514526367188e-05))));
    float east = 1.0 - west;
    float belt = ((ray.y - 0.10999999940395355224609375) - (0.89999997615814208984375 * fast::max(-_895.skySun.y, 0.0))) / 0.07500000298023223876953125;
    float purple = (ray.y - 0.2700000107288360595703125) / 0.189999997615814208984375;
    return lateLight * ((((0.60000002384185791015625 * east) * east) * exp((-belt) * belt)) + ((((0.75 * west) * west) * west) * exp((-purple) * purple)));
}

static inline __attribute__((always_inline))
float wispAt(thread const float2& p, constant Frame& _895, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float field = noiseMap.sample(noiseMapSmplr, ((p * 0.032999999821186065673828125) + float2(0.2700000107288360595703125)), level(0.0)).x;
    float2 along = float2((0.86000001430511474609375 * p.x) + (0.5099999904632568359375 * p.y), (0.86000001430511474609375 * p.y) - (0.5099999904632568359375 * p.x)) + float2(0.89999997615814208984375 * (field - 0.5));
    float streaks = (0.62000000476837158203125 * noiseMap.sample(noiseMapSmplr, (along * float2(0.0350000001490116119384765625, 0.20999999344348907470703125)), level(0.0)).w) + (0.37999999523162841796875 * noiseMap.sample(noiseMapSmplr, ((along * float2(0.10999999940395355224609375, 0.829999983310699462890625)) + float2(0.4000000059604644775390625)), level(0.0)).w);
    float flakes = ((0.7200000286102294921875 * noiseMap.sample(noiseMapSmplr, (along * float2(0.300000011920928955078125, 0.439999997615814208984375)), level(0.0)).w) + (0.36000001430511474609375 * noiseMap.sample(noiseMapSmplr, ((along * float2(0.660000026226043701171875, 0.920000016689300537109375)) + float2(0.699999988079071044921875)), level(1.0)).w)) - 0.0199999995529651641845703125;
    return mix(streaks, flakes, _895.ripples) + (0.550000011920928955078125 * (field - 0.5));
}

static inline __attribute__((always_inline))
float3 behindWisps(thread const float3& sky, thread const float3& ray, thread const float& toward, constant Frame& _895, thread float3& domeLight, thread float3& lateLight, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float edge = mix(0.7400000095367431640625, 0.36000001430511474609375, _895.afterglow.w);
    float soft = mix(0.300000011920928955078125, 0.4000000059604644775390625, _895.ripples);
    float2 param = float2(_895.eye[0], _895.eye[2]);
    float param_1 = _895.time;
    float2 param_2 = (ray.xz / float2(ray.y + 0.070000000298023223876953125)) + (cloudDrift(param, param_1) * 0.300000011920928955078125);
    float cover = smoothstep(edge, edge + soft, wispAt(param_2, _895, noiseMap, noiseMapSmplr));
    cover *= (0.800000011920928955078125 * smoothstep(0.0199999995529651641845703125, 0.1599999964237213134765625, ray.y));
    float above = fast::max(_895.skySun.y + 0.070000000298023223876953125, 0.0);
    float param_3 = above;
    float3 direct = (throughAir(param_3, _895) * smoothstep(0.0, 0.100000001490116119384765625, above)) * (0.23999999463558197021484375 + (0.5 * powr(toward, 8.0)));
    float3 light = (direct + (domeLight * 0.75)) + (lateLight * (0.89999997615814208984375 + ((0.89999997615814208984375 * toward) * toward)));
    return mix(sky, light, float3(cover));
}

static inline __attribute__((always_inline))
float2 cloudsAlong(thread const float3& ray, thread const float2& from, constant Frame& _895)
{
    float2 param = from;
    float param_1 = _895.time;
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
    float _2171 = cloudBody(param, param_1, noiseMap, noiseMapSmplr);
    float2 drift = param_1;
    float body = _2171;
    return body + (0.100000001490116119384765625 * noiseMap.sample(noiseMapSmplr, ((drift * 0.38999998569488525390625) + float2(0.62999999523162841796875))).w);
}

static inline __attribute__((always_inline))
float zigzag(thread const float& height, thread const float& seed)
{
    float piece = floor(height);
    float2 param = float2(piece, seed);
    float2 param_1 = float2(piece + 1.0, seed);
    return mix(grain(param), grain(param_1), height - piece) - 0.5;
}

static inline __attribute__((always_inline))
float3 bolt(thread const float3& ray, constant Frame& _895)
{
    float seed = floor(_895.storm.x) + (0.37000000476837158203125 * floor(_895.storm.y));
    float2 way = _895.storm.xy - float2(_895.eye[0], _895.eye[2]);
    float far = length(way);
    float ahead = dot(ray.xz, way) / far;
    bool _5963 = (far < 300.0) || (ahead < 0.0500000007450580596923828125);
    bool _5972;
    if (!_5963)
    {
        float2 param = float2(seed, 3.0);
        _5972 = grain(param) > 0.5;
    }
    else
    {
        _5972 = _5963;
    }
    if (_5972)
    {
        return float3(0.0);
    }
    float2 place = ((float2(dot(ray.xz, float2(-way.y, way.x)) / far, ray.y) * far) / float2(ahead)) + float2(0.0, _895.eye[1u]);
    float height = place.y / 620.0;
    if ((height < 0.0) || (height > 1.0))
    {
        return float3(0.0);
    }
    float param_1 = 4.0 * height;
    float param_2 = seed;
    float param_3 = 15.0 * height;
    float param_4 = seed + 1.0;
    float param_5 = 47.0 * height;
    float param_6 = seed + 2.0;
    float path = ((260.0 * zigzag(param_1, param_2)) + (80.0 * zigzag(param_3, param_4))) + (24.0 * zigzag(param_5, param_6));
    float split = 0.62000000476837158203125 - height;
    float param_7 = 17.0 * height;
    float param_8 = seed + 5.0;
    float branch = (path + ((((seed - (2.0 * floor(0.5 * seed))) > 1.0) ? 260.0 : (-260.0)) * split)) + ((70.0 * zigzag(param_7, param_8)) * smoothstep(0.0, 0.100000001490116119384765625, split));
    float width = 0.0010999999940395355224609375 * far;
    float2 off = abs(float2(place.x) - float2(path, branch)) / float2(width);
    float2 shine = exp((-off) * off) + (float2(0.0500000007450580596923828125) / (float2(1.0) + ((off * 0.0199999995529651641845703125) * off)));
    float _6108;
    if (split > 0.0)
    {
        _6108 = (0.3499999940395355224609375 * shine.y) * smoothstep(0.550000011920928955078125, 0.300000011920928955078125, split);
    }
    else
    {
        _6108 = 0.0;
    }
    float light = shine.x + _6108;
    return ((float3(5.0, 5.599999904632568359375, 7.5) * light) * sqrt(_895.storm.z)) * exp((-far) / 2600.0);
}

static inline __attribute__((always_inline))
float3 flashSky(thread const float3& ray, constant Frame& _895, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float3 param = ray;
    float2 param_1 = float2(_895.eye[0], _895.eye[2]);
    float2 param_2 = cloudsAlong(param, param_1, _895);
    float folds = cloudAt(param_2, noiseMap, noiseMapSmplr);
    float3 param_3 = ray;
    float3 param_4 = ray;
    return (flashGlow(param_3, _895) * (0.3499999940395355224609375 + (1.2999999523162841796875 * folds))) + bolt(param_4, _895);
}

static inline __attribute__((always_inline))
float3 skyBehind(thread const float3& ray, thread float4& cloud, thread const float3& air, thread float4& weather, constant Frame& _895, thread float& veil, thread float3& veilLight, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& lateLight, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float3 param = ray;
    float param_1 = 1000000.0;
    float _6165 = veilAlong(param, param_1, _895, veil, veilLight);
    bool curtain = _6165 > 0.0;
    float _6169;
    if (curtain)
    {
        _6169 = (1.0 - veil) * (1.0 - veil);
    }
    else
    {
        _6169 = 1.0;
    }
    float sharp = _6169;
    float day = daylight(_895);
    float toward = fast::max(dot(ray, _895.skySun.xyz), 0.0);
    float lunar = fast::max(-dot(ray, _895.skySun.xyz), 0.0);
    float3 sky = mix(air, zenithLight, float3(1.0 - exp((-4.0) * ray.y)));
    sky += (((_895.duskGlow.xyz * dusk(weather, _895)) * powr(toward, 3.0)) * exp((-4.5) * ray.y));
    if (day < 0.5)
    {
        float3 param_2 = ray;
        sky += float3((((1.0 - (2.0 * day)) * 0.699999988079071044921875) * stars(param_2)) * smoothstep(0.0599999986588954925537109375, 0.37999999523162841796875, ray.y));
    }
    float3 param_3 = ray;
    sky += lateSky(param_3, _895, lateLight);
    sky += (((sunLight * day) * (1.0 + (1.5 * _895.duskGlow.w))) * ((0.0500000007450580596923828125 * powr(toward, 24.0)) + (0.4199999868869781494140625 * powr(toward, 420.0))));
    sky += ((((sunLight * sharp) * day) * 14.0) * smoothstep(0.999859988689422607421875, 0.999949991703033447265625, toward));
    sky += (float3(0.62000000476837158203125, 0.7200000286102294921875, 0.86000001430511474609375) * ((0.0500000007450580596923828125 * powr(lunar, 90.0)) + (sharp * smoothstep(0.99971997737884521484375, 0.9998400211334228515625, lunar))));
    if (_895.afterglow.w > 0.0)
    {
        float3 param_4 = sky;
        float3 param_5 = ray;
        float param_6 = toward;
        sky = behindWisps(param_4, param_5, param_6, _895, domeLight, lateLight, noiseMap, noiseMapSmplr);
    }
    cloud *= smoothstep(0.004999999888241291046142578125, 0.10999999940395355224609375, ray.y);
    sky = (sky * (1.0 - cloud.w)) + cloud.xyz;
    sky = mix(sky, air, float3(fast::max(_895.baseWeather.z * 0.85000002384185791015625, exp((-32.0) * ray.y))));
    if (curtain)
    {
        sky = mix(sky, veilLight, float3(veil));
    }
    float3 _6341;
    if (_895.storm.z > 0.0)
    {
        float3 param_7 = ray;
        _6341 = sky + flashSky(param_7, _895, noiseMap, noiseMapSmplr);
    }
    else
    {
        _6341 = sky;
    }
    return _6341;
}

static inline __attribute__((always_inline))
float cloudEdge(thread float4& weather)
{
    return mix(0.555000007152557373046875, 0.300000011920928955078125, weather.x);
}

static inline __attribute__((always_inline))
float closedSky(thread float4& weather)
{
    return smoothstep(0.550000011920928955078125, 1.0, weather.x);
}

static inline __attribute__((always_inline))
float3 overcastLight(thread const float& density, thread float4& weather, constant Frame& _895, thread float3& coverLight)
{
    return (coverLight * (0.800000011920928955078125 + (1.0499999523162841796875 * (density - 0.449999988079071044921875)))) * ((1.0 - (0.180000007152557373046875 * weather.y)) - (0.3400000035762786865234375 * fast::max(weather.y - _895.weatherHere.y, 0.0)));
}

static inline __attribute__((always_inline))
float4 cloudColor(thread const float3& ray, thread const float& toward, thread float4& weather, constant Frame& _895, thread float3& sunLight, thread float3& domeLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float3 param = ray;
    float2 param_1 = float2(_895.eye[0], _895.eye[2]);
    float2 p = cloudsAlong(param, param_1, _895);
    float2 param_2 = p;
    float density = cloudAt(param_2, noiseMap, noiseMapSmplr);
    float threshold = cloudEdge(weather);
    float cover = smoothstep(threshold - 0.00999999977648258209228515625, threshold + 0.12999999523162841796875, density);
    cover = mix(cover, 1.0, closedSky(weather));
    float2 lit = fast::normalize(_895.skySun.xz + float2(9.9999997473787516355514526367188e-05)) * 0.3400000035762786865234375;
    float2 param_3 = p + lit;
    float shade = 1.0 - exp((-1.5) * fast::max(((cloudAt(param_3, noiseMap, noiseMapSmplr) - threshold) * 5.19999980926513671875) + (0.449999988079071044921875 * cover), 0.0));
    float rim = powr(toward, 9.0) * (1.0 - cover);
    float3 body = (domeLight * mix(1.0499999523162841796875, 0.519999980926513671875, shade)) + (airLight * 0.300000011920928955078125);
    float3 direct = sunLight * ((0.4000000059604644775390625 * (1.0 - (0.819999992847442626953125 * shade))) + (1.10000002384185791015625 * rim));
    direct += ((lateLight * (0.60000002384185791015625 + ((1.2000000476837158203125 * toward) * toward))) * (1.0 - (0.60000002384185791015625 * shade)));
    body = (body + direct) * mix(0.550000011920928955078125, 1.0, daylight(_895));
    float param_4 = density;
    return float4(mix(body, overcastLight(param_4, weather, _895, coverLight), float3(closedSky(weather))), cover);
}

static inline __attribute__((always_inline))
float3 cloudySky(thread const float3& ray, thread const float3& air, thread float4& weather, constant Frame& _895, thread float& veil, thread float3& veilLight, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, texture2d<float> noiseMap, sampler noiseMapSmplr, texture2d<float> billowOld, sampler billowOldSmplr, texture2d<float> billowNew, sampler billowNewSmplr)
{
    if ((_895.billowView[0].w + _895.billowView[1].w) > 0.0)
    {
        float3 param = ray;
        float3 param_1 = ray;
        float4 param_2 = billows(param, _895, billowOld, billowOldSmplr, billowNew, billowNewSmplr);
        float3 param_3 = air;
        float3 _6370 = skyBehind(param_1, param_2, param_3, weather, _895, veil, veilLight, sunLight, domeLight, zenithLight, lateLight, noiseMap, noiseMapSmplr);
        return _6370;
    }
    float3 param_4 = ray;
    float param_5 = fast::max(dot(ray, _895.skySun.xyz), 0.0);
    float4 cloud = cloudColor(param_4, param_5, weather, _895, sunLight, domeLight, coverLight, airLight, lateLight, noiseMap, noiseMapSmplr);
    float3 param_6 = ray;
    float4 param_7 = float4(cloud.xyz * cloud.w, cloud.w);
    float3 param_8 = air;
    float3 _6399 = skyBehind(param_6, param_7, param_8, weather, _895, veil, veilLight, sunLight, domeLight, zenithLight, lateLight, noiseMap, noiseMapSmplr);
    return _6399;
}

static inline __attribute__((always_inline))
float2 cloudsAbove(thread const float3& ray, thread const float2& from, constant Frame& _895, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float3 param = ray;
    float2 param_1 = from;
    float2 p = cloudsAlong(param, param_1, _895);
    float2 frayed = ((noiseMap.sample(noiseMapSmplr, (p * 0.070000000298023223876953125), level(3.0)).xw - float2(0.5)) * 1500.0) + ((noiseMap.sample(noiseMapSmplr, (p * 0.189999997615814208984375), level(3.0)).wx - float2(0.5)) * 900.0);
    return (from + (ray.xz * (1290.0 / (ray.y + 0.100000001490116119384765625)))) + frayed;
}

static inline __attribute__((always_inline))
float3 skyColor(thread const float3& ray, thread float4& weather, constant Frame& _895, thread float& thunder, thread float& veil, thread float3& veilLight, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, thread float3& emberLight, texture2d<float> noiseMap, sampler noiseMapSmplr, texture2d<float> billowOld, sampler billowOldSmplr, texture2d<float> billowNew, sampler billowNewSmplr)
{
    veil = 0.0;
    float3 param = ray;
    float3 air = airColor(param, weather, _895, veil, veilLight, sunLight, airLight, emberLight);
    if (ray.y <= 0.0)
    {
        float3 param_1 = ray;
        float param_2 = 1000000.0;
        float _6414 = veilAlong(param_1, param_2, _895, veil, veilLight);
        float3 _6416;
        if (_6414 > 0.0)
        {
            float3 param_3 = ray;
            _6416 = airColor(param_3, weather, _895, veil, veilLight, sunLight, airLight, emberLight);
        }
        else
        {
            _6416 = air;
        }
        return _6416;
    }
    if (_895.frontCount == 0)
    {
        float3 param_4 = ray;
        float3 param_5 = air;
        float3 _6435 = cloudySky(param_4, param_5, weather, _895, veil, veilLight, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, noiseMap, noiseMapSmplr, billowOld, billowOldSmplr, billowNew, billowNewSmplr);
        return _6435;
    }
    float4 local = weather;
    float loud = thunder;
    float3 key = sunLight;
    float3 dome = domeLight;
    float3 zenith = zenithLight;
    float3 cover = coverLight;
    float3 param_6 = ray;
    float2 param_7 = float2(_895.eye[0], _895.eye[2]);
    float2 param_8 = cloudsAbove(param_6, param_7, _895, noiseMap, noiseMapSmplr);
    setDaylight(param_8, weather, _895, thunder, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight);
    float3 param_9 = ray;
    float3 param_10 = air;
    float3 _6463 = cloudySky(param_9, param_10, weather, _895, veil, veilLight, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, noiseMap, noiseMapSmplr, billowOld, billowOldSmplr, billowNew, billowNewSmplr);
    float3 sky = _6463;
    weather = local;
    thunder = loud;
    sunLight = key;
    domeLight = dome;
    zenithLight = zenith;
    coverLight = cover;
    return sky;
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
    float2 _2317 = renderUV(param);
    q.x = _2317.x;
    q.y = _2317.y;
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
        float4 _2447 = float4(x.x, y[j], layer, q.z);
        float4 _2459 = float4(x.y, y[j], layer, q.z);
        float4 _2471 = float4(x.z, y[j], layer, q.z);
        float3 row = float3(spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _2447.xy, uint(rint(_2447.z)), _2447.w), spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _2459.xy, uint(rint(_2459.z)), _2459.w), spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _2471.xy, uint(rint(_2471.z)), _2471.w));
        sum += (wy[j] * dot(row, wx));
    }
    return sum / 144.0;
}

static inline __attribute__((always_inline))
float cloudLight(thread float4& weather, constant Frame& _895, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position)
{
    float open = 1.0 - smoothstep(0.550000011920928955078125, 1.0, weather.x);
    bool _2270 = (_895.cloudShade * open) <= 0.0;
    bool _2278;
    if (!_2270)
    {
        _2278 = _895.sun[1u] <= 0.0199999995529651641845703125;
    }
    else
    {
        _2278 = _2270;
    }
    if (_2278)
    {
        return 1.0;
    }
    float edge = cloudEdge(weather);
    float3 param = float3(_895.sun);
    float2 param_1 = position.xz;
    float2 param_2 = cloudsAlong(param, param_1, _895);
    float cover = smoothstep(edge - 0.0599999986588954925537109375, edge + 0.070000000298023223876953125, cloudAt(param_2, noiseMap, noiseMapSmplr));
    return 1.0 - (((_895.cloudShade * open) * smoothstep(0.0199999995529651641845703125, 0.1500000059604644775390625, _895.sun[1u])) * cover);
}

static inline __attribute__((always_inline))
float sunlight(thread const float3& n, thread float4& weather, constant Frame& _895, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, texture2d_array<float> shadowMap, sampler shadowMapSmplr)
{
    float light = 0.0;
    float open = 1.0;
    for (int i = 0; (i < 3) && (open > 0.0040000001899898052215576171875); i++)
    {
        float4 scale = _895.cascade[i];
        if (scale.w == 0.0)
        {
            continue;
        }
        float3 q = (_895.shadowMatrix[i] * float4(offset + ((n * scale.x) * 1.5), 1.0)).xyz;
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
        float _2576 = tent(param, param_1, param_2, shadowMap, shadowMapSmplr);
        light += (share * _2576);
        open -= share;
    }
    return (light + open) * cloudLight(weather, _895, noiseMap, noiseMapSmplr, position);
}

static inline __attribute__((always_inline))
float2 waves(constant Frame& _895, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float param = 0.0309999994933605194091796875;
    float2 slow = noiseMap.sample(noiseMapSmplr, (ground(param, _895, offset) + (float2(0.0041999998502433300018310546875, 0.002700000070035457611083984375) * _895.time))).xw - float2(0.5);
    float param_1 = 0.1270000040531158447265625;
    float2 quick = noiseMap.sample(noiseMapSmplr, (ground(param_1, _895, offset) + (float2(-0.010999999940395355224609375, 0.008299999870359897613525390625) * _895.time))).wx - float2(0.5);
    float param_2 = 0.430000007152557373046875;
    float2 small = noiseMap.sample(noiseMapSmplr, (ground(param_2, _895, offset) + (float2(0.0309999994933605194091796875, -0.02199999988079071044921875) * _895.time))).xw - float2(0.5);
    return ((slow * 0.4199999868869781494140625) + (quick * 0.439999997615814208984375)) + (small * 0.300000011920928955078125);
}

static inline __attribute__((always_inline))
float fresnel(thread const float& facing)
{
    float edge = 1.0 - fast::clamp(facing, 0.0, 1.0);
    float squared = edge * edge;
    return 0.0199999995529651641845703125 + (((0.980000019073486328125 * squared) * squared) * edge);
}

static inline __attribute__((always_inline))
float3 opposite(thread const float3& sky, thread const float3& ray, thread const float& town, thread float3& sunLight, thread float3& domeLight)
{
    float3 walls = (domeLight * 0.300000011920928955078125) + (sunLight * 0.100000001490116119384765625);
    return mix(sky, walls, float3(town * (1.0 - smoothstep(0.0199999995529651641845703125, 0.20000000298023223876953125, ray.y))));
}

static inline __attribute__((always_inline))
float3 skyMirror(thread const float3& ray, thread const float& town, thread float4& weather, constant Frame& _895, thread float& veil, thread float3& veilLight, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& airLight, thread float3& emberLight)
{
    float3 param = ray;
    float3 param_1 = mix(airColor(param, weather, _895, veil, veilLight, sunLight, airLight, emberLight), zenithLight, float3(1.0 - exp((-4.0) * fast::max(ray.y, 0.0))));
    float3 param_2 = ray;
    float param_3 = town;
    return opposite(param_1, param_2, param_3, sunLight, domeLight);
}

static inline __attribute__((always_inline))
float3 waypoint(thread const float3& start, thread const float3& end, thread const float& share)
{
    float3 point = mix(start, end, float3(share));
    return float3((point.xy * 0.5) + float2(0.5), 1.0 / point.z);
}

static inline __attribute__((always_inline))
float distanceSeen(thread const float2& uv, texture2d<float> echoMap, sampler echoMapSmplr)
{
    int2 size = int2(echoMap.get_width(), echoMap.get_height());
    float2 param = uv;
    float2 _6483 = renderUV(param);
    return echoMap.read(uint2(clamp(int2(_6483 * float2(size)), int2(0), size - int2(1))), 0).w;
}

static inline __attribute__((always_inline))
float meeting(thread const float3& start, thread const float3& end, thread float& before, thread float& after, texture2d<float> echoMap, sampler echoMapSmplr)
{
    for (int i = 0; i < 5; i++)
    {
        float middle = 0.5 * (before + after);
        float3 param = start;
        float3 param_1 = end;
        float param_2 = middle;
        float3 point = waypoint(param, param_1, param_2);
        float2 param_3 = point.xy;
        if (point.z > distanceSeen(param_3, echoMap, echoMapSmplr))
        {
            after = middle;
        }
        else
        {
            before = middle;
        }
    }
    float3 param_4 = start;
    float3 param_5 = end;
    float param_6 = after;
    float3 point_1 = waypoint(param_4, param_5, param_6);
    float2 param_7 = point_1.xy;
    return ((point_1.z - distanceSeen(param_7, echoMap, echoMapSmplr)) < (0.25 + (0.039999999105930328369140625 * point_1.z))) ? after : (-1.0);
}

static inline __attribute__((always_inline))
float firstMeeting(thread const float3& start, thread const float3& end, texture2d<float> echoMap, sampler echoMapSmplr)
{
    float before = 0.0;
    float last = 1.0 / start.z;
    for (int i = 1; i <= 16; i++)
    {
        float share = float(i) / 16.0;
        float3 param = start;
        float3 param_1 = end;
        float param_2 = share;
        float3 point = waypoint(param, param_1, param_2);
        float2 param_3 = point.xy;
        float behind = point.z - distanceSeen(param_3, echoMap, echoMapSmplr);
        bool _6616 = behind > (0.0199999995529651641845703125 + (0.004999999888241291046142578125 * point.z));
        bool _6628;
        if (_6616)
        {
            _6628 = behind < (0.300000011920928955078125 + (1.5 * abs(point.z - last)));
        }
        else
        {
            _6628 = _6616;
        }
        if (_6628)
        {
            float3 param_4 = start;
            float3 param_5 = end;
            float param_6 = before;
            float param_7 = share;
            float _6640 = meeting(param_4, param_5, param_6, param_7, echoMap, echoMapSmplr);
            float met = _6640;
            if (met > 0.0)
            {
                return met;
            }
        }
        before = share;
        last = point.z;
    }
    return -1.0;
}

static inline __attribute__((always_inline))
float4 echo(thread const float3& ray, thread const float& roughness, constant Frame& _895, thread float3& offset, texture2d<float> echoMap, sampler echoMapSmplr)
{
    float ahead = smoothstep(-0.25, 0.100000001490116119384765625, dot(ray, fast::normalize(offset)));
    if ((_895.mirrors == 0.0) || (ahead == 0.0))
    {
        return float4(0.0);
    }
    float4 from = _895.previousView * float4(offset, 1.0);
    float4 along = _895.previousView * float4(ray, 0.0);
    if (from.w < 0.100000001490116119384765625)
    {
        return float4(0.0);
    }
    float _6702;
    if (along.w < 0.0)
    {
        _6702 = fast::min(700.0, ((-0.800000011920928955078125) * from.w) / along.w);
    }
    else
    {
        _6702 = 700.0;
    }
    float4 to = from + (along * _6702);
    float3 start = float3(from.xy / float2(from.w), 1.0 / from.w);
    float3 end = float3(to.xy / float2(to.w), 1.0 / to.w);
    float2 way = end.xy - start.xy;
    float2 room = (float2(1.0) - (sign(way) * start.xy)) / fast::max(abs(way), float2(9.9999997473787516355514526367188e-06));
    float inside = fast::clamp(fast::min(room.x, room.y), 0.0, 1.0);
    float3 param = start;
    float3 param_1 = mix(start, end, float3(inside));
    float met = firstMeeting(param, param_1, echoMap, echoMapSmplr);
    float3 param_2 = start;
    float3 param_3 = mix(start, end, float3(inside));
    float param_4 = met;
    float2 uv = waypoint(param_2, param_3, param_4).xy;
    if (met < 0.0)
    {
        bool _6799 = inside < 1.0;
        bool _6806;
        if (!_6799)
        {
            _6806 = along.w <= 0.0;
        }
        else
        {
            _6806 = _6799;
        }
        if (_6806)
        {
            return float4(0.0);
        }
        uv = ((along.xy * 0.5) / float2(along.w)) + float2(0.5);
        bool _6825 = any(abs(uv - float2(0.5)) > float2(0.5));
        bool _6834;
        if (!_6825)
        {
            float2 param_5 = uv;
            _6834 = distanceSeen(param_5, echoMap, echoMapSmplr) < 350.0;
        }
        else
        {
            _6834 = _6825;
        }
        if (_6834)
        {
            return float4(0.0);
        }
    }
    float2 size = float2(int2(echoMap.get_width(), echoMap.get_height()));
    float2 border = smoothstep(float2(0.0), float2(0.119999997317790985107421875), float2(0.5) - abs(uv - float2(0.5)));
    float spread = roughness * length(((uv - (start.xy * 0.5)) - float2(0.5)) * size);
    float2 param_6 = uv;
    float2 _6870 = renderUV(param_6);
    float3 light = echoMap.sample(echoMapSmplr, _6870, level(log2(1.0 + spread))).xyz;
    return float4(light, (ahead * border.x) * border.y);
}

static inline __attribute__((always_inline))
float3 withEcho(thread const float3& image, thread const float3& ray, thread const float& roughness, constant Frame& _895, thread float3& offset, texture2d<float> echoMap, sampler echoMapSmplr)
{
    float3 param = ray;
    float param_1 = roughness;
    float4 found = echo(param, param_1, _895, offset, echoMap, echoMapSmplr);
    return mix(image, found.xyz, float3(found.w));
}

static inline __attribute__((always_inline))
float3 reflectionAt(thread const float2& uv, texture2d<float> reflectionMap, sampler reflectionMapSmplr)
{
    float2 param = uv;
    float2 _7014 = renderUV(param);
    return reflectionMap.sample(reflectionMapSmplr, _7014).xyz;
}

static inline __attribute__((always_inline))
float3 storedLight(thread const float3& color, thread const bool& light)
{
    float3 _6991;
    if (light)
    {
        _6991 = color;
    }
    else
    {
        _6991 = (-log(float3(1.0) - fast::min(color * color, float3(0.9900000095367431640625)))) / float3(1.08000004291534423828125);
    }
    return _6991;
}

static inline __attribute__((always_inline))
float3 mirror(thread const float3& ray, thread const float2& shift, thread const float& blur, thread const float& dist, thread float4& weather, constant Frame& _895, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& airLight, thread float3& emberLight, thread float3& position, texture2d<float> echoMap, sampler echoMapSmplr, texture2d<float> reflectionMap, sampler reflectionMapSmplr)
{
    float3 param = ray;
    float param_1 = (_895.reflectionPlane.y > 0.0) ? 0.0 : 0.60000002384185791015625;
    float3 sky = skyMirror(param, param_1, weather, _895, veil, veilLight, sunLight, domeLight, zenithLight, airLight, emberLight);
    if (_895.reflectionPlane.y <= 0.0)
    {
        float3 param_2 = sky;
        float3 param_3 = ray;
        float param_4 = 0.0199999995529651641845703125;
        return withEcho(param_2, param_3, param_4, _895, offset, echoMap, echoMapSmplr);
    }
    float level0 = 1.0 - smoothstep(0.0599999986588954925537109375, 0.300000011920928955078125, abs(position.y - _895.reflectionPlane.x));
    float range = 1.0 - smoothstep(45.0, 80.0, dist);
    if ((level0 * range) <= 0.0)
    {
        float3 param_5 = sky;
        float3 param_6 = ray;
        float param_7 = 0.0199999995529651641845703125;
        return withEcho(param_5, param_6, param_7, _895, offset, echoMap, echoMapSmplr);
    }
    float3 screen = (_895.viewProjection * float4(offset, 1.0)).xyw;
    float2 st = (((screen.xy / float2(screen.z)) * float2(0.5, -0.5)) + float2(0.5)) + shift;
    float2 spread = float2(0.00120000005699694156646728515625, 0.006000000052154064178466796875) * blur;
    float2 param_8 = st;
    float3 image = reflectionAt(param_8, reflectionMap, reflectionMapSmplr) * 0.4000000059604644775390625;
    float2 param_9 = st - spread;
    float2 param_10 = st + spread;
    image += ((reflectionAt(param_9, reflectionMap, reflectionMapSmplr) + reflectionAt(param_10, reflectionMap, reflectionMapSmplr)) * 0.20000000298023223876953125);
    float2 param_11 = st - (spread * 2.2000000476837158203125);
    float2 param_12 = st + (spread * 2.2000000476837158203125);
    image += ((reflectionAt(param_11, reflectionMap, reflectionMapSmplr) + reflectionAt(param_12, reflectionMap, reflectionMapSmplr)) * 0.100000001490116119384765625);
    float3 param_13 = image;
    bool param_14 = _895.reflectionPlane.y > 1.5;
    return mix(sky, storedLight(param_13, param_14), float3(level0 * range));
}

static inline __attribute__((always_inline))
float highlight(thread const float3& n, thread const float3& v, thread const float3& l, thread const float& gloss)
{
    float sharp = exp2(2.0 + (9.0 * gloss));
    return (powr(fast::max(dot(n, fast::normalize(v + l)), 0.0), sharp) * (sharp + 8.0)) * 0.0397999994456768035888671875;
}

static inline __attribute__((always_inline))
float3 waterColor(thread const float3& v, thread const float& dist, thread const float& visible, thread const float3& depth, thread const float2& slope, thread float4& weather, constant Frame& _895, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& airLight, thread float3& emberLight, thread float3& position, texture2d<float> echoMap, sampler echoMapSmplr, texture2d<float> reflectionMap, sampler reflectionMapSmplr)
{
    float3 n = fast::normalize(float3(slope.x, 1.0, slope.y));
    float3 ray = reflect(-v, n);
    ray.y = abs(ray.y) + 0.02999999932944774627685546875;
    float param = fast::max(dot(n, v), 0.04500000178813934326171875);
    float edge = fresnel(param);
    float3 body = depth * (domeLight + (((sunLight * 0.449999988079071044921875) * fast::max(_895.sun[1u], 0.0)) * visible));
    float3 param_1 = fast::normalize(ray);
    float2 param_2 = slope * float2(0.0900000035762786865234375, 0.1599999964237213134765625);
    float param_3 = 1.0;
    float param_4 = dist;
    float3 image = mirror(param_1, param_2, param_3, param_4, weather, _895, veil, veilLight, offset, sunLight, domeLight, zenithLight, airLight, emberLight, position, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr);
    float3 param_5 = n;
    float3 param_6 = v;
    float3 param_7 = float3(_895.sun);
    float param_8 = 0.7799999713897705078125;
    float3 glint = ((sunLight * highlight(param_5, param_6, param_7, param_8)) * visible) * 0.0599999986588954925537109375;
    return mix(body, image, float3(edge)) + glint;
}

static inline __attribute__((always_inline))
float4 rippleColor(thread const float3& v, thread const float& dist, thread const float& visible, thread float4& weather, constant Frame& _895, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& airLight, thread float3& emberLight, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, thread float2& uv, texture2d<float> echoMap, sampler echoMapSmplr, texture2d<float> reflectionMap, sampler reflectionMapSmplr, thread float4& tint)
{
    float radius = length(uv);
    float2 outer = float2(radius - 0.800000011920928955078125, 0.12999999523162841796875);
    float2 inner = float2(radius - 0.4799999892711639404296875, 0.10999999940395355224609375);
    float2 crest = float2(outer.x / outer.y, inner.x / inner.y);
    float2 swell = exp((-crest) * crest);
    float slope = ((1.25 * crest.x) * swell.x) + ((0.75 * crest.y) * swell.y);
    float3 param = v;
    float param_1 = dist;
    float param_2 = visible;
    float3 param_3 = float3(0.0350000001490116119384765625, 0.125, 0.115000002086162567138671875);
    float2 param_4 = (waves(_895, offset, noiseMap, noiseMapSmplr) * 0.800000011920928955078125) + ((uv * slope) / float2(fast::max(radius, 0.00999999977648258209228515625)));
    float3 rgb = waterColor(param, param_1, param_2, param_3, param_4, weather, _895, veil, veilLight, offset, sunLight, domeLight, zenithLight, airLight, emberLight, position, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr);
    return float4(rgb, (tint.w * fast::min(1.60000002384185791015625 * (swell.x + (0.699999988079071044921875 * swell.y)), 1.0)) * smoothstep(1.0, 0.939999997615814208984375, radius));
}

static inline __attribute__((always_inline))
uint4 lampCell(thread const int3& cell, thread const int& level0, const device Cells& _11143)
{
    return _11143.lampCells[cell.x + (64 * (cell.z + (64 * (cell.y + (16 * level0)))))];
}

static inline __attribute__((always_inline))
uint4 lampsNearby(thread float3& position, const device Cells& _11143, const device Lamps& _11170)
{
    if (((device float*)&_11170.lampGrid[0])[3u] == 0.0)
    {
        return uint4(4294967295u);
    }
    for (int i = 0; i < 2; i++)
    {
        int3 cell = int3(floor((position - _11170.lampGrid[i].xyz) / float3(((device float*)&_11170.lampGrid[i])[3u])));
        bool _11204 = all(cell >= int3(0));
        bool _11211;
        if (_11204)
        {
            _11211 = all(cell < int3(64, 16, 64));
        }
        else
        {
            _11211 = _11204;
        }
        if (_11211)
        {
            int3 param = cell;
            int param_1 = i;
            return lampCell(param, param_1, _11143);
        }
    }
    return uint4(4294967295u);
}

static inline __attribute__((always_inline))
int lampAt(thread const uint4& list, thread const int& i)
{
    return int((list[i >> 2] >> uint(8 * (i & 3))) & 255u);
}

static inline __attribute__((always_inline))
float lampOpen(thread const int& i, thread const float3& n, thread float3& position, const device Lamps& _11170, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float3 ray = position - float3(_11170.lamp[i].position);
    float3 size = abs(ray);
    ray += (n * (0.02999999932944774627685546875 + (0.0199999995529651641845703125 * fast::max(size.x, fast::max(size.y, size.z)))));
    size = abs(ray);
    float3 q = float3(ray.xy, ray.z);
    float face = 4.0;
    bool _11277 = size.x > size.y;
    bool _11285;
    if (_11277)
    {
        _11285 = size.x > size.z;
    }
    else
    {
        _11285 = _11277;
    }
    if (_11285)
    {
        q = float3(ray.yz, ray.x);
        face = 0.0;
    }
    else
    {
        if (size.y > size.z)
        {
            q = float3(ray.zx, ray.y);
            face = 2.0;
        }
    }
    if (q.z < 0.0)
    {
        face += 1.0;
    }
    else
    {
        q.x = -q.x;
    }
    float depth = abs(q.z);
    float2 uv = fast::clamp(((q.xy / float2(depth)) * 0.5) + float2(0.5), float2(0.00390625), float2(0.99609375));
    float2 place = float2(mod(_11170.lamp[i].place, 12.0), floor(_11170.lamp[i].place / 12.0));
    float compare = 0.5 + ((0.5 * (32.5 - (32.0 / ((depth * 0.9900000095367431640625) - 0.0199999995529651641845703125)))) / 31.5);
    float2 param = uv;
    float2 _11368 = renderUV(param);
    float4 _11376 = float4((place + _11368) / float2(12.0), face, compare);
    return spvDepthCast(lampShadow).sample_compare(lampShadowSmplr, _11376.xy, uint(rint(_11376.z)), _11376.w);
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
float spotOpen(thread const Spot& spot, thread float3& ray, thread const float3& n, thread const float3& right, thread const float3& up, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float near = 0.300000011920928955078125;
    float depth = dot(ray, spot.axis);
    ray += (n * (0.01200000010430812835693359375 + (0.0040000001899898052215576171875 * depth)));
    depth = dot(ray, spot.axis);
    float2 at = float2(dot(ray, right), dot(ray, up)) / float2(depth * spot.slope);
    bool _11534 = depth < near;
    bool _11547;
    if (!_11534)
    {
        _11547 = fast::max(abs(at.x), abs(at.y)) > 0.99500000476837158203125;
    }
    else
    {
        _11547 = _11534;
    }
    if (_11547)
    {
        return 1.0;
    }
    float2 place = float2(mod(spot.picture, 2.0), floor(spot.picture / 2.0));
    float compare = (spot.range / (spot.range - near)) * (1.0 - (near / ((depth * 0.99800002574920654296875) - 0.00999999977648258209228515625)));
    float2 param = (at * 0.5) + float2(0.5);
    float2 _11583 = renderUV(param);
    float4 _11590 = float4((place + _11583) / float2(2.0), 6.0, compare);
    return spvDepthCast(lampShadow).sample_compare(lampShadowSmplr, _11590.xy, uint(rint(_11590.z)), _11590.w);
}

static inline __attribute__((always_inline))
float spotShare(thread const int& i, thread const float3& way, thread const float3& n, const device Lamps& _11170, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float3 ray = -way;
    float depth = dot(ray, float3(_11170.spots[i].axis));
    float aside = dot(ray.xz, _11170.spots[i].right);
    bool _11612 = depth <= 0.0199999995529651641845703125;
    bool _11628;
    if (!_11612)
    {
        _11628 = abs(aside) > ((depth * _11170.spots[i].slope) + _11170.spots[i].twin);
    }
    else
    {
        _11628 = _11612;
    }
    if (_11628)
    {
        return 0.0;
    }
    Spot spot;
    spot.axis = float3(_11170.spots[i].axis);
    spot.stop = _11170.spots[i].stop;
    spot.slope = _11170.spots[i].slope;
    spot.lift = _11170.spots[i].lift;
    spot.twin = _11170.spots[i].twin;
    spot.picture = _11170.spots[i].picture;
    spot.shade = _11170.spots[i].shade;
    spot.range = _11170.spots[i].range;
    spot.right = _11170.spots[i].right;
    float3 right = float3(spot.right.x, 0.0, spot.right.y);
    float3 up = cross(right, spot.axis);
    if (dot(ray, up) > (depth * (fast::min(spot.lift, spot.slope) + 0.0599999986588954925537109375)))
    {
        return 0.0;
    }
    float3 param = ray;
    Spot param_1 = spot;
    float3 param_2 = right;
    float3 param_3 = up;
    float light = fast::max(twinLobe(param, param_1, param_2, param_3) - 0.00200000009499490261077880859375, 0.0);
    if (light == 0.0)
    {
        return 0.0;
    }
    float _11702;
    if (spot.shade > 0.0)
    {
        Spot param_4 = spot;
        float3 param_5 = ray;
        float3 param_6 = n;
        float3 param_7 = right;
        float3 param_8 = up;
        float _11715 = spotOpen(param_4, param_5, param_6, param_7, param_8, lampShadow, lampShadowSmplr);
        _11702 = _11715;
    }
    else
    {
        _11702 = 1.0;
    }
    float open = _11702;
    float walled = 1.0 - smoothstep(spot.stop + 0.300000011920928955078125, spot.stop + 0.60000002384185791015625, depth);
    return light * mix(walled, open, spot.shade);
}

static inline __attribute__((always_inline))
void lampPair(thread const int& a, thread int& b, thread const float3& n, thread LampRay& first, thread LampRay& second, thread float3& position, const device Lamps& _11170, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    bool paired = b != 255;
    if (!paired)
    {
        b = a;
    }
    float3 u = float3(_11170.lamp[a].position) - position;
    float3 w = float3(_11170.lamp[b].position) - position;
    float2 d2 = float2(dot(u, u), dot(w, w));
    float2 edge = d2 * float2(_11170.lamp[a].edge, _11170.lamp[b].edge);
    bool _11787;
    if (paired)
    {
        _11787 = edge.y < 1.0;
    }
    else
    {
        _11787 = paired;
    }
    bool2 valid = bool2(edge.x < 1.0, _11787);
    float2 shade = float2(_11170.lamp[a].shade, _11170.lamp[b].shade);
    bool _11805;
    if (valid.x)
    {
        _11805 = shade.x > 0.0;
    }
    else
    {
        _11805 = valid.x;
    }
    float _11806;
    if (_11805)
    {
        int param = a;
        float3 param_1 = n;
        _11806 = lampOpen(param, param_1, position, _11170, lampShadow, lampShadowSmplr);
    }
    else
    {
        _11806 = 1.0;
    }
    float left = _11806;
    bool _11824;
    if (valid.y)
    {
        _11824 = shade.y > 0.0;
    }
    else
    {
        _11824 = valid.y;
    }
    float _11825;
    if (_11824)
    {
        int param_2 = b;
        float3 param_3 = n;
        _11825 = lampOpen(param_2, param_3, position, _11170, lampShadow, lampShadowSmplr);
    }
    else
    {
        _11825 = 1.0;
    }
    float right = _11825;
    float2 inverseLength = rsqrt(fast::max(d2, float2(9.9999997473787516355514526367188e-05)));
    u *= inverseLength.x;
    w *= inverseLength.y;
    float2 falloff = float2(1.0) - (edge * edge);
    float2 energy = (falloff * falloff) / (float2(1.0) + (d2 * float2(_11170.lamp[a].core, _11170.lamp[b].core)));
    energy *= mix(float2(1.0), float2(left, right), shade);
    energy = select(float2(0.0), energy * 2.0, valid);
    bool _11884 = energy.x > 0.0;
    bool _11891;
    if (_11884)
    {
        _11891 = _11170.lamp[a].place < (-1.5);
    }
    else
    {
        _11891 = _11884;
    }
    if (_11891)
    {
        int param_4 = int((-1.5) - _11170.lamp[a].place);
        float3 param_5 = float3(_11170.lamp[a].position) - position;
        float3 param_6 = n;
        energy.x *= spotShare(param_4, param_5, param_6, _11170, lampShadow, lampShadowSmplr);
    }
    bool _11915 = energy.y > 0.0;
    bool _11922;
    if (_11915)
    {
        _11922 = _11170.lamp[b].place < (-1.5);
    }
    else
    {
        _11922 = _11915;
    }
    if (_11922)
    {
        int param_7 = int((-1.5) - _11170.lamp[b].place);
        float3 param_8 = float3(_11170.lamp[b].position) - position;
        float3 param_9 = n;
        energy.y *= spotShare(param_7, param_8, param_9, _11170, lampShadow, lampShadowSmplr);
    }
    first = LampRay{ u, float3(_11170.lamp[a].light) * energy.x };
    second = LampRay{ w, float3(_11170.lamp[b].light) * energy.y };
}

static inline __attribute__((always_inline))
float skim(thread const float3& v, thread const float3& l)
{
    float edge = 1.0 - sqrt(fast::max(0.5 + (0.5 * dot(v, l)), 0.0));
    float squared = edge * edge;
    return 1.0 + (((14.0 * squared) * squared) * edge);
}

static inline __attribute__((always_inline))
float3 glint(thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& sheen, thread const float& film, thread const float& gloss)
{
    float3 param = v;
    float3 param_1 = l;
    float3 dry = sheen * ((1.60000002384185791015625 * skim(param, param_1)) * fast::min(4.0 * fast::max(dot(n, l), 0.0), 1.0));
    float3 param_2 = n;
    float3 param_3 = v;
    float3 param_4 = l;
    float param_5 = gloss;
    return fast::max(dry, float3(film)) * highlight(param_2, param_3, param_4, param_5);
}

static inline __attribute__((always_inline))
float3 lampLight(thread const float3& base, thread const float3& n, thread const float3& v, thread const float3& sheen, thread const float& film, thread const float& gloss, thread float3& position, const device Cells& _11143, const device Lamps& _11170, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    bool shiny = (film > 0.0) || any(sheen != float3(0.0));
    uint4 nearby = lampsNearby(position, _11143, _11170);
    float3 sum = float3(0.0);
    LampRay param_7;
    LampRay param_8;
    for (int i = 0; i < 16; i += 2)
    {
        uint4 param = nearby;
        int param_1 = i;
        int a = lampAt(param, param_1);
        if (a == 255)
        {
            break;
        }
        uint4 param_2 = nearby;
        int param_3 = i + 1;
        int b = lampAt(param_2, param_3);
        int param_4 = a;
        int param_5 = b;
        float3 param_6 = n;
        lampPair(param_4, param_5, param_6, param_7, param_8, position, _11170, lampShadow, lampShadowSmplr);
        LampRay first = param_7;
        LampRay second = param_8;
        float2 diffuse = float2(0.1599999964237213134765625) + (fast::max(float2(dot(n, first.direction), dot(n, second.direction)), float2(0.0)) * 0.839999973773956298828125);
        sum += (base * ((first.energy * diffuse.x) + (second.energy * diffuse.y)));
        if (!shiny)
        {
            continue;
        }
        float3 param_9 = n;
        float3 param_10 = v;
        float3 param_11 = first.direction;
        float3 param_12 = sheen;
        float param_13 = film;
        float param_14 = gloss;
        sum += ((first.energy * glint(param_9, param_10, param_11, param_12, param_13, param_14)) * 0.0900000035762786865234375);
        float3 param_15 = n;
        float3 param_16 = v;
        float3 param_17 = second.direction;
        float3 param_18 = sheen;
        float param_19 = film;
        float param_20 = gloss;
        sum += ((second.energy * glint(param_15, param_16, param_17, param_18, param_19, param_20)) * 0.0900000035762786865234375);
    }
    return sum;
}

static inline __attribute__((always_inline))
float4 dropColor(thread const float3& v, thread const float& visible, constant Frame& _895, thread float3& sunLight, thread float3& domeLight, thread float3& position, thread float2& secondary, thread float2& uv, thread float4& tint, const device Cells& _11143, const device Lamps& _11170, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float body = 1.0 - length(float2(1.73205077648162841796875 * uv.x, (3.0 * uv.y) - 1.0));
    float glitter = fract(sin(secondary.x * 913.70001220703125) * 4375.85009765625);
    float3 light = domeLight * (0.300000011920928955078125 + (0.75 * glitter));
    light += ((sunLight * visible) * ((0.100000001490116119384765625 + ((0.550000011920928955078125 * glitter) * glitter)) + (1.5 * powr(fast::max(dot(-v, float3(_895.sun)), 0.0), 8.0))));
    float3 param = float3(0.3499999940395355224609375 + (0.5 * glitter));
    float3 param_1 = float3(0.0, 1.0, 0.0);
    float3 param_2 = v;
    float3 param_3 = float3(0.0);
    float param_4 = 0.0;
    float param_5 = 0.0;
    light += lampLight(param, param_1, param_2, param_3, param_4, param_5, position, _11143, _11170, lampShadow, lampShadowSmplr);
    return float4(light, tint.w * smoothstep(0.0, 0.60000002384185791015625, body));
}

static inline __attribute__((always_inline))
float luma(thread const float3& color)
{
    return dot(color, float3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));
}

static inline __attribute__((always_inline))
float lightCover(thread const float3& shown, thread const float& cover, thread const float& behind)
{
    float3 param = shown;
    float front = luma(param);
    float3 tones = float3(behind, front, mix(behind, front, cover));
    float3 light = -log(float3(1.0) - fast::min(tones * tones, float3(0.995999991893768310546875)));
    float span = light.y - light.x;
    float _1603;
    if (abs(span) < 0.00200000009499490261077880859375)
    {
        _1603 = cover;
    }
    else
    {
        _1603 = fast::clamp((light.z - light.x) / span, 0.0, 1.0);
    }
    return _1603;
}

static inline __attribute__((always_inline))
float3 undisplay(thread const float3& color)
{
    float3 y = fast::min(color * color, float3(0.995999991893768310546875));
    float top = fast::max(fast::max(y.x, y.y), fast::max(y.z, 9.9999997473787516355514526367188e-05));
    float peak = -log(1.0 - top);
    float slope = (0.60000002384185791015625 * top) / peak;
    float3 x = y * (peak / top);
    for (int i = 0; i < 2; i++)
    {
        float3 fade = exp(-x) * 0.4000000059604644775390625;
        x += ((((y - float3(0.4000000059604644775390625)) + fade) - (x * slope)) / (float3(slope) + fade));
    }
    return fast::max(x, float3(0.0)) / float3(1.08000004291534423828125);
}

static inline __attribute__((always_inline))
float4 developed(thread const float3& shown, thread float& cover, thread const float3& air, constant Frame& _895)
{
    if (_895.linearTarget == 0.0)
    {
        return float4(shown, cover);
    }
    if (cover < 1.0)
    {
        float3 param = air * 0.60000002384185791015625;
        float3 param_1 = display(param);
        float3 param_2 = shown;
        float param_3 = cover;
        float param_4 = luma(param_1);
        cover = lightCover(param_2, param_3, param_4);
    }
    float3 param_5 = shown;
    return float4(fast::min(undisplay(param_5), float3(3.0)), cover);
}

static inline __attribute__((always_inline))
float4 fountainColor(thread float4& weather, constant Frame& _895, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& airLight, thread float3& emberLight, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, texture2d_array<float> shadowMap, sampler shadowMapSmplr, thread float2& secondary, thread float2& uv, texture2d<float> echoMap, sampler echoMapSmplr, texture2d<float> reflectionMap, sampler reflectionMapSmplr, thread float4& tint, const device Cells& _11143, const device Lamps& _11170, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float dist = length(offset);
    float3 param = float3(0.0, 1.0, 0.0);
    float visible = sunlight(param, weather, _895, offset, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr);
    float3 v = (-offset) / float3(dist);
    float4 _13373;
    if (tint.z > 0.5)
    {
        float3 param_1 = v;
        float param_2 = dist;
        float param_3 = visible;
        _13373 = rippleColor(param_1, param_2, param_3, weather, _895, veil, veilLight, offset, sunLight, domeLight, zenithLight, airLight, emberLight, noiseMap, noiseMapSmplr, position, uv, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr, tint);
    }
    else
    {
        float3 param_4 = v;
        float param_5 = visible;
        _13373 = dropColor(param_4, param_5, _895, sunLight, domeLight, position, secondary, uv, tint, _11143, _11170, lampShadow, lampShadowSmplr);
    }
    float4 water = _13373;
    if (water.w < 0.0040000001899898052215576171875)
    {
        discard_fragment();
    }
    float param_6 = dist;
    float3 _13399 = hazeAt(param_6, _895, veil, veilLight, position);
    float3 haze = _13399;
    float3 param_7 = -v;
    float3 param_8 = mix(water.xyz, airColor(param_7, weather, _895, veil, veilLight, sunLight, airLight, emberLight), haze);
    float3 param_9 = display(param_8);
    float param_10 = water.w;
    float3 param_11 = airLight;
    float4 _13416 = developed(param_9, param_10, param_11, _895);
    return _13416;
}

static inline __attribute__((always_inline))
float gustPhase(thread const float2& place, thread const float& seconds)
{
    return dot(place, float2(0.0439999997615814208984375, -0.0130000002682209014892578125)) + (1.4900000095367431640625 * seconds);
}

static inline __attribute__((always_inline))
float gust(thread const float& phase, thread const float& seconds)
{
    return (0.64999997615814208984375 + (0.2199999988079071044921875 * sin(phase))) + (0.12999999523162841796875 * sin((1.730000019073486328125 * phase) - (0.800000011920928955078125 * seconds)));
}

static inline __attribute__((always_inline))
float4 rainColor(thread float4& weather, constant Frame& _895, thread float3& offset, thread float3& domeLight, thread float3& airLight, thread float3& position, thread float2& secondary, thread float2& uv)
{
    float dist = length(offset);
    float fade = smoothstep(0.800000011920928955078125, 2.400000095367431640625, dist) * (1.0 - smoothstep(7.0, 14.0, dist));
    float density = smoothstep(secondary.y * 0.7400000095367431640625, (secondary.y * 0.7400000095367431640625) + 0.2599999904632568359375, weather.y);
    float alpha = (((1.0 - (uv.y * 0.839999973773956298828125)) * fade) * density) * (0.180000007152557373046875 + (secondary.x * 0.23999999463558197021484375));
    float2 param = position.xz;
    float param_1 = _895.time;
    float param_2 = gustPhase(param, param_1);
    float param_3 = _895.time;
    alpha *= (1.0 + (_895.storm.w * ((1.7000000476837158203125 * gust(param_2, param_3)) - 0.60000002384185791015625)));
    float3 param_4 = (domeLight * 1.5) + float3(0.0199999995529651641845703125);
    float3 param_5 = display(param_4);
    float param_6 = alpha;
    float3 param_7 = airLight;
    float4 _10609 = developed(param_5, param_6, param_7, _895);
    return _10609;
}

static inline __attribute__((always_inline))
float4 sprayColor(constant Frame& _895, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& position, thread float2& uv, thread float4& tint)
{
    float away = length((uv - float2(0.0, 0.36000001430511474609375)) * float2(1.0, 1.35000002384185791015625));
    float puff = 1.0 - smoothstep(0.0199999995529651641845703125, 0.4199999868869781494140625, away);
    float3 light = (domeLight * 1.0499999523162841796875) + (sunLight * 0.20000000298023223876953125);
    float param = length(offset);
    float3 _10803 = hazeAt(param, _895, veil, veilLight, position);
    float haze = _10803.y;
    float3 param_1 = mix(light, airLight, float3(haze));
    float3 param_2 = display(param_1);
    float param_3 = tint.w * puff;
    float3 param_4 = airLight;
    float4 _10820 = developed(param_2, param_3, param_4, _895);
    return _10820;
}

static inline __attribute__((always_inline))
float layerAt(thread const float& height)
{
    float fine = 29.25;
    float gap = 3.75;
    return ((fast::min(height, fine) / 1.5) + fast::clamp((height - fine) / gap, 0.0, 1.0)) + (fast::max((height - fine) - gap, 0.0) / 6.0);
}

static inline __attribute__((always_inline))
float2 surroundings(thread const float3& n, constant Frame& _895, thread float3& position, texture3d<float> skyVolume, sampler skyVolumeSmplr)
{
    if (_895.skylight.w == 0.0)
    {
        return float2(1.0, 0.0);
    }
    float3 place = (position - _895.skylight.xyz) + (n * 1.2000000476837158203125);
    float param = place.y;
    float layer = layerAt(param);
    float2 q = place.xz / float2(144.0);
    float2 border = fast::min(q, float2(1.0) - q) * 8.0;
    float inside = fast::clamp(fast::min(fast::min(border.x, border.y), fast::min(layer / 2.0, (36.0 - layer) / 3.0)), 0.0, 1.0);
    return mix(float2(1.0, 0.0), skyVolume.sample(skyVolumeSmplr, float3(q, layer / 36.0)).xy, float2(inside));
}

static inline __attribute__((always_inline))
float3 ambientLight(thread const float3& n, thread const float& open, constant Frame& _895, thread float3& sunLight, thread float3& domeLight, thread float3& airLight)
{
    float3 ground_1 = float3(0.23000000417232513427734375, 0.20000000298023223876953125, 0.1599999964237213134765625) * (domeLight + ((sunLight * 0.550000011920928955078125) * fast::max(_895.sun[1u], 0.0)));
    float3 outside = mix(ground_1, domeLight, float3(0.5 + (0.5 * n.y)));
    float2 side = fast::normalize(float2(_895.sun[0], _895.sun[2]) + float2(9.9999997473787516355514526367188e-05));
    outside += (((sunLight * 0.0599999986588954925537109375) + (airLight * 0.07999999821186065673828125)) * fast::max(dot(n.xz, side), 0.0));
    float3 indoor = (((domeLight * 0.4600000083446502685546875) - (flashLight(_895) * 0.4000000059604644775390625)) + (sunLight * 0.0949999988079071044921875)) * (0.86000001430511474609375 + (0.14000000059604644775390625 * n.y));
    return mix(indoor, outside, float3(open));
}

static inline __attribute__((always_inline))
float3 linear(thread const float3& color)
{
    return color * ((color * ((color * 0.305306017398834228515625) + float3(0.6821711063385009765625))) + float3(0.01252287812530994415283203125));
}

static inline __attribute__((always_inline))
float4 clearPane(thread const float3& n, thread const float3& v, thread const float& dist, thread float4& weather, constant Frame& _895, thread float& thunder, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, thread float3& emberLight, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, texture2d_array<float> shadowMap, sampler shadowMapSmplr, texture2d<float> billowOld, sampler billowOldSmplr, texture2d<float> billowNew, sampler billowNewSmplr, texture2d<float> echoMap, sampler echoMapSmplr, thread float4& tint, texture3d<float> skyVolume, sampler skyVolumeSmplr, const device Cells& _11143, const device Lamps& _11170, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float3 ray = reflect(-v, n);
    float3 param = n;
    float open = surroundings(param, _895, position, skyVolume, skyVolumeSmplr).x;
    float3 param_1 = ray;
    float param_2 = 0.0;
    float3 param_3 = ray;
    float3 _12923 = skyColor(param_3, weather, _895, thunder, veil, veilLight, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight, noiseMap, noiseMapSmplr, billowOld, billowOldSmplr, billowNew, billowNewSmplr);
    float3 param_4 = _12923;
    float3 param_5 = ray;
    float param_6 = 0.800000011920928955078125;
    float3 image = mix(ambientLight(param_1, param_2, _895, sunLight, domeLight, airLight), opposite(param_4, param_5, param_6, sunLight, domeLight), float3(open));
    float3 param_7 = float3(0.5 * (1.0 - open));
    float3 param_8 = n;
    float3 param_9 = v;
    float3 param_10 = float3(0.0);
    float param_11 = 1.0;
    float param_12 = 0.89999997615814208984375;
    image += lampLight(param_7, param_8, param_9, param_10, param_11, param_12, position, _11143, _11170, lampShadow, lampShadowSmplr);
    float3 param_13 = image;
    float3 param_14 = ray;
    float param_15 = 0.02999999932944774627685546875;
    float3 param_16 = n;
    float3 param_17 = n;
    float3 param_18 = v;
    float3 param_19 = float3(_895.sun);
    float param_20 = 0.949999988079071044921875;
    image = withEcho(param_13, param_14, param_15, _895, offset, echoMap, echoMapSmplr) + (((sunLight * sunlight(param_16, weather, _895, offset, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr)) * highlight(param_17, param_18, param_19, param_20)) * 0.5);
    float param_21 = dist;
    float3 _12973 = hazeAt(param_21, _895, veil, veilLight, position);
    float3 param_22 = _12973;
    float clear = 1.0 - luma(param_22);
    float param_23 = dot(n, v);
    float share = fast::min(1.60000002384185791015625 * fresnel(param_23), 0.60000002384185791015625) * clear;
    float3 param_24 = tint.xyz;
    float3 param_25 = linear(param_24);
    float cover = 1.0 - ((1.0 - share) * mix(1.0, luma(param_25), clear));
    float3 param_26 = (image * share) / float3(cover);
    return float4(exposed(param_26, _895), cover);
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _895 [[buffer(0)]], constant Draw& _12022 [[buffer(1)]], const device Lamps& _11170 [[buffer(2)]], const device Cells& _11143 [[buffer(3)]], texture2d_array<float> shadowMap [[texture(1)]], texture2d<float> noiseMap [[texture(3)]], texture2d<float> billowOld [[texture(6)]], texture2d<float> billowNew [[texture(7)]], texture2d<float> echoMap [[texture(8)]], texture2d<float> reflectionMap [[texture(9)]], texture3d<float> skyVolume [[texture(10)]], texture2d_array<float> lampShadow [[texture(11)]], sampler shadowMapSmplr [[sampler(1)]], sampler noiseMapSmplr [[sampler(3)]], sampler billowOldSmplr [[sampler(6)]], sampler billowNewSmplr [[sampler(7)]], sampler echoMapSmplr [[sampler(8)]], sampler reflectionMapSmplr [[sampler(9)]], sampler skyVolumeSmplr [[sampler(10)]], sampler lampShadowSmplr [[sampler(11)]], float4 gl_FragCoord [[position]])
{
    rpc_main_out out = {};
    float4 weather = _895.weatherHere;
    float thunder = _895.storm.w;
    float veil = 0.0;
    float3 veilLight = float3(0.0);
    float3 sunLight;
    float3 domeLight;
    float3 zenithLight;
    float3 coverLight;
    float3 airLight;
    float3 lateLight;
    float3 emberLight;
    float3 position;
    float3 stepX;
    float3 stepY;
    float pen;
    if (in.lodStep != 0.0)
    {
        float pixel = fract(52.98291778564453125 * fract(dot(floor(gl_FragCoord.xy), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));
        if ((pixel < (abs(in.lodStep) - 1.0)) != (in.lodStep > 0.0))
        {
            discard_fragment();
        }
    }
    bool param = _12022.surface != 13;
    bool param_1 = false;
    recordMotion(param, param_1, _895, in.offset, in.former, out.finalMotion);
    float3 param_2 = float3(0.0);
    float param_3 = (_12022.surface == 13) ? 0.0 : 1.0;
    recordAlbedo(param_2, param_3, out.finalAlbedo);
    position = in.offset + float3(_895.origin);
    float2 param_4 = position.xz;
    setDaylight(param_4, weather, _895, thunder, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight);
    bool _13469 = submerged(_895);
    bool _13480;
    if (_13469)
    {
        int param_5 = 8;
        bool _13473 = tagged(param_5);
        bool _13479;
        if (!_13473)
        {
            int param_6 = 7;
            _13479 = tagged(param_6);
        }
        else
        {
            _13479 = _13473;
        }
        _13480 = _13479;
    }
    else
    {
        _13480 = _13469;
    }
    if (_13480)
    {
        float3 param_7 = fast::normalize(in.offset);
        float param_8 = length(in.offset);
        float3 _13490 = underside(param_7, param_8, weather, _895, veil, veilLight, in.offset, sunLight, domeLight, airLight, emberLight, noiseMap, noiseMapSmplr, position);
        float3 param_9 = _13490;
        out.finalColor = float4(exposed(param_9, _895), 1.0);
        return out;
    }
    int param_10 = 8;
    if (tagged(param_10))
    {
        float3 param_11 = fast::normalize(in.offset);
        float3 _13505 = skyColor(param_11, weather, _895, thunder, veil, veilLight, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight, noiseMap, noiseMapSmplr, billowOld, billowOldSmplr, billowNew, billowNewSmplr);
        float3 param_12 = _13505;
        out.finalColor = float4(exposed(param_12, _895), 1.0);
        return out;
    }
    if (_12022.surface == 13)
    {
        float4 _13521;
        if (in.secondary.y < 0.0)
        {
            float4 _13524 = fountainColor(weather, _895, veil, veilLight, in.offset, sunLight, domeLight, zenithLight, airLight, emberLight, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr, in.secondary, in.uv, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr, in.tint, _11143, _11170, lampShadow, lampShadowSmplr);
            _13521 = _13524;
        }
        else
        {
            float4 _13529;
            if (in.secondary.y < 2.0)
            {
                _13529 = rainColor(weather, _895, in.offset, domeLight, airLight, position, in.secondary, in.uv);
            }
            else
            {
                float4 _13534 = sprayColor(_895, veil, veilLight, in.offset, sunLight, domeLight, airLight, position, in.uv, in.tint);
                _13529 = _13534;
            }
            _13521 = _13529;
        }
        out.finalColor = _13521;
        return out;
    }
    float dist = length(in.offset);
    float3 v = (-in.offset) / float3(dist);
    bool _13547 = submerged(_895);
    bool _13555;
    if (_13547)
    {
        _13555 = dist >= (-_895.fogDistance);
    }
    else
    {
        _13555 = _13547;
    }
    if (_13555)
    {
        float3 param_13 = -v;
        float3 param_14 = airColor(param_13, weather, _895, veil, veilLight, sunLight, airLight, emberLight);
        out.finalColor = float4(exposed(param_14, _895), 1.0);
        return out;
    }
    float3 param_15 = fast::normalize(in.normal);
    float3 param_16 = v;
    float param_17 = dist;
    float4 _13577 = clearPane(param_15, param_16, param_17, weather, _895, thunder, veil, veilLight, in.offset, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr, billowOld, billowOldSmplr, billowNew, billowNewSmplr, echoMap, echoMapSmplr, in.tint, skyVolume, skyVolumeSmplr, _11143, _11170, lampShadow, lampShadowSmplr);
    out.finalColor = _13577;
    return out;
}
