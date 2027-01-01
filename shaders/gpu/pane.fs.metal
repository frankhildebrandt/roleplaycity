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

struct TilePair
{
    float2 first;
    float2 second;
    float blend;
    float detail;
    float3 mean;
};

struct Finish
{
    float3 normal;
    float gloss;
    float open;
};

struct GroundSample
{
    float3 tone;
    float height;
    Finish finish;
};

struct Cloth
{
    float2 repeats;
    float2 lean;
    float2 mottle;
    float rib;
    float front;
    float rim;
};

struct Woven
{
    float3 color;
    float3 normal;
};

struct RoadEdge
{
    float asphalt;
    float gravel;
    float kerb;
};

struct Damp
{
    float base;
    float rim;
    float splash;
    float leak;
};

struct ForestCover
{
    float litter;
    float moss;
    float leaves;
};

struct Side
{
    float3 normal;
    float2 place;
};

struct Pane
{
    float2 at;
    float2 size;
    float2 pixel;
};

struct Room
{
    float seed;
    float sill;
    float high;
    int style;
    short assigned;
    short shop;
    short bedside;
    short strip;
    float2 ray;
    float2 opening;
    float3 wood;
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

struct Puddle
{
    float depth;
    float line;
    float edge;
    float pool;
};

struct WetPatch
{
    float darkening;
    float film;
    float pool;
};

struct LampView
{
    float texel;
    float eye2;
    short reduced;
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
    float3 twin;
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
    float4 colDiffuse;
    float3 glow;
    int submitted;
    float4 body;
};

constant spvUnsafeArray<float4, 3> _3106 = spvUnsafeArray<float4, 3>({ float4(-226.0, 11869.0, 29.700000762939453125, 0.1500000059604644775390625), float4(292.0, 11965.0, 22.700000762939453125, 1.0), float4(428.5, 12349.0, 22.700000762939453125, 1.0) });
constant spvUnsafeArray<float2, 12> _3694 = spvUnsafeArray<float2, 12>({ float2(0.1599999964237213134765625, 0.100000001490116119384765625), float2(-0.20999999344348907470703125, 0.25), float2(-0.119999997317790985107421875, -0.37000000476837158203125), float2(0.4600000083446502685546875, -0.119999997317790985107421875), float2(0.2700000107288360595703125, 0.5299999713897705078125), float2(-0.589999973773956298828125, -0.119999997317790985107421875), float2(-0.449999988079071044921875, 0.60000002384185791015625), float2(0.36000001430511474609375, -0.660000026226043701171875), float2(0.800000011920928955078125, 0.20999999344348907470703125), float2(-0.5099999904632568359375, -0.689999997615814208984375), float2(0.0500000007450580596923828125, 0.930000007152557373046875), float2(0.7799999713897705078125, -0.569999992847442626953125) });
constant spvUnsafeArray<float, 16> _4408 = spvUnsafeArray<float, 16>({ 0.0, 0.01200000010430812835693359375, 0.02999999932944774627685546875, 0.0, 0.039999999105930328369140625, 0.0, 0.0, 0.0, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0 });
constant spvUnsafeArray<float, 16> _4476 = spvUnsafeArray<float, 16>({ 0.550000011920928955078125, 0.5, 0.800000011920928955078125, 0.3300000131130218505859375, 0.2800000011920928955078125, 0.62000000476837158203125, 0.4199999868869781494140625, 0.5, 0.5, 0.4199999868869781494140625, 0.62000000476837158203125, 0.699999988079071044921875, 0.449999988079071044921875, 0.550000011920928955078125, 0.12999999523162841796875, 0.800000011920928955078125 });
constant spvUnsafeArray<float3, 11> _9811 = spvUnsafeArray<float3, 11>({ float3(-0.25, 0.519999980926513671875, 0.300000011920928955078125), float3(0.2800000011920928955078125, 0.4699999988079071044921875, 0.180000007152557373046875), float3(0.4600000083446502685546875, 0.14000000059604644775390625, 0.23000000417232513427734375), float3(0.790000021457672119140625, 0.2899999916553497314453125, 0.10999999940395355224609375), float3(0.730000019073486328125, -0.100000001490116119384765625, 0.1599999964237213134765625), float3(0.540000021457672119140625, -0.2700000107288360595703125, 0.100000001490116119384765625), float3(-0.25, -0.36000001430511474609375, 0.20000000298023223876953125), float3(-0.579999983310699462890625, -0.4000000059604644775390625, 0.119999997317790985107421875), float3(-0.660000026226043701171875, 0.180000007152557373046875, 0.319999992847442626953125), float3(0.0500000007450580596923828125, 0.20999999344348907470703125, 0.10999999940395355224609375), float3(-0.4000000059604644775390625, -0.1599999964237213134765625, 0.1500000059604644775390625) });
constant spvUnsafeArray<float3, 4> _9859 = spvUnsafeArray<float3, 4>({ float3(-0.14000000059604644775390625, -0.680000007152557373046875, 0.0599999986588954925537109375), float3(-0.3300000131130218505859375, 0.1599999964237213134765625, 0.04500000178813934326171875), float3(-0.60000002384185791015625, 0.14000000059604644775390625, 0.0320000015199184417724609375), float3(-0.680000007152557373046875, 0.4000000059604644775390625, 0.02999999932944774627685546875) });
constant spvUnsafeArray<float4, 5> _16346 = spvUnsafeArray<float4, 5>({ float4(-0.959999978542327880859375, 0.2800000011920928955078125, 0.12080000340938568115234375, 1.0887000560760498046875), float4(-0.998899996280670166015625, -0.0478000007569789886474609375, 0.19040000438690185546875, 1.36670005321502685546875), float4(-0.71619999408721923828125, 0.697899997234344482421875, 0.3307000100612640380859375, 1.8011000156402587890625), float4(-0.8931000232696533203125, -0.4499000012874603271484375, 0.50269997119903564453125, 2.2205998897552490234375), float4(-0.28799998760223388671875, 0.95759999752044677734375, 0.757000029087066650390625, 2.725100040435791015625) });
constant spvUnsafeArray<float2, 5> _16359 = spvUnsafeArray<float2, 5>({ float2(0.4199999868869781494140625, 0.1599999964237213134765625), float2(0.23999999463558197021484375, 0.17000000178813934326171875), float2(0.0599999986588954925537109375, 0.2700000107288360595703125), float2(0.0, 0.189999997615814208984375), float2(0.0, 0.119999997317790985107421875) });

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
    float3 rest [[user(locn6)]];
    float3 weathered [[user(locn7), flat]];
    float3 former [[user(locn8)]];
};

static inline __attribute__((always_inline))
bool hearthUV(thread const float2& st)
{
    bool _5703 = abs(st.y + 63.5) < 0.5099999904632568359375;
    bool _5722;
    if (_5703)
    {
        bool _5711 = abs(st.x + 64.0) < 4.0;
        bool _5721;
        if (!_5711)
        {
            _5721 = abs(st.x + 47.5) < 0.5099999904632568359375;
        }
        else
        {
            _5721 = _5711;
        }
        _5722 = _5721;
    }
    else
    {
        _5722 = _5703;
    }
    return _5722;
}

static inline __attribute__((always_inline))
void recordMotion(thread const bool& lasting, thread const bool& cameraOwner, constant Frame& _1691, thread float3& offset, thread float3& former, thread float4& finalMotion)
{
    float4 now = _1691.viewProjection * float4(offset, 1.0);
    float4 before = _1691.previousView * float4(former, 1.0);
    bool _2292 = _1691.tracking > 0.0;
    bool _2299;
    if (_2292)
    {
        _2299 = before.w > 0.00999999977648258209228515625;
    }
    else
    {
        _2299 = _2292;
    }
    bool known = _2299;
    float2 _2302;
    if (known)
    {
        _2302 = (((now.xy / float2(now.w)) - _1691.jitter) - (before.xy / float2(before.w))) * 0.5;
    }
    else
    {
        _2302 = float2(0.0);
    }
    float2 travel = _2302;
    float mask = float(cameraOwner);
    float4 _2334;
    if (_1691.tracking > 0.0)
    {
        _2334 = float4(select(float2(4.0), travel, bool2(lasting)), mask, 1.0);
    }
    else
    {
        _2334 = float4(mask);
    }
    finalMotion = _2334;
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
    float _1795;
    if (lag > 0.0)
    {
        _1795 = sqrt(aside2 + chord2);
    }
    else
    {
        _1795 = _distance;
    }
    float nearest = _1795;
    float param = (spot.w - lag) / 90.0;
    float _1814 = ease(param);
    float param_1 = nearest / spot.z;
    return ((way.w * _1814) * fast::max(1.0 - ((lag + way.z) / 240.0), 0.0)) * withinFront(param_1).y;
}

static inline __attribute__((always_inline))
void crossCells(thread const int& count, thread const float2& place, thread float4& air, thread float& storms, constant Frame& _1691)
{
    for (int i = 0; i < count; i++)
    {
        float4 spot = _1691.front[3 * i];
        float4 way = _1691.front[(3 * i) + 1];
        float2 from = place - spot.xy;
        float _distance = length(from);
        if (_distance > ((1.60000002384185791015625 * spot.z) + (240.0 * length(way.xy))))
        {
            continue;
        }
        float param = _distance / spot.z;
        float4 share = _1691.front[(3 * i) + 2] * withinFront(param);
        float4 param_1 = spot;
        float4 param_2 = way;
        float2 param_3 = from;
        float param_4 = _distance;
        air = fast::max(air, float4(share.xyz, frontMoisture(param_1, param_2, param_3, param_4)));
        storms = fast::max(storms, share.w);
    }
}

static inline __attribute__((always_inline))
void visitWeather(thread const float2& place, thread float4& weather, constant Frame& _1691, thread float& thunder)
{
    if (_1691.frontCount == 0)
    {
        return;
    }
    weather = _1691.baseWeather;
    thunder = _1691.baseThunder;
    int param = _1691.frontCount;
    float2 param_1 = place;
    float4 param_2 = weather;
    float param_3 = thunder;
    crossCells(param, param_1, param_2, param_3, _1691);
    weather = param_2;
    thunder = param_3;
}

static inline __attribute__((always_inline))
float3 throughAir(thread const float& height, constant Frame& _1691)
{
    float path = (1.0 / (height + (0.02500000037252902984619140625 * exp((-11.0) * height)))) - 1.0;
    return float3(3.0, 2.8599998950958251953125, 2.61999988555908203125) * exp(float3(0.039999999105930328369140625, 0.087999999523162841796875, 0.185000002384185791015625) * ((-path) * (1.0 + (0.449999988079071044921875 * _1691.duskGlow.w))));
}

static inline __attribute__((always_inline))
float nightfall(constant Frame& _1691)
{
    return smoothstep(0.0199999995529651641845703125, 0.300000011920928955078125, -_1691.skySun.y);
}

static inline __attribute__((always_inline))
float moonlight(constant Frame& _1691)
{
    return nightfall(_1691) * _1691.moon.w;
}

static inline __attribute__((always_inline))
float3 sunColor(thread float4& weather, constant Frame& _1691)
{
    float param = fast::max(_1691.skySun.y, 0.0);
    float3 key = (throughAir(param, _1691) * smoothstep(0.0, 0.07500000298023223876953125, _1691.skySun.y)) + (float3(0.1500000059604644775390625, 0.22200000286102294921875, 0.3449999988079071044921875) * moonlight(_1691));
    return (key * (1.0 - (0.949999988079071044921875 * weather.x))) * (1.0 - (0.75 * weather.z));
}

static inline __attribute__((always_inline))
float daylight(constant Frame& _1691)
{
    return smoothstep(-0.1500000059604644775390625, 0.20999999344348907470703125, _1691.skySun.y);
}

static inline __attribute__((always_inline))
float dusk(thread float4& weather, constant Frame& _1691)
{
    return (1.0 - smoothstep(0.0, (_1691.skySun.y > 0.0) ? 0.4600000083446502685546875 : 0.17000000178813934326171875, abs(_1691.skySun.y))) * (1.0 - weather.x);
}

static inline __attribute__((always_inline))
float twilight(thread float4& weather, constant Frame& _1691)
{
    return ((1.0 - smoothstep(-0.100000001490116119384765625, 0.100000001490116119384765625, _1691.skySun.y)) * smoothstep(-0.37999999523162841796875, -0.07999999821186065673828125, _1691.skySun.y)) * (1.0 - weather.z);
}

static inline __attribute__((always_inline))
float late(thread float4& weather, constant Frame& _1691)
{
    return (smoothstep(-0.20999999344348907470703125, -0.039999999105930328369140625, _1691.skySun.y) * (1.0 - smoothstep(0.02999999932944774627685546875, 0.2599999904632568359375, _1691.skySun.y))) * (1.0 - weather.x);
}

static inline __attribute__((always_inline))
float cold(constant Frame& _1691)
{
    return fast::clamp(12.0 * _1691.snow, 0.0, 1.0);
}

static inline __attribute__((always_inline))
float gloom(thread float& thunder)
{
    return 1.0 - (0.449999988079071044921875 * thunder);
}

static inline __attribute__((always_inline))
float3 flashLight(constant Frame& _1691)
{
    return float3(0.4199999868869781494140625, 0.5, 0.7200000286102294921875) * _1691.storm.z;
}

static inline __attribute__((always_inline))
float3 domeColor(thread float4& weather, constant Frame& _1691, thread float& thunder)
{
    float day = daylight(_1691);
    float3 clear = (((mix(float3(0.0280000008642673492431640625, 0.0439999997615814208984375, 0.09399999678134918212890625), float3(0.449999988079071044921875, 0.5299999713897705078125, 0.660000026226043701171875), float3(day)) + (((_1691.duskGlow.xyz * 0.189999997615814208984375) + float3(0.0, 0.0, 0.006000000052154064178466796875)) * dusk(weather, _1691))) + (float3(0.0500000007450580596923828125, 0.092000000178813934326171875, 0.20499999821186065673828125) * twilight(weather, _1691))) + ((_1691.afterglow.xyz * 0.20000000298023223876953125) * late(weather, _1691))) + (float3(0.0500000007450580596923828125, 0.0719999969005584716796875, 0.11200000345706939697265625) * (nightfall(_1691) - moonlight(_1691)));
    float3 cover = mix(float3(0.04500000178813934326171875, 0.056000001728534698486328125, 0.07999999821186065673828125), float3(0.7200000286102294921875, 0.7599999904632568359375, 0.819999992847442626953125), float3(day));
    return ((mix(clear, cover, float3(fast::max(weather.x, 0.699999988079071044921875 * weather.z))) * (1.0 - ((0.2199999988079071044921875 * weather.y) * (1.0 - cold(_1691))))) * gloom(thunder)) + flashLight(_1691);
}

static inline __attribute__((always_inline))
float3 greyColor(constant Frame& _1691)
{
    return mix(float3(0.008000000379979610443115234375, 0.010999999940395355224609375, 0.0170000009238719940185546875), float3(0.569999992847442626953125, 0.62999999523162841796875, 0.680000007152557373046875), float3(daylight(_1691)));
}

static inline __attribute__((always_inline))
float3 horizonColor(thread float4& weather, constant Frame& _1691, thread float& thunder)
{
    float day = daylight(_1691);
    float3 noon = mix(float3(0.579999983310699462890625, 0.920000016689300537109375, 1.2799999713897705078125), float3(0.959999978542327880859375, 1.0, 1.0299999713897705078125), float3(0.5 * _1691.duskGlow.w));
    float3 clear = (mix(float3(0.00650000013411045074462890625, 0.01200000010430812835693359375, 0.02899999916553497314453125), noon, float3(day)) + ((((_1691.duskGlow.xyz * 0.7599999904632568359375) - float3(0.0, 0.0199999995529651641845703125, 0.180000007152557373046875)) * dusk(weather, _1691)) * day)) + (float3(0.0949999988079071044921875, 0.13500000536441802978515625, 0.23499999940395355224609375) * twilight(weather, _1691));
    return (mix(clear, greyColor(_1691), float3(fast::clamp((weather.x * 0.85000002384185791015625) + (weather.z * 0.5), 0.0, 1.0))) * (1.0 - (0.25 * weather.y))) * gloom(thunder);
}

static inline __attribute__((always_inline))
float3 zenithColor(thread float4& weather, constant Frame& _1691, thread float& thunder)
{
    float3 noon = mix(float3(0.02999999932944774627685546875, 0.2150000035762786865234375, 0.7400000095367431640625), float3(0.119999997317790985107421875, 0.3300000131130218505859375, 0.75), float3(0.60000002384185791015625 * _1691.duskGlow.w));
    float3 clear = mix(float3(0.001599999959580600261688232421875, 0.00319999991916120052337646484375, 0.011500000022351741790771484375), fast::max(noon, float3(0.0)), float3(daylight(_1691))) + (float3(0.01200000010430812835693359375, 0.034000001847743988037109375, 0.119999997317790985107421875) * twilight(weather, _1691));
    return mix(clear, horizonColor(weather, _1691, thunder) * 0.89999997615814208984375, float3(fast::max(smoothstep(0.3499999940395355224609375, 1.0, weather.x), 0.800000011920928955078125 * weather.z)));
}

static inline __attribute__((always_inline))
void setDaylight(thread float4& weather, constant Frame& _1691, thread float& thunder, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, thread float3& emberLight)
{
    sunLight = sunColor(weather, _1691);
    domeLight = domeColor(weather, _1691, thunder);
    zenithLight = zenithColor(weather, _1691, thunder);
    float3 _2986 = horizonColor(weather, _1691, thunder);
    airLight = _2986;
    coverLight = _2986;
    lateLight = _1691.afterglow.xyz * late(weather, _1691);
    emberLight = _1691.duskGlow.xyz * late(weather, _1691);
    if (_1691.frontCount == 0)
    {
        return;
    }
    float4 local = weather;
    float loud = thunder;
    weather = _1691.baseWeather;
    thunder = _1691.baseThunder;
    airLight = horizonColor(weather, _1691, thunder);
    lateLight = _1691.afterglow.xyz * late(weather, _1691);
    emberLight = _1691.duskGlow.xyz * late(weather, _1691);
    weather = local;
    thunder = loud;
}

static inline __attribute__((always_inline))
void setDaylight(thread const float2& place, thread float4& weather, constant Frame& _1691, thread float& thunder, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, thread float3& emberLight)
{
    float2 param = place;
    visitWeather(param, weather, _1691, thunder);
    setDaylight(weather, _1691, thunder, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight);
}

static inline __attribute__((always_inline))
void dimHalls(constant Frame& _1691, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& airLight, thread float3& position)
{
    bool _3072 = position.y > 3.900000095367431640625;
    bool _3080;
    if (!_3072)
    {
        _3080 = position.y < (-0.5);
    }
    else
    {
        _3080 = _3072;
    }
    if (_3080)
    {
        return;
    }
    float dark = 0.0;
    float share = 1.0;
    for (int i = 0; i < 3; i++)
    {
        float depth = _3106[i].y - position.z;
        bool _3123 = abs(position.x - _3106[i].x) < 7.099999904632568359375;
        bool _3132;
        if (_3123)
        {
            _3132 = depth < _3106[i].z;
        }
        else
        {
            _3132 = _3123;
        }
        if (_3132)
        {
            dark = fast::max(dark, fast::clamp(depth / 3.0, 0.0, 1.0));
            share = _3106[i].w;
        }
    }
    float3 night = float3(0.070000000298023223876953125, 0.0900000035762786865234375, 0.14000000059604644775390625) * share;
    float3 flash = flashLight(_1691);
    domeLight = mix(domeLight, fast::min(domeLight - flash, night) + flash, float3(dark));
    airLight = mix(airLight, fast::min(airLight, night), float3(dark));
    zenithLight = mix(zenithLight, fast::min(zenithLight, night), float3(dark));
    sunLight *= (1.0 - dark);
}

static inline __attribute__((always_inline))
bool submerged(constant Frame& _1691)
{
    return _1691.fogDistance < 0.0;
}

static inline __attribute__((always_inline))
int kindOf(thread const int& tag)
{
    if (tag == 8)
    {
        return 5;
    }
    if (((tag == 3) || (tag == 6)) || (tag == 7))
    {
        return 4;
    }
    if ((((((tag >= 9) && (tag <= 11)) || (tag == 21)) || (tag == 22)) || (tag == 25)) || (tag == 26))
    {
        return 3;
    }
    if ((((((tag == 16) || (tag == 17)) || (tag == 20)) || (tag == 23)) || (tag == 30)) || (tag == 31))
    {
        return 2;
    }
    return int(tag == 61);
}

static inline __attribute__((always_inline))
bool drawnElsewhere(thread const int& tag)
{
    int param = tag;
    int kind = kindOf(param);
    bool _2263;
    if (!false)
    {
        bool _2255 = kind != 0;
        bool _2262;
        if (_2255)
        {
            _2262 = !(false && (kind == 0));
        }
        else
        {
            _2262 = _2255;
        }
        _2263 = _2262;
    }
    else
    {
        _2263 = false;
    }
    return _2263;
}

static inline __attribute__((always_inline))
int tag()
{
    return 62;
}

static inline __attribute__((always_inline))
bool tagged(thread const int& value)
{
    int param = value;
    bool _20897 = !drawnElsewhere(param);
    bool _20903;
    if (_20897)
    {
        _20903 = tag() == value;
    }
    else
    {
        _20903 = _20897;
    }
    return _20903;
}

static inline __attribute__((always_inline))
float3 embers(thread const float& toward, thread float3& emberLight)
{
    return emberLight * (float3(0.89999997615814208984375 * powr(toward, 3.0)) + (float3(1.0, 1.4500000476837158203125, 0.800000011920928955078125) * (1.5 * powr(toward, 14.0))));
}

static inline __attribute__((always_inline))
float3 flashGlow(thread const float3& ray, constant Frame& _1691)
{
    if (_1691.storm.z <= 0.0)
    {
        return float3(0.0);
    }
    float3 strike = fast::normalize(float3(_1691.storm.x - _1691.eye[0u], 420.0, _1691.storm.y - _1691.eye[2u]));
    float toward = fast::max(dot(ray, strike), 0.0);
    return flashLight(_1691) * ((0.300000011920928955078125 + ((0.449999988079071044921875 * toward) * toward)) + (1.60000002384185791015625 * powr(toward, 14.0)));
}

static inline __attribute__((always_inline))
float3 airColor(thread const float3& ray, thread float4& weather, constant Frame& _1691, thread float& veil, thread float3& veilLight, thread float3& sunLight, thread float3& airLight, thread float3& emberLight)
{
    if (submerged(_1691))
    {
        float sky = smoothstep(-0.75, 0.949999988079071044921875, ray.y);
        float light = mix(0.0949999988079071044921875, 1.0, daylight(_1691)) * (1.0 - (0.36000001430511474609375 * weather.y));
        float depth = fast::max(0.0, (-_1691.eye[1u]) - 3.0);
        return (mix(float3(0.008000000379979610443115234375, 0.06800000369548797607421875, 0.10999999940395355224609375), float3(0.032999999821186065673828125, 0.319999992847442626953125, 0.3499999940395355224609375), float3(sky)) * light) * exp((-0.078000001609325408935546875) * depth);
    }
    float toward = fast::max(dot(ray, _1691.skySun.xyz), 0.0);
    float glow = (0.054999999701976776123046875 * powr(toward, 5.0)) + (0.12999999523162841796875 * powr(toward, 40.0));
    float param = toward;
    float3 low = ((sunLight * glow) * daylight(_1691)) + embers(param, emberLight);
    float3 param_1 = ray;
    return mix(airLight + low, veilLight, float3(veil)) + flashGlow(param_1, _1691);
}

static inline __attribute__((always_inline))
float tiled(thread const float3& axis, thread const float3& start, thread const float3& delta)
{
    float3 grid = start / float3(128.0);
    float3 local = delta + (fract(grid) * 128.0);
    return dot(local, axis) + fract(dot(floor(grid), fract(axis * 128.0)));
}

static inline __attribute__((always_inline))
float2 pattern(thread const Face& face, thread const float& scale, constant Frame& _1691, thread float3& offset)
{
    float3 param = face.side * scale;
    float3 param_1 = float3(_1691.origin);
    float3 param_2 = offset;
    float3 param_3 = face.up * scale;
    float3 param_4 = float3(_1691.origin);
    float3 param_5 = offset;
    return float2(tiled(param, param_1, param_2), tiled(param_3, param_4, param_5));
}

static inline __attribute__((always_inline))
float2 ground(thread const float& scale, constant Frame& _1691, thread float3& offset)
{
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = scale;
    return pattern(param, param_1, _1691, offset);
}

static inline __attribute__((always_inline))
float2 seaState(thread const float4& air)
{
    float swell = ((0.3300000131130218505859375 + (0.20000000298023223876953125 * air.x)) + (0.319999992847442626953125 * air.y)) + (0.1500000059604644775390625 * air.w);
    float wind = (0.12999999523162841796875 + ((0.3400000035762786865234375 * air.x) * (1.0 - (0.64999997615814208984375 * air.z)))) + (0.63999998569488525390625 * air.y);
    return fast::clamp(float2(swell, wind), float2(0.0), float2(1.0));
}

static inline __attribute__((always_inline))
float4 stampAt(thread const float4& view, thread const float2& place, texture2d_array<float> stampMap, sampler stampMapSmplr)
{
    if (view.w == 0.0)
    {
        return float4(0.0);
    }
    float2 at = (place - view.xy) / float2(view.z);
    float2 border = abs(at - float2(0.5));
    float3 _20678 = float3(at, view.w - 1.0);
    return stampMap.sample(stampMapSmplr, _20678.xy, uint(rint(_20678.z)), level(0.0)) * (1.0 - smoothstep(0.439999997615814208984375, 0.4900000095367431640625, fast::max(border.x, border.y)));
}

static inline __attribute__((always_inline))
float4 rippleAt(thread const float2& place, thread const float& pixel, thread float4& weather, constant Frame& _1691, texture2d_array<float> stampMap, sampler stampMapSmplr)
{
    float4 param = weather;
    float wind = seaState(param).y;
    float4 param_1 = _1691.wakes;
    float2 param_2 = place;
    float4 water = stampAt(param_1, param_2, stampMap, stampMapSmplr) * (1.0 - smoothstep(0.07999999821186065673828125, 0.3499999940395355224609375, pixel));
    float4 _20732 = water;
    float4 _20737 = water;
    float2 _20740 = _20737.xy / float2(1.0 + (1.60000002384185791015625 * length(_20732.xy)));
    water.x = _20740.x;
    water.y = _20740.y;
    return float4(water.xy * (1.0 - (0.89999997615814208984375 * smoothstep(0.3499999940395355224609375, 0.949999988079071044921875, wind))), 0.0, water.w);
}

static inline __attribute__((always_inline))
float curtainDensity(constant Frame& _1691)
{
    return mix(0.001550000044517219066619873046875, 0.0062000001780688762664794921875, cold(_1691));
}

static inline __attribute__((always_inline))
float airDensity(thread const float4& sky, constant Frame& _1691)
{
    float _9231;
    if (_1691.fogDistance > 0.0)
    {
        _9231 = _1691.fogDistance;
    }
    else
    {
        _9231 = 3140.0;
    }
    float reach = _9231;
    return (((0.0003600000054575502872467041015625 * (3140.0 / reach)) * (1.0 + (0.699999988079071044921875 * _1691.duskGlow.w))) + (curtainDensity(_1691) * sky.y)) + (((0.02099999971687793731689453125 * sky.z) * sky.z) * sky.z);
}

static inline __attribute__((always_inline))
float2 crossedFronts(thread const float3& ray, thread const float& reach, constant Frame& _1691)
{
    float2 sum = float2(0.0);
    float level0 = fast::max(length(ray.xz), 0.001000000047497451305389404296875);
    float2 ahead = ray.xz / float2(level0);
    float2 roof = float2(1290.0 / (fast::max(ray.y, 0.0) + 0.100000001490116119384765625), 1000000.0);
    float2 floors = float2(0.0);
    if (ray.y > 0.0)
    {
        roof.y = (fast::max(150.0 - _1691.eye[1u], 0.0) / ray.y) * level0;
    }
    else
    {
        floors.y = (fast::max(_1691.eye[1u] - 150.0, 0.0) / fast::max(-ray.y, 9.9999997473787516355514526367188e-05)) * level0;
    }
    float2 last = fast::min(roof, float2(reach * level0));
    for (int i = 0; i < _1691.frontCount; i++)
    {
        float4 spot = _1691.front[3 * i];
        float2 from = (float2(_1691.eye[0], _1691.eye[2]) - spot.xy) / float2(spot.z);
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
        float2 share = _1691.front[(3 * i) + 2].yz;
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
float3 rainbowLight(thread const float3& ray, thread const float& rain, constant Frame& _1691)
{
    if (_1691.rainbow <= 0.0)
    {
        return float3(0.0);
    }
    float away = degrees(acos(fast::clamp(-dot(ray, _1691.skySun.xyz), -1.0, 1.0)));
    if (away > 57.0)
    {
        return float3(0.0);
    }
    float param = (away - 40.59999847412109375) / 1.7999999523162841796875;
    float3 first = bowColors(param) + float3(0.1599999964237213134765625 * (1.0 - smoothstep(39.0, 42.0, away)));
    float param_1 = (53.40000152587890625 - away) / 3.0;
    float3 second = bowColors(param_1) * smoothstep(1.2000000476837158203125, 3.599999904632568359375, rain);
    float param_2 = fast::max(_1691.skySun.y, 0.0);
    return (throughAir(param_2, _1691) * (0.100000001490116119384765625 * _1691.rainbow)) * (first + (second * 0.2599999904632568359375));
}

static inline __attribute__((always_inline))
float veilAlong(thread const float3& ray, thread const float& distanceToEye, constant Frame& _1691, thread float& veil, thread float3& veilLight)
{
    if (_1691.frontCount == 0)
    {
        return 0.0;
    }
    float3 param = ray;
    float param_1 = distanceToEye;
    float2 thick = crossedFronts(param, param_1, _1691) * mix(float2(0.00340000004507601261138916015625, 0.006000000052154064178466796875), float2(curtainDensity(_1691), 0.02099999971687793731689453125), _1691.weatherHere.yz);
    float sum = thick.x + thick.y;
    if (sum < 9.9999997473787516355514526367188e-05)
    {
        return 0.0;
    }
    veilLight = (greyColor(_1691) * ((mix(mix(0.4600000083446502685546875, 0.75, _1691.weatherHere.y), 1.0, cold(_1691)) * thick.x) + (mix(1.4500000476837158203125, 1.10000002384185791015625, _1691.weatherHere.z) * thick.y))) / float3(sum);
    float3 param_2 = ray;
    float param_3 = thick.x;
    veilLight += ((rainbowLight(param_2, param_3, _1691) * thick.x) / float3(sum));
    veil = 1.0 - exp(-sum);
    return sum;
}

static inline __attribute__((always_inline))
float3 hazeAt(thread const float& distanceToEye, constant Frame& _1691, thread float& veil, thread float3& veilLight, thread float3& position)
{
    if (submerged(_1691))
    {
        float d = distanceToEye / (-_1691.fogDistance);
        float3 transmission = exp(float3(-3.900000095367431640625, -1.5, -1.17999994754791259765625) * d);
        return float3(1.0) - (transmission * (1.0 - smoothstep(0.37999999523162841796875, 1.0, d)));
    }
    float fog = _1691.baseWeather.z;
    float _9371;
    if (_1691.fogDistance > 0.0)
    {
        _9371 = _1691.fogDistance;
    }
    else
    {
        _9371 = 3140.0;
    }
    float reach = _9371;
    float4 param = _1691.baseWeather;
    float density = airDensity(param, _1691);
    float2 ends = fast::max(float2(position.y, _1691.eye[1u]), float2(0.0));
    float2 low = exp(ends * (-0.006000000052154064178466796875));
    float layer = ((low.x + low.y) + (4.0 * sqrt(low.x * low.y))) / 6.0;
    density *= mix(1.0, fast::max(0.4199999868869781494140625, layer), fog);
    float3 scatter = mix(float3(0.7200000286102294921875, 1.0, 1.41999995708465576171875), float3(1.0), float3(fast::clamp(fog + _1691.baseWeather.y, 0.0, 1.0)));
    float way = fast::max(0.0, distanceToEye - 3.0);
    float3 param_1 = fast::normalize(position - float3(_1691.eye));
    float param_2 = way;
    float _9438 = veilAlong(param_1, param_2, _1691, veil, veilLight);
    float curtain = _9438;
    veil = fast::max(veil, curtain / ((curtain + (way * density)) + 9.9999997473787516355514526367188e-05));
    float3 fade = float3(1.0) - exp((scatter * ((-way) * density)) - float3(curtain));
    return mix(fade, float3(1.0), float3(smoothstep(0.4600000083446502685546875 * reach, reach, distanceToEye)));
}

static inline __attribute__((always_inline))
float3 underside(thread const float3& ray, thread const float& dist, thread float4& weather, constant Frame& _1691, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& emberLight, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, texture2d_array<float> stampMap, sampler stampMapSmplr)
{
    float3 param = ray;
    float3 deep = airColor(param, weather, _1691, veil, veilLight, sunLight, airLight, emberLight);
    float param_1 = 0.0570000000298023223876953125;
    float2 a = noiseMap.sample(noiseMapSmplr, (ground(param_1, _1691, offset) + (float2(0.01899999938905239105224609375, 0.006000000052154064178466796875) * _1691.time))).xw;
    float param_2 = 0.12399999797344207763671875;
    float2 b = noiseMap.sample(noiseMapSmplr, (ground(param_2, _1691, offset) + (float2(-0.0130000002682209014892578125, -0.017999999225139617919921875) * _1691.time))).wx;
    float2 param_3 = position.xz;
    float param_4 = length(fwidth(position.xz));
    float2 rings = rippleAt(param_3, param_4, weather, _1691, stampMap, stampMapSmplr).xy;
    float3 ripple = fast::normalize((ray + (float3(a.x - b.x, 0.0, a.y - b.y) * 0.300000011920928955078125)) + (float3(rings.x, 0.0, rings.y) * 0.5));
    float cone = smoothstep(0.569999992847442626953125, 0.730000019073486328125, ripple.y);
    float flash = powr(fast::max(0.0, dot(ripple, fast::normalize(_1691.skySun.xyz + float3(0.0, 0.540000021457672119140625, 0.0)))), 38.0);
    float3 light = (domeLight * (0.7400000095367431640625 + (0.36000001430511474609375 * b.y))) + ((sunLight * flash) * daylight(_1691));
    float3 ceiling = mix(deep * (0.730000019073486328125 + (0.800000011920928955078125 * a.x)), float3(0.430000007152557373046875, 0.87000000476837158203125, 0.959999978542327880859375) * light, float3(cone));
    float param_5 = dist * 0.7200000286102294921875;
    float3 _23410 = hazeAt(param_5, _1691, veil, veilLight, position);
    return mix(ceiling, deep, _23410);
}

static inline __attribute__((always_inline))
float3 display(thread const float3& light)
{
    float3 x = light * 1.08000004291534423828125;
    float peak = fast::max(fast::max(x.x, x.y), fast::max(x.z, 9.9999997473787516355514526367188e-05));
    return sqrt(mix(x * ((1.0 - exp(-peak)) / peak), float3(1.0) - exp(-x), float3(0.4000000059604644775390625)));
}

static inline __attribute__((always_inline))
float3 exposed(thread const float3& light, constant Frame& _1691)
{
    float3 _2544;
    if (_1691.linearTarget > 0.0)
    {
        _2544 = light;
    }
    else
    {
        float3 param = light;
        _2544 = display(param);
    }
    return _2544;
}

static inline __attribute__((always_inline))
float2 cloudDrift(thread const float2& from, thread const float& moment)
{
    return (from * 0.00120000005699694156646728515625) + (float2(0.01200000010430812835693359375, 0.0040000001899898052215576171875) * moment);
}

static inline __attribute__((always_inline))
float3 beforeDrift(thread const float3& ray, thread const float4& view, constant Frame& _1691)
{
    float2 param = float2(_1691.eye[0], _1691.eye[2]);
    float param_1 = _1691.time;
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
    float2 _10199;
    if (level0 > 0.0)
    {
        _10199 = ray.xz / float2(level0);
    }
    else
    {
        _10199 = float2(0.0);
    }
    float2 way = _10199;
    return float2(0.5) + ((way * 0.5) * sqrt(1.0 - fast::clamp(ray.y, 0.0, 1.0)));
}

static inline __attribute__((always_inline))
float4 billows(thread const float3& ray, constant Frame& _1691, texture2d<float> billowOld, sampler billowOldSmplr, texture2d<float> billowNew, sampler billowNewSmplr)
{
    float3 param = ray;
    float4 param_1 = _1691.billowView[0];
    float3 param_2 = beforeDrift(param, param_1, _1691);
    float3 param_3 = ray;
    float4 param_4 = _1691.billowView[1];
    float3 param_5 = beforeDrift(param_3, param_4, _1691);
    return (billowOld.sample(billowOldSmplr, domePlace(param_2), level(0.0)) * _1691.billowView[0].w) + (billowNew.sample(billowNewSmplr, domePlace(param_5), level(0.0)) * _1691.billowView[1].w);
}

static inline __attribute__((always_inline))
float closedSky(thread float4& weather)
{
    return smoothstep(0.550000011920928955078125, 1.0, weather.x);
}

static inline __attribute__((always_inline))
float moonGround(thread const float2& p, thread const float4& rough)
{
    float bright = 1.0;
    float light = 0.0;
    float2 frayed = (p + ((rough.xw - float2(0.5)) * 0.3400000035762786865234375)) + ((rough.yz - float2(0.5)) * 0.1599999964237213134765625);
    for (int i = 0; i < 11; i++)
    {
        bright *= (1.0 - (0.519999980926513671875 * (1.0 - smoothstep(0.449999988079071044921875 * _9811[i].z, 1.4500000476837158203125 * _9811[i].z, length(frayed - _9811[i].xy)))));
    }
    for (int i_1 = 0; i_1 < 4; i_1++)
    {
        light += exp((-length(p - _9859[i_1].xy)) / _9859[i_1].z);
    }
    float2 south = p - float2(-0.14000000059604644775390625, -0.680000007152557373046875);
    float angle = precise::atan2(south.y, south.x);
    float ray = 0.5 + (0.5 * sin((9.0 * angle) + (2.0 * sin(4.0 * angle))));
    light += ((0.449999988079071044921875 * ray) * exp((-2.2000000476837158203125) * length(south)));
    return (fast::max(bright, 0.4199999868869781494140625) + (0.319999992847442626953125 * light)) + (0.36000001430511474609375 * (rough.w - 0.5));
}

static inline __attribute__((always_inline))
float4 moonDisc(thread const float3& ray, constant Frame& _1691, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    if (dot(ray, _1691.moon.xyz) < 0.999599993228912353515625)
    {
        return float4(0.0);
    }
    float3 side = fast::normalize(cross(_1691.moon.xyz, float3(-0.4000000059604644775390625, 0.60000002384185791015625, -0.6928203105926513671875)));
    float3 up = cross(side, _1691.moon.xyz);
    float2 p = float2(dot(ray, side), dot(ray, up)) / float2(0.02150000073015689849853515625);
    float square = dot(p, p);
    if (square >= 1.0)
    {
        return float4(0.0);
    }
    float4 rough = noiseMap.sample(noiseMapSmplr, ((p * 0.20999999344348907470703125) + float2(0.37000000476837158203125)), level(0.0));
    float4 dents = noiseMap.sample(noiseMapSmplr, ((p * 0.3300000131130218505859375) + float2(0.10999999940395355224609375)), level(0.0));
    float2 slope = p + ((dents.xw - float2(0.5)) * 0.2199999988079071044921875);
    float3 normal = fast::normalize(((side * slope.x) + (up * slope.y)) - (_1691.moon.xyz * sqrt(1.0 - square)));
    float lit = smoothstep(-0.02999999932944774627685546875, 0.300000011920928955078125, dot(normal, fast::normalize(_1691.skySun.xyz)));
    float2 param = p;
    float4 param_1 = rough;
    float3 light = (((float3(0.980000019073486328125, 1.0, 1.0) * lit) * mix(1.0, 0.4000000059604644775390625, daylight(_1691))) + float3(0.006000000052154064178466796875, 0.0089999996125698089599609375, 0.014999999664723873138427734375)) * moonGround(param, param_1);
    float cover = 1.0 - smoothstep(0.89999997615814208984375, 1.0, sqrt(square));
    return float4(light, 1.0) * cover;
}

static inline __attribute__((always_inline))
float3 celestial(thread const float3& ray, constant Frame& _1691)
{
    float3 noon = fast::normalize(_1691.skySun.xyz - (float3(-0.4000000059604644775390625, 0.60000002384185791015625, -0.6928203105926513671875) * dot(_1691.skySun.xyz, float3(-0.4000000059604644775390625, 0.60000002384185791015625, -0.6928203105926513671875))));
    return float3(dot(ray, noon), dot(ray, cross(float3(-0.4000000059604644775390625, 0.60000002384185791015625, -0.6928203105926513671875), noon)), dot(ray, float3(-0.4000000059604644775390625, 0.60000002384185791015625, -0.6928203105926513671875)));
}

static inline __attribute__((always_inline))
float grain(thread const float2& p)
{
    float3 q = fract(p.xyx * float3(0.103100001811981201171875, 0.10300000011920928955078125, 0.097300000488758087158203125));
    q += float3(dot(q, q.yzx + float3(33.3300018310546875)));
    return fract((q.x + q.y) * q.z);
}

static inline __attribute__((always_inline))
float3 stars(thread const float3& c)
{
    float3 size = abs(c);
    float _9630;
    if (size.x > fast::max(size.y, size.z))
    {
        _9630 = 0.0;
    }
    else
    {
        _9630 = (size.y > size.z) ? 1.0 : 2.0;
    }
    float face = _9630;
    float3 _9644;
    if (face == 0.0)
    {
        _9644 = c.yzx;
    }
    else
    {
        float3 _9652;
        if (face == 1.0)
        {
            _9652 = c.zxy;
        }
        else
        {
            _9652 = c;
        }
        _9644 = _9652;
    }
    float3 q = _9644;
    float2 cell = floor(atan(q.xy / float2(abs(q.z))) * 71.30141448974609375);
    float2 seed = (cell + float2(151.0 * (face + (3.0 * step(0.0, q.z))))) + float2(0.5);
    float2 param = seed;
    float rank = grain(param) / 0.07500000298023223876953125;
    if (rank >= 1.0)
    {
        return float3(0.0);
    }
    float2 param_1 = seed + float2(71.90000152587890625);
    float2 param_2 = seed + float2(17.299999237060546875);
    float2 place = tan(((cell + float2(0.300000011920928955078125)) + (float2(grain(param_1), grain(param_2)) * 0.4000000059604644775390625)) / float2(71.30141448974609375));
    float3 from = q - fast::normalize(float3(place, sign(q.z)));
    float power = powr(1.0 - rank, 7.0);
    float wide = 0.0008500000112690031528472900390625 + (0.00054999999701976776123046875 * power);
    float2 param_3 = seed + float2(39.200000762939453125);
    float3 color = mix(float3(1.10000002384185791015625, 0.7599999904632568359375, 0.5), float3(0.7200000286102294921875, 0.86000001430511474609375, 1.12000000476837158203125), float3(smoothstep(0.100000001490116119384765625, 0.60000002384185791015625, grain(param_3))));
    return (color * (0.12999999523162841796875 + (1.89999997615814208984375 * power))) * exp((-dot(from, from)) / (wide * wide));
}

static inline __attribute__((always_inline))
float3 milkyWay(thread const float3& c, constant Frame& _1691, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float aside = dot(c, float3(0.300000011920928955078125, 0.865999996662139892578125, 0.4000000059604644775390625));
    float ahead = dot(c, float3(-0.800000011920928955078125, 0.0, 0.60000002384185791015625));
    bool _9511 = _1691.milky <= 0.0;
    bool _9518;
    if (!_9511)
    {
        _9518 = abs(aside) > 0.550000011920928955078125;
    }
    else
    {
        _9518 = _9511;
    }
    if (_9518)
    {
        return float3(0.0);
    }
    float2 place = float2(precise::atan2(dot(c, float3(0.519599974155426025390625, -0.5, 0.692799985408782958984375)), ahead), aside) / float2(6.283185482025146484375);
    float4 broad = noiseMap.sample(noiseMapSmplr, (place * 4.0), level(1.0));
    float4 fine = noiseMap.sample(noiseMapSmplr, ((place * 11.0) + float2(0.300000011920928955078125)), level(1.0));
    float knots = smoothstep(0.25, 0.800000011920928955078125, (0.550000011920928955078125 * broad.x) + (0.449999988079071044921875 * fine.w));
    float middle = (aside + (0.1599999964237213134765625 * (broad.w - 0.5))) / (0.12999999523162841796875 + (0.0500000007450580596923828125 * ahead));
    float lane = (aside + (0.12999999523162841796875 * (fine.x - 0.5))) / 0.039999999105930328369140625;
    float glow = (exp((-middle) * middle) * (0.550000011920928955078125 + (0.75 * knots))) * (1.0 + (0.4000000059604644775390625 * ahead));
    glow *= (1.0 - ((0.75 * exp((-lane) * lane)) * smoothstep(0.3499999940395355224609375, 0.60000002384185791015625, broad.w + (0.1500000059604644775390625 * ahead))));
    return mix(float3(0.0130000002682209014892578125, 0.017999999225139617919921875, 0.02999999932944774627685546875), float3(0.02999999932944774627685546875, 0.0309999994933605194091796875, 0.03599999845027923583984375), float3(knots)) * (_1691.milky * glow);
}

static inline __attribute__((always_inline))
float3 nightSky(thread const float3& ray, thread const float& sharp, constant Frame& _1691, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float3 param = ray;
    float4 disc = moonDisc(param, _1691, noiseMap, noiseMapSmplr) * sharp;
    float dark = 1.0 - (2.0 * daylight(_1691));
    if (dark <= 0.0)
    {
        return disc.xyz;
    }
    float3 param_1 = ray;
    float3 c = celestial(param_1, _1691);
    float3 param_2 = c;
    float3 param_3 = c;
    return disc.xyz + ((stars(param_2) + milkyWay(param_3, _1691, noiseMap, noiseMapSmplr)) * (((1.0 - disc.w) * dark) * smoothstep(0.02999999932944774627685546875, 0.300000011920928955078125, ray.y)));
}

static inline __attribute__((always_inline))
float3 lateSky(thread const float3& ray, constant Frame& _1691, thread float3& lateLight)
{
    float west = 0.5 + (0.5 * dot(fast::normalize(ray.xz + float2(9.9999997473787516355514526367188e-05)), fast::normalize(_1691.skySun.xz + float2(9.9999997473787516355514526367188e-05))));
    float east = 1.0 - west;
    float belt = ((ray.y - 0.10999999940395355224609375) - (0.89999997615814208984375 * fast::max(-_1691.skySun.y, 0.0))) / 0.07500000298023223876953125;
    float purple = (ray.y - 0.2700000107288360595703125) / 0.189999997615814208984375;
    return lateLight * ((((0.60000002384185791015625 * east) * east) * exp((-belt) * belt)) + ((((0.75 * west) * west) * west) * exp((-purple) * purple)));
}

static inline __attribute__((always_inline))
float wispAt(thread const float2& p, constant Frame& _1691, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float field = noiseMap.sample(noiseMapSmplr, ((p * 0.032999999821186065673828125) + float2(0.2700000107288360595703125)), level(0.0)).x;
    float2 along = float2((0.86000001430511474609375 * p.x) + (0.5099999904632568359375 * p.y), (0.86000001430511474609375 * p.y) - (0.5099999904632568359375 * p.x)) + float2(0.89999997615814208984375 * (field - 0.5));
    float streaks = (0.62000000476837158203125 * noiseMap.sample(noiseMapSmplr, (along * float2(0.0350000001490116119384765625, 0.20999999344348907470703125)), level(0.0)).w) + (0.37999999523162841796875 * noiseMap.sample(noiseMapSmplr, ((along * float2(0.10999999940395355224609375, 0.829999983310699462890625)) + float2(0.4000000059604644775390625)), level(0.0)).w);
    float flakes = ((0.7200000286102294921875 * noiseMap.sample(noiseMapSmplr, (along * float2(0.300000011920928955078125, 0.439999997615814208984375)), level(0.0)).w) + (0.36000001430511474609375 * noiseMap.sample(noiseMapSmplr, ((along * float2(0.660000026226043701171875, 0.920000016689300537109375)) + float2(0.699999988079071044921875)), level(1.0)).w)) - 0.0199999995529651641845703125;
    return mix(streaks, flakes, _1691.ripples) + (0.550000011920928955078125 * (field - 0.5));
}

static inline __attribute__((always_inline))
float3 cloudDome(constant Frame& _1691, thread float3& domeLight)
{
    return domeLight * (1.0 - (0.660000026226043701171875 * (nightfall(_1691) - moonlight(_1691))));
}

static inline __attribute__((always_inline))
float3 behindWisps(thread const float3& sky, thread const float3& ray, thread const float& toward, constant Frame& _1691, thread float3& domeLight, thread float3& lateLight, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float edge = mix(0.7400000095367431640625, 0.36000001430511474609375, _1691.afterglow.w);
    float soft = mix(0.300000011920928955078125, 0.4000000059604644775390625, _1691.ripples);
    float2 param = float2(_1691.eye[0], _1691.eye[2]);
    float param_1 = _1691.time;
    float2 param_2 = (ray.xz / float2(ray.y + 0.070000000298023223876953125)) + (cloudDrift(param, param_1) * 0.300000011920928955078125);
    float cover = smoothstep(edge, edge + soft, wispAt(param_2, _1691, noiseMap, noiseMapSmplr));
    cover *= (0.800000011920928955078125 * smoothstep(0.0199999995529651641845703125, 0.1599999964237213134765625, ray.y));
    float above = fast::max(_1691.skySun.y + 0.070000000298023223876953125, 0.0);
    float param_3 = above;
    float3 direct = (throughAir(param_3, _1691) * smoothstep(0.0, 0.100000001490116119384765625, above)) * (0.23999999463558197021484375 + (0.5 * powr(toward, 8.0)));
    float3 light = (direct + (cloudDome(_1691, domeLight) * 0.75)) + (lateLight * (0.89999997615814208984375 + ((0.89999997615814208984375 * toward) * toward)));
    return mix(sky, light, float3(cover));
}

static inline __attribute__((always_inline))
float2 cloudsAlong(thread const float3& ray, thread const float2& from, constant Frame& _1691)
{
    float2 param = from;
    float param_1 = _1691.time;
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
    float _3240 = cloudBody(param, param_1, param_2, noiseMap, noiseMapSmplr);
    float2 drift = param_2;
    float body = _3240;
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
float3 bolt(thread const float3& ray, constant Frame& _1691)
{
    float seed = floor(_1691.storm.x) + (0.37000000476837158203125 * floor(_1691.storm.y));
    float2 way = _1691.storm.xy - float2(_1691.eye[0], _1691.eye[2]);
    float far = length(way);
    float ahead = dot(ray.xz, way) / far;
    bool _10579 = (far < 300.0) || (ahead < 0.0500000007450580596923828125);
    bool _10588;
    if (!_10579)
    {
        float2 param = float2(seed, 3.0);
        _10588 = grain(param) > 0.5;
    }
    else
    {
        _10588 = _10579;
    }
    if (_10588)
    {
        return float3(0.0);
    }
    float2 place = ((float2(dot(ray.xz, float2(-way.y, way.x)) / far, ray.y) * far) / float2(ahead)) + float2(0.0, _1691.eye[1u]);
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
    float _10723;
    if (split > 0.0)
    {
        _10723 = (0.3499999940395355224609375 * shine.y) * smoothstep(0.550000011920928955078125, 0.300000011920928955078125, split);
    }
    else
    {
        _10723 = 0.0;
    }
    float light = shine.x + _10723;
    return ((float3(5.0, 5.599999904632568359375, 7.5) * light) * sqrt(_1691.storm.z)) * exp((-far) / 2600.0);
}

static inline __attribute__((always_inline))
float3 flashSky(thread const float3& ray, constant Frame& _1691, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float3 param = ray;
    float2 param_1 = float2(_1691.eye[0], _1691.eye[2]);
    float2 param_2 = cloudsAlong(param, param_1, _1691);
    float folds = cloudAt(param_2, noiseMap, noiseMapSmplr);
    float3 param_3 = ray;
    float3 param_4 = ray;
    return (flashGlow(param_3, _1691) * (0.3499999940395355224609375 + (1.2999999523162841796875 * folds))) + bolt(param_4, _1691);
}

static inline __attribute__((always_inline))
float3 skyBehind(thread const float3& ray, thread float4& cloud, thread const float3& air, thread float4& weather, constant Frame& _1691, thread float& veil, thread float3& veilLight, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& lateLight, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float3 param = ray;
    float param_1 = 1000000.0;
    float _10779 = veilAlong(param, param_1, _1691, veil, veilLight);
    bool curtain = _10779 > 0.0;
    float _10783;
    if (curtain)
    {
        _10783 = (1.0 - veil) * (1.0 - veil);
    }
    else
    {
        _10783 = 1.0;
    }
    float sharp = _10783;
    float day = daylight(_1691);
    float toward = fast::max(dot(ray, _1691.skySun.xyz), 0.0);
    float lunar = fast::max(dot(ray, _1691.moon.xyz), 0.0);
    float3 sky = mix(air, zenithLight, float3(1.0 - exp((-4.0) * ray.y)));
    sky += (((_1691.duskGlow.xyz * dusk(weather, _1691)) * powr(toward, 3.0)) * exp((-4.5) * ray.y));
    float3 param_2 = ray;
    float param_3 = sharp;
    sky += (nightSky(param_2, param_3, _1691, noiseMap, noiseMapSmplr) * (1.0 - closedSky(weather)));
    float3 param_4 = ray;
    sky += lateSky(param_4, _1691, lateLight);
    sky += (((sunLight * day) * (1.0 + (1.5 * _1691.duskGlow.w))) * ((0.0500000007450580596923828125 * powr(toward, 24.0)) + (0.4199999868869781494140625 * powr(toward, 420.0))));
    sky += ((((sunLight * sharp) * day) * 14.0) * smoothstep(0.999859988689422607421875, 0.999949991703033447265625, toward));
    sky += ((float3(0.0309999994933605194091796875, 0.03599999845027923583984375, 0.0430000014603137969970703125) * moonlight(_1691)) * powr(lunar, 90.0));
    if (_1691.afterglow.w > 0.0)
    {
        float3 param_5 = sky;
        float3 param_6 = ray;
        float param_7 = toward;
        sky = behindWisps(param_5, param_6, param_7, _1691, domeLight, lateLight, noiseMap, noiseMapSmplr);
    }
    cloud *= smoothstep(0.004999999888241291046142578125, 0.10999999940395355224609375, ray.y);
    sky = (sky * (1.0 - cloud.w)) + cloud.xyz;
    sky = mix(sky, air, float3(fast::max(_1691.baseWeather.z * 0.85000002384185791015625, exp((-32.0) * ray.y))));
    if (curtain)
    {
        sky = mix(sky, veilLight, float3(veil));
    }
    float3 _10940;
    if (_1691.storm.z > 0.0)
    {
        float3 param_8 = ray;
        _10940 = sky + flashSky(param_8, _1691, noiseMap, noiseMapSmplr);
    }
    else
    {
        _10940 = sky;
    }
    return _10940;
}

static inline __attribute__((always_inline))
float cloudEdge(thread float4& weather)
{
    return mix(0.555000007152557373046875, 0.300000011920928955078125, weather.x);
}

static inline __attribute__((always_inline))
float3 overcastLight(thread const float& density, thread float4& weather, constant Frame& _1691, thread float3& coverLight)
{
    return (coverLight * (0.800000011920928955078125 + (1.0499999523162841796875 * (density - 0.449999988079071044921875)))) * ((1.0 - (0.180000007152557373046875 * weather.y)) - (0.3400000035762786865234375 * fast::max(weather.y - _1691.weatherHere.y, 0.0)));
}

static inline __attribute__((always_inline))
float4 cloudColor(thread const float3& ray, thread const float& toward, thread float4& weather, constant Frame& _1691, thread float3& sunLight, thread float3& domeLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float3 param = ray;
    float2 param_1 = float2(_1691.eye[0], _1691.eye[2]);
    float2 p = cloudsAlong(param, param_1, _1691);
    float2 param_2 = p;
    float density = cloudAt(param_2, noiseMap, noiseMapSmplr);
    float threshold = cloudEdge(weather);
    float cover = smoothstep(threshold - 0.00999999977648258209228515625, threshold + 0.12999999523162841796875, density);
    cover = mix(cover, 1.0, closedSky(weather));
    float2 lit = fast::normalize(_1691.skySun.xz + float2(9.9999997473787516355514526367188e-05)) * 0.3400000035762786865234375;
    float2 param_3 = p + lit;
    float shade = 1.0 - exp((-1.5) * fast::max(((cloudAt(param_3, noiseMap, noiseMapSmplr) - threshold) * 5.19999980926513671875) + (0.449999988079071044921875 * cover), 0.0));
    float rim = powr(toward, 9.0) * (1.0 - cover);
    float3 body = (cloudDome(_1691, domeLight) * mix(1.0499999523162841796875, 0.519999980926513671875, shade)) + (airLight * 0.300000011920928955078125);
    float3 direct = sunLight * ((0.4000000059604644775390625 * (1.0 - (0.819999992847442626953125 * shade))) + (1.10000002384185791015625 * rim));
    direct += ((lateLight * (0.60000002384185791015625 + ((1.2000000476837158203125 * toward) * toward))) * (1.0 - (0.60000002384185791015625 * shade)));
    body = (body + direct) * mix(0.550000011920928955078125, 1.0, daylight(_1691));
    float param_4 = density;
    return float4(mix(body, overcastLight(param_4, weather, _1691, coverLight), float3(closedSky(weather))), cover);
}

static inline __attribute__((always_inline))
float3 cloudySky(thread const float3& ray, thread const float3& air, thread float4& weather, constant Frame& _1691, thread float& veil, thread float3& veilLight, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, texture2d<float> noiseMap, sampler noiseMapSmplr, texture2d<float> billowOld, sampler billowOldSmplr, texture2d<float> billowNew, sampler billowNewSmplr)
{
    if ((_1691.billowView[0].w + _1691.billowView[1].w) > 0.0)
    {
        float3 param = ray;
        float3 param_1 = ray;
        float4 param_2 = billows(param, _1691, billowOld, billowOldSmplr, billowNew, billowNewSmplr);
        float3 param_3 = air;
        float3 _10969 = skyBehind(param_1, param_2, param_3, weather, _1691, veil, veilLight, sunLight, domeLight, zenithLight, lateLight, noiseMap, noiseMapSmplr);
        return _10969;
    }
    float3 param_4 = ray;
    float param_5 = fast::max(dot(ray, _1691.skySun.xyz), 0.0);
    float4 cloud = cloudColor(param_4, param_5, weather, _1691, sunLight, domeLight, coverLight, airLight, lateLight, noiseMap, noiseMapSmplr);
    float3 param_6 = ray;
    float4 param_7 = float4(cloud.xyz * cloud.w, cloud.w);
    float3 param_8 = air;
    float3 _10998 = skyBehind(param_6, param_7, param_8, weather, _1691, veil, veilLight, sunLight, domeLight, zenithLight, lateLight, noiseMap, noiseMapSmplr);
    return _10998;
}

static inline __attribute__((always_inline))
float2 cloudsAbove(thread const float3& ray, thread const float2& from, constant Frame& _1691, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float3 param = ray;
    float2 param_1 = from;
    float2 p = cloudsAlong(param, param_1, _1691);
    float2 frayed = ((noiseMap.sample(noiseMapSmplr, (p * 0.070000000298023223876953125), level(3.0)).xw - float2(0.5)) * 1500.0) + ((noiseMap.sample(noiseMapSmplr, (p * 0.189999997615814208984375), level(3.0)).wx - float2(0.5)) * 900.0);
    return (from + (ray.xz * (1290.0 / (ray.y + 0.100000001490116119384765625)))) + frayed;
}

static inline __attribute__((always_inline))
float3 skyColor(thread const float3& ray, thread float4& weather, constant Frame& _1691, thread float& thunder, thread float& veil, thread float3& veilLight, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, thread float3& emberLight, texture2d<float> noiseMap, sampler noiseMapSmplr, texture2d<float> billowOld, sampler billowOldSmplr, texture2d<float> billowNew, sampler billowNewSmplr)
{
    veil = 0.0;
    float3 param = ray;
    float3 air = airColor(param, weather, _1691, veil, veilLight, sunLight, airLight, emberLight);
    if (ray.y <= 0.0)
    {
        float3 param_1 = ray;
        float param_2 = 1000000.0;
        float _11013 = veilAlong(param_1, param_2, _1691, veil, veilLight);
        float3 _11015;
        if (_11013 > 0.0)
        {
            float3 param_3 = ray;
            _11015 = airColor(param_3, weather, _1691, veil, veilLight, sunLight, airLight, emberLight);
        }
        else
        {
            _11015 = air;
        }
        return _11015;
    }
    if (_1691.frontCount == 0)
    {
        float3 param_4 = ray;
        float3 param_5 = air;
        float3 _11034 = cloudySky(param_4, param_5, weather, _1691, veil, veilLight, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, noiseMap, noiseMapSmplr, billowOld, billowOldSmplr, billowNew, billowNewSmplr);
        return _11034;
    }
    float4 local = weather;
    float loud = thunder;
    float3 key = sunLight;
    float3 dome = domeLight;
    float3 zenith = zenithLight;
    float3 cover = coverLight;
    float3 param_6 = ray;
    float2 param_7 = float2(_1691.eye[0], _1691.eye[2]);
    float2 param_8 = cloudsAbove(param_6, param_7, _1691, noiseMap, noiseMapSmplr);
    setDaylight(param_8, weather, _1691, thunder, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight);
    float3 param_9 = ray;
    float3 param_10 = air;
    float3 _11062 = cloudySky(param_9, param_10, weather, _1691, veil, veilLight, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, noiseMap, noiseMapSmplr, billowOld, billowOldSmplr, billowNew, billowNewSmplr);
    float3 sky = _11062;
    weather = local;
    thunder = loud;
    sunLight = key;
    domeLight = dome;
    zenithLight = zenith;
    coverLight = cover;
    return sky;
}

static inline __attribute__((always_inline))
float flakeShape(thread const int& kind, thread const float2& p)
{
    float _23856;
    if (kind == 1)
    {
        _23856 = (0.439999997615814208984375 * (1.0 - (p.x * p.x))) - abs(p.y);
    }
    else
    {
        float _23873;
        if (kind == 2)
        {
            _23873 = fast::min(0.800000011920928955078125 - abs(p.x), 0.579999983310699462890625 - abs(p.y));
        }
        else
        {
            _23873 = 1.0 - length(p);
        }
        _23856 = _23873;
    }
    float edge = _23856;
    float _23893;
    if (kind == 3)
    {
        _23893 = smoothstep(0.0, 0.800000011920928955078125, edge);
    }
    else
    {
        _23893 = fast::clamp((edge / fast::max(fwidth(edge), 0.001000000047497451305389404296875)) + 0.5, 0.0, 1.0);
    }
    return _23893;
}

static inline __attribute__((always_inline))
float4 inLayer(thread const int& i, thread const float3& n, constant Frame& _1691, thread float3& offset)
{
    if (_1691.cascade[i].w == 0.0)
    {
        return float4(0.0);
    }
    float3 q = (_1691.shadowMatrix[i] * float4(offset + ((n * _1691.cascade[i].x) * 1.5), 1.0)).xyz;
    q.z -= ((_1691.cascade[i].x * 0.699999988079071044921875) / _1691.cascade[i].z);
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
float2 softEdge(thread const spvUnsafeArray<float4, 3>& at, thread float4& weather, constant Frame& _1691, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr)
{
    float wide = _1691.penumbra * (1.0 + (1.5 * fast::max(weather.z, 0.5 * weather.x)));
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
            float2 look = _3694[j] * 8.0;
            float2 param = at[i].xy + (look * _1691.cascade[i].y);
            float2 _3718 = renderUV(param);
            float3 _3723 = float3(_3718, float(i));
            float depth = shadowDepth.sample(shadowDepthSmplr, _3723.xy, uint(rint(_3723.z)), level(0.0)).x;
            float away = (at[i].z - depth) * _1691.cascade[i].z;
            float counts = fast::clamp((((0.5 * wide) * away) / (length(look) * _1691.cascade[i].x)) - 1.0, 0.0, 1.0);
            found += counts;
            nearness += (counts / fast::max(away, 0.00999999977648258209228515625));
            bool _3760 = away > 0.0;
            bool _3771;
            if (_3760)
            {
                _3771 = (wide * away) < (8.0 * _1691.cascade[i].x);
            }
            else
            {
                _3771 = _3760;
            }
            if (_3771)
            {
                blocked++;
            }
        }
    }
    float2 _3782;
    if (found == 0.0)
    {
        _3782 = float2(0.0);
    }
    else
    {
        _3782 = float2((wide * found) / nearness, fast::min(2.0 * found, 1.0));
    }
    return _3782;
}

static inline __attribute__((always_inline))
float tent(thread float3& q, thread const float& layer, thread const float& texel, texture2d_array<float> shadowMap, sampler shadowMapSmplr)
{
    float2 param = q.xy;
    float2 _3381 = renderUV(param);
    q.x = _3381.x;
    q.y = _3381.y;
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
        float4 _3511 = float4(x.x, y[j], layer, q.z);
        float4 _3523 = float4(x.y, y[j], layer, q.z);
        float4 _3535 = float4(x.z, y[j], layer, q.z);
        float3 row = float3(spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _3511.xy, uint(rint(_3511.z)), _3511.w), spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _3523.xy, uint(rint(_3523.z)), _3523.w), spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _3535.xy, uint(rint(_3535.z)), _3535.w));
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
            int _3827 = spvSMod(j + white, 2);
            for (int i = _3827; i < side; i += 2)
            {
                float2 at = (((float2(float(i), float(j)) + float2(0.5)) / float2(float(side))) * 2.0) - float2(1.0);
                float2 weight = float2(1.0) - (at * at);
                float share = weight.x * weight.y;
                float2 param = q.xy + (at * ((0.5 * width) * texel));
                float2 _3875 = renderUV(param);
                float4 _3881 = float4(_3875, layer, q.z);
                sum += (share * spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _3881.xy, uint(rint(_3881.z)), _3881.w));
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
float cloudLight(thread float4& weather, constant Frame& _1691, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float open = 1.0 - smoothstep(0.550000011920928955078125, 1.0, weather.x);
    bool _3336 = (_1691.cloudShade * open) <= 0.0;
    bool _3343;
    if (!_3336)
    {
        _3343 = _1691.sun[1u] <= 0.0199999995529651641845703125;
    }
    else
    {
        _3343 = _3336;
    }
    if (_3343)
    {
        return 1.0;
    }
    float edge = cloudEdge(weather);
    float3 param = float3(_1691.sun);
    float2 param_1 = position.xz;
    float2 param_2 = cloudsAlong(param, param_1, _1691);
    float cover = smoothstep(edge - 0.0599999986588954925537109375, edge + 0.070000000298023223876953125, cloudAt(param_2, noiseMap, noiseMapSmplr));
    return 1.0 - (((_1691.cloudShade * open) * smoothstep(0.0199999995529651641845703125, 0.1500000059604644775390625, _1691.sun[1u])) * cover);
}

static inline __attribute__((always_inline))
float sunlight(thread const float3& n, thread float4& weather, constant Frame& _1691, thread float3& offset, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, texture2d_array<float> shadowMap, sampler shadowMapSmplr, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr)
{
    int param = 0;
    float3 param_1 = n;
    int param_2 = 1;
    float3 param_3 = n;
    int param_4 = 2;
    float3 param_5 = n;
    spvUnsafeArray<float4, 3> _3923 = spvUnsafeArray<float4, 3>({ inLayer(param, param_1, _1691, offset), inLayer(param_2, param_3, _1691, offset), inLayer(param_4, param_5, _1691, offset) });
    spvUnsafeArray<float4, 3> at = _3923;
    bool _3927 = _1691.penumbra > 0.0;
    bool _3934;
    if (_3927)
    {
        _3934 = weather.x < 0.9900000095367431640625;
    }
    else
    {
        _3934 = _3927;
    }
    bool _3943;
    if (_3934)
    {
        _3943 = dot(n, float3(_1691.sun)) > (-0.3499999940395355224609375);
    }
    else
    {
        _3943 = _3934;
    }
    float2 _3944;
    if (_3943)
    {
        spvUnsafeArray<float4, 3> param_6 = at;
        _3944 = softEdge(param_6, weather, _1691, shadowDepth, shadowDepthSmplr);
    }
    else
    {
        _3944 = float2(0.0);
    }
    float2 edge = _3944;
    float light = 0.0;
    float open = 1.0;
    float _4012;
    for (int i = 0; (i < 3) && (open > 0.0040000001899898052215576171875); i++)
    {
        float width = edge.x / fast::max(_1691.cascade[i].x, 9.9999997473787516355514526367188e-05);
        float share = open * at[i].w;
        bool _3980 = i < 2;
        bool _3988;
        if (_3980)
        {
            _3988 = at[i + 1].w > 0.0;
        }
        else
        {
            _3988 = _3980;
        }
        if (_3988)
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
            float param_9 = _1691.cascade[i].y;
            float _4027 = tent(param_7, param_8, param_9, shadowMap, shadowMapSmplr);
            _4012 = _4027;
        }
        else
        {
            _4012 = 0.0;
        }
        float hit = _4012;
        if (soft > 0.0)
        {
            float3 param_10 = at[i].xyz;
            float param_11 = float(i);
            float param_12 = _1691.cascade[i].y;
            float param_13 = fast::min(width, 16.0);
            hit = mix(hit, soften(param_10, param_11, param_12, param_13, shadowMap, shadowMapSmplr), soft);
        }
        light += (share * hit);
        open -= share;
    }
    return (light + open) * cloudLight(weather, _1691, position, noiseMap, noiseMapSmplr);
}

static inline __attribute__((always_inline))
float3 linear(thread const float3& color)
{
    return color * ((color * ((color * 0.305306017398834228515625) + float3(0.6821711063385009765625))) + float3(0.01252287812530994415283203125));
}

static inline __attribute__((always_inline))
float highlightPower(thread const float& gloss)
{
    return exp2(2.0 + (9.0 * gloss));
}

static inline __attribute__((always_inline))
uint4 lampCell(thread const int3& cell, thread const int& level0, const device Cells& _18340)
{
    return _18340.lampCells[cell.x + (64 * (cell.z + (64 * (cell.y + (16 * level0)))))];
}

static inline __attribute__((always_inline))
uint4 lampsNearby(thread float3& position, const device Cells& _18340, const device Lamps& _18369)
{
    if (((device float*)&_18369.lampGrid[0])[3u] == 0.0)
    {
        return uint4(4294967295u);
    }
    for (int i = 0; i < 2; i++)
    {
        int3 cell = int3(floor((position - _18369.lampGrid[i].xyz) / float3(((device float*)&_18369.lampGrid[i])[3u])));
        bool _18403 = all(cell >= int3(0));
        bool _18410;
        if (_18403)
        {
            _18410 = all(cell < int3(64, 16, 64));
        }
        else
        {
            _18410 = _18403;
        }
        if (_18410)
        {
            int3 param = cell;
            int param_1 = i;
            return lampCell(param, param_1, _18340);
        }
    }
    return uint4(4294967295u);
}

static inline __attribute__((always_inline))
float4 throughWindows(constant Frame& _1691, thread float3& position, texture3d<float> windowVolume, sampler windowVolumeSmplr)
{
    float3 q = (position - _1691.skylight.xyz) / float3(144.0, 30.0, 144.0);
    float3 border = fast::clamp(float3(16.0, 7.0, 16.0) * fast::min(q, float3(1.0) - q), float3(0.0), float3(1.0));
    float _20374;
    if (q.y < 0.5)
    {
        _20374 = step(0.0, q.y);
    }
    else
    {
        _20374 = border.y;
    }
    float inside = fast::min(border.x, border.z) * _20374;
    float layer = fast::clamp(q.y * 20.0, 0.5, 19.5);
    float4 _20394;
    if (inside == 0.0)
    {
        _20394 = float4(0.0);
    }
    else
    {
        _20394 = windowVolume.sample(windowVolumeSmplr, float3(q.xz, layer / 44.0)) * inside;
    }
    return _20394;
}

static inline __attribute__((always_inline))
float daylightIn(thread const float4& stored)
{
    return fast::max(-stored.y, 0.0);
}

static inline __attribute__((always_inline))
float3 fromWindow(thread const float4& stored, thread const float& strength)
{
    float2 toward = stored.zw / float2(strength);
    return float3(toward.x, sqrt(fast::max(1.0 - dot(toward, toward), 0.0)), toward.y);
}

static inline __attribute__((always_inline))
LampRay daylightRay(constant Frame& _1691, thread float& sheltered, thread float3& sunLight, thread float3& domeLight, thread float3& position, texture3d<float> windowVolume, sampler windowVolumeSmplr)
{
    LampRay ray = LampRay{ float3(0.0, 1.0, 0.0), float3(0.0), float3(0.0) };
    bool _20576 = (_1691.windowDay * sheltered) == 0.0;
    bool _20583;
    if (!_20576)
    {
        _20583 = _1691.pass > 1;
    }
    else
    {
        _20583 = _20576;
    }
    if (_20583)
    {
        return ray;
    }
    float4 light = throughWindows(_1691, position, windowVolume, windowVolumeSmplr);
    float4 param = light;
    float day = daylightIn(param);
    if (day < 0.0005000000237487256526947021484375)
    {
        return ray;
    }
    float4 param_1 = light;
    float param_2 = day;
    ray.direction = fromWindow(param_1, param_2);
    float straight = fast::max(dot(ray.direction.xz, float2(_1691.sun[0], _1691.sun[2])), 0.0);
    float3 view = domeLight + (sunLight * ((0.1599999964237213134765625 * fast::max(_1691.sun[1u], 0.0)) + (0.2199999988079071044921875 * straight)));
    ray.energy = view * ((1.2999999523162841796875 * sheltered) * day);
    return ray;
}

static inline __attribute__((always_inline))
LampRay windowRay(constant Frame& _1691, thread float3& position, texture3d<float> windowVolume, sampler windowVolumeSmplr)
{
    float night = _1691.windowGlow * (1.0 - smoothstep(-0.119999997317790985107421875, 0.100000001490116119384765625, _1691.skySun.y));
    LampRay ray = LampRay{ float3(0.0, 1.0, 0.0), float3(0.0), float3(0.0) };
    if (night == 0.0)
    {
        return ray;
    }
    float4 light = throughWindows(_1691, position, windowVolume, windowVolumeSmplr);
    float4 param = light;
    float day = daylightIn(param);
    float warm = fast::max(light.x - day, 0.0);
    float cool = fast::max(light.y, 0.0);
    if ((warm + cool) < 0.0005000000237487256526947021484375)
    {
        return ray;
    }
    float4 param_1 = light;
    float param_2 = (warm + cool) + day;
    ray.direction = fromWindow(param_1, param_2);
    ray.energy = ((float3(1.559999942779541015625, 0.85000002384185791015625, 0.37000000476837158203125) * warm) + (float3(0.709999978542327880859375, 0.959999978542327880859375, 1.16999995708465576171875) * cool)) * (2.2000000476837158203125 * night);
    return ray;
}

static inline __attribute__((always_inline))
float skim(thread const float3& v, thread const float3& l)
{
    float edge = 1.0 - sqrt(fast::max(0.5 + (0.5 * dot(v, l)), 0.0));
    float squared = edge * edge;
    return 1.0 + (((14.0 * squared) * squared) * edge);
}

static inline __attribute__((always_inline))
float blinn(thread const float3& n, thread const float3& v, thread const float3& l, thread const float& sharp)
{
    return (powr(fast::max(dot(n, fast::normalize(v + l)), 0.0), sharp) * (sharp + 8.0)) * 0.0397999994456768035888671875;
}

static inline __attribute__((always_inline))
float3 glint(thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& sheen, thread const float& film, thread const float& sharp)
{
    float3 param = v;
    float3 param_1 = l;
    float3 dry = sheen * ((1.60000002384185791015625 * skim(param, param_1)) * fast::min(4.0 * fast::max(dot(n, l), 0.0), 1.0));
    float3 param_2 = n;
    float3 param_3 = v;
    float3 param_4 = l;
    float param_5 = sharp;
    return fast::max(dry, float3(film)) * blinn(param_2, param_3, param_4, param_5);
}

static inline __attribute__((always_inline))
float3 windowLight(thread const LampRay& ray, thread const float& scattered, thread const float3& base, thread const float3& n, thread const float3& v, thread const float3& sheen, thread const float& film, thread const float& sharp)
{
    if (all(ray.energy == float3(0.0)))
    {
        return ray.energy;
    }
    float3 light = base * (scattered + ((1.0 - scattered) * fast::max(dot(n, ray.direction), 0.0)));
    if (sharp > 0.0)
    {
        float3 param = n;
        float3 param_1 = v;
        float3 param_2 = ray.direction;
        float3 param_3 = sheen;
        float param_4 = film;
        float param_5 = sharp;
        light += (glint(param, param_1, param_2, param_3, param_4, param_5) * 0.0900000035762786865234375);
    }
    return ray.energy * light;
}

static inline __attribute__((always_inline))
float3 neonLight(thread const float3& n, constant Frame& _1691, thread float3& position, texture3d<float> windowVolume, sampler windowVolumeSmplr)
{
    float night = _1691.neon * _1691.skySun.w;
    if (night == 0.0)
    {
        return float3(0.0);
    }
    float3 q = (((position + (n * 0.60000002384185791015625)) - _1691.skylight.xyz) - float3(0.0, 4.5, 0.0)) / float3(144.0, 18.0, 144.0);
    float3 border = fast::clamp(float3(16.0, 7.0, 16.0) * fast::min(q, float3(1.0) - q), float3(0.0), float3(1.0));
    float inside = (border.x * border.y) * border.z;
    if (inside == 0.0)
    {
        return float3(0.0);
    }
    float layer = 20.0 + fast::clamp(q.y * 24.0, 0.5, 23.5);
    return windowVolume.sample(windowVolumeSmplr, float3(q.xz, layer / 44.0)).xyz * ((5.0 * night) * inside);
}

static inline __attribute__((always_inline))
int lampAt(thread const uint4& list, thread const int& i)
{
    return int((list[i >> 2] >> uint(8 * (i & 3))) & 255u);
}

static inline __attribute__((always_inline))
LampView lampView(thread float3& offset, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float extent = fast::max(float(int3(lampShadow.get_width(), lampShadow.get_height(), lampShadow.get_array_size()).x), 1.0);
    return LampView{ 12.0 / extent, dot(offset, offset), short(extent < 1536.0) };
}

static inline __attribute__((always_inline))
float lampDepth(thread const float& depth)
{
    return fast::clamp(0.5 + ((0.5 * (32.5 - (32.0 / fast::max(depth, 0.5)))) / 31.5), 0.0, 1.0);
}

static inline __attribute__((always_inline))
float4 lampFace(thread float3& q, thread float& face, thread const bool& fine)
{
    if (q.z < 0.0)
    {
        face += 1.0;
    }
    else
    {
        q.x = -q.x;
    }
    float depth = abs(q.z);
    float _18488;
    if (fine)
    {
        _18488 = depth - 0.0030000000260770320892333984375;
    }
    else
    {
        _18488 = (depth * 0.9900000095367431640625) - 0.0199999995529651641845703125;
    }
    float param = _18488;
    float compare = lampDepth(param);
    return float4((q.xy * (0.5 / depth)) + float2(0.5), face, compare);
}

static inline __attribute__((always_inline))
float lampTap(thread const float2& tile, thread const float& texel, thread float4& p, thread const float2& delta, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float2 uv = fast::clamp(p.xy + delta, float2(0.500999987125396728515625 * texel), float2(1.0 - (0.500999987125396728515625 * texel)));
    float2 param = uv;
    float2 _18531 = renderUV(param);
    float2 _18534 = (tile + _18531) / float2(12.0);
    p.x = _18534.x;
    p.y = _18534.y;
    return spvDepthCast(lampShadow).sample_compare(lampShadowSmplr, p.xy, uint(rint(p.z)), p.w);
}

static inline __attribute__((always_inline))
float2 lampBand(thread const float2& tile, thread const float& texel, thread float4& p, thread const float2& delta, thread const float& other, thread const float& bound, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float2 param = tile;
    float param_1 = texel;
    float4 param_2 = p;
    float2 param_3 = delta;
    float _18554 = lampTap(param, param_1, param_2, param_3, lampShadow, lampShadowSmplr);
    float first = _18554;
    if (first == bound)
    {
        return float2(first);
    }
    p.w = other;
    float2 param_4 = tile;
    float param_5 = texel;
    float4 param_6 = p;
    float2 param_7 = delta;
    float _18574 = lampTap(param_4, param_5, param_6, param_7, lampShadow, lampShadowSmplr);
    return float2(first, _18574);
}

static inline __attribute__((always_inline))
float lampFilter(thread const float2& tile, thread const float& texel, thread float4& p, thread const float& depth, thread const float& open, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float z = depth * 38.59999847412109375;
    float base = floor(z);
    float certain = float(open > 0.5);
    float param = ((base - 1.0) + certain) / 40.0;
    p.w = lampDepth(param);
    float param_1 = (base - certain) / 40.0;
    float other = lampDepth(param_1);
    float2 _18607;
    if (open < 1.0)
    {
        float2 param_2 = tile;
        float param_3 = texel;
        float4 param_4 = p;
        float2 param_5 = float2(0.0);
        float param_6 = other;
        float param_7 = fast::max(open, certain);
        float2 _18623 = lampBand(param_2, param_3, param_4, param_5, param_6, param_7, lampShadow, lampShadowSmplr);
        _18607 = _18623;
    }
    else
    {
        _18607 = float2(1.0);
    }
    float2 centre = _18607;
    bool _18628 = open == 0.0;
    bool _18634;
    if (_18628)
    {
        _18634 = centre.y == 1.0;
    }
    else
    {
        _18634 = _18628;
    }
    if (_18634)
    {
        return 0.0;
    }
    float solid = smoothstep(0.0, 0.5, abs(open - 0.5));
    float radius = fast::min(0.5 * texel, 0.005859375) * (1.0 - (0.1500000059604644775390625 * solid));
    float2 a = float2(radius);
    float2 b = float2(-radius, radius);
    float2 param_8 = tile;
    float param_9 = texel;
    float4 param_10 = p;
    float2 param_11 = a;
    float param_12 = other;
    float param_13 = certain;
    float2 _18673 = lampBand(param_8, param_9, param_10, param_11, param_12, param_13, lampShadow, lampShadowSmplr);
    float2 param_14 = tile;
    float param_15 = texel;
    float4 param_16 = p;
    float2 param_17 = -a;
    float param_18 = other;
    float param_19 = certain;
    float2 _18687 = lampBand(param_14, param_15, param_16, param_17, param_18, param_19, lampShadow, lampShadowSmplr);
    float2 param_20 = tile;
    float param_21 = texel;
    float4 param_22 = p;
    float2 param_23 = b;
    float param_24 = other;
    float param_25 = certain;
    float2 _18701 = lampBand(param_20, param_21, param_22, param_23, param_24, param_25, lampShadow, lampShadowSmplr);
    float2 param_26 = tile;
    float param_27 = texel;
    float4 param_28 = p;
    float2 param_29 = -b;
    float param_30 = other;
    float param_31 = certain;
    float2 _18716 = lampBand(param_26, param_27, param_28, param_29, param_30, param_31, lampShadow, lampShadowSmplr);
    float2 sum = ((_18673 + _18687) + _18701) + _18716;
    float2 result = ((sum + centre) * 0.20000000298023223876953125) - smoothstep(float2(0.0), float2(1.0), centre - float2(open));
    float t = smoothstep(base, base + 1.0, z);
    float _18745;
    if (certain > 0.0)
    {
        _18745 = 1.0 - t;
    }
    else
    {
        _18745 = t;
    }
    return mix(fast::max(0.0, result.x), fast::max(0.0, result.y), _18745);
}

static inline __attribute__((always_inline))
float lampTent(thread const float2& tile, thread const float& texel, thread const float4& p, thread const float& open, thread const float& share, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float edge = share * smoothstep(0.0, 0.3499999940395355224609375, fast::min(open, 1.0 - open));
    if (edge == 0.0)
    {
        return open;
    }
    float2 a = float2(0.75, 0.25) * texel;
    float2 b = float2(-0.25, 0.75) * texel;
    float2 param = tile;
    float param_1 = texel;
    float4 param_2 = p;
    float2 param_3 = a;
    float _18787 = lampTap(param, param_1, param_2, param_3, lampShadow, lampShadowSmplr);
    float2 param_4 = tile;
    float param_5 = texel;
    float4 param_6 = p;
    float2 param_7 = -a;
    float _18797 = lampTap(param_4, param_5, param_6, param_7, lampShadow, lampShadowSmplr);
    float2 param_8 = tile;
    float param_9 = texel;
    float4 param_10 = p;
    float2 param_11 = b;
    float _18807 = lampTap(param_8, param_9, param_10, param_11, lampShadow, lampShadowSmplr);
    float2 param_12 = tile;
    float param_13 = texel;
    float4 param_14 = p;
    float2 param_15 = -b;
    float _18818 = lampTap(param_12, param_13, param_14, param_15, lampShadow, lampShadowSmplr);
    float sum = ((_18787 + _18797) + _18807) + _18818;
    return mix(open, 0.25 * sum, edge);
}

static inline __attribute__((always_inline))
float lampCube(thread const float3& ray, thread const float2& tile, thread const float& texel, thread const bool& fine, thread const float& tent_1, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float3 size = abs(ray);
    float3 q = ray;
    float face = 4.0;
    bool _18837 = size.x > size.y;
    bool _18845;
    if (_18837)
    {
        _18845 = size.x > size.z;
    }
    else
    {
        _18845 = _18837;
    }
    if (_18845)
    {
        q = ray.yzx;
        face = 0.0;
    }
    else
    {
        if (size.y > size.z)
        {
            q = ray.zxy;
            face = 2.0;
        }
    }
    float depth = abs(q.z);
    if (depth <= 0.5)
    {
        return 1.0;
    }
    float3 param = q;
    float param_1 = face;
    bool param_2 = fine;
    float4 _18876 = lampFace(param, param_1, param_2);
    float4 p = _18876;
    float2 param_3 = tile;
    float param_4 = texel;
    float4 param_5 = p;
    float2 param_6 = float2(0.0);
    float _18885 = lampTap(param_3, param_4, param_5, param_6, lampShadow, lampShadowSmplr);
    float open = _18885;
    float2 border = float2(depth) - abs(q.xy);
    float rim = fast::min(border.x, border.y);
    if (rim < (depth * texel))
    {
        float2 w = float2(1.0) - smoothstep(float2(0.0), float2(depth * texel), border);
        if (w.x > 0.0)
        {
            float3 param_7 = q.yzx;
            float param_8 = mod(face + 2.0, 6.0);
            bool param_9 = fine;
            float4 _18932 = lampFace(param_7, param_8, param_9);
            float2 param_10 = tile;
            float param_11 = texel;
            float4 param_12 = _18932;
            float2 param_13 = float2(0.0);
            float _18939 = lampTap(param_10, param_11, param_12, param_13, lampShadow, lampShadowSmplr);
            open += (w.x * _18939);
        }
        if (w.y > 0.0)
        {
            float3 param_14 = q.zxy;
            float param_15 = mod(face + 4.0, 6.0);
            bool param_16 = fine;
            float4 _18959 = lampFace(param_14, param_15, param_16);
            float2 param_17 = tile;
            float param_18 = texel;
            float4 param_19 = _18959;
            float2 param_20 = float2(0.0);
            float _18966 = lampTap(param_17, param_18, param_19, param_20, lampShadow, lampShadowSmplr);
            open += (w.y * _18966);
        }
        return fast::clamp(open / ((1.0 + w.x) + w.y), 0.0, 1.0);
    }
    float interior = smoothstep(depth * texel, (3.0 * depth) * texel, rim);
    float _18992;
    if (fine)
    {
        float2 param_21 = tile;
        float param_22 = texel;
        float4 param_23 = p;
        float param_24 = depth;
        float param_25 = open;
        float _19005 = lampFilter(param_21, param_22, param_23, param_24, param_25, lampShadow, lampShadowSmplr);
        _18992 = _19005;
    }
    else
    {
        float2 param_26 = tile;
        float param_27 = texel;
        float4 param_28 = p;
        float param_29 = open;
        float param_30 = tent_1;
        _18992 = lampTent(param_26, param_27, param_28, param_29, param_30, lampShadow, lampShadowSmplr);
    }
    return mix(open, _18992, interior);
}

static inline __attribute__((always_inline))
float lampOpen(thread const int& i, thread const float3& n, thread const float& d2, thread const LampView& view, constant Frame& _1691, thread float3& offset, const device Lamps& _18369, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float3 ray = (float3(_1691.origin) - float3(_18369.lamp[i].position)) + offset;
    float3 size = abs(ray);
    float depth = fast::max(size.x, fast::max(size.y, size.z));
    bool _19045 = depth <= 0.5;
    bool _19053;
    if (!_19045)
    {
        _19053 = _18369.lamp[i].place < 0.0;
    }
    else
    {
        _19053 = _19045;
    }
    if (_19053)
    {
        return 1.0;
    }
    float2 tile = float2(mod(_18369.lamp[i].place, 12.0), floor(_18369.lamp[i].place / 12.0));
    float span = (2.0 * depth) * view.texel;
    float range2 = fast::max(view.eye2, d2);
    float fine = 0.0;
    if (range2 < 12.25)
    {
        fine = (1.0 - smoothstep(4.0, 12.25, range2)) * smoothstep(0.449999988079071044921875, 0.85000002384185791015625, (-dot(n, ray)) / depth);
    }
    float open = 1.0;
    if (fine < 1.0)
    {
        float coarse = 0.02999999932944774627685546875 + (0.0199999995529651641845703125 * depth);
        if (bool(view.reduced))
        {
            coarse = fast::max(coarse, 1.5499999523162841796875 * span);
        }
        float _19116;
        if (bool(view.reduced))
        {
            _19116 = 0.0;
        }
        else
        {
            _19116 = 1.0 - smoothstep(0.0, 0.300000011920928955078125, fine);
        }
        float tent_1 = _19116;
        float3 param = ray + (n * coarse);
        float2 param_1 = tile;
        float param_2 = view.texel;
        bool param_3 = false;
        float param_4 = tent_1;
        open = lampCube(param, param_1, param_2, param_3, param_4, lampShadow, lampShadowSmplr);
    }
    if (fine == 0.0)
    {
        return open;
    }
    float3 across = float3(1.0) - smoothstep(float3(0.0), float3(4.0 * span), size - fast::max(size.yzx, size.zxy));
    float bias0 = 0.001000000047497451305389404296875 + (span * (0.300000011920928955078125 + dot(across, abs(n))));
    float3 param_5 = ray + (n * bias0);
    float2 param_6 = tile;
    float param_7 = view.texel;
    bool param_8 = true;
    float param_9 = 0.0;
    return mix(open, lampCube(param_5, param_6, param_7, param_8, param_9, lampShadow, lampShadowSmplr), fine);
}

static inline __attribute__((always_inline))
float4 moverPlace(thread float3& ray)
{
    float3 size = abs(ray);
    float face = 4.0;
    bool _19197 = size.x > size.y;
    bool _19205;
    if (_19197)
    {
        _19205 = size.x > size.z;
    }
    else
    {
        _19205 = _19197;
    }
    if (_19205)
    {
        ray = ray.yzx;
        face = 0.0;
    }
    else
    {
        if (size.y > size.z)
        {
            ray = ray.zxy;
            face = 2.0;
        }
    }
    float3 param = ray;
    float param_1 = face;
    bool param_2 = true;
    float4 _19225 = lampFace(param, param_1, param_2);
    return float4(_19225.xyz, abs(ray.z));
}

static inline __attribute__((always_inline))
bool moverBefore(thread const float3& ray, thread const int& row, const device Lamps& _18369)
{
    float3 param = ray;
    float4 _19239 = moverPlace(param);
    float4 p = _19239;
    int2 cell = min(int2(p.xy * 16.0), int2(15));
    int bit = ((((row * 6) + int(p.z)) * 256) + (cell.y * 16)) + cell.x;
    return (((device uint*)&_18369.moverCells[bit >> 7])[(bit >> 5) & 3] & (1u << uint(bit & 31))) != 0u;
}

static inline __attribute__((always_inline))
float moverTap(thread const float3& ray, thread const float& row, thread const float& texel, thread const float& lift, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float3 param = ray;
    float4 _19282 = moverPlace(param);
    float4 p = _19282;
    float2 uv = fast::clamp(p.xy, float2(0.500999987125396728515625 * texel), float2(1.0 - (0.500999987125396728515625 * texel)));
    float2 param_1 = uv;
    float2 _19301 = renderUV(param_1);
    float param_2 = p.w - lift;
    float4 _19313 = float4((float2(p.z, row) + _19301) / float2(6.0), 7.0, lampDepth(param_2));
    return spvDepthCast(lampShadow).sample_compare(lampShadowSmplr, _19313.xy, uint(rint(_19313.z)), _19313.w);
}

static inline __attribute__((always_inline))
float moverRing(thread const float3& ray, thread const float3& a, thread const float3& b, thread const float& row, thread const float& texel, thread const float& lift, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float3 param = ray + a;
    float param_1 = row;
    float param_2 = texel;
    float param_3 = lift;
    float3 param_4 = ray - a;
    float param_5 = row;
    float param_6 = texel;
    float param_7 = lift;
    float3 param_8 = ray + b;
    float param_9 = row;
    float param_10 = texel;
    float param_11 = lift;
    float3 param_12 = ray - b;
    float param_13 = row;
    float param_14 = texel;
    float param_15 = lift;
    return 0.25 * (((moverTap(param, param_1, param_2, param_3, lampShadow, lampShadowSmplr) + moverTap(param_4, param_5, param_6, param_7, lampShadow, lampShadowSmplr)) + moverTap(param_8, param_9, param_10, param_11, lampShadow, lampShadowSmplr)) + moverTap(param_12, param_13, param_14, param_15, lampShadow, lampShadowSmplr));
}

static inline __attribute__((always_inline))
float moverOpen(thread const int& i, thread const float3& n, thread const float& light, thread const LampView& view, constant Frame& _1691, thread float3& offset, const device Lamps& _18369, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float strength = fract(_18369.lamp[i].mover) * smoothstep(0.0500000007450580596923828125, 0.100000001490116119384765625, light);
    if (strength == 0.0)
    {
        return 1.0;
    }
    float3 ray = (float3(_1691.origin) - float3(_18369.lamp[i].position)) + offset;
    float dist = length(ray);
    if (dist < 0.5)
    {
        return 1.0;
    }
    float row = floor(_18369.lamp[i].mover);
    float3 param = ray;
    int param_1 = int(row);
    if (!moverBefore(param, param_1, _18369))
    {
        return 1.0;
    }
    float texel = 0.5 * view.texel;
    float span = (2.0 * dist) * texel;
    float slant = 1.0 - fast::clamp((-dot(n, ray)) / dist, 0.0, 1.0);
    ray += (n * (0.006000000052154064178466796875 + (span * (0.4000000059604644775390625 + (1.2000000476837158203125 * slant)))));
    float3 _19446;
    if (abs(n.y) > 0.699999988079071044921875)
    {
        _19446 = float3(0.0, n.z, -n.y);
    }
    else
    {
        _19446 = float3(n.z, 0.0, -n.x);
    }
    float3 a = fast::normalize(_19446);
    float3 b = cross(n, a);
    float crisp = 0.75 * span;
    float soft = fast::max(0.070000000298023223876953125, 1.5 * span);
    float3 param_2 = ray;
    float3 param_3 = a * soft;
    float3 param_4 = b * soft;
    float param_5 = row;
    float param_6 = texel;
    float param_7 = 0.449999988079071044921875;
    float wide = moverRing(param_2, param_3, param_4, param_5, param_6, param_7, lampShadow, lampShadowSmplr);
    if (wide == 0.0)
    {
        return 1.0 - strength;
    }
    float3 param_8 = ray;
    float3 param_9 = a * crisp;
    float3 param_10 = b * crisp;
    float param_11 = row;
    float param_12 = texel;
    float param_13 = 0.0040000001899898052215576171875;
    float _all = moverRing(param_8, param_9, param_10, param_11, param_12, param_13, lampShadow, lampShadowSmplr);
    if (wide < 1.0)
    {
        float3 param_14 = ray;
        float3 param_15 = (a + b) * (0.5 * soft);
        float3 param_16 = (a - b) * (0.5 * soft);
        float param_17 = row;
        float param_18 = texel;
        float param_19 = 0.449999988079071044921875;
        wide = 0.5 * (wide + moverRing(param_14, param_15, param_16, param_17, param_18, param_19, lampShadow, lampShadowSmplr));
    }
    float shade = 1.0 - wide;
    if (_all < 1.0)
    {
        float3 param_20 = ray;
        float3 param_21 = a * crisp;
        float3 param_22 = b * crisp;
        float param_23 = row;
        float param_24 = texel;
        float param_25 = 0.449999988079071044921875;
        shade += (moverRing(param_20, param_21, param_22, param_23, param_24, param_25, lampShadow, lampShadowSmplr) - _all);
    }
    return 1.0 - (fast::clamp(shade, 0.0, 1.0) * strength);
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
    bool _19732 = depth < near;
    bool _19745;
    if (!_19732)
    {
        _19745 = fast::max(abs(at.x), abs(at.y)) > 0.99500000476837158203125;
    }
    else
    {
        _19745 = _19732;
    }
    if (_19745)
    {
        return 1.0;
    }
    float2 place = float2(mod(spot.picture, 2.0), floor(spot.picture / 2.0));
    float compare = (spot.range / (spot.range - near)) * (1.0 - (near / ((depth * 0.99800002574920654296875) - 0.00999999977648258209228515625)));
    float2 param = (at * 0.5) + float2(0.5);
    float2 _19781 = renderUV(param);
    float4 _19788 = float4((place + _19781) / float2(2.0), 6.0, compare);
    return spvDepthCast(lampShadow).sample_compare(lampShadowSmplr, _19788.xy, uint(rint(_19788.z)), _19788.w);
}

static inline __attribute__((always_inline))
float spotShare(thread const int& i, thread const float3& way, thread const float3& n, const device Lamps& _18369, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float3 ray = -way;
    float depth = dot(ray, float3(_18369.spots[i].axis));
    float aside = dot(ray.xz, _18369.spots[i].right);
    bool _19810 = depth <= 0.0199999995529651641845703125;
    bool _19826;
    if (!_19810)
    {
        _19826 = abs(aside) > ((depth * _18369.spots[i].slope) + _18369.spots[i].twin);
    }
    else
    {
        _19826 = _19810;
    }
    if (_19826)
    {
        return 0.0;
    }
    Spot spot;
    spot.axis = float3(_18369.spots[i].axis);
    spot.stop = _18369.spots[i].stop;
    spot.slope = _18369.spots[i].slope;
    spot.lift = _18369.spots[i].lift;
    spot.twin = _18369.spots[i].twin;
    spot.picture = _18369.spots[i].picture;
    spot.shade = _18369.spots[i].shade;
    spot.range = _18369.spots[i].range;
    spot.right = _18369.spots[i].right;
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
    float _19900;
    if (spot.shade > 0.0)
    {
        Spot param_4 = spot;
        float3 param_5 = ray;
        float3 param_6 = n;
        float3 param_7 = right;
        float3 param_8 = up;
        float _19913 = spotOpen(param_4, param_5, param_6, param_7, param_8, lampShadow, lampShadowSmplr);
        _19900 = _19913;
    }
    else
    {
        _19900 = 1.0;
    }
    float open = _19900;
    float walled = 1.0 - smoothstep(spot.stop + 0.300000011920928955078125, spot.stop + 0.60000002384185791015625, depth);
    return light * mix(walled, open, spot.shade);
}

static inline __attribute__((always_inline))
float3 spotTwin(thread const int& i, const device Lamps& _18369)
{
    return float3(((device float*)&_18369.spots[i].right)[0u], 0.0, ((device float*)&_18369.spots[i].right)[1u]) * _18369.spots[i].twin;
}

static inline __attribute__((always_inline))
void aimed(thread const int& i, thread const float3& n, thread float& energy, thread float3& twin, thread float3& position, const device Lamps& _18369, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    bool _19949 = energy <= 0.0;
    bool _19957;
    if (!_19949)
    {
        _19957 = _18369.lamp[i].place > (-1.5);
    }
    else
    {
        _19957 = _19949;
    }
    if (_19957)
    {
        return;
    }
    int spot = int((-1.5) - _18369.lamp[i].place);
    int param = spot;
    float3 param_1 = float3(_18369.lamp[i].position) - position;
    float3 param_2 = n;
    energy *= spotShare(param, param_1, param_2, _18369, lampShadow, lampShadowSmplr);
    int param_3 = spot;
    twin = spotTwin(param_3, _18369);
}

static inline __attribute__((always_inline))
void lampPair(thread const int& a, thread int& b, thread const float3& n, thread const LampView& view, thread LampRay& first, thread LampRay& second, constant Frame& _1691, thread float3& offset, thread float3& position, const device Lamps& _18369, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    bool paired = b != 255;
    if (!paired)
    {
        b = a;
    }
    float3 u = float3(_18369.lamp[a].position) - position;
    float3 w = float3(_18369.lamp[b].position) - position;
    float2 d2 = float2(dot(u, u), dot(w, w));
    float2 edge = d2 * float2(_18369.lamp[a].edge, _18369.lamp[b].edge);
    bool _20033;
    if (paired)
    {
        _20033 = edge.y < 1.0;
    }
    else
    {
        _20033 = paired;
    }
    bool2 valid = bool2(edge.x < 1.0, _20033);
    float2 shade = float2(_18369.lamp[a].shade, _18369.lamp[b].shade);
    float2 falloff = float2(1.0) - (edge * edge);
    float2 energy = (falloff * falloff) / (float2(1.0) + (d2 * float2(_18369.lamp[a].core, _18369.lamp[b].core)));
    float2 open = float2(1.0);
    for (int j = 0; j < 2; j++)
    {
        if (!valid[j])
        {
            continue;
        }
        int i = (j == 0) ? a : b;
        if (shade[j] > 0.0)
        {
            int param = i;
            float3 param_1 = n;
            float param_2 = d2[j];
            LampView param_3 = view;
            open[j] = mix(1.0, lampOpen(param, param_1, param_2, param_3, _1691, offset, _18369, lampShadow, lampShadowSmplr), shade[j]);
        }
        bool _20113 = _18369.lamp[i].mover >= 0.0;
        bool _20120;
        if (_20113)
        {
            _20120 = open[j] > 0.0;
        }
        else
        {
            _20120 = _20113;
        }
        if (_20120)
        {
            int param_4 = i;
            float3 param_5 = n;
            float param_6 = energy[j];
            LampView param_7 = view;
            open[j] *= moverOpen(param_4, param_5, param_6, param_7, _1691, offset, _18369, lampShadow, lampShadowSmplr);
        }
    }
    float2 inverseLength = rsqrt(fast::max(d2, float2(9.9999997473787516355514526367188e-05)));
    u *= inverseLength.x;
    w *= inverseLength.y;
    energy = select(float2(0.0), (energy * 2.0) * open, valid);
    float3 p = float3(0.0);
    float3 q = float3(0.0);
    int param_8 = a;
    float3 param_9 = n;
    float param_10 = energy.x;
    float3 param_11 = p;
    aimed(param_8, param_9, param_10, param_11, position, _18369, lampShadow, lampShadowSmplr);
    energy.x = param_10;
    p = param_11;
    int param_12 = b;
    float3 param_13 = n;
    float param_14 = energy.y;
    float3 param_15 = q;
    aimed(param_12, param_13, param_14, param_15, position, _18369, lampShadow, lampShadowSmplr);
    energy.y = param_14;
    q = param_15;
    first = LampRay{ u, float3(_18369.lamp[a].light) * energy.x, p * inverseLength.x };
    second = LampRay{ w, float3(_18369.lamp[b].light) * energy.y, q * inverseLength.y };
}

static inline __attribute__((always_inline))
float3 lampGlint(thread const LampRay& ray, thread const float3& n, thread const float3& v, thread const float3& sheen, thread const float& film, thread const float& sharp)
{
    if (all(ray.energy == float3(0.0)))
    {
        return float3(0.0);
    }
    if (all(ray.twin == float3(0.0)))
    {
        float3 param = n;
        float3 param_1 = v;
        float3 param_2 = ray.direction;
        float3 param_3 = sheen;
        float param_4 = film;
        float param_5 = sharp;
        return ray.energy * glint(param, param_1, param_2, param_3, param_4, param_5);
    }
    float3 param_6 = n;
    float3 param_7 = v;
    float3 param_8 = fast::normalize(ray.direction + ray.twin);
    float3 param_9 = sheen;
    float param_10 = film;
    float param_11 = sharp;
    float3 param_12 = n;
    float3 param_13 = v;
    float3 param_14 = fast::normalize(ray.direction - ray.twin);
    float3 param_15 = sheen;
    float param_16 = film;
    float param_17 = sharp;
    return (ray.energy * 0.5) * (glint(param_6, param_7, param_8, param_9, param_10, param_11) + glint(param_12, param_13, param_14, param_15, param_16, param_17));
}

static inline __attribute__((always_inline))
float luma(thread const float3& color)
{
    return dot(color, float3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));
}

static inline __attribute__((always_inline))
float lampsBeside(thread const LampRay& daylight_1, thread float& sheltered)
{
    float3 param = daylight_1.energy;
    return (1.0 - (0.60000002384185791015625 * sheltered)) * (1.0 - (0.85000002384185791015625 * smoothstep(0.0, 0.550000011920928955078125, luma(param))));
}

static inline __attribute__((always_inline))
float3 lampLight(thread const float3& base, thread const float3& n, thread const float3& v, thread const float3& sheen, thread const float& film, thread const float& gloss, constant Frame& _1691, thread float& sheltered, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& position, const device Cells& _18340, const device Lamps& _18369, texture2d_array<float> lampShadow, sampler lampShadowSmplr, texture3d<float> windowVolume, sampler windowVolumeSmplr)
{
    float _21175;
    if ((film > 0.0) || any(sheen != float3(0.0)))
    {
        float param = gloss;
        _21175 = highlightPower(param);
    }
    else
    {
        _21175 = 0.0;
    }
    float sharp = _21175;
    uint4 nearby = lampsNearby(position, _18340, _18369);
    LampRay daylight_1 = daylightRay(_1691, sheltered, sunLight, domeLight, position, windowVolume, windowVolumeSmplr);
    LampRay param_1 = windowRay(_1691, position, windowVolume, windowVolumeSmplr);
    float param_2 = 0.0500000007450580596923828125;
    float3 param_3 = base;
    float3 param_4 = n;
    float3 param_5 = v;
    float3 param_6 = sheen;
    float param_7 = film;
    float param_8 = sharp;
    LampRay param_9 = daylight_1;
    float param_10 = 0.449999988079071044921875;
    float3 param_11 = base;
    float3 param_12 = n;
    float3 param_13 = v;
    float3 param_14 = sheen;
    float param_15 = film;
    float param_16 = sharp;
    float3 param_17 = n;
    float3 windows = (windowLight(param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8) + windowLight(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16)) + (base * neonLight(param_17, _1691, position, windowVolume, windowVolumeSmplr));
    uint4 param_18 = nearby;
    int param_19 = 0;
    if (lampAt(param_18, param_19) == 255)
    {
        return windows;
    }
    LampView view = lampView(offset, lampShadow, lampShadowSmplr);
    float3 sum = float3(0.0);
    LampRay param_28;
    LampRay param_29;
    for (int i = 0; i < 16; i += 2)
    {
        uint4 param_20 = nearby;
        int param_21 = i;
        int a = lampAt(param_20, param_21);
        if (a == 255)
        {
            break;
        }
        uint4 param_22 = nearby;
        int param_23 = i + 1;
        int b = lampAt(param_22, param_23);
        int param_24 = a;
        int param_25 = b;
        float3 param_26 = n;
        LampView param_27 = view;
        lampPair(param_24, param_25, param_26, param_27, param_28, param_29, _1691, offset, position, _18369, lampShadow, lampShadowSmplr);
        LampRay first = param_28;
        LampRay second = param_29;
        float2 diffuse = float2(0.1599999964237213134765625) + (fast::max(float2(dot(n, first.direction), dot(n, second.direction)), float2(0.0)) * 0.839999973773956298828125);
        sum += (base * ((first.energy * diffuse.x) + (second.energy * diffuse.y)));
        if (sharp == 0.0)
        {
            continue;
        }
        LampRay param_30 = first;
        float3 param_31 = n;
        float3 param_32 = v;
        float3 param_33 = sheen;
        float param_34 = film;
        float param_35 = sharp;
        sum += (lampGlint(param_30, param_31, param_32, param_33, param_34, param_35) * 0.0900000035762786865234375);
        LampRay param_36 = second;
        float3 param_37 = n;
        float3 param_38 = v;
        float3 param_39 = sheen;
        float param_40 = film;
        float param_41 = sharp;
        sum += (lampGlint(param_36, param_37, param_38, param_39, param_40, param_41) * 0.0900000035762786865234375);
    }
    LampRay param_42 = daylight_1;
    return (sum * lampsBeside(param_42, sheltered)) + windows;
}

static inline __attribute__((always_inline))
float lightCover(thread const float3& shown, thread const float& cover, thread const float& behind)
{
    float3 param = shown;
    float front = luma(param);
    float3 tones = float3(behind, front, mix(behind, front, cover));
    float3 light = -log(float3(1.0) - fast::min(tones * tones, float3(0.995999991893768310546875)));
    float span = light.y - light.x;
    float _2511;
    if (abs(span) < 0.00200000009499490261077880859375)
    {
        _2511 = cover;
    }
    else
    {
        _2511 = fast::clamp((light.z - light.x) / span, 0.0, 1.0);
    }
    return _2511;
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
float4 developed(thread const float3& shown, thread float& cover, thread const float3& air, constant Frame& _1691)
{
    if (_1691.linearTarget == 0.0)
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
float4 flakeColor(thread float4& weather, constant Frame& _1691, thread float& veil, thread float3& veilLight, thread float& sheltered, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& emberLight, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, texture2d_array<float> shadowMap, sampler shadowMapSmplr, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr, thread float2& secondary, thread float2& uv, thread float4& tint, thread float3& normal, const device Cells& _18340, const device Lamps& _18369, texture2d_array<float> lampShadow, sampler lampShadowSmplr, texture3d<float> windowVolume, sampler windowVolumeSmplr)
{
    int kind = int(((-secondary.y) / 100.0) + 0.5);
    float2 p = float2(1.73205077648162841796875 * uv.x, (3.0 * uv.y) - 1.0);
    int param = kind;
    float2 param_1 = p;
    float cover = secondary.x * flakeShape(param, param_1);
    if (cover < 0.0040000001899898052215576171875)
    {
        discard_fragment();
    }
    float dist = length(offset);
    float3 param_2 = float3(0.0, 1.0, 0.0);
    float visible = sunlight(param_2, weather, _1691, offset, position, noiseMap, noiseMapSmplr, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr);
    float3 v = (-offset) / float3(dist);
    float3 n = fast::normalize(normal);
    float3 param_3 = tint.xyz;
    float3 base = linear(param_3);
    if (kind == 3)
    {
        float glow = powr(fast::max(dot(-v, float3(_1691.sun)), 0.0), 6.0);
        cover *= (0.1500000059604644775390625 + ((0.85000002384185791015625 * glow) * visible));
        base *= ((domeLight * 0.3499999940395355224609375) + ((sunLight * visible) * (0.300000011920928955078125 + (4.0 * glow))));
    }
    else
    {
        float facing = abs(dot(n, float3(_1691.sun)));
        float3 param_4 = base;
        float3 param_5 = float3(0.0, 1.0, 0.0);
        float3 param_6 = v;
        float3 param_7 = float3(0.0);
        float param_8 = 0.0;
        float param_9 = 0.0;
        float3 lamps = lampLight(param_4, param_5, param_6, param_7, param_8, param_9, _1691, sheltered, offset, sunLight, domeLight, position, _18340, _18369, lampShadow, lampShadowSmplr, windowVolume, windowVolumeSmplr);
        base = (base * ((domeLight * 0.85000002384185791015625) + ((sunLight * visible) * (0.25 + (0.75 * facing))))) + lamps;
        if (kind == 1)
        {
            base *= (1.0 - (0.300000011920928955078125 * smoothstep(0.0900000035762786865234375, 0.02999999932944774627685546875, abs(p.y))));
        }
        base *= (1.0 - (0.3499999940395355224609375 * weather.w));
    }
    float3 param_10 = -v;
    float param_11 = dist;
    float3 _24047 = hazeAt(param_11, _1691, veil, veilLight, position);
    float3 param_12 = mix(base, airColor(param_10, weather, _1691, veil, veilLight, sunLight, airLight, emberLight), _24047);
    float3 param_13 = display(param_12);
    float param_14 = cover;
    float3 param_15 = airLight;
    float4 _24056 = developed(param_13, param_14, param_15, _1691);
    return _24056;
}

static inline __attribute__((always_inline))
float rainfall(thread float4& weather)
{
    return smoothstep(0.0, 0.60000002384185791015625, weather.y);
}

static inline __attribute__((always_inline))
float pouring(thread float4& weather, constant Frame& _1691)
{
    return (1.0 - cold(_1691)) * fast::max(rainfall(weather), 0.800000011920928955078125 * smoothstep(0.300000011920928955078125, 1.0, weather.w));
}

static inline __attribute__((always_inline))
float gutterDepth(thread const float& along, thread float4& weather, constant Frame& _1691, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float2& uv, thread float4& tint)
{
    float broad = noiseMap.sample(noiseMapSmplr, float2(0.12999999523162841796875 * along, 0.37000000476837158203125)).x;
    float fine = noiseMap.sample(noiseMapSmplr, float2(0.89999997615814208984375 * along, 0.709999978542327880859375)).w;
    return ((tint.x * pouring(weather, _1691)) * ((0.449999988079071044921875 + (0.660000026226043701171875 * broad)) + (0.439999997615814208984375 * fine))) - uv.y;
}

static inline __attribute__((always_inline))
float2 waves(constant Frame& _1691, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float param = 0.0309999994933605194091796875;
    float2 slow = noiseMap.sample(noiseMapSmplr, (ground(param, _1691, offset) + (float2(0.0041999998502433300018310546875, 0.002700000070035457611083984375) * _1691.time))).xw - float2(0.5);
    float param_1 = 0.1270000040531158447265625;
    float2 quick = noiseMap.sample(noiseMapSmplr, (ground(param_1, _1691, offset) + (float2(-0.010999999940395355224609375, 0.008299999870359897613525390625) * _1691.time))).wx - float2(0.5);
    float param_2 = 0.430000007152557373046875;
    float2 small = noiseMap.sample(noiseMapSmplr, (ground(param_2, _1691, offset) + (float2(0.0309999994933605194091796875, -0.02199999988079071044921875) * _1691.time))).xw - float2(0.5);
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
float3 skyMirror(thread const float3& ray, thread const float& town, thread float4& weather, constant Frame& _1691, thread float& veil, thread float3& veilLight, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& airLight, thread float3& emberLight)
{
    float3 param = ray;
    float3 param_1 = mix(airColor(param, weather, _1691, veil, veilLight, sunLight, airLight, emberLight), zenithLight, float3(1.0 - exp((-4.0) * fast::max(ray.y, 0.0))));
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
    float2 _11082 = renderUV(param);
    return echoMap.read(uint2(clamp(int2(_11082 * float2(size)), int2(0), size - int2(1))), 0).w;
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
        bool _11213 = behind > (0.0199999995529651641845703125 + (0.004999999888241291046142578125 * point.z));
        bool _11225;
        if (_11213)
        {
            _11225 = behind < (0.300000011920928955078125 + (1.5 * abs(point.z - last)));
        }
        else
        {
            _11225 = _11213;
        }
        if (_11225)
        {
            float3 param_4 = start;
            float3 param_5 = end;
            float param_6 = before;
            float param_7 = share;
            float _11237 = meeting(param_4, param_5, param_6, param_7, echoMap, echoMapSmplr);
            float met = _11237;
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
float4 echo(thread const float3& ray, thread const float& roughness, constant Frame& _1691, thread float3& offset, texture2d<float> echoMap, sampler echoMapSmplr)
{
    float ahead = smoothstep(-0.25, 0.100000001490116119384765625, dot(ray, fast::normalize(offset)));
    if ((_1691.mirrors == 0.0) || (ahead == 0.0))
    {
        return float4(0.0);
    }
    float4 from = _1691.previousView * float4(offset, 1.0);
    float4 along = _1691.previousView * float4(ray, 0.0);
    if (from.w < 0.100000001490116119384765625)
    {
        return float4(0.0);
    }
    float _11297;
    if (along.w < 0.0)
    {
        _11297 = fast::min(700.0, ((-0.800000011920928955078125) * from.w) / along.w);
    }
    else
    {
        _11297 = 700.0;
    }
    float4 to = from + (along * _11297);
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
        bool _11393 = inside < 1.0;
        bool _11400;
        if (!_11393)
        {
            _11400 = along.w <= 0.0;
        }
        else
        {
            _11400 = _11393;
        }
        if (_11400)
        {
            return float4(0.0);
        }
        uv = ((along.xy * 0.5) / float2(along.w)) + float2(0.5);
        bool _11419 = any(abs(uv - float2(0.5)) > float2(0.5));
        bool _11428;
        if (!_11419)
        {
            float2 param_5 = uv;
            _11428 = distanceSeen(param_5, echoMap, echoMapSmplr) < 350.0;
        }
        else
        {
            _11428 = _11419;
        }
        if (_11428)
        {
            return float4(0.0);
        }
    }
    float2 size = float2(int2(echoMap.get_width(), echoMap.get_height()));
    float2 border = smoothstep(float2(0.0), float2(0.119999997317790985107421875), float2(0.5) - abs(uv - float2(0.5)));
    float spread = roughness * length(((uv - (start.xy * 0.5)) - float2(0.5)) * size);
    float2 param_6 = uv;
    float2 _11464 = renderUV(param_6);
    float3 light = echoMap.sample(echoMapSmplr, _11464, level(log2(1.0 + spread))).xyz;
    return float4(light, (ahead * border.x) * border.y);
}

static inline __attribute__((always_inline))
float3 withEcho(thread const float3& image, thread const float3& ray, thread const float& roughness, constant Frame& _1691, thread float3& offset, texture2d<float> echoMap, sampler echoMapSmplr)
{
    float3 param = ray;
    float param_1 = roughness;
    float4 found = echo(param, param_1, _1691, offset, echoMap, echoMapSmplr);
    return mix(image, found.xyz, float3(found.w));
}

static inline __attribute__((always_inline))
float3 reflectionAt(thread const float2& uv, texture2d<float> reflectionMap, sampler reflectionMapSmplr)
{
    float2 param = uv;
    float2 _11621 = renderUV(param);
    return reflectionMap.sample(reflectionMapSmplr, _11621).xyz;
}

static inline __attribute__((always_inline))
float3 storedLight(thread const float3& color, thread const bool& light)
{
    float3 _11598;
    if (light)
    {
        _11598 = color;
    }
    else
    {
        _11598 = (-log(float3(1.0) - fast::min(color * color, float3(0.9900000095367431640625)))) / float3(1.08000004291534423828125);
    }
    return _11598;
}

static inline __attribute__((always_inline))
float3 mirror(thread const float3& ray, thread const float2& shift, thread const float& blur, thread const float& dist, thread float4& weather, constant Frame& _1691, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& airLight, thread float3& emberLight, thread float3& position, texture2d<float> echoMap, sampler echoMapSmplr, texture2d<float> reflectionMap, sampler reflectionMapSmplr)
{
    float3 param = ray;
    float param_1 = (_1691.reflectionPlane.y > 0.0) ? 0.0 : 0.60000002384185791015625;
    float3 sky = skyMirror(param, param_1, weather, _1691, veil, veilLight, sunLight, domeLight, zenithLight, airLight, emberLight);
    float _11639;
    if (_1691.reflectionPlane.y <= 0.0)
    {
        _11639 = 0.0;
    }
    else
    {
        _11639 = (1.0 - smoothstep(0.0599999986588954925537109375, 0.300000011920928955078125, abs(position.y - _1691.reflectionPlane.x))) * (1.0 - smoothstep(45.0, 80.0, dist));
    }
    float share = _11639;
    if (share <= 0.0)
    {
        float3 param_2 = sky;
        float3 param_3 = ray;
        float param_4 = 0.0199999995529651641845703125;
        return withEcho(param_2, param_3, param_4, _1691, offset, echoMap, echoMapSmplr);
    }
    float3 screen = (_1691.viewProjection * float4(offset, 1.0)).xyw;
    float2 st = (((screen.xy / float2(screen.z)) * float2(0.5, -0.5)) + float2(0.5)) + shift;
    float2 spread = float2(0.00120000005699694156646728515625, 0.006000000052154064178466796875) * blur;
    float2 param_5 = st;
    float3 image = reflectionAt(param_5, reflectionMap, reflectionMapSmplr) * 0.4000000059604644775390625;
    float2 param_6 = st - spread;
    float2 param_7 = st + spread;
    image += ((reflectionAt(param_6, reflectionMap, reflectionMapSmplr) + reflectionAt(param_7, reflectionMap, reflectionMapSmplr)) * 0.20000000298023223876953125);
    float2 param_8 = st - (spread * 2.2000000476837158203125);
    float2 param_9 = st + (spread * 2.2000000476837158203125);
    image += ((reflectionAt(param_8, reflectionMap, reflectionMapSmplr) + reflectionAt(param_9, reflectionMap, reflectionMapSmplr)) * 0.100000001490116119384765625);
    float3 param_10 = image;
    bool param_11 = _1691.reflectionPlane.y > 1.5;
    float3 param_12 = mix(sky, storedLight(param_10, param_11), float3(share));
    float3 param_13 = ray;
    float param_14 = 0.0199999995529651641845703125;
    return withEcho(param_12, param_13, param_14, _1691, offset, echoMap, echoMapSmplr);
}

static inline __attribute__((always_inline))
float highlight(thread const float3& n, thread const float3& v, thread const float3& l, thread const float& gloss)
{
    float param = gloss;
    float3 param_1 = n;
    float3 param_2 = v;
    float3 param_3 = l;
    float param_4 = highlightPower(param);
    return blinn(param_1, param_2, param_3, param_4);
}

static inline __attribute__((always_inline))
float3 waterColor(thread const float3& v, thread const float& dist, thread const float& visible, thread const float3& depth, thread const float2& slope, thread float4& weather, constant Frame& _1691, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& airLight, thread float3& emberLight, thread float3& position, texture2d<float> echoMap, sampler echoMapSmplr, texture2d<float> reflectionMap, sampler reflectionMapSmplr)
{
    float3 n = fast::normalize(float3(slope.x, 1.0, slope.y));
    float3 ray = reflect(-v, n);
    ray.y = abs(ray.y) + 0.02999999932944774627685546875;
    float param = fast::max(dot(n, v), 0.04500000178813934326171875);
    float edge = fresnel(param);
    float3 body = depth * (domeLight + (((sunLight * 0.449999988079071044921875) * fast::max(_1691.sun[1u], 0.0)) * visible));
    float3 param_1 = fast::normalize(ray);
    float2 param_2 = slope * float2(0.0900000035762786865234375, 0.1599999964237213134765625);
    float param_3 = 1.0;
    float param_4 = dist;
    float3 image = mirror(param_1, param_2, param_3, param_4, weather, _1691, veil, veilLight, offset, sunLight, domeLight, zenithLight, airLight, emberLight, position, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr);
    float3 param_5 = n;
    float3 param_6 = v;
    float3 param_7 = float3(_1691.sun);
    float param_8 = 0.7799999713897705078125;
    float3 glint_1 = ((sunLight * highlight(param_5, param_6, param_7, param_8)) * visible) * 0.0599999986588954925537109375;
    return mix(body, image, float3(edge)) + glint_1;
}

static inline __attribute__((always_inline))
float3 gutterColor(thread const float3& v, thread const float& dist, thread const float& visible, thread const float& along, thread const float& depth, thread float4& weather, constant Frame& _1691, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& airLight, thread float3& emberLight, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float2& uv, texture2d<float> echoMap, sampler echoMapSmplr, texture2d<float> reflectionMap, sampler reflectionMapSmplr)
{
    float2 broad = noiseMap.sample(noiseMapSmplr, float2(0.310000002384185791015625 * along, 0.20999999344348907470703125 * uv.y)).xw - float2(0.5);
    float2 fine = noiseMap.sample(noiseMapSmplr, float2(0.829999983310699462890625 * (along + (0.25 * _1691.time)), (0.449999988079071044921875 * uv.y) + 0.4000000059604644775390625)).wx - float2(0.5);
    float3 param = v;
    float param_1 = dist;
    float param_2 = visible;
    float3 param_3 = float3(0.04500000178813934326171875, 0.0500000007450580596923828125, 0.04500000178813934326171875);
    float2 param_4 = (broad * 0.89999997615814208984375) + (fine * 1.10000002384185791015625);
    float3 water = waterColor(param, param_1, param_2, param_3, param_4, weather, _1691, veil, veilLight, offset, sunLight, domeLight, zenithLight, airLight, emberLight, position, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr);
    float foam = (0.3499999940395355224609375 * smoothstep(0.62000000476837158203125, 0.7799999713897705078125, fine.x + 0.5)) * smoothstep(0.25, 0.0, depth);
    return mix(water, (domeLight * 0.800000011920928955078125) + ((sunLight * 0.300000011920928955078125) * visible), float3(foam));
}

static inline __attribute__((always_inline))
float4 runoffColor(thread float4& weather, constant Frame& _1691, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& airLight, thread float3& emberLight, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, texture2d_array<float> shadowMap, sampler shadowMapSmplr, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr, thread float2& uv, texture2d<float> echoMap, sampler echoMapSmplr, texture2d<float> reflectionMap, sampler reflectionMapSmplr, thread float4& tint)
{
    bool damp = tint.z > 0.5;
    float dist = length(offset);
    float along = uv.x + (0.60000002384185791015625 * _1691.time);
    float _23748;
    if (damp)
    {
        _23748 = 0.0;
    }
    else
    {
        float param = along;
        _23748 = gutterDepth(param, weather, _1691, noiseMap, noiseMapSmplr, uv, tint);
    }
    float depth = _23748;
    float param_1 = 0.89999997615814208984375;
    float rim = length(uv) + (0.5 * (noiseMap.sample(noiseMapSmplr, ground(param_1, _1691, offset)).w - 0.5));
    float _23769;
    if (damp)
    {
        _23769 = tint.w * smoothstep(1.0, 0.449999988079071044921875, rim);
    }
    else
    {
        _23769 = ((0.85000002384185791015625 * smoothstep(0.0, 0.119999997317790985107421875, depth)) * smoothstep(0.0, 0.2899999916553497314453125, uv.x)) * smoothstep(55.0, 35.0, dist);
    }
    float cover = _23769;
    if (cover < 0.0040000001899898052215576171875)
    {
        discard_fragment();
    }
    float3 param_2 = float3(0.0, 1.0, 0.0);
    float visible = sunlight(param_2, weather, _1691, offset, position, noiseMap, noiseMapSmplr, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr);
    float3 v = (-offset) / float3(dist);
    float3 _23806;
    if (damp)
    {
        float3 param_3 = v;
        float param_4 = dist;
        float param_5 = visible;
        float3 param_6 = float3(0.0199999995529651641845703125);
        float2 param_7 = waves(_1691, offset, noiseMap, noiseMapSmplr) * 0.1500000059604644775390625;
        _23806 = waterColor(param_3, param_4, param_5, param_6, param_7, weather, _1691, veil, veilLight, offset, sunLight, domeLight, zenithLight, airLight, emberLight, position, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr);
    }
    else
    {
        float3 param_8 = v;
        float param_9 = dist;
        float param_10 = visible;
        float param_11 = along;
        float param_12 = depth;
        _23806 = gutterColor(param_8, param_9, param_10, param_11, param_12, weather, _1691, veil, veilLight, offset, sunLight, domeLight, zenithLight, airLight, emberLight, position, noiseMap, noiseMapSmplr, uv, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr);
    }
    float3 water = _23806;
    float3 param_13 = -v;
    float param_14 = dist;
    float3 _23841 = hazeAt(param_14, _1691, veil, veilLight, position);
    float3 param_15 = mix(water, airColor(param_13, weather, _1691, veil, veilLight, sunLight, airLight, emberLight), _23841);
    float3 param_16 = display(param_15);
    float param_17 = cover;
    float3 param_18 = airLight;
    float4 _23850 = developed(param_16, param_17, param_18, _1691);
    return _23850;
}

static inline __attribute__((always_inline))
float4 rippleColor(thread const float3& v, thread const float& dist, thread const float& visible, thread float4& weather, constant Frame& _1691, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& airLight, thread float3& emberLight, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float2& uv, texture2d<float> echoMap, sampler echoMapSmplr, texture2d<float> reflectionMap, sampler reflectionMapSmplr, thread float4& tint)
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
    float2 param_4 = (waves(_1691, offset, noiseMap, noiseMapSmplr) * 0.800000011920928955078125) + ((uv * slope) / float2(fast::max(radius, 0.00999999977648258209228515625)));
    float3 rgb = waterColor(param, param_1, param_2, param_3, param_4, weather, _1691, veil, veilLight, offset, sunLight, domeLight, zenithLight, airLight, emberLight, position, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr);
    return float4(rgb, (tint.w * fast::min(1.60000002384185791015625 * (swell.x + (0.699999988079071044921875 * swell.y)), 1.0)) * smoothstep(1.0, 0.939999997615814208984375, radius));
}

static inline __attribute__((always_inline))
float4 dropColor(thread const float3& v, thread const float& visible, constant Frame& _1691, thread float& sheltered, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& position, thread float2& secondary, thread float2& uv, thread float4& tint, const device Cells& _18340, const device Lamps& _18369, texture2d_array<float> lampShadow, sampler lampShadowSmplr, texture3d<float> windowVolume, sampler windowVolumeSmplr)
{
    float body = 1.0 - length(float2(1.73205077648162841796875 * uv.x, (3.0 * uv.y) - 1.0));
    float glitter = fract(sin(secondary.x * 913.70001220703125) * 4375.85009765625);
    float3 light = domeLight * (0.300000011920928955078125 + (0.75 * glitter));
    light += ((sunLight * visible) * ((0.100000001490116119384765625 + ((0.550000011920928955078125 * glitter) * glitter)) + (1.5 * powr(fast::max(dot(-v, float3(_1691.sun)), 0.0), 8.0))));
    float3 param = float3(0.3499999940395355224609375 + (0.5 * glitter));
    float3 param_1 = float3(0.0, 1.0, 0.0);
    float3 param_2 = v;
    float3 param_3 = float3(0.0);
    float param_4 = 0.0;
    float param_5 = 0.0;
    light += lampLight(param, param_1, param_2, param_3, param_4, param_5, _1691, sheltered, offset, sunLight, domeLight, position, _18340, _18369, lampShadow, lampShadowSmplr, windowVolume, windowVolumeSmplr);
    return float4(light, tint.w * smoothstep(0.0, 0.60000002384185791015625, body));
}

static inline __attribute__((always_inline))
float4 fountainColor(thread float4& weather, constant Frame& _1691, thread float& veil, thread float3& veilLight, thread float& sheltered, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& airLight, thread float3& emberLight, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, texture2d_array<float> shadowMap, sampler shadowMapSmplr, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr, thread float2& secondary, thread float2& uv, texture2d<float> echoMap, sampler echoMapSmplr, texture2d<float> reflectionMap, sampler reflectionMapSmplr, thread float4& tint, const device Cells& _18340, const device Lamps& _18369, texture2d_array<float> lampShadow, sampler lampShadowSmplr, texture3d<float> windowVolume, sampler windowVolumeSmplr)
{
    float dist = length(offset);
    float3 param = float3(0.0, 1.0, 0.0);
    float visible = sunlight(param, weather, _1691, offset, position, noiseMap, noiseMapSmplr, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr);
    float3 v = (-offset) / float3(dist);
    float4 _23589;
    if (tint.z > 0.5)
    {
        float3 param_1 = v;
        float param_2 = dist;
        float param_3 = visible;
        _23589 = rippleColor(param_1, param_2, param_3, weather, _1691, veil, veilLight, offset, sunLight, domeLight, zenithLight, airLight, emberLight, position, noiseMap, noiseMapSmplr, uv, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr, tint);
    }
    else
    {
        float3 param_4 = v;
        float param_5 = visible;
        _23589 = dropColor(param_4, param_5, _1691, sheltered, offset, sunLight, domeLight, position, secondary, uv, tint, _18340, _18369, lampShadow, lampShadowSmplr, windowVolume, windowVolumeSmplr);
    }
    float4 water = _23589;
    if (water.w < 0.0040000001899898052215576171875)
    {
        discard_fragment();
    }
    float param_6 = dist;
    float3 _23615 = hazeAt(param_6, _1691, veil, veilLight, position);
    float3 haze = _23615;
    float3 param_7 = -v;
    float3 param_8 = mix(water.xyz, airColor(param_7, weather, _1691, veil, veilLight, sunLight, airLight, emberLight), haze);
    float3 param_9 = display(param_8);
    float param_10 = water.w;
    float3 param_11 = airLight;
    float4 _23632 = developed(param_9, param_10, param_11, _1691);
    return _23632;
}

static inline __attribute__((always_inline))
bool flaky(thread const float& seed, constant Frame& _1691)
{
    return seed < cold(_1691);
}

static inline __attribute__((always_inline))
float4 flakeColor(thread const float& dist, thread const float& density, constant Frame& _1691, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float2& uv)
{
    float cover = smoothstep(0.5, 1.2000000476837158203125, dist) * (1.0 - smoothstep(10.0, 17.0, dist));
    float alpha = ((0.89999997615814208984375 * cover) * density) * (1.0 - smoothstep(0.3499999940395355224609375, 1.0, length(uv)));
    float3 param = ((domeLight * 1.25) + (sunLight * 0.2199999988079071044921875)) + float3(0.014999999664723873138427734375);
    float3 param_1 = display(param);
    float param_2 = alpha;
    float3 param_3 = airLight;
    float4 _17227 = developed(param_1, param_2, param_3, _1691);
    return _17227;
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
float4 rainColor(thread float4& weather, constant Frame& _1691, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& position, thread float2& secondary, thread float2& uv)
{
    float dist = length(offset);
    float fade = smoothstep(0.800000011920928955078125, 2.400000095367431640625, dist) * (1.0 - smoothstep(7.0, 14.0, dist));
    float density = smoothstep(secondary.y * 0.7400000095367431640625, (secondary.y * 0.7400000095367431640625) + 0.2599999904632568359375, weather.y);
    float param = secondary.y;
    if (flaky(param, _1691))
    {
        float param_1 = dist;
        float param_2 = density;
        return flakeColor(param_1, param_2, _1691, sunLight, domeLight, airLight, uv);
    }
    float alpha = (((1.0 - (uv.y * 0.839999973773956298828125)) * fade) * density) * (0.180000007152557373046875 + (secondary.x * 0.23999999463558197021484375));
    float2 param_3 = position.xz;
    float param_4 = _1691.time;
    float param_5 = gustPhase(param_3, param_4);
    float param_6 = _1691.time;
    alpha *= (1.0 + (_1691.storm.w * ((1.7000000476837158203125 * gust(param_5, param_6)) - 0.60000002384185791015625)));
    float3 param_7 = (domeLight * 1.5) + float3(0.0199999995529651641845703125);
    float3 param_8 = display(param_7);
    float param_9 = alpha;
    float3 param_10 = airLight;
    float4 _17308 = developed(param_8, param_9, param_10, _1691);
    return _17308;
}

static inline __attribute__((always_inline))
float4 sprayColor(constant Frame& _1691, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& position, thread float2& uv, thread float4& tint)
{
    float away = length((uv - float2(0.0, 0.36000001430511474609375)) * float2(1.0, 1.35000002384185791015625));
    float puff = 1.0 - smoothstep(0.0199999995529651641845703125, 0.4199999868869781494140625, away);
    float3 light = (domeLight * 1.0499999523162841796875) + (sunLight * 0.20000000298023223876953125);
    float param = length(offset);
    float3 _17874 = hazeAt(param, _1691, veil, veilLight, position);
    float haze = _17874.y;
    float3 param_1 = mix(light, airLight, float3(haze));
    float3 param_2 = display(param_1);
    float param_3 = tint.w * puff;
    float3 param_4 = airLight;
    float4 _17891 = developed(param_2, param_3, param_4, _1691);
    return _17891;
}

static inline __attribute__((always_inline))
bool isJoint(thread const float2& mark)
{
    return mark.y == (-5.0);
}

static inline __attribute__((always_inline))
float4 jointShade(thread const float& across, thread const float& thin, thread const float& darkness, thread const float2& pixels)
{
    float pixel = fast::max(length(pixels), 0.0005000000237487256526947021484375);
    float from = fast::clamp(across - (0.5 * pixel), -thin, thin);
    float to = fast::clamp(across + (0.5 * pixel), -thin, thin);
    float lost = smoothstep(0.104999996721744537353515625, 0.2700000107288360595703125, pixel);
    float cover = (((to - from) / pixel) * darkness) * (1.0 - lost);
    if (cover < 0.00200000009499490261077880859375)
    {
        discard_fragment();
    }
    return float4(0.0, 0.0, 0.0, cover);
}

static inline __attribute__((always_inline))
float layerAt(thread const float& height)
{
    float fine = 29.25;
    float gap = 3.75;
    return ((fast::min(height, fine) / 1.5) + fast::clamp((height - fine) / gap, 0.0, 1.0)) + (fast::max((height - fine) - gap, 0.0) / 6.0);
}

static inline __attribute__((always_inline))
float2 surroundings(thread const float3& n, constant Frame& _1691, thread float3& position, texture3d<float> skyVolume, sampler skyVolumeSmplr)
{
    if (_1691.skylight.w == 0.0)
    {
        return float2(1.0, 0.0);
    }
    float3 place = (position - _1691.skylight.xyz) + (n * 1.2000000476837158203125);
    float param = place.y;
    float layer = layerAt(param);
    float2 q = place.xz / float2(144.0);
    float2 border = fast::min(q, float2(1.0) - q) * 8.0;
    float inside = fast::clamp(fast::min(fast::min(border.x, border.y), fast::min(layer / 2.0, (36.0 - layer) / 3.0)), 0.0, 1.0);
    return mix(float2(1.0, 0.0), skyVolume.sample(skyVolumeSmplr, float3(q, layer / 36.0)).xy, float2(inside));
}

static inline __attribute__((always_inline))
bool isCoat(thread float4& tint)
{
    return all(int3(round(tint.xyz * 255.0)) == int3(182, 201, 191));
}

static inline __attribute__((always_inline))
Face faceOf(thread float3& n, thread const bool& bent)
{
    float3 a = abs(n);
    bool _4293 = a.y > 0.999000012874603271484375;
    bool _4309;
    if (!_4293)
    {
        bool _4308;
        if (bent)
        {
            _4308 = a.y > fast::max(a.x, a.z);
        }
        else
        {
            _4308 = bent;
        }
        _4309 = _4308;
    }
    else
    {
        _4309 = _4293;
    }
    if (_4309)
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
float3 tilt(thread const float3& n, thread const Face& face, thread const float2& slope)
{
    return fast::normalize((n + (face.side * slope.x)) + (face.up * slope.y));
}

static inline __attribute__((always_inline))
float3 paneNormal(thread const float3& n, thread const float2& askew, constant Frame& _1691, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float3 param = n;
    bool param_1 = false;
    Face _16034 = faceOf(param, param_1);
    Face face = _16034;
    Face param_2 = face;
    float param_3 = 0.037000000476837158203125;
    float2 bend = noiseMap.sample(noiseMapSmplr, pattern(param_2, param_3, _1691, offset), level(4.0)).xw;
    Face param_4 = face;
    float param_5 = 0.20999999344348907470703125;
    float2 wave = noiseMap.sample(noiseMapSmplr, pattern(param_4, param_5, _1691, offset), level(4.0)).xw;
    float3 param_6 = n;
    Face param_7 = face;
    float2 param_8 = (((bend - float2(0.5)) * 0.0500000007450580596923828125) + ((wave - float2(0.5)) * 0.006000000052154064178466796875)) + askew;
    return tilt(param_6, param_7, param_8);
}

static inline __attribute__((always_inline))
float3 ambientLight(thread const float3& n, thread const float& open, constant Frame& _1691, thread float3& sunLight, thread float3& domeLight, thread float3& airLight)
{
    float3 ground_1 = mix(float3(0.23000000417232513427734375, 0.20000000298023223876953125, 0.1599999964237213134765625), float3(0.62000000476837158203125, 0.660000026226043701171875, 0.7200000286102294921875), float3(0.89999997615814208984375 * _1691.snow)) * (domeLight + ((sunLight * 0.550000011920928955078125) * fast::max(_1691.sun[1u], 0.0)));
    float3 outside = mix(ground_1, domeLight, float3(0.5 + (0.5 * n.y)));
    float2 side = fast::normalize(float2(_1691.sun[0], _1691.sun[2]) + float2(9.9999997473787516355514526367188e-05));
    outside += (((sunLight * 0.0599999986588954925537109375) + (airLight * 0.07999999821186065673828125)) * fast::max(dot(n.xz, side), 0.0));
    float3 indoor = (((domeLight * 0.1500000059604644775390625) - (flashLight(_1691) * 0.20000000298023223876953125)) + (sunLight * 0.0500000007450580596923828125)) * (0.86000001430511474609375 + (0.14000000059604644775390625 * n.y));
    return mix(indoor, outside * (1.0 - (0.20000000298023223876953125 * smoothstep(0.60000002384185791015625, 1.0, daylight(_1691)))), float3(open));
}

static inline __attribute__((always_inline))
float3 paneImage(thread const float3& ray, thread const float& open, thread float4& weather, constant Frame& _1691, thread float& thunder, thread float& veil, thread float3& veilLight, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, thread float3& emberLight, texture2d<float> noiseMap, sampler noiseMapSmplr, texture2d<float> billowOld, sampler billowOldSmplr, texture2d<float> billowNew, sampler billowNewSmplr)
{
    float3 param = ray;
    float param_1 = 0.0;
    float3 param_2 = ray;
    float3 _22336 = skyColor(param_2, weather, _1691, thunder, veil, veilLight, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight, noiseMap, noiseMapSmplr, billowOld, billowOldSmplr, billowNew, billowNewSmplr);
    float3 param_3 = _22336;
    float3 param_4 = ray;
    float param_5 = 0.800000011920928955078125;
    return mix(ambientLight(param, param_1, _1691, sunLight, domeLight, airLight), opposite(param_3, param_4, param_5, sunLight, domeLight), float3(open));
}

static inline __attribute__((always_inline))
float4 clearPane(thread const float3& n, thread const float3& v, thread const float& dist, thread float4& weather, constant Frame& _1691, thread float& thunder, thread float& veil, thread float3& veilLight, thread float& sheltered, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, thread float3& emberLight, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, texture2d_array<float> shadowMap, sampler shadowMapSmplr, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr, texture2d<float> billowOld, sampler billowOldSmplr, texture2d<float> billowNew, sampler billowNewSmplr, texture2d<float> echoMap, sampler echoMapSmplr, thread float4& tint, texture3d<float> skyVolume, sampler skyVolumeSmplr, const device Cells& _18340, const device Lamps& _18369, texture2d_array<float> lampShadow, sampler lampShadowSmplr, texture3d<float> windowVolume, sampler windowVolumeSmplr)
{
    float _22362;
    if (isCoat(tint))
    {
        _22362 = smoothstep(-0.119999997317790985107421875, 0.100000001490116119384765625, _1691.skySun.y);
    }
    else
    {
        _22362 = 0.0;
    }
    float coat = _22362;
    float3 param = n;
    float open = surroundings(param, _1691, position, skyVolume, skyVolumeSmplr).x;
    float3 _22377;
    if (isCoat(tint))
    {
        float3 param_1 = tint.xyz;
        _22377 = mix(float3(1.0), linear(param_1), float3(coat));
    }
    else
    {
        float3 param_2 = tint.xyz;
        _22377 = linear(param_2);
    }
    float3 through = _22377;
    float3 param_3 = n;
    float2 param_4 = float2(0.0);
    float3 ray = reflect(-v, fast::normalize(mix(n, paneNormal(param_3, param_4, _1691, offset, noiseMap, noiseMapSmplr), float3(coat))));
    float3 param_5 = ray;
    float param_6 = open;
    float3 _22411 = paneImage(param_5, param_6, weather, _1691, thunder, veil, veilLight, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight, noiseMap, noiseMapSmplr, billowOld, billowOldSmplr, billowNew, billowNewSmplr);
    float3 image = _22411;
    float3 param_7 = float3(0.5 * (1.0 - open));
    float3 param_8 = n;
    float3 param_9 = v;
    float3 param_10 = float3(0.0);
    float param_11 = 1.0;
    float param_12 = 0.89999997615814208984375;
    image += lampLight(param_7, param_8, param_9, param_10, param_11, param_12, _1691, sheltered, offset, sunLight, domeLight, position, _18340, _18369, lampShadow, lampShadowSmplr, windowVolume, windowVolumeSmplr);
    float3 param_13 = image;
    float3 param_14 = ray;
    float param_15 = 0.02999999932944774627685546875;
    image = withEcho(param_13, param_14, param_15, _1691, offset, echoMap, echoMapSmplr) * mix(float3(1.0), through / float3(through.y), float3(coat));
    float3 param_16 = n;
    float3 param_17 = n;
    float3 param_18 = v;
    float3 param_19 = float3(_1691.sun);
    float param_20 = 0.949999988079071044921875;
    image += (((sunLight * sunlight(param_16, weather, _1691, offset, position, noiseMap, noiseMapSmplr, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr)) * highlight(param_17, param_18, param_19, param_20)) * 0.5);
    float param_21 = dist;
    float3 _22463 = hazeAt(param_21, _1691, veil, veilLight, position);
    float3 param_22 = _22463;
    float clear = 1.0 - luma(param_22);
    float param_23 = dot(n, v);
    float edge = fresnel(param_23);
    float share = fast::min(mix(1.60000002384185791015625 * edge, 0.180000007152557373046875 + (0.819999992847442626953125 * edge), coat), 0.60000002384185791015625) * clear;
    float3 param_24 = through;
    float cover = 1.0 - ((1.0 - share) * mix(1.0, luma(param_24), clear));
    float3 param_25 = (image * share) / float3(cover);
    return float4(exposed(param_25, _1691), cover);
}

static inline __attribute__((always_inline))
float3 restNormal(thread const float3& n, thread float3& stepX, thread float3& stepY, thread float3& rest)
{
    float3 facing = cross(dfdx(rest), dfdy(rest));
    return (facing * sign(dot(cross(stepX, stepY), n))) / float3(fast::max(length(facing), 9.9999999600419720025001879548654e-13));
}

static inline __attribute__((always_inline))
float2 lastWipe(thread float2& secondary, thread float2& uv, thread float3& weathered)
{
    float state = floor(weathered.z) - 1.0;
    float2 latest = float2(99.0, 0.0);
    if ((secondary.y <= 0.0) || (state < 0.0))
    {
        return latest;
    }
    float count = 2.0 * floor(state / 10000.0);
    float clock = mod(state, 10000.0) / 1000.0;
    float _22541;
    if (clock < 1.60000002384185791015625)
    {
        _22541 = clock;
    }
    else
    {
        _22541 = clock - 1.60000002384185791015625;
    }
    float now = _22541;
    float2 _22608;
    float2 _22621;
    float _22633;
    for (int i = 0; i < 2; i++)
    {
        float2 arm = uv - float2(float(i) * secondary.x, 0.0);
        float along = length(arm) / secondary.y;
        float turned = (precise::atan2(arm.y, arm.x) - 0.02999999932944774627685546875) / 1.7000000476837158203125;
        if ((((along < 0.180000007152557373046875) || (along > 1.0)) || (turned < 0.0)) || (turned > 1.0))
        {
            continue;
        }
        float up = (1.60000002384185791015625 * acos(1.0 - (2.0 * turned))) / 6.283185482025146484375;
        float down = 1.60000002384185791015625 - up;
        if (now >= down)
        {
            _22608 = float2(now - down, count + 2.0);
        }
        else
        {
            if (now >= up)
            {
                _22621 = float2(now - up, count + 1.0);
            }
            else
            {
                if (clock < 1.60000002384185791015625)
                {
                    _22633 = 99.0;
                }
                else
                {
                    _22633 = now + up;
                }
                _22621 = float2(_22633, count);
            }
            _22608 = _22621;
        }
        float2 pass = _22608;
        if (pass.x < latest.x)
        {
            latest = pass;
        }
    }
    return latest;
}

static inline __attribute__((always_inline))
Side standing(thread const float3& n, thread float3& rest)
{
    float3 a = abs(n);
    if (a.y > fast::max(a.x, a.z))
    {
        return Side{ n, float2(rest.x, rest.z) };
    }
    float _11797;
    if (a.x > a.z)
    {
        _11797 = rest.z;
    }
    else
    {
        _11797 = rest.x;
    }
    return Side{ n, float2(_11797, -rest.y) };
}

static inline __attribute__((always_inline))
Side driving(thread const float3& n, thread float3& rest)
{
    float3 a = abs(n);
    if (a.z > fast::max(a.x, a.y))
    {
        float _11832;
        if (n.z < 0.0)
        {
            _11832 = rest.y;
        }
        else
        {
            _11832 = -rest.y;
        }
        return Side{ n, float2(rest.x, _11832) };
    }
    float _11851;
    if (a.x > a.y)
    {
        _11851 = rest.y;
    }
    else
    {
        _11851 = rest.x;
    }
    return Side{ n, float2(_11851, rest.z) };
}

static inline __attribute__((always_inline))
float3 beadsOn(thread const float2& place, thread const float& size, thread const float& share, thread const float& pixel)
{
    float2 q = place / float2(size);
    float2 cell = floor(q);
    float2 param = cell + float2(7.099999904632568359375);
    float chance = grain(param);
    float2 param_1 = cell + float2(23.8999996185302734375);
    float radius = 0.1599999964237213134765625 + (0.23999999463558197021484375 * grain(param_1));
    float fade = 1.0 - smoothstep(0.07999999821186065673828125, 0.300000011920928955078125, pixel / size);
    if ((chance >= share) || (fade <= 0.0))
    {
        return float3(0.0);
    }
    float2 param_2 = cell + float2(41.299999237060546875);
    float2 param_3 = cell + float2(67.6999969482421875);
    float2 middle = float2(0.5) + (((float2(grain(param_2), grain(param_3)) * 2.0) - float2(1.0)) * (0.5 - radius));
    float2 from = ((q - cell) - middle) / float2(radius);
    float inside = 1.0 - smoothstep(0.75, 1.0, length(from));
    return float3(from * (-0.75), 1.0) * (fade * inside);
}

static inline __attribute__((always_inline))
float3 runsOn(thread const float2& place, thread const float& share, thread const float& pixel, constant Frame& _1691)
{
    float column = floor(place.x / 0.034000001847743988037109375);
    float2 param = float2(column, 3.7000000476837158203125);
    float seed = grain(param);
    float turn = ((place.y / 0.4600000083446502685546875) + (9.0 * seed)) - (_1691.time * (0.1599999964237213134765625 + (0.300000011920928955078125 * seed)));
    float age = 1.0 - fract(turn);
    float fade = 1.0 - smoothstep(0.0024999999441206455230712890625, 0.0089999996125698089599609375, pixel);
    bool _12028 = fade <= 0.0;
    bool _12042;
    if (!_12028)
    {
        float2 param_1 = float2(column, mod(floor(turn), 512.0) + 0.5);
        _12042 = grain(param_1) >= share;
    }
    else
    {
        _12042 = _12028;
    }
    if (_12042)
    {
        return float3(0.0);
    }
    float bend = (0.2199999988079071044921875 * sin((23.0 * place.y) + (40.0 * seed))) + (0.100000001490116119384765625 * sin((61.0 * place.y) + (17.0 * seed)));
    float from = (fract(place.x / 0.034000001847743988037109375) - 0.5) - bend;
    float width = mix(0.20000000298023223876953125, 0.0599999986588954925537109375, smoothstep(0.0, 0.0900000035762786865234375, age)) * (1.0 - (0.60000002384185791015625 * age));
    float wide = fast::max(width, (0.699999988079071044921875 * pixel) / 0.034000001847743988037109375);
    float inside = 1.0 - smoothstep(0.699999988079071044921875, 1.0, abs(from) / wide);
    return float3(((-0.800000011920928955078125) * from) / wide, 0.0, 1.0) * (((((fade * inside) * width) / wide) * smoothstep(0.0, 0.0199999995529651641845703125, age)) * (1.0 - (age * age)));
}

static inline __attribute__((always_inline))
float3 rippled(thread const float3& n, thread const float2& place, thread const float2& slope, thread float3& stepX, thread float3& stepY)
{
    float3 sideX = cross(stepY, n);
    float3 sideY = cross(n, stepX);
    float area = dot(cross(stepX, stepY), n);
    float3 climb = (sideX * dot(slope, dfdx(place))) + (sideY * dot(slope, dfdy(place)));
    return fast::normalize(n - ((climb * sign(area)) / float3(fast::max(abs(area), 9.9999999600419720025001879548654e-13))));
}

static inline __attribute__((always_inline))
float2 dropsOn(thread const float3& n, thread const float& wet, thread const float& falling, thread float3& bent, constant Frame& _1691, thread float3& stepX, thread float3& stepY, thread float2& secondary, thread float2& uv, thread float3& rest, thread float3& weathered)
{
    float speed = fract(weathered.z);
    float pixel = length(fwidth(rest));
    float2 wipe = lastWipe(secondary, uv, weathered);
    float refill = smoothstep(0.0, 2.599999904632568359375, wipe.x);
    float lying = (wet * refill) * (1.0 - (0.4000000059604644775390625 * speed));
    float3 param = n;
    Side still = standing(param, rest);
    float3 param_1 = n;
    Side moving = driving(param_1, rest);
    float2 fresh = still.place + (float2(3.1700000762939453125, 1.730000019073486328125) * mod(wipe.y, 8.0));
    float2 param_2 = fresh;
    float param_3 = 0.0170000009238719940185546875;
    float param_4 = 0.60000002384185791015625 * lying;
    float param_5 = pixel;
    float3 beads = beadsOn(param_2, param_3, param_4, param_5);
    if (beads.z == 0.0)
    {
        float2 param_6 = fresh + float2(3.2999999523162841796875);
        float param_7 = 0.0089999996125698089599609375;
        float param_8 = 0.550000011920928955078125 * lying;
        float param_9 = pixel;
        beads = beadsOn(param_6, param_7, param_8, param_9);
    }
    float running = ((falling * fast::clamp(2.0 * wet, 0.0, 1.0)) * refill) * refill;
    float falls = (1.0 - speed) * step(abs(n.y), 0.800000011920928955078125);
    float3 _22837;
    if (falls > 0.0199999995529651641845703125)
    {
        float2 param_10 = still.place;
        float param_11 = 0.550000011920928955078125 * running;
        float param_12 = pixel;
        _22837 = runsOn(param_10, param_11, param_12, _1691) * falls;
    }
    else
    {
        _22837 = float3(0.0);
    }
    float3 down = _22837;
    float3 _22856;
    if (speed > 0.0199999995529651641845703125)
    {
        float2 param_13 = moving.place;
        float param_14 = 0.75 * running;
        float param_15 = pixel;
        _22856 = runsOn(param_13, param_14, param_15, _1691) * speed;
    }
    else
    {
        _22856 = float3(0.0);
    }
    float3 back = _22856;
    float3 param_16 = bent;
    float2 param_17 = still.place;
    float2 param_18 = beads.xy + down.xy;
    bent = rippled(param_16, param_17, param_18, stepX, stepY);
    float3 param_19 = bent;
    float2 param_20 = moving.place;
    float2 param_21 = back.xy;
    bent = rippled(param_19, param_20, param_21, stepX, stepY);
    return float2(length((beads.xy + down.xy) + back.xy), fast::max(beads.z, fast::max(down.z, back.z)));
}

static inline __attribute__((always_inline))
float4 lastSeen(thread const float3& ray, constant Frame& _1691, thread float3& offset, texture2d<float> echoMap, sampler echoMapSmplr)
{
    float4 seen = _1691.previousView * float4(offset + (ray * 14.0), 1.0);
    bool _22672 = _1691.mirrors == 0.0;
    bool _22679;
    if (!_22672)
    {
        _22679 = seen.w <= 0.100000001490116119384765625;
    }
    else
    {
        _22679 = _22672;
    }
    if (_22679)
    {
        return float4(0.0);
    }
    float2 place = seen.xy / float2(seen.w);
    float2 inside = float2(1.0) - smoothstep(float2(0.85000002384185791015625), float2(1.0), abs(place));
    float2 param = (fast::clamp(place, float2(-1.0), float2(1.0)) * 0.5) + float2(0.5);
    float2 _22708 = renderUV(param);
    float3 light = echoMap.sample(echoMapSmplr, _22708, level(1.0)).xyz;
    return float4(light, inside.x * inside.y);
}

static inline __attribute__((always_inline))
float3 behindDrop(thread const float3& ray, thread const float& open, thread float4& weather, constant Frame& _1691, thread float& thunder, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, thread float3& emberLight, texture2d<float> noiseMap, sampler noiseMapSmplr, texture2d<float> billowOld, sampler billowOldSmplr, texture2d<float> billowNew, sampler billowNewSmplr, texture2d<float> echoMap, sampler echoMapSmplr)
{
    float3 param = ray;
    float4 seen = lastSeen(param, _1691, offset, echoMap, echoMapSmplr);
    float3 _22730;
    if (seen.w >= 1.0)
    {
        _22730 = seen.xyz;
    }
    else
    {
        float3 param_1 = ray;
        float param_2 = open;
        float3 _22740 = paneImage(param_1, param_2, weather, _1691, thunder, veil, veilLight, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight, noiseMap, noiseMapSmplr, billowOld, billowOldSmplr, billowNew, billowNewSmplr);
        _22730 = mix(_22740, seen.xyz, float3(seen.w));
    }
    return _22730;
}

static inline __attribute__((always_inline))
float4 rainOnPane(thread const float3& n, thread const float3& v, thread const float& dist, thread float4& weather, constant Frame& _1691, thread float& thunder, thread float& veil, thread float3& veilLight, thread float& sheltered, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, thread float3& emberLight, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, texture2d_array<float> shadowMap, sampler shadowMapSmplr, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr, thread float3& stepX, thread float3& stepY, thread float2& secondary, thread float2& uv, texture2d<float> billowOld, sampler billowOldSmplr, texture2d<float> billowNew, sampler billowNewSmplr, texture2d<float> echoMap, sampler echoMapSmplr, thread float3& rest, thread float3& weathered, texture3d<float> skyVolume, sampler skyVolumeSmplr, const device Cells& _18340, const device Lamps& _18369, texture2d_array<float> lampShadow, sampler lampShadowSmplr, texture3d<float> windowVolume, sampler windowVolumeSmplr)
{
    bool vehicle = weathered.z >= 1.0;
    bool _22923 = (_1691.raindrops == 0.0) || (dist > 14.0);
    bool _22934;
    if (!_22923)
    {
        bool _22933;
        if (vehicle)
        {
            _22933 = weathered.x <= 0.0;
        }
        else
        {
            _22933 = vehicle;
        }
        _22934 = _22933;
    }
    else
    {
        _22934 = _22923;
    }
    if (_22934)
    {
        return float4(0.0);
    }
    float3 param = n;
    float2 around = surroundings(param, _1691, position, skyVolume, skyVolumeSmplr);
    float2 _22944;
    if (vehicle)
    {
        _22944 = around;
    }
    else
    {
        float3 param_1 = -n;
        _22944 = surroundings(param_1, _1691, position, skyVolume, skyVolumeSmplr);
    }
    float2 other = _22944;
    float falling = fast::min(1.0, 2.0 * weather.y) * smoothstep(0.3499999940395355224609375, 0.75, 1.0 - fast::min(around.y, other.y));
    float _22969;
    if (vehicle)
    {
        _22969 = weathered.x;
    }
    else
    {
        _22969 = (0.60000002384185791015625 * falling) * (1.0 - cold(_1691));
    }
    float wet = _22969;
    if (wet <= 0.0199999995529651641845703125)
    {
        return float4(0.0);
    }
    float3 bent = n;
    float3 param_2 = n;
    float3 param_3 = restNormal(param_2, stepX, stepY, rest);
    float param_4 = wet;
    float param_5 = falling;
    float3 param_6 = bent;
    float2 _22999 = dropsOn(param_3, param_4, param_5, param_6, _1691, stepX, stepY, secondary, uv, rest, weathered);
    bent = param_6;
    float2 drop = _22999;
    if (drop.y <= 0.0)
    {
        return float4(0.0);
    }
    float3 ray = fast::normalize((-v) - ((bent - n) * 1.2999999523162841796875));
    float3 param_7 = ray;
    float param_8 = fast::max(around.x, other.x);
    float3 _23025 = behindDrop(param_7, param_8, weather, _1691, thunder, veil, veilLight, offset, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight, noiseMap, noiseMapSmplr, billowOld, billowOldSmplr, billowNew, billowNewSmplr, echoMap, echoMapSmplr);
    float3 light = _23025 * (1.0 - (0.449999988079071044921875 * smoothstep(0.3499999940395355224609375, 0.75, drop.x)));
    float against = powr(fast::max(dot(ray, float3(_1691.sun)), 0.0), 160.0) * 6.0;
    float3 param_9 = n;
    float3 param_10 = bent;
    float3 param_11 = v;
    float3 param_12 = float3(_1691.sun);
    float param_13 = 0.89999997615814208984375;
    light += ((sunLight * sunlight(param_9, weather, _1691, offset, position, noiseMap, noiseMapSmplr, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr)) * ((0.5 * highlight(param_10, param_11, param_12, param_13)) + against));
    if (dot(n, v) > 0.0)
    {
        float3 param_14 = float3(0.0);
        float3 param_15 = bent;
        float3 param_16 = v;
        float3 param_17 = float3(0.0);
        float param_18 = 1.0;
        float param_19 = 0.89999997615814208984375;
        light += lampLight(param_14, param_15, param_16, param_17, param_18, param_19, _1691, sheltered, offset, sunLight, domeLight, position, _18340, _18369, lampShadow, lampShadowSmplr, windowVolume, windowVolumeSmplr);
    }
    return float4(light, (0.920000016689300537109375 * drop.y) * (1.0 - smoothstep(9.80000019073486328125, 14.0, dist)));
}

static inline __attribute__((always_inline))
float4 rainyPane(thread const float3& n, thread const float3& v, thread const float& dist, thread float4& weather, constant Frame& _1691, thread float& thunder, thread float& veil, thread float3& veilLight, thread float& sheltered, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, thread float3& emberLight, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, texture2d_array<float> shadowMap, sampler shadowMapSmplr, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr, thread float3& stepX, thread float3& stepY, thread float2& secondary, thread float2& uv, texture2d<float> billowOld, sampler billowOldSmplr, texture2d<float> billowNew, sampler billowNewSmplr, texture2d<float> echoMap, sampler echoMapSmplr, thread float3& rest, thread float3& weathered, thread float4& tint, texture3d<float> skyVolume, sampler skyVolumeSmplr, const device Cells& _18340, const device Lamps& _18369, texture2d_array<float> lampShadow, sampler lampShadowSmplr, texture3d<float> windowVolume, sampler windowVolumeSmplr)
{
    float4 _23098;
    if (dot(n, v) > 0.0)
    {
        float3 param = n;
        float3 param_1 = v;
        float param_2 = dist;
        float4 _23107 = clearPane(param, param_1, param_2, weather, _1691, thunder, veil, veilLight, sheltered, offset, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight, position, noiseMap, noiseMapSmplr, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr, billowOld, billowOldSmplr, billowNew, billowNewSmplr, echoMap, echoMapSmplr, tint, skyVolume, skyVolumeSmplr, _18340, _18369, lampShadow, lampShadowSmplr, windowVolume, windowVolumeSmplr);
        _23098 = _23107;
    }
    else
    {
        _23098 = float4(0.0);
    }
    float4 pane = _23098;
    float3 param_3 = n;
    float3 param_4 = v;
    float param_5 = dist;
    float4 _23117 = rainOnPane(param_3, param_4, param_5, weather, _1691, thunder, veil, veilLight, sheltered, offset, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight, position, noiseMap, noiseMapSmplr, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr, stepX, stepY, secondary, uv, billowOld, billowOldSmplr, billowNew, billowNewSmplr, echoMap, echoMapSmplr, rest, weathered, skyVolume, skyVolumeSmplr, _18340, _18369, lampShadow, lampShadowSmplr, windowVolume, windowVolumeSmplr);
    float4 rain = _23117;
    float cover = rain.w + ((1.0 - rain.w) * pane.w);
    if (cover <= 0.0)
    {
        discard_fragment();
    }
    float3 param_6 = rain.xyz;
    return float4(((exposed(param_6, _1691) * rain.w) + ((pane.xyz * pane.w) * (1.0 - rain.w))) / float3(cover), cover);
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _1691 [[buffer(0)]], const device Lamps& _18369 [[buffer(2)]], const device Cells& _18340 [[buffer(3)]], texture2d_array<float> shadowMap [[texture(1)]], texture2d_array<float> shadowDepth [[texture(2)]], texture2d<float> noiseMap [[texture(3)]], texture2d<float> billowOld [[texture(6)]], texture2d<float> billowNew [[texture(7)]], texture2d<float> echoMap [[texture(8)]], texture2d<float> reflectionMap [[texture(9)]], texture3d<float> skyVolume [[texture(10)]], texture2d_array<float> lampShadow [[texture(11)]], texture3d<float> windowVolume [[texture(14)]], texture2d_array<float> stampMap [[texture(15)]], sampler shadowMapSmplr [[sampler(1)]], sampler shadowDepthSmplr [[sampler(2)]], sampler noiseMapSmplr [[sampler(3)]], sampler billowOldSmplr [[sampler(6)]], sampler billowNewSmplr [[sampler(7)]], sampler echoMapSmplr [[sampler(8)]], sampler reflectionMapSmplr [[sampler(9)]], sampler skyVolumeSmplr [[sampler(10)]], sampler lampShadowSmplr [[sampler(11)]], sampler windowVolumeSmplr [[sampler(14)]], sampler stampMapSmplr [[sampler(15)]], float4 gl_FragCoord [[position]])
{
    rpc_main_out out = {};
    float4 weather = _1691.weatherHere;
    float thunder = _1691.storm.w;
    float reliefWater = 0.0;
    float tileBlend = -1.0;
    float mineralShare = 1.0;
    float pavedShare = 1.0;
    float veil = 0.0;
    float3 veilLight = float3(0.0);
    float sheltered = 0.0;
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
    float2 firstShift;
    float2 secondShift;
    float tileDetail;
    float pen;
    if (in.lodStep != 0.0)
    {
        float pixel = fract(52.98291778564453125 * fract(dot(floor(gl_FragCoord.xy), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));
        if ((pixel < (abs(in.lodStep) - 1.0)) != (in.lodStep > 0.0))
        {
            discard_fragment();
        }
    }
    bool _24094;
    if (false)
    {
        float2 param = in.uv;
        _24094 = hearthUV(param);
    }
    else
    {
        _24094 = false;
    }
    bool burning = _24094;
    bool param_1 = true && (!burning);
    bool param_2 = false;
    recordMotion(param_1, param_2, _1691, in.offset, in.former, out.finalMotion);
    float3 param_3 = float3(0.0);
    float param_4 = 1.0;
    recordAlbedo(param_3, param_4, out.finalAlbedo);
    position = in.offset + float3(_1691.origin);
    float2 param_5 = position.xz;
    setDaylight(param_5, weather, _1691, thunder, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight);
    dimHalls(_1691, sunLight, domeLight, zenithLight, airLight, position);
    bool _24113 = submerged(_1691);
    bool _24124;
    if (_24113)
    {
        int param_6 = 8;
        bool _24117 = tagged(param_6);
        bool _24123;
        if (!_24117)
        {
            int param_7 = 7;
            _24123 = tagged(param_7);
        }
        else
        {
            _24123 = _24117;
        }
        _24124 = _24123;
    }
    else
    {
        _24124 = _24113;
    }
    if (_24124)
    {
        float3 param_8 = fast::normalize(in.offset);
        float param_9 = length(in.offset);
        float3 _24134 = underside(param_8, param_9, weather, _1691, veil, veilLight, in.offset, sunLight, domeLight, airLight, emberLight, position, noiseMap, noiseMapSmplr, stampMap, stampMapSmplr);
        float3 param_10 = _24134;
        out.finalColor = float4(exposed(param_10, _1691), 1.0);
        return out;
    }
    int param_11 = 8;
    if (tagged(param_11))
    {
        float3 param_12 = fast::normalize(in.offset);
        float3 _24149 = skyColor(param_12, weather, _1691, thunder, veil, veilLight, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight, noiseMap, noiseMapSmplr, billowOld, billowOldSmplr, billowNew, billowNewSmplr);
        float3 param_13 = _24149;
        out.finalColor = float4(exposed(param_13, _1691), 1.0);
        return out;
    }
    if (false)
    {
        float4 _24163;
        if (in.secondary.y <= (-100.0))
        {
            float4 _24166 = flakeColor(weather, _1691, veil, veilLight, sheltered, in.offset, sunLight, domeLight, airLight, emberLight, position, noiseMap, noiseMapSmplr, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr, in.secondary, in.uv, in.tint, in.normal, _18340, _18369, lampShadow, lampShadowSmplr, windowVolume, windowVolumeSmplr);
            _24163 = _24166;
        }
        else
        {
            float4 _24172;
            if (in.secondary.y <= (-50.0))
            {
                float4 _24175 = runoffColor(weather, _1691, veil, veilLight, in.offset, sunLight, domeLight, zenithLight, airLight, emberLight, position, noiseMap, noiseMapSmplr, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr, in.uv, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr, in.tint);
                _24172 = _24175;
            }
            else
            {
                float4 _24180;
                if (in.secondary.y < 0.0)
                {
                    float4 _24183 = fountainColor(weather, _1691, veil, veilLight, sheltered, in.offset, sunLight, domeLight, zenithLight, airLight, emberLight, position, noiseMap, noiseMapSmplr, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr, in.secondary, in.uv, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr, in.tint, _18340, _18369, lampShadow, lampShadowSmplr, windowVolume, windowVolumeSmplr);
                    _24180 = _24183;
                }
                else
                {
                    float4 _24188;
                    if (in.secondary.y < 2.0)
                    {
                        _24188 = rainColor(weather, _1691, in.offset, sunLight, domeLight, airLight, position, in.secondary, in.uv);
                    }
                    else
                    {
                        float4 _24193 = sprayColor(_1691, veil, veilLight, in.offset, sunLight, domeLight, airLight, position, in.uv, in.tint);
                        _24188 = _24193;
                    }
                    _24180 = _24188;
                }
                _24172 = _24180;
            }
            _24163 = _24172;
        }
        out.finalColor = _24163;
        return out;
    }
    float dist = length(in.offset);
    float3 v = (-in.offset) / float3(dist);
    bool _24208 = submerged(_1691);
    bool _24216;
    if (_24208)
    {
        _24216 = dist >= (-_1691.fogDistance);
    }
    else
    {
        _24216 = _24208;
    }
    if (_24216)
    {
        float3 param_14 = -v;
        float3 param_15 = airColor(param_14, weather, _1691, veil, veilLight, sunLight, airLight, emberLight);
        out.finalColor = float4(exposed(param_15, _1691), 1.0);
        return out;
    }
    stepX = dfdx(in.offset);
    stepY = dfdy(in.offset);
    float2 param_16 = in.secondary;
    if (isJoint(param_16))
    {
        float param_17 = in.uv.x;
        float param_18 = in.secondary.x;
        float param_19 = in.tint.x;
        float2 param_20 = float2(dfdx(in.uv.x), dfdy(in.uv.x));
        float4 _24257 = jointShade(param_17, param_18, param_19, param_20);
        float4 joint = _24257;
        float param_21 = dist;
        float3 _24260 = hazeAt(param_21, _1691, veil, veilLight, position);
        float3 param_22 = _24260;
        float3 param_23 = float3(0.0, 1.0, 0.0);
        joint.w *= ((1.0 - luma(param_22)) * (1.0 - (_1691.snow * surroundings(param_23, _1691, position, skyVolume, skyVolumeSmplr).x)));
        out.finalColor = joint;
        return out;
    }
    float3 param_24 = fast::normalize(in.normal);
    float3 param_25 = v;
    float param_26 = dist;
    float4 _24285 = rainyPane(param_24, param_25, param_26, weather, _1691, thunder, veil, veilLight, sheltered, in.offset, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight, position, noiseMap, noiseMapSmplr, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr, stepX, stepY, in.secondary, in.uv, billowOld, billowOldSmplr, billowNew, billowNewSmplr, echoMap, echoMapSmplr, in.rest, in.weathered, in.tint, skyVolume, skyVolumeSmplr, _18340, _18369, lampShadow, lampShadowSmplr, windowVolume, windowVolumeSmplr);
    out.finalColor = _24285;
    return out;
}
