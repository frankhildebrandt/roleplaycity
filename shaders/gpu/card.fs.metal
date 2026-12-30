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
    float4 baseWeather;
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

constant spvUnsafeArray<float, 15> _2677 = spvUnsafeArray<float, 15>({ 0.0, 0.01200000010430812835693359375, 0.02999999932944774627685546875, 0.0, 0.039999999105930328369140625, 0.0, 0.0, 0.0, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0 });
constant spvUnsafeArray<float, 15> _2736 = spvUnsafeArray<float, 15>({ 0.550000011920928955078125, 0.5, 0.800000011920928955078125, 0.3300000131130218505859375, 0.2800000011920928955078125, 0.62000000476837158203125, 0.4199999868869781494140625, 0.5, 0.5, 0.4199999868869781494140625, 0.62000000476837158203125, 0.699999988079071044921875, 0.449999988079071044921875, 0.550000011920928955078125, 0.12999999523162841796875 });
constant spvUnsafeArray<float4, 5> _9326 = spvUnsafeArray<float4, 5>({ float4(-0.959999978542327880859375, 0.2800000011920928955078125, 0.12080000340938568115234375, 1.0887000560760498046875), float4(-0.998899996280670166015625, -0.0478000007569789886474609375, 0.19040000438690185546875, 1.36670005321502685546875), float4(-0.71619999408721923828125, 0.697899997234344482421875, 0.3307000100612640380859375, 1.8011000156402587890625), float4(-0.8931000232696533203125, -0.4499000012874603271484375, 0.50269997119903564453125, 2.2205998897552490234375), float4(-0.28799998760223388671875, 0.95759999752044677734375, 0.757000029087066650390625, 2.725100040435791015625) });
constant spvUnsafeArray<float2, 5> _9339 = spvUnsafeArray<float2, 5>({ float2(0.4199999868869781494140625, 0.1599999964237213134765625), float2(0.23999999463558197021484375, 0.17000000178813934326171875), float2(0.0599999986588954925537109375, 0.2700000107288360595703125), float2(0.0, 0.189999997615814208984375), float2(0.0, 0.119999997317790985107421875) });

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
    float3 former [[user(locn7)]];
};

static inline __attribute__((always_inline))
void recordMotion(thread const bool& lasting, thread const bool& cameraOwner, constant Frame& _877, thread float3& offset, thread float3& former, thread float4& finalMotion)
{
    float4 now = _877.viewProjection * float4(offset, 1.0);
    float4 before = _877.previousView * float4(former, 1.0);
    bool _1365 = _877.tracking > 0.0;
    bool _1372;
    if (_1365)
    {
        _1372 = before.w > 0.00999999977648258209228515625;
    }
    else
    {
        _1372 = _1365;
    }
    bool known = _1372;
    float2 _1375;
    if (known)
    {
        _1375 = (((now.xy / float2(now.w)) - _877.jitter) - (before.xy / float2(before.w))) * 0.5;
    }
    else
    {
        _1375 = float2(0.0);
    }
    float2 travel = _1375;
    float mask = float(cameraOwner);
    float4 _1408;
    if (_877.tracking > 0.0)
    {
        _1408 = float4(select(float2(4.0), travel, bool2(lasting)), mask, 1.0);
    }
    else
    {
        _1408 = float4(mask);
    }
    finalMotion = _1408;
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
    float _975;
    if (lag > 0.0)
    {
        _975 = sqrt(aside2 + chord2);
    }
    else
    {
        _975 = _distance;
    }
    float nearest = _975;
    float param = (spot.w - lag) / 90.0;
    float _994 = ease(param);
    float param_1 = nearest / spot.z;
    return ((way.w * _994) * fast::max(1.0 - ((lag + way.z) / 240.0), 0.0)) * withinFront(param_1).y;
}

static inline __attribute__((always_inline))
void visitWeather(thread const float2& place, thread float4& weather, constant Frame& _877, thread float& thunder)
{
    if (_877.frontCount == 0)
    {
        return;
    }
    weather = _877.baseWeather;
    thunder = _877.baseThunder;
    for (int i = 0; i < _877.frontCount; i++)
    {
        float4 spot = _877.front[3 * i];
        float4 way = _877.front[(3 * i) + 1];
        float2 from = place - spot.xy;
        float _distance = length(from);
        if (_distance > ((1.60000002384185791015625 * spot.z) + (240.0 * length(way.xy))))
        {
            continue;
        }
        float param = _distance / spot.z;
        float4 share = _877.front[(3 * i) + 2] * withinFront(param);
        float4 param_1 = spot;
        float4 param_2 = way;
        float2 param_3 = from;
        float param_4 = _distance;
        weather = fast::max(weather, float4(share.xyz, frontMoisture(param_1, param_2, param_3, param_4)));
        thunder = fast::max(thunder, share.w);
    }
}

static inline __attribute__((always_inline))
float3 sunColor(thread float4& weather, constant Frame& _877)
{
    float height = fast::max(_877.skySun.y, 0.0);
    float path = (1.0 / (height + (0.02500000037252902984619140625 * exp((-11.0) * height)))) - 1.0;
    float3 day = float3(3.0, 2.8599998950958251953125, 2.61999988555908203125) * exp(float3(0.039999999105930328369140625, 0.087999999523162841796875, 0.185000002384185791015625) * (-path));
    float3 key = (day * smoothstep(0.0, 0.07500000298023223876953125, _877.skySun.y)) + (float3(0.1500000059604644775390625, 0.22200000286102294921875, 0.3449999988079071044921875) * smoothstep(0.0199999995529651641845703125, 0.300000011920928955078125, -_877.skySun.y));
    return (key * (1.0 - (0.949999988079071044921875 * weather.x))) * (1.0 - (0.75 * weather.z));
}

static inline __attribute__((always_inline))
float daylight(constant Frame& _877)
{
    return smoothstep(-0.1500000059604644775390625, 0.20999999344348907470703125, _877.skySun.y);
}

static inline __attribute__((always_inline))
float dusk(thread float4& weather, constant Frame& _877)
{
    return (1.0 - smoothstep(0.0, (_877.skySun.y > 0.0) ? 0.4600000083446502685546875 : 0.17000000178813934326171875, abs(_877.skySun.y))) * (1.0 - weather.x);
}

static inline __attribute__((always_inline))
float twilight(thread float4& weather, constant Frame& _877)
{
    return ((1.0 - smoothstep(-0.100000001490116119384765625, 0.100000001490116119384765625, _877.skySun.y)) * smoothstep(-0.37999999523162841796875, -0.07999999821186065673828125, _877.skySun.y)) * (1.0 - weather.z);
}

static inline __attribute__((always_inline))
float gloom(thread float& thunder)
{
    return 1.0 - (0.449999988079071044921875 * thunder);
}

static inline __attribute__((always_inline))
float3 flashLight(constant Frame& _877)
{
    return float3(0.4199999868869781494140625, 0.5, 0.7200000286102294921875) * _877.storm.z;
}

static inline __attribute__((always_inline))
float3 domeColor(thread float4& weather, constant Frame& _877, thread float& thunder)
{
    float day = daylight(_877);
    float3 clear = (mix(float3(0.0280000008642673492431640625, 0.0439999997615814208984375, 0.09399999678134918212890625), float3(0.449999988079071044921875, 0.5299999713897705078125, 0.660000026226043701171875), float3(day)) + (float3(0.104999996721744537353515625, 0.02999999932944774627685546875, 0.01200000010430812835693359375) * dusk(weather, _877))) + (float3(0.0500000007450580596923828125, 0.092000000178813934326171875, 0.20499999821186065673828125) * twilight(weather, _877));
    float3 cover = mix(float3(0.04500000178813934326171875, 0.056000001728534698486328125, 0.07999999821186065673828125), float3(0.7200000286102294921875, 0.7599999904632568359375, 0.819999992847442626953125), float3(day));
    return ((mix(clear, cover, float3(fast::max(weather.x, 0.699999988079071044921875 * weather.z))) * (1.0 - (0.2199999988079071044921875 * weather.y))) * gloom(thunder)) + flashLight(_877);
}

static inline __attribute__((always_inline))
float3 greyColor(constant Frame& _877)
{
    return mix(float3(0.008000000379979610443115234375, 0.010999999940395355224609375, 0.0170000009238719940185546875), float3(0.569999992847442626953125, 0.62999999523162841796875, 0.680000007152557373046875), float3(daylight(_877)));
}

static inline __attribute__((always_inline))
float3 horizonColor(thread float4& weather, constant Frame& _877, thread float& thunder)
{
    float day = daylight(_877);
    float3 clear = (mix(float3(0.00650000013411045074462890625, 0.01200000010430812835693359375, 0.02899999916553497314453125), float3(0.579999983310699462890625, 0.920000016689300537109375, 1.2799999713897705078125), float3(day)) + ((float3(0.4199999868869781494140625, 0.100000001490116119384765625, -0.1599999964237213134765625) * dusk(weather, _877)) * day)) + (float3(0.0949999988079071044921875, 0.13500000536441802978515625, 0.23499999940395355224609375) * twilight(weather, _877));
    return (mix(clear, greyColor(_877), float3(fast::clamp((weather.x * 0.85000002384185791015625) + (weather.z * 0.5), 0.0, 1.0))) * (1.0 - (0.25 * weather.y))) * gloom(thunder);
}

static inline __attribute__((always_inline))
float3 zenithColor(thread float4& weather, constant Frame& _877, thread float& thunder)
{
    float3 clear = mix(float3(0.001599999959580600261688232421875, 0.00319999991916120052337646484375, 0.011500000022351741790771484375), float3(0.02999999932944774627685546875, 0.2150000035762786865234375, 0.7400000095367431640625), float3(daylight(_877))) + (float3(0.01200000010430812835693359375, 0.034000001847743988037109375, 0.119999997317790985107421875) * twilight(weather, _877));
    return mix(clear, horizonColor(weather, _877, thunder) * 0.89999997615814208984375, float3(fast::max(smoothstep(0.3499999940395355224609375, 1.0, weather.x), 0.800000011920928955078125 * weather.z)));
}

static inline __attribute__((always_inline))
void setDaylight(thread float4& weather, constant Frame& _877, thread float& thunder, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight)
{
    sunLight = sunColor(weather, _877);
    domeLight = domeColor(weather, _877, thunder);
    zenithLight = zenithColor(weather, _877, thunder);
    float3 _1962 = horizonColor(weather, _877, thunder);
    airLight = _1962;
    coverLight = _1962;
    if (_877.frontCount == 0)
    {
        return;
    }
    float4 local = weather;
    float loud = thunder;
    weather = _877.baseWeather;
    thunder = _877.baseThunder;
    airLight = horizonColor(weather, _877, thunder);
    weather = local;
    thunder = loud;
}

static inline __attribute__((always_inline))
void setDaylight(thread const float2& place, thread float4& weather, constant Frame& _877, thread float& thunder, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight)
{
    float2 param = place;
    visitWeather(param, weather, _877, thunder);
    setDaylight(weather, _877, thunder, sunLight, domeLight, zenithLight, coverLight, airLight);
}

static inline __attribute__((always_inline))
bool submerged(constant Frame& _877)
{
    return _877.fogDistance < 0.0;
}

static inline __attribute__((always_inline))
int tag()
{
    return 47;
}

static inline __attribute__((always_inline))
bool tagged(thread const int& value)
{
    return tag() == value;
}

static inline __attribute__((always_inline))
float3 flashGlow(thread const float3& ray, constant Frame& _877)
{
    if (_877.storm.z <= 0.0)
    {
        return float3(0.0);
    }
    float3 strike = fast::normalize(float3(_877.storm.x - _877.eye[0u], 420.0, _877.storm.y - _877.eye[2u]));
    float toward = fast::max(dot(ray, strike), 0.0);
    return flashLight(_877) * ((0.300000011920928955078125 + ((0.449999988079071044921875 * toward) * toward)) + (1.60000002384185791015625 * powr(toward, 14.0)));
}

static inline __attribute__((always_inline))
float3 airColor(thread const float3& ray, thread float4& weather, constant Frame& _877, thread float& veil, thread float3& veilLight, thread float3& sunLight, thread float3& airLight)
{
    if (submerged(_877))
    {
        float sky = smoothstep(-0.75, 0.949999988079071044921875, ray.y);
        float light = mix(0.0949999988079071044921875, 1.0, daylight(_877)) * (1.0 - (0.36000001430511474609375 * weather.y));
        float depth = fast::max(0.0, (-_877.eye[1u]) - 3.0);
        return (mix(float3(0.008000000379979610443115234375, 0.06800000369548797607421875, 0.10999999940395355224609375), float3(0.032999999821186065673828125, 0.319999992847442626953125, 0.3499999940395355224609375), float3(sky)) * light) * exp((-0.078000001609325408935546875) * depth);
    }
    float toward = fast::max(dot(ray, _877.skySun.xyz), 0.0);
    float glow = (0.054999999701976776123046875 * powr(toward, 5.0)) + (0.12999999523162841796875 * powr(toward, 40.0));
    float3 param = ray;
    return mix(airLight + ((sunLight * glow) * daylight(_877)), veilLight, float3(veil)) + flashGlow(param, _877);
}

static inline __attribute__((always_inline))
float2 tiled(thread const float2& near, thread const float2& start, thread const float& scale)
{
    return (near * scale) + fract(start * scale);
}

static inline __attribute__((always_inline))
float2 ground(thread const float& scale, constant Frame& _877, thread float3& offset)
{
    float2 param = offset.xz;
    float2 param_1 = float2(_877.origin[0], _877.origin[2]);
    float param_2 = scale;
    return tiled(param, param_1, param_2);
}

static inline __attribute__((always_inline))
float airDensity(thread const float4& sky, constant Frame& _877)
{
    float _5077;
    if (_877.fogDistance > 0.0)
    {
        _5077 = _877.fogDistance;
    }
    else
    {
        _5077 = 3140.0;
    }
    float reach = _5077;
    return ((0.0003600000054575502872467041015625 * (3140.0 / reach)) + (0.001550000044517219066619873046875 * sky.y)) + (((0.02099999971687793731689453125 * sky.z) * sky.z) * sky.z);
}

static inline __attribute__((always_inline))
float2 crossedFronts(thread const float3& ray, thread const float& reach, constant Frame& _877)
{
    float2 sum = float2(0.0);
    float level0 = fast::max(length(ray.xz), 0.001000000047497451305389404296875);
    float2 ahead = ray.xz / float2(level0);
    float2 roof = float2(1290.0 / (fast::max(ray.y, 0.0) + 0.100000001490116119384765625), 1000000.0);
    float2 floors = float2(0.0);
    if (ray.y > 0.0)
    {
        roof.y = (fast::max(150.0 - _877.eye[1u], 0.0) / ray.y) * level0;
    }
    else
    {
        floors.y = (fast::max(_877.eye[1u] - 150.0, 0.0) / fast::max(-ray.y, 9.9999997473787516355514526367188e-05)) * level0;
    }
    float2 last = fast::min(roof, float2(reach * level0));
    for (int i = 0; i < _877.frontCount; i++)
    {
        float4 spot = _877.front[3 * i];
        float2 from = (float2(_877.eye[0], _877.eye[2]) - spot.xy) / float2(spot.z);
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
        float2 share = _877.front[(3 * i) + 2].yz;
        sum += ((float2(share.x, (share.y * share.y) * share.y) * depth) * exp((-0.0001599999959580600261688232421875) * distant));
    }
    return sum;
}

static inline __attribute__((always_inline))
float veilAlong(thread const float3& ray, thread const float& distanceToEye, constant Frame& _877, thread float& veil, thread float3& veilLight)
{
    if (_877.frontCount == 0)
    {
        return 0.0;
    }
    float3 param = ray;
    float param_1 = distanceToEye;
    float2 thick = crossedFronts(param, param_1, _877) * mix(float2(0.00340000004507601261138916015625, 0.006000000052154064178466796875), float2(0.001550000044517219066619873046875, 0.02099999971687793731689453125), _877.weatherHere.yz);
    float sum = thick.x + thick.y;
    if (sum < 9.9999997473787516355514526367188e-05)
    {
        return 0.0;
    }
    veilLight = (greyColor(_877) * ((mix(0.4600000083446502685546875, 0.75, _877.weatherHere.y) * thick.x) + (mix(1.4500000476837158203125, 1.10000002384185791015625, _877.weatherHere.z) * thick.y))) / float3(sum);
    veil = 1.0 - exp(-sum);
    return sum;
}

static inline __attribute__((always_inline))
float3 hazeAt(thread const float& distanceToEye, constant Frame& _877, thread float& veil, thread float3& veilLight, thread float3& position)
{
    if (submerged(_877))
    {
        float d = distanceToEye / (-_877.fogDistance);
        float3 transmission = exp(float3(-3.900000095367431640625, -1.5, -1.17999994754791259765625) * d);
        return float3(1.0) - (transmission * (1.0 - smoothstep(0.37999999523162841796875, 1.0, d)));
    }
    float fog = _877.baseWeather.z;
    float _5196;
    if (_877.fogDistance > 0.0)
    {
        _5196 = _877.fogDistance;
    }
    else
    {
        _5196 = 3140.0;
    }
    float reach = _5196;
    float4 param = _877.baseWeather;
    float density = airDensity(param, _877);
    float2 ends = fast::max(float2(position.y, _877.eye[1u]), float2(0.0));
    float2 low = exp(ends * (-0.006000000052154064178466796875));
    float layer = ((low.x + low.y) + (4.0 * sqrt(low.x * low.y))) / 6.0;
    density *= mix(1.0, fast::max(0.4199999868869781494140625, layer), fog);
    float3 scatter = mix(float3(0.7200000286102294921875, 1.0, 1.41999995708465576171875), float3(1.0), float3(fast::clamp(fog + _877.baseWeather.y, 0.0, 1.0)));
    float way = fast::max(0.0, distanceToEye - 3.0);
    float3 param_1 = fast::normalize(position - float3(_877.eye));
    float param_2 = way;
    float _5264 = veilAlong(param_1, param_2, _877, veil, veilLight);
    float curtain = _5264;
    veil = fast::max(veil, curtain / ((curtain + (way * density)) + 9.9999997473787516355514526367188e-05));
    float3 fade = float3(1.0) - exp((scatter * ((-way) * density)) - float3(curtain));
    return mix(fade, float3(1.0), float3(smoothstep(0.4600000083446502685546875 * reach, reach, distanceToEye)));
}

static inline __attribute__((always_inline))
float3 underside(thread const float3& ray, thread const float& dist, thread float4& weather, constant Frame& _877, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position)
{
    float3 param = ray;
    float3 deep = airColor(param, weather, _877, veil, veilLight, sunLight, airLight);
    float param_1 = 0.0570000000298023223876953125;
    float2 a = noiseMap.sample(noiseMapSmplr, (ground(param_1, _877, offset) + (float2(0.01899999938905239105224609375, 0.006000000052154064178466796875) * _877.time))).xw;
    float param_2 = 0.12399999797344207763671875;
    float2 b = noiseMap.sample(noiseMapSmplr, (ground(param_2, _877, offset) + (float2(-0.0130000002682209014892578125, -0.017999999225139617919921875) * _877.time))).wx;
    float3 ripple = fast::normalize(ray + (float3(a.x - b.x, 0.0, a.y - b.y) * 0.300000011920928955078125));
    float cone = smoothstep(0.569999992847442626953125, 0.730000019073486328125, ripple.y);
    float flash = powr(fast::max(0.0, dot(ripple, fast::normalize(_877.skySun.xyz + float3(0.0, 0.540000021457672119140625, 0.0)))), 38.0);
    float3 light = (domeLight * (0.7400000095367431640625 + (0.36000001430511474609375 * b.y))) + ((sunLight * flash) * daylight(_877));
    float3 ceiling = mix(deep * (0.730000019073486328125 + (0.800000011920928955078125 * a.x)), float3(0.430000007152557373046875, 0.87000000476837158203125, 0.959999978542327880859375) * light, float3(cone));
    float param_3 = dist * 0.7200000286102294921875;
    float3 _12878 = hazeAt(param_3, _877, veil, veilLight, position);
    return mix(ceiling, deep, _12878);
}

static inline __attribute__((always_inline))
float3 display(thread const float3& light)
{
    float3 x = light * 1.08000004291534423828125;
    float peak = fast::max(fast::max(x.x, x.y), fast::max(x.z, 9.9999997473787516355514526367188e-05));
    return sqrt(mix(x * ((1.0 - exp(-peak)) / peak), float3(1.0) - exp(-x), float3(0.4000000059604644775390625)));
}

static inline __attribute__((always_inline))
float3 exposed(thread const float3& light, constant Frame& _877)
{
    float3 _1605;
    if (_877.linearTarget > 0.0)
    {
        _1605 = light;
    }
    else
    {
        float3 param = light;
        _1605 = display(param);
    }
    return _1605;
}

static inline __attribute__((always_inline))
float2 cloudDrift(thread const float2& from, thread const float& moment)
{
    return (from * 0.00120000005699694156646728515625) + (float2(0.01200000010430812835693359375, 0.0040000001899898052215576171875) * moment);
}

static inline __attribute__((always_inline))
float3 beforeDrift(thread const float3& ray, thread const float4& view, constant Frame& _877)
{
    float2 param = float2(_877.eye[0], _877.eye[2]);
    float param_1 = _877.time;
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
    float2 _5445;
    if (level0 > 0.0)
    {
        _5445 = ray.xz / float2(level0);
    }
    else
    {
        _5445 = float2(0.0);
    }
    float2 way = _5445;
    return float2(0.5) + ((way * 0.5) * sqrt(1.0 - fast::clamp(ray.y, 0.0, 1.0)));
}

static inline __attribute__((always_inline))
float4 billows(thread const float3& ray, constant Frame& _877, texture2d<float> billowOld, sampler billowOldSmplr, texture2d<float> billowNew, sampler billowNewSmplr)
{
    float3 param = ray;
    float4 param_1 = _877.billowView[0];
    float3 param_2 = beforeDrift(param, param_1, _877);
    float3 param_3 = ray;
    float4 param_4 = _877.billowView[1];
    float3 param_5 = beforeDrift(param_3, param_4, _877);
    return (billowOld.sample(billowOldSmplr, domePlace(param_2), level(0.0)) * _877.billowView[0].w) + (billowNew.sample(billowNewSmplr, domePlace(param_5), level(0.0)) * _877.billowView[1].w);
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
float2 cloudsAlong(thread const float3& ray, thread const float2& from, constant Frame& _877)
{
    float2 param = from;
    float param_1 = _877.time;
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
    float _2067 = cloudBody(param, param_1, noiseMap, noiseMapSmplr);
    float2 drift = param_1;
    float body = _2067;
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
float3 bolt(thread const float3& ray, constant Frame& _877)
{
    float seed = floor(_877.storm.x) + (0.37000000476837158203125 * floor(_877.storm.y));
    float2 way = _877.storm.xy - float2(_877.eye[0], _877.eye[2]);
    float far = length(way);
    float ahead = dot(ray.xz, way) / far;
    bool _5612 = (far < 300.0) || (ahead < 0.0500000007450580596923828125);
    bool _5621;
    if (!_5612)
    {
        float2 param = float2(seed, 3.0);
        _5621 = grain(param) > 0.5;
    }
    else
    {
        _5621 = _5612;
    }
    if (_5621)
    {
        return float3(0.0);
    }
    float2 place = ((float2(dot(ray.xz, float2(-way.y, way.x)) / far, ray.y) * far) / float2(ahead)) + float2(0.0, _877.eye[1u]);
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
    float _5757;
    if (split > 0.0)
    {
        _5757 = (0.3499999940395355224609375 * shine.y) * smoothstep(0.550000011920928955078125, 0.300000011920928955078125, split);
    }
    else
    {
        _5757 = 0.0;
    }
    float light = shine.x + _5757;
    return ((float3(5.0, 5.599999904632568359375, 7.5) * light) * sqrt(_877.storm.z)) * exp((-far) / 2600.0);
}

static inline __attribute__((always_inline))
float3 flashSky(thread const float3& ray, constant Frame& _877, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float3 param = ray;
    float2 param_1 = float2(_877.eye[0], _877.eye[2]);
    float2 param_2 = cloudsAlong(param, param_1, _877);
    float folds = cloudAt(param_2, noiseMap, noiseMapSmplr);
    float3 param_3 = ray;
    float3 param_4 = ray;
    return (flashGlow(param_3, _877) * (0.3499999940395355224609375 + (1.2999999523162841796875 * folds))) + bolt(param_4, _877);
}

static inline __attribute__((always_inline))
float3 skyBehind(thread const float3& ray, thread float4& cloud, thread const float3& air, thread float4& weather, constant Frame& _877, thread float& veil, thread float3& veilLight, thread float3& sunLight, thread float3& zenithLight, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float3 param = ray;
    float param_1 = 1000000.0;
    float _5814 = veilAlong(param, param_1, _877, veil, veilLight);
    bool curtain = _5814 > 0.0;
    float _5818;
    if (curtain)
    {
        _5818 = (1.0 - veil) * (1.0 - veil);
    }
    else
    {
        _5818 = 1.0;
    }
    float sharp = _5818;
    float day = daylight(_877);
    float toward = fast::max(dot(ray, _877.skySun.xyz), 0.0);
    float lunar = fast::max(-dot(ray, _877.skySun.xyz), 0.0);
    float3 sky = mix(air, zenithLight, float3(1.0 - exp((-4.0) * ray.y)));
    sky += (((float3(0.550000011920928955078125, 0.1599999964237213134765625, 0.02999999932944774627685546875) * dusk(weather, _877)) * powr(toward, 3.0)) * exp((-4.5) * ray.y));
    if (day < 0.5)
    {
        float3 param_2 = ray;
        sky += float3((((1.0 - (2.0 * day)) * 0.699999988079071044921875) * stars(param_2)) * smoothstep(0.0599999986588954925537109375, 0.37999999523162841796875, ray.y));
    }
    sky += ((sunLight * day) * ((0.0500000007450580596923828125 * powr(toward, 24.0)) + (0.4199999868869781494140625 * powr(toward, 420.0))));
    sky += ((((sunLight * sharp) * day) * 14.0) * smoothstep(0.999859988689422607421875, 0.999949991703033447265625, toward));
    sky += (float3(0.62000000476837158203125, 0.7200000286102294921875, 0.86000001430511474609375) * ((0.0500000007450580596923828125 * powr(lunar, 90.0)) + (sharp * smoothstep(0.99971997737884521484375, 0.9998400211334228515625, lunar))));
    cloud *= smoothstep(0.004999999888241291046142578125, 0.10999999940395355224609375, ray.y);
    sky = (sky * (1.0 - cloud.w)) + cloud.xyz;
    sky = mix(sky, air, float3(fast::max(_877.baseWeather.z * 0.85000002384185791015625, exp((-32.0) * ray.y))));
    if (curtain)
    {
        sky = mix(sky, veilLight, float3(veil));
    }
    float3 _5966;
    if (_877.storm.z > 0.0)
    {
        float3 param_3 = ray;
        _5966 = sky + flashSky(param_3, _877, noiseMap, noiseMapSmplr);
    }
    else
    {
        _5966 = sky;
    }
    return _5966;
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
float3 overcastLight(thread const float& density, thread float4& weather, constant Frame& _877, thread float3& coverLight)
{
    return (coverLight * (0.800000011920928955078125 + (1.0499999523162841796875 * (density - 0.449999988079071044921875)))) * ((1.0 - (0.180000007152557373046875 * weather.y)) - (0.3400000035762786865234375 * fast::max(weather.y - _877.weatherHere.y, 0.0)));
}

static inline __attribute__((always_inline))
float4 cloudColor(thread const float3& ray, thread const float& toward, thread float4& weather, constant Frame& _877, thread float3& sunLight, thread float3& domeLight, thread float3& coverLight, thread float3& airLight, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float3 param = ray;
    float2 param_1 = float2(_877.eye[0], _877.eye[2]);
    float2 p = cloudsAlong(param, param_1, _877);
    float2 param_2 = p;
    float density = cloudAt(param_2, noiseMap, noiseMapSmplr);
    float threshold = cloudEdge(weather);
    float cover = smoothstep(threshold - 0.00999999977648258209228515625, threshold + 0.12999999523162841796875, density);
    cover = mix(cover, 1.0, closedSky(weather));
    float2 lit = fast::normalize(_877.skySun.xz + float2(9.9999997473787516355514526367188e-05)) * 0.3400000035762786865234375;
    float2 param_3 = p + lit;
    float shade = 1.0 - exp((-1.5) * fast::max(((cloudAt(param_3, noiseMap, noiseMapSmplr) - threshold) * 5.19999980926513671875) + (0.449999988079071044921875 * cover), 0.0));
    float rim = powr(toward, 9.0) * (1.0 - cover);
    float3 body = (domeLight * mix(1.0499999523162841796875, 0.519999980926513671875, shade)) + (airLight * 0.300000011920928955078125);
    float3 direct = sunLight * ((0.4000000059604644775390625 * (1.0 - (0.819999992847442626953125 * shade))) + (1.10000002384185791015625 * rim));
    body = (body + direct) * mix(0.550000011920928955078125, 1.0, daylight(_877));
    float param_4 = density;
    return float4(mix(body, overcastLight(param_4, weather, _877, coverLight), float3(closedSky(weather))), cover);
}

static inline __attribute__((always_inline))
float3 cloudySky(thread const float3& ray, thread const float3& air, thread float4& weather, constant Frame& _877, thread float& veil, thread float3& veilLight, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, texture2d<float> noiseMap, sampler noiseMapSmplr, texture2d<float> billowOld, sampler billowOldSmplr, texture2d<float> billowNew, sampler billowNewSmplr)
{
    if ((_877.billowView[0].w + _877.billowView[1].w) > 0.0)
    {
        float3 param = ray;
        float3 param_1 = ray;
        float4 param_2 = billows(param, _877, billowOld, billowOldSmplr, billowNew, billowNewSmplr);
        float3 param_3 = air;
        float3 _5995 = skyBehind(param_1, param_2, param_3, weather, _877, veil, veilLight, sunLight, zenithLight, noiseMap, noiseMapSmplr);
        return _5995;
    }
    float3 param_4 = ray;
    float param_5 = fast::max(dot(ray, _877.skySun.xyz), 0.0);
    float4 cloud = cloudColor(param_4, param_5, weather, _877, sunLight, domeLight, coverLight, airLight, noiseMap, noiseMapSmplr);
    float3 param_6 = ray;
    float4 param_7 = float4(cloud.xyz * cloud.w, cloud.w);
    float3 param_8 = air;
    float3 _6024 = skyBehind(param_6, param_7, param_8, weather, _877, veil, veilLight, sunLight, zenithLight, noiseMap, noiseMapSmplr);
    return _6024;
}

static inline __attribute__((always_inline))
float2 cloudsAbove(thread const float3& ray, thread const float2& from, constant Frame& _877, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float3 param = ray;
    float2 param_1 = from;
    float2 p = cloudsAlong(param, param_1, _877);
    float2 frayed = ((noiseMap.sample(noiseMapSmplr, (p * 0.070000000298023223876953125), level(3.0)).xw - float2(0.5)) * 1500.0) + ((noiseMap.sample(noiseMapSmplr, (p * 0.189999997615814208984375), level(3.0)).wx - float2(0.5)) * 900.0);
    return (from + (ray.xz * (1290.0 / (ray.y + 0.100000001490116119384765625)))) + frayed;
}

static inline __attribute__((always_inline))
float3 skyColor(thread const float3& ray, thread float4& weather, constant Frame& _877, thread float& thunder, thread float& veil, thread float3& veilLight, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, texture2d<float> noiseMap, sampler noiseMapSmplr, texture2d<float> billowOld, sampler billowOldSmplr, texture2d<float> billowNew, sampler billowNewSmplr)
{
    veil = 0.0;
    float3 param = ray;
    float3 air = airColor(param, weather, _877, veil, veilLight, sunLight, airLight);
    if (ray.y <= 0.0)
    {
        float3 param_1 = ray;
        float param_2 = 1000000.0;
        float _6039 = veilAlong(param_1, param_2, _877, veil, veilLight);
        float3 _6041;
        if (_6039 > 0.0)
        {
            float3 param_3 = ray;
            _6041 = airColor(param_3, weather, _877, veil, veilLight, sunLight, airLight);
        }
        else
        {
            _6041 = air;
        }
        return _6041;
    }
    if (_877.frontCount == 0)
    {
        float3 param_4 = ray;
        float3 param_5 = air;
        float3 _6060 = cloudySky(param_4, param_5, weather, _877, veil, veilLight, sunLight, domeLight, zenithLight, coverLight, airLight, noiseMap, noiseMapSmplr, billowOld, billowOldSmplr, billowNew, billowNewSmplr);
        return _6060;
    }
    float4 local = weather;
    float loud = thunder;
    float3 key = sunLight;
    float3 dome = domeLight;
    float3 zenith = zenithLight;
    float3 cover = coverLight;
    float3 param_6 = ray;
    float2 param_7 = float2(_877.eye[0], _877.eye[2]);
    float2 param_8 = cloudsAbove(param_6, param_7, _877, noiseMap, noiseMapSmplr);
    setDaylight(param_8, weather, _877, thunder, sunLight, domeLight, zenithLight, coverLight, airLight);
    float3 param_9 = ray;
    float3 param_10 = air;
    float3 _6088 = cloudySky(param_9, param_10, weather, _877, veil, veilLight, sunLight, domeLight, zenithLight, coverLight, airLight, noiseMap, noiseMapSmplr, billowOld, billowOldSmplr, billowNew, billowNewSmplr);
    float3 sky = _6088;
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
    float2 _2214 = renderUV(param);
    q.x = _2214.x;
    q.y = _2214.y;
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
        float4 _2344 = float4(x.x, y[j], layer, q.z);
        float4 _2356 = float4(x.y, y[j], layer, q.z);
        float4 _2368 = float4(x.z, y[j], layer, q.z);
        float3 row = float3(spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _2344.xy, uint(rint(_2344.z)), _2344.w), spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _2356.xy, uint(rint(_2356.z)), _2356.w), spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _2368.xy, uint(rint(_2368.z)), _2368.w));
        sum += (wy[j] * dot(row, wx));
    }
    return sum / 144.0;
}

static inline __attribute__((always_inline))
float cloudLight(thread float4& weather, constant Frame& _877, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position)
{
    float open = 1.0 - smoothstep(0.550000011920928955078125, 1.0, weather.x);
    bool _2167 = (_877.cloudShade * open) <= 0.0;
    bool _2175;
    if (!_2167)
    {
        _2175 = _877.sun[1u] <= 0.0199999995529651641845703125;
    }
    else
    {
        _2175 = _2167;
    }
    if (_2175)
    {
        return 1.0;
    }
    float edge = cloudEdge(weather);
    float3 param = float3(_877.sun);
    float2 param_1 = position.xz;
    float2 param_2 = cloudsAlong(param, param_1, _877);
    float cover = smoothstep(edge - 0.0599999986588954925537109375, edge + 0.070000000298023223876953125, cloudAt(param_2, noiseMap, noiseMapSmplr));
    return 1.0 - (((_877.cloudShade * open) * smoothstep(0.0199999995529651641845703125, 0.1500000059604644775390625, _877.sun[1u])) * cover);
}

static inline __attribute__((always_inline))
float sunlight(thread const float3& n, thread float4& weather, constant Frame& _877, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, texture2d_array<float> shadowMap, sampler shadowMapSmplr)
{
    float light = 0.0;
    float open = 1.0;
    for (int i = 0; (i < 3) && (open > 0.0040000001899898052215576171875); i++)
    {
        float4 scale = _877.cascade[i];
        if (scale.w == 0.0)
        {
            continue;
        }
        float3 q = (_877.shadowMatrix[i] * float4(offset + ((n * scale.x) * 1.5), 1.0)).xyz;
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
        float _2473 = tent(param, param_1, param_2, shadowMap, shadowMapSmplr);
        light += (share * _2473);
        open -= share;
    }
    return (light + open) * cloudLight(weather, _877, noiseMap, noiseMapSmplr, position);
}

static inline __attribute__((always_inline))
float2 waves(constant Frame& _877, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float param = 0.0309999994933605194091796875;
    float2 slow = noiseMap.sample(noiseMapSmplr, (ground(param, _877, offset) + (float2(0.0041999998502433300018310546875, 0.002700000070035457611083984375) * _877.time))).xw - float2(0.5);
    float param_1 = 0.1270000040531158447265625;
    float2 quick = noiseMap.sample(noiseMapSmplr, (ground(param_1, _877, offset) + (float2(-0.010999999940395355224609375, 0.008299999870359897613525390625) * _877.time))).wx - float2(0.5);
    float param_2 = 0.430000007152557373046875;
    float2 small = noiseMap.sample(noiseMapSmplr, (ground(param_2, _877, offset) + (float2(0.0309999994933605194091796875, -0.02199999988079071044921875) * _877.time))).xw - float2(0.5);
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
float3 skyMirror(thread const float3& ray, thread const float& town, thread float4& weather, constant Frame& _877, thread float& veil, thread float3& veilLight, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& airLight)
{
    float3 param = ray;
    float3 param_1 = mix(airColor(param, weather, _877, veil, veilLight, sunLight, airLight), zenithLight, float3(1.0 - exp((-4.0) * fast::max(ray.y, 0.0))));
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
    float2 _6108 = renderUV(param);
    return echoMap.read(uint2(clamp(int2(_6108 * float2(size)), int2(0), size - int2(1))), 0).w;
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
        bool _6241 = behind > (0.0199999995529651641845703125 + (0.004999999888241291046142578125 * point.z));
        bool _6253;
        if (_6241)
        {
            _6253 = behind < (0.300000011920928955078125 + (1.5 * abs(point.z - last)));
        }
        else
        {
            _6253 = _6241;
        }
        if (_6253)
        {
            float3 param_4 = start;
            float3 param_5 = end;
            float param_6 = before;
            float param_7 = share;
            float _6265 = meeting(param_4, param_5, param_6, param_7, echoMap, echoMapSmplr);
            float met = _6265;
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
float4 echo(thread const float3& ray, thread const float& roughness, constant Frame& _877, thread float3& offset, texture2d<float> echoMap, sampler echoMapSmplr)
{
    float ahead = smoothstep(-0.25, 0.100000001490116119384765625, dot(ray, fast::normalize(offset)));
    if ((_877.mirrors == 0.0) || (ahead == 0.0))
    {
        return float4(0.0);
    }
    float4 from = _877.previousView * float4(offset, 1.0);
    float4 along = _877.previousView * float4(ray, 0.0);
    if (from.w < 0.100000001490116119384765625)
    {
        return float4(0.0);
    }
    float _6327;
    if (along.w < 0.0)
    {
        _6327 = fast::min(700.0, ((-0.800000011920928955078125) * from.w) / along.w);
    }
    else
    {
        _6327 = 700.0;
    }
    float4 to = from + (along * _6327);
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
        bool _6424 = inside < 1.0;
        bool _6431;
        if (!_6424)
        {
            _6431 = along.w <= 0.0;
        }
        else
        {
            _6431 = _6424;
        }
        if (_6431)
        {
            return float4(0.0);
        }
        uv = ((along.xy * 0.5) / float2(along.w)) + float2(0.5);
        bool _6450 = any(abs(uv - float2(0.5)) > float2(0.5));
        bool _6459;
        if (!_6450)
        {
            float2 param_5 = uv;
            _6459 = distanceSeen(param_5, echoMap, echoMapSmplr) < 350.0;
        }
        else
        {
            _6459 = _6450;
        }
        if (_6459)
        {
            return float4(0.0);
        }
    }
    float2 size = float2(int2(echoMap.get_width(), echoMap.get_height()));
    float2 border = smoothstep(float2(0.0), float2(0.119999997317790985107421875), float2(0.5) - abs(uv - float2(0.5)));
    float spread = roughness * length(((uv - (start.xy * 0.5)) - float2(0.5)) * size);
    float2 param_6 = uv;
    float2 _6495 = renderUV(param_6);
    float3 light = echoMap.sample(echoMapSmplr, _6495, level(log2(1.0 + spread))).xyz;
    return float4(light, (ahead * border.x) * border.y);
}

static inline __attribute__((always_inline))
float3 withEcho(thread const float3& image, thread const float3& ray, thread const float& roughness, constant Frame& _877, thread float3& offset, texture2d<float> echoMap, sampler echoMapSmplr)
{
    float3 param = ray;
    float param_1 = roughness;
    float4 found = echo(param, param_1, _877, offset, echoMap, echoMapSmplr);
    return mix(image, found.xyz, float3(found.w));
}

static inline __attribute__((always_inline))
float3 reflectionAt(thread const float2& uv, texture2d<float> reflectionMap, sampler reflectionMapSmplr)
{
    float2 param = uv;
    float2 _6639 = renderUV(param);
    return reflectionMap.sample(reflectionMapSmplr, _6639).xyz;
}

static inline __attribute__((always_inline))
float3 storedLight(thread const float3& color, thread const bool& light)
{
    float3 _6616;
    if (light)
    {
        _6616 = color;
    }
    else
    {
        _6616 = (-log(float3(1.0) - fast::min(color * color, float3(0.9900000095367431640625)))) / float3(1.08000004291534423828125);
    }
    return _6616;
}

static inline __attribute__((always_inline))
float3 mirror(thread const float3& ray, thread const float2& shift, thread const float& blur, thread const float& dist, thread float4& weather, constant Frame& _877, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& airLight, thread float3& position, texture2d<float> echoMap, sampler echoMapSmplr, texture2d<float> reflectionMap, sampler reflectionMapSmplr)
{
    float3 param = ray;
    float param_1 = (_877.reflectionPlane.y > 0.0) ? 0.0 : 0.60000002384185791015625;
    float3 sky = skyMirror(param, param_1, weather, _877, veil, veilLight, sunLight, domeLight, zenithLight, airLight);
    if (_877.reflectionPlane.y <= 0.0)
    {
        float3 param_2 = sky;
        float3 param_3 = ray;
        float param_4 = 0.0199999995529651641845703125;
        return withEcho(param_2, param_3, param_4, _877, offset, echoMap, echoMapSmplr);
    }
    float level0 = 1.0 - smoothstep(0.0599999986588954925537109375, 0.300000011920928955078125, abs(position.y - _877.reflectionPlane.x));
    float range = 1.0 - smoothstep(45.0, 80.0, dist);
    if ((level0 * range) <= 0.0)
    {
        float3 param_5 = sky;
        float3 param_6 = ray;
        float param_7 = 0.0199999995529651641845703125;
        return withEcho(param_5, param_6, param_7, _877, offset, echoMap, echoMapSmplr);
    }
    float3 screen = (_877.viewProjection * float4(offset, 1.0)).xyw;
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
    bool param_14 = _877.reflectionPlane.y > 1.5;
    return mix(sky, storedLight(param_13, param_14), float3(level0 * range));
}

static inline __attribute__((always_inline))
float highlight(thread const float3& n, thread const float3& v, thread const float3& l, thread const float& gloss)
{
    float sharp = exp2(2.0 + (9.0 * gloss));
    return (powr(fast::max(dot(n, fast::normalize(v + l)), 0.0), sharp) * (sharp + 8.0)) * 0.0397999994456768035888671875;
}

static inline __attribute__((always_inline))
float3 waterColor(thread const float3& v, thread const float& dist, thread const float& visible, thread const float3& depth, thread const float2& slope, thread float4& weather, constant Frame& _877, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& airLight, thread float3& position, texture2d<float> echoMap, sampler echoMapSmplr, texture2d<float> reflectionMap, sampler reflectionMapSmplr)
{
    float3 n = fast::normalize(float3(slope.x, 1.0, slope.y));
    float3 ray = reflect(-v, n);
    ray.y = abs(ray.y) + 0.02999999932944774627685546875;
    float param = fast::max(dot(n, v), 0.04500000178813934326171875);
    float edge = fresnel(param);
    float3 body = depth * (domeLight + (((sunLight * 0.449999988079071044921875) * fast::max(_877.sun[1u], 0.0)) * visible));
    float3 param_1 = fast::normalize(ray);
    float2 param_2 = slope * float2(0.0900000035762786865234375, 0.1599999964237213134765625);
    float param_3 = 1.0;
    float param_4 = dist;
    float3 image = mirror(param_1, param_2, param_3, param_4, weather, _877, veil, veilLight, offset, sunLight, domeLight, zenithLight, airLight, position, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr);
    float3 param_5 = n;
    float3 param_6 = v;
    float3 param_7 = float3(_877.sun);
    float param_8 = 0.7799999713897705078125;
    float3 glint = ((sunLight * highlight(param_5, param_6, param_7, param_8)) * visible) * 0.0599999986588954925537109375;
    return mix(body, image, float3(edge)) + glint;
}

static inline __attribute__((always_inline))
float4 rippleColor(thread const float3& v, thread const float& dist, thread const float& visible, thread float4& weather, constant Frame& _877, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& airLight, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, thread float2& uv, texture2d<float> echoMap, sampler echoMapSmplr, texture2d<float> reflectionMap, sampler reflectionMapSmplr, thread float4& tint)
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
    float2 param_4 = (waves(_877, offset, noiseMap, noiseMapSmplr) * 0.800000011920928955078125) + ((uv * slope) / float2(fast::max(radius, 0.00999999977648258209228515625)));
    float3 rgb = waterColor(param, param_1, param_2, param_3, param_4, weather, _877, veil, veilLight, offset, sunLight, domeLight, zenithLight, airLight, position, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr);
    return float4(rgb, (tint.w * fast::min(1.60000002384185791015625 * (swell.x + (0.699999988079071044921875 * swell.y)), 1.0)) * smoothstep(1.0, 0.939999997615814208984375, radius));
}

static inline __attribute__((always_inline))
uint4 lampCell(thread const int3& cell, thread const int& level0, const device Cells& _10768)
{
    return _10768.lampCells[cell.x + (64 * (cell.z + (64 * (cell.y + (16 * level0)))))];
}

static inline __attribute__((always_inline))
uint4 lampsNearby(thread float3& position, const device Cells& _10768, const device Lamps& _10795)
{
    if (((device float*)&_10795.lampGrid[0])[3u] == 0.0)
    {
        return uint4(4294967295u);
    }
    for (int i = 0; i < 2; i++)
    {
        int3 cell = int3(floor((position - _10795.lampGrid[i].xyz) / float3(((device float*)&_10795.lampGrid[i])[3u])));
        bool _10829 = all(cell >= int3(0));
        bool _10836;
        if (_10829)
        {
            _10836 = all(cell < int3(64, 16, 64));
        }
        else
        {
            _10836 = _10829;
        }
        if (_10836)
        {
            int3 param = cell;
            int param_1 = i;
            return lampCell(param, param_1, _10768);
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
float lampOpen(thread const int& i, thread const float3& n, thread float3& position, const device Lamps& _10795, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float3 ray = position - float3(_10795.lamp[i].position);
    float3 size = abs(ray);
    ray += (n * (0.02999999932944774627685546875 + (0.0199999995529651641845703125 * fast::max(size.x, fast::max(size.y, size.z)))));
    size = abs(ray);
    float3 q = float3(ray.xy, ray.z);
    float face = 4.0;
    bool _10902 = size.x > size.y;
    bool _10910;
    if (_10902)
    {
        _10910 = size.x > size.z;
    }
    else
    {
        _10910 = _10902;
    }
    if (_10910)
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
    float2 place = float2(mod(_10795.lamp[i].place, 12.0), floor(_10795.lamp[i].place / 12.0));
    float compare = 0.5 + ((0.5 * (32.5 - (32.0 / ((depth * 0.9900000095367431640625) - 0.0199999995529651641845703125)))) / 31.5);
    float2 param = uv;
    float2 _10993 = renderUV(param);
    float4 _11001 = float4((place + _10993) / float2(12.0), face, compare);
    return spvDepthCast(lampShadow).sample_compare(lampShadowSmplr, _11001.xy, uint(rint(_11001.z)), _11001.w);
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
    bool _11159 = depth < near;
    bool _11172;
    if (!_11159)
    {
        _11172 = fast::max(abs(at.x), abs(at.y)) > 0.99500000476837158203125;
    }
    else
    {
        _11172 = _11159;
    }
    if (_11172)
    {
        return 1.0;
    }
    float2 place = float2(mod(spot.picture, 2.0), floor(spot.picture / 2.0));
    float compare = (spot.range / (spot.range - near)) * (1.0 - (near / ((depth * 0.99800002574920654296875) - 0.00999999977648258209228515625)));
    float2 param = (at * 0.5) + float2(0.5);
    float2 _11208 = renderUV(param);
    float4 _11215 = float4((place + _11208) / float2(2.0), 6.0, compare);
    return spvDepthCast(lampShadow).sample_compare(lampShadowSmplr, _11215.xy, uint(rint(_11215.z)), _11215.w);
}

static inline __attribute__((always_inline))
float spotShare(thread const int& i, thread const float3& way, thread const float3& n, const device Lamps& _10795, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float3 ray = -way;
    float depth = dot(ray, float3(_10795.spots[i].axis));
    float aside = dot(ray.xz, _10795.spots[i].right);
    bool _11237 = depth <= 0.0199999995529651641845703125;
    bool _11253;
    if (!_11237)
    {
        _11253 = abs(aside) > ((depth * _10795.spots[i].slope) + _10795.spots[i].twin);
    }
    else
    {
        _11253 = _11237;
    }
    if (_11253)
    {
        return 0.0;
    }
    Spot spot;
    spot.axis = float3(_10795.spots[i].axis);
    spot.stop = _10795.spots[i].stop;
    spot.slope = _10795.spots[i].slope;
    spot.lift = _10795.spots[i].lift;
    spot.twin = _10795.spots[i].twin;
    spot.picture = _10795.spots[i].picture;
    spot.shade = _10795.spots[i].shade;
    spot.range = _10795.spots[i].range;
    spot.right = _10795.spots[i].right;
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
    float _11327;
    if (spot.shade > 0.0)
    {
        Spot param_4 = spot;
        float3 param_5 = ray;
        float3 param_6 = n;
        float3 param_7 = right;
        float3 param_8 = up;
        float _11340 = spotOpen(param_4, param_5, param_6, param_7, param_8, lampShadow, lampShadowSmplr);
        _11327 = _11340;
    }
    else
    {
        _11327 = 1.0;
    }
    float open = _11327;
    float walled = 1.0 - smoothstep(spot.stop + 0.300000011920928955078125, spot.stop + 0.60000002384185791015625, depth);
    return light * mix(walled, open, spot.shade);
}

static inline __attribute__((always_inline))
void lampPair(thread const int& a, thread int& b, thread const float3& n, thread LampRay& first, thread LampRay& second, thread float3& position, const device Lamps& _10795, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    bool paired = b != 255;
    if (!paired)
    {
        b = a;
    }
    float3 u = float3(_10795.lamp[a].position) - position;
    float3 w = float3(_10795.lamp[b].position) - position;
    float2 d2 = float2(dot(u, u), dot(w, w));
    float2 edge = d2 * float2(_10795.lamp[a].edge, _10795.lamp[b].edge);
    bool _11412;
    if (paired)
    {
        _11412 = edge.y < 1.0;
    }
    else
    {
        _11412 = paired;
    }
    bool2 valid = bool2(edge.x < 1.0, _11412);
    float2 shade = float2(_10795.lamp[a].shade, _10795.lamp[b].shade);
    bool _11430;
    if (valid.x)
    {
        _11430 = shade.x > 0.0;
    }
    else
    {
        _11430 = valid.x;
    }
    float _11431;
    if (_11430)
    {
        int param = a;
        float3 param_1 = n;
        _11431 = lampOpen(param, param_1, position, _10795, lampShadow, lampShadowSmplr);
    }
    else
    {
        _11431 = 1.0;
    }
    float left = _11431;
    bool _11449;
    if (valid.y)
    {
        _11449 = shade.y > 0.0;
    }
    else
    {
        _11449 = valid.y;
    }
    float _11450;
    if (_11449)
    {
        int param_2 = b;
        float3 param_3 = n;
        _11450 = lampOpen(param_2, param_3, position, _10795, lampShadow, lampShadowSmplr);
    }
    else
    {
        _11450 = 1.0;
    }
    float right = _11450;
    float2 inverseLength = rsqrt(fast::max(d2, float2(9.9999997473787516355514526367188e-05)));
    u *= inverseLength.x;
    w *= inverseLength.y;
    float2 falloff = float2(1.0) - (edge * edge);
    float2 energy = (falloff * falloff) / (float2(1.0) + (d2 * float2(_10795.lamp[a].core, _10795.lamp[b].core)));
    energy *= mix(float2(1.0), float2(left, right), shade);
    energy = select(float2(0.0), energy * 2.0, valid);
    bool _11509 = energy.x > 0.0;
    bool _11516;
    if (_11509)
    {
        _11516 = _10795.lamp[a].place < (-1.5);
    }
    else
    {
        _11516 = _11509;
    }
    if (_11516)
    {
        int param_4 = int((-1.5) - _10795.lamp[a].place);
        float3 param_5 = float3(_10795.lamp[a].position) - position;
        float3 param_6 = n;
        energy.x *= spotShare(param_4, param_5, param_6, _10795, lampShadow, lampShadowSmplr);
    }
    bool _11540 = energy.y > 0.0;
    bool _11547;
    if (_11540)
    {
        _11547 = _10795.lamp[b].place < (-1.5);
    }
    else
    {
        _11547 = _11540;
    }
    if (_11547)
    {
        int param_7 = int((-1.5) - _10795.lamp[b].place);
        float3 param_8 = float3(_10795.lamp[b].position) - position;
        float3 param_9 = n;
        energy.y *= spotShare(param_7, param_8, param_9, _10795, lampShadow, lampShadowSmplr);
    }
    first = LampRay{ u, float3(_10795.lamp[a].light) * energy.x };
    second = LampRay{ w, float3(_10795.lamp[b].light) * energy.y };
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
float3 lampLight(thread const float3& base, thread const float3& n, thread const float3& v, thread const float3& sheen, thread const float& film, thread const float& gloss, thread float3& position, const device Cells& _10768, const device Lamps& _10795, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    bool shiny = (film > 0.0) || any(sheen != float3(0.0));
    uint4 nearby = lampsNearby(position, _10768, _10795);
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
        lampPair(param_4, param_5, param_6, param_7, param_8, position, _10795, lampShadow, lampShadowSmplr);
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
float4 dropColor(thread const float3& v, thread const float& visible, constant Frame& _877, thread float3& sunLight, thread float3& domeLight, thread float3& position, thread float2& secondary, thread float2& uv, thread float4& tint, const device Cells& _10768, const device Lamps& _10795, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float body = 1.0 - length(float2(1.73205077648162841796875 * uv.x, (3.0 * uv.y) - 1.0));
    float glitter = fract(sin(secondary.x * 913.70001220703125) * 4375.85009765625);
    float3 light = domeLight * (0.300000011920928955078125 + (0.75 * glitter));
    light += ((sunLight * visible) * ((0.100000001490116119384765625 + ((0.550000011920928955078125 * glitter) * glitter)) + (1.5 * powr(fast::max(dot(-v, float3(_877.sun)), 0.0), 8.0))));
    float3 param = float3(0.3499999940395355224609375 + (0.5 * glitter));
    float3 param_1 = float3(0.0, 1.0, 0.0);
    float3 param_2 = v;
    float3 param_3 = float3(0.0);
    float param_4 = 0.0;
    float param_5 = 0.0;
    light += lampLight(param, param_1, param_2, param_3, param_4, param_5, position, _10768, _10795, lampShadow, lampShadowSmplr);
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
    float _1585;
    if (abs(span) < 0.00200000009499490261077880859375)
    {
        _1585 = cover;
    }
    else
    {
        _1585 = fast::clamp((light.z - light.x) / span, 0.0, 1.0);
    }
    return _1585;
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
float4 developed(thread const float3& shown, thread float& cover, thread const float3& air, constant Frame& _877)
{
    if (_877.linearTarget == 0.0)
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
float4 fountainColor(thread float4& weather, constant Frame& _877, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& airLight, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, texture2d_array<float> shadowMap, sampler shadowMapSmplr, thread float2& secondary, thread float2& uv, texture2d<float> echoMap, sampler echoMapSmplr, texture2d<float> reflectionMap, sampler reflectionMapSmplr, thread float4& tint, const device Cells& _10768, const device Lamps& _10795, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float dist = length(offset);
    float3 param = float3(0.0, 1.0, 0.0);
    float visible = sunlight(param, weather, _877, offset, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr);
    float3 v = (-offset) / float3(dist);
    float4 _13057;
    if (tint.z > 0.5)
    {
        float3 param_1 = v;
        float param_2 = dist;
        float param_3 = visible;
        _13057 = rippleColor(param_1, param_2, param_3, weather, _877, veil, veilLight, offset, sunLight, domeLight, zenithLight, airLight, noiseMap, noiseMapSmplr, position, uv, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr, tint);
    }
    else
    {
        float3 param_4 = v;
        float param_5 = visible;
        _13057 = dropColor(param_4, param_5, _877, sunLight, domeLight, position, secondary, uv, tint, _10768, _10795, lampShadow, lampShadowSmplr);
    }
    float4 water = _13057;
    if (water.w < 0.0040000001899898052215576171875)
    {
        discard_fragment();
    }
    float param_6 = dist;
    float3 _13083 = hazeAt(param_6, _877, veil, veilLight, position);
    float3 haze = _13083;
    float3 param_7 = -v;
    float3 param_8 = mix(water.xyz, airColor(param_7, weather, _877, veil, veilLight, sunLight, airLight), haze);
    float3 param_9 = display(param_8);
    float param_10 = water.w;
    float3 param_11 = airLight;
    float4 _13100 = developed(param_9, param_10, param_11, _877);
    return _13100;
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
float4 rainColor(thread float4& weather, constant Frame& _877, thread float3& offset, thread float3& domeLight, thread float3& airLight, thread float3& position, thread float2& secondary, thread float2& uv)
{
    float dist = length(offset);
    float fade = smoothstep(0.800000011920928955078125, 2.400000095367431640625, dist) * (1.0 - smoothstep(7.0, 14.0, dist));
    float density = smoothstep(secondary.y * 0.7400000095367431640625, (secondary.y * 0.7400000095367431640625) + 0.2599999904632568359375, weather.y);
    float alpha = (((1.0 - (uv.y * 0.839999973773956298828125)) * fade) * density) * (0.180000007152557373046875 + (secondary.x * 0.23999999463558197021484375));
    float2 param = position.xz;
    float param_1 = _877.time;
    float param_2 = gustPhase(param, param_1);
    float param_3 = _877.time;
    alpha *= (1.0 + (_877.storm.w * ((1.7000000476837158203125 * gust(param_2, param_3)) - 0.60000002384185791015625)));
    float3 param_4 = (domeLight * 1.5) + float3(0.0199999995529651641845703125);
    float3 param_5 = display(param_4);
    float param_6 = alpha;
    float3 param_7 = airLight;
    float4 _10234 = developed(param_5, param_6, param_7, _877);
    return _10234;
}

static inline __attribute__((always_inline))
float4 sprayColor(constant Frame& _877, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& position, thread float2& uv, thread float4& tint)
{
    float away = length((uv - float2(0.0, 0.36000001430511474609375)) * float2(1.0, 1.35000002384185791015625));
    float puff = 1.0 - smoothstep(0.0199999995529651641845703125, 0.4199999868869781494140625, away);
    float3 light = (domeLight * 1.0499999523162841796875) + (sunLight * 0.20000000298023223876953125);
    float param = length(offset);
    float3 _10428 = hazeAt(param, _877, veil, veilLight, position);
    float haze = _10428.y;
    float3 param_1 = mix(light, airLight, float3(haze));
    float3 param_2 = display(param_1);
    float param_3 = tint.w * puff;
    float3 param_4 = airLight;
    float4 _10445 = developed(param_2, param_3, param_4, _877);
    return _10445;
}

static inline __attribute__((always_inline))
float2 seaState(constant Frame& _877)
{
    float swell = ((0.3300000131130218505859375 + (0.20000000298023223876953125 * _877.weatherHere.x)) + (0.319999992847442626953125 * _877.weatherHere.y)) + (0.1500000059604644775390625 * _877.weatherHere.w);
    float wind = (0.12999999523162841796875 + ((0.3400000035762786865234375 * _877.weatherHere.x) * (1.0 - (0.64999997615814208984375 * _877.weatherHere.z)))) + (0.63999998569488525390625 * _877.weatherHere.y);
    return fast::clamp(float2(swell, wind), float2(0.0), float2(1.0));
}

static inline __attribute__((always_inline))
float openShare(thread const float& offshore)
{
    return mix(0.100000001490116119384765625, 1.0, smoothstep(35.0, 170.0, offshore)) * smoothstep(1.0, 26.0, offshore);
}

static inline __attribute__((always_inline))
float3 openWaves(thread const float2& p, thread const float2& state, thread const float& pixel, constant Frame& _877)
{
    float3 sum = float3(0.0);
    for (int i = 0; i < 5; i++)
    {
        float4 wave = _9326[i];
        float height = dot(_9339[i], state) * (1.0 - smoothstep(0.699999988079071044921875, 2.2000000476837158203125, wave.z * pixel));
        float phase = (wave.z * dot(wave.xy, p)) - (wave.w * _877.time);
        float peak = (0.89999997615814208984375 * height) * wave.z;
        sum.x += (height * (cos(phase) + (peak * cos(2.0 * phase))));
        float3 _9405 = sum;
        float2 _9407 = _9405.yz - (wave.xy * ((height * wave.z) * (sin(phase) + ((2.0 * peak) * sin(2.0 * phase)))));
        sum.y = _9407.x;
        sum.z = _9407.y;
    }
    return sum;
}

static inline __attribute__((always_inline))
float surfPower(thread const float& swell, thread const float& exposure)
{
    return mix(0.0199999995529651641845703125, 1.2999999523162841796875, swell) * exposure;
}

static inline __attribute__((always_inline))
float surfCycle(thread const float2& p, thread const float& offshore, constant Frame& _877)
{
    float bend = (0.300000011920928955078125 * sin((0.01750000007450580596923828125 * p.x) + (1.2999999523162841796875 * sin(0.01200000010430812835693359375 * p.y)))) + (0.23999999463558197021484375 * sin((0.0243999995291233062744140625 * p.y) - (0.010300000198185443878173828125 * p.x)));
    return ((_877.time / 7.400000095367431640625) + ((2.4100000858306884765625 * (sqrt(offshore + 2.0) - 1.414000034332275390625)) / 7.400000095367431640625)) + bend;
}

static inline __attribute__((always_inline))
float surfStrength(thread const float& number)
{
    return 0.63999998569488525390625 + ((0.36000001430511474609375 * sin(2.400000095367431640625 * number)) * sin((0.769999980926513671875 * number) + 1.0));
}

static inline __attribute__((always_inline))
Surf shoreWave(thread const float2& p, thread const float& offshore, thread const float& power, constant Frame& _877)
{
    float2 param = p;
    float param_1 = offshore;
    float cycle = surfCycle(param, param_1, _877);
    float number = floor(cycle);
    float phase = cycle - number;
    float along = 0.7799999713897705078125 + (0.2199999988079071044921875 * sin(dot(p, float2(0.041000001132488250732421875, 0.032999999821186065673828125)) + (1.89999997615814208984375 * number)));
    float swell = (power * (1.0 + (0.3499999940395355224609375 * exp((-0.039999999105930328369140625) * offshore)))) * (1.0 - smoothstep(90.0, 205.0, offshore));
    float param_2 = number;
    float wanted = (swell * surfStrength(param_2)) * along;
    float limit = (0.0599999986588954925537109375 * offshore) + 0.0500000007450580596923828125;
    float height = (wanted * limit) / sqrt(sqrt((((wanted * wanted) * wanted) * wanted) + (((limit * limit) * limit) * limit)));
    float mean = ((0.5 * swell) * limit) / sqrt(((0.25 * swell) * swell) + (limit * limit));
    float front = mix(0.189999997615814208984375, 0.439999997615814208984375, smoothstep(8.0, 70.0, offshore));
    float _9604;
    if (phase < front)
    {
        _9604 = phase / front;
    }
    else
    {
        _9604 = (1.0 - phase) / (1.0 - front);
    }
    float u = _9604;
    float rise = (u * u) * (3.0 - (2.0 * u));
    float steep = (6.0 * u) * (1.0 - u);
    float _9634;
    if (phase < front)
    {
        _9634 = 1.0 / front;
    }
    else
    {
        _9634 = (-1.0) / (1.0 - front);
    }
    steep *= _9634;
    float slope = (((((-2.0) * height) * rise) * steep) * 1.20500004291534423828125) / (7.400000095367431640625 * sqrt(offshore + 2.0));
    return Surf{ ((height * rise) * rise) - (0.300000011920928955078125 * mean), slope, smoothstep(0.800000011920928955078125, 1.25, wanted / limit), phase, front };
}

static inline __attribute__((always_inline))
float2 along(thread const Face& face, thread const float3& p)
{
    return float2(dot(p, face.side), dot(p, face.up));
}

static inline __attribute__((always_inline))
float4 noiseOn(thread const Face& face, thread const float& scale, constant Frame& _877, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    Face param = face;
    float3 param_1 = offset;
    Face param_2 = face;
    float3 param_3 = float3(_877.origin);
    float2 param_4 = along(param, param_1);
    float2 param_5 = along(param_2, param_3);
    float param_6 = scale;
    float2 uv = tiled(param_4, param_5, param_6);
    Face param_7 = face;
    float3 param_8 = stepX;
    Face param_9 = face;
    float3 param_10 = stepY;
    return noiseMap.sample(noiseMapSmplr, uv, gradient2d(along(param_7, param_8) * scale, along(param_9, param_10) * scale));
}

static inline __attribute__((always_inline))
int groundLayer(thread const float3& color, thread const float& steep, thread const float& uneven)
{
    float green = (color.y - fast::max(color.x, color.z)) + (0.0500000007450580596923828125 * uneven);
    float light = dot(color, float3(0.300000011920928955078125, 0.60000002384185791015625, 0.100000001490116119384765625));
    float warm = (color.x - color.z) + (0.07999999821186065673828125 * uneven);
    if (steep > (0.5 + uneven))
    {
        return 4;
    }
    if (green > 0.0500000007450580596923828125)
    {
        return int((light + (0.20000000298023223876953125 * uneven)) < 0.38999998569488525390625);
    }
    if (warm < 0.14000000059604644775390625)
    {
        return (uneven > (-0.039999999105930328369140625)) ? 2 : 4;
    }
    return (warm < 0.319999992847442626953125) ? 3 : 1;
}

static inline __attribute__((always_inline))
float2 sunk(thread const int& layer, thread const Face& face, thread const float3& at, thread const float2& dx, thread const float2& dy, constant Frame& _877, thread float3& offset, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr)
{
    float deep = (_877.relief * _2677[layer]) * (1.0 - smoothstep(6.0, 12.0, length(offset)));
    if (deep <= 0.0)
    {
        return float2(0.0);
    }
    float3 view = fast::normalize(offset);
    float3 front = cross(face.side, face.up);
    deep *= smoothstep(0.800000011920928955078125, 0.949999988079071044921875, abs(dot(front, fast::normalize(cross(stepX, stepY)))));
    float facing = fast::max(abs(dot(view, front)), 0.119999997317790985107421875);
    Face param = face;
    float3 param_1 = view;
    float2 reach = ((along(param, param_1) * deep) / float2(facing)) * _2736[layer];
    float mip = (0.5 * log2(fast::max(length(dx) * length(dy), 9.9999999600419720025001879548654e-13))) + log2(float(int3(materialMap.get_width(), materialMap.get_height(), materialMap.get_array_size()).x));
    float stride = 1.0 / mix(26.0, 9.0, facing);
    float depth = 0.0;
    float above = 1.0 - materialMap.sample(materialMapSmplr, at.xy, uint(rint(at.z)), level(mip)).w;
    float last = above;
    while ((depth < 1.0) && (above > 0.0))
    {
        depth += stride;
        last = above;
        float3 _2803 = at + float3(reach * depth, 0.0);
        above = (1.0 - depth) - materialMap.sample(materialMapSmplr, _2803.xy, uint(rint(_2803.z)), level(mip)).w;
    }
    return reach * (depth - ((stride * above) / fast::min(above - last, -9.9999997473787516355514526367188e-05)));
}

static inline __attribute__((always_inline))
Grain material(thread const int& layer, thread const Face& face, thread const float2& shift, constant Frame& _877, thread float3& offset, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr)
{
    float scale = _2736[layer];
    Face param = face;
    float3 param_1 = offset;
    Face param_2 = face;
    float3 param_3 = float3(_877.origin);
    float2 param_4 = along(param, param_1);
    float2 param_5 = along(param_2, param_3);
    float param_6 = scale;
    float3 at = float3(tiled(param_4, param_5, param_6) + shift, float(layer));
    Face param_7 = face;
    float3 param_8 = stepX;
    float2 dx = along(param_7, param_8) * (1.39999997615814208984375 * scale);
    Face param_9 = face;
    float3 param_10 = stepY;
    float2 dy = along(param_9, param_10) * (1.39999997615814208984375 * scale);
    int param_11 = layer;
    Face param_12 = face;
    float3 param_13 = at;
    float2 param_14 = dx;
    float2 param_15 = dy;
    float3 _2882 = at;
    float2 _2884 = _2882.xy + sunk(param_11, param_12, param_13, param_14, param_15, _877, offset, stepX, stepY, materialMap, materialMapSmplr);
    at.x = _2884.x;
    at.y = _2884.y;
    float4 texel = materialMap.sample(materialMapSmplr, at.xy, uint(rint(at.z)), gradient2d(dx, dy));
    float4 shape = reliefMap.sample(reliefMapSmplr, at.xy, uint(rint(at.z)), gradient2d(dx, dy));
    float3 _2906 = float3(0.5, 0.5, float(layer));
    float3 mean = materialMap.sample(materialMapSmplr, _2906.xy, uint(rint(_2906.z)), level(16.0)).xyz;
    return Grain{ sqrt(texel.xyz / fast::max(mean, float3(0.00999999977648258209228515625))), (shape.xy * 2.0) - float2(1.0039999485015869140625), texel.w, 1.0 - shape.z, shape.w };
}

static inline __attribute__((always_inline))
float3 tilt(thread const float3& n, thread const Face& face, thread const float2& slope)
{
    return fast::normalize((n + (face.side * slope.x)) + (face.up * slope.y));
}

static inline __attribute__((always_inline))
void apply(thread const Grain& grain_1, thread const Face& face, thread float3& color, thread Finish& finish)
{
    color *= grain_1.tone;
    float3 param = finish.normal;
    Face param_1 = face;
    float2 param_2 = grain_1.slope;
    finish = Finish{ tilt(param, param_1, param_2), grain_1.gloss, grain_1.open };
}

static inline __attribute__((always_inline))
void openGround(thread const float& dist, thread float3& color, thread Finish& finish, constant Frame& _877, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr)
{
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = 0.00669999979436397552490234375;
    float4 broad = noiseOn(param, param_1, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_2 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_3 = 0.041000001132488250732421875;
    float4 patches = noiseOn(param_2, param_3, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    float green = smoothstep(0.00999999977648258209228515625, 0.0900000035762786865234375, color.y - fast::max(color.x, color.z));
    float steep = 1.0 - smoothstep(0.660000026226043701171875, 0.86000001430511474609375, finish.normal.y);
    float3 param_4 = color;
    float param_5 = steep;
    float param_6 = patches.w - 0.5;
    int layer = groundLayer(param_4, param_5, param_6);
    float dry = smoothstep(0.4199999868869781494140625, 0.660000026226043701171875, (0.550000011920928955078125 * broad.x) + (0.449999988079071044921875 * patches.x));
    bool _4220 = color.x > color.y;
    bool _4226;
    if (_4220)
    {
        _4226 = color.z < 0.449999988079071044921875;
    }
    else
    {
        _4226 = _4220;
    }
    if (_4226)
    {
        float row = dot(offset.xz, float2(3.4300000667572021484375, -0.64999997615814208984375)) + mod(dot(float2(_877.origin[0], _877.origin[2]), float2(3.4300000667572021484375, -0.64999997615814208984375)), 6.283185482025146484375);
        float fade = 1.0 - smoothstep(40.0, 115.0, dist);
        color *= (1.0 + ((0.12999999523162841796875 * sin(row)) * fade));
        finish.normal = fast::normalize(finish.normal + ((float3(0.17000000178813934326171875, 0.0, -0.02999999932944774627685546875) * cos(row)) * fade));
    }
    color *= mix(float3(1.0), mix(float3(0.930000007152557373046875, 0.930000007152557373046875, 0.89999997615814208984375), float3(1.10000002384185791015625, 1.019999980926513671875, 0.86000001430511474609375), float3(dry)), float3(green));
    color *= ((1.0 + (0.2599999904632568359375 * (broad.w - 0.5))) + (0.20000000298023223876953125 * (patches.w - 0.5)));
    int param_7 = layer;
    Face param_8 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float2 param_9 = float2(0.0);
    Grain param_10 = material(param_7, param_8, param_9, _877, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
    Face param_11 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float3 param_12 = color;
    Finish param_13 = finish;
    apply(param_10, param_11, param_12, param_13);
    color = param_12;
    finish = param_13;
    finish.gloss *= (1.0 - green);
}

static inline __attribute__((always_inline))
float3 ambientLight(thread const float3& n, thread const float& open, constant Frame& _877, thread float3& sunLight, thread float3& domeLight, thread float3& airLight)
{
    float3 ground_1 = float3(0.23000000417232513427734375, 0.20000000298023223876953125, 0.1599999964237213134765625) * (domeLight + ((sunLight * 0.550000011920928955078125) * fast::max(_877.sun[1u], 0.0)));
    float3 outside = mix(ground_1, domeLight, float3(0.5 + (0.5 * n.y)));
    float2 side = fast::normalize(float2(_877.sun[0], _877.sun[2]) + float2(9.9999997473787516355514526367188e-05));
    outside += (((sunLight * 0.0599999986588954925537109375) + (airLight * 0.07999999821186065673828125)) * fast::max(dot(n.xz, side), 0.0));
    float3 indoor = (((domeLight * 0.4600000083446502685546875) - (flashLight(_877) * 0.4000000059604644775390625)) + (sunLight * 0.0949999988079071044921875)) * (0.86000001430511474609375 + (0.14000000059604644775390625 * n.y));
    return mix(indoor, outside, float3(open));
}

static inline __attribute__((always_inline))
float3 linear(thread const float3& color)
{
    return color * ((color * ((color * 0.305306017398834228515625) + float3(0.6821711063385009765625))) + float3(0.01252287812530994415283203125));
}

static inline __attribute__((always_inline))
float3 seaBed(thread const float& dist, thread const float& depth, thread const float& visible, constant Frame& _877, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr)
{
    float3 sand = float3(0.834999978542327880859375, 0.7730000019073486328125, 0.596000015735626220703125);
    float3 up = float3(0.0, 1.0, 0.0);
    Finish finish = Finish{ up, 0.0, 1.0 };
    float param = dist;
    float3 param_1 = sand;
    Finish param_2 = finish;
    openGround(param, param_1, param_2, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
    sand = param_1;
    finish = param_2;
    float2 drift = float2(0.0130000002682209014892578125, 0.0089999996125698089599609375) * _877.time;
    float param_3 = 0.10999999940395355224609375;
    float param_4 = 0.12999999523162841796875;
    float net = abs((noiseMap.sample(noiseMapSmplr, (ground(param_3, _877, offset) + drift)).x + noiseMap.sample(noiseMapSmplr, (ground(param_4, _877, offset) - drift)).x) - 1.0);
    float caustic = (exp2((-22.0) * net) * smoothstep(0.07999999821186065673828125, 0.5, depth)) * exp2((-0.60000002384185791015625) * depth);
    float3 param_5 = up;
    float param_6 = 1.0;
    float3 light = ambientLight(param_5, param_6, _877, sunLight, domeLight, airLight) + (((sunLight * visible) * fast::max(_877.sun[1u], 0.0)) * (0.920000016689300537109375 + (1.10000002384185791015625 * caustic)));
    float3 param_7 = fast::max(sand, float3(0.0));
    return (linear(param_7) * 0.4199999868869781494140625) * light;
}

static inline __attribute__((always_inline))
float wetFresnel(thread const float& facing)
{
    return 0.0500000007450580596923828125 + (0.949999988079071044921875 * powr(1.0 - fast::clamp(facing, 0.0, 1.0), 3.599999904632568359375));
}

static inline __attribute__((always_inline))
float surfApron(thread const float2& p, constant Frame& _877)
{
    float2 param = p;
    float param_1 = 0.0;
    return 0.100000001490116119384765625 + (0.5 * exp2((-3.0) * fract(surfCycle(param, param_1, _877))));
}

static inline __attribute__((always_inline))
float2 foamDrift(constant Frame& _877)
{
    return float2(sin(0.310000002384185791015625 * _877.time), cos(0.23000000417232513427734375 * _877.time)) * 0.02999999932944774627685546875;
}

static inline __attribute__((always_inline))
float lace(thread const float& cover, thread const float2& drift, constant Frame& _877, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float param = 0.17000000178813934326171875;
    float broad = abs((2.0 * noiseMap.sample(noiseMapSmplr, (ground(param, _877, offset) + drift)).x) - 1.0);
    float param_1 = 0.2899999916553497314453125;
    float fine = abs((2.0 * noiseMap.sample(noiseMapSmplr, (ground(param_1, _877, offset) - (drift * 0.699999988079071044921875))).w) - 1.0);
    float web = (0.550000011920928955078125 * broad) + (0.449999988079071044921875 * fine);
    return smoothstep(0.0, 0.25, cover) * (1.0 - smoothstep(0.4199999868869781494140625 * cover, (0.4199999868869781494140625 * cover) + 0.12999999523162841796875, web));
}

static inline __attribute__((always_inline))
float seaFoam(thread const Surf& surf, thread const float3& open, thread const float2& state, thread const float& offshore, thread const float& exposure, constant Frame& _877, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, thread float3& stepX, thread float3& stepY)
{
    float since = surf.phase - surf.front;
    float _12293;
    if (since < 0.0)
    {
        _12293 = smoothstep(0.300000011920928955078125, 0.75, surf.phase / surf.front);
    }
    else
    {
        _12293 = (0.62000000476837158203125 * exp2((-22.0) * since)) + (0.37999999523162841796875 * exp2((-3.0) * since));
    }
    float roller = _12293;
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = 0.046999998390674591064453125;
    float ragged = 0.699999988079071044921875 + (0.89999997615814208984375 * (noiseOn(param, param_1, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY).w - 0.3499999940395355224609375));
    float trail = (((0.949999988079071044921875 * surf.broken) * roller) * ragged) * smoothstep(0.0, 5.0, offshore);
    Face param_2 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_3 = 0.05200000107288360595703125;
    Face param_4 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_5 = 0.007100000046193599700927734375;
    float patches = (noiseOn(param_2, param_3, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY).w - 0.5) + (0.800000011920928955078125 * (noiseOn(param_4, param_5, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY).x - 0.5));
    float cap = (smoothstep(0.62000000476837158203125, 1.5499999523162841796875, open.x + (2.2000000476837158203125 * patches)) * smoothstep(0.3499999940395355224609375, 0.89999997615814208984375, state.y)) * exposure;
    float2 param_6 = position.xz;
    float apron = surfApron(param_6, _877) * exp2((-0.2199999988079071044921875) * offshore);
    float param_7 = fast::clamp(fast::max(trail, fast::max(0.62000000476837158203125 * cap, apron)), 0.0, 1.0);
    float2 param_8 = foamDrift(_877);
    return lace(param_7, param_8, _877, offset, noiseMap, noiseMapSmplr) * smoothstep(0.0500000007450580596923828125, 0.25, exposure);
}

static inline __attribute__((always_inline))
float3 spume(thread const float& cover, constant Frame& _877, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float param = 0.20999999344348907470703125;
    float param_1 = 0.5299999713897705078125;
    float piles = (0.60000002384185791015625 * noiseMap.sample(noiseMapSmplr, (ground(param, _877, offset) + foamDrift(_877))).w) + (0.4000000059604644775390625 * noiseMap.sample(noiseMapSmplr, ground(param_1, _877, offset)).x);
    return (float3(0.800000011920928955078125, 0.829999983310699462890625, 0.829999983310699462890625) * mix(0.7200000286102294921875, 1.0, smoothstep(0.300000011920928955078125, 0.62000000476837158203125, piles))) * mix(0.86000001430511474609375, 1.0, cover);
}

static inline __attribute__((always_inline))
float3 seaColor(thread const float3& v, thread const float& dist, thread float4& weather, constant Frame& _877, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& airLight, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, texture2d_array<float> shadowMap, sampler shadowMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr, thread float2& uv, texture2d<float> echoMap, sampler echoMapSmplr, texture2d<float> reflectionMap, sampler reflectionMapSmplr, thread float4& tint, const device Cells& _10768, const device Lamps& _10795, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float2 inland = (tint.xy * 2.0) - float2(1.0);
    float2 state = seaState(_877);
    float exposure = tint.z;
    float offshore = fast::max(-uv.x, 0.0);
    float depth = fast::max(position.y - uv.y, 0.0);
    float pixel = fast::max(length(stepX.xz), length(stepY.xz));
    float param = offshore;
    float share = exposure * openShare(param);
    float2 param_1 = position.xz;
    float2 param_2 = state;
    float param_3 = pixel;
    float3 open = openWaves(param_1, param_2, param_3, _877);
    float param_4 = state.x;
    float param_5 = exposure;
    float2 param_6 = position.xz;
    float param_7 = offshore;
    float param_8 = surfPower(param_4, param_5);
    Surf surf = shoreWave(param_6, param_7, param_8, _877);
    float shown = 1.0 - smoothstep(4.0, 14.0, pixel);
    float2 chop = ((waves(_877, offset, noiseMap, noiseMapSmplr) * mix(0.300000011920928955078125, 1.35000002384185791015625, state.y)) * mix(0.449999988079071044921875, 1.0, exposure)) * smoothstep(0.0, 0.60000002384185791015625, depth);
    float2 slope = ((open.yz * share) + ((inland * surf.slope) * shown)) + chop;
    float3 n = fast::normalize(float3(-slope.x, 1.0, -slope.y));
    float3 up = float3(0.0, 1.0, 0.0);
    float3 param_9 = up;
    float visible = sunlight(param_9, weather, _877, offset, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr);
    float facing = fast::max(dot(n, v), 0.04500000178813934326171875 + (0.12999999523162841796875 * state.y));
    float3 day = domeLight + (((sunLight * 0.449999988079071044921875) * fast::max(_877.sun[1u], 0.0)) * visible);
    float3 tone = mix(float3(0.01200000010430812835693359375, 0.07500000298023223876953125, 0.0949999988079071044921875), float3(0.02999999932944774627685546875, 0.070000000298023223876953125, 0.07500000298023223876953125), float3(state.y));
    tone = mix(float3(0.039999999105930328369140625, 0.1500000059604644775390625, 0.13500000536441802978515625), tone, float3(smoothstep(4.0, 90.0, offshore)));
    float crest = fast::max((share * open.x) + surf.height, 0.0);
    tone += ((float3(0.00999999977648258209228515625, 0.085000000894069671630859375, 0.070000000298023223876953125) * crest) * (0.4000000059604644775390625 + powr(fast::max(dot(-v, float3(_877.sun)), 0.0), 3.0)));
    float3 through = exp(float3(1.14999997615814208984375, 0.4000000059604644775390625, 0.4199999868869781494140625) * ((-1.7000000476837158203125) * depth));
    float3 body = tone * day;
    if (through.y > 0.0199999995529651641845703125)
    {
        float param_10 = dist;
        float param_11 = depth;
        float param_12 = visible;
        body = mix(body, seaBed(param_10, param_11, param_12, _877, offset, sunLight, domeLight, airLight, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr), through);
    }
    float3 ray = reflect(-v, n);
    ray.y = abs(ray.y) + 0.02999999932944774627685546875;
    float3 param_13 = fast::normalize(ray);
    float2 param_14 = chop * float2(0.0900000035762786865234375, 0.1599999964237213134765625);
    float param_15 = 1.0;
    float param_16 = dist;
    float3 image = mirror(param_13, param_14, param_15, param_16, weather, _877, veil, veilLight, offset, sunLight, domeLight, zenithLight, airLight, position, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr);
    image *= (1.0 + ((0.800000011920928955078125 * weather.x) * (fast::min(ray.y, 0.800000011920928955078125) - 0.300000011920928955078125)));
    float param_17 = facing;
    float param_18 = facing;
    float3 rgb = mix(body, image, float3(mix(0.920000016689300537109375 * wetFresnel(param_17), fresnel(param_18), smoothstep(0.0, 0.25, depth))));
    Surf param_19 = surf;
    float3 param_20 = open;
    float2 param_21 = state;
    float param_22 = offshore;
    float param_23 = exposure;
    float foam = seaFoam(param_19, param_20, param_21, param_22, param_23, _877, offset, noiseMap, noiseMapSmplr, position, stepX, stepY);
    float param_24 = foam;
    float3 param_25 = up;
    float param_26 = 1.0;
    rgb = mix(rgb, spume(param_24, _877, offset, noiseMap, noiseMapSmplr) * (ambientLight(param_25, param_26, _877, sunLight, domeLight, airLight) + (((sunLight * 0.89999997615814208984375) * visible) * fast::max(dot(n, float3(_877.sun)), 0.0))), float3(0.930000007152557373046875 * foam));
    float3 param_27 = n;
    float3 param_28 = v;
    float3 param_29 = float3(_877.sun);
    float param_30 = 0.7799999713897705078125;
    rgb += ((((sunLight * highlight(param_27, param_28, param_29, param_30)) * visible) * 0.0599999986588954925537109375) * (1.0 - foam));
    if ((_877.skySun.w > 0.0) && (dist < 120.0))
    {
        float3 param_31 = float3(0.800000011920928955078125, 0.829999983310699462890625, 0.829999983310699462890625) * foam;
        float3 param_32 = n;
        float3 param_33 = v;
        float3 param_34 = float3(0.0);
        float param_35 = 1.0 - foam;
        float param_36 = 0.800000011920928955078125;
        rgb += lampLight(param_31, param_32, param_33, param_34, param_35, param_36, position, _10768, _10795, lampShadow, lampShadowSmplr);
    }
    return rgb;
}

static inline __attribute__((always_inline))
float4 collected(thread const float3& light, thread const float3& soft, constant Frame& _877)
{
    float3 param = soft;
    float3 param_1 = light;
    float share = fast::clamp(luma(param) / fast::max(luma(param_1), 9.9999997473787516355514526367188e-05), 0.0, 1.0);
    float3 param_2 = light;
    return float4(exposed(param_2, _877), (_877.linearTarget > 0.0) ? share : 1.0);
}

static inline __attribute__((always_inline))
void slabs(thread float2& grid, thread const float& near, thread const float& pixel, thread float3& color, thread Finish& finish, constant Frame& _877, thread float3& offset, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr)
{
    grid.x += (floor(grid.y) * 0.5);
    float2 edge = abs(fract(grid) - float2(0.5));
    float joint = smoothstep(0.48500001430511474609375 - pixel, 0.4900000095367431640625 + pixel, fast::max(edge.x, edge.y));
    float2 param = floor(grid);
    float2 param_1 = floor(grid) + float2(31.700000762939453125);
    float2 tone = float2(grain(param), grain(param_1)) - float2(0.5);
    int param_2 = 6;
    Face param_3 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float2 param_4 = tone;
    Grain param_5 = material(param_2, param_3, param_4, _877, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
    Face param_6 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float3 param_7 = color;
    Finish param_8 = finish;
    apply(param_5, param_6, param_7, param_8);
    color = param_7;
    finish = param_8;
    finish.normal = fast::normalize(finish.normal + ((float3(tone.x, 0.0, tone.y) * near) * 0.02199999988079071044921875));
    color *= (1.0 + (near * ((0.1500000059604644775390625 * tone.x) - (0.3400000035762786865234375 * joint))));
}

static inline __attribute__((always_inline))
void repair(thread const float& near, thread float3& color, constant Frame& _877, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, thread float3& stepX, thread float3& stepY)
{
    float2 blocks = position.xz * float2(0.2599999904632568359375, 0.3300000131130218505859375);
    float2 key = floor(blocks);
    float2 param = key + float2(451.20001220703125);
    float choice = grain(param);
    float2 param_1 = key;
    float2 param_2 = key + float2(53.0);
    float2 width = float2(0.085000000894069671630859375, 0.12999999523162841796875) + (float2(grain(param_1), grain(param_2)) * 0.300000011920928955078125);
    float2 edge = abs(fract(blocks) - float2(0.5)) - width;
    Face param_3 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_4 = 0.430000007152557373046875;
    float cut = fast::max(edge.x, edge.y) + (0.083999998867511749267578125 * (noiseOn(param_3, param_4, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY).w - 0.5));
    float pixel = 0.004999999888241291046142578125 + (0.23000000417232513427734375 * (length(stepX.xz) + length(stepY.xz)));
    float sealed = 1.0 - smoothstep(-pixel, pixel, cut);
    float seam = 1.0 - smoothstep(0.0, 0.00999999977648258209228515625 + pixel, abs(cut));
    color *= (1.0 - ((near * step(0.9179999828338623046875, choice)) * ((0.180000007152557373046875 * sealed) + (0.20999999344348907470703125 * seam))));
}

static inline __attribute__((always_inline))
void asphalt(thread const float& wheel, thread const float& near, thread float3& color, thread Finish& finish, constant Frame& _877, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr)
{
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = 0.02300000004470348358154296875;
    float4 patches = noiseOn(param, param_1, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_2 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_3 = 0.14699999988079071044921875;
    float mottling = noiseOn(param_2, param_3, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY).x - 0.5;
    color = mix(color, float3(dot(color, float3(0.333000004291534423828125))), float3(0.5)) * float3(0.959999978542327880859375, 0.949999988079071044921875, 0.930000007152557373046875);
    color *= (((1.0 + (0.3499999940395355224609375 * (patches.w - 0.5))) + ((near * 0.23999999463558197021484375) * mottling)) + (0.04500000178813934326171875 * wheel));
    float param_4 = near;
    float3 param_5 = color;
    repair(param_4, param_5, _877, offset, noiseMap, noiseMapSmplr, position, stepX, stepY);
    color = param_5;
    int param_6 = 5;
    Face param_7 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float2 param_8 = float2(0.0);
    Grain param_9 = material(param_6, param_7, param_8, _877, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
    Face param_10 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float3 param_11 = color;
    Finish param_12 = finish;
    apply(param_9, param_10, param_11, param_12);
    color = param_11;
    finish = param_12;
    finish.gloss += ((0.02700000070035457611083984375 * wheel) + (0.039999999105930328369140625 * (patches.x - 0.5)));
}

static inline __attribute__((always_inline))
float stripe(thread const float& from, thread const float& halfWidth, thread const float& pixel)
{
    return 1.0 - smoothstep(halfWidth - pixel, halfWidth + pixel, abs(from));
}

static inline __attribute__((always_inline))
void landscape(thread const float& dist, thread float3& color, thread Finish& finish, thread float& paving, constant Frame& _877, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr, thread float2& secondary, thread float2& uv)
{
    float near = 1.0 - smoothstep(26.0, 90.0, dist);
    float pixel = fast::clamp(0.64999997615814208984375 * length(fwidth(offset.xz)), 0.008000000379979610443115234375, 1.39999997615814208984375);
    float verge = uv.x;
    float style = secondary.y;
    float station = secondary.x;
    float track = abs(uv.y);
    float road = smoothstep(-1.85000002384185791015625, -1.230000019073486328125, style);
    float cover = (1.0 - smoothstep(-pixel, pixel, verge)) * road;
    bool city = style < (-0.5);
    Finish flatFinish = finish;
    paving = cover;
    if (cover < 1.0)
    {
        bool _4597 = color.x > 0.689999997615814208984375;
        bool _4603;
        if (_4597)
        {
            _4603 = color.y > 0.62000000476837158203125;
        }
        else
        {
            _4603 = _4597;
        }
        bool _4610;
        if (_4603)
        {
            _4610 = color.z > 0.63999998569488525390625;
        }
        else
        {
            _4610 = _4603;
        }
        bool town = _4610;
        if (town)
        {
            Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
            float param_1 = 0.046999998390674591064453125;
            color *= (1.0 + (0.20000000298023223876953125 * (noiseOn(param, param_1, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY).x - 0.5)));
            float2 param_2 = position.xz * float2(1.0, 1.60000002384185791015625);
            float param_3 = near;
            float param_4 = pixel;
            float3 param_5 = color;
            Finish param_6 = finish;
            slabs(param_2, param_3, param_4, param_5, param_6, _877, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
            color = param_5;
            finish = param_6;
            paving = 1.0;
        }
        else
        {
            float param_7 = dist;
            float3 param_8 = color;
            Finish param_9 = finish;
            openGround(param_7, param_8, param_9, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
            color = param_8;
            finish = param_9;
        }
        if (verge > 2.400000095367431640625)
        {
            return;
        }
        float shoulder;
        float3 dirt;
        if (city)
        {
            shoulder = 1.0 - smoothstep(0.119999997317790985107421875 - pixel, 0.119999997317790985107421875 + pixel, verge);
            dirt = float3(0.810000002384185791015625, 0.790000021457672119140625, 0.709999978542327880859375);
        }
        else
        {
            int param_10 = 2;
            Face param_11 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
            float2 param_12 = float2(0.0);
            Grain stones = material(param_10, param_11, param_12, _877, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
            shoulder = 1.0 - smoothstep(0.3499999940395355224609375, 1.4500000476837158203125, verge + ((1.10000002384185791015625 * near) * (0.449999988079071044921875 - stones.height)));
            dirt = float3(0.569999992847442626953125, 0.4900000095367431640625, 0.36000001430511474609375) * stones.tone;
            float3 param_13 = flatFinish.normal;
            Face param_14 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
            float2 param_15 = stones.slope;
            finish.normal = mix(finish.normal, tilt(param_13, param_14, param_15), float3(shoulder));
        }
        color = mix(color, dirt, float3(shoulder * mix(0.86000001430511474609375, 1.0, road)));
    }
    if (cover <= 0.0)
    {
        return;
    }
    float wheel = 1.0 - smoothstep(0.119999997317790985107421875, 0.449999988079071044921875, abs(abs(track - 1.9500000476837158203125) - 0.7400000095367431640625));
    float3 deck = float3(0.3449999988079071044921875, 0.3549999892711639404296875, 0.3650000095367431640625);
    float param_16 = wheel;
    float param_17 = near;
    float3 param_18 = deck;
    Finish param_19 = flatFinish;
    asphalt(param_16, param_17, param_18, param_19, _877, offset, noiseMap, noiseMapSmplr, position, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
    deck = param_18;
    flatFinish = param_19;
    float param_20 = verge + 0.319999992847442626953125;
    float param_21 = 0.071000002324581146240234375;
    float param_22 = pixel;
    float line = stripe(param_20, param_21, param_22);
    float param_23 = mod(station + 0.20000000298023223876953125, 8.0) - 4.0;
    float param_24 = 1.64999997615814208984375;
    float param_25 = fast::min(pixel, 0.4199999868869781494140625);
    float dash = stripe(param_23, param_24, param_25);
    float interior = smoothstep(1.67999994754791259765625, 3.03999996185302734375, -verge);
    float seam = fwidth(station) / fast::max(0.00999999977648258209228515625, length(fwidth(offset.xz)));
    float param_26 = track;
    float param_27 = 0.0810000002384185791015625;
    float param_28 = pixel;
    float centre = ((stripe(param_26, param_27, param_28) * dash) * interior) * (1.0 - smoothstep(2.0, 5.0, seam));
    float marking = fast::max(centre, line * (city ? 0.2199999988079071044921875 : 0.87999999523162841796875)) * (1.0 - smoothstep(0.085000000894069671630859375, 0.38999998569488525390625, pixel));
    if (marking > 0.0)
    {
        Face param_29 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
        float param_30 = 0.829999983310699462890625;
        marking *= (0.4699999988079071044921875 + (0.560000002384185791015625 * smoothstep(0.2800000011920928955078125, 0.519999980926513671875, noiseOn(param_29, param_30, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY).x)));
    }
    deck = mix(deck, float3(0.87999999523162841796875, 0.87000000476837158203125, 0.790000021457672119140625), float3(fast::min(marking, 0.939999997615814208984375)));
    color = mix(color, deck, float3(cover));
    finish = Finish{ fast::normalize(mix(finish.normal, flatFinish.normal, float3(cover))), mix(finish.gloss, flatFinish.gloss, cover), mix(finish.open, flatFinish.open, cover) };
}

static inline __attribute__((always_inline))
void distantGround(thread float3& color, thread const float3& normal, constant Frame& _877, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, thread float3& stepX, thread float3& stepY)
{
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = 0.0009399999980814754962921142578125;
    float4 broad = noiseOn(param, param_1, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_2 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_3 = 0.007100000046193599700927734375;
    float4 grain_1 = noiseOn(param_2, param_3, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_4 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_5 = 0.02500000037252902984619140625;
    float4 speckle = noiseOn(param_4, param_5, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    float field = smoothstep(0.314999997615814208984375, 0.37999999523162841796875, color.x - color.z);
    float forest = smoothstep(0.0500000007450580596923828125, 0.125, color.y - color.x) * (1.0 - smoothstep(0.4000000059604644775390625, 0.540000021457672119140625, color.y));
    float stone = 1.0 - smoothstep(0.039999999105930328369140625, 0.14000000059604644775390625, color.y - color.z);
    float2 p = position.xz;
    float shade = ((0.319999992847442626953125 * (broad.x - 0.5)) + (0.25 * (grain_1.w - 0.5))) + (0.1500000059604644775390625 * (speckle.w - 0.5));
    float slope = 1.0 - normal.y;
    float ridge = ((grain_1.y - 0.5) * 0.4799999892711639404296875) + ((speckle.y - 0.5) * 0.25);
    float3 rock = mix(float3(0.87999999523162841796875, 0.910000026226043701171875, 0.959999978542327880859375), float3(1.09000003337860107421875, 1.059999942779541015625, 0.980000019073486328125), float3(broad.w));
    color *= mix(float3(1.0), rock * ((1.0 + ridge) - fast::min(0.23999999463558197021484375, slope)), float3(stone));
    color *= ((1.0 + shade) + ((forest * 0.4799999892711639404296875) * (speckle.x - 0.60000002384185791015625)));
    if (field > 0.0)
    {
        float shift = ((p.y * 0.189999997615814208984375) + (sin(p.y / 133.0) * 17.0)) + (sin(p.y / 23.0) * 2.0);
        float column = floor(((p.x - shift) / 138.0) + 0.5);
        float edge = abs((p.x - shift) - (column * 138.0));
        float row = floor(p.y / 260.0);
        float strip = mod(column + row, 5.0);
        float3 crop = select(float3(0.810000002384185791015625, 0.709999978542327880859375, 0.37999999523162841796875), float3(0.5299999713897705078125, 0.61000001430511474609375, 0.300000011920928955078125), bool3(strip < 1.0));
        bool _4485 = strip >= 1.0;
        bool _4493;
        if (_4485)
        {
            _4493 = mod(column + row, 3.0) < 1.0;
        }
        else
        {
            _4493 = _4485;
        }
        if (_4493)
        {
            crop = float3(0.689999997615814208984375, 0.680000007152557373046875, 0.3499999940395355224609375);
        }
        float footprint = fast::max(1.0, fast::max(length(stepX.xz), length(stepY.xz)));
        float hedge = ((1.0 - smoothstep(0.0, 4.0 + footprint, edge)) * 4.0) / (4.0 + footprint);
        crop *= ((1.0 + shade) + ((0.054999999701976776123046875 * sin((p.x - (p.y * 0.189999997615814208984375)) * 0.61000001430511474609375)) * (1.0 - smoothstep(1.5, 6.0, footprint))));
        color = mix(color, mix(crop, float3(0.189999997615814208984375, 0.310000002384185791015625, 0.14000000059604644775390625), float3(hedge)), float3(field));
    }
}

static inline __attribute__((always_inline))
void street(thread const float& dist, thread float3& color, thread Finish& finish, constant Frame& _877, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr)
{
    float near = 1.0 - smoothstep(18.0, 60.0, dist);
    float2 p = position.xz;
    if (color.x < 0.60000002384185791015625)
    {
        float track = abs(abs(mod(p.y + 11.5, 48.0) - 24.0) - 1.559999942779541015625);
        float wheel = smoothstep(0.2700000107288360595703125, 0.36000001430511474609375, color.x) * (1.0 - smoothstep(0.100000001490116119384765625, 0.5, abs(track - 0.7599999904632568359375)));
        float param = wheel;
        float param_1 = near;
        float3 param_2 = color;
        Finish param_3 = finish;
        asphalt(param, param_1, param_2, param_3, _877, offset, noiseMap, noiseMapSmplr, position, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
        color = param_2;
        finish = param_3;
        return;
    }
    float2 slab = floor(p * float2(0.5, 1.0));
    float2 param_4 = slab;
    float2 param_5 = slab + float2(31.700000762939453125);
    float2 tone = float2(grain(param_4), grain(param_5)) - float2(0.5);
    int param_6 = 6;
    Face param_7 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float2 param_8 = tone;
    Grain param_9 = material(param_6, param_7, param_8, _877, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
    Face param_10 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float3 param_11 = color;
    Finish param_12 = finish;
    apply(param_9, param_10, param_11, param_12);
    color = param_11;
    finish = param_12;
    finish.normal = fast::normalize(finish.normal + ((float3(tone.x, 0.0, tone.y) * near) * 0.017999999225139617919921875));
    Face param_13 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_14 = 0.071000002324581146240234375;
    color *= ((0.9700000286102294921875 + (0.300000011920928955078125 * (noiseOn(param_13, param_14, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY).x - 0.5))) + ((near * 0.12999999523162841796875) * tone.x));
}

static inline __attribute__((always_inline))
float4 portraitAt(thread float2& cell, thread const float2& at, thread const float& layer, thread const float& lod, texture2d_array<float> portraits, sampler portraitsSmplr)
{
    cell.x = mod(cell.x, 8.0);
    float3 _11726 = float3((cell + at) / float2(8.0, 3.0), layer);
    return portraits.sample(portraitsSmplr, _11726.xy, uint(rint(_11726.z)), level(lod));
}

static inline __attribute__((always_inline))
void portrait(thread const float3& view, thread const float2& corner, thread const float3& v, thread float3& color, thread Finish& finish, texture2d_array<float> portraits, sampler portraitsSmplr)
{
    float2 at = float2(corner.x, 1.0 - corner.y);
    float2 texels = (at * float2(int3(portraits.get_width(), portraits.get_height(), portraits.get_array_size()).xy)) / float2(8.0, 3.0);
    float lod = fast::max(0.0, 0.5 * log2(fast::max(dot(dfdx(texels), dfdx(texels)), dot(dfdy(texels), dfdy(texels)))));
    float2 cell = fast::min(floor(view.xy), float2(8.0, 1.0));
    float2 share = view.xy - cell;
    share.x = smoothstep(0.20000000298023223876953125, 0.800000011920928955078125, share.x);
    float2 param = cell;
    float2 param_1 = at;
    float param_2 = view.z;
    float param_3 = lod;
    float4 _11787 = portraitAt(param, param_1, param_2, param_3, portraits, portraitsSmplr);
    float2 param_4 = cell + float2(1.0, 0.0);
    float2 param_5 = at;
    float param_6 = view.z;
    float param_7 = lod;
    float4 _11798 = portraitAt(param_4, param_5, param_6, param_7, portraits, portraitsSmplr);
    float4 low = mix(_11787, _11798, float4(share.x));
    if (share.y > 0.00999999977648258209228515625)
    {
        float2 param_8 = cell + float2(0.0, 1.0);
        float2 param_9 = at;
        float param_10 = view.z;
        float param_11 = lod;
        float4 _11820 = portraitAt(param_8, param_9, param_10, param_11, portraits, portraitsSmplr);
        float2 param_12 = cell + float2(1.0);
        float2 param_13 = at;
        float param_14 = view.z;
        float param_15 = lod;
        float4 _11831 = portraitAt(param_12, param_13, param_14, param_15, portraits, portraitsSmplr);
        float4 high = mix(_11820, _11831, float4(share.x));
        low = mix(low, high, float4(share.y));
    }
    if ((low.w * (1.0 + (0.25 * lod))) < 0.5)
    {
        discard_fragment();
    }
    float3 root = low.xyz / float3(low.w);
    color = powr(root * root, float3(0.4545454680919647216796875));
    float3 side = fast::normalize(float3(v.z, 0.0, -v.x));
    float3 up = cross(v, side);
    float2 p = ((corner - float2(0.5, 0.60000002384185791015625)) * float2(0.660000026226043701171875, 1.13999998569488525390625)) * float2(1.0, 0.62000000476837158203125);
    finish.normal = fast::normalize(((side * p.x) + (up * p.y)) + (v * sqrt(fast::max(0.0500000007450580596923828125 - dot(p, p), 0.0040000001899898052215576171875))));
}

static inline __attribute__((always_inline))
Face faceOf(thread float3& n, thread const bool& bent)
{
    float3 a = abs(n);
    bool _2547 = a.y > 0.999000012874603271484375;
    bool _2563;
    if (!_2547)
    {
        bool _2562;
        if (bent)
        {
            _2562 = a.y > fast::max(a.x, a.z);
        }
        else
        {
            _2562 = bent;
        }
        _2563 = _2562;
    }
    else
    {
        _2563 = _2547;
    }
    if (_2563)
    {
        return Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    }
    if (bent)
    {
        return Face{ select(float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0), bool3(a.x > (a.z * 1.0099999904632568359375))), float3(0.0, 1.0, 0.0) };
    }
    n = fast::normalize(round(n * 512.0));
    float3 side = fast::normalize(float3(n.z, 0.0, -n.x));
    return Face{ side, cross(n, side) };
}

static inline __attribute__((always_inline))
void coat(thread const int& layer, thread const bool& bent, thread float3& color, thread Finish& finish, constant Frame& _877, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr)
{
    float3 param = finish.normal;
    bool param_1 = bent;
    Face _2957 = faceOf(param, param_1);
    Face face = _2957;
    int param_2 = layer;
    Face param_3 = face;
    float2 param_4 = float2(0.0);
    Grain param_5 = material(param_2, param_3, param_4, _877, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
    Face param_6 = face;
    float3 param_7 = color;
    Finish param_8 = finish;
    apply(param_5, param_6, param_7, param_8);
    color = param_7;
    finish = param_8;
    Face param_9 = face;
    float param_10 = 0.0529999993741512298583984375;
    color *= (1.0 + (0.23999999463558197021484375 * (noiseOn(param_9, param_10, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY).x - 0.5)));
}

static inline __attribute__((always_inline))
float2 wetWall(thread const float4& stain, thread const float4& fleck, thread float2& secondary, thread float2& uv)
{
    float edge = secondary.x - abs(uv.x);
    float pipe = 1.0 - smoothstep(0.0599999986588954925537109375, 0.20999999344348907470703125 + (0.23000000417232513427734375 * stain.y), abs(edge - 0.540000021457672119140625));
    float high = (0.20000000298023223876953125 + (0.819999992847442626953125 * stain.w)) + (0.300000011920928955078125 * (fleck.x - 0.5));
    float base = 1.0 - smoothstep(high - 0.3499999940395355224609375, high + 0.1599999964237213134765625, uv.y);
    return float2(base, pipe) * step(0.00999999977648258209228515625, secondary.x);
}

static inline __attribute__((always_inline))
void iron(thread const bool& bent, thread const float& dist, thread float3& color, thread Finish& finish, constant Frame& _877, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, thread float2& secondary, thread float2& uv)
{
    float near = 1.0 - smoothstep(9.0, 62.0, dist);
    float3 param = finish.normal;
    bool param_1 = bent;
    Face _3840 = faceOf(param, param_1);
    Face face = _3840;
    finish.gloss = 0.319999992847442626953125;
    if (near <= 0.0)
    {
        return;
    }
    Face param_2 = face;
    float param_3 = 0.1640000045299530029296875;
    float4 group = noiseOn(param_2, param_3, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_4 = face;
    float param_5 = 1.58000004291534423828125;
    float4 chip = noiseOn(param_4, param_5, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_6 = Face{ face.side, face.up * 0.104999996721744537353515625 };
    float param_7 = 0.430000007152557373046875;
    float4 flow = noiseOn(param_6, param_7, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    float4 param_8 = group;
    float4 param_9 = chip;
    float splash = wetWall(param_8, param_9, secondary, uv).x;
    float rust = smoothstep(0.6610000133514404296875, 0.763999998569488525390625, (((0.4900000095367431640625 * group.x) + (0.36000001430511474609375 * chip.w)) + (0.1500000059604644775390625 * chip.x)) + (0.0810000002384185791015625 * splash));
    float trail = smoothstep(0.5099999904632568359375, 0.730000019073486328125, flow.x) * smoothstep(0.430000007152557373046875, 0.699999988079071044921875, group.w);
    color *= (1.0 + (near * (((group.w - 0.5) * 0.310000002384185791015625) + ((chip.y - 0.5) * 0.14000000059604644775390625))));
    color *= (float3(1.0) - (((float3(0.119999997317790985107421875, 0.3499999940395355224609375, 0.4699999988079071044921875) * trail) + float3(0.2199999988079071044921875 * splash)) * near));
    float3 oxide = mix(float3(0.2199999988079071044921875, 0.098999999463558197021484375, 0.04500000178813934326171875), float3(0.689999997615814208984375, 0.3499999940395355224609375, 0.119999997317790985107421875), float3(chip.y));
    color = mix(color, oxide, float3(near * rust));
    finish.gloss *= (1.0 - (near * rust));
}

static inline __attribute__((always_inline))
void masonry(thread const bool& salt, thread const Grain& surface, thread const float4& fleck, thread const float& exposure, thread const float& near, thread float3& color, thread Finish& finish)
{
    float rough = ((0.38999998569488525390625 * fleck.w) + (0.2700000107288360595703125 * fleck.y)) + (0.3400000035762786865234375 * fleck.x);
    float joint = 1.0 - smoothstep(0.23000000417232513427734375, 0.87000000476837158203125, surface.height);
    float chalk = smoothstep(0.5, 0.769999980926513671875, rough + (0.189999997615814208984375 * joint));
    float deposit = (near * exposure) * chalk;
    float3 lime = select(float3(0.730000019073486328125, 0.670000016689300537109375, 0.569999992847442626953125), float3(0.88999998569488525390625, 0.85000002384185791015625, 0.7599999904632568359375), bool3(salt));
    color = mix(color, lime, float3(deposit * (salt ? 0.62999999523162841796875 : 0.2599999904632568359375)));
    finish.gloss *= (1.0 - deposit);
}

static inline __attribute__((always_inline))
void patina(thread const int& tag_1, thread const bool& bent, thread const float& dist, thread float3& color, thread Finish& finish, constant Frame& _877, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr, thread float2& secondary, thread float2& uv)
{
    float3 param = finish.normal;
    bool param_1 = bent;
    Face _3520 = faceOf(param, param_1);
    Face face = _3520;
    bool salt = tag_1 == 60;
    int _3526;
    if (salt)
    {
        _3526 = 8;
    }
    else
    {
        _3526 = tag_1 - 48;
    }
    int layer = _3526;
    int param_2 = layer;
    Face param_3 = face;
    float2 param_4 = float2(0.0);
    Grain surface = material(param_2, param_3, param_4, _877, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
    Face param_5 = face;
    float param_6 = 0.0529999993741512298583984375;
    float4 stain = noiseOn(param_5, param_6, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    float shade = fast::clamp(0.4799999892711639404296875 - dot(finish.normal, float3(0.1599999964237213134765625, 0.0, -0.37000000476837158203125)), 0.0, 1.0);
    Grain param_7 = surface;
    Face param_8 = face;
    float3 param_9 = color;
    Finish param_10 = finish;
    apply(param_7, param_8, param_9, param_10);
    color = param_9;
    finish = param_10;
    color *= (1.0 + (0.23999999463558197021484375 * (stain.x - 0.5)));
    float near = 1.0 - smoothstep(16.0, 79.0, dist);
    if (near <= 0.0)
    {
        return;
    }
    Face param_11 = face;
    float param_12 = 0.689999997615814208984375;
    float4 fleck = noiseOn(param_11, param_12, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    float island = (0.680000007152557373046875 * stain.w) + (0.319999992847442626953125 * fleck.x);
    float4 param_13 = stain;
    float4 param_14 = fleck;
    float2 wet = wetWall(param_13, param_14, secondary, uv);
    if ((layer == 9) || (layer == 6))
    {
        float shadeMoss = smoothstep(0.560000002384185791015625, 0.7799999713897705078125, island + (0.1599999964237213134765625 * shade));
        float recess = 1.0 - (0.4099999964237213134765625 * surface.height);
        float moss = (near * shadeMoss) * recess;
        color = mix(color, float3(0.180000007152557373046875, 0.23000000417232513427734375, 0.119999997317790985107421875), float3(moss * ((layer == 9) ? 0.5099999904632568359375 : 0.829999983310699462890625)));
    }
    if (face.up.y < 0.939999997615814208984375)
    {
        return;
    }
    Face param_15 = Face{ face.side, face.up * 0.082999996840953826904296875 };
    float param_16 = 0.2899999916553497314453125;
    float4 streak = noiseOn(param_15, param_16, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    float runoff = smoothstep(0.4799999892711639404296875, 0.73500001430511474609375, (0.550000011920928955078125 * stain.x) + (0.449999988079071044921875 * streak.x));
    float drip = smoothstep(0.550000011920928955078125, 0.810000002384185791015625, streak.w) * smoothstep(0.4000000059604644775390625, 0.670000016689300537109375, stain.w);
    color *= (float3(1.0) - (((float3(0.23000000417232513427734375, 0.23000000417232513427734375, 0.189999997615814208984375) * runoff) + (float3(0.20000000298023223876953125, 0.2599999904632568359375, 0.310000002384185791015625) * drip)) * near));
    float leak = (wet.y * smoothstep(0.2899999916553497314453125, 0.62000000476837158203125, streak.w)) * (0.25 + (0.75 * stain.w));
    color *= (float3(1.0) - (float3(1.0, 0.959999978542327880859375, 0.86000001430511474609375) * (near * ((wet.x * 0.23999999463558197021484375) + (leak * 0.36000001430511474609375)))));
    float bloom = fast::max(smoothstep(0.5299999713897705078125, 0.74500000476837158203125, island), (0.699999988079071044921875 * wet.x) + (0.4199999868869781494140625 * leak));
    if (layer == 8)
    {
        bool param_17 = salt;
        Grain param_18 = surface;
        float4 param_19 = fleck;
        float param_20 = fast::min(1.0, bloom + (0.3400000035762786865234375 * wet.x));
        float param_21 = near;
        float3 param_22 = color;
        Finish param_23 = finish;
        masonry(param_17, param_18, param_19, param_20, param_21, param_22, param_23);
        color = param_22;
        finish = param_23;
    }
    else
    {
        if (layer == 7)
        {
            float chip = (((0.569999992847442626953125 * island) + (0.2800000011920928955078125 * fleck.w)) + (0.1500000059604644775390625 * streak.x)) + (0.07500000298023223876953125 * wet.x);
            float edge = smoothstep(0.670000016689300537109375, 0.709999978542327880859375, chip);
            color *= (1.0 - ((near * 0.23999999463558197021484375) * edge));
            color = mix(color, float3(0.550000011920928955078125, 0.4799999892711639404296875, 0.37999999523162841796875) * (0.730000019073486328125 + (0.430000007152557373046875 * fleck.y)), float3(near * smoothstep(0.699999988079071044921875, 0.7400000095367431640625, chip)));
        }
        else
        {
            if (layer == 10)
            {
                float bare = smoothstep(0.540000021457672119140625, 0.7599999904632568359375, ((0.37999999523162841796875 * streak.w) + (0.38999998569488525390625 * island)) + (0.23000000417232513427734375 * fleck.y));
                color = mix(color, float3(0.61000001430511474609375, 0.5299999713897705078125, 0.430000007152557373046875) * surface.tone, float3((near * bare) * 0.7799999713897705078125));
            }
        }
    }
}

static inline __attribute__((always_inline))
void paint(thread const bool& bent, thread const float& near, thread float3& color, thread Finish& finish, constant Frame& _877, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    float3 param = finish.normal;
    bool param_1 = bent;
    Face _2992 = faceOf(param, param_1);
    Face face = _2992;
    Face param_2 = face;
    float param_3 = 0.0610000006854534149169921875;
    float4 broad = noiseOn(param_2, param_3, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_4 = face;
    float param_5 = 0.5299999713897705078125;
    float4 fine = noiseOn(param_4, param_5, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    color *= ((1.0 + (0.100000001490116119384765625 * (broad.x - 0.5))) + (near * ((0.070000000298023223876953125 * (fine.w - 0.5)) + (0.0500000007450580596923828125 * (fine.y - 0.5)))));
    finish.gloss = 0.23999999463558197021484375;
}

static inline __attribute__((always_inline))
void lacquer(thread const bool& bent, thread const float& near, thread float3& color, thread Finish& finish, thread float& metal, constant Frame& _877, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    bool param = bent;
    float param_1 = near;
    float3 param_2 = color;
    Finish param_3 = finish;
    paint(param, param_1, param_2, param_3, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    color = param_2;
    finish = param_3;
    if (_877.polish == 0.0)
    {
        return;
    }
    finish.gloss = 0.89999997615814208984375;
    metal = 0.2199999988079071044921875;
}

static inline __attribute__((always_inline))
float3 mapped(thread const float3& n, thread float3& stepX, thread float3& stepY, thread float2& uv, texture2d<float> normalMap, sampler normalMapSmplr, constant Draw& _11647)
{
    float2 uvX = dfdx(uv);
    float2 uvY = dfdy(uv);
    float3 sideX = cross(stepY, n);
    float3 sideY = cross(n, stepX);
    float3 right = (sideX * uvX.x) + (sideY * uvY.x);
    float3 down = (sideX * uvX.y) + (sideY * uvY.y);
    float size = fast::max(dot(right, right), dot(down, down));
    if (size <= 0.0)
    {
        return n;
    }
    float3 texel = (normalMap.sample(normalMapSmplr, uv).xyz * 2.0) - float3(1.0039999485015869140625);
    float2 slope = ((texel.xy * _11647.body.z) * sign(dot(cross(stepX, stepY), n))) * rsqrt(size);
    return fast::normalize(((right * slope.x) - (down * slope.y)) + (n * texel.z));
}

static inline __attribute__((always_inline))
void crafted(thread Finish& finish, thread float& metal, thread float3& stepX, thread float3& stepY, thread float2& uv, texture2d<float> normalMap, sampler normalMapSmplr, constant Draw& _11647, texture2d<float> finishMap, sampler finishMapSmplr)
{
    float3 share = finishMap.sample(finishMapSmplr, uv).xyz;
    metal = _11647.body.y * share.z;
    finish.gloss = 1.0 - (_11647.body.x * share.y);
    finish.open = mix(1.0, share.x, _11647.body.w);
    if (_11647.body.z > 0.0)
    {
        float3 param = finish.normal;
        finish.normal = mapped(param, stepX, stepY, uv, normalMap, normalMapSmplr, _11647);
    }
}

static inline __attribute__((always_inline))
void wear(thread const float& dist, thread const float& traffic, thread const float& edge, thread const bool& sealed, thread float3& color, thread Finish& finish, constant Frame& _877, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr)
{
    if (dist >= 73.0)
    {
        return;
    }
    float near = 1.0 - smoothstep(22.0, 73.0, dist);
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = 0.006099999882280826568603515625;
    float4 site = noiseOn(param, param_1, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_2 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_3 = 0.0719999969005584716796875;
    float4 dirt = noiseOn(param_2, param_3, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    float stress = ((((0.62999999523162841796875 * site.x) + (0.1599999964237213134765625 * site.w)) + (0.20999999344348907470703125 * dirt.x)) + (0.04500000178813934326171875 * traffic)) + (0.0350000001490116119384765625 * edge);
    float age = smoothstep(0.4900000095367431640625, 0.665000021457672119140625, stress);
    float amount = age * smoothstep(0.2899999916553497314453125, 0.579999983310699462890625, dirt.x + (0.1599999964237213134765625 * (dirt.w - 0.5)));
    float scale = 0.12999999523162841796875;
    float param_4 = scale;
    float3 at = float3(ground(param_4, _877, offset), 14.0);
    float2 dx = stepX.xz * scale;
    float2 dy = stepY.xz * scale;
    float3 mask = materialMap.sample(materialMapSmplr, at.xy, uint(rint(at.z)), gradient2d(dx, dy)).xyz;
    float4 depth = reliefMap.sample(reliefMapSmplr, at.xy, uint(rint(at.z)), gradient2d(dx, dy));
    float exposed_1 = near * amount;
    if (sealed)
    {
        exposed_1 *= (0.17000000178813934326171875 + (0.540000021457672119140625 * smoothstep(0.38999998569488525390625, 0.75, dirt.y)));
    }
    float hole = (exposed_1 * mask.z) * (0.5 + (0.449999988079071044921875 * traffic));
    float3 aggregate = mix(float3(0.180000007152557373046875, 0.1500000059604644775390625, 0.119999997317790985107421875), float3(0.579999983310699462890625, 0.540000021457672119140625, 0.4600000083446502685546875), float3(depth.z));
    float runoff = smoothstep(0.5099999904632568359375, 0.730000019073486328125, dirt.w + (0.2199999988079071044921875 * (dirt.y - 0.5)));
    color = mix(color, aggregate, float3(hole * (sealed ? 0.439999997615814208984375 : 0.89999997615814208984375)));
    color *= (1.0 - (exposed_1 * ((0.5299999713897705078125 * mask.x) + (0.23000000417232513427734375 * mask.y))));
    color *= (float3(1.0) - (float3(0.839999973773956298828125, 0.89999997615814208984375, 1.0) * (near * ((edge * 0.14000000059604644775390625) + (runoff * (0.07299999892711639404296875 + (0.180000007152557373046875 * age)))))));
    color = mix(color, float3(0.2700000107288360595703125, 0.2899999916553497314453125, 0.1599999964237213134765625), float3((((near * edge) * runoff) * (1.0 - traffic)) * 0.3300000131130218505859375));
    float3 param_5 = finish.normal;
    Face param_6 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float2 param_7 = ((depth.xy * 2.0) - float2(1.0039999485015869140625)) * exposed_1;
    finish.normal = tilt(param_5, param_6, param_7);
    finish.open *= mix(1.0, depth.w, exposed_1);
    finish.gloss = mix(finish.gloss, 0.0900000035762786865234375, hole);
}

static inline __attribute__((always_inline))
float layerAt(thread const float& height)
{
    float fine = 29.25;
    float gap = 3.75;
    return ((fast::min(height, fine) / 1.5) + fast::clamp((height - fine) / gap, 0.0, 1.0)) + (fast::max((height - fine) - gap, 0.0) / 6.0);
}

static inline __attribute__((always_inline))
float2 surroundings(thread const float3& n, constant Frame& _877, thread float3& position, texture3d<float> skyVolume, sampler skyVolumeSmplr)
{
    if (_877.skylight.w == 0.0)
    {
        return float2(1.0, 0.0);
    }
    float3 place = (position - _877.skylight.xyz) + (n * 1.2000000476837158203125);
    float param = place.y;
    float layer = layerAt(param);
    float2 q = place.xz / float2(144.0);
    float2 border = fast::min(q, float2(1.0) - q) * 8.0;
    float inside = fast::clamp(fast::min(fast::min(border.x, border.y), fast::min(layer / 2.0, (36.0 - layer) / 3.0)), 0.0, 1.0);
    return mix(float2(1.0, 0.0), skyVolume.sample(skyVolumeSmplr, float3(q, layer / 36.0)).xy, float2(inside));
}

static inline __attribute__((always_inline))
float gorge(thread const float2& around, thread const float& dist)
{
    float depth = 1.0 - smoothstep(0.119999997317790985107421875, 0.519999980926513671875, around.x);
    return 1.0 - (((0.5 * depth) * (1.0 - around.y)) * (1.0 - smoothstep(24.0, 72.0, dist)));
}

static inline __attribute__((always_inline))
float3 drySheen(thread const float3& base, thread const float& gloss, thread const float& metal, constant Frame& _877)
{
    return mix(float3(1.0), base * 25.0, float3(metal)) * (_877.polish * smoothstep(0.039999999105930328369140625, 0.300000011920928955078125, gloss));
}

static inline __attribute__((always_inline))
float2 rings(thread const float& scale, thread const float& seed, constant Frame& _877, thread float3& offset)
{
    float param = scale;
    float2 p = ground(param, _877, offset);
    float2 cell = floor(p) + floor(float2(_877.origin[0], _877.origin[2]) * scale);
    float2 param_1 = cell + float2(seed);
    float phase = (_877.time * 1.14999997615814208984375) + grain(param_1);
    float age = fract(phase);
    float2 param_2 = (cell + float2(floor(phase) * 7.099999904632568359375)) + float2(seed);
    float2 param_3 = (cell - float2(floor(phase) * 3.7000000476837158203125)) + float2(seed);
    float2 drop = float2(grain(param_2), grain(param_3));
    float2 from = (fract(p) - float2(0.25)) - (drop * 0.5);
    float dist = fast::max(length(from), 0.001000000047497451305389404296875);
    float wave = dist - (0.4199999868869781494140625 * age);
    return ((((from / float2(dist)) * sin(wave * 62.0)) * exp(((-240.0) * wave) * wave)) * (1.0 - age)) * (1.0 - age);
}

static inline __attribute__((always_inline))
float3 wetGround(thread const float3& color, thread float3& n, thread float& film, thread const float& soak, thread const float& dist, thread float4& weather, constant Frame& _877, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = 0.05200000107288360595703125;
    Face param_2 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_3 = 0.17000000178813934326171875;
    float pool = (0.699999988079071044921875 * noiseOn(param, param_1, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY).x) + (0.300000011920928955078125 * noiseOn(param_2, param_3, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY).w);
    float puddle = smoothstep(0.4699999988079071044921875, 0.550000011920928955078125, pool) * smoothstep(0.3499999940395355224609375, 1.0, soak);
    film = soak * mix(0.60000002384185791015625, 1.0, puddle);
    float2 slope = float2(0.0);
    float close = 1.0 - smoothstep(9.0, 22.0, dist);
    if ((weather.y > 0.0199999995529651641845703125) && (close > 0.0))
    {
        float param_4 = 3.099999904632568359375;
        float param_5 = 0.0;
        float param_6 = 4.30000019073486328125;
        float param_7 = 19.0;
        slope += (((((rings(param_4, param_5, _877, offset) + rings(param_6, param_7, _877, offset)) * 0.085000000894069671630859375) * close) * weather.y) * (0.25 + (0.75 * puddle)));
    }
    n = fast::normalize(mix(n, float3(0.0, 1.0, 0.0), float3(0.89999997615814208984375 * puddle)) + float3(slope.x, 0.0, slope.y));
    return color * mix(1.0, 0.4600000083446502685546875, soak);
}

static inline __attribute__((always_inline))
float surfTop(thread const float& exposure, constant Frame& _877)
{
    return mix(0.100000001490116119384765625, 0.579999983310699462890625, seaState(_877).x) * exposure;
}

static inline __attribute__((always_inline))
float2 surfShift(thread const float& number)
{
    return fract(float2(0.3718999922275543212890625, 0.213699996471405029296875) * number);
}

static inline __attribute__((always_inline))
float surfPeak(thread const float& number, thread const float& top, thread const float3& cloud)
{
    float lobes = (0.60000002384185791015625 * ((0.7200000286102294921875 * cloud.x) + (0.2800000011920928955078125 * cloud.y))) + (0.4000000059604644775390625 * cloud.z);
    float param = number;
    return (top * surfStrength(param)) * (0.1500000059604644775390625 + (1.75 * lobes));
}

static inline __attribute__((always_inline))
Swash swashAt(thread const float& height, thread const float& top, thread const float& pixel, constant Frame& _877, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, thread float3& stepX, thread float3& stepY)
{
    float2 param = position.xz;
    float param_1 = 0.0;
    float cycle = surfCycle(param, param_1, _877);
    float number = floor(cycle);
    float phase = cycle - number;
    Swash wash = Swash{ -1.0, 0.0, 0.0, 0.0 };
    float _9870;
    float _9897;
    for (int i = 0; i < 5; i++)
    {
        float wave = number - float(i);
        float age = phase + float(i);
        float run = fast::min(age / 1.5, 1.0);
        float param_2 = wave;
        float2 place = surfShift(param_2);
        Face param_3 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
        float param_4 = 0.0130000002682209014892578125;
        float param_5 = 0.0430000014603137969970703125;
        float param_6 = 0.010999999940395355224609375;
        float3 cloud = float3(noiseOn(param_3, param_4, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY).w, noiseMap.sample(noiseMapSmplr, (ground(param_5, _877, offset) + place)).x, noiseMap.sample(noiseMapSmplr, (ground(param_6, _877, offset) - place)).x);
        float param_7 = wave;
        float param_8 = top;
        float3 param_9 = cloud;
        float peak = surfPeak(param_7, param_8, param_9);
        float up = 1.0 - (run / 0.36000001430511474609375);
        float down = (run - 0.36000001430511474609375) / 0.63999998569488525390625;
        if (run < 0.36000001430511474609375)
        {
            _9870 = 1.0 - (up * up);
        }
        else
        {
            _9870 = 1.0 - (down * down);
        }
        float share = _9870;
        float now = mix(-0.119999997317790985107421875, peak, share);
        if (now > wash.level0)
        {
            wash.level0 = now;
            if (run < 0.36000001430511474609375)
            {
                _9897 = 1.0;
            }
            else
            {
                _9897 = 1.0 - smoothstep(0.0, 0.800000011920928955078125, down);
            }
            wash.rush = _9897;
        }
        float reached = (run < 0.36000001430511474609375) ? now : peak;
        float fresh = 1.0 - (age / 5.0);
        wash.damp = fast::max(wash.damp, fresh * smoothstep((reached + 0.0199999995529651641845703125) + pixel, (reached - 0.0199999995529651641845703125) - pixel, height));
        float line = 1.0 - smoothstep(0.0, 0.007000000216066837310791015625 + pixel, abs(height - reached));
        wash.mark = fast::max(wash.mark, ((line * fresh) * fresh) * step(0.36000001430511474609375, run));
    }
    return wash;
}

static inline __attribute__((always_inline))
void washBeach(thread const float& dist, thread const float& exposure, thread float3& base, thread float3& n, thread float& film, thread float& gloss, thread float3& sheen, constant Frame& _877, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, thread float3& stepX, thread float3& stepY, thread float2& secondary)
{
    float height = position.y - secondary.y;
    float near = 1.0 - smoothstep(90.0, 170.0, dist);
    float param = exposure;
    float top = surfTop(param, _877) * near;
    if (height > (top + 0.1500000059604644775390625))
    {
        return;
    }
    float pixel = fast::max(abs(dfdx(height)), abs(dfdy(height)));
    float param_1 = height;
    float param_2 = top;
    float param_3 = pixel;
    Swash wash = swashAt(param_1, param_2, param_3, _877, offset, noiseMap, noiseMapSmplr, position, stepX, stepY);
    float deep = wash.level0 - height;
    float sheet = smoothstep(-pixel, 0.01200000010430812835693359375 + pixel, deep);
    float damp = fast::max(fast::max(wash.damp, sheet), 1.0 - smoothstep(0.0199999995529651641845703125, 0.070000000298023223876953125, height));
    base *= mix(1.0, 0.4199999868869781494140625, damp);
    float edge = exp2(((-deep) * deep) / (0.0003000000142492353916168212890625 + (pixel * pixel))) * mix(0.3499999940395355224609375, 1.0, wash.rush);
    float2 param_4 = position.xz;
    float apron = surfApron(param_4, _877);
    float cover = sheet * mix(apron, 0.300000011920928955078125 + (0.449999988079071044921875 * wash.rush), exp2((-14.0) * fast::max(deep, 0.0)));
    float2 drift = foamDrift(_877);
    float param_5 = 0.800000011920928955078125;
    float2 param_6 = drift;
    float param_7 = cover;
    float2 param_8 = drift;
    float foam = fast::max((edge * (0.3499999940395355224609375 + (0.64999997615814208984375 * lace(param_5, param_6, _877, offset, noiseMap, noiseMapSmplr)))) * step(-pixel, deep), lace(param_7, param_8, _877, offset, noiseMap, noiseMapSmplr));
    float param_9 = 0.60000002384185791015625;
    float2 param_10 = float2(0.0);
    foam = fast::max(foam, (0.449999988079071044921875 * wash.mark) * lace(param_9, param_10, _877, offset, noiseMap, noiseMapSmplr));
    foam *= smoothstep(0.0500000007450580596923828125, 0.25, exposure);
    Face param_11 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_12 = 0.61000001430511474609375;
    float2 ripple = ((noiseOn(param_11, param_12, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY).xw - float2(0.5)) * 0.100000001490116119384765625) * sheet;
    n = fast::normalize(mix(n, float3(0.0, 1.0, 0.0), float3(0.85000002384185791015625 * damp)) + float3(ripple.x, 0.0, ripple.y));
    float param_13 = foam;
    base = mix(base, spume(param_13, _877, offset, noiseMap, noiseMapSmplr), float3(foam));
    film = fast::max(film, fast::max(0.920000016689300537109375 * sheet, (0.4199999868869781494140625 * damp) * damp)) * (1.0 - foam);
    gloss = mix(gloss, mix(0.62000000476837158203125, 0.89999997615814208984375, sheet), damp);
    sheen *= (1.0 - damp);
}

static inline __attribute__((always_inline))
float3 softMirror(thread const float3& n, thread const float3& v, thread const float3& base, thread const float& gloss, thread const float& metal, thread const float& open, thread float4& weather, constant Frame& _877, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& airLight, texture2d<float> echoMap, sampler echoMapSmplr)
{
    float3 ray = reflect(-v, n);
    float3 front = mix(float3(0.039999999105930328369140625), base, float3(metal));
    float edge = 1.0 - fast::clamp(dot(n, v), 0.0, 1.0);
    float3 fresnel_1 = front + ((fast::max(float3(gloss * gloss), front) - front) * powr(edge, 5.0));
    float3 param = ray;
    float param_1 = open;
    float3 param_2 = ray;
    float param_3 = 0.60000002384185791015625;
    float3 image = mix(ambientLight(param, param_1, _877, sunLight, domeLight, airLight), skyMirror(param_2, param_3, weather, _877, veil, veilLight, sunLight, domeLight, zenithLight, airLight), float3(gloss * open));
    if (gloss > 0.449999988079071044921875)
    {
        float3 param_4 = ray;
        float param_5 = 0.3499999940395355224609375 * (1.0 - gloss);
        float4 found = echo(param_4, param_5, _877, offset, echoMap, echoMapSmplr);
        image = mix(image, found.xyz, float3(found.w * smoothstep(0.449999988079071044921875, 0.699999988079071044921875, gloss)));
    }
    return (fresnel_1 * image) * fast::max(metal, smoothstep(0.20000000298023223876953125, 0.89999997615814208984375, gloss));
}

static inline __attribute__((always_inline))
float3 waterLight(thread const float3& n, thread const float& visible, thread float4& weather, constant Frame& _877, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position)
{
    float depth = fast::max(0.0, (-3.0) - position.y);
    float2 shift = (_877.skySun.xz * depth) * 0.4199999868869781494140625;
    float param = 0.06800000369548797607421875;
    float2 a = noiseMap.sample(noiseMapSmplr, ((ground(param, _877, offset) + (shift * 0.06800000369548797607421875)) + (float2(0.01200000010430812835693359375, -0.014999999664723873138427734375) * _877.time))).xw;
    float param_1 = 0.11200000345706939697265625;
    float2 b = noiseMap.sample(noiseMapSmplr, ((ground(param_1, _877, offset) + (shift * 0.11200000345706939697265625)) + (float2(-0.01600000075995922088623046875, 0.02099999971687793731689453125) * _877.time))).wx;
    float web = 1.0 - smoothstep(0.0, 0.12999999523162841796875, abs((a.x - b.x) + ((a.y - b.y) * 0.4099999964237213134765625)));
    float pool = (((web * visible) * fast::max(n.y, 0.0)) * daylight(_877)) * (1.0 - weather.x);
    return (exp(float3(0.1640000045299530029296875, 0.085000000894069671630859375, 0.0599999986588954925537109375) * (-depth)) * float3(0.769999980926513671875, 0.87000000476837158203125, 0.89999997615814208984375)) * (0.819999992847442626953125 + (0.540000021457672119140625 * pool));
}

static inline __attribute__((always_inline))
int shopStock(thread float4& tint)
{
    int3 rgb = int3(round(tint.xyz * 255.0));
    bool _7887 = rgb.x == 63;
    bool _7894;
    if (_7887)
    {
        _7894 = rgb.y == 94;
    }
    else
    {
        _7894 = _7887;
    }
    bool _7901;
    if (_7894)
    {
        _7901 = rgb.z >= 96;
    }
    else
    {
        _7901 = _7894;
    }
    bool _7908;
    if (_7901)
    {
        _7908 = rgb.z <= 113;
    }
    else
    {
        _7908 = _7901;
    }
    if (_7908)
    {
        return rgb.z - 96;
    }
    return 0;
}

static inline __attribute__((always_inline))
float edgeInk(thread const float& _distance, thread float& pen)
{
    return fast::clamp(0.5 - (_distance / pen), 0.0, 1.0);
}

static inline __attribute__((always_inline))
float panel(thread const float2& p, thread const float& x, thread const float& y, thread const float& w, thread const float& h, thread float& pen)
{
    float2 d = abs(p - float2(x, y)) - (float2(w, h) * 0.5);
    float param = fast::max(d.x, d.y);
    return edgeInk(param, pen);
}

static inline __attribute__((always_inline))
float3 library(thread const float2& p, thread const float3& wall, thread float& pen)
{
    float2 cell = p * float2(10.0, 2.5);
    float2 param = floor(cell);
    float pick = grain(param);
    float2 box = fract(cell);
    float3 book = mix(float3(0.100000001490116119384765625, 0.300000011920928955078125, 0.319999992847442626953125), mix(float3(0.689999997615814208984375, 0.180000007152557373046875, 0.07400000095367431640625), float3(0.910000026226043701171875, 0.839999973773956298828125, 0.680000007152557373046875), float3(pick)), float3(fract(4.0 * pick)));
    float param_1 = box.y - 0.23999999463558197021484375;
    float param_2 = 0.0350000001490116119384765625;
    float param_3 = pen * 2.5;
    book *= ((0.75 + (0.25 * box.x)) + (0.4799999892711639404296875 * stripe(param_1, param_2, param_3)));
    float param_4 = fast::max(abs(box.x - 0.5) - 0.439999997615814208984375, (box.y - 0.4900000095367431640625) - (pick * 0.4000000059604644775390625)) * 0.14000000059604644775390625;
    float3 shelf = mix(float3(0.026000000536441802978515625, 0.03599999845027923583984375, 0.0430000014603137969970703125), book, float3(edgeInk(param_4, pen)));
    float param_5 = mod(p.x, 1.0) - 0.0460000000894069671630859375;
    float param_6 = (0.4000000059604644775390625 * box.y) - 0.0419999994337558746337890625;
    shelf = mix(shelf, float3(0.4799999892711639404296875, 0.2800000011920928955078125, 0.12999999523162841796875), float3(fast::max(edgeInk(param_5, pen), edgeInk(param_6, pen))));
    shelf *= (0.60000002384185791015625 + (0.4000000059604644775390625 * smoothstep(0.0, 0.3300000131130218505859375, 1.0 - box.y)));
    float2 param_7 = p;
    float param_8 = 0.0;
    float param_9 = 1.12000000476837158203125;
    float param_10 = 4.0;
    float param_11 = 2.2400000095367431640625;
    return mix(wall, shelf, float3(panel(param_7, param_8, param_9, param_10, param_11, pen)));
}

static inline __attribute__((always_inline))
float3 printFrame(thread const float2& p, thread float3& wall, thread float& pen)
{
    float3 paint_1 = mix(float3(0.980000019073486328125, 0.680000007152557373046875, 0.38999998569488525390625), float3(0.2199999988079071044921875, 0.5299999713897705078125, 0.60000002384185791015625), float3(p.y + 0.2199999988079071044921875));
    float param = length(p - float2(-0.1500000059604644775390625, 0.104999996721744537353515625)) - 0.082999996840953826904296875;
    paint_1 = mix(paint_1, float3(1.0, 0.910000026226043701171875, 0.550000011920928955078125), float3(edgeInk(param, pen)));
    float param_1 = (p.y - (abs(p.x + 0.10999999940395355224609375) * 0.4799999892711639404296875)) + 0.119999997317790985107421875;
    paint_1 = mix(paint_1, float3(0.0540000014007091522216796875, 0.2199999988079071044921875, 0.23999999463558197021484375), float3(edgeInk(param_1, pen)));
    float param_2 = p.y + 0.068999998271465301513671875;
    paint_1 = mix(paint_1, float3(0.189999997615814208984375, 0.4099999964237213134765625, 0.4600000083446502685546875), float3(edgeInk(param_2, pen)));
    float param_3 = (p.y + 0.20000000298023223876953125) + (0.37999999523162841796875 * p.x);
    paint_1 = mix(paint_1, float3(0.026000000536441802978515625, 0.03599999845027923583984375, 0.0430000014603137969970703125), float3(edgeInk(param_3, pen)));
    float2 param_4 = p;
    float param_5 = 0.02999999932944774627685546875;
    float param_6 = -0.046999998390674591064453125;
    float param_7 = 0.910000026226043701171875;
    float param_8 = 0.7400000095367431640625;
    wall *= (1.0 - (0.37999999523162841796875 * panel(param_4, param_5, param_6, param_7, param_8, pen)));
    float2 param_9 = p;
    float param_10 = 0.0;
    float param_11 = 0.0;
    float param_12 = 0.920000016689300537109375;
    float param_13 = 0.7400000095367431640625;
    wall = mix(wall, float3(0.119999997317790985107421875, 0.070000000298023223876953125, 0.0324999988079071044921875), float3(panel(param_9, param_10, param_11, param_12, param_13, pen)));
    float2 param_14 = p;
    float param_15 = 0.0;
    float param_16 = 0.0;
    float param_17 = 0.86000001430511474609375;
    float param_18 = 0.680000007152557373046875;
    wall = mix(wall, float3(0.910000026226043701171875, 0.839999973773956298828125, 0.680000007152557373046875), float3(panel(param_14, param_15, param_16, param_17, param_18, pen)));
    float2 param_19 = p;
    float param_20 = 0.0;
    float param_21 = 0.0;
    float param_22 = 0.7400000095367431640625;
    float param_23 = 0.560000002384185791015625;
    return mix(wall, paint_1, float3(panel(param_19, param_20, param_21, param_22, param_23, pen)));
}

static inline __attribute__((always_inline))
float3 herb(thread const float2& p, thread float3& base, thread float& pen)
{
    float2 leaf = float2(abs(p.x) - 0.0670000016689300537109375, p.y - 0.24500000476837158203125);
    float2 blade = float2x2(float2(0.800000011920928955078125, 0.60000002384185791015625), float2(-0.60000002384185791015625, 0.800000011920928955078125)) * (leaf * float2(1.0, -1.0));
    float2 param = p;
    float param_1 = 0.0;
    float param_2 = 0.23999999463558197021484375;
    float param_3 = 0.01200000010430812835693359375;
    float param_4 = 0.23000000417232513427734375;
    float stem = panel(param, param_1, param_2, param_3, param_4, pen);
    float param_5 = length(blade * float2(0.449999988079071044921875, 1.0)) - 0.0439999997615814208984375;
    float param_6 = length(float2(p.x - 0.0170000009238719940185546875, (p.y - 0.3400000035762786865234375) * 0.4600000083446502685546875)) - 0.04500000178813934326171875;
    float leaves = fast::max(edgeInk(param_5, pen), edgeInk(param_6, pen));
    base = mix(base, float3(0.07400000095367431640625, 0.23999999463558197021484375, 0.119999997317790985107421875), float3(fast::max(leaves, stem)));
    float2 param_7 = p;
    float param_8 = 0.0;
    float param_9 = 0.078000001609325408935546875;
    float param_10 = 0.15899999439716339111328125 + (p.y * 0.2700000107288360595703125);
    float param_11 = 0.15600000321865081787109375;
    float pot = panel(param_7, param_8, param_9, param_10, param_11, pen);
    base = mix(base, float3(0.689999997615814208984375, 0.180000007152557373046875, 0.07400000095367431640625) * (1.0 - (p.x * 2.400000095367431640625)), float3(pot));
    float2 param_12 = p;
    float param_13 = 0.0;
    float param_14 = 0.15899999439716339111328125;
    float param_15 = 0.2249999940395355224609375;
    float param_16 = 0.0320000015199184417724609375;
    return mix(base, float3(0.4799999892711639404296875, 0.2800000011920928955078125, 0.12999999523162841796875), float3(panel(param_12, param_13, param_14, param_15, param_16, pen)));
}

static inline __attribute__((always_inline))
float3 kitchenette(thread const float2& p, thread float3& wall, thread const float3& paint_1, thread float& pen)
{
    float2 cell = float2(mod(p.x, 0.5299999713897705078125) - 0.26499998569488525390625, p.y);
    float2 param = cell;
    float param_1 = 0.0;
    float param_2 = 0.439999997615814208984375;
    float param_3 = 0.519999980926513671875;
    float param_4 = 0.87999999523162841796875;
    float2 param_5 = cell;
    float param_6 = 0.0;
    float param_7 = 2.0099999904632568359375;
    float param_8 = 0.519999980926513671875;
    float param_9 = 0.810000002384185791015625;
    float door = fast::max(panel(param, param_1, param_2, param_3, param_4, pen), panel(param_5, param_6, param_7, param_8, param_9, pen));
    float3 shade = paint_1 * (0.660000026226043701171875 + (0.3400000035762786865234375 * step(0.0599999986588954925537109375, mod(p.y, 0.7799999713897705078125))));
    wall = mix(wall, shade, float3(door));
    float2 param_10 = cell;
    float param_11 = -0.17700000107288360595703125;
    float param_12 = 1.2000000476837158203125;
    float param_13 = 0.02700000070035457611083984375;
    float param_14 = 1.12999999523162841796875;
    wall = mix(wall, float3(0.4799999892711639404296875, 0.2800000011920928955078125, 0.12999999523162841796875), float3(panel(param_10, param_11, param_12, param_13, param_14, pen) * door));
    float2 grout = abs(fract(p * float2(4.0, 8.0)) - float2(0.5));
    float param_15 = (0.4699999988079071044921875 - fast::max(grout.x, grout.y)) * 0.1500000059604644775390625;
    float joint = edgeInk(param_15, pen);
    float2 param_16 = p;
    float param_17 = 0.0;
    float param_18 = 1.2599999904632568359375;
    float param_19 = 4.599999904632568359375;
    float param_20 = 0.689999997615814208984375;
    wall *= (1.0 - ((0.180000007152557373046875 * joint) * panel(param_16, param_17, param_18, param_19, param_20, pen)));
    wall *= (0.560000002384185791015625 + (0.439999997615814208984375 * smoothstep(0.0, 0.300000011920928955078125, (1.61000001430511474609375 - p.y) + door)));
    float2 param_21 = p;
    float param_22 = 0.0;
    float param_23 = 0.910000026226043701171875;
    float param_24 = 5.0;
    float param_25 = 0.083999998867511749267578125;
    wall = mix(wall, float3(0.4799999892711639404296875, 0.2800000011920928955078125, 0.12999999523162841796875), float3(panel(param_21, param_22, param_23, param_24, param_25, pen)));
    float2 tap = p - float2(-0.319999992847442626953125, 1.17999994754791259765625);
    float param_26 = abs(length(tap) - 0.1019999980926513671875) - 0.0170000009238719940185546875;
    float arc = edgeInk(param_26, pen) * step(0.0, tap.y);
    float2 param_27 = tap;
    float param_28 = -0.1019999980926513671875;
    float param_29 = -0.114000000059604644775390625;
    float param_30 = 0.034000001847743988037109375;
    float param_31 = 0.23999999463558197021484375;
    wall = mix(wall, float3(0.026000000536441802978515625, 0.03599999845027923583984375, 0.0430000014603137969970703125), float3(fast::max(arc, panel(param_27, param_28, param_29, param_30, param_31, pen))));
    float2 param_32 = p - float2(0.4099999964237213134765625, 0.9509999752044677734375);
    float3 param_33 = wall;
    float3 _7352 = herb(param_32, param_33, pen);
    return _7352;
}

static inline __attribute__((always_inline))
float3 showroom(thread const float2& p, thread float3& wall, thread const float3& paint_1, thread const int& stock, thread float& pen)
{
    if (stock == 10)
    {
        float2 param = float2(mod(p.x + 2.0, 4.0) - 2.0, p.y);
        float3 param_1 = wall;
        return library(param, param_1, pen);
    }
    if ((stock == 17) || (stock == 0))
    {
        float2 param_2 = p - float2(0.0, 1.769999980926513671875);
        float3 param_3 = wall;
        float3 _7948 = printFrame(param_2, param_3, pen);
        return _7948;
    }
    if ((((stock == 6) || (stock == 7)) || (stock == 11)) || (stock == 16))
    {
        float2 param_4 = p;
        float3 param_5 = wall;
        float3 param_6 = paint_1;
        float3 _7969 = kitchenette(param_4, param_5, param_6, pen);
        return _7969;
    }
    if (p.y > 2.4500000476837158203125)
    {
        return wall;
    }
    if (stock == 9)
    {
        float2 q = float2(mod(p.x + 1.019999980926513671875, 2.03999996185302734375) - 1.019999980926513671875, p.y - 1.11000001430511474609375);
        float2 rim = float2(abs(q.x) - 0.579999983310699462890625, q.y);
        float param_7 = abs(length(rim) - 0.3400000035762786865234375) - 0.0280000008642673492431640625;
        float wheel = edgeInk(param_7, pen);
        float param_8 = length(rim) - 0.039999999105930328369140625;
        wall = mix(wall, float3(0.026000000536441802978515625, 0.03599999845027923583984375, 0.0430000014603137969970703125), float3(fast::max(wheel, edgeInk(param_8, pen))));
        float2 param_9 = float2((q.x - 0.579999983310699462890625) + (0.2899999916553497314453125 * q.y), q.y);
        float param_10 = 0.0;
        float param_11 = 0.3269999921321868896484375;
        float param_12 = 0.0439999997615814208984375;
        float param_13 = 0.689999997615814208984375;
        float fork = panel(param_9, param_10, param_11, param_12, param_13, pen);
        float2 param_14 = float2(abs((q.x - 0.23999999463558197021484375) + (0.2700000107288360595703125 * q.y)) - 0.3400000035762786865234375, q.y);
        float param_15 = 0.0;
        float param_16 = 0.2199999988079071044921875;
        float param_17 = 0.054999999701976776123046875;
        float param_18 = 0.439999997615814208984375;
        float frame = panel(param_14, param_15, param_16, param_17, param_18, pen);
        float2 param_19 = q;
        float param_20 = 0.119999997317790985107421875;
        float param_21 = 0.448000013828277587890625;
        float param_22 = 0.75;
        float param_23 = 0.0500000007450580596923828125;
        frame = fast::max(frame, panel(param_19, param_20, param_21, param_22, param_23, pen));
        float2 param_24 = q;
        float param_25 = -0.2800000011920928955078125;
        float param_26 = 0.0;
        float param_27 = 0.550000011920928955078125;
        float param_28 = 0.0439999997615814208984375;
        frame = fast::max(frame, panel(param_24, param_25, param_26, param_27, param_28, pen));
        float2 param_29 = float2(q.x - (0.86000001430511474609375 * q.y), q.y);
        float param_30 = -0.579999983310699462890625;
        float param_31 = 0.2269999980926513671875;
        float param_32 = 0.041000001132488250732421875;
        float param_33 = 0.453999996185302734375;
        frame = fast::max(frame, panel(param_29, param_30, param_31, param_32, param_33, pen));
        return mix(wall, float3(0.689999997615814208984375, 0.180000007152557373046875, 0.07400000095367431640625), float3(fast::max(frame, fork)));
    }
    float2 gap = float2((stock == 5) ? 0.62999999523162841796875 : 0.4699999988079071044921875, 0.43900001049041748046875);
    float2 cell = float2(p.x, p.y - 1.0729999542236328125) / gap;
    float2 q_1 = (fract(cell) - float2(0.5, 0.0)) * gap;
    float2 param_34 = floor(cell);
    float pick = grain(param_34);
    float param_35 = q_1.y - 0.03599999845027923583984375;
    wall = mix(wall, float3(0.4799999892711639404296875, 0.2800000011920928955078125, 0.12999999523162841796875), float3(edgeInk(param_35, pen)));
    bool _8142 = pick < 0.180000007152557373046875;
    bool _8150;
    if (!_8142)
    {
        _8150 = p.y < 1.0889999866485595703125;
    }
    else
    {
        _8150 = _8142;
    }
    if (_8150)
    {
        return wall;
    }
    float3 dye = mix(paint_1, mix(float3(0.689999997615814208984375, 0.180000007152557373046875, 0.07400000095367431640625), float3(0.910000026226043701171875, 0.839999973773956298828125, 0.680000007152557373046875), float3(pick)), float3(fract(4.0 * pick)));
    if (stock <= 4)
    {
        float2 lens = float2(abs(q_1.x) - 0.07400000095367431640625, 1.309999942779541015625 * (q_1.y - 0.20499999821186065673828125));
        float d = length(lens);
        float2 param_36 = q_1;
        float param_37 = 0.0;
        float param_38 = 0.107000000774860382080078125;
        float param_39 = 0.034000001847743988037109375;
        float param_40 = 0.14900000393390655517578125;
        wall = mix(wall, float3(0.4799999892711639404296875, 0.2800000011920928955078125, 0.12999999523162841796875), float3(panel(param_36, param_37, param_38, param_39, param_40, pen)));
        float param_41 = d - 0.063000001013278961181640625;
        wall = mix(wall, dye, float3(edgeInk(param_41, pen)));
        float param_42 = abs(d - 0.0610000006854534149169921875) - 0.01400000043213367462158203125;
        float2 param_43 = q_1;
        float param_44 = 0.0;
        float param_45 = 0.2199999988079071044921875;
        float param_46 = 0.032999999821186065673828125;
        float param_47 = 0.026000000536441802978515625;
        return mix(wall, float3(0.026000000536441802978515625, 0.03599999845027923583984375, 0.0430000014603137969970703125), float3(fast::max(edgeInk(param_42, pen), panel(param_43, param_44, param_45, param_46, param_47, pen))));
    }
    if (stock == 5)
    {
        float param_48 = length((q_1 - float2(-0.0199999995529651641845703125, 0.1040000021457672119140625)) * float2(0.3269999921321868896484375, 1.0)) - 0.070000000298023223876953125;
        float toe = edgeInk(param_48, pen);
        float2 param_49 = float2(q_1.x - (0.4000000059604644775390625 * q_1.y), q_1.y);
        float param_50 = 0.037000000476837158203125;
        float param_51 = 0.1689999997615814208984375;
        float param_52 = 0.16300000250339508056640625;
        float param_53 = 0.15899999439716339111328125;
        float ankle = panel(param_49, param_50, param_51, param_52, param_53, pen);
        wall = mix(wall, dye, float3(fast::max(toe, ankle)));
        float2 param_54 = q_1;
        float param_55 = 0.0;
        float param_56 = 0.061999998986721038818359375;
        float param_57 = 0.43900001049041748046875;
        float param_58 = 0.0350000001490116119384765625;
        return mix(wall, float3(0.026000000536441802978515625, 0.03599999845027923583984375, 0.0430000014603137969970703125), float3(panel(param_54, param_55, param_56, param_57, param_58, pen)));
    }
    if (((stock == 8) || (stock == 13)) || (stock == 15))
    {
        float2 fruit = float2(q_1.x * ((stock == 8) ? 0.62000000476837158203125 : 1.0), q_1.y - 0.15600000321865081787109375);
        float param_59 = length(fruit) - 0.10999999940395355224609375;
        return mix(wall, mix(float3(0.689999997615814208984375, 0.180000007152557373046875, 0.07400000095367431640625), float3(1.0, 0.709999978542327880859375, 0.25), float3(pick)), float3(edgeInk(param_59, pen)));
    }
    float2 param_60 = q_1;
    float param_61 = 0.0;
    float param_62 = 0.15299999713897705078125;
    float param_63 = 0.11699999868869781494140625;
    float param_64 = 0.0540000014007091522216796875;
    float label = panel(param_60, param_61, param_62, param_63, param_64, pen);
    float2 param_65 = q_1;
    float param_66 = 0.0;
    float param_67 = 0.16500000655651092529296875;
    float param_68 = 0.3400000035762786865234375;
    float param_69 = 0.24500000476837158203125;
    wall = mix(wall, dye, float3(panel(param_65, param_66, param_67, param_68, param_69, pen)));
    return mix(wall, float3(0.910000026226043701171875, 0.839999973773956298828125, 0.680000007152557373046875), float3(label));
}

static inline __attribute__((always_inline))
float3 counter(thread float2& p, thread float3& wall, thread const float3& paint_1, thread float& pen)
{
    float2 drawer = float2(mod(p.x, 0.60000002384185791015625) - 0.300000011920928955078125, p.y);
    float param = p.y - 0.9900000095367431640625;
    wall = mix(wall, paint_1 * 0.4600000083446502685546875, float3(edgeInk(param, pen)));
    float2 param_1 = drawer;
    float param_2 = 0.0;
    float param_3 = 0.579999983310699462890625;
    float param_4 = 0.555000007152557373046875;
    float param_5 = 0.7400000095367431640625;
    wall = mix(wall, paint_1, float3(panel(param_1, param_2, param_3, param_4, param_5, pen)));
    float2 param_6 = drawer;
    float param_7 = 0.0;
    float param_8 = 0.85000002384185791015625;
    float param_9 = 0.1599999964237213134765625;
    float param_10 = 0.048000000417232513427734375;
    wall = mix(wall, float3(0.4799999892711639404296875, 0.2800000011920928955078125, 0.12999999523162841796875), float3(panel(param_6, param_7, param_8, param_9, param_10, pen)));
    float param_11 = abs(p.y - 1.0) - 0.0500000007450580596923828125;
    wall = mix(wall, float3(0.624000012874603271484375, 0.3639999926090240478515625, 0.1689999997615814208984375), float3(edgeInk(param_11, pen)));
    p.x = mod(p.x + 1.5299999713897705078125, 3.059999942779541015625) - 1.5299999713897705078125;
    float jar = floor(p.x * 5.0);
    float height = 0.20000000298023223876953125 + (0.085000000894069671630859375 * jar);
    float2 at = float2((fract(p.x * 5.0) * 0.20000000298023223876953125) - 0.100000001490116119384765625, p.y - 1.0499999523162841796875);
    if ((jar >= 0.0) && (jar <= 2.0))
    {
        float2 param_12 = at;
        float param_13 = 0.0;
        float param_14 = 0.5 * height;
        float param_15 = 0.15800000727176666259765625;
        float param_16 = height;
        wall = mix(wall, float3(0.910000026226043701171875, 0.839999973773956298828125, 0.680000007152557373046875) * ((0.60000002384185791015625 + (0.23000000417232513427734375 * jar)) - (2.0 * at.x)), float3(panel(param_12, param_13, param_14, param_15, param_16, pen)));
        float2 param_17 = at;
        float param_18 = 0.0;
        float param_19 = height;
        float param_20 = 0.17000000178813934326171875;
        float param_21 = 0.0309999994933605194091796875;
        wall = mix(wall, float3(0.026000000536441802978515625, 0.03599999845027923583984375, 0.0430000014603137969970703125), float3(panel(param_17, param_18, param_19, param_20, param_21, pen)));
        float2 param_22 = at;
        float param_23 = 0.0;
        float param_24 = 0.5 * height;
        float param_25 = 0.10999999940395355224609375;
        float param_26 = 0.070000000298023223876953125;
        wall = mix(wall, float3(0.689999997615814208984375, 0.180000007152557373046875, 0.07400000095367431640625), float3(panel(param_22, param_23, param_24, param_25, param_26, pen)));
    }
    float2 param_27 = p - float2(-0.829999983310699462890625, 1.0499999523162841796875);
    float3 param_28 = wall;
    float3 _7873 = herb(param_27, param_28, pen);
    return _7873;
}

static inline __attribute__((always_inline))
float3 furniture(thread float2& p, thread float3& wall, thread const int& style, thread const float3& paint_1, thread float& pen)
{
    if (style == 0)
    {
        float2 param = abs(p);
        float param_1 = 0.939999997615814208984375;
        float param_2 = 0.093000002205371856689453125;
        float param_3 = 0.064000003039836883544921875;
        float param_4 = 0.18600000441074371337890625;
        wall = mix(wall, float3(0.16799999773502349853515625, 0.097999997437000274658203125, 0.0454999990761280059814453125), float3(panel(param, param_1, param_2, param_3, param_4, pen)));
        float2 param_5 = p;
        float param_6 = 0.0;
        float param_7 = 0.579999983310699462890625;
        float param_8 = 2.2599999904632568359375;
        float param_9 = 0.9700000286102294921875 - (0.1500000059604644775390625 * smoothstep(0.949999988079071044921875, 1.13999998569488525390625, abs(p.x)));
        wall = mix(wall, paint_1 * 0.5099999904632568359375, float3(panel(param_5, param_6, param_7, param_8, param_9, pen)));
        float2 param_10 = abs(p);
        float param_11 = 0.5;
        float param_12 = 0.839999973773956298828125;
        float param_13 = 0.980000019073486328125;
        float param_14 = 0.4600000083446502685546875;
        wall = mix(wall, paint_1, float3(panel(param_10, param_11, param_12, param_13, param_14, pen)));
        float2 q = float2(abs(p.x) - 0.519999980926513671875, p.y - 0.87000000476837158203125);
        float2 param_15 = float2x2(float2(0.939999997615814208984375, -0.3400000035762786865234375), float2(0.3400000035762786865234375, 0.939999997615814208984375)) * q;
        float param_16 = 0.0;
        float param_17 = 0.0;
        float param_18 = 0.4600000083446502685546875;
        float param_19 = 0.4600000083446502685546875;
        float cushion = panel(param_15, param_16, param_17, param_18, param_19, pen);
        wall = mix(wall, select(float3(0.910000026226043701171875, 0.839999973773956298828125, 0.680000007152557373046875), float3(0.689999997615814208984375, 0.180000007152557373046875, 0.07400000095367431640625), bool3(p.x < 0.0)) * (1.0 - (1.60000002384185791015625 * dot(q, q))), float3(cushion));
        float2 param_20 = p;
        float param_21 = 0.0;
        float param_22 = 0.4799999892711639404296875;
        float param_23 = 2.25;
        float param_24 = 0.3499999940395355224609375;
        float2 param_25 = abs(p);
        float param_26 = 1.0099999904632568359375;
        float param_27 = 0.62000000476837158203125;
        float param_28 = 0.2199999988079071044921875;
        float param_29 = 0.430000007152557373046875;
        return mix(wall, paint_1, float3(fast::max(panel(param_20, param_21, param_22, param_23, param_24, pen), panel(param_25, param_26, param_27, param_28, param_29, pen))));
    }
    if (style == 2)
    {
        float2 leg = float2(abs(p.x) + (0.20000000298023223876953125 * p.y), p.y);
        float2 param_30 = leg;
        float param_31 = 0.4900000095367431640625;
        float param_32 = 0.829999983310699462890625;
        float param_33 = 0.0610000006854534149169921875;
        float param_34 = 1.65999996662139892578125;
        float2 param_35 = p;
        float param_36 = 0.0;
        float param_37 = 1.14999997615814208984375;
        float param_38 = 0.083999998867511749267578125;
        float param_39 = 2.2999999523162841796875;
        wall = mix(wall, float3(0.4799999892711639404296875, 0.2800000011920928955078125, 0.12999999523162841796875), float3(fast::max(panel(param_30, param_31, param_32, param_33, param_34, pen), panel(param_35, param_36, param_37, param_38, param_39, pen))));
        float2 param_40 = p;
        float param_41 = 0.0;
        float param_42 = 1.0160000324249267578125;
        float param_43 = 1.12000000476837158203125;
        float param_44 = 0.0579999983310699462890625;
        wall = mix(wall, float3(0.3359999954700469970703125, 0.19599999487400054931640625, 0.090999998152256011962890625), float3(panel(param_40, param_41, param_42, param_43, param_44, pen)));
        float2 canvas = p - float2(0.0, 1.414000034332275390625);
        float param_45 = length(canvas - float2(0.10999999940395355224609375, 0.07999999821186065673828125)) - 0.1599999964237213134765625;
        float3 pigment = mix(float3(0.910000026226043701171875, 0.839999973773956298828125, 0.680000007152557373046875), float3(0.689999997615814208984375, 0.180000007152557373046875, 0.07400000095367431640625), float3(edgeInk(param_45, pen)));
        float param_46 = (canvas.y + 0.119999997317790985107421875) - (0.2700000107288360595703125 * canvas.x);
        pigment = mix(pigment, paint_1, float3(edgeInk(param_46, pen)));
        float param_47 = (canvas.y + 0.25) + (0.37000000476837158203125 * canvas.x);
        pigment = mix(pigment, float3(0.026000000536441802978515625, 0.03599999845027923583984375, 0.0430000014603137969970703125), float3(edgeInk(param_47, pen)));
        float2 param_48 = canvas;
        float param_49 = 0.0;
        float param_50 = 0.0;
        float param_51 = 0.910000026226043701171875;
        float param_52 = 0.7400000095367431640625;
        return mix(wall, pigment, float3(panel(param_48, param_49, param_50, param_51, param_52, pen)));
    }
    float2 param_53 = abs(p);
    float param_54 = 0.839999973773956298828125;
    float param_55 = 0.4199999868869781494140625;
    float param_56 = 0.054999999701976776123046875;
    float param_57 = 0.839999973773956298828125;
    wall = mix(wall, float3(0.026000000536441802978515625, 0.03599999845027923583984375, 0.0430000014603137969970703125), float3(panel(param_53, param_54, param_55, param_56, param_57, pen)));
    float2 param_58 = p;
    float param_59 = 0.0;
    float param_60 = 0.767000019550323486328125;
    float param_61 = 1.78999996185302734375;
    float param_62 = 0.08699999749660491943359375;
    wall = mix(wall, float3(0.026000000536441802978515625, 0.03599999845027923583984375, 0.0430000014603137969970703125), float3(panel(param_58, param_59, param_60, param_61, param_62, pen)));
    float2 param_63 = p;
    float param_64 = 0.0;
    float param_65 = 0.839999973773956298828125;
    float param_66 = 1.86000001430511474609375;
    float param_67 = 0.1040000021457672119140625;
    wall = mix(wall, float3(0.6480000019073486328125, 0.3779999911785125732421875, 0.1755000054836273193359375), float3(panel(param_63, param_64, param_65, param_66, param_67, pen)));
    if (style == 1)
    {
        float2 bowl = p - float2(0.039999999105930328369140625, 1.02400004863739013671875);
        float param_68 = length(bowl - float2(-0.05099999904632568359375, 0.0280000008642673492431640625)) - 0.064999997615814208984375;
        wall = mix(wall, float3(0.689999997615814208984375, 0.180000007152557373046875, 0.07400000095367431640625), float3(edgeInk(param_68, pen)));
        float param_69 = length(bowl - float2(0.05900000035762786865234375, 0.0170000009238719940185546875)) - 0.068999998271465301513671875;
        wall = mix(wall, float3(0.949999988079071044921875, 0.4900000095367431640625, 0.07999999821186065673828125), float3(edgeInk(param_69, pen)));
        float rim = fast::max(length(bowl * float2(1.0, 1.59000003337860107421875)) - 0.20999999344348907470703125, bowl.y);
        float param_70 = rim;
        return mix(wall, float3(0.910000026226043701171875, 0.839999973773956298828125, 0.680000007152557373046875) * (0.87999999523162841796875 + bowl.x), float3(edgeInk(param_70, pen)));
    }
    p.x += 0.2199999988079071044921875;
    float2 param_71 = p;
    float param_72 = 0.0;
    float param_73 = 1.03999996185302734375;
    float param_74 = 0.0719999969005584716796875;
    float param_75 = 0.300000011920928955078125;
    float2 param_76 = p;
    float param_77 = 0.0;
    float param_78 = 1.32000005245208740234375;
    float param_79 = 0.63999998569488525390625;
    float param_80 = 0.4099999964237213134765625;
    wall = mix(wall, float3(0.026000000536441802978515625, 0.03599999845027923583984375, 0.0430000014603137969970703125), float3(fast::max(panel(param_71, param_72, param_73, param_74, param_75, pen), panel(param_76, param_77, param_78, param_79, param_80, pen))));
    float2 param_81 = p;
    float param_82 = 0.0;
    float param_83 = 0.9110000133514404296875;
    float param_84 = 0.310000002384185791015625;
    float param_85 = 0.0430000014603137969970703125;
    wall = mix(wall, float3(0.039999999105930328369140625), float3(panel(param_81, param_82, param_83, param_84, param_85, pen)));
    float2 param_86 = p;
    float param_87 = 0.0;
    float param_88 = 1.32400000095367431640625;
    float param_89 = 0.589999973773956298828125;
    float param_90 = 0.3499999940395355224609375;
    wall = mix(wall, float3(0.10999999940395355224609375, 0.37000000476837158203125, 0.4699999988079071044921875) * (1.7999999523162841796875 - (0.579999983310699462890625 * p.y)), float3(panel(param_86, param_87, param_88, param_89, param_90, pen)));
    float2 param_91 = p - float2(0.660000026226043701171875, 0.892000019550323486328125);
    float3 param_92 = wall;
    float3 _7728 = herb(param_91, param_92, pen);
    return _7728;
}

static inline __attribute__((always_inline))
float3 roomBody(thread const float2& p, thread const float2& ray, thread const float2& size, thread const float& high, thread const float& seed, thread const float3& wood, thread const int& style, thread const bool& shop, thread float& pen, thread float4& tint)
{
    float halfSpan = fast::max(1.480000019073486328125, (0.5 * size.x) + 0.7400000095367431640625);
    float depth = 1.7000000476837158203125 + (seed * 0.4799999892711639404296875);
    float _8362;
    if (ray.y > 0.0)
    {
        _8362 = high - p.y;
    }
    else
    {
        _8362 = p.y;
    }
    float2 gap = float2(halfSpan - (sign(ray.x) * p.x), _8362);
    float2 exitAt = gap / fast::max(abs(ray), float2(9.9999997473787516355514526367188e-05));
    float t = fast::min(depth, fast::min(exitAt.x, exitAt.y));
    float2 q = p + (ray * t);
    float3 wall = mix(float3(0.910000026226043701171875, 0.839999973773956298828125, 0.680000007152557373046875), float3(0.430000007152557373046875, 0.61000001430511474609375, 0.569999992847442626953125), float3(fract(seed * 3.4300000667572021484375)));
    if (t == depth)
    {
        if (shop)
        {
            float2 param = q;
            float3 param_1 = wall;
            float3 param_2 = wood;
            int param_3 = shopStock(tint);
            float3 _8418 = showroom(param, param_1, param_2, param_3, pen);
            wall = _8418;
        }
        else
        {
            if (style == 0)
            {
                float2 param_4 = q - float2(-0.119999997317790985107421875, 1.769999980926513671875);
                float3 param_5 = wall;
                float3 _8431 = printFrame(param_4, param_5, pen);
                wall = _8431;
            }
            else
            {
                if (style == 1)
                {
                    float2 param_6 = q;
                    float3 param_7 = wall;
                    float3 param_8 = wood;
                    float3 _8443 = kitchenette(param_6, param_7, param_8, pen);
                    wall = _8443;
                }
                else
                {
                    float2 shelves = q;
                    if (style == 2)
                    {
                        shelves.x -= 2.4200000762939453125;
                    }
                    float2 param_9 = shelves;
                    float3 param_10 = wall;
                    wall = library(param_9, param_10, pen);
                }
            }
        }
        wall *= (0.689999997615814208984375 + (0.310000002384185791015625 * smoothstep(0.0, 1.64999997615814208984375, q.y)));
        wall *= (0.5 + (0.5 * smoothstep(0.0, 0.569999992847442626953125, fast::min(halfSpan - abs(q.x), high - q.y))));
    }
    else
    {
        if (exitAt.x < exitAt.y)
        {
            wall *= ((0.540000021457672119140625 + (0.189999997615814208984375 * t)) * (0.560000002384185791015625 + (0.439999997615814208984375 * smoothstep(0.0, 0.3400000035762786865234375, depth - t))));
            wall = mix(wood * 0.4000000059604644775390625, wall, float3(smoothstep(0.839999973773956298828125, 0.87999999523162841796875, q.y)));
            if (style != 0)
            {
                float2 param_11 = float2(t - 0.87000000476837158203125, q.y - 1.62999999523162841796875);
                float3 param_12 = wall;
                float3 _8525 = printFrame(param_11, param_12, pen);
                wall = _8525;
            }
        }
        else
        {
            if (ray.y > 0.0)
            {
                wall = float3(0.910000026226043701171875, 0.839999973773956298828125, 0.680000007152557373046875) * (0.5 + (0.20000000298023223876953125 * smoothstep(0.0, 0.60000002384185791015625, depth - t)));
            }
            else
            {
                wall = (float3(0.4799999892711639404296875, 0.2800000011920928955078125, 0.12999999523162841796875) * (0.4900000095367431640625 + (0.180000007152557373046875 * fract(q.x * 4.599999904632568359375)))) * (0.4799999892711639404296875 + (0.519999980926513671875 * smoothstep(0.0, 0.17000000178813934326171875, abs(t - 0.939999997615814208984375))));
            }
        }
    }
    if (t > 0.939999997615814208984375)
    {
        float2 near = p + (ray * 0.939999997615814208984375);
        float3 _8564;
        if (shop)
        {
            float2 param_13 = near;
            float3 param_14 = wall;
            float3 param_15 = wood;
            float3 _8573 = counter(param_13, param_14, param_15, pen);
            _8564 = _8573;
        }
        else
        {
            float2 param_16 = near;
            float3 param_17 = wall;
            int param_18 = style;
            float3 param_19 = wood;
            float3 _8583 = furniture(param_16, param_17, param_18, param_19, pen);
            _8564 = _8583;
        }
        wall = _8564;
    }
    return wall * (1.0 - (0.20000000298023223876953125 * smoothstep(0.2599999904632568359375, 0.85000002384185791015625, abs(q.x - (0.1500000059604644775390625 * q.y)))));
}

static inline __attribute__((always_inline))
float3 room(thread const float3& n, thread const float3& v, thread const float2& pixel, thread const bool& lit, thread const float& night, thread const float& sky, thread const float& visible, constant Frame& _877, thread float3& sunLight, thread float3& domeLight, thread float3& stepX, thread float3& stepY, thread float2& secondary, thread float2& uv, thread float& pen, thread float4& tint)
{
    float3 width = abs(stepX) + abs(stepY);
    float2 size = float2(width.x + width.z, width.y) / fast::max(pixel, float2(9.9999999747524270787835121154785e-07));
    pen = fast::clamp(1.60000002384185791015625 * fast::max(width.x + width.z, width.y), 0.004999999888241291046142578125, 0.064999997615814208984375);
    float key = round(secondary.x / fast::max(secondary.y, 9.9999999747524270787835121154785e-07));
    float2 param = float2(key, 63.40000152587890625);
    float seed = grain(param);
    bool _8646 = size.y > 2.2999999523162841796875;
    bool _8653;
    if (_8646)
    {
        _8653 = size.x > 1.4700000286102294921875;
    }
    else
    {
        _8653 = _8646;
    }
    bool shop = _8653;
    float reverse = (fract(seed * 11.36999988555908203125) > 0.5) ? (-1.0) : 1.0;
    float3 side = float3(n.z, 0.0, -n.x) * reverse;
    float2 ray = (-float2(dot(side, v), v.y)) / float2(fast::max(dot(n, v), 0.119999997317790985107421875));
    float2 opening = ((uv - float2(0.5)) * size) * float2(reverse, 1.0);
    float sill = fast::max(0.23000000417232513427734375, 1.480000019073486328125 - (size.y * 0.4900000095367431640625));
    float2 p = opening + float2(0.0, sill + (size.y * 0.5));
    float3 wood = mix(float3(0.10999999940395355224609375, 0.3400000035762786865234375, 0.319999992847442626953125), float3(0.2199999988079071044921875, 0.3300000131130218505859375, 0.449999988079071044921875), float3(fract(seed * 9.2399997711181640625)));
    if (shop)
    {
        wood = mix(wood, float3(0.689999997615814208984375, 0.180000007152557373046875, 0.07400000095367431640625), float3(fract(seed * 23.700000762939453125) * 0.7400000095367431640625));
    }
    float high = fast::max(2.8199999332427978515625, (sill + size.y) + 0.2700000107288360595703125);
    int _8738;
    if (shop)
    {
        _8738 = (seed < 0.37999999523162841796875) ? 1 : 3;
    }
    else
    {
        _8738 = int(key) & 3;
    }
    int style = _8738;
    float2 param_1 = p;
    float2 param_2 = ray;
    float2 param_3 = size;
    float param_4 = high;
    float param_5 = seed;
    float3 param_6 = wood;
    int param_7 = style;
    bool param_8 = shop;
    float3 wall = roomBody(param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, pen, tint);
    float hanging = 1.980000019073486328125 + (0.2899999916553497314453125 * fract(seed * 7.69999980926513671875));
    float2 lamp = (p + (ray * 0.61000001430511474609375)) - float2(0.4600000083446502685546875, hanging);
    float shade = 0.0;
    if (shop)
    {
        lamp.x = mod(lamp.x + 1.059999942779541015625, 2.11999988555908203125) - 1.059999942779541015625;
    }
    else
    {
        float param_9 = fast::max(length(lamp * float2(0.86000001430511474609375, 1.10000002384185791015625)) - 0.15899999439716339111328125, (-lamp.y) - 0.0280000008642673492431640625);
        shade = edgeInk(param_9, pen);
        float cord = high - hanging;
        float2 param_10 = lamp;
        float param_11 = 0.0;
        float param_12 = 0.5 * cord;
        float param_13 = 0.017999999225139617919921875;
        float param_14 = cord;
        wall = mix(wall, float3(0.026000000536441802978515625, 0.03599999845027923583984375, 0.0430000014603137969970703125), float3(panel(param_10, param_11, param_12, param_13, param_14, pen)));
        wall = mix(wall, float3(0.910000026226043701171875, 0.839999973773956298828125, 0.680000007152557373046875), float3(shade));
    }
    float _8831;
    if (lit)
    {
        _8831 = 0.7599999904632568359375 + (0.4000000059604644775390625 * fract(seed * 7.099999904632568359375));
    }
    else
    {
        _8831 = shop ? 0.20999999344348907470703125 : 0.0;
    }
    float power = night * _8831;
    float3 bulb = mix(float3(1.559999942779541015625, 0.85000002384185791015625, 0.37000000476837158203125), float3(0.709999978542327880859375, 0.959999978542327880859375, 1.16999995708465576171875), float3(step(0.75, fract(seed * 5.309999942779541015625))));
    float halo = 1.0 / (1.0 + (2.7999999523162841796875 * dot(lamp, lamp)));
    float3 light = ((domeLight * 0.980000019073486328125) * (0.60000002384185791015625 + (0.4000000059604644775390625 * sky))) + (((sunLight * 0.12999999523162841796875) * visible) * fast::max(0.0, dot(n, float3(_877.sun))));
    float3 result = (wall * (light + ((bulb * power) * (0.540000021457672119140625 + (1.08000004291534423828125 * halo))))) + ((bulb * power) * ((shade * 1.7000000476837158203125) + (0.119999997317790985107421875 * halo)));
    float3 front = light + ((bulb * power) * 0.519999980926513671875);
    if (!shop)
    {
        float2 cloth = p + (ray * 0.189999997615814208984375);
        float hem = (0.5 * size.x) - abs(cloth.x);
        float fold = sin((hem * 63.0) + (0.839999973773956298828125 * cloth.y));
        float drop = (0.07500000298023223876953125 + (0.180000007152557373046875 * fract(seed * 4.69999980926513671875))) + (0.048000000417232513427734375 * abs(cloth.y - 1.10000002384185791015625));
        float3 curtain = mix(float3(0.910000026226043701171875, 0.839999973773956298828125, 0.680000007152557373046875), wood, float3(0.5 * fract(seed * 13.0))) * (0.7599999904632568359375 + (0.20000000298023223876953125 * fold));
        float param_15 = hem - drop;
        result = mix(result, front * curtain, float3(0.910000026226043701171875 * edgeInk(param_15, pen)));
    }
    float2 reveal = (size * 0.5) - abs(opening + (ray * 0.125));
    bool _8987 = uv.y < 0.5;
    bool _8995;
    if (_8987)
    {
        _8995 = reveal.y < reveal.x;
    }
    else
    {
        _8995 = _8987;
    }
    float3 trim = select(float3(0.4277000129222869873046875, 0.394800007343292236328125, 0.31959998607635498046875), float3(0.4799999892711639404296875, 0.2800000011920928955078125, 0.12999999523162841796875), bool3(_8995));
    float param_16 = fast::min(reveal.x, reveal.y) - 0.0280000008642673492431640625;
    result = mix(result, front * trim, float3(edgeInk(param_16, pen)));
    float2 edge = fast::min(uv, float2(1.0) - uv) * size;
    return result * (0.4600000083446502685546875 + (0.540000021457672119140625 * smoothstep(0.0, 0.085000000894069671630859375, fast::min(edge.x, edge.y))));
}

static inline __attribute__((always_inline))
float3 paneNormal(thread const float3& n, constant Frame& _877, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    float3 param = n;
    bool param_1 = false;
    Face _9041 = faceOf(param, param_1);
    Face face = _9041;
    Face param_2 = face;
    float param_3 = 0.037000000476837158203125;
    float4 bend = noiseOn(param_2, param_3, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_4 = face;
    float param_5 = 0.20999999344348907470703125;
    float4 wave = noiseOn(param_4, param_5, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    float3 param_6 = n;
    Face param_7 = face;
    float2 param_8 = ((bend.xw - float2(0.5)) * 0.1599999964237213134765625) + ((wave.xw - float2(0.5)) * 0.0350000001490116119384765625);
    return tilt(param_6, param_7, param_8);
}

static inline __attribute__((always_inline))
float3 paneColor(thread const float3& room_1, thread float3& n, thread const float3& v, thread const float& open, thread const float& visible, thread float4& weather, constant Frame& _877, thread float& thunder, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d<float> billowOld, sampler billowOldSmplr, texture2d<float> billowNew, sampler billowNewSmplr, texture2d<float> echoMap, sampler echoMapSmplr)
{
    float3 param = n;
    n = paneNormal(param, _877, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    float3 ray = reflect(-v, n);
    float3 param_1 = ray;
    float3 _9082 = skyColor(param_1, weather, _877, thunder, veil, veilLight, sunLight, domeLight, zenithLight, coverLight, airLight, noiseMap, noiseMapSmplr, billowOld, billowOldSmplr, billowNew, billowNewSmplr);
    float3 param_2 = _9082;
    float3 param_3 = ray;
    float param_4 = 0.800000011920928955078125;
    float3 param_5 = opposite(param_2, param_3, param_4, sunLight, domeLight) * mix(0.20000000298023223876953125, 1.0, open);
    float3 param_6 = ray;
    float param_7 = 0.0;
    float3 image = withEcho(param_5, param_6, param_7, _877, offset, echoMap, echoMapSmplr);
    float3 param_8 = n;
    float3 param_9 = v;
    float3 param_10 = float3(_877.sun);
    float param_11 = 0.86000001430511474609375;
    image += (((sunLight * visible) * highlight(param_8, param_9, param_10, param_11)) * 0.5);
    float param_12 = fast::max(dot(n, v), 0.0);
    return mix(room_1 * 0.62000000476837158203125, image, float3(0.0900000035762786865234375 + (0.910000026226043701171875 * fresnel(param_12))));
}

static inline __attribute__((always_inline))
float3 roomLight(thread float3& position)
{
    float2 pane = floor(float2(position.x + position.z, position.y) * float2(0.4099999964237213134765625, 0.3300000131130218505859375));
    float2 param = pane;
    float pick = grain(param);
    float3 warm = mix(float3(1.0, 0.519999980926513671875, 0.17000000178813934326171875), float3(1.0, 0.7799999713897705078125, 0.4799999892711639404296875), float3(pick));
    float2 param_1 = pane + float2(7.30000019073486328125);
    return (warm * (0.300000011920928955078125 + (0.550000011920928955078125 * grain(param_1)))) * (0.7799999713897705078125 + (0.2199999988079071044921875 * sin(position.y * 2.099999904632568359375)));
}

static inline __attribute__((always_inline))
float3 withoutGlow(thread const float3& reflected, thread const float3& lit, thread const float3& glowing)
{
    float3 param = lit;
    float3 param_1 = glowing;
    return reflected * fast::min(1.0, luma(param) / fast::max(luma(param_1), 9.9999997473787516355514526367188e-05));
}

static inline __attribute__((always_inline))
bool onGlass(constant Frame& _877, thread float3& offset)
{
    float before = dot(offset.xz, _877.glass[0].xy) - _877.glass[0].z;
    bool _6784 = _877.reflectionPlane.y >= 0.0;
    bool _6790;
    if (_6784)
    {
        _6790 = _877.glass[0].w != 0.0;
    }
    else
    {
        _6790 = _6784;
    }
    return (_6790 && (before > (-0.001000000047497451305389404296875))) && (before < 0.00999999977648258209228515625);
}

static inline __attribute__((always_inline))
float4 lookingGlass(constant Frame& _877, thread float3& offset, texture2d<float> reflectionMap, sampler reflectionMapSmplr)
{
    float3 screen = (_877.viewProjection * float4(offset, 1.0)).xyw;
    float2 at = (((screen.xy / float2(screen.z)) - _877.jitter) - _877.glass[1].xy) / _877.glass[1].zw;
    if (fast::max(abs(at.x), abs(at.y)) > 1.0)
    {
        return float4(0.0);
    }
    float2 param = (at * float2(-0.5, 0.5)) + float2(0.5);
    float2 _6847 = renderUV(param);
    float3 image = reflectionMap.sample(reflectionMapSmplr, _6847, level(0.0)).xyz;
    float3 param_1 = image;
    bool param_2 = _877.glass[0].w > 0.0;
    return float4(float3(0.89999997615814208984375, 0.930000007152557373046875, 0.910000026226043701171875) * storedLight(param_1, param_2), abs(_877.glass[0].w));
}

static inline __attribute__((always_inline))
float contactShade(thread const float& dist, constant Frame& _877, thread float3& position)
{
    float strength = 0.0;
    for (int i = 0; i < _877.contactCount; i++)
    {
        float3 from = position - _877.contact[2 * i].xyz;
        if (dot(from, from) > 0.63999998569488525390625)
        {
            continue;
        }
        float3 edge = _877.contact[(2 * i) + 1].xyz - _877.contact[2 * i].xyz;
        float u = fast::clamp(dot(from, edge) / fast::max(9.9999997473787516355514526367188e-05, dot(edge, edge)), 0.0, 1.0);
        float3 delta = from - (edge * u);
        float d2 = dot(delta.xz, delta.xz);
        float fade = exp2((-12.0) * abs(delta.y));
        strength = fast::max(strength, fade * ((0.550000011920928955078125 * exp2((-89.0) * d2)) + (0.23999999463558197021484375 * exp2((-11.0) * d2))));
    }
    return 1.0 - (strength * (1.0 - smoothstep(7.5, 11.0, dist)));
}

static inline __attribute__((always_inline))
float brittleness(thread const int& tag_1)
{
    int _3051;
    if ((tag_1 >= 54) && (tag_1 <= 58))
    {
        _3051 = tag_1 - 48;
    }
    else
    {
        _3051 = tag_1 - 32;
    }
    int layer = _3051;
    if (((layer == 6) || (layer == 4)) || (tag_1 == 23))
    {
        return 1.0;
    }
    if (((layer == 8) || (tag_1 == 60)) || (tag_1 == 30))
    {
        return 0.800000011920928955078125;
    }
    if (layer == 7)
    {
        return 0.60000002384185791015625;
    }
    if ((layer == 9) || (tag_1 == 20))
    {
        return 0.5;
    }
    return (layer == 10) ? 0.300000011920928955078125 : 0.0;
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _877 [[buffer(0)]], constant Draw& _11647 [[buffer(1)]], const device Lamps& _10795 [[buffer(2)]], const device Cells& _10768 [[buffer(3)]], texture2d<float> texture0 [[texture(0)]], texture2d_array<float> shadowMap [[texture(1)]], texture2d<float> noiseMap [[texture(3)]], texture2d_array<float> materialMap [[texture(4)]], texture2d_array<float> reliefMap [[texture(5)]], texture2d<float> billowOld [[texture(6)]], texture2d<float> billowNew [[texture(7)]], texture2d<float> echoMap [[texture(8)]], texture2d<float> reflectionMap [[texture(9)]], texture3d<float> skyVolume [[texture(10)]], texture2d_array<float> lampShadow [[texture(11)]], texture2d<float> normalMap [[texture(12)]], texture2d<float> finishMap [[texture(13)]], texture2d_array<float> portraits [[texture(14)]], sampler texture0Smplr [[sampler(0)]], sampler shadowMapSmplr [[sampler(1)]], sampler noiseMapSmplr [[sampler(3)]], sampler materialMapSmplr [[sampler(4)]], sampler reliefMapSmplr [[sampler(5)]], sampler billowOldSmplr [[sampler(6)]], sampler billowNewSmplr [[sampler(7)]], sampler echoMapSmplr [[sampler(8)]], sampler reflectionMapSmplr [[sampler(9)]], sampler skyVolumeSmplr [[sampler(10)]], sampler lampShadowSmplr [[sampler(11)]], sampler normalMapSmplr [[sampler(12)]], sampler finishMapSmplr [[sampler(13)]], sampler portraitsSmplr [[sampler(14)]], bool gl_FrontFacing [[front_facing]])
{
    rpc_main_out out = {};
    float4 weather = _877.weatherHere;
    float thunder = _877.storm.w;
    float veil = 0.0;
    float3 veilLight = float3(0.0);
    bool param = _11647.surface != 13;
    bool param_1 = false;
    recordMotion(param, param_1, _877, in.offset, in.former, out.finalMotion);
    float3 param_2 = float3(0.0);
    float param_3 = (_11647.surface == 13) ? 0.0 : 1.0;
    recordAlbedo(param_2, param_3, out.finalAlbedo);
    float3 position = in.offset + float3(_877.origin);
    float2 param_4 = position.xz;
    float3 sunLight;
    float3 domeLight;
    float3 zenithLight;
    float3 coverLight;
    float3 airLight;
    setDaylight(param_4, weather, _877, thunder, sunLight, domeLight, zenithLight, coverLight, airLight);
    bool _13124 = submerged(_877);
    float3 stepX;
    float3 stepY;
    float pen;
    bool _13135;
    if (_13124)
    {
        int param_5 = 8;
        bool _13128 = tagged(param_5);
        bool _13134;
        if (!_13128)
        {
            int param_6 = 7;
            _13134 = tagged(param_6);
        }
        else
        {
            _13134 = _13128;
        }
        _13135 = _13134;
    }
    else
    {
        _13135 = _13124;
    }
    if (_13135)
    {
        float3 param_7 = fast::normalize(in.offset);
        float param_8 = length(in.offset);
        float3 _13145 = underside(param_7, param_8, weather, _877, veil, veilLight, in.offset, sunLight, domeLight, airLight, noiseMap, noiseMapSmplr, position);
        float3 param_9 = _13145;
        out.finalColor = float4(exposed(param_9, _877), 1.0);
        return out;
    }
    int param_10 = 8;
    if (tagged(param_10))
    {
        float3 param_11 = fast::normalize(in.offset);
        float3 _13160 = skyColor(param_11, weather, _877, thunder, veil, veilLight, sunLight, domeLight, zenithLight, coverLight, airLight, noiseMap, noiseMapSmplr, billowOld, billowOldSmplr, billowNew, billowNewSmplr);
        float3 param_12 = _13160;
        out.finalColor = float4(exposed(param_12, _877), 1.0);
        return out;
    }
    if (_11647.surface == 13)
    {
        float4 _13176;
        if (in.secondary.y < 0.0)
        {
            float4 _13179 = fountainColor(weather, _877, veil, veilLight, in.offset, sunLight, domeLight, zenithLight, airLight, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr, in.secondary, in.uv, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr, in.tint, _10768, _10795, lampShadow, lampShadowSmplr);
            _13176 = _13179;
        }
        else
        {
            float4 _13184;
            if (in.secondary.y < 2.0)
            {
                _13184 = rainColor(weather, _877, in.offset, domeLight, airLight, position, in.secondary, in.uv);
            }
            else
            {
                float4 _13189 = sprayColor(_877, veil, veilLight, in.offset, sunLight, domeLight, airLight, position, in.uv, in.tint);
                _13184 = _13189;
            }
            _13176 = _13184;
        }
        out.finalColor = _13176;
        return out;
    }
    float dist = length(in.offset);
    float3 v = (-in.offset) / float3(dist);
    bool _13202 = submerged(_877);
    bool _13210;
    if (_13202)
    {
        _13210 = dist >= (-_877.fogDistance);
    }
    else
    {
        _13210 = _13202;
    }
    if (_13210)
    {
        float3 param_13 = -v;
        float3 param_14 = airColor(param_13, weather, _877, veil, veilLight, sunLight, airLight);
        out.finalColor = float4(exposed(param_14, _877), 1.0);
        return out;
    }
    stepX = dfdx(in.offset);
    stepY = dfdy(in.offset);
    int param_15 = 7;
    if (tagged(param_15))
    {
        float3 param_16 = v;
        float param_17 = dist;
        float3 water = seaColor(param_16, param_17, weather, _877, veil, veilLight, in.offset, sunLight, domeLight, zenithLight, airLight, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, in.uv, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr, in.tint, _10768, _10795, lampShadow, lampShadowSmplr);
        float param_18 = dist;
        float3 _13241 = hazeAt(param_18, _877, veil, veilLight, position);
        float3 haze = _13241;
        float3 param_19 = -v;
        float3 param_20 = mix(water, airColor(param_19, weather, _877, veil, veilLight, sunLight, airLight), haze);
        float3 param_21 = float3(0.0);
        out.finalColor = collected(param_20, param_21, _877);
        return out;
    }
    float2 panePixel = fwidth(in.uv);
    float3 n = fast::normalize(in.normal);
    bool _13262 = _11647.surface == 12;
    bool _13269;
    if (_13262)
    {
        _13269 = !gl_FrontFacing;
    }
    else
    {
        _13269 = _13262;
    }
    if (_13269)
    {
        n = -n;
    }
    bool bent = dot(fwidth(in.normal), float3(1.0)) > 1.9999999494757503271102905273438e-05;
    float close = 1.0 - smoothstep(14.0, 48.0, dist);
    float3 _13288;
    if (_11647.surface == 12)
    {
        _13288 = texture0.sample(texture0Smplr, in.uv).xyz;
    }
    else
    {
        _13288 = float3(0.0);
    }
    float3 texel = _13288;
    float3 _13302;
    if (_11647.surface == 12)
    {
        _13302 = texel * _11647.colDiffuse.xyz;
    }
    else
    {
        _13302 = in.tint.xyz;
    }
    float3 base = _13302;
    float paving = 0.0;
    float metal = 0.0;
    int layer = tag() - 32;
    int param_22 = 23;
    bool _13321 = tagged(param_22);
    bool _13327;
    if (!_13321)
    {
        int param_23 = 30;
        _13327 = tagged(param_23);
    }
    else
    {
        _13327 = _13321;
    }
    bool pavingStone = _13327;
    bool _13333 = (layer == 12) || (layer == 13);
    bool _13339;
    if (!_13333)
    {
        int param_24 = 47;
        _13339 = tagged(param_24);
    }
    else
    {
        _13339 = _13333;
    }
    bool _13345;
    if (!_13339)
    {
        int param_25 = 48;
        _13345 = tagged(param_25);
    }
    else
    {
        _13345 = _13339;
    }
    bool leaf = _13345;
    Finish finish = Finish{ n, 0.0, 1.0 };
    int param_26 = 16;
    if (tagged(param_26))
    {
        float param_27 = dist;
        float3 param_28 = base;
        Finish param_29 = finish;
        float param_30;
        landscape(param_27, param_28, param_29, param_30, _877, in.offset, noiseMap, noiseMapSmplr, position, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, in.secondary, in.uv);
        base = param_28;
        finish = param_29;
        paving = param_30;
    }
    else
    {
        int param_31 = 17;
        if (tagged(param_31))
        {
            float3 param_32 = base;
            float3 param_33 = n;
            distantGround(param_32, param_33, _877, in.offset, noiseMap, noiseMapSmplr, position, stepX, stepY);
            base = param_32;
        }
        else
        {
            int param_34 = 20;
            if (tagged(param_34))
            {
                float param_35 = dist;
                float3 param_36 = base;
                Finish param_37 = finish;
                street(param_35, param_36, param_37, _877, in.offset, noiseMap, noiseMapSmplr, position, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
                base = param_36;
                finish = param_37;
                paving = 1.0;
            }
            else
            {
                int param_38 = 47;
                if (tagged(param_38))
                {
                    float3 param_39 = in.normal;
                    float2 param_40 = in.uv;
                    float3 param_41 = v;
                    float3 param_42 = base;
                    Finish param_43 = finish;
                    portrait(param_39, param_40, param_41, param_42, param_43, portraits, portraitsSmplr);
                    base = param_42;
                    finish = param_43;
                }
                else
                {
                    if ((layer >= 0) && (layer <= 13))
                    {
                        int param_44 = layer;
                        bool param_45 = bent || (layer == 11);
                        float3 param_46 = base;
                        Finish param_47 = finish;
                        coat(param_44, param_45, param_46, param_47, _877, in.offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
                        base = param_46;
                        finish = param_47;
                    }
                    else
                    {
                        int param_48 = 59;
                        if (tagged(param_48))
                        {
                            bool param_49 = bent;
                            float param_50 = dist;
                            float3 param_51 = base;
                            Finish param_52 = finish;
                            iron(param_49, param_50, param_51, param_52, _877, in.offset, noiseMap, noiseMapSmplr, stepX, stepY, in.secondary, in.uv);
                            base = param_51;
                            finish = param_52;
                        }
                        else
                        {
                            bool _13448 = tag() >= 54;
                            bool _13453;
                            if (_13448)
                            {
                                _13453 = tag() <= 60;
                            }
                            else
                            {
                                _13453 = _13448;
                            }
                            if (_13453)
                            {
                                int param_53 = tag();
                                bool param_54 = bent;
                                float param_55 = dist;
                                float3 param_56 = base;
                                Finish param_57 = finish;
                                patina(param_53, param_54, param_55, param_56, param_57, _877, in.offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, in.secondary, in.uv);
                                base = param_56;
                                finish = param_57;
                            }
                            else
                            {
                                if (pavingStone)
                                {
                                    int param_58 = 23;
                                    int param_59 = tagged(param_58) ? 6 : 8;
                                    bool param_60 = n.y > 0.7200000286102294921875;
                                    float3 param_61 = base;
                                    Finish param_62 = finish;
                                    coat(param_59, param_60, param_61, param_62, _877, in.offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
                                    base = param_61;
                                    finish = param_62;
                                    paving = 1.0;
                                }
                                else
                                {
                                    int param_63 = 31;
                                    if (tagged(param_63))
                                    {
                                        Face param_64 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
                                        float param_65 = 0.829999983310699462890625;
                                        float intact = smoothstep(0.300000011920928955078125, 0.519999980926513671875, noiseOn(param_64, param_65, _877, in.offset, noiseMap, noiseMapSmplr, stepX, stepY).x);
                                        base = mix(float3(0.3400000035762786865234375), base, float3(1.0 - (close * (1.0 - intact))));
                                        paving = 1.0;
                                    }
                                    else
                                    {
                                        int param_66 = 255;
                                        bool _13510 = tagged(param_66);
                                        bool _13516;
                                        if (!_13510)
                                        {
                                            int param_67 = 0;
                                            _13516 = tagged(param_67);
                                        }
                                        else
                                        {
                                            _13516 = _13510;
                                        }
                                        if (_13516)
                                        {
                                            bool param_68 = bent;
                                            float param_69 = close;
                                            float3 param_70 = base;
                                            Finish param_71 = finish;
                                            paint(param_68, param_69, param_70, param_71, _877, in.offset, noiseMap, noiseMapSmplr, stepX, stepY);
                                            base = param_70;
                                            finish = param_71;
                                        }
                                        else
                                        {
                                            int param_72 = 61;
                                            if (tagged(param_72))
                                            {
                                                bool param_73 = bent;
                                                float param_74 = close;
                                                float3 param_75 = base;
                                                Finish param_76 = finish;
                                                float param_77 = metal;
                                                lacquer(param_73, param_74, param_75, param_76, param_77, _877, in.offset, noiseMap, noiseMapSmplr, stepX, stepY);
                                                base = param_75;
                                                finish = param_76;
                                                metal = param_77;
                                            }
                                            else
                                            {
                                                bool _13553 = _11647.surface == 12;
                                                bool _13559;
                                                if (_13553)
                                                {
                                                    _13559 = _877.polish > 0.0;
                                                }
                                                else
                                                {
                                                    _13559 = _13553;
                                                }
                                                if (_13559)
                                                {
                                                    Finish param_78 = finish;
                                                    float param_79;
                                                    crafted(param_78, param_79, stepX, stepY, in.uv, normalMap, normalMapSmplr, _11647, finishMap, finishMapSmplr);
                                                    finish = param_78;
                                                    metal = param_79;
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    int param_80 = 16;
    bool _13570 = tagged(param_80);
    bool _13576;
    if (!_13570)
    {
        int param_81 = 20;
        _13576 = tagged(param_81);
    }
    else
    {
        _13576 = _13570;
    }
    bool _13578 = _13576 || pavingStone;
    bool _13584;
    if (!_13578)
    {
        int param_82 = 31;
        _13584 = tagged(param_82);
    }
    else
    {
        _13584 = _13578;
    }
    bool ground_1 = _13584;
    bool _13588 = ground_1 && (paving > 0.0);
    bool _13594;
    if (_13588)
    {
        _13594 = n.y > 0.7200000286102294921875;
    }
    else
    {
        _13594 = _13588;
    }
    if (_13594)
    {
        int param_83 = 16;
        float _13600;
        if (tagged(param_83))
        {
            _13600 = 1.0 - smoothstep(0.180000007152557373046875, 0.7400000095367431640625, abs(in.uv.x));
        }
        else
        {
            _13600 = 0.0;
        }
        float edge = _13600;
        int param_84 = 31;
        bool _13612 = tagged(param_84);
        bool _13624;
        if (!_13612)
        {
            int param_85 = 16;
            bool _13617 = tagged(param_85);
            bool _13623;
            if (_13617)
            {
                _13623 = in.uv.x < 0.0;
            }
            else
            {
                _13623 = _13617;
            }
            _13624 = _13623;
        }
        else
        {
            _13624 = _13612;
        }
        bool _13636;
        if (!_13624)
        {
            int param_86 = 20;
            bool _13629 = tagged(param_86);
            bool _13635;
            if (_13629)
            {
                _13635 = in.tint.x < 0.60000002384185791015625;
            }
            else
            {
                _13635 = _13629;
            }
            _13636 = _13635;
        }
        else
        {
            _13636 = _13624;
        }
        float traffic = float(_13636);
        int param_87 = 20;
        bool _13643 = tagged(param_87) && (traffic > 0.0);
        bool _13649;
        if (!_13643)
        {
            int param_88 = 31;
            _13649 = tagged(param_88);
        }
        else
        {
            _13649 = _13643;
        }
        bool sealed = _13649;
        float param_89 = dist;
        float param_90 = traffic;
        float param_91 = edge;
        bool param_92 = sealed;
        float3 param_93 = base;
        Finish param_94 = finish;
        wear(param_89, param_90, param_91, param_92, param_93, param_94, _877, in.offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
        base = param_93;
        finish = param_94;
    }
    n = finish.normal;
    int param_95 = 47;
    float3 _13670;
    if (tagged(param_95))
    {
        _13670 = n;
    }
    else
    {
        _13670 = fast::normalize(in.normal);
    }
    float3 facet = _13670;
    float3 param_96 = fast::max(base, float3(0.0));
    base = linear(param_96);
    float3 param_97 = facet;
    float2 around = surroundings(param_97, _877, position, skyVolume, skyVolumeSmplr);
    float open = around.x;
    float2 param_98 = around;
    float param_99 = dist;
    float hollow = finish.open * gorge(param_98, param_99);
    float3 param_100 = facet;
    float visible = sunlight(param_100, weather, _877, in.offset, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr);
    float gloss = finish.gloss;
    float film = 0.0;
    float3 param_101 = base;
    float param_102 = gloss;
    float param_103 = metal;
    float3 sheen = drySheen(param_101, param_102, param_103, _877);
    bool _13718 = (!submerged(_877)) && ground_1;
    bool _13724;
    if (_13718)
    {
        _13724 = weather.w > 0.004999999888241291046142578125;
    }
    else
    {
        _13724 = _13718;
    }
    bool _13730;
    if (_13724)
    {
        _13730 = n.y > 0.7200000286102294921875;
    }
    else
    {
        _13730 = _13724;
    }
    if (_13730)
    {
        float soak = (weather.w * mix(0.449999988079071044921875, 1.0, paving)) * (1.0 - around.y);
        float3 param_104 = base;
        float3 param_105 = n;
        float param_106 = film;
        float param_107 = soak;
        float param_108 = dist;
        float3 _13753 = wetGround(param_104, param_105, param_106, param_107, param_108, weather, _877, in.offset, noiseMap, noiseMapSmplr, stepX, stepY);
        n = param_105;
        film = param_106;
        base = _13753;
        film *= paving;
        gloss = mix(mix(0.449999988079071044921875, gloss, _877.polish), 0.86000001430511474609375, film);
        sheen *= (1.0 - film);
    }
    bool _13770 = !submerged(_877);
    bool _13775;
    if (_13770)
    {
        int param_109 = 16;
        _13775 = tagged(param_109);
    }
    else
    {
        _13775 = _13770;
    }
    bool _13781;
    if (_13775)
    {
        _13781 = in.uv.x > 8.0;
    }
    else
    {
        _13781 = _13775;
    }
    bool _13787;
    if (_13781)
    {
        _13787 = in.secondary.y < (-2.0);
    }
    else
    {
        _13787 = _13781;
    }
    bool _13796;
    if (_13787)
    {
        _13796 = position.y < (in.secondary.y + 0.800000011920928955078125);
    }
    else
    {
        _13796 = _13787;
    }
    if (_13796)
    {
        float param_110 = dist;
        float param_111 = in.secondary.x * smoothstep(8.0, 10.0, in.uv.x);
        float3 param_112 = base;
        float3 param_113 = n;
        float param_114 = film;
        float param_115 = gloss;
        float3 param_116 = sheen;
        washBeach(param_110, param_111, param_112, param_113, param_114, param_115, param_116, _877, in.offset, noiseMap, noiseMapSmplr, position, stepX, stepY, in.secondary);
        base = param_112;
        n = param_113;
        film = param_114;
        gloss = param_115;
        sheen = param_116;
    }
    float3 polished = float3(0.0);
    float3 diffuse = base * (1.0 - metal);
    bool _13833 = _11647.surface == 12;
    bool _13839;
    if (!_13833)
    {
        int param_117 = 61;
        _13839 = tagged(param_117);
    }
    else
    {
        _13839 = _13833;
    }
    bool mirroring = _13839;
    bool _13847;
    if (mirroring)
    {
        _13847 = fast::max(gloss, metal) > 0.0;
    }
    else
    {
        _13847 = mirroring;
    }
    if (_13847)
    {
        float3 param_118 = n;
        float3 param_119 = v;
        float3 param_120 = base;
        float param_121 = gloss;
        float param_122 = metal;
        float param_123 = open;
        polished = softMirror(param_118, param_119, param_120, param_121, param_122, param_123, weather, _877, veil, veilLight, in.offset, sunLight, domeLight, zenithLight, airLight, echoMap, echoMapSmplr) * hollow;
    }
    float incidence = fast::max(dot(n, float3(_877.sun)), 0.0);
    if (leaf)
    {
        incidence = (0.7200000286102294921875 * fast::max((dot(n, float3(_877.sun)) + 0.3499999940395355224609375) / 1.35000002384185791015625, 0.0)) + (0.20000000298023223876953125 * powr(fast::max(dot(-v, float3(_877.sun)), 0.0), 3.0));
    }
    float3 param_124 = n;
    float param_125 = open;
    float3 soft = polished + ((diffuse * ambientLight(param_124, param_125, _877, sunLight, domeLight, airLight)) * hollow);
    float3 rgb = soft + (((diffuse * sunLight) * visible) * incidence);
    if (submerged(_877))
    {
        float3 param_126 = n;
        float param_127 = visible;
        rgb *= waterLight(param_126, param_127, weather, _877, in.offset, noiseMap, noiseMapSmplr, position);
    }
    if (film > 0.0)
    {
        float3 ray = reflect(-v, n);
        float3 param_128 = ray;
        float2 param_129 = n.xz * float2(0.100000001490116119384765625, 0.2199999988079071044921875);
        float param_130 = 1.39999997615814208984375 - film;
        float param_131 = dist;
        float3 image = mirror(param_128, param_129, param_130, param_131, weather, _877, veil, veilLight, in.offset, sunLight, domeLight, zenithLight, airLight, position, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr) * mix(0.3499999940395355224609375, 1.0, open);
        float param_132 = dot(n, v);
        rgb = mix(rgb, image, float3(film * wetFresnel(param_132)));
    }
    if ((film > 0.0) || any(sheen != float3(0.0)))
    {
        float3 param_133 = n;
        float3 param_134 = v;
        float3 param_135 = float3(_877.sun);
        float3 param_136 = sheen;
        float param_137 = film;
        float param_138 = gloss;
        rgb += (((sunLight * visible) * glint(param_133, param_134, param_135, param_136, param_137, param_138)) * 0.039999999105930328369140625);
    }
    int param_139 = 25;
    bool _13991 = tagged(param_139);
    bool _13997;
    if (!_13991)
    {
        int param_140 = 26;
        _13997 = tagged(param_140);
    }
    else
    {
        _13997 = _13991;
    }
    bool furnished = _13997;
    float _14000;
    if (furnished)
    {
        _14000 = 1.0 - smoothstep(13.0, 34.0, dist);
    }
    else
    {
        _14000 = 0.0;
    }
    float amount = _14000;
    if (amount < 1.0)
    {
        float3 param_141 = base;
        float3 param_142 = n;
        float3 param_143 = v;
        float3 param_144 = sheen;
        float param_145 = film;
        float param_146 = gloss;
        float3 lamps = lampLight(param_141, param_142, param_143, param_144, param_145, param_146, position, _10768, _10795, lampShadow, lampShadowSmplr);
        rgb += lamps;
        soft += (lamps * 0.699999988079071044921875);
    }
    float3 dark = rgb;
    int param_147 = 21;
    bool _14038 = tagged(param_147);
    bool _14044;
    if (!_14038)
    {
        int param_148 = 22;
        _14044 = tagged(param_148);
    }
    else
    {
        _14044 = _14038;
    }
    if (_14044 || furnished)
    {
        int param_149 = 22;
        bool _14051 = tagged(param_149);
        bool _14057;
        if (!_14051)
        {
            int param_150 = 26;
            _14057 = tagged(param_150);
        }
        else
        {
            _14057 = _14051;
        }
        bool lit = _14057;
        float night = 1.0 - smoothstep(-0.119999997317790985107421875, 0.100000001490116119384765625, _877.skySun.y);
        if (amount > 0.0)
        {
            float3 param_151 = n;
            float3 param_152 = v;
            float2 param_153 = panePixel;
            bool param_154 = lit;
            float param_155 = night;
            float param_156 = open;
            float param_157 = visible;
            float3 _14082 = room(param_151, param_152, param_153, param_154, param_155, param_156, param_157, _877, sunLight, domeLight, stepX, stepY, in.secondary, in.uv, pen, in.tint);
            rgb = mix(rgb, _14082, float3(amount));
        }
        float3 param_158 = rgb;
        float3 param_159 = n;
        float3 param_160 = v;
        float param_161 = open;
        float param_162 = visible;
        float3 _14096 = paneColor(param_158, param_159, param_160, param_161, param_162, weather, _877, thunder, veil, veilLight, in.offset, sunLight, domeLight, zenithLight, coverLight, airLight, noiseMap, noiseMapSmplr, stepX, stepY, billowOld, billowOldSmplr, billowNew, billowNewSmplr, echoMap, echoMapSmplr);
        rgb = _14096;
        if (lit && (amount < 1.0))
        {
            rgb += ((roomLight(position) * night) * (1.0 - amount));
        }
    }
    int param_163 = 1;
    if (tagged(param_163))
    {
        float3 param_164 = in.tint.xyz;
        rgb = linear(param_164) * 1.89999997615814208984375;
    }
    int param_165 = 24;
    if (tagged(param_165))
    {
        float3 param_166 = in.tint.xyz;
        rgb = mix(rgb * float3(0.36000001430511474609375, 0.4699999988079071044921875, 0.7200000286102294921875), linear(param_166) * 5.0, float3(_877.skySun.w));
    }
    int param_167 = 63;
    if (tagged(param_167))
    {
        float3 param_168 = in.tint.xyz;
        rgb += (linear(param_168) * (0.119999997317790985107421875 * _877.skySun.w));
    }
    int param_169 = 3;
    if (tagged(param_169))
    {
        float3 param_170 = v;
        float param_171 = dist;
        float param_172 = visible;
        float3 param_173 = float3(0.0350000001490116119384765625, 0.125, 0.115000002086162567138671875);
        float2 param_174 = waves(_877, in.offset, noiseMap, noiseMapSmplr) * 0.550000011920928955078125;
        rgb = waterColor(param_170, param_171, param_172, param_173, param_174, weather, _877, veil, veilLight, in.offset, sunLight, domeLight, zenithLight, airLight, position, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr);
    }
    int param_175 = 6;
    if (tagged(param_175))
    {
        float3 param_176 = v;
        float param_177 = dist;
        float param_178 = visible;
        float3 param_179 = float3(0.01200000010430812835693359375, 0.07500000298023223876953125, 0.0949999988079071044921875);
        float2 param_180 = waves(_877, in.offset, noiseMap, noiseMapSmplr);
        rgb = waterColor(param_176, param_177, param_178, param_179, param_180, weather, _877, veil, veilLight, in.offset, sunLight, domeLight, zenithLight, airLight, position, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr);
    }
    if (_11647.surface == 12)
    {
        float3 param_181 = texel;
        rgb += ((linear(param_181) * float3(_11647.glow)) * (_877.emission * _877.skySun.w));
    }
    float3 param_182 = diffuse;
    float3 param_183 = dark;
    float3 param_184 = rgb;
    diffuse = withoutGlow(param_182, param_183, param_184);
    bool _14207 = _11647.surface == 12;
    bool _14211;
    if (_14207)
    {
        _14211 = onGlass(_877, in.offset);
    }
    else
    {
        _14211 = _14207;
    }
    if (_14211)
    {
        float4 seen = lookingGlass(_877, in.offset, reflectionMap, reflectionMapSmplr);
        rgb = mix(rgb, seen.xyz, float3(seen.w));
        soft *= (1.0 - seen.w);
        diffuse *= (1.0 - seen.w);
    }
    bool _14234 = dist < 11.0;
    bool _14240;
    if (_14234)
    {
        _14240 = n.y > 0.64999997615814208984375;
    }
    else
    {
        _14240 = _14234;
    }
    if (_14240)
    {
        float param_185 = dist;
        float planted = contactShade(param_185, _877, position);
        rgb *= planted;
        soft *= planted;
    }
    float param_186 = dist;
    float3 _14256 = hazeAt(param_186, _877, veil, veilLight, position);
    float3 haze_1 = _14256;
    float _14268;
    if (leaf)
    {
        _14268 = 0.0;
    }
    else
    {
        int param_187 = tag();
        _14268 = brittleness(param_187);
    }
    float3 param_188 = ((diffuse * hollow) * (1.0 - amount)) * (float3(1.0) - haze_1);
    float param_189 = 1.0 - (0.5 * _14268);
    recordAlbedo(param_188, param_189, out.finalAlbedo);
    float3 param_190 = -v;
    float3 param_191 = mix(rgb, airColor(param_190, weather, _877, veil, veilLight, sunLight, airLight), haze_1);
    float3 param_192 = soft * (float3(1.0) - haze_1);
    out.finalColor = collected(param_191, param_192, _877);
    return out;
}
