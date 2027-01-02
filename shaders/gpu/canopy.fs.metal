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

struct Avenue
{
    float across;
    float along;
    float side;
    float station;
    float2 pixel;
    short inbound;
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
    packed_float3 glow;
    int submitted;
    float4 body;
};

constant spvUnsafeArray<float4, 3> _3264 = spvUnsafeArray<float4, 3>({ float4(-226.0, 11869.0, 29.700000762939453125, 0.1500000059604644775390625), float4(292.0, 11965.0, 22.700000762939453125, 1.0), float4(428.5, 12349.0, 22.700000762939453125, 1.0) });
constant spvUnsafeArray<float2, 12> _3852 = spvUnsafeArray<float2, 12>({ float2(0.1599999964237213134765625, 0.100000001490116119384765625), float2(-0.20999999344348907470703125, 0.25), float2(-0.119999997317790985107421875, -0.37000000476837158203125), float2(0.4600000083446502685546875, -0.119999997317790985107421875), float2(0.2700000107288360595703125, 0.5299999713897705078125), float2(-0.589999973773956298828125, -0.119999997317790985107421875), float2(-0.449999988079071044921875, 0.60000002384185791015625), float2(0.36000001430511474609375, -0.660000026226043701171875), float2(0.800000011920928955078125, 0.20999999344348907470703125), float2(-0.5099999904632568359375, -0.689999997615814208984375), float2(0.0500000007450580596923828125, 0.930000007152557373046875), float2(0.7799999713897705078125, -0.569999992847442626953125) });
constant spvUnsafeArray<float, 16> _4568 = spvUnsafeArray<float, 16>({ 0.0, 0.01200000010430812835693359375, 0.02999999932944774627685546875, 0.0, 0.039999999105930328369140625, 0.0, 0.0, 0.0, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0 });
constant spvUnsafeArray<float, 16> _4636 = spvUnsafeArray<float, 16>({ 0.550000011920928955078125, 0.5, 0.800000011920928955078125, 0.3300000131130218505859375, 0.2800000011920928955078125, 0.62000000476837158203125, 0.4199999868869781494140625, 0.5, 0.5, 0.4199999868869781494140625, 0.62000000476837158203125, 0.699999988079071044921875, 0.449999988079071044921875, 0.550000011920928955078125, 0.12999999523162841796875, 0.800000011920928955078125 });
constant spvUnsafeArray<float3, 11> _11694 = spvUnsafeArray<float3, 11>({ float3(-0.25, 0.519999980926513671875, 0.300000011920928955078125), float3(0.2800000011920928955078125, 0.4699999988079071044921875, 0.180000007152557373046875), float3(0.4600000083446502685546875, 0.14000000059604644775390625, 0.23000000417232513427734375), float3(0.790000021457672119140625, 0.2899999916553497314453125, 0.10999999940395355224609375), float3(0.730000019073486328125, -0.100000001490116119384765625, 0.1599999964237213134765625), float3(0.540000021457672119140625, -0.2700000107288360595703125, 0.100000001490116119384765625), float3(-0.25, -0.36000001430511474609375, 0.20000000298023223876953125), float3(-0.579999983310699462890625, -0.4000000059604644775390625, 0.119999997317790985107421875), float3(-0.660000026226043701171875, 0.180000007152557373046875, 0.319999992847442626953125), float3(0.0500000007450580596923828125, 0.20999999344348907470703125, 0.10999999940395355224609375), float3(-0.4000000059604644775390625, -0.1599999964237213134765625, 0.1500000059604644775390625) });
constant spvUnsafeArray<float3, 4> _11741 = spvUnsafeArray<float3, 4>({ float3(-0.14000000059604644775390625, -0.680000007152557373046875, 0.0599999986588954925537109375), float3(-0.3300000131130218505859375, 0.1599999964237213134765625, 0.04500000178813934326171875), float3(-0.60000002384185791015625, 0.14000000059604644775390625, 0.0320000015199184417724609375), float3(-0.680000007152557373046875, 0.4000000059604644775390625, 0.02999999932944774627685546875) });
constant spvUnsafeArray<float4, 5> _19056 = spvUnsafeArray<float4, 5>({ float4(-0.959999978542327880859375, 0.2800000011920928955078125, 0.12080000340938568115234375, 1.0887000560760498046875), float4(-0.998899996280670166015625, -0.0478000007569789886474609375, 0.19040000438690185546875, 1.36670005321502685546875), float4(-0.71619999408721923828125, 0.697899997234344482421875, 0.3307000100612640380859375, 1.8011000156402587890625), float4(-0.8931000232696533203125, -0.4499000012874603271484375, 0.50269997119903564453125, 2.2205998897552490234375), float4(-0.28799998760223388671875, 0.95759999752044677734375, 0.757000029087066650390625, 2.725100040435791015625) });
constant spvUnsafeArray<float2, 5> _19069 = spvUnsafeArray<float2, 5>({ float2(0.4199999868869781494140625, 0.1599999964237213134765625), float2(0.23999999463558197021484375, 0.17000000178813934326171875), float2(0.0599999986588954925537109375, 0.2700000107288360595703125), float2(0.0, 0.189999997615814208984375), float2(0.0, 0.119999997317790985107421875) });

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
    float3 rest [[user(locn6)]];
    float3 weathered [[user(locn7), flat]];
    float3 former [[user(locn8)]];
};

static inline __attribute__((always_inline))
bool hearthUV(thread const float2& st)
{
    bool _6200 = abs(st.y + 63.5) < 0.5099999904632568359375;
    bool _6219;
    if (_6200)
    {
        bool _6208 = abs(st.x + 64.0) < 4.0;
        bool _6218;
        if (!_6208)
        {
            _6218 = abs(st.x + 47.5) < 0.5099999904632568359375;
        }
        else
        {
            _6218 = _6208;
        }
        _6219 = _6218;
    }
    else
    {
        _6219 = _6200;
    }
    return _6219;
}

static inline __attribute__((always_inline))
void recordMotion(thread const bool& lasting, thread const bool& cameraOwner, constant Frame& _1849, thread float3& offset, thread float3& former, thread float4& finalMotion)
{
    float4 now = _1849.viewProjection * float4(offset, 1.0);
    float4 before = _1849.previousView * float4(former, 1.0);
    bool _2450 = _1849.tracking > 0.0;
    bool _2457;
    if (_2450)
    {
        _2457 = before.w > 0.00999999977648258209228515625;
    }
    else
    {
        _2457 = _2450;
    }
    bool known = _2457;
    float2 _2460;
    if (known)
    {
        _2460 = (((now.xy / float2(now.w)) - _1849.jitter) - (before.xy / float2(before.w))) * 0.5;
    }
    else
    {
        _2460 = float2(0.0);
    }
    float2 travel = _2460;
    float mask = float(cameraOwner);
    float4 _2492;
    if (_1849.tracking > 0.0)
    {
        _2492 = float4(select(float2(4.0), travel, bool2(lasting)), mask, 1.0);
    }
    else
    {
        _2492 = float4(mask);
    }
    finalMotion = _2492;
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
    float _1953;
    if (lag > 0.0)
    {
        _1953 = sqrt(aside2 + chord2);
    }
    else
    {
        _1953 = _distance;
    }
    float nearest = _1953;
    float param = (spot.w - lag) / 90.0;
    float _1972 = ease(param);
    float param_1 = nearest / spot.z;
    return ((way.w * _1972) * fast::max(1.0 - ((lag + way.z) / 240.0), 0.0)) * withinFront(param_1).y;
}

static inline __attribute__((always_inline))
void crossCells(thread const int& count, thread const float2& place, thread float4& air, thread float& storms, constant Frame& _1849)
{
    for (int i = 0; i < count; i++)
    {
        float4 spot = _1849.front[3 * i];
        float4 way = _1849.front[(3 * i) + 1];
        float2 from = place - spot.xy;
        float _distance = length(from);
        if (_distance > ((1.60000002384185791015625 * spot.z) + (240.0 * length(way.xy))))
        {
            continue;
        }
        float param = _distance / spot.z;
        float4 share = _1849.front[(3 * i) + 2] * withinFront(param);
        float4 param_1 = spot;
        float4 param_2 = way;
        float2 param_3 = from;
        float param_4 = _distance;
        air = fast::max(air, float4(share.xyz, frontMoisture(param_1, param_2, param_3, param_4)));
        storms = fast::max(storms, share.w);
    }
}

static inline __attribute__((always_inline))
void visitWeather(thread const float2& place, thread float4& weather, constant Frame& _1849, thread float& thunder)
{
    if (_1849.frontCount == 0)
    {
        return;
    }
    weather = _1849.baseWeather;
    thunder = _1849.baseThunder;
    int param = _1849.frontCount;
    float2 param_1 = place;
    float4 param_2 = weather;
    float param_3 = thunder;
    crossCells(param, param_1, param_2, param_3, _1849);
    weather = param_2;
    thunder = param_3;
}

static inline __attribute__((always_inline))
float3 throughAir(thread const float& height, constant Frame& _1849)
{
    float path = (1.0 / (height + (0.02500000037252902984619140625 * exp((-11.0) * height)))) - 1.0;
    return float3(3.0, 2.8599998950958251953125, 2.61999988555908203125) * exp(float3(0.039999999105930328369140625, 0.087999999523162841796875, 0.185000002384185791015625) * ((-path) * (1.0 + (0.449999988079071044921875 * _1849.duskGlow.w))));
}

static inline __attribute__((always_inline))
float nightfall(constant Frame& _1849)
{
    return smoothstep(0.0199999995529651641845703125, 0.300000011920928955078125, -_1849.skySun.y);
}

static inline __attribute__((always_inline))
float moonlight(constant Frame& _1849)
{
    return nightfall(_1849) * _1849.moon.w;
}

static inline __attribute__((always_inline))
float3 sunColor(thread float4& weather, constant Frame& _1849)
{
    float param = fast::max(_1849.skySun.y, 0.0);
    float3 key = (throughAir(param, _1849) * smoothstep(0.0, 0.07500000298023223876953125, _1849.skySun.y)) + (float3(0.1500000059604644775390625, 0.22200000286102294921875, 0.3449999988079071044921875) * moonlight(_1849));
    return (key * (1.0 - (0.949999988079071044921875 * weather.x))) * (1.0 - (0.75 * weather.z));
}

static inline __attribute__((always_inline))
float daylight(constant Frame& _1849)
{
    return smoothstep(-0.1500000059604644775390625, 0.20999999344348907470703125, _1849.skySun.y);
}

static inline __attribute__((always_inline))
float dusk(thread float4& weather, constant Frame& _1849)
{
    return (1.0 - smoothstep(0.0, (_1849.skySun.y > 0.0) ? 0.4600000083446502685546875 : 0.17000000178813934326171875, abs(_1849.skySun.y))) * (1.0 - weather.x);
}

static inline __attribute__((always_inline))
float twilight(thread float4& weather, constant Frame& _1849)
{
    return ((1.0 - smoothstep(-0.100000001490116119384765625, 0.100000001490116119384765625, _1849.skySun.y)) * smoothstep(-0.37999999523162841796875, -0.07999999821186065673828125, _1849.skySun.y)) * (1.0 - weather.z);
}

static inline __attribute__((always_inline))
float late(thread float4& weather, constant Frame& _1849)
{
    return (smoothstep(-0.20999999344348907470703125, -0.039999999105930328369140625, _1849.skySun.y) * (1.0 - smoothstep(0.02999999932944774627685546875, 0.2599999904632568359375, _1849.skySun.y))) * (1.0 - weather.x);
}

static inline __attribute__((always_inline))
float cold(constant Frame& _1849)
{
    return fast::clamp(12.0 * _1849.snow, 0.0, 1.0);
}

static inline __attribute__((always_inline))
float gloom(thread float& thunder)
{
    return 1.0 - (0.449999988079071044921875 * thunder);
}

static inline __attribute__((always_inline))
float3 flashLight(constant Frame& _1849)
{
    return float3(0.4199999868869781494140625, 0.5, 0.7200000286102294921875) * _1849.storm.z;
}

static inline __attribute__((always_inline))
float3 domeColor(thread float4& weather, constant Frame& _1849, thread float& thunder)
{
    float day = daylight(_1849);
    float3 clear = (((mix(float3(0.0280000008642673492431640625, 0.0439999997615814208984375, 0.09399999678134918212890625), float3(0.449999988079071044921875, 0.5299999713897705078125, 0.660000026226043701171875), float3(day)) + (((_1849.duskGlow.xyz * 0.189999997615814208984375) + float3(0.0, 0.0, 0.006000000052154064178466796875)) * dusk(weather, _1849))) + (float3(0.0500000007450580596923828125, 0.092000000178813934326171875, 0.20499999821186065673828125) * twilight(weather, _1849))) + ((_1849.afterglow.xyz * 0.20000000298023223876953125) * late(weather, _1849))) + (float3(0.0500000007450580596923828125, 0.0719999969005584716796875, 0.11200000345706939697265625) * (nightfall(_1849) - moonlight(_1849)));
    float3 cover = mix(float3(0.04500000178813934326171875, 0.056000001728534698486328125, 0.07999999821186065673828125), float3(0.7200000286102294921875, 0.7599999904632568359375, 0.819999992847442626953125), float3(day));
    return ((mix(clear, cover, float3(fast::max(weather.x, 0.699999988079071044921875 * weather.z))) * (1.0 - ((0.2199999988079071044921875 * weather.y) * (1.0 - cold(_1849))))) * gloom(thunder)) + flashLight(_1849);
}

static inline __attribute__((always_inline))
float3 greyColor(constant Frame& _1849)
{
    return mix(float3(0.008000000379979610443115234375, 0.010999999940395355224609375, 0.0170000009238719940185546875), float3(0.569999992847442626953125, 0.62999999523162841796875, 0.680000007152557373046875), float3(daylight(_1849)));
}

static inline __attribute__((always_inline))
float3 horizonColor(thread float4& weather, constant Frame& _1849, thread float& thunder)
{
    float day = daylight(_1849);
    float3 noon = mix(float3(0.579999983310699462890625, 0.920000016689300537109375, 1.2799999713897705078125), float3(0.959999978542327880859375, 1.0, 1.0299999713897705078125), float3(0.5 * _1849.duskGlow.w));
    float3 clear = (mix(float3(0.00650000013411045074462890625, 0.01200000010430812835693359375, 0.02899999916553497314453125), noon, float3(day)) + ((((_1849.duskGlow.xyz * 0.7599999904632568359375) - float3(0.0, 0.0199999995529651641845703125, 0.180000007152557373046875)) * dusk(weather, _1849)) * day)) + (float3(0.0949999988079071044921875, 0.13500000536441802978515625, 0.23499999940395355224609375) * twilight(weather, _1849));
    return (mix(clear, greyColor(_1849), float3(fast::clamp((weather.x * 0.85000002384185791015625) + (weather.z * 0.5), 0.0, 1.0))) * (1.0 - (0.25 * weather.y))) * gloom(thunder);
}

static inline __attribute__((always_inline))
float3 zenithColor(thread float4& weather, constant Frame& _1849, thread float& thunder)
{
    float3 noon = mix(float3(0.02999999932944774627685546875, 0.2150000035762786865234375, 0.7400000095367431640625), float3(0.119999997317790985107421875, 0.3300000131130218505859375, 0.75), float3(0.60000002384185791015625 * _1849.duskGlow.w));
    float3 clear = mix(float3(0.001599999959580600261688232421875, 0.00319999991916120052337646484375, 0.011500000022351741790771484375), fast::max(noon, float3(0.0)), float3(daylight(_1849))) + (float3(0.01200000010430812835693359375, 0.034000001847743988037109375, 0.119999997317790985107421875) * twilight(weather, _1849));
    return mix(clear, horizonColor(weather, _1849, thunder) * 0.89999997615814208984375, float3(fast::max(smoothstep(0.3499999940395355224609375, 1.0, weather.x), 0.800000011920928955078125 * weather.z)));
}

static inline __attribute__((always_inline))
void setDaylight(thread float4& weather, constant Frame& _1849, thread float& thunder, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, thread float3& emberLight)
{
    sunLight = sunColor(weather, _1849);
    domeLight = domeColor(weather, _1849, thunder);
    zenithLight = zenithColor(weather, _1849, thunder);
    float3 _3144 = horizonColor(weather, _1849, thunder);
    airLight = _3144;
    coverLight = _3144;
    lateLight = _1849.afterglow.xyz * late(weather, _1849);
    emberLight = _1849.duskGlow.xyz * late(weather, _1849);
    if (_1849.frontCount == 0)
    {
        return;
    }
    float4 local = weather;
    float loud = thunder;
    weather = _1849.baseWeather;
    thunder = _1849.baseThunder;
    airLight = horizonColor(weather, _1849, thunder);
    lateLight = _1849.afterglow.xyz * late(weather, _1849);
    emberLight = _1849.duskGlow.xyz * late(weather, _1849);
    weather = local;
    thunder = loud;
}

static inline __attribute__((always_inline))
void setDaylight(thread const float2& place, thread float4& weather, constant Frame& _1849, thread float& thunder, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, thread float3& emberLight)
{
    float2 param = place;
    visitWeather(param, weather, _1849, thunder);
    setDaylight(weather, _1849, thunder, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight);
}

static inline __attribute__((always_inline))
void dimHalls(constant Frame& _1849, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& airLight, thread float3& position)
{
    bool _3230 = position.y > 3.900000095367431640625;
    bool _3238;
    if (!_3230)
    {
        _3238 = position.y < (-0.5);
    }
    else
    {
        _3238 = _3230;
    }
    if (_3238)
    {
        return;
    }
    float dark = 0.0;
    float share = 1.0;
    for (int i = 0; i < 3; i++)
    {
        float depth = _3264[i].y - position.z;
        bool _3281 = abs(position.x - _3264[i].x) < 7.099999904632568359375;
        bool _3290;
        if (_3281)
        {
            _3290 = depth < _3264[i].z;
        }
        else
        {
            _3290 = _3281;
        }
        if (_3290)
        {
            dark = fast::max(dark, fast::clamp(depth / 3.0, 0.0, 1.0));
            share = _3264[i].w;
        }
    }
    float3 night = float3(0.070000000298023223876953125, 0.0900000035762786865234375, 0.14000000059604644775390625) * share;
    float3 flash = flashLight(_1849);
    domeLight = mix(domeLight, fast::min(domeLight - flash, night) + flash, float3(dark));
    airLight = mix(airLight, fast::min(airLight, night), float3(dark));
    zenithLight = mix(zenithLight, fast::min(zenithLight, night), float3(dark));
    sunLight *= (1.0 - dark);
}

static inline __attribute__((always_inline))
bool submerged(constant Frame& _1849)
{
    return _1849.fogDistance < 0.0;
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
    bool _2421;
    if (!false)
    {
        bool _2413 = kind != 0;
        bool _2420;
        if (_2413)
        {
            _2420 = !(false && (kind == 0));
        }
        else
        {
            _2420 = _2413;
        }
        _2421 = _2420;
    }
    else
    {
        _2421 = false;
    }
    return _2421;
}

static inline __attribute__((always_inline))
int tag(thread float4& tint)
{
    return (tint.w < 0.17450980842113494873046875) ? 44 : 45;
}

static inline __attribute__((always_inline))
bool tagged(thread const int& value, thread float4& tint)
{
    int param = value;
    bool _23614 = !drawnElsewhere(param);
    bool _23620;
    if (_23614)
    {
        _23620 = tag(tint) == value;
    }
    else
    {
        _23620 = _23614;
    }
    return _23620;
}

static inline __attribute__((always_inline))
float3 embers(thread const float& toward, thread float3& emberLight)
{
    return emberLight * (float3(0.89999997615814208984375 * powr(toward, 3.0)) + (float3(1.0, 1.4500000476837158203125, 0.800000011920928955078125) * (1.5 * powr(toward, 14.0))));
}

static inline __attribute__((always_inline))
float3 flashGlow(thread const float3& ray, constant Frame& _1849)
{
    if (_1849.storm.z <= 0.0)
    {
        return float3(0.0);
    }
    float3 strike = fast::normalize(float3(_1849.storm.x - _1849.eye[0u], 420.0, _1849.storm.y - _1849.eye[2u]));
    float toward = fast::max(dot(ray, strike), 0.0);
    return flashLight(_1849) * ((0.300000011920928955078125 + ((0.449999988079071044921875 * toward) * toward)) + (1.60000002384185791015625 * powr(toward, 14.0)));
}

static inline __attribute__((always_inline))
float3 airColor(thread const float3& ray, thread float4& weather, constant Frame& _1849, thread float& veil, thread float3& veilLight, thread float3& sunLight, thread float3& airLight, thread float3& emberLight)
{
    if (submerged(_1849))
    {
        float sky = smoothstep(-0.75, 0.949999988079071044921875, ray.y);
        float light = mix(0.0949999988079071044921875, 1.0, daylight(_1849)) * (1.0 - (0.36000001430511474609375 * weather.y));
        float depth = fast::max(0.0, (-_1849.eye[1u]) - 3.0);
        return (mix(float3(0.008000000379979610443115234375, 0.06800000369548797607421875, 0.10999999940395355224609375), float3(0.032999999821186065673828125, 0.319999992847442626953125, 0.3499999940395355224609375), float3(sky)) * light) * exp((-0.078000001609325408935546875) * depth);
    }
    float toward = fast::max(dot(ray, _1849.skySun.xyz), 0.0);
    float glow = (0.054999999701976776123046875 * powr(toward, 5.0)) + (0.12999999523162841796875 * powr(toward, 40.0));
    float param = toward;
    float3 low = ((sunLight * glow) * daylight(_1849)) + embers(param, emberLight);
    float3 param_1 = ray;
    return mix(airLight + low, veilLight, float3(veil)) + flashGlow(param_1, _1849);
}

static inline __attribute__((always_inline))
float tiled(thread const float3& axis, thread const float3& start, thread const float3& delta)
{
    float3 grid = start / float3(128.0);
    float3 local = delta + (fract(grid) * 128.0);
    return dot(local, axis) + fract(dot(floor(grid), fract(axis * 128.0)));
}

static inline __attribute__((always_inline))
float2 pattern(thread const Face& face, thread const float& scale, constant Frame& _1849, thread float3& offset)
{
    float3 param = face.side * scale;
    float3 param_1 = float3(_1849.origin);
    float3 param_2 = offset;
    float3 param_3 = face.up * scale;
    float3 param_4 = float3(_1849.origin);
    float3 param_5 = offset;
    return float2(tiled(param, param_1, param_2), tiled(param_3, param_4, param_5));
}

static inline __attribute__((always_inline))
float2 ground(thread const float& scale, constant Frame& _1849, thread float3& offset)
{
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = scale;
    return pattern(param, param_1, _1849, offset);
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
    float3 _23390 = float3(at, view.w - 1.0);
    return stampMap.sample(stampMapSmplr, _23390.xy, uint(rint(_23390.z)), level(0.0)) * (1.0 - smoothstep(0.439999997615814208984375, 0.4900000095367431640625, fast::max(border.x, border.y)));
}

static inline __attribute__((always_inline))
float4 rippleAt(thread const float2& place, thread const float& pixel, thread float4& weather, constant Frame& _1849, texture2d_array<float> stampMap, sampler stampMapSmplr)
{
    float4 param = weather;
    float wind = seaState(param).y;
    float4 param_1 = _1849.wakes;
    float2 param_2 = place;
    float4 water = stampAt(param_1, param_2, stampMap, stampMapSmplr) * (1.0 - smoothstep(0.07999999821186065673828125, 0.3499999940395355224609375, pixel));
    float4 _23444 = water;
    float4 _23449 = water;
    float2 _23452 = _23449.xy / float2(1.0 + (1.60000002384185791015625 * length(_23444.xy)));
    water.x = _23452.x;
    water.y = _23452.y;
    return float4(water.xy * (1.0 - (0.89999997615814208984375 * smoothstep(0.3499999940395355224609375, 0.949999988079071044921875, wind))), 0.0, water.w);
}

static inline __attribute__((always_inline))
float curtainDensity(constant Frame& _1849)
{
    return mix(0.001550000044517219066619873046875, 0.0062000001780688762664794921875, cold(_1849));
}

static inline __attribute__((always_inline))
float airDensity(thread const float4& sky, constant Frame& _1849)
{
    float _11103;
    if (_1849.fogDistance > 0.0)
    {
        _11103 = _1849.fogDistance;
    }
    else
    {
        _11103 = 3140.0;
    }
    float reach = _11103;
    float damp = 1.9999999494757503271102905273438e-05 + ((0.00018000000272877514362335205078125 * sky.x) * sky.x);
    return ((((0.0003600000054575502872467041015625 * (3140.0 / reach)) + damp) * (1.0 + (0.699999988079071044921875 * _1849.duskGlow.w))) + (curtainDensity(_1849) * sky.y)) + (((0.02099999971687793731689453125 * sky.z) * sky.z) * sky.z);
}

static inline __attribute__((always_inline))
float2 crossedFronts(thread const float3& ray, thread const float& reach, constant Frame& _1849)
{
    float2 sum = float2(0.0);
    float level0 = fast::max(length(ray.xz), 0.001000000047497451305389404296875);
    float2 ahead = ray.xz / float2(level0);
    float2 roof = float2(1290.0 / (fast::max(ray.y, 0.0) + 0.100000001490116119384765625), 1000000.0);
    float2 floors = float2(0.0);
    if (ray.y > 0.0)
    {
        roof.y = (fast::max(150.0 - _1849.eye[1u], 0.0) / ray.y) * level0;
    }
    else
    {
        floors.y = (fast::max(_1849.eye[1u] - 150.0, 0.0) / fast::max(-ray.y, 9.9999997473787516355514526367188e-05)) * level0;
    }
    float2 last = fast::min(roof, float2(reach * level0));
    for (int i = 0; i < _1849.frontCount; i++)
    {
        float4 spot = _1849.front[3 * i];
        float2 from = (float2(_1849.eye[0], _1849.eye[2]) - spot.xy) / float2(spot.z);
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
        float2 share = _1849.front[(3 * i) + 2].yz;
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
float3 rainbowLight(thread const float3& ray, thread const float& rain, constant Frame& _1849)
{
    if (_1849.rainbow <= 0.0)
    {
        return float3(0.0);
    }
    float away = degrees(acos(fast::clamp(-dot(ray, _1849.skySun.xyz), -1.0, 1.0)));
    if (away > 57.0)
    {
        return float3(0.0);
    }
    float param = (away - 40.59999847412109375) / 1.7999999523162841796875;
    float3 first = bowColors(param) + float3(0.1599999964237213134765625 * (1.0 - smoothstep(39.0, 42.0, away)));
    float param_1 = (53.40000152587890625 - away) / 3.0;
    float3 second = bowColors(param_1) * smoothstep(1.2000000476837158203125, 3.599999904632568359375, rain);
    float param_2 = fast::max(_1849.skySun.y, 0.0);
    return (throughAir(param_2, _1849) * (0.100000001490116119384765625 * _1849.rainbow)) * (first + (second * 0.2599999904632568359375));
}

static inline __attribute__((always_inline))
float veilAlong(thread const float3& ray, thread const float& distanceToEye, constant Frame& _1849, thread float& veil, thread float3& veilLight)
{
    if (_1849.frontCount == 0)
    {
        return 0.0;
    }
    float3 param = ray;
    float param_1 = distanceToEye;
    float2 thick = crossedFronts(param, param_1, _1849) * mix(float2(0.00340000004507601261138916015625, 0.006000000052154064178466796875), float2(curtainDensity(_1849), 0.02099999971687793731689453125), _1849.weatherHere.yz);
    float sum = thick.x + thick.y;
    if (sum < 9.9999997473787516355514526367188e-05)
    {
        return 0.0;
    }
    veilLight = (greyColor(_1849) * ((mix(mix(0.4600000083446502685546875, 0.75, _1849.weatherHere.y), 1.0, cold(_1849)) * thick.x) + (mix(1.4500000476837158203125, 1.10000002384185791015625, _1849.weatherHere.z) * thick.y))) / float3(sum);
    float3 param_2 = ray;
    float param_3 = thick.x;
    veilLight += ((rainbowLight(param_2, param_3, _1849) * thick.x) / float3(sum));
    veil = 1.0 - exp(-sum);
    return sum;
}

static inline __attribute__((always_inline))
float3 hazeAt(thread const float& distanceToEye, constant Frame& _1849, thread float& veil, thread float3& veilLight, thread float3& position)
{
    if (submerged(_1849))
    {
        float d = distanceToEye / (-_1849.fogDistance);
        float3 transmission = exp(float3(-3.900000095367431640625, -1.5, -1.17999994754791259765625) * d);
        return float3(1.0) - (transmission * (1.0 - smoothstep(0.37999999523162841796875, 1.0, d)));
    }
    float fog = _1849.baseWeather.z;
    float _11255;
    if (_1849.fogDistance > 0.0)
    {
        _11255 = _1849.fogDistance;
    }
    else
    {
        _11255 = 3140.0;
    }
    float reach = _11255;
    float4 param = _1849.baseWeather;
    float density = airDensity(param, _1849);
    float2 ends = fast::max(float2(position.y, _1849.eye[1u]), float2(0.0));
    float2 low = exp(ends * (-0.006000000052154064178466796875));
    float layer = ((low.x + low.y) + (4.0 * sqrt(low.x * low.y))) / 6.0;
    density *= mix(1.0, fast::max(0.4199999868869781494140625, layer), fog);
    float3 scatter = mix(float3(0.7200000286102294921875, 1.0, 1.41999995708465576171875), float3(1.0), float3(fast::clamp(fog + _1849.baseWeather.y, 0.0, 1.0)));
    float way = fast::max(0.0, distanceToEye - 3.0);
    float3 param_1 = fast::normalize(position - float3(_1849.eye));
    float param_2 = way;
    float _11322 = veilAlong(param_1, param_2, _1849, veil, veilLight);
    float curtain = _11322;
    veil = fast::max(veil, curtain / ((curtain + (way * density)) + 9.9999997473787516355514526367188e-05));
    float3 fade = float3(1.0) - exp((scatter * ((-way) * density)) - float3(curtain));
    return mix(fade, float3(1.0), float3(smoothstep(0.4600000083446502685546875 * reach, reach, distanceToEye)));
}

static inline __attribute__((always_inline))
float3 underside(thread const float3& ray, thread const float& dist, thread float4& weather, constant Frame& _1849, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& emberLight, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, texture2d_array<float> stampMap, sampler stampMapSmplr)
{
    float3 param = ray;
    float3 deep = airColor(param, weather, _1849, veil, veilLight, sunLight, airLight, emberLight);
    float param_1 = 0.0570000000298023223876953125;
    float2 a = noiseMap.sample(noiseMapSmplr, (ground(param_1, _1849, offset) + (float2(0.01899999938905239105224609375, 0.006000000052154064178466796875) * _1849.time))).xw;
    float param_2 = 0.12399999797344207763671875;
    float2 b = noiseMap.sample(noiseMapSmplr, (ground(param_2, _1849, offset) + (float2(-0.0130000002682209014892578125, -0.017999999225139617919921875) * _1849.time))).wx;
    float2 param_3 = position.xz;
    float param_4 = length(fwidth(position.xz));
    float2 rings = rippleAt(param_3, param_4, weather, _1849, stampMap, stampMapSmplr).xy;
    float3 ripple = fast::normalize((ray + (float3(a.x - b.x, 0.0, a.y - b.y) * 0.300000011920928955078125)) + (float3(rings.x, 0.0, rings.y) * 0.5));
    float cone = smoothstep(0.569999992847442626953125, 0.730000019073486328125, ripple.y);
    float flash = powr(fast::max(0.0, dot(ripple, fast::normalize(_1849.skySun.xyz + float3(0.0, 0.540000021457672119140625, 0.0)))), 38.0);
    float3 light = (domeLight * (0.7400000095367431640625 + (0.36000001430511474609375 * b.y))) + ((sunLight * flash) * daylight(_1849));
    float3 ceiling = mix(deep * (0.730000019073486328125 + (0.800000011920928955078125 * a.x)), float3(0.430000007152557373046875, 0.87000000476837158203125, 0.959999978542327880859375) * light, float3(cone));
    float param_5 = dist * 0.7200000286102294921875;
    float3 _25247 = hazeAt(param_5, _1849, veil, veilLight, position);
    return mix(ceiling, deep, _25247);
}

static inline __attribute__((always_inline))
float3 display(thread const float3& light)
{
    float3 x = light * 1.08000004291534423828125;
    float peak = fast::max(fast::max(x.x, x.y), fast::max(x.z, 9.9999997473787516355514526367188e-05));
    return sqrt(mix(x * ((1.0 - exp(-peak)) / peak), float3(1.0) - exp(-x), float3(0.4000000059604644775390625)));
}

static inline __attribute__((always_inline))
float3 exposed(thread const float3& light, constant Frame& _1849)
{
    float3 _2702;
    if (_1849.linearTarget > 0.0)
    {
        _2702 = light;
    }
    else
    {
        float3 param = light;
        _2702 = display(param);
    }
    return _2702;
}

static inline __attribute__((always_inline))
float2 cloudDrift(thread const float2& from, thread const float& moment)
{
    return (from * 0.00120000005699694156646728515625) + (float2(0.01200000010430812835693359375, 0.0040000001899898052215576171875) * moment);
}

static inline __attribute__((always_inline))
float3 beforeDrift(thread const float3& ray, thread const float4& view, constant Frame& _1849)
{
    float2 param = float2(_1849.eye[0], _1849.eye[2]);
    float param_1 = _1849.time;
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
    float2 _12081;
    if (level0 > 0.0)
    {
        _12081 = ray.xz / float2(level0);
    }
    else
    {
        _12081 = float2(0.0);
    }
    float2 way = _12081;
    return float2(0.5) + ((way * 0.5) * sqrt(1.0 - fast::clamp(ray.y, 0.0, 1.0)));
}

static inline __attribute__((always_inline))
float4 billows(thread const float3& ray, constant Frame& _1849, texture2d<float> billowOld, sampler billowOldSmplr, texture2d<float> billowNew, sampler billowNewSmplr)
{
    float3 param = ray;
    float4 param_1 = _1849.billowView[0];
    float3 param_2 = beforeDrift(param, param_1, _1849);
    float3 param_3 = ray;
    float4 param_4 = _1849.billowView[1];
    float3 param_5 = beforeDrift(param_3, param_4, _1849);
    return (billowOld.sample(billowOldSmplr, domePlace(param_2), level(0.0)) * _1849.billowView[0].w) + (billowNew.sample(billowNewSmplr, domePlace(param_5), level(0.0)) * _1849.billowView[1].w);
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
        bright *= (1.0 - (0.519999980926513671875 * (1.0 - smoothstep(0.449999988079071044921875 * _11694[i].z, 1.4500000476837158203125 * _11694[i].z, length(frayed - _11694[i].xy)))));
    }
    for (int i_1 = 0; i_1 < 4; i_1++)
    {
        light += exp((-length(p - _11741[i_1].xy)) / _11741[i_1].z);
    }
    float2 south = p - float2(-0.14000000059604644775390625, -0.680000007152557373046875);
    float angle = precise::atan2(south.y, south.x);
    float ray = 0.5 + (0.5 * sin((9.0 * angle) + (2.0 * sin(4.0 * angle))));
    light += ((0.449999988079071044921875 * ray) * exp((-2.2000000476837158203125) * length(south)));
    return (fast::max(bright, 0.4199999868869781494140625) + (0.319999992847442626953125 * light)) + (0.36000001430511474609375 * (rough.w - 0.5));
}

static inline __attribute__((always_inline))
float4 moonDisc(thread const float3& ray, constant Frame& _1849, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    if (dot(ray, _1849.moon.xyz) < 0.999599993228912353515625)
    {
        return float4(0.0);
    }
    float3 side = fast::normalize(cross(_1849.moon.xyz, float3(-0.4000000059604644775390625, 0.60000002384185791015625, -0.6928203105926513671875)));
    float3 up = cross(side, _1849.moon.xyz);
    float2 p = float2(dot(ray, side), dot(ray, up)) / float2(0.02150000073015689849853515625);
    float square = dot(p, p);
    if (square >= 1.0)
    {
        return float4(0.0);
    }
    float4 rough = noiseMap.sample(noiseMapSmplr, ((p * 0.20999999344348907470703125) + float2(0.37000000476837158203125)), level(0.0));
    float4 dents = noiseMap.sample(noiseMapSmplr, ((p * 0.3300000131130218505859375) + float2(0.10999999940395355224609375)), level(0.0));
    float2 slope = p + ((dents.xw - float2(0.5)) * 0.2199999988079071044921875);
    float3 normal = fast::normalize(((side * slope.x) + (up * slope.y)) - (_1849.moon.xyz * sqrt(1.0 - square)));
    float lit = smoothstep(-0.02999999932944774627685546875, 0.300000011920928955078125, dot(normal, fast::normalize(_1849.skySun.xyz)));
    float2 param = p;
    float4 param_1 = rough;
    float3 light = (((float3(0.980000019073486328125, 1.0, 1.0) * lit) * mix(1.0, 0.4000000059604644775390625, daylight(_1849))) + float3(0.006000000052154064178466796875, 0.0089999996125698089599609375, 0.014999999664723873138427734375)) * moonGround(param, param_1);
    float cover = 1.0 - smoothstep(0.89999997615814208984375, 1.0, sqrt(square));
    return float4(light, 1.0) * cover;
}

static inline __attribute__((always_inline))
float3 celestial(thread const float3& ray, constant Frame& _1849)
{
    float3 noon = fast::normalize(_1849.skySun.xyz - (float3(-0.4000000059604644775390625, 0.60000002384185791015625, -0.6928203105926513671875) * dot(_1849.skySun.xyz, float3(-0.4000000059604644775390625, 0.60000002384185791015625, -0.6928203105926513671875))));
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
    float _11513;
    if (size.x > fast::max(size.y, size.z))
    {
        _11513 = 0.0;
    }
    else
    {
        _11513 = (size.y > size.z) ? 1.0 : 2.0;
    }
    float face = _11513;
    float3 _11527;
    if (face == 0.0)
    {
        _11527 = c.yzx;
    }
    else
    {
        float3 _11535;
        if (face == 1.0)
        {
            _11535 = c.zxy;
        }
        else
        {
            _11535 = c;
        }
        _11527 = _11535;
    }
    float3 q = _11527;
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
float3 milkyWay(thread const float3& c, constant Frame& _1849, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float aside = dot(c, float3(0.300000011920928955078125, 0.865999996662139892578125, 0.4000000059604644775390625));
    float ahead = dot(c, float3(-0.800000011920928955078125, 0.0, 0.60000002384185791015625));
    bool _11395 = _1849.milky <= 0.0;
    bool _11402;
    if (!_11395)
    {
        _11402 = abs(aside) > 0.550000011920928955078125;
    }
    else
    {
        _11402 = _11395;
    }
    if (_11402)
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
    return mix(float3(0.0130000002682209014892578125, 0.017999999225139617919921875, 0.02999999932944774627685546875), float3(0.02999999932944774627685546875, 0.0309999994933605194091796875, 0.03599999845027923583984375), float3(knots)) * (_1849.milky * glow);
}

static inline __attribute__((always_inline))
float3 nightSky(thread const float3& ray, thread const float& sharp, constant Frame& _1849, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float3 param = ray;
    float4 disc = moonDisc(param, _1849, noiseMap, noiseMapSmplr) * sharp;
    float dark = 1.0 - (2.0 * daylight(_1849));
    if (dark <= 0.0)
    {
        return disc.xyz;
    }
    float3 param_1 = ray;
    float3 c = celestial(param_1, _1849);
    float3 param_2 = c;
    float3 param_3 = c;
    return disc.xyz + ((stars(param_2) + milkyWay(param_3, _1849, noiseMap, noiseMapSmplr)) * (((1.0 - disc.w) * dark) * smoothstep(0.02999999932944774627685546875, 0.300000011920928955078125, ray.y)));
}

static inline __attribute__((always_inline))
float3 lateSky(thread const float3& ray, constant Frame& _1849, thread float3& lateLight)
{
    float west = 0.5 + (0.5 * dot(fast::normalize(ray.xz + float2(9.9999997473787516355514526367188e-05)), fast::normalize(_1849.skySun.xz + float2(9.9999997473787516355514526367188e-05))));
    float east = 1.0 - west;
    float belt = ((ray.y - 0.10999999940395355224609375) - (0.89999997615814208984375 * fast::max(-_1849.skySun.y, 0.0))) / 0.07500000298023223876953125;
    float purple = (ray.y - 0.2700000107288360595703125) / 0.189999997615814208984375;
    return lateLight * ((((0.60000002384185791015625 * east) * east) * exp((-belt) * belt)) + ((((0.75 * west) * west) * west) * exp((-purple) * purple)));
}

static inline __attribute__((always_inline))
float wispAt(thread const float2& p, constant Frame& _1849, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float field = noiseMap.sample(noiseMapSmplr, ((p * 0.032999999821186065673828125) + float2(0.2700000107288360595703125)), level(0.0)).x;
    float2 along = float2((0.86000001430511474609375 * p.x) + (0.5099999904632568359375 * p.y), (0.86000001430511474609375 * p.y) - (0.5099999904632568359375 * p.x)) + float2(0.89999997615814208984375 * (field - 0.5));
    float streaks = (0.62000000476837158203125 * noiseMap.sample(noiseMapSmplr, (along * float2(0.0350000001490116119384765625, 0.20999999344348907470703125)), level(0.0)).w) + (0.37999999523162841796875 * noiseMap.sample(noiseMapSmplr, ((along * float2(0.10999999940395355224609375, 0.829999983310699462890625)) + float2(0.4000000059604644775390625)), level(0.0)).w);
    float flakes = ((0.7200000286102294921875 * noiseMap.sample(noiseMapSmplr, (along * float2(0.300000011920928955078125, 0.439999997615814208984375)), level(0.0)).w) + (0.36000001430511474609375 * noiseMap.sample(noiseMapSmplr, ((along * float2(0.660000026226043701171875, 0.920000016689300537109375)) + float2(0.699999988079071044921875)), level(1.0)).w)) - 0.0199999995529651641845703125;
    return mix(streaks, flakes, _1849.ripples) + (0.550000011920928955078125 * (field - 0.5));
}

static inline __attribute__((always_inline))
float3 cloudDome(constant Frame& _1849, thread float3& domeLight)
{
    return domeLight * (1.0 - (0.660000026226043701171875 * (nightfall(_1849) - moonlight(_1849))));
}

static inline __attribute__((always_inline))
float3 behindWisps(thread const float3& sky, thread const float3& ray, thread const float& toward, constant Frame& _1849, thread float3& domeLight, thread float3& lateLight, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float edge = mix(0.7400000095367431640625, 0.36000001430511474609375, _1849.afterglow.w);
    float soft = mix(0.300000011920928955078125, 0.4000000059604644775390625, _1849.ripples);
    float2 param = float2(_1849.eye[0], _1849.eye[2]);
    float param_1 = _1849.time;
    float2 param_2 = (ray.xz / float2(ray.y + 0.070000000298023223876953125)) + (cloudDrift(param, param_1) * 0.300000011920928955078125);
    float cover = smoothstep(edge, edge + soft, wispAt(param_2, _1849, noiseMap, noiseMapSmplr));
    cover *= (0.800000011920928955078125 * smoothstep(0.0199999995529651641845703125, 0.1599999964237213134765625, ray.y));
    float above = fast::max(_1849.skySun.y + 0.070000000298023223876953125, 0.0);
    float param_3 = above;
    float3 direct = (throughAir(param_3, _1849) * smoothstep(0.0, 0.100000001490116119384765625, above)) * (0.23999999463558197021484375 + (0.5 * powr(toward, 8.0)));
    float3 light = (direct + (cloudDome(_1849, domeLight) * 0.75)) + (lateLight * (0.89999997615814208984375 + ((0.89999997615814208984375 * toward) * toward)));
    return mix(sky, light, float3(cover));
}

static inline __attribute__((always_inline))
float2 cloudsAlong(thread const float3& ray, thread const float2& from, constant Frame& _1849)
{
    float2 param = from;
    float param_1 = _1849.time;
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
    float _3398 = cloudBody(param, param_1, param_2, noiseMap, noiseMapSmplr);
    float2 drift = param_2;
    float body = _3398;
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
float3 bolt(thread const float3& ray, constant Frame& _1849)
{
    float seed = floor(_1849.storm.x) + (0.37000000476837158203125 * floor(_1849.storm.y));
    float2 way = _1849.storm.xy - float2(_1849.eye[0], _1849.eye[2]);
    float far = length(way);
    float ahead = dot(ray.xz, way) / far;
    bool _12461 = (far < 300.0) || (ahead < 0.0500000007450580596923828125);
    bool _12470;
    if (!_12461)
    {
        float2 param = float2(seed, 3.0);
        _12470 = grain(param) > 0.5;
    }
    else
    {
        _12470 = _12461;
    }
    if (_12470)
    {
        return float3(0.0);
    }
    float2 place = ((float2(dot(ray.xz, float2(-way.y, way.x)) / far, ray.y) * far) / float2(ahead)) + float2(0.0, _1849.eye[1u]);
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
    float _12604;
    if (split > 0.0)
    {
        _12604 = (0.3499999940395355224609375 * shine.y) * smoothstep(0.550000011920928955078125, 0.300000011920928955078125, split);
    }
    else
    {
        _12604 = 0.0;
    }
    float light = shine.x + _12604;
    return ((float3(5.0, 5.599999904632568359375, 7.5) * light) * sqrt(_1849.storm.z)) * exp((-far) / 2600.0);
}

static inline __attribute__((always_inline))
float3 flashSky(thread const float3& ray, constant Frame& _1849, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float3 param = ray;
    float2 param_1 = float2(_1849.eye[0], _1849.eye[2]);
    float2 param_2 = cloudsAlong(param, param_1, _1849);
    float folds = cloudAt(param_2, noiseMap, noiseMapSmplr);
    float3 param_3 = ray;
    float3 param_4 = ray;
    return (flashGlow(param_3, _1849) * (0.3499999940395355224609375 + (1.2999999523162841796875 * folds))) + bolt(param_4, _1849);
}

static inline __attribute__((always_inline))
float3 skyBehind(thread const float3& ray, thread float4& cloud, thread const float3& air, thread float4& weather, constant Frame& _1849, thread float& veil, thread float3& veilLight, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& lateLight, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float3 param = ray;
    float param_1 = 1000000.0;
    float _12658 = veilAlong(param, param_1, _1849, veil, veilLight);
    bool curtain = _12658 > 0.0;
    float _12662;
    if (curtain)
    {
        _12662 = (1.0 - veil) * (1.0 - veil);
    }
    else
    {
        _12662 = 1.0;
    }
    float sharp = _12662;
    float day = daylight(_1849);
    float toward = fast::max(dot(ray, _1849.skySun.xyz), 0.0);
    float lunar = fast::max(dot(ray, _1849.moon.xyz), 0.0);
    float3 sky = mix(air, zenithLight, float3(1.0 - exp((-4.0) * ray.y)));
    sky += (((_1849.duskGlow.xyz * dusk(weather, _1849)) * powr(toward, 3.0)) * exp((-4.5) * ray.y));
    float3 param_2 = ray;
    float param_3 = sharp;
    sky += (nightSky(param_2, param_3, _1849, noiseMap, noiseMapSmplr) * (1.0 - closedSky(weather)));
    float3 param_4 = ray;
    sky += lateSky(param_4, _1849, lateLight);
    sky += (((sunLight * day) * (1.0 + (1.5 * _1849.duskGlow.w))) * ((0.0500000007450580596923828125 * powr(toward, 24.0)) + (0.4199999868869781494140625 * powr(toward, 420.0))));
    sky += ((((sunLight * sharp) * day) * 14.0) * smoothstep(0.999859988689422607421875, 0.999949991703033447265625, toward));
    sky += ((float3(0.0309999994933605194091796875, 0.03599999845027923583984375, 0.0430000014603137969970703125) * moonlight(_1849)) * powr(lunar, 90.0));
    if (_1849.afterglow.w > 0.0)
    {
        float3 param_5 = sky;
        float3 param_6 = ray;
        float param_7 = toward;
        sky = behindWisps(param_5, param_6, param_7, _1849, domeLight, lateLight, noiseMap, noiseMapSmplr);
    }
    cloud *= smoothstep(0.004999999888241291046142578125, 0.10999999940395355224609375, ray.y);
    sky = (sky * (1.0 - cloud.w)) + cloud.xyz;
    sky = mix(sky, air, float3(fast::max(_1849.baseWeather.z * 0.85000002384185791015625, exp((-32.0) * ray.y))));
    if (curtain)
    {
        sky = mix(sky, veilLight, float3(veil));
    }
    float3 _12819;
    if (_1849.storm.z > 0.0)
    {
        float3 param_8 = ray;
        _12819 = sky + flashSky(param_8, _1849, noiseMap, noiseMapSmplr);
    }
    else
    {
        _12819 = sky;
    }
    return _12819;
}

static inline __attribute__((always_inline))
float cloudEdge(thread float4& weather)
{
    return mix(0.555000007152557373046875, 0.300000011920928955078125, weather.x);
}

static inline __attribute__((always_inline))
float3 overcastLight(thread const float& density, thread float4& weather, constant Frame& _1849, thread float3& coverLight)
{
    return (coverLight * (0.800000011920928955078125 + (1.0499999523162841796875 * (density - 0.449999988079071044921875)))) * ((1.0 - (0.180000007152557373046875 * weather.y)) - (0.3400000035762786865234375 * fast::max(weather.y - _1849.weatherHere.y, 0.0)));
}

static inline __attribute__((always_inline))
float4 cloudColor(thread const float3& ray, thread const float& toward, thread float4& weather, constant Frame& _1849, thread float3& sunLight, thread float3& domeLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float3 param = ray;
    float2 param_1 = float2(_1849.eye[0], _1849.eye[2]);
    float2 p = cloudsAlong(param, param_1, _1849);
    float2 param_2 = p;
    float density = cloudAt(param_2, noiseMap, noiseMapSmplr);
    float threshold = cloudEdge(weather);
    float cover = smoothstep(threshold - 0.00999999977648258209228515625, threshold + 0.12999999523162841796875, density);
    cover = mix(cover, 1.0, closedSky(weather));
    float2 lit = fast::normalize(_1849.skySun.xz + float2(9.9999997473787516355514526367188e-05)) * 0.3400000035762786865234375;
    float2 param_3 = p + lit;
    float shade = 1.0 - exp((-1.5) * fast::max(((cloudAt(param_3, noiseMap, noiseMapSmplr) - threshold) * 5.19999980926513671875) + (0.449999988079071044921875 * cover), 0.0));
    float rim = powr(toward, 9.0) * (1.0 - cover);
    float3 body = (cloudDome(_1849, domeLight) * mix(1.0499999523162841796875, 0.519999980926513671875, shade)) + (airLight * 0.300000011920928955078125);
    float3 direct = sunLight * ((0.4000000059604644775390625 * (1.0 - (0.819999992847442626953125 * shade))) + (1.10000002384185791015625 * rim));
    direct += ((lateLight * (0.60000002384185791015625 + ((1.2000000476837158203125 * toward) * toward))) * (1.0 - (0.60000002384185791015625 * shade)));
    body = (body + direct) * mix(0.550000011920928955078125, 1.0, daylight(_1849));
    float param_4 = density;
    return float4(mix(body, overcastLight(param_4, weather, _1849, coverLight), float3(closedSky(weather))), cover);
}

static inline __attribute__((always_inline))
float3 cloudySky(thread const float3& ray, thread const float3& air, thread float4& weather, constant Frame& _1849, thread float& veil, thread float3& veilLight, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, texture2d<float> noiseMap, sampler noiseMapSmplr, texture2d<float> billowOld, sampler billowOldSmplr, texture2d<float> billowNew, sampler billowNewSmplr)
{
    if ((_1849.billowView[0].w + _1849.billowView[1].w) > 0.0)
    {
        float3 param = ray;
        float3 param_1 = ray;
        float4 param_2 = billows(param, _1849, billowOld, billowOldSmplr, billowNew, billowNewSmplr);
        float3 param_3 = air;
        float3 _12848 = skyBehind(param_1, param_2, param_3, weather, _1849, veil, veilLight, sunLight, domeLight, zenithLight, lateLight, noiseMap, noiseMapSmplr);
        return _12848;
    }
    float3 param_4 = ray;
    float param_5 = fast::max(dot(ray, _1849.skySun.xyz), 0.0);
    float4 cloud = cloudColor(param_4, param_5, weather, _1849, sunLight, domeLight, coverLight, airLight, lateLight, noiseMap, noiseMapSmplr);
    float3 param_6 = ray;
    float4 param_7 = float4(cloud.xyz * cloud.w, cloud.w);
    float3 param_8 = air;
    float3 _12877 = skyBehind(param_6, param_7, param_8, weather, _1849, veil, veilLight, sunLight, domeLight, zenithLight, lateLight, noiseMap, noiseMapSmplr);
    return _12877;
}

static inline __attribute__((always_inline))
float2 cloudsAbove(thread const float3& ray, thread const float2& from, constant Frame& _1849, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float3 param = ray;
    float2 param_1 = from;
    float2 p = cloudsAlong(param, param_1, _1849);
    float2 frayed = ((noiseMap.sample(noiseMapSmplr, (p * 0.070000000298023223876953125), level(3.0)).xw - float2(0.5)) * 1500.0) + ((noiseMap.sample(noiseMapSmplr, (p * 0.189999997615814208984375), level(3.0)).wx - float2(0.5)) * 900.0);
    return (from + (ray.xz * (1290.0 / (ray.y + 0.100000001490116119384765625)))) + frayed;
}

static inline __attribute__((always_inline))
float3 skyColor(thread const float3& ray, thread float4& weather, constant Frame& _1849, thread float& thunder, thread float& veil, thread float3& veilLight, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, thread float3& emberLight, texture2d<float> noiseMap, sampler noiseMapSmplr, texture2d<float> billowOld, sampler billowOldSmplr, texture2d<float> billowNew, sampler billowNewSmplr)
{
    veil = 0.0;
    float3 param = ray;
    float3 air = airColor(param, weather, _1849, veil, veilLight, sunLight, airLight, emberLight);
    if (ray.y <= 0.0)
    {
        float3 param_1 = ray;
        float param_2 = 1000000.0;
        float _12892 = veilAlong(param_1, param_2, _1849, veil, veilLight);
        float3 _12894;
        if (_12892 > 0.0)
        {
            float3 param_3 = ray;
            _12894 = airColor(param_3, weather, _1849, veil, veilLight, sunLight, airLight, emberLight);
        }
        else
        {
            _12894 = air;
        }
        return _12894;
    }
    if (_1849.frontCount == 0)
    {
        float3 param_4 = ray;
        float3 param_5 = air;
        float3 _12913 = cloudySky(param_4, param_5, weather, _1849, veil, veilLight, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, noiseMap, noiseMapSmplr, billowOld, billowOldSmplr, billowNew, billowNewSmplr);
        return _12913;
    }
    float4 local = weather;
    float loud = thunder;
    float3 key = sunLight;
    float3 dome = domeLight;
    float3 zenith = zenithLight;
    float3 cover = coverLight;
    float3 param_6 = ray;
    float2 param_7 = float2(_1849.eye[0], _1849.eye[2]);
    float2 param_8 = cloudsAbove(param_6, param_7, _1849, noiseMap, noiseMapSmplr);
    setDaylight(param_8, weather, _1849, thunder, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight);
    float3 param_9 = ray;
    float3 param_10 = air;
    float3 _12941 = cloudySky(param_9, param_10, weather, _1849, veil, veilLight, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, noiseMap, noiseMapSmplr, billowOld, billowOldSmplr, billowNew, billowNewSmplr);
    float3 sky = _12941;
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
    float _25692;
    if (kind == 1)
    {
        _25692 = (0.439999997615814208984375 * (1.0 - (p.x * p.x))) - abs(p.y);
    }
    else
    {
        float _25709;
        if (kind == 2)
        {
            _25709 = fast::min(0.800000011920928955078125 - abs(p.x), 0.579999983310699462890625 - abs(p.y));
        }
        else
        {
            _25709 = 1.0 - length(p);
        }
        _25692 = _25709;
    }
    float edge = _25692;
    float _25729;
    if (kind == 3)
    {
        _25729 = smoothstep(0.0, 0.800000011920928955078125, edge);
    }
    else
    {
        _25729 = fast::clamp((edge / fast::max(fwidth(edge), 0.001000000047497451305389404296875)) + 0.5, 0.0, 1.0);
    }
    return _25729;
}

static inline __attribute__((always_inline))
float4 inLayer(thread const int& i, thread const float3& n, constant Frame& _1849, thread float3& offset)
{
    if (_1849.cascade[i].w == 0.0)
    {
        return float4(0.0);
    }
    float3 q = (_1849.shadowMatrix[i] * float4(offset + ((n * _1849.cascade[i].x) * 1.5), 1.0)).xyz;
    q.z -= ((_1849.cascade[i].x * 0.699999988079071044921875) / _1849.cascade[i].z);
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
float2 softEdge(thread const spvUnsafeArray<float4, 3>& at, thread float4& weather, constant Frame& _1849, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr)
{
    float wide = _1849.penumbra * (1.0 + (1.5 * fast::max(weather.z, 0.5 * weather.x)));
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
            float2 look = _3852[j] * 8.0;
            float2 param = at[i].xy + (look * _1849.cascade[i].y);
            float2 _3876 = renderUV(param);
            float3 _3881 = float3(_3876, float(i));
            float depth = shadowDepth.sample(shadowDepthSmplr, _3881.xy, uint(rint(_3881.z)), level(0.0)).x;
            float away = (at[i].z - depth) * _1849.cascade[i].z;
            float counts = fast::clamp((((0.5 * wide) * away) / (length(look) * _1849.cascade[i].x)) - 1.0, 0.0, 1.0);
            found += counts;
            nearness += (counts / fast::max(away, 0.00999999977648258209228515625));
            bool _3918 = away > 0.0;
            bool _3929;
            if (_3918)
            {
                _3929 = (wide * away) < (8.0 * _1849.cascade[i].x);
            }
            else
            {
                _3929 = _3918;
            }
            if (_3929)
            {
                blocked++;
            }
        }
    }
    float2 _3940;
    if (found == 0.0)
    {
        _3940 = float2(0.0);
    }
    else
    {
        _3940 = float2((wide * found) / nearness, fast::min(2.0 * found, 1.0));
    }
    return _3940;
}

static inline __attribute__((always_inline))
float tent(thread float3& q, thread const float& layer, thread const float& texel, texture2d_array<float> shadowMap, sampler shadowMapSmplr)
{
    float2 param = q.xy;
    float2 _3539 = renderUV(param);
    q.x = _3539.x;
    q.y = _3539.y;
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
        float4 _3669 = float4(x.x, y[j], layer, q.z);
        float4 _3681 = float4(x.y, y[j], layer, q.z);
        float4 _3693 = float4(x.z, y[j], layer, q.z);
        float3 row = float3(spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _3669.xy, uint(rint(_3669.z)), _3669.w), spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _3681.xy, uint(rint(_3681.z)), _3681.w), spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _3693.xy, uint(rint(_3693.z)), _3693.w));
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
            int _3985 = spvSMod(j + white, 2);
            for (int i = _3985; i < side; i += 2)
            {
                float2 at = (((float2(float(i), float(j)) + float2(0.5)) / float2(float(side))) * 2.0) - float2(1.0);
                float2 weight = float2(1.0) - (at * at);
                float share = weight.x * weight.y;
                float2 param = q.xy + (at * ((0.5 * width) * texel));
                float2 _4033 = renderUV(param);
                float4 _4039 = float4(_4033, layer, q.z);
                sum += (share * spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _4039.xy, uint(rint(_4039.z)), _4039.w));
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
float cloudLight(thread float4& weather, constant Frame& _1849, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float open = 1.0 - smoothstep(0.550000011920928955078125, 1.0, weather.x);
    bool _3494 = (_1849.cloudShade * open) <= 0.0;
    bool _3501;
    if (!_3494)
    {
        _3501 = _1849.sun[1u] <= 0.0199999995529651641845703125;
    }
    else
    {
        _3501 = _3494;
    }
    if (_3501)
    {
        return 1.0;
    }
    float edge = cloudEdge(weather);
    float3 param = float3(_1849.sun);
    float2 param_1 = position.xz;
    float2 param_2 = cloudsAlong(param, param_1, _1849);
    float cover = smoothstep(edge - 0.0599999986588954925537109375, edge + 0.070000000298023223876953125, cloudAt(param_2, noiseMap, noiseMapSmplr));
    return 1.0 - (((_1849.cloudShade * open) * smoothstep(0.0199999995529651641845703125, 0.1500000059604644775390625, _1849.sun[1u])) * cover);
}

static inline __attribute__((always_inline))
float sunlight(thread const float3& n, thread float4& weather, constant Frame& _1849, thread float3& offset, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, texture2d_array<float> shadowMap, sampler shadowMapSmplr, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr)
{
    int param = 0;
    float3 param_1 = n;
    int param_2 = 1;
    float3 param_3 = n;
    int param_4 = 2;
    float3 param_5 = n;
    spvUnsafeArray<float4, 3> _4081 = spvUnsafeArray<float4, 3>({ inLayer(param, param_1, _1849, offset), inLayer(param_2, param_3, _1849, offset), inLayer(param_4, param_5, _1849, offset) });
    spvUnsafeArray<float4, 3> at = _4081;
    bool _4085 = _1849.penumbra > 0.0;
    bool _4092;
    if (_4085)
    {
        _4092 = weather.x < 0.9900000095367431640625;
    }
    else
    {
        _4092 = _4085;
    }
    bool _4101;
    if (_4092)
    {
        _4101 = dot(n, float3(_1849.sun)) > (-0.3499999940395355224609375);
    }
    else
    {
        _4101 = _4092;
    }
    float2 _4102;
    if (_4101)
    {
        spvUnsafeArray<float4, 3> param_6 = at;
        _4102 = softEdge(param_6, weather, _1849, shadowDepth, shadowDepthSmplr);
    }
    else
    {
        _4102 = float2(0.0);
    }
    float2 edge = _4102;
    float light = 0.0;
    float open = 1.0;
    float _4170;
    for (int i = 0; (i < 3) && (open > 0.0040000001899898052215576171875); i++)
    {
        float width = edge.x / fast::max(_1849.cascade[i].x, 9.9999997473787516355514526367188e-05);
        float share = open * at[i].w;
        bool _4138 = i < 2;
        bool _4146;
        if (_4138)
        {
            _4146 = at[i + 1].w > 0.0;
        }
        else
        {
            _4146 = _4138;
        }
        if (_4146)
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
            float param_9 = _1849.cascade[i].y;
            float _4185 = tent(param_7, param_8, param_9, shadowMap, shadowMapSmplr);
            _4170 = _4185;
        }
        else
        {
            _4170 = 0.0;
        }
        float hit = _4170;
        if (soft > 0.0)
        {
            float3 param_10 = at[i].xyz;
            float param_11 = float(i);
            float param_12 = _1849.cascade[i].y;
            float param_13 = fast::min(width, 16.0);
            hit = mix(hit, soften(param_10, param_11, param_12, param_13, shadowMap, shadowMapSmplr), soft);
        }
        light += (share * hit);
        open -= share;
    }
    return (light + open) * cloudLight(weather, _1849, position, noiseMap, noiseMapSmplr);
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
uint4 lampCell(thread const int3& cell, thread const int& level0, const device Cells& _21055)
{
    return _21055.lampCells[cell.x + (64 * (cell.z + (64 * (cell.y + (16 * level0)))))];
}

static inline __attribute__((always_inline))
uint4 lampsNearby(thread float3& position, const device Cells& _21055, const device Lamps& _21084)
{
    if (((device float*)&_21084.lampGrid[0])[3u] == 0.0)
    {
        return uint4(4294967295u);
    }
    for (int i = 0; i < 2; i++)
    {
        int3 cell = int3(floor((position - _21084.lampGrid[i].xyz) / float3(((device float*)&_21084.lampGrid[i])[3u])));
        bool _21118 = all(cell >= int3(0));
        bool _21125;
        if (_21118)
        {
            _21125 = all(cell < int3(64, 16, 64));
        }
        else
        {
            _21125 = _21118;
        }
        if (_21125)
        {
            int3 param = cell;
            int param_1 = i;
            return lampCell(param, param_1, _21055);
        }
    }
    return uint4(4294967295u);
}

static inline __attribute__((always_inline))
float4 throughWindows(constant Frame& _1849, thread float3& position, texture3d<float> windowVolume, sampler windowVolumeSmplr)
{
    float3 q = (position - _1849.skylight.xyz) / float3(144.0, 30.0, 144.0);
    float3 border = fast::clamp(float3(16.0, 7.0, 16.0) * fast::min(q, float3(1.0) - q), float3(0.0), float3(1.0));
    float _23086;
    if (q.y < 0.5)
    {
        _23086 = step(0.0, q.y);
    }
    else
    {
        _23086 = border.y;
    }
    float inside = fast::min(border.x, border.z) * _23086;
    float layer = fast::clamp(q.y * 20.0, 0.5, 19.5);
    float4 _23106;
    if (inside == 0.0)
    {
        _23106 = float4(0.0);
    }
    else
    {
        _23106 = windowVolume.sample(windowVolumeSmplr, float3(q.xz, layer / 44.0)) * inside;
    }
    return _23106;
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
LampRay daylightRay(constant Frame& _1849, thread float& sheltered, thread float3& sunLight, thread float3& domeLight, thread float3& position, texture3d<float> windowVolume, sampler windowVolumeSmplr)
{
    LampRay ray = LampRay{ float3(0.0, 1.0, 0.0), float3(0.0), float3(0.0) };
    bool _23288 = (_1849.windowDay * sheltered) == 0.0;
    bool _23295;
    if (!_23288)
    {
        _23295 = _1849.pass > 1;
    }
    else
    {
        _23295 = _23288;
    }
    if (_23295)
    {
        return ray;
    }
    float4 light = throughWindows(_1849, position, windowVolume, windowVolumeSmplr);
    float4 param = light;
    float day = daylightIn(param);
    if (day < 0.0005000000237487256526947021484375)
    {
        return ray;
    }
    float4 param_1 = light;
    float param_2 = day;
    ray.direction = fromWindow(param_1, param_2);
    float straight = fast::max(dot(ray.direction.xz, float2(_1849.sun[0], _1849.sun[2])), 0.0);
    float3 view = domeLight + (sunLight * ((0.1599999964237213134765625 * fast::max(_1849.sun[1u], 0.0)) + (0.2199999988079071044921875 * straight)));
    ray.energy = view * ((1.2999999523162841796875 * sheltered) * day);
    return ray;
}

static inline __attribute__((always_inline))
LampRay windowRay(constant Frame& _1849, thread float3& position, texture3d<float> windowVolume, sampler windowVolumeSmplr)
{
    float night = _1849.windowGlow * (1.0 - smoothstep(-0.119999997317790985107421875, 0.100000001490116119384765625, _1849.skySun.y));
    LampRay ray = LampRay{ float3(0.0, 1.0, 0.0), float3(0.0), float3(0.0) };
    if (night == 0.0)
    {
        return ray;
    }
    float4 light = throughWindows(_1849, position, windowVolume, windowVolumeSmplr);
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
float3 neonLight(thread const float3& n, constant Frame& _1849, thread float3& position, texture3d<float> windowVolume, sampler windowVolumeSmplr)
{
    float night = _1849.neon * _1849.skySun.w;
    if (night == 0.0)
    {
        return float3(0.0);
    }
    float3 q = (((position + (n * 0.60000002384185791015625)) - _1849.skylight.xyz) - float3(0.0, 4.5, 0.0)) / float3(144.0, 18.0, 144.0);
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
    float _21202;
    if (fine)
    {
        _21202 = depth - 0.0030000000260770320892333984375;
    }
    else
    {
        _21202 = (depth * 0.9900000095367431640625) - 0.0199999995529651641845703125;
    }
    float param = _21202;
    float compare = lampDepth(param);
    return float4((q.xy * (0.5 / depth)) + float2(0.5), face, compare);
}

static inline __attribute__((always_inline))
float lampTap(thread const float2& tile, thread const float& texel, thread float4& p, thread const float2& delta, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float2 uv = fast::clamp(p.xy + delta, float2(0.500999987125396728515625 * texel), float2(1.0 - (0.500999987125396728515625 * texel)));
    float2 param = uv;
    float2 _21245 = renderUV(param);
    float2 _21248 = (tile + _21245) / float2(12.0);
    p.x = _21248.x;
    p.y = _21248.y;
    return spvDepthCast(lampShadow).sample_compare(lampShadowSmplr, p.xy, uint(rint(p.z)), p.w);
}

static inline __attribute__((always_inline))
float2 lampBand(thread const float2& tile, thread const float& texel, thread float4& p, thread const float2& delta, thread const float& other, thread const float& bound, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float2 param = tile;
    float param_1 = texel;
    float4 param_2 = p;
    float2 param_3 = delta;
    float _21268 = lampTap(param, param_1, param_2, param_3, lampShadow, lampShadowSmplr);
    float first = _21268;
    if (first == bound)
    {
        return float2(first);
    }
    p.w = other;
    float2 param_4 = tile;
    float param_5 = texel;
    float4 param_6 = p;
    float2 param_7 = delta;
    float _21288 = lampTap(param_4, param_5, param_6, param_7, lampShadow, lampShadowSmplr);
    return float2(first, _21288);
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
    float2 _21321;
    if (open < 1.0)
    {
        float2 param_2 = tile;
        float param_3 = texel;
        float4 param_4 = p;
        float2 param_5 = float2(0.0);
        float param_6 = other;
        float param_7 = fast::max(open, certain);
        float2 _21337 = lampBand(param_2, param_3, param_4, param_5, param_6, param_7, lampShadow, lampShadowSmplr);
        _21321 = _21337;
    }
    else
    {
        _21321 = float2(1.0);
    }
    float2 centre = _21321;
    bool _21342 = open == 0.0;
    bool _21348;
    if (_21342)
    {
        _21348 = centre.y == 1.0;
    }
    else
    {
        _21348 = _21342;
    }
    if (_21348)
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
    float2 _21387 = lampBand(param_8, param_9, param_10, param_11, param_12, param_13, lampShadow, lampShadowSmplr);
    float2 param_14 = tile;
    float param_15 = texel;
    float4 param_16 = p;
    float2 param_17 = -a;
    float param_18 = other;
    float param_19 = certain;
    float2 _21401 = lampBand(param_14, param_15, param_16, param_17, param_18, param_19, lampShadow, lampShadowSmplr);
    float2 param_20 = tile;
    float param_21 = texel;
    float4 param_22 = p;
    float2 param_23 = b;
    float param_24 = other;
    float param_25 = certain;
    float2 _21415 = lampBand(param_20, param_21, param_22, param_23, param_24, param_25, lampShadow, lampShadowSmplr);
    float2 param_26 = tile;
    float param_27 = texel;
    float4 param_28 = p;
    float2 param_29 = -b;
    float param_30 = other;
    float param_31 = certain;
    float2 _21430 = lampBand(param_26, param_27, param_28, param_29, param_30, param_31, lampShadow, lampShadowSmplr);
    float2 sum = ((_21387 + _21401) + _21415) + _21430;
    float2 result = ((sum + centre) * 0.20000000298023223876953125) - smoothstep(float2(0.0), float2(1.0), centre - float2(open));
    float t = smoothstep(base, base + 1.0, z);
    float _21459;
    if (certain > 0.0)
    {
        _21459 = 1.0 - t;
    }
    else
    {
        _21459 = t;
    }
    return mix(fast::max(0.0, result.x), fast::max(0.0, result.y), _21459);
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
    float _21501 = lampTap(param, param_1, param_2, param_3, lampShadow, lampShadowSmplr);
    float2 param_4 = tile;
    float param_5 = texel;
    float4 param_6 = p;
    float2 param_7 = -a;
    float _21511 = lampTap(param_4, param_5, param_6, param_7, lampShadow, lampShadowSmplr);
    float2 param_8 = tile;
    float param_9 = texel;
    float4 param_10 = p;
    float2 param_11 = b;
    float _21521 = lampTap(param_8, param_9, param_10, param_11, lampShadow, lampShadowSmplr);
    float2 param_12 = tile;
    float param_13 = texel;
    float4 param_14 = p;
    float2 param_15 = -b;
    float _21532 = lampTap(param_12, param_13, param_14, param_15, lampShadow, lampShadowSmplr);
    float sum = ((_21501 + _21511) + _21521) + _21532;
    return mix(open, 0.25 * sum, edge);
}

static inline __attribute__((always_inline))
float lampCube(thread const float3& ray, thread const float2& tile, thread const float& texel, thread const bool& fine, thread const float& tent_1, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float3 size = abs(ray);
    float3 q = ray;
    float face = 4.0;
    bool _21551 = size.x > size.y;
    bool _21559;
    if (_21551)
    {
        _21559 = size.x > size.z;
    }
    else
    {
        _21559 = _21551;
    }
    if (_21559)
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
    float4 _21590 = lampFace(param, param_1, param_2);
    float4 p = _21590;
    float2 param_3 = tile;
    float param_4 = texel;
    float4 param_5 = p;
    float2 param_6 = float2(0.0);
    float _21599 = lampTap(param_3, param_4, param_5, param_6, lampShadow, lampShadowSmplr);
    float open = _21599;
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
            float4 _21646 = lampFace(param_7, param_8, param_9);
            float2 param_10 = tile;
            float param_11 = texel;
            float4 param_12 = _21646;
            float2 param_13 = float2(0.0);
            float _21653 = lampTap(param_10, param_11, param_12, param_13, lampShadow, lampShadowSmplr);
            open += (w.x * _21653);
        }
        if (w.y > 0.0)
        {
            float3 param_14 = q.zxy;
            float param_15 = mod(face + 4.0, 6.0);
            bool param_16 = fine;
            float4 _21673 = lampFace(param_14, param_15, param_16);
            float2 param_17 = tile;
            float param_18 = texel;
            float4 param_19 = _21673;
            float2 param_20 = float2(0.0);
            float _21680 = lampTap(param_17, param_18, param_19, param_20, lampShadow, lampShadowSmplr);
            open += (w.y * _21680);
        }
        return fast::clamp(open / ((1.0 + w.x) + w.y), 0.0, 1.0);
    }
    float interior = smoothstep(depth * texel, (3.0 * depth) * texel, rim);
    float _21706;
    if (fine)
    {
        float2 param_21 = tile;
        float param_22 = texel;
        float4 param_23 = p;
        float param_24 = depth;
        float param_25 = open;
        float _21719 = lampFilter(param_21, param_22, param_23, param_24, param_25, lampShadow, lampShadowSmplr);
        _21706 = _21719;
    }
    else
    {
        float2 param_26 = tile;
        float param_27 = texel;
        float4 param_28 = p;
        float param_29 = open;
        float param_30 = tent_1;
        _21706 = lampTent(param_26, param_27, param_28, param_29, param_30, lampShadow, lampShadowSmplr);
    }
    return mix(open, _21706, interior);
}

static inline __attribute__((always_inline))
float lampOpen(thread const int& i, thread const float3& n, thread const float& d2, thread const LampView& view, constant Frame& _1849, thread float3& offset, const device Lamps& _21084, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float3 ray = (float3(_1849.origin) - float3(_21084.lamp[i].position)) + offset;
    float3 size = abs(ray);
    float depth = fast::max(size.x, fast::max(size.y, size.z));
    bool _21759 = depth <= 0.5;
    bool _21767;
    if (!_21759)
    {
        _21767 = _21084.lamp[i].place < 0.0;
    }
    else
    {
        _21767 = _21759;
    }
    if (_21767)
    {
        return 1.0;
    }
    float2 tile = float2(mod(_21084.lamp[i].place, 12.0), floor(_21084.lamp[i].place / 12.0));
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
        float _21830;
        if (bool(view.reduced))
        {
            _21830 = 0.0;
        }
        else
        {
            _21830 = 1.0 - smoothstep(0.0, 0.300000011920928955078125, fine);
        }
        float tent_1 = _21830;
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
    bool _21910 = size.x > size.y;
    bool _21918;
    if (_21910)
    {
        _21918 = size.x > size.z;
    }
    else
    {
        _21918 = _21910;
    }
    if (_21918)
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
    float4 _21938 = lampFace(param, param_1, param_2);
    return float4(_21938.xyz, abs(ray.z));
}

static inline __attribute__((always_inline))
bool moverBefore(thread const float3& ray, thread const int& row, const device Lamps& _21084)
{
    float3 param = ray;
    float4 _21952 = moverPlace(param);
    float4 p = _21952;
    int2 cell = min(int2(p.xy * 16.0), int2(15));
    int bit = ((((row * 6) + int(p.z)) * 256) + (cell.y * 16)) + cell.x;
    return (((device uint*)&_21084.moverCells[bit >> 7])[(bit >> 5) & 3] & (1u << uint(bit & 31))) != 0u;
}

static inline __attribute__((always_inline))
float moverTap(thread const float3& ray, thread const float& row, thread const float& texel, thread const float& lift, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float3 param = ray;
    float4 _21995 = moverPlace(param);
    float4 p = _21995;
    float2 uv = fast::clamp(p.xy, float2(0.500999987125396728515625 * texel), float2(1.0 - (0.500999987125396728515625 * texel)));
    float2 param_1 = uv;
    float2 _22014 = renderUV(param_1);
    float param_2 = p.w - lift;
    float4 _22026 = float4((float2(p.z, row) + _22014) / float2(6.0), 7.0, lampDepth(param_2));
    return spvDepthCast(lampShadow).sample_compare(lampShadowSmplr, _22026.xy, uint(rint(_22026.z)), _22026.w);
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
float moverOpen(thread const int& i, thread const float3& n, thread const float& light, thread const LampView& view, constant Frame& _1849, thread float3& offset, const device Lamps& _21084, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float strength = fract(_21084.lamp[i].mover) * smoothstep(0.0500000007450580596923828125, 0.100000001490116119384765625, light);
    if (strength == 0.0)
    {
        return 1.0;
    }
    float3 ray = (float3(_1849.origin) - float3(_21084.lamp[i].position)) + offset;
    float dist = length(ray);
    if (dist < 0.5)
    {
        return 1.0;
    }
    float row = floor(_21084.lamp[i].mover);
    float3 param = ray;
    int param_1 = int(row);
    if (!moverBefore(param, param_1, _21084))
    {
        return 1.0;
    }
    float texel = 0.5 * view.texel;
    float span = (2.0 * dist) * texel;
    float slant = 1.0 - fast::clamp((-dot(n, ray)) / dist, 0.0, 1.0);
    ray += (n * (0.006000000052154064178466796875 + (span * (0.4000000059604644775390625 + (1.2000000476837158203125 * slant)))));
    float3 _22159;
    if (abs(n.y) > 0.699999988079071044921875)
    {
        _22159 = float3(0.0, n.z, -n.y);
    }
    else
    {
        _22159 = float3(n.z, 0.0, -n.x);
    }
    float3 a = fast::normalize(_22159);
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
    bool _22445 = depth < near;
    bool _22458;
    if (!_22445)
    {
        _22458 = fast::max(abs(at.x), abs(at.y)) > 0.99500000476837158203125;
    }
    else
    {
        _22458 = _22445;
    }
    if (_22458)
    {
        return 1.0;
    }
    float2 place = float2(mod(spot.picture, 2.0), floor(spot.picture / 2.0));
    float compare = (spot.range / (spot.range - near)) * (1.0 - (near / ((depth * 0.99800002574920654296875) - 0.00999999977648258209228515625)));
    float2 param = (at * 0.5) + float2(0.5);
    float2 _22494 = renderUV(param);
    float4 _22501 = float4((place + _22494) / float2(2.0), 6.0, compare);
    return spvDepthCast(lampShadow).sample_compare(lampShadowSmplr, _22501.xy, uint(rint(_22501.z)), _22501.w);
}

static inline __attribute__((always_inline))
float spotShare(thread const int& i, thread const float3& way, thread const float3& n, const device Lamps& _21084, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float3 ray = -way;
    float depth = dot(ray, float3(_21084.spots[i].axis));
    float aside = dot(ray.xz, _21084.spots[i].right);
    bool _22523 = depth <= 0.0199999995529651641845703125;
    bool _22539;
    if (!_22523)
    {
        _22539 = abs(aside) > ((depth * _21084.spots[i].slope) + _21084.spots[i].twin);
    }
    else
    {
        _22539 = _22523;
    }
    if (_22539)
    {
        return 0.0;
    }
    Spot spot;
    spot.axis = float3(_21084.spots[i].axis);
    spot.stop = _21084.spots[i].stop;
    spot.slope = _21084.spots[i].slope;
    spot.lift = _21084.spots[i].lift;
    spot.twin = _21084.spots[i].twin;
    spot.picture = _21084.spots[i].picture;
    spot.shade = _21084.spots[i].shade;
    spot.range = _21084.spots[i].range;
    spot.right = _21084.spots[i].right;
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
    float _22613;
    if (spot.shade > 0.0)
    {
        Spot param_4 = spot;
        float3 param_5 = ray;
        float3 param_6 = n;
        float3 param_7 = right;
        float3 param_8 = up;
        float _22626 = spotOpen(param_4, param_5, param_6, param_7, param_8, lampShadow, lampShadowSmplr);
        _22613 = _22626;
    }
    else
    {
        _22613 = 1.0;
    }
    float open = _22613;
    float walled = 1.0 - smoothstep(spot.stop + 0.300000011920928955078125, spot.stop + 0.60000002384185791015625, depth);
    return light * mix(walled, open, spot.shade);
}

static inline __attribute__((always_inline))
float3 spotTwin(thread const int& i, const device Lamps& _21084)
{
    return float3(((device float*)&_21084.spots[i].right)[0u], 0.0, ((device float*)&_21084.spots[i].right)[1u]) * _21084.spots[i].twin;
}

static inline __attribute__((always_inline))
void aimed(thread const int& i, thread const float3& n, thread float& energy, thread float3& twin, thread float3& position, const device Lamps& _21084, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    bool _22662 = energy <= 0.0;
    bool _22670;
    if (!_22662)
    {
        _22670 = _21084.lamp[i].place > (-1.5);
    }
    else
    {
        _22670 = _22662;
    }
    if (_22670)
    {
        return;
    }
    int spot = int((-1.5) - _21084.lamp[i].place);
    int param = spot;
    float3 param_1 = float3(_21084.lamp[i].position) - position;
    float3 param_2 = n;
    energy *= spotShare(param, param_1, param_2, _21084, lampShadow, lampShadowSmplr);
    int param_3 = spot;
    twin = spotTwin(param_3, _21084);
}

static inline __attribute__((always_inline))
void lampPair(thread const int& a, thread int& b, thread const float3& n, thread const LampView& view, thread LampRay& first, thread LampRay& second, constant Frame& _1849, thread float3& offset, thread float3& position, const device Lamps& _21084, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    bool paired = b != 255;
    if (!paired)
    {
        b = a;
    }
    float3 u = float3(_21084.lamp[a].position) - position;
    float3 w = float3(_21084.lamp[b].position) - position;
    float2 d2 = float2(dot(u, u), dot(w, w));
    float2 edge = d2 * float2(_21084.lamp[a].edge, _21084.lamp[b].edge);
    bool _22746;
    if (paired)
    {
        _22746 = edge.y < 1.0;
    }
    else
    {
        _22746 = paired;
    }
    bool2 valid = bool2(edge.x < 1.0, _22746);
    float2 shade = float2(_21084.lamp[a].shade, _21084.lamp[b].shade);
    float2 falloff = float2(1.0) - (edge * edge);
    float2 energy = (falloff * falloff) / (float2(1.0) + (d2 * float2(_21084.lamp[a].core, _21084.lamp[b].core)));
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
            open[j] = mix(1.0, lampOpen(param, param_1, param_2, param_3, _1849, offset, _21084, lampShadow, lampShadowSmplr), shade[j]);
        }
        bool _22826 = _21084.lamp[i].mover >= 0.0;
        bool _22833;
        if (_22826)
        {
            _22833 = open[j] > 0.0;
        }
        else
        {
            _22833 = _22826;
        }
        if (_22833)
        {
            int param_4 = i;
            float3 param_5 = n;
            float param_6 = energy[j];
            LampView param_7 = view;
            open[j] *= moverOpen(param_4, param_5, param_6, param_7, _1849, offset, _21084, lampShadow, lampShadowSmplr);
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
    aimed(param_8, param_9, param_10, param_11, position, _21084, lampShadow, lampShadowSmplr);
    energy.x = param_10;
    p = param_11;
    int param_12 = b;
    float3 param_13 = n;
    float param_14 = energy.y;
    float3 param_15 = q;
    aimed(param_12, param_13, param_14, param_15, position, _21084, lampShadow, lampShadowSmplr);
    energy.y = param_14;
    q = param_15;
    first = LampRay{ u, float3(_21084.lamp[a].light) * energy.x, p * inverseLength.x };
    second = LampRay{ w, float3(_21084.lamp[b].light) * energy.y, q * inverseLength.y };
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
float3 lampLight(thread const float3& base, thread const float3& n, thread const float3& v, thread const float3& sheen, thread const float& film, thread const float& gloss, constant Frame& _1849, thread float& sheltered, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& position, const device Cells& _21055, const device Lamps& _21084, texture2d_array<float> lampShadow, sampler lampShadowSmplr, texture3d<float> windowVolume, sampler windowVolumeSmplr)
{
    float _23892;
    if ((film > 0.0) || any(sheen != float3(0.0)))
    {
        float param = gloss;
        _23892 = highlightPower(param);
    }
    else
    {
        _23892 = 0.0;
    }
    float sharp = _23892;
    uint4 nearby = lampsNearby(position, _21055, _21084);
    LampRay daylight_1 = daylightRay(_1849, sheltered, sunLight, domeLight, position, windowVolume, windowVolumeSmplr);
    LampRay param_1 = windowRay(_1849, position, windowVolume, windowVolumeSmplr);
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
    float3 windows = (windowLight(param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8) + windowLight(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16)) + (base * neonLight(param_17, _1849, position, windowVolume, windowVolumeSmplr));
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
        lampPair(param_24, param_25, param_26, param_27, param_28, param_29, _1849, offset, position, _21084, lampShadow, lampShadowSmplr);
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
    float _2669;
    if (abs(span) < 0.00200000009499490261077880859375)
    {
        _2669 = cover;
    }
    else
    {
        _2669 = fast::clamp((light.z - light.x) / span, 0.0, 1.0);
    }
    return _2669;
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
float4 developed(thread const float3& shown, thread float& cover, thread const float3& air, constant Frame& _1849)
{
    if (_1849.linearTarget == 0.0)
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
float4 flakeColor(thread float4& weather, constant Frame& _1849, thread float& veil, thread float3& veilLight, thread float& sheltered, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& emberLight, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, texture2d_array<float> shadowMap, sampler shadowMapSmplr, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr, thread float2& uv, thread float2& secondary, thread float4& tint, thread float3& normal, const device Cells& _21055, const device Lamps& _21084, texture2d_array<float> lampShadow, sampler lampShadowSmplr, texture3d<float> windowVolume, sampler windowVolumeSmplr)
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
    float visible = sunlight(param_2, weather, _1849, offset, position, noiseMap, noiseMapSmplr, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr);
    float3 v = (-offset) / float3(dist);
    float3 n = fast::normalize(normal);
    float3 param_3 = tint.xyz;
    float3 base = linear(param_3);
    if (kind == 3)
    {
        float glow = powr(fast::max(dot(-v, float3(_1849.sun)), 0.0), 6.0);
        cover *= (0.1500000059604644775390625 + ((0.85000002384185791015625 * glow) * visible));
        base *= ((domeLight * 0.3499999940395355224609375) + ((sunLight * visible) * (0.300000011920928955078125 + (4.0 * glow))));
    }
    else
    {
        float facing = abs(dot(n, float3(_1849.sun)));
        float3 param_4 = base;
        float3 param_5 = float3(0.0, 1.0, 0.0);
        float3 param_6 = v;
        float3 param_7 = float3(0.0);
        float param_8 = 0.0;
        float param_9 = 0.0;
        float3 lamps = lampLight(param_4, param_5, param_6, param_7, param_8, param_9, _1849, sheltered, offset, sunLight, domeLight, position, _21055, _21084, lampShadow, lampShadowSmplr, windowVolume, windowVolumeSmplr);
        base = (base * ((domeLight * 0.85000002384185791015625) + ((sunLight * visible) * (0.25 + (0.75 * facing))))) + lamps;
        if (kind == 1)
        {
            base *= (1.0 - (0.300000011920928955078125 * smoothstep(0.0900000035762786865234375, 0.02999999932944774627685546875, abs(p.y))));
        }
        base *= (1.0 - (0.3499999940395355224609375 * weather.w));
    }
    float3 param_10 = -v;
    float param_11 = dist;
    float3 _25883 = hazeAt(param_11, _1849, veil, veilLight, position);
    float3 param_12 = mix(base, airColor(param_10, weather, _1849, veil, veilLight, sunLight, airLight, emberLight), _25883);
    float3 param_13 = display(param_12);
    float param_14 = cover;
    float3 param_15 = airLight;
    float4 _25892 = developed(param_13, param_14, param_15, _1849);
    return _25892;
}

static inline __attribute__((always_inline))
float rainfall(thread float4& weather)
{
    return smoothstep(0.0, 0.60000002384185791015625, weather.y);
}

static inline __attribute__((always_inline))
float pouring(thread float4& weather, constant Frame& _1849)
{
    return (1.0 - cold(_1849)) * fast::max(rainfall(weather), 0.800000011920928955078125 * smoothstep(0.300000011920928955078125, 1.0, weather.w));
}

static inline __attribute__((always_inline))
float gutterDepth(thread const float& along, thread float4& weather, constant Frame& _1849, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float2& uv, thread float4& tint)
{
    float broad = noiseMap.sample(noiseMapSmplr, float2(0.12999999523162841796875 * along, 0.37000000476837158203125)).x;
    float fine = noiseMap.sample(noiseMapSmplr, float2(0.89999997615814208984375 * along, 0.709999978542327880859375)).w;
    return ((tint.x * pouring(weather, _1849)) * ((0.449999988079071044921875 + (0.660000026226043701171875 * broad)) + (0.439999997615814208984375 * fine))) - uv.y;
}

static inline __attribute__((always_inline))
float2 waves(constant Frame& _1849, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float param = 0.0309999994933605194091796875;
    float2 slow = noiseMap.sample(noiseMapSmplr, (ground(param, _1849, offset) + (float2(0.0041999998502433300018310546875, 0.002700000070035457611083984375) * _1849.time))).xw - float2(0.5);
    float param_1 = 0.1270000040531158447265625;
    float2 quick = noiseMap.sample(noiseMapSmplr, (ground(param_1, _1849, offset) + (float2(-0.010999999940395355224609375, 0.008299999870359897613525390625) * _1849.time))).wx - float2(0.5);
    float param_2 = 0.430000007152557373046875;
    float2 small = noiseMap.sample(noiseMapSmplr, (ground(param_2, _1849, offset) + (float2(0.0309999994933605194091796875, -0.02199999988079071044921875) * _1849.time))).xw - float2(0.5);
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
float3 skyMirror(thread const float3& ray, thread const float& town, thread float4& weather, constant Frame& _1849, thread float& veil, thread float3& veilLight, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& airLight, thread float3& emberLight)
{
    float3 param = ray;
    float3 param_1 = mix(airColor(param, weather, _1849, veil, veilLight, sunLight, airLight, emberLight), zenithLight, float3(1.0 - exp((-4.0) * fast::max(ray.y, 0.0))));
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
    float2 _12961 = renderUV(param);
    return echoMap.read(uint2(clamp(int2(_12961 * float2(size)), int2(0), size - int2(1))), 0).w;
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
    bool front = true;
    for (int i = 1; i <= 16; i++)
    {
        float share = float(i) / 16.0;
        float3 param = start;
        float3 param_1 = end;
        float param_2 = share;
        float3 point = waypoint(param, param_1, param_2);
        float2 param_3 = point.xy;
        float behind = point.z - distanceSeen(param_3, echoMap, echoMapSmplr);
        bool passed = behind > (0.0199999995529651641845703125 + (0.004999999888241291046142578125 * point.z));
        bool _13112;
        if (passed)
        {
            bool _13111;
            if (!front)
            {
                _13111 = behind < (0.300000011920928955078125 + (1.5 * abs(point.z - last)));
            }
            else
            {
                _13111 = front;
            }
            _13112 = _13111;
        }
        else
        {
            _13112 = passed;
        }
        if (_13112)
        {
            float3 param_4 = start;
            float3 param_5 = end;
            float param_6 = before;
            float param_7 = share;
            float _13124 = meeting(param_4, param_5, param_6, param_7, echoMap, echoMapSmplr);
            float met = _13124;
            if (met > 0.0)
            {
                return met;
            }
        }
        before = share;
        last = point.z;
        front = !passed;
    }
    return -1.0;
}

static inline __attribute__((always_inline))
float4 echo(thread const float3& ray, thread const float& roughness, constant Frame& _1849, thread float3& offset, texture2d<float> echoMap, sampler echoMapSmplr)
{
    float ahead = smoothstep(-0.25, 0.100000001490116119384765625, dot(ray, fast::normalize(offset)));
    if ((_1849.mirrors == 0.0) || (ahead == 0.0))
    {
        return float4(0.0);
    }
    float4 from = _1849.previousView * float4(offset, 1.0);
    float4 along = _1849.previousView * float4(ray, 0.0);
    if (from.w < 0.100000001490116119384765625)
    {
        return float4(0.0);
    }
    float _13186;
    if (along.w < 0.0)
    {
        _13186 = fast::min(700.0, ((-0.800000011920928955078125) * from.w) / along.w);
    }
    else
    {
        _13186 = 700.0;
    }
    float4 to = from + (along * _13186);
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
        bool _13282 = inside < 1.0;
        bool _13289;
        if (!_13282)
        {
            _13289 = along.w <= 0.0;
        }
        else
        {
            _13289 = _13282;
        }
        if (_13289)
        {
            return float4(0.0);
        }
        uv = ((along.xy * 0.5) / float2(along.w)) + float2(0.5);
        bool _13308 = any(abs(uv - float2(0.5)) > float2(0.5));
        bool _13317;
        if (!_13308)
        {
            float2 param_5 = uv;
            _13317 = distanceSeen(param_5, echoMap, echoMapSmplr) < 350.0;
        }
        else
        {
            _13317 = _13308;
        }
        if (_13317)
        {
            return float4(0.0);
        }
    }
    float2 size = float2(int2(echoMap.get_width(), echoMap.get_height()));
    float2 border = smoothstep(float2(0.0), float2(0.119999997317790985107421875), float2(0.5) - abs(uv - float2(0.5)));
    float spread = roughness * length(((uv - (start.xy * 0.5)) - float2(0.5)) * size);
    float2 param_6 = uv;
    float2 _13353 = renderUV(param_6);
    float3 light = echoMap.sample(echoMapSmplr, _13353, level(log2(1.0 + spread))).xyz;
    return float4(light, (ahead * border.x) * border.y);
}

static inline __attribute__((always_inline))
float3 withEcho(thread const float3& image, thread const float3& ray, thread const float& roughness, constant Frame& _1849, thread float3& offset, texture2d<float> echoMap, sampler echoMapSmplr)
{
    float3 param = ray;
    float param_1 = roughness;
    float4 found = echo(param, param_1, _1849, offset, echoMap, echoMapSmplr);
    return mix(image, found.xyz, float3(found.w));
}

static inline __attribute__((always_inline))
float3 reflectionAt(thread const float2& uv, texture2d<float> reflectionMap, sampler reflectionMapSmplr)
{
    float2 param = uv;
    float2 _13510 = renderUV(param);
    return reflectionMap.sample(reflectionMapSmplr, _13510).xyz;
}

static inline __attribute__((always_inline))
float3 storedLight(thread const float3& color, thread const bool& light)
{
    float3 _13487;
    if (light)
    {
        _13487 = color;
    }
    else
    {
        _13487 = (-log(float3(1.0) - fast::min(color * color, float3(0.9900000095367431640625)))) / float3(1.08000004291534423828125);
    }
    return _13487;
}

static inline __attribute__((always_inline))
float3 mirror(thread const float3& ray, thread const float2& shift, thread const float& blur, thread const float& dist, thread float4& weather, constant Frame& _1849, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& airLight, thread float3& emberLight, thread float3& position, texture2d<float> echoMap, sampler echoMapSmplr, texture2d<float> reflectionMap, sampler reflectionMapSmplr)
{
    float3 param = ray;
    float param_1 = (_1849.reflectionPlane.y > 0.0) ? 0.0 : 0.60000002384185791015625;
    float3 sky = skyMirror(param, param_1, weather, _1849, veil, veilLight, sunLight, domeLight, zenithLight, airLight, emberLight);
    float _13528;
    if (_1849.reflectionPlane.y <= 0.0)
    {
        _13528 = 0.0;
    }
    else
    {
        _13528 = (1.0 - smoothstep(0.0599999986588954925537109375, 0.300000011920928955078125, abs(position.y - _1849.reflectionPlane.x))) * (1.0 - smoothstep(45.0, 80.0, dist));
    }
    float share = _13528;
    if (share <= 0.0)
    {
        float3 param_2 = sky;
        float3 param_3 = ray;
        float param_4 = 0.0199999995529651641845703125;
        return withEcho(param_2, param_3, param_4, _1849, offset, echoMap, echoMapSmplr);
    }
    float3 screen = (_1849.viewProjection * float4(offset, 1.0)).xyw;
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
    bool param_11 = _1849.reflectionPlane.y > 1.5;
    float3 param_12 = mix(sky, storedLight(param_10, param_11), float3(share));
    float3 param_13 = ray;
    float param_14 = 0.0199999995529651641845703125;
    return withEcho(param_12, param_13, param_14, _1849, offset, echoMap, echoMapSmplr);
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
float3 waterColor(thread const float3& v, thread const float& dist, thread const float& visible, thread const float3& depth, thread const float2& slope, thread float4& weather, constant Frame& _1849, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& airLight, thread float3& emberLight, thread float3& position, texture2d<float> echoMap, sampler echoMapSmplr, texture2d<float> reflectionMap, sampler reflectionMapSmplr)
{
    float3 n = fast::normalize(float3(slope.x, 1.0, slope.y));
    float3 ray = reflect(-v, n);
    ray.y = abs(ray.y) + 0.02999999932944774627685546875;
    float param = fast::max(dot(n, v), 0.04500000178813934326171875);
    float edge = fresnel(param);
    float3 body = depth * (domeLight + (((sunLight * 0.449999988079071044921875) * fast::max(_1849.sun[1u], 0.0)) * visible));
    float3 param_1 = fast::normalize(ray);
    float2 param_2 = slope * float2(0.0900000035762786865234375, 0.1599999964237213134765625);
    float param_3 = 1.0;
    float param_4 = dist;
    float3 image = mirror(param_1, param_2, param_3, param_4, weather, _1849, veil, veilLight, offset, sunLight, domeLight, zenithLight, airLight, emberLight, position, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr);
    float3 param_5 = n;
    float3 param_6 = v;
    float3 param_7 = float3(_1849.sun);
    float param_8 = 0.7799999713897705078125;
    float3 glint_1 = ((sunLight * highlight(param_5, param_6, param_7, param_8)) * visible) * 0.0599999986588954925537109375;
    return mix(body, image, float3(edge)) + glint_1;
}

static inline __attribute__((always_inline))
float3 gutterColor(thread const float3& v, thread const float& dist, thread const float& visible, thread const float& along, thread const float& depth, thread float4& weather, constant Frame& _1849, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& airLight, thread float3& emberLight, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float2& uv, texture2d<float> echoMap, sampler echoMapSmplr, texture2d<float> reflectionMap, sampler reflectionMapSmplr)
{
    float2 broad = noiseMap.sample(noiseMapSmplr, float2(0.310000002384185791015625 * along, 0.20999999344348907470703125 * uv.y)).xw - float2(0.5);
    float2 fine = noiseMap.sample(noiseMapSmplr, float2(0.829999983310699462890625 * (along + (0.25 * _1849.time)), (0.449999988079071044921875 * uv.y) + 0.4000000059604644775390625)).wx - float2(0.5);
    float3 param = v;
    float param_1 = dist;
    float param_2 = visible;
    float3 param_3 = float3(0.04500000178813934326171875, 0.0500000007450580596923828125, 0.04500000178813934326171875);
    float2 param_4 = (broad * 0.89999997615814208984375) + (fine * 1.10000002384185791015625);
    float3 water = waterColor(param, param_1, param_2, param_3, param_4, weather, _1849, veil, veilLight, offset, sunLight, domeLight, zenithLight, airLight, emberLight, position, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr);
    float foam = (0.3499999940395355224609375 * smoothstep(0.62000000476837158203125, 0.7799999713897705078125, fine.x + 0.5)) * smoothstep(0.25, 0.0, depth);
    return mix(water, (domeLight * 0.800000011920928955078125) + ((sunLight * 0.300000011920928955078125) * visible), float3(foam));
}

static inline __attribute__((always_inline))
float4 runoffColor(thread float4& weather, constant Frame& _1849, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& airLight, thread float3& emberLight, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, texture2d_array<float> shadowMap, sampler shadowMapSmplr, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr, thread float2& uv, thread float4& tint, texture2d<float> echoMap, sampler echoMapSmplr, texture2d<float> reflectionMap, sampler reflectionMapSmplr)
{
    bool damp = tint.z > 0.5;
    float dist = length(offset);
    float along = uv.x + (0.60000002384185791015625 * _1849.time);
    float _25584;
    if (damp)
    {
        _25584 = 0.0;
    }
    else
    {
        float param = along;
        _25584 = gutterDepth(param, weather, _1849, noiseMap, noiseMapSmplr, uv, tint);
    }
    float depth = _25584;
    float param_1 = 0.89999997615814208984375;
    float rim = length(uv) + (0.5 * (noiseMap.sample(noiseMapSmplr, ground(param_1, _1849, offset)).w - 0.5));
    float _25605;
    if (damp)
    {
        _25605 = tint.w * smoothstep(1.0, 0.449999988079071044921875, rim);
    }
    else
    {
        _25605 = ((0.85000002384185791015625 * smoothstep(0.0, 0.119999997317790985107421875, depth)) * smoothstep(0.0, 0.2899999916553497314453125, uv.x)) * smoothstep(55.0, 35.0, dist);
    }
    float cover = _25605;
    if (cover < 0.0040000001899898052215576171875)
    {
        discard_fragment();
    }
    float3 param_2 = float3(0.0, 1.0, 0.0);
    float visible = sunlight(param_2, weather, _1849, offset, position, noiseMap, noiseMapSmplr, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr);
    float3 v = (-offset) / float3(dist);
    float3 _25642;
    if (damp)
    {
        float3 param_3 = v;
        float param_4 = dist;
        float param_5 = visible;
        float3 param_6 = float3(0.0199999995529651641845703125);
        float2 param_7 = waves(_1849, offset, noiseMap, noiseMapSmplr) * 0.1500000059604644775390625;
        _25642 = waterColor(param_3, param_4, param_5, param_6, param_7, weather, _1849, veil, veilLight, offset, sunLight, domeLight, zenithLight, airLight, emberLight, position, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr);
    }
    else
    {
        float3 param_8 = v;
        float param_9 = dist;
        float param_10 = visible;
        float param_11 = along;
        float param_12 = depth;
        _25642 = gutterColor(param_8, param_9, param_10, param_11, param_12, weather, _1849, veil, veilLight, offset, sunLight, domeLight, zenithLight, airLight, emberLight, position, noiseMap, noiseMapSmplr, uv, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr);
    }
    float3 water = _25642;
    float3 param_13 = -v;
    float param_14 = dist;
    float3 _25677 = hazeAt(param_14, _1849, veil, veilLight, position);
    float3 param_15 = mix(water, airColor(param_13, weather, _1849, veil, veilLight, sunLight, airLight, emberLight), _25677);
    float3 param_16 = display(param_15);
    float param_17 = cover;
    float3 param_18 = airLight;
    float4 _25686 = developed(param_16, param_17, param_18, _1849);
    return _25686;
}

static inline __attribute__((always_inline))
float4 rippleColor(thread const float3& v, thread const float& dist, thread const float& visible, thread float4& weather, constant Frame& _1849, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& airLight, thread float3& emberLight, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float2& uv, thread float4& tint, texture2d<float> echoMap, sampler echoMapSmplr, texture2d<float> reflectionMap, sampler reflectionMapSmplr)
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
    float2 param_4 = (waves(_1849, offset, noiseMap, noiseMapSmplr) * 0.800000011920928955078125) + ((uv * slope) / float2(fast::max(radius, 0.00999999977648258209228515625)));
    float3 rgb = waterColor(param, param_1, param_2, param_3, param_4, weather, _1849, veil, veilLight, offset, sunLight, domeLight, zenithLight, airLight, emberLight, position, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr);
    return float4(rgb, (tint.w * fast::min(1.60000002384185791015625 * (swell.x + (0.699999988079071044921875 * swell.y)), 1.0)) * smoothstep(1.0, 0.939999997615814208984375, radius));
}

static inline __attribute__((always_inline))
float4 dropColor(thread const float3& v, thread const float& visible, constant Frame& _1849, thread float& sheltered, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& position, thread float2& uv, thread float2& secondary, thread float4& tint, const device Cells& _21055, const device Lamps& _21084, texture2d_array<float> lampShadow, sampler lampShadowSmplr, texture3d<float> windowVolume, sampler windowVolumeSmplr)
{
    float body = 1.0 - length(float2(1.73205077648162841796875 * uv.x, (3.0 * uv.y) - 1.0));
    float glitter = fract(sin(secondary.x * 913.70001220703125) * 4375.85009765625);
    float3 light = domeLight * (0.300000011920928955078125 + (0.75 * glitter));
    light += ((sunLight * visible) * ((0.100000001490116119384765625 + ((0.550000011920928955078125 * glitter) * glitter)) + (1.5 * powr(fast::max(dot(-v, float3(_1849.sun)), 0.0), 8.0))));
    float3 param = float3(0.3499999940395355224609375 + (0.5 * glitter));
    float3 param_1 = float3(0.0, 1.0, 0.0);
    float3 param_2 = v;
    float3 param_3 = float3(0.0);
    float param_4 = 0.0;
    float param_5 = 0.0;
    light += lampLight(param, param_1, param_2, param_3, param_4, param_5, _1849, sheltered, offset, sunLight, domeLight, position, _21055, _21084, lampShadow, lampShadowSmplr, windowVolume, windowVolumeSmplr);
    return float4(light, tint.w * smoothstep(0.0, 0.60000002384185791015625, body));
}

static inline __attribute__((always_inline))
float4 fountainColor(thread float4& weather, constant Frame& _1849, thread float& veil, thread float3& veilLight, thread float& sheltered, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& airLight, thread float3& emberLight, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, texture2d_array<float> shadowMap, sampler shadowMapSmplr, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr, thread float2& uv, thread float2& secondary, thread float4& tint, texture2d<float> echoMap, sampler echoMapSmplr, texture2d<float> reflectionMap, sampler reflectionMapSmplr, const device Cells& _21055, const device Lamps& _21084, texture2d_array<float> lampShadow, sampler lampShadowSmplr, texture3d<float> windowVolume, sampler windowVolumeSmplr)
{
    float dist = length(offset);
    float3 param = float3(0.0, 1.0, 0.0);
    float visible = sunlight(param, weather, _1849, offset, position, noiseMap, noiseMapSmplr, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr);
    float3 v = (-offset) / float3(dist);
    float4 _25425;
    if (tint.z > 0.5)
    {
        float3 param_1 = v;
        float param_2 = dist;
        float param_3 = visible;
        _25425 = rippleColor(param_1, param_2, param_3, weather, _1849, veil, veilLight, offset, sunLight, domeLight, zenithLight, airLight, emberLight, position, noiseMap, noiseMapSmplr, uv, tint, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr);
    }
    else
    {
        float3 param_4 = v;
        float param_5 = visible;
        _25425 = dropColor(param_4, param_5, _1849, sheltered, offset, sunLight, domeLight, position, uv, secondary, tint, _21055, _21084, lampShadow, lampShadowSmplr, windowVolume, windowVolumeSmplr);
    }
    float4 water = _25425;
    if (water.w < 0.0040000001899898052215576171875)
    {
        discard_fragment();
    }
    float param_6 = dist;
    float3 _25451 = hazeAt(param_6, _1849, veil, veilLight, position);
    float3 haze = _25451;
    float3 param_7 = -v;
    float3 param_8 = mix(water.xyz, airColor(param_7, weather, _1849, veil, veilLight, sunLight, airLight, emberLight), haze);
    float3 param_9 = display(param_8);
    float param_10 = water.w;
    float3 param_11 = airLight;
    float4 _25468 = developed(param_9, param_10, param_11, _1849);
    return _25468;
}

static inline __attribute__((always_inline))
bool flaky(thread const float& seed, constant Frame& _1849)
{
    return seed < cold(_1849);
}

static inline __attribute__((always_inline))
float4 flakeColor(thread const float& dist, thread const float& density, constant Frame& _1849, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float2& uv)
{
    float cover = smoothstep(0.5, 1.2000000476837158203125, dist) * (1.0 - smoothstep(10.0, 17.0, dist));
    float alpha = ((0.89999997615814208984375 * cover) * density) * (1.0 - smoothstep(0.3499999940395355224609375, 1.0, length(uv)));
    float3 param = ((domeLight * 1.25) + (sunLight * 0.2199999988079071044921875)) + float3(0.014999999664723873138427734375);
    float3 param_1 = display(param);
    float param_2 = alpha;
    float3 param_3 = airLight;
    float4 _19935 = developed(param_1, param_2, param_3, _1849);
    return _19935;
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
float4 rainColor(thread float4& weather, constant Frame& _1849, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& position, thread float2& uv, thread float2& secondary)
{
    float dist = length(offset);
    float fade = smoothstep(0.800000011920928955078125, 2.400000095367431640625, dist) * (1.0 - smoothstep(7.0, 14.0, dist));
    float density = smoothstep(secondary.y * 0.7400000095367431640625, (secondary.y * 0.7400000095367431640625) + 0.2599999904632568359375, weather.y);
    float param = secondary.y;
    if (flaky(param, _1849))
    {
        float param_1 = dist;
        float param_2 = density;
        return flakeColor(param_1, param_2, _1849, sunLight, domeLight, airLight, uv);
    }
    float alpha = (((1.0 - (uv.y * 0.839999973773956298828125)) * fade) * density) * (0.180000007152557373046875 + (secondary.x * 0.23999999463558197021484375));
    float2 param_3 = position.xz;
    float param_4 = _1849.time;
    float param_5 = gustPhase(param_3, param_4);
    float param_6 = _1849.time;
    alpha *= (1.0 + (_1849.storm.w * ((1.7000000476837158203125 * gust(param_5, param_6)) - 0.60000002384185791015625)));
    float3 param_7 = (domeLight * 1.5) + float3(0.0199999995529651641845703125);
    float3 param_8 = display(param_7);
    float param_9 = alpha;
    float3 param_10 = airLight;
    float4 _20016 = developed(param_8, param_9, param_10, _1849);
    return _20016;
}

static inline __attribute__((always_inline))
float4 sprayColor(constant Frame& _1849, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& position, thread float2& uv, thread float4& tint)
{
    float away = length((uv - float2(0.0, 0.36000001430511474609375)) * float2(1.0, 1.35000002384185791015625));
    float puff = 1.0 - smoothstep(0.0199999995529651641845703125, 0.4199999868869781494140625, away);
    float3 light = (domeLight * 1.0499999523162841796875) + (sunLight * 0.20000000298023223876953125);
    float param = length(offset);
    float3 _20591 = hazeAt(param, _1849, veil, veilLight, position);
    float haze = _20591.y;
    float3 param_1 = mix(light, airLight, float3(haze));
    float3 param_2 = display(param_1);
    float param_3 = tint.w * puff;
    float3 param_4 = airLight;
    float4 _20608 = developed(param_2, param_3, param_4, _1849);
    return _20608;
}

static inline __attribute__((always_inline))
float emberNoise(thread const float2& p)
{
    float2 i = floor(p);
    float2 f = fract(p);
    f = (f * f) * (float2(3.0) - (f * 2.0));
    float2 param = i;
    float2 param_1 = i + float2(1.0, 0.0);
    float2 param_2 = i + float2(0.0, 1.0);
    float2 param_3 = i + float2(1.0);
    return mix(mix(grain(param), grain(param_1), f.x), mix(grain(param_2), grain(param_3), f.x), f.y);
}

static inline __attribute__((always_inline))
float3 incandescent(thread const float& heat)
{
    return ((float3(0.0130000002682209014892578125, 0.006000000052154064178466796875, 0.004999999888241291046142578125) + (float3(1.7000000476837158203125, 0.09399999678134918212890625, 0.006000000052154064178466796875) * smoothstep(0.0, 0.430000007152557373046875, heat))) + (float3(2.599999904632568359375, 1.03999996185302734375, 0.04500000178813934326171875) * smoothstep(0.2899999916553497314453125, 0.730000019073486328125, heat))) + (float3(1.2999999523162841796875, 2.9100000858306884765625, 1.15999996662139892578125) * smoothstep(0.62000000476837158203125, 1.0, heat));
}

static inline __attribute__((always_inline))
float3 hearth(thread const float2& coord, thread const float& t)
{
    float h = 1.0 - coord.y;
    float x = coord.x;
    float2 param = float2(x * 2.7000000476837158203125, (h * 2.400000095367431640625) - (t * 1.89999997615814208984375));
    float fold = emberNoise(param) - 0.5;
    float2 param_1 = float2((x * 6.19999980926513671875) + fold, (h * 4.30000019073486328125) - (t * 3.099999904632568359375));
    float curl = emberNoise(param_1) - 0.5;
    float bend = ((0.07999999821186065673828125 + (0.5099999904632568359375 * h)) * fold) + (0.119999997317790985107421875 * curl);
    float2 p = float2((x + bend) * 4.80000019073486328125, (h * 1.7999999523162841796875) - (t * 1.64999997615814208984375));
    float2 param_2 = float2(x * 2.900000095367431640625, t * 0.730000019073486328125);
    float fuel = emberNoise(param_2);
    float2 param_3 = p;
    float2 param_4 = (p * 2.13000011444091796875) - float2(curl, t * 0.800000011920928955078125);
    float2 param_5 = (p * 4.36999988555908203125) + float2(fold);
    float flow = ((0.60000002384185791015625 * emberNoise(param_3)) + (0.2700000107288360595703125 * emberNoise(param_4))) + (0.12999999523162841796875 * emberNoise(param_5));
    float heat = ((0.4199999868869781494140625 + (1.25 * (flow - 0.449999988079071044921875))) + (0.5299999713897705078125 * fuel)) - (1.41999995708465576171875 * h);
    heat *= (1.0 - smoothstep(0.7799999713897705078125, 1.0, h));
    float2 param_6 = float2(x * 21.0, h * 17.0);
    float bed = emberNoise(param_6);
    heat = mix((0.12999999523162841796875 + (0.670000016689300537109375 * bed)) + (0.12999999523162841796875 * curl), heat, smoothstep(0.00999999977648258209228515625, 0.12999999523162841796875, h));
    float param_7 = heat;
    float3 light = incandescent(param_7);
    light += ((float3(0.23999999463558197021484375, 0.0309999994933605194091796875, 0.0030000000260770320892333984375) * fast::max(0.0, 1.0 - h)) * (fuel + 0.20000000298023223876953125));
    float2 cell = float2(x * 9.0, (h - (t * 0.86000001430511474609375)) * 2.2999999523162841796875);
    float2 param_8 = floor(cell);
    float spark = grain(param_8);
    float2 q = (fract(cell) - float2(0.5)) * float2(1.0, 2.400000095367431640625);
    q.x += (0.23000000417232513427734375 * sin((12.0 * h) + (spark * 37.0)));
    light += (((float3(3.2000000476837158203125, 1.019999980926513671875, 0.07999999821186065673828125) * step(0.810000002384185791015625, spark)) * (1.0 - smoothstep(0.00999999977648258209228515625, 0.1040000021457672119140625, length(q)))) * (1.0 - h));
    return light;
}

static inline __attribute__((always_inline))
float4 collected(thread const float3& light, thread const float3& soft, constant Frame& _1849)
{
    float3 param = soft;
    float3 param_1 = light;
    float share = fast::clamp(luma(param) / fast::max(luma(param_1), 9.9999997473787516355514526367188e-05), 0.0, 1.0);
    float3 param_2 = light;
    return float4(exposed(param_2, _1849), (_1849.linearTarget > 0.0) ? share : 1.0);
}

static inline __attribute__((always_inline))
float openShare(thread const float& offshore)
{
    return mix(0.100000001490116119384765625, 1.0, smoothstep(35.0, 170.0, offshore)) * smoothstep(1.0, 26.0, offshore);
}

static inline __attribute__((always_inline))
float3 openWaves(thread const float2& p, thread const float2& state, thread const float& pixel, constant Frame& _1849)
{
    float3 sum = float3(0.0);
    for (int i = 0; i < 5; i++)
    {
        float4 wave = _19056[i];
        float height = dot(_19069[i], state) * (1.0 - smoothstep(0.699999988079071044921875, 2.2000000476837158203125, wave.z * pixel));
        float phase = (wave.z * dot(wave.xy, p)) - (wave.w * _1849.time);
        float peak = (0.89999997615814208984375 * height) * wave.z;
        sum.x += (height * (cos(phase) + (peak * cos(2.0 * phase))));
        float3 _19135 = sum;
        float2 _19137 = _19135.yz - (wave.xy * ((height * wave.z) * (sin(phase) + ((2.0 * peak) * sin(2.0 * phase)))));
        sum.y = _19137.x;
        sum.z = _19137.y;
    }
    return sum;
}

static inline __attribute__((always_inline))
float surfPower(thread const float& swell, thread const float& exposure)
{
    return mix(0.0199999995529651641845703125, 1.2999999523162841796875, swell) * exposure;
}

static inline __attribute__((always_inline))
float surfCycle(thread const float2& p, thread const float& offshore, constant Frame& _1849)
{
    float bend = (0.300000011920928955078125 * sin((0.01750000007450580596923828125 * p.x) + (1.2999999523162841796875 * sin(0.01200000010430812835693359375 * p.y)))) + (0.23999999463558197021484375 * sin((0.0243999995291233062744140625 * p.y) - (0.010300000198185443878173828125 * p.x)));
    return ((_1849.time / 7.400000095367431640625) + ((2.4100000858306884765625 * (sqrt(offshore + 2.0) - 1.414000034332275390625)) / 7.400000095367431640625)) + bend;
}

static inline __attribute__((always_inline))
float surfStrength(thread const float& number)
{
    return 0.63999998569488525390625 + ((0.36000001430511474609375 * sin(2.400000095367431640625 * number)) * sin((0.769999980926513671875 * number) + 1.0));
}

static inline __attribute__((always_inline))
Surf shoreWave(thread const float2& p, thread const float& offshore, thread const float& power, constant Frame& _1849)
{
    float2 param = p;
    float param_1 = offshore;
    float cycle = surfCycle(param, param_1, _1849);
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
    float _19334;
    if (phase < front)
    {
        _19334 = phase / front;
    }
    else
    {
        _19334 = (1.0 - phase) / (1.0 - front);
    }
    float u = _19334;
    float rise = (u * u) * (3.0 - (2.0 * u));
    float steep = (6.0 * u) * (1.0 - u);
    float _19364;
    if (phase < front)
    {
        _19364 = 1.0 / front;
    }
    else
    {
        _19364 = (-1.0) / (1.0 - front);
    }
    steep *= _19364;
    float slope = (((((-2.0) * height) * rise) * steep) * 1.20500004291534423828125) / (7.400000095367431640625 * sqrt(offshore + 2.0));
    return Surf{ ((height * rise) * rise) - (0.300000011920928955078125 * mean), slope, smoothstep(0.800000011920928955078125, 1.25, wanted / limit), phase, front };
}

static inline __attribute__((always_inline))
float2 along(thread const Face& face, thread const float3& p)
{
    return float2(dot(p, face.side), dot(p, face.up));
}

static inline __attribute__((always_inline))
float4 noiseOn(thread const Face& face, thread const float& scale, constant Frame& _1849, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    Face param = face;
    float param_1 = scale;
    float2 uv = pattern(param, param_1, _1849, offset);
    Face param_2 = face;
    float3 param_3 = stepX;
    Face param_4 = face;
    float3 param_5 = stepY;
    return noiseMap.sample(noiseMapSmplr, uv, gradient2d(along(param_2, param_3) * scale, along(param_4, param_5) * scale));
}

static inline __attribute__((always_inline))
float groundTint(thread const float4& patches, thread float3& color, thread float& field, constant Frame& _1849, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = 0.00669999979436397552490234375;
    float4 broad = noiseOn(param, param_1, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    float green = smoothstep(0.00999999977648258209228515625, 0.0900000035762786865234375, color.y - fast::max(color.x, color.z));
    float dry = smoothstep(0.4199999868869781494140625, 0.660000026226043701171875, (0.550000011920928955078125 * broad.x) + (0.449999988079071044921875 * patches.x));
    field = smoothstep(0.2800000011920928955078125, 0.3499999940395355224609375, color.x - color.z) * (1.0 - green);
    color *= mix(float3(1.0), mix(float3(0.930000007152557373046875, 0.930000007152557373046875, 0.89999997615814208984375), float3(1.10000002384185791015625, 1.019999980926513671875, 0.86000001430511474609375), float3(dry)), float3(green));
    color *= ((1.0 + (0.2599999904632568359375 * (broad.w - 0.5))) + (0.20000000298023223876953125 * (patches.w - 0.5)));
    return green;
}

static inline __attribute__((always_inline))
float litterOn(thread const float3& color, thread const float& uneven)
{
    float dark = 1.0 - smoothstep(0.439999997615814208984375, 0.540000021457672119140625, dot(color, float3(0.300000011920928955078125, 0.60000002384185791015625, 0.100000001490116119384765625)));
    float brown = smoothstep(0.0599999986588954925537109375, 0.119999997317790985107421875, color.x - color.z);
    return (dark * brown) * smoothstep(-0.0900000035762786865234375, 0.02999999932944774627685546875, (color.x - color.y) + (0.100000001490116119384765625 * uneven));
}

static inline __attribute__((always_inline))
ForestCover forestFloor(thread const float3& paint, thread const float4& patches, thread float3& color, constant Frame& _1849, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    float3 param = paint;
    float param_1 = patches.w - 0.5;
    float litter = litterOn(param, param_1);
    if (litter <= 0.0)
    {
        return ForestCover{ 0.0, 0.0, 0.0 };
    }
    Face param_2 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_3 = 0.189999997615814208984375;
    float4 spots = noiseOn(param_2, param_3, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_4 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_5 = 0.829999983310699462890625;
    float4 fine = noiseOn(param_4, param_5, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    float leafy = 1.0 - smoothstep(0.64999997615814208984375, 0.709999978542327880859375, (paint.z / fast::max(paint.y, 0.00999999977648258209228515625)) + (0.100000001490116119384765625 * (spots.w - 0.5)));
    float3 old = mix(float3(0.800000011920928955078125, 0.7799999713897705078125, 0.800000011920928955078125), float3(1.15999996662139892578125, 1.10000002384185791015625, 0.980000019073486328125), float3(smoothstep(0.37999999523162841796875, 0.62000000476837158203125, fine.x)));
    float3 needles = mix(float3(0.839999973773956298828125), float3(1.15999996662139892578125, 1.10000002384185791015625, 1.019999980926513671875), float3(fine.w));
    float3 brown = color * mix(needles, old, float3(leafy));
    float moss = (1.0 - leafy) * smoothstep(0.5299999713897705078125, 0.62999999523162841796875, (0.60000002384185791015625 * patches.y) + (0.4000000059604644775390625 * spots.x));
    color = mix(color, mix(brown, float3(0.300000011920928955078125, 0.4000000059604644775390625, 0.14000000059604644775390625) * (0.800000011920928955078125 + (0.4000000059604644775390625 * fine.x)), float3(moss)), float3(litter));
    return ForestCover{ litter, litter * moss, leafy * smoothstep(0.550000011920928955078125, 0.85000002384185791015625, litter) };
}

static inline __attribute__((always_inline))
void groundLayers(thread const float3& paint, thread const float& up, thread const float& uneven, thread const float& wet, thread const ForestCover& forest, thread spvUnsafeArray<float, 6>& share, thread float3& position)
{
    float green = paint.y - fast::max(paint.x, paint.z);
    float light = dot(paint, float3(0.300000011920928955078125, 0.60000002384185791015625, 0.100000001490116119384765625));
    float turf = smoothstep(0.02199999988079071044921875, 0.0599999986588954925537109375, green + (0.0500000007450580596923828125 * uneven)) * smoothstep(0.37999999523162841796875, 0.430000007152557373046875, (fast::min(light, 0.5099999904632568359375) + (0.2800000011920928955078125 * uneven)) - (0.0350000001490116119384765625 * wet));
    float beach = smoothstep(0.430000007152557373046875, 0.540000021457672119140625, fast::min(paint.z, paint.x - 0.1599999964237213134765625) + (0.07999999821186065673828125 * uneven)) * smoothstep(0.12999999523162841796875, 0.189999997615814208984375, paint.x - paint.z);
    float grey = fast::max(paint.x, paint.y) - paint.z;
    float stone = smoothstep(0.36000001430511474609375, 0.4000000059604644775390625, light) * (1.0 - smoothstep(0.540000021457672119140625, 0.579999983310699462890625, light));
    float scree = stone * (1.0 - smoothstep(0.07999999821186065673828125, 0.12999999523162841796875, grey + (0.0599999986588954925537109375 * uneven)));
    float steep = 1.0 - smoothstep(0.730000019073486328125, 0.790000021457672119140625, up + fast::clamp(0.64999997615814208984375 * uneven, -0.100000001490116119384765625, 0.100000001490116119384765625));
    float high = smoothstep(155.0, 285.0, position.y);
    float rock = smoothstep(0.0, 0.0900000035762786865234375, ((0.12999999523162841796875 * high) + (0.699999988079071044921875 * (1.0 - up))) - uneven);
    float stones = ((1.0 - steep) * (1.0 - forest.litter)) * scree;
    float sand = ((1.0 - steep) - stones) * beach;
    float earth = ((1.0 - steep) - stones) - sand;
    float soil = earth * (1.0 - turf);
    share[0] = (earth * turf) + (soil * forest.moss);
    share[1] = soil * ((1.0 - forest.moss) - forest.leaves);
    share[5] = soil * forest.leaves;
    share[2] = stones * (1.0 - rock);
    share[3] = sand;
    share[4] = steep + (stones * rock);
}

static inline __attribute__((always_inline))
float2 reliefWeights(thread const spvUnsafeArray<float, 6>& share, thread const float2& cover)
{
    float3 loose = fast::max(float3(share[1], share[2], share[4]) - float3(0.039999999105930328369140625), float3(0.0));
    float total = (cover.x * dot(loose, float3(1.0))) + cover.y;
    return cover / float2(fast::max(total, 9.9999999747524270787835121154785e-07));
}

static inline __attribute__((always_inline))
bool mineral(thread const int& layer)
{
    return ((layer == 4) || (layer == 1)) || (layer == 2);
}

static inline __attribute__((always_inline))
float2 tileShift(thread const float& index)
{
    float2 param = float2(index, 17.0);
    float2 param_1 = float2(index, 53.0);
    return float2(grain(param), grain(param_1));
}

static inline __attribute__((always_inline))
float3 materialMean(thread const int& layer, texture2d_array<float> materialMap, sampler materialMapSmplr)
{
    float3 _4722 = float3(0.5, 0.5, float(layer));
    return fast::max(materialMap.sample(materialMapSmplr, _4722.xy, uint(rint(_4722.z)), level(16.0)).xyz, float3(0.00999999977648258209228515625));
}

static inline __attribute__((always_inline))
TilePair tilesFor(thread const int& layer, thread const float2& shift, constant Frame& _1849, thread float& tileBlend, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, texture2d_array<float> materialMap, sampler materialMapSmplr, thread float2& firstShift, thread float2& secondShift, thread float& tileDetail)
{
    if (tileBlend < 0.0)
    {
        Face param = Face{ float3(1.0, 0.62999999523162841796875, 0.0), float3(0.0, -0.810000002384185791015625, 1.0) };
        float3 param_1 = float3(_1849.origin) + offset;
        float selector = 10.0 * noiseMap.sample(noiseMapSmplr, (along(param, param_1) * 0.037000000476837158203125), level(3.0)).x;
        float first = floor(selector + 0.5);
        float delta = selector - first;
        float param_2 = first;
        firstShift = tileShift(param_2);
        float param_3 = first + sign(delta);
        secondShift = tileShift(param_3);
        tileBlend = smoothstep(0.20000000298023223876953125, 0.800000011920928955078125, abs(delta));
        tileDetail = 1.0 - smoothstep(2.5, 8.0, length(offset));
    }
    int param_4 = layer;
    return TilePair{ shift + firstShift, shift + secondShift, tileBlend, tileDetail, materialMean(param_4, materialMap, materialMapSmplr) };
}

static inline __attribute__((always_inline))
float2 sunk(thread const int& layer, thread const Face& face, thread const float3& at, thread const float2& dx, thread const float2& dy, constant Frame& _1849, thread float3& offset, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr)
{
    float deep = (_1849.relief * _4568[layer]) * (1.0 - smoothstep(6.0, 12.0, length(offset)));
    if (deep <= 0.0)
    {
        return float2(0.0);
    }
    float3 area = cross(stepX, stepY);
    float3 front = cross(face.side, face.up);
    deep *= smoothstep(0.800000011920928955078125, 0.949999988079071044921875, abs(dot(front, area)) / fast::max(length(area), 9.9999999600419720025001879548654e-13));
    if (deep <= 0.0)
    {
        return float2(0.0);
    }
    float3 view = fast::normalize(offset);
    float facing = fast::max(abs(dot(view, front)), 0.119999997317790985107421875);
    Face param = face;
    float3 param_1 = view;
    float2 reach = ((along(param, param_1) * deep) / float2(facing)) * _4636[layer];
    float mip = (0.5 * log2(fast::max(length(dx) * length(dy), 9.9999999600419720025001879548654e-13))) + log2(float(int3(materialMap.get_width(), materialMap.get_height(), materialMap.get_array_size()).x));
    float stride = 1.0 / mix(26.0, 9.0, facing);
    float depth = 0.0;
    float above = 1.0 - materialMap.sample(materialMapSmplr, at.xy, uint(rint(at.z)), level(mip)).w;
    float last = above;
    while ((depth < 1.0) && (above > 0.0))
    {
        depth += stride;
        last = above;
        float3 _4699 = at + float3(reach * depth, 0.0);
        above = (1.0 - depth) - materialMap.sample(materialMapSmplr, _4699.xy, uint(rint(_4699.z)), level(mip)).w;
    }
    return reach * (depth - ((stride * above) / fast::min(above - last, -9.9999997473787516355514526367188e-05)));
}

static inline __attribute__((always_inline))
Grain readGrain(thread const float4& texel, thread const float4& shape, thread const float3& mean)
{
    return Grain{ sqrt(texel.xyz / mean), (shape.xy * 2.0) - float2(1.0039999485015869140625), texel.w, 1.0 - shape.z, shape.w };
}

static inline __attribute__((always_inline))
float2 fineSlope(thread const int& layer, thread const float2& p, thread const float2& dx, thread const float2& dy, texture2d_array<float> reliefMap, sampler reliefMapSmplr)
{
    float3 _4961 = float3(float2x2(float2(4.0, 3.0), float2(-3.0, 4.0)) * p, float(layer));
    float2 slope = (reliefMap.sample(reliefMapSmplr, _4961.xy, uint(rint(_4961.z)), gradient2d(float2x2(float2(4.0, 3.0), float2(-3.0, 4.0)) * dx, float2x2(float2(4.0, 3.0), float2(-3.0, 4.0)) * dy)).xy * 2.0) - float2(1.0039999485015869140625);
    return (slope * float2x2(float2(4.0, 3.0), float2(-3.0, 4.0))) * 0.064000003039836883544921875;
}

static inline __attribute__((always_inline))
Grain mineralPlane(thread const int& layer, thread const Face& face, thread const TilePair& tiles, thread const float& weight, constant Frame& _1849, thread float& mineralShare, thread float3& offset, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr)
{
    float scale = _4636[layer];
    Face param = face;
    float param_1 = scale;
    float2 p = pattern(param, param_1, _1849, offset);
    Face param_2 = face;
    float3 param_3 = stepX;
    float2 dx = along(param_2, param_3) * (1.39999997615814208984375 * scale);
    Face param_4 = face;
    float3 param_5 = stepY;
    float2 dy = along(param_4, param_5) * (1.39999997615814208984375 * scale);
    float depth = smoothstep(0.5, 0.89999997615814208984375, fast::min(weight, mineralShare)) * (1.0 - smoothstep(0.1500000059604644775390625, 0.5, tiles.blend));
    if (depth > 0.0)
    {
        int param_6 = layer;
        Face param_7 = face;
        float3 param_8 = float3(p + tiles.first, float(layer));
        float2 param_9 = dx;
        float2 param_10 = dy;
        p += (sunk(param_6, param_7, param_8, param_9, param_10, _1849, offset, stepX, stepY, materialMap, materialMapSmplr) * depth);
    }
    float3 at = float3(p + tiles.first, float(layer));
    float4 texel = materialMap.sample(materialMapSmplr, at.xy, uint(rint(at.z)), gradient2d(dx, dy));
    float4 shape = reliefMap.sample(reliefMapSmplr, at.xy, uint(rint(at.z)), gradient2d(dx, dy));
    if (tiles.blend > 0.0)
    {
        float3 other = float3(p + tiles.second, float(layer));
        texel = mix(texel, materialMap.sample(materialMapSmplr, other.xy, uint(rint(other.z)), gradient2d(dx, dy)), float4(tiles.blend));
        shape = mix(shape, reliefMap.sample(reliefMapSmplr, other.xy, uint(rint(other.z)), gradient2d(dx, dy)), float4(tiles.blend));
    }
    float4 param_11 = texel;
    float4 param_12 = shape;
    float3 param_13 = tiles.mean;
    Grain g = readGrain(param_11, param_12, param_13);
    if (tiles.detail > 0.0)
    {
        int param_14 = layer;
        float2 param_15 = p;
        float2 param_16 = dx;
        float2 param_17 = dy;
        g.slope += (fineSlope(param_14, param_15, param_16, param_17, reliefMap, reliefMapSmplr) * tiles.detail);
    }
    return g;
}

static inline __attribute__((always_inline))
void addPlane(thread const int& layer, thread const Face& face, thread const TilePair& tiles, thread const float& weight, thread GroundSample& sum, constant Frame& _1849, thread float& mineralShare, thread float3& offset, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr)
{
    if (weight <= 0.0)
    {
        return;
    }
    int param = layer;
    Face param_1 = face;
    TilePair param_2 = tiles;
    float param_3 = weight;
    Grain g = mineralPlane(param, param_1, param_2, param_3, _1849, mineralShare, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
    sum.tone += (g.tone * weight);
    sum.height += (weight * g.height);
    sum.finish.normal += (((face.side * g.slope.x) + (face.up * g.slope.y)) * weight);
    sum.finish.gloss += (weight * g.gloss);
    sum.finish.open += (weight * g.open);
}

static inline __attribute__((always_inline))
GroundSample triplanar(thread const int& layer, thread const Face& base, thread const float3& n, constant Frame& _1849, thread float& tileBlend, thread float& mineralShare, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr, thread float2& firstShift, thread float2& secondShift, thread float& tileDetail)
{
    float3 w = fast::max((n * n) - float3(0.1599999964237213134765625), float3(0.0));
    w *= w;
    w /= float3(dot(w, float3(1.0)));
    int param = layer;
    float2 param_1 = float2(0.0);
    TilePair _5218 = tilesFor(param, param_1, _1849, tileBlend, offset, noiseMap, noiseMapSmplr, materialMap, materialMapSmplr, firstShift, secondShift, tileDetail);
    TilePair tiles = _5218;
    GroundSample sum = GroundSample{ float3(0.0), 0.0, Finish{ float3(0.0), 0.0, 0.0 } };
    int param_2 = layer;
    Face param_3 = Face{ base.up, float3(0.0, 1.0, 0.0) };
    TilePair param_4 = tiles;
    float param_5 = w.x;
    GroundSample param_6 = sum;
    addPlane(param_2, param_3, param_4, param_5, param_6, _1849, mineralShare, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
    sum = param_6;
    int param_7 = layer;
    Face param_8 = base;
    TilePair param_9 = tiles;
    float param_10 = w.y;
    GroundSample param_11 = sum;
    addPlane(param_7, param_8, param_9, param_10, param_11, _1849, mineralShare, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
    sum = param_11;
    int param_12 = layer;
    Face param_13 = Face{ base.side, float3(0.0, 1.0, 0.0) };
    TilePair param_14 = tiles;
    float param_15 = w.z;
    GroundSample param_16 = sum;
    addPlane(param_12, param_13, param_14, param_15, param_16, _1849, mineralShare, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
    sum = param_16;
    float3 slope = sum.finish.normal;
    sum.finish.normal = fast::normalize((n + slope) - (n * dot(n, slope)));
    return sum;
}

static inline __attribute__((always_inline))
Grain singleTile(thread const int& layer, thread const Face& face, thread const float2& shift, constant Frame& _1849, thread float& reliefWater, thread float3& offset, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr)
{
    float scale = _4636[layer];
    Face param = face;
    float param_1 = scale;
    float3 at = float3(pattern(param, param_1, _1849, offset) + shift, float(layer));
    Face param_2 = face;
    float3 param_3 = stepX;
    float2 dx = along(param_2, param_3) * (1.39999997615814208984375 * scale);
    Face param_4 = face;
    float3 param_5 = stepY;
    float2 dy = along(param_4, param_5) * (1.39999997615814208984375 * scale);
    int param_6 = layer;
    Face param_7 = face;
    float3 param_8 = at;
    float2 param_9 = dx;
    float2 param_10 = dy;
    float3 _4798 = at;
    float2 _4800 = _4798.xy + sunk(param_6, param_7, param_8, param_9, param_10, _1849, offset, stepX, stepY, materialMap, materialMapSmplr);
    at.x = _4800.x;
    at.y = _4800.y;
    float4 texel = materialMap.sample(materialMapSmplr, at.xy, uint(rint(at.z)), gradient2d(dx, dy));
    if ((layer == 5) && (reliefWater > 0.0))
    {
        float grit = reliefWater / 230.0;
        float spread = fast::min(1.5, sqrt(1.0 + ((grit * grit) / fast::max(dot(dx, dx) + dot(dy, dy), 9.9999999600419720025001879548654e-13))));
        dx *= spread;
        dy *= spread;
    }
    int param_11 = layer;
    float4 param_12 = texel;
    float4 param_13 = reliefMap.sample(reliefMapSmplr, at.xy, uint(rint(at.z)), gradient2d(dx, dy));
    float3 param_14 = materialMean(param_11, materialMap, materialMapSmplr);
    return readGrain(param_12, param_13, param_14);
}

static inline __attribute__((always_inline))
float3 tilt(thread const float3& n, thread const Face& face, thread const float2& slope)
{
    return fast::normalize((n + (face.side * slope.x)) + (face.up * slope.y));
}

static inline __attribute__((always_inline))
GroundSample groundMaterial(thread const int& layer, thread const Face& base, thread const float3& n, constant Frame& _1849, thread float& reliefWater, thread float& tileBlend, thread float& mineralShare, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr, thread float2& firstShift, thread float2& secondShift, thread float& tileDetail)
{
    int param = layer;
    if (mineral(param))
    {
        int param_1 = layer;
        Face param_2 = base;
        float3 param_3 = n;
        GroundSample _5338 = triplanar(param_1, param_2, param_3, _1849, tileBlend, mineralShare, offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, firstShift, secondShift, tileDetail);
        return _5338;
    }
    int param_4 = layer;
    Face param_5 = base;
    float2 param_6 = float2(0.0);
    Grain g = singleTile(param_4, param_5, param_6, _1849, reliefWater, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
    float3 param_7 = n;
    Face param_8 = base;
    float2 param_9 = g.slope;
    return GroundSample{ g.tone, g.height, Finish{ tilt(param_7, param_8, param_9), g.gloss, g.open } };
}

static inline __attribute__((always_inline))
float groundSample(thread const int& layer, thread const float& green, thread float3& color, thread Finish& finish, constant Frame& _1849, thread float& reliefWater, thread float& tileBlend, thread float& mineralShare, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr, thread float2& firstShift, thread float2& secondShift, thread float& tileDetail)
{
    int param = layer;
    Face param_1 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float3 param_2 = finish.normal;
    GroundSample _9754 = groundMaterial(param, param_1, param_2, _1849, reliefWater, tileBlend, mineralShare, offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, firstShift, secondShift, tileDetail);
    GroundSample surface = _9754;
    if (layer == 1)
    {
        color *= mix(float3(1.0), float3(1.059999942779541015625, 0.910000026226043701171875, 0.85000002384185791015625), float3(green));
    }
    if (layer == 4)
    {
        color = mix(color, float3(dot(color, float3(0.300000011920928955078125, 0.60000002384185791015625, 0.100000001490116119384765625))), float3(0.64999997615814208984375 * green));
    }
    color *= surface.tone;
    finish = surface.finish;
    if (layer == 0)
    {
        finish.gloss = 0.0;
    }
    return surface.height;
}

static inline __attribute__((always_inline))
void groundCover(thread const spvUnsafeArray<float, 6>& share, thread const float& green, thread const float& scale, thread float3& color, thread Finish& finish, constant Frame& _1849, thread float& reliefWater, thread float& tileBlend, thread float& mineralShare, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr, thread float2& firstShift, thread float2& secondShift, thread float& tileDetail)
{
    float3 tone = float3(0.0);
    float3 normal = float3(0.0);
    float total = 0.0;
    float gloss = 0.0;
    float open = 0.0;
    for (int i = 0; i < 6; i++)
    {
        float weight = share[i];
        if (weight <= 0.039999999105930328369140625)
        {
            continue;
        }
        float3 base = color;
        Finish surface = finish;
        int layer = (i == 5) ? 12 : i;
        mineralShare = (weight - 0.039999999105930328369140625) * scale;
        int param = layer;
        float param_1 = green;
        float3 param_2 = base;
        Finish param_3 = surface;
        float _9865 = groundSample(param, param_1, param_2, param_3, _1849, reliefWater, tileBlend, mineralShare, offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, firstShift, secondShift, tileDetail);
        base = param_2;
        surface = param_3;
        float height = _9865;
        if (weight >= 0.959999978542327880859375)
        {
            color = base;
            finish = surface;
            return;
        }
        weight = smoothstep(0.039999999105930328369140625, 0.959999978542327880859375, weight) * (0.3499999940395355224609375 + (1.5 * height));
        total += weight;
        tone += (base * weight);
        normal += (surface.normal * weight);
        gloss += (weight * surface.gloss);
        open += (weight * surface.open);
    }
    color = tone / float3(total);
    finish = Finish{ fast::normalize(normal), gloss / total, open / total };
}

static inline __attribute__((always_inline))
void furrows(thread const float& dist, thread const float& field, thread float3& color, thread float3& normal, constant Frame& _1849, thread float3& offset)
{
    if ((field <= 0.0) || (dist >= 115.0))
    {
        return;
    }
    float row = dot(offset.xz, float2(3.4300000667572021484375, -0.64999997615814208984375)) + mod(dot(float2(_1849.origin[0], _1849.origin[2]), float2(3.4300000667572021484375, -0.64999997615814208984375)), 6.283185482025146484375);
    float fade = field * (1.0 - smoothstep(40.0, 115.0, dist));
    color *= (1.0 + ((0.12999999523162841796875 * sin(row)) * fade));
    normal = fast::normalize(normal + ((float3(0.17000000178813934326171875, 0.0, -0.02999999932944774627685546875) * cos(row)) * fade));
}

static inline __attribute__((always_inline))
void openGround(thread const float& dist, thread const float& wet, thread float2& weights, thread float3& color, thread Finish& finish, constant Frame& _1849, thread float& reliefWater, thread float& tileBlend, thread float& mineralShare, thread float3& offset, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr, thread float2& firstShift, thread float2& secondShift, thread float& tileDetail)
{
    float3 paint = color;
    float3 terrainNormal = finish.normal;
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = 0.041000001132488250732421875;
    float4 patches = noiseOn(param, param_1, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    float4 param_2 = patches;
    float3 param_3 = color;
    float param_4;
    float _10042 = groundTint(param_2, param_3, param_4, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    color = param_3;
    float field = param_4;
    float green = _10042;
    float3 param_5 = paint;
    float4 param_6 = patches;
    float3 param_7 = color;
    ForestCover _10052 = forestFloor(param_5, param_6, param_7, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    color = param_7;
    ForestCover forest = _10052;
    float uneven = (patches.w - 0.5) + (0.449999988079071044921875 * (patches.y - 0.5));
    float3 param_8 = paint;
    float param_9 = terrainNormal.y;
    float param_10 = uneven;
    float param_11 = wet;
    ForestCover param_12 = forest;
    spvUnsafeArray<float, 6> param_13;
    groundLayers(param_8, param_9, param_10, param_11, param_12, param_13, position);
    spvUnsafeArray<float, 6> share = param_13;
    spvUnsafeArray<float, 6> param_14 = share;
    float2 param_15 = weights;
    weights = reliefWeights(param_14, param_15);
    spvUnsafeArray<float, 6> param_16 = share;
    float param_17 = green;
    float param_18 = weights.x;
    float3 param_19 = color;
    Finish param_20 = finish;
    groundCover(param_16, param_17, param_18, param_19, param_20, _1849, reliefWater, tileBlend, mineralShare, offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, firstShift, secondShift, tileDetail);
    color = param_19;
    finish = param_20;
    finish.gloss *= (1.0 - forest.litter);
    float param_21 = dist;
    float param_22 = field;
    float3 param_23 = color;
    float3 param_24 = finish.normal;
    furrows(param_21, param_22, param_23, param_24, _1849, offset);
    color = param_23;
    finish.normal = param_24;
}

static inline __attribute__((always_inline))
float3 ambientLight(thread const float3& n, thread const float& open, constant Frame& _1849, thread float3& sunLight, thread float3& domeLight, thread float3& airLight)
{
    float3 ground_1 = mix(float3(0.23000000417232513427734375, 0.20000000298023223876953125, 0.1599999964237213134765625), float3(0.62000000476837158203125, 0.660000026226043701171875, 0.7200000286102294921875), float3(0.89999997615814208984375 * _1849.snow)) * (domeLight + ((sunLight * 0.550000011920928955078125) * fast::max(_1849.sun[1u], 0.0)));
    float3 outside = mix(ground_1, domeLight, float3(0.5 + (0.5 * n.y)));
    float2 side = fast::normalize(float2(_1849.sun[0], _1849.sun[2]) + float2(9.9999997473787516355514526367188e-05));
    outside += (((sunLight * 0.0599999986588954925537109375) + (airLight * 0.07999999821186065673828125)) * fast::max(dot(n.xz, side), 0.0));
    float3 indoor = (((domeLight * 0.1500000059604644775390625) - (flashLight(_1849) * 0.20000000298023223876953125)) + (sunLight * 0.0500000007450580596923828125)) * (0.86000001430511474609375 + (0.14000000059604644775390625 * n.y));
    return mix(indoor, outside * (1.0 - (0.20000000298023223876953125 * smoothstep(0.60000002384185791015625, 1.0, daylight(_1849)))), float3(open));
}

static inline __attribute__((always_inline))
float3 seaBed(thread const float& dist, thread const float& depth, thread const float& visible, constant Frame& _1849, thread float& reliefWater, thread float& tileBlend, thread float& mineralShare, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr, thread float2& firstShift, thread float2& secondShift, thread float& tileDetail)
{
    float3 sand = float3(0.834999978542327880859375, 0.7730000019073486328125, 0.596000015735626220703125);
    float3 up = float3(0.0, 1.0, 0.0);
    Finish finish = Finish{ up, 0.0, 1.0 };
    float2 weights = float2(1.0, 0.0);
    float param = dist;
    float param_1 = 1.0;
    float2 param_2 = weights;
    float3 param_3 = sand;
    Finish param_4 = finish;
    openGround(param, param_1, param_2, param_3, param_4, _1849, reliefWater, tileBlend, mineralShare, offset, position, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, firstShift, secondShift, tileDetail);
    weights = param_2;
    sand = param_3;
    finish = param_4;
    float2 drift = float2(0.0130000002682209014892578125, 0.0089999996125698089599609375) * _1849.time;
    float param_5 = 0.10999999940395355224609375;
    float param_6 = 0.12999999523162841796875;
    float net = abs((noiseMap.sample(noiseMapSmplr, (ground(param_5, _1849, offset) + drift)).x + noiseMap.sample(noiseMapSmplr, (ground(param_6, _1849, offset) - drift)).x) - 1.0);
    float caustic = (exp2((-22.0) * net) * smoothstep(0.07999999821186065673828125, 0.5, depth)) * exp2((-0.60000002384185791015625) * depth);
    float3 param_7 = up;
    float param_8 = 1.0;
    float3 light = ambientLight(param_7, param_8, _1849, sunLight, domeLight, airLight) + (((sunLight * visible) * fast::max(_1849.sun[1u], 0.0)) * (0.920000016689300537109375 + (1.10000002384185791015625 * caustic)));
    float3 param_9 = fast::max(sand, float3(0.0));
    return (linear(param_9) * 0.4199999868869781494140625) * light;
}

static inline __attribute__((always_inline))
float gathered(thread const float2& slope, thread const float& visible, constant Frame& _1849)
{
    return fast::clamp(1.0 - ((3.400000095367431640625 * visible) * dot(slope, float2(_1849.sun[0], _1849.sun[2]))), 0.550000011920928955078125, 1.7000000476837158203125);
}

static inline __attribute__((always_inline))
float wetFresnel(thread const float& facing)
{
    return 0.0500000007450580596923828125 + (0.949999988079071044921875 * powr(1.0 - fast::clamp(facing, 0.0, 1.0), 3.599999904632568359375));
}

static inline __attribute__((always_inline))
float surfApron(thread const float2& p, constant Frame& _1849)
{
    float2 param = p;
    float param_1 = 0.0;
    float phase = fract(surfCycle(param, param_1, _1849));
    float fresh = exp2((-3.0) * phase);
    return 0.100000001490116119384765625 + ((0.5 * fresh) * mix(0.125, 1.0, smoothstep(0.0, 0.20000000298023223876953125, phase)));
}

static inline __attribute__((always_inline))
float2 foamDrift(constant Frame& _1849)
{
    return float2(sin(0.310000002384185791015625 * _1849.time), cos(0.23000000417232513427734375 * _1849.time)) * 0.02999999932944774627685546875;
}

static inline __attribute__((always_inline))
float lace(thread const float& cover, thread const float2& drift, constant Frame& _1849, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float param = 0.17000000178813934326171875;
    float broad = abs((2.0 * noiseMap.sample(noiseMapSmplr, (ground(param, _1849, offset) + drift)).x) - 1.0);
    float param_1 = 0.2899999916553497314453125;
    float fine = abs((2.0 * noiseMap.sample(noiseMapSmplr, (ground(param_1, _1849, offset) - (drift * 0.699999988079071044921875))).w) - 1.0);
    float web = (0.550000011920928955078125 * broad) + (0.449999988079071044921875 * fine);
    return smoothstep(0.0, 0.25, cover) * (1.0 - smoothstep(0.4199999868869781494140625 * cover, (0.4199999868869781494140625 * cover) + 0.12999999523162841796875, web));
}

static inline __attribute__((always_inline))
float seaFoam(thread const Surf& surf, thread const float3& open, thread const float2& state, thread const float& offshore, thread const float& exposure, constant Frame& _1849, thread float3& offset, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    float since = surf.phase - surf.front;
    float _24615;
    if (since < 0.0)
    {
        _24615 = smoothstep(0.300000011920928955078125, 0.75, surf.phase / surf.front);
    }
    else
    {
        _24615 = (0.62000000476837158203125 * exp2((-22.0) * since)) + (0.37999999523162841796875 * exp2((-3.0) * since));
    }
    float roller = _24615;
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = 0.046999998390674591064453125;
    float ragged = 0.699999988079071044921875 + (0.89999997615814208984375 * (noiseOn(param, param_1, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY).w - 0.3499999940395355224609375));
    float trail = (((0.949999988079071044921875 * surf.broken) * roller) * ragged) * smoothstep(0.0, 5.0, offshore);
    Face param_2 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_3 = 0.05200000107288360595703125;
    Face param_4 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_5 = 0.007100000046193599700927734375;
    float patches = (noiseOn(param_2, param_3, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY).w - 0.5) + (0.800000011920928955078125 * (noiseOn(param_4, param_5, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY).x - 0.5));
    float cap = (smoothstep(0.62000000476837158203125, 1.5499999523162841796875, open.x + (2.2000000476837158203125 * patches)) * smoothstep(0.3499999940395355224609375, 0.89999997615814208984375, state.y)) * exposure;
    float2 param_6 = position.xz;
    float apron = surfApron(param_6, _1849) * exp2((-0.2199999988079071044921875) * offshore);
    float param_7 = fast::clamp(fast::max(trail, fast::max(0.62000000476837158203125 * cap, apron)), 0.0, 1.0);
    float2 param_8 = foamDrift(_1849);
    return lace(param_7, param_8, _1849, offset, noiseMap, noiseMapSmplr) * smoothstep(0.0500000007450580596923828125, 0.25, exposure);
}

static inline __attribute__((always_inline))
float3 spume(thread const float& cover, constant Frame& _1849, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float param = 0.20999999344348907470703125;
    float param_1 = 0.5299999713897705078125;
    float piles = (0.60000002384185791015625 * noiseMap.sample(noiseMapSmplr, (ground(param, _1849, offset) + foamDrift(_1849))).w) + (0.4000000059604644775390625 * noiseMap.sample(noiseMapSmplr, ground(param_1, _1849, offset)).x);
    return (float3(0.800000011920928955078125, 0.829999983310699462890625, 0.829999983310699462890625) * mix(0.7200000286102294921875, 1.0, smoothstep(0.300000011920928955078125, 0.62000000476837158203125, piles))) * mix(0.86000001430511474609375, 1.0, cover);
}

static inline __attribute__((always_inline))
float3 seaColor(thread const float3& v, thread const float& dist, thread float4& weather, constant Frame& _1849, thread float& reliefWater, thread float& tileBlend, thread float& mineralShare, thread float& veil, thread float3& veilLight, thread float& sheltered, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& airLight, thread float3& emberLight, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, texture2d_array<float> shadowMap, sampler shadowMapSmplr, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr, thread float2& firstShift, thread float2& secondShift, thread float& tileDetail, thread float2& uv, thread float4& tint, texture2d<float> echoMap, sampler echoMapSmplr, texture2d<float> reflectionMap, sampler reflectionMapSmplr, const device Cells& _21055, const device Lamps& _21084, texture2d_array<float> lampShadow, sampler lampShadowSmplr, texture3d<float> windowVolume, sampler windowVolumeSmplr, texture2d_array<float> stampMap, sampler stampMapSmplr)
{
    float2 inland = (tint.xy * 2.0) - float2(1.0);
    float4 param = weather;
    float2 state = seaState(param);
    float exposure = tint.z;
    float offshore = fast::max(-uv.x, 0.0);
    float depth = fast::max(position.y - uv.y, 0.0);
    float pixel = fast::max(length(stepX.xz), length(stepY.xz));
    float param_1 = offshore;
    float share = exposure * openShare(param_1);
    float2 param_2 = position.xz;
    float2 param_3 = state;
    float param_4 = pixel;
    float3 open = openWaves(param_2, param_3, param_4, _1849);
    float param_5 = state.x;
    float param_6 = exposure;
    float2 param_7 = position.xz;
    float param_8 = offshore;
    float param_9 = surfPower(param_5, param_6);
    Surf surf = shoreWave(param_7, param_8, param_9, _1849);
    float shown = 1.0 - smoothstep(4.0, 14.0, pixel);
    float2 chop = ((waves(_1849, offset, noiseMap, noiseMapSmplr) * mix(0.300000011920928955078125, 1.35000002384185791015625, state.y)) * mix(0.449999988079071044921875, 1.0, exposure)) * smoothstep(0.0, 0.60000002384185791015625, depth);
    float2 param_10 = position.xz;
    float param_11 = pixel;
    float4 rings = rippleAt(param_10, param_11, weather, _1849, stampMap, stampMapSmplr);
    chop += (rings.xy * smoothstep(0.0, 0.100000001490116119384765625, depth));
    float2 slope = ((open.yz * share) + ((inland * surf.slope) * shown)) + chop;
    float3 n = fast::normalize(float3(-slope.x, 1.0, -slope.y));
    float3 up = float3(0.0, 1.0, 0.0);
    float3 param_12 = up;
    float visible = sunlight(param_12, weather, _1849, offset, position, noiseMap, noiseMapSmplr, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr);
    float facing = fast::max(dot(n, v), 0.04500000178813934326171875 + (0.12999999523162841796875 * state.y));
    float3 day = domeLight + (((sunLight * 0.449999988079071044921875) * fast::max(_1849.sun[1u], 0.0)) * visible);
    float3 tone = mix(float3(0.01200000010430812835693359375, 0.07500000298023223876953125, 0.0949999988079071044921875), float3(0.02999999932944774627685546875, 0.070000000298023223876953125, 0.07500000298023223876953125), float3(state.y));
    tone = mix(float3(0.039999999105930328369140625, 0.1500000059604644775390625, 0.13500000536441802978515625), tone, float3(smoothstep(4.0, 90.0, offshore)));
    float crest = fast::max((share * open.x) + surf.height, 0.0);
    tone += ((float3(0.00999999977648258209228515625, 0.085000000894069671630859375, 0.070000000298023223876953125) * crest) * (0.4000000059604644775390625 + powr(fast::max(dot(-v, float3(_1849.sun)), 0.0), 3.0)));
    float3 through = exp(float3(1.14999997615814208984375, 0.4000000059604644775390625, 0.4199999868869781494140625) * ((-1.7000000476837158203125) * depth));
    float3 body = tone * day;
    if (through.y > 0.0199999995529651641845703125)
    {
        float param_13 = dist;
        float param_14 = depth;
        float param_15 = visible;
        float3 _24905 = seaBed(param_13, param_14, param_15, _1849, reliefWater, tileBlend, mineralShare, offset, sunLight, domeLight, airLight, position, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, firstShift, secondShift, tileDetail);
        body = mix(body, _24905, through);
    }
    float2 param_16 = rings.xy;
    float param_17 = visible;
    body *= gathered(param_16, param_17, _1849);
    float3 ray = reflect(-v, n);
    ray.y = abs(ray.y) + 0.02999999932944774627685546875;
    float3 param_18 = fast::normalize(ray);
    float2 param_19 = chop * float2(0.0900000035762786865234375, 0.1599999964237213134765625);
    float param_20 = 1.0;
    float param_21 = dist;
    float3 image = mirror(param_18, param_19, param_20, param_21, weather, _1849, veil, veilLight, offset, sunLight, domeLight, zenithLight, airLight, emberLight, position, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr);
    image *= (1.0 + ((0.800000011920928955078125 * weather.x) * (fast::min(ray.y, 0.800000011920928955078125) - 0.300000011920928955078125)));
    float param_22 = facing;
    float param_23 = facing;
    float3 rgb = mix(body, image, float3(mix(0.920000016689300537109375 * wetFresnel(param_22), fresnel(param_23), smoothstep(0.0, 0.25, depth))));
    Surf param_24 = surf;
    float3 param_25 = open;
    float2 param_26 = state;
    float param_27 = offshore;
    float param_28 = exposure;
    float param_29 = rings.w;
    float2 param_30 = foamDrift(_1849);
    float foam = fast::max(seaFoam(param_24, param_25, param_26, param_27, param_28, _1849, offset, position, noiseMap, noiseMapSmplr, stepX, stepY), lace(param_29, param_30, _1849, offset, noiseMap, noiseMapSmplr));
    float param_31 = foam;
    float3 param_32 = up;
    float param_33 = 1.0;
    rgb = mix(rgb, spume(param_31, _1849, offset, noiseMap, noiseMapSmplr) * (ambientLight(param_32, param_33, _1849, sunLight, domeLight, airLight) + (((sunLight * 0.89999997615814208984375) * visible) * fast::max(dot(n, float3(_1849.sun)), 0.0))), float3(0.930000007152557373046875 * foam));
    float3 param_34 = n;
    float3 param_35 = v;
    float3 param_36 = float3(_1849.sun);
    float param_37 = 0.7799999713897705078125;
    rgb += ((((sunLight * highlight(param_34, param_35, param_36, param_37)) * visible) * 0.0599999986588954925537109375) * (1.0 - foam));
    if ((_1849.skySun.w > 0.0) && (dist < 120.0))
    {
        float3 param_38 = float3(0.800000011920928955078125, 0.829999983310699462890625, 0.829999983310699462890625) * foam;
        float3 param_39 = n;
        float3 param_40 = v;
        float3 param_41 = float3(0.0);
        float param_42 = 1.0 - foam;
        float param_43 = 0.800000011920928955078125;
        rgb += lampLight(param_38, param_39, param_40, param_41, param_42, param_43, _1849, sheltered, offset, sunLight, domeLight, position, _21055, _21084, lampShadow, lampShadowSmplr, windowVolume, windowVolumeSmplr);
    }
    return rgb;
}

static inline __attribute__((always_inline))
void distantGround(thread float3& color, thread const float3& normal, constant Frame& _1849, thread float3& offset, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = 0.0009399999980814754962921142578125;
    float4 broad = noiseOn(param, param_1, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_2 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_3 = 0.007100000046193599700927734375;
    float4 grain_1 = noiseOn(param_2, param_3, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_4 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_5 = 0.02500000037252902984619140625;
    float4 speckle = noiseOn(param_4, param_5, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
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
        bool _10281 = strip >= 1.0;
        bool _10289;
        if (_10281)
        {
            _10289 = mod(column + row, 3.0) < 1.0;
        }
        else
        {
            _10289 = _10281;
        }
        if (_10289)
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
float portrait(thread const float3& view, thread const float2& corner, thread const float& height, thread const float3& v, thread float3& color, thread Finish& finish, thread float4& tint)
{
    float2 p = ((corner - float2(0.5)) * float2(0.660000026226043701171875, 1.13999998569488525390625)) + float2(0.0, 0.4900000095367431640625);
    float t = (p.y - tint.y) / (1.0 - tint.y);
    float _23506;
    if (tint.y < 0.4000000059604644775390625)
    {
        _23506 = (1.0 - t) * step(-0.0500000007450580596923828125, t);
    }
    else
    {
        _23506 = sqrt(fast::max(1.0 - (t * t), 0.0));
    }
    float reach = _23506;
    bool crown = abs(p.x) < (tint.x * reach);
    bool _23533 = !crown;
    bool _23549;
    if (_23533)
    {
        bool _23539 = abs(p.x) > 0.017999999225139617919921875;
        bool _23548;
        if (!_23539)
        {
            _23548 = p.y > tint.y;
        }
        else
        {
            _23548 = _23539;
        }
        _23549 = _23548;
    }
    else
    {
        _23549 = _23533;
    }
    if (_23549)
    {
        discard_fragment();
    }
    float3 _23554;
    if (crown)
    {
        _23554 = select(float3(0.23999999463558197021484375, 0.4199999868869781494140625, 0.3300000131130218505859375), float3(0.439999997615814208984375, 0.60000002384185791015625, 0.2899999916553497314453125), bool3(view.z < 42.0));
    }
    else
    {
        _23554 = float3(0.36000001430511474609375, 0.2899999916553497314453125, 0.2199999988079071044921875);
    }
    color = _23554;
    finish.normal = fast::normalize(float3(v.x, crown ? 0.60000002384185791015625 : 0.0, v.z));
    return crown ? 1.0 : (-1.0);
}

static inline __attribute__((always_inline))
Face faceOf(thread float3& n, thread const bool& bent)
{
    float3 a = abs(n);
    bool _4453 = a.y > 0.999000012874603271484375;
    bool _4469;
    if (!_4453)
    {
        bool _4468;
        if (bent)
        {
            _4468 = a.y > fast::max(a.x, a.z);
        }
        else
        {
            _4468 = bent;
        }
        _4469 = _4468;
    }
    else
    {
        _4469 = _4453;
    }
    if (_4469)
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
void apply(thread const Grain& grain_1, thread const Face& face, thread float3& color, thread Finish& finish)
{
    color *= grain_1.tone;
    float3 param = finish.normal;
    Face param_1 = face;
    float2 param_2 = grain_1.slope;
    finish = Finish{ tilt(param, param_1, param_2), grain_1.gloss, grain_1.open };
}

static inline __attribute__((always_inline))
void canopy(thread const int& layer, thread const float& distanceToEye, thread const float3& view, thread float3& color, thread Finish& finish, constant Frame& _1849, thread float& reliefWater, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr, thread float2& uv)
{
    float3 param = fast::normalize(cross(stepX, stepY));
    bool param_1 = true;
    Face _5497 = faceOf(param, param_1);
    Face face = _5497;
    int param_2 = layer;
    Face param_3 = face;
    float2 param_4 = float2(0.0);
    Grain leaves = singleTile(param_2, param_3, param_4, _1849, reliefWater, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
    Face param_5 = face;
    float param_6 = 0.709999978542327880859375;
    float4 group = noiseOn(param_5, param_6, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    float rim = 1.0 - abs(dot(finish.normal, view));
    float3 bary = float3(uv, (1.0 - uv.x) - uv.y);
    float corner = smoothstep(0.3499999940395355224609375, 0.87999999523162841796875, dot(bary, bary));
    float _5541;
    if (layer == 12)
    {
        _5541 = (0.37000000476837158203125 + (0.189999997615814208984375 * rim)) + (0.75 * corner);
    }
    else
    {
        _5541 = (0.115000002086162567138671875 + (0.064000003039836883544921875 * rim)) + (0.4000000059604644775390625 * corner);
    }
    float opening = _5541;
    opening += (((layer == 12) ? 0.3499999940395355224609375 : 0.2199999988079071044921875) * (group.x - 0.5));
    float fade = 1.0 - smoothstep(24.0, 89.0, distanceToEye);
    float clumps = (1.0 - fade) * (1.0 - smoothstep(120.0, 240.0, distanceToEye));
    bool _5588 = leaves.height < (opening * fade);
    bool _5604;
    if (!_5588)
    {
        _5604 = ((0.89999997615814208984375 * corner) + (1.2999999523162841796875 * (group.x - 0.5))) > (1.0 - (0.449999988079071044921875 * clumps));
    }
    else
    {
        _5604 = _5588;
    }
    if (_5604)
    {
        discard_fragment();
    }
    Grain param_7 = leaves;
    Face param_8 = face;
    float3 param_9 = color;
    Finish param_10 = finish;
    apply(param_7, param_8, param_9, param_10);
    color = param_9;
    finish = param_10;
    finish.normal = fast::normalize(finish.normal + ((group.xyw - float3(0.5)) * (0.800000011920928955078125 * clumps)));
    color *= (0.910000026226043701171875 + (0.25 * group.y));
}

static inline __attribute__((always_inline))
void crown(thread const int& layer, thread const float& distanceToEye, thread float3& color, thread Finish& finish, constant Frame& _1849, thread float& reliefWater, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr, thread float2& uv)
{
    float3 param = fast::normalize(cross(stepX, stepY));
    bool param_1 = true;
    Face _5645 = faceOf(param, param_1);
    Face face = _5645;
    int param_2 = layer;
    Face param_3 = face;
    float2 param_4 = float2(0.0);
    Grain leaves = singleTile(param_2, param_3, param_4, _1849, reliefWater, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
    Face param_5 = face;
    float param_6 = (layer == 12) ? 0.3400000035762786865234375 : 0.62000000476837158203125;
    float4 clumps = noiseOn(param_5, param_6, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY) - float4(0.5);
    float3 _5667 = float3(0.5, 0.5, float(layer));
    float mean = materialMap.sample(materialMapSmplr, _5667.xy, uint(rint(_5667.z)), level(16.0)).w;
    float inside = (1.0 - uv.x) - uv.y;
    float middle = smoothstep(0.0, 0.699999988079071044921875, ((27.0 * inside) * uv.x) * uv.y);
    float away = smoothstep(24.0, 89.0, distanceToEye);
    float leafy = mix(0.89999997615814208984375, 0.4000000059604644775390625, away) * (leaves.height - mean);
    if (((((0.89999997615814208984375 * middle) + (3.2000000476837158203125 * clumps.x)) + (2.2000000476837158203125 * clumps.w)) + leafy) < (0.4600000083446502685546875 - (0.1599999964237213134765625 * away)))
    {
        discard_fragment();
    }
    Grain param_7 = leaves;
    Face param_8 = face;
    float3 param_9 = color;
    Finish param_10 = finish;
    apply(param_7, param_8, param_9, param_10);
    color = param_9;
    finish = param_10;
    finish.normal = fast::normalize(finish.normal + (clumps.xyw * 2.0));
    finish.open *= (1.0 - (0.5 * inside));
    color *= (((1.059999942779541015625 + (0.89999997615814208984375 * clumps.x)) + (0.89999997615814208984375 * clumps.w)) * (1.10000002384185791015625 - (0.4000000059604644775390625 * inside)));
}

static inline __attribute__((always_inline))
float3 flaked(thread const float3& paint, thread const Face& face, thread Grain& grain_1, constant Frame& _1849, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    if ((paint.x - paint.z) > 0.0350000001490116119384765625)
    {
        return paint;
    }
    Face param = face;
    float param_1 = 0.62000000476837158203125;
    float4 flakes = noiseOn(param, param_1, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    float3 patches = mix(float3(1.17999994754791259765625, 1.2200000286102294921875, 1.019999980926513671875), float3(0.920000016689300537109375, 0.949999988079071044921875, 0.730000019073486328125), float3(smoothstep(0.4600000083446502685546875, 0.5, flakes.x)));
    grain_1.tone = mix(grain_1.tone, float3(1.0), float3(0.60000002384185791015625));
    return paint * mix(patches, float3(0.7599999904632568359375, 0.730000019073486328125, 0.60000002384185791015625), float3(smoothstep(0.560000002384185791015625, 0.60000002384185791015625, flakes.y)));
}

static inline __attribute__((always_inline))
void coat(thread const int& layer, thread const bool& bent, thread float3& color, thread Finish& finish, constant Frame& _1849, thread float& reliefWater, thread float& tileBlend, thread float& mineralShare, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr, thread float2& firstShift, thread float2& secondShift, thread float& tileDetail)
{
    int param = layer;
    if (mineral(param))
    {
        int param_1 = layer;
        Face param_2 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
        float3 param_3 = finish.normal;
        GroundSample _5424 = groundMaterial(param_1, param_2, param_3, _1849, reliefWater, tileBlend, mineralShare, offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, firstShift, secondShift, tileDetail);
        GroundSample surface = _5424;
        Face param_4 = Face{ float3(1.0, 0.62999999523162841796875, 0.0), float3(0.0, -0.810000002384185791015625, 1.0) };
        float param_5 = 0.0529999993741512298583984375;
        color *= (surface.tone * (1.0 + (0.23999999463558197021484375 * (noiseOn(param_4, param_5, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY).x - 0.5))));
        finish = surface.finish;
        return;
    }
    float3 param_6 = finish.normal;
    bool param_7 = bent;
    Face _5448 = faceOf(param_6, param_7);
    Face face = _5448;
    int param_8 = layer;
    Face param_9 = face;
    float2 param_10 = float2(0.0);
    Grain grain_1 = singleTile(param_8, param_9, param_10, _1849, reliefWater, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
    if (layer == 11)
    {
        float3 param_11 = color;
        Face param_12 = face;
        Grain param_13 = grain_1;
        float3 _5466 = flaked(param_11, param_12, param_13, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
        grain_1 = param_13;
        color = _5466;
    }
    Grain param_14 = grain_1;
    Face param_15 = face;
    float3 param_16 = color;
    Finish param_17 = finish;
    apply(param_14, param_15, param_16, param_17);
    color = param_16;
    finish = param_17;
    Face param_18 = face;
    float param_19 = 0.0529999993741512298583984375;
    color *= (1.0 + (0.23999999463558197021484375 * (noiseOn(param_18, param_19, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY).x - 0.5)));
}

static inline __attribute__((always_inline))
bool isLine(thread float4& tint)
{
    int param = 31;
    bool _9160 = tagged(param, tint);
    bool _9166;
    if (_9160)
    {
        _9166 = tint.x < 0.100000001490116119384765625;
    }
    else
    {
        _9166 = _9160;
    }
    return _9166;
}

static inline __attribute__((always_inline))
Grain material(thread const int& layer, thread const Face& face, thread const float2& shift, constant Frame& _1849, thread float& reliefWater, thread float& tileBlend, thread float& mineralShare, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr, thread float2& firstShift, thread float2& secondShift, thread float& tileDetail)
{
    int param = layer;
    if (mineral(param))
    {
        int param_1 = layer;
        float2 param_2 = shift;
        TilePair _5291 = tilesFor(param_1, param_2, _1849, tileBlend, offset, noiseMap, noiseMapSmplr, materialMap, materialMapSmplr, firstShift, secondShift, tileDetail);
        int param_3 = layer;
        Face param_4 = face;
        TilePair param_5 = _5291;
        float param_6 = 1.0;
        return mineralPlane(param_3, param_4, param_5, param_6, _1849, mineralShare, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
    }
    int param_7 = layer;
    Face param_8 = face;
    float2 param_9 = shift;
    return singleTile(param_7, param_8, param_9, _1849, reliefWater, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
}

static inline __attribute__((always_inline))
Grain dryGrain(thread Grain& grain_1, thread float& reliefWater)
{
    float dry = 1.0 - smoothstep(0.0, 0.300000011920928955078125, reliefWater);
    grain_1.slope *= (1.0 + (1.2999999523162841796875 * dry));
    grain_1.tone = powr(grain_1.tone, float3(1.0 + (0.5 * dry)));
    grain_1.gloss *= (1.0 - (0.5 * dry));
    return grain_1;
}

static inline __attribute__((always_inline))
bool painted(thread const float3& color, thread float4& tint)
{
    return all(abs(tint.xyz - color) < float3(0.00150000001303851604461669921875));
}

static inline __attribute__((always_inline))
bool lineOnBridge(thread float4& tint)
{
    bool _9171 = tint.y > 0.0199999995529651641845703125;
    bool _9177;
    if (_9171)
    {
        _9177 = tint.y < 0.0500000007450580596923828125;
    }
    else
    {
        _9177 = _9171;
    }
    return _9177;
}

static inline __attribute__((always_inline))
Avenue avenueHere(thread const bool& bridge, thread float3& position, thread float3& stepX, thread float3& stepY)
{
    float2 from = mod(position.xz + float2(24.0, 72.0), float2(96.0)) - float2(48.0);
    float2 pixel = abs(float2(stepX.x, stepX.z)) + abs(float2(stepY.x, stepY.z));
    bool _8131 = !bridge;
    bool _8141;
    if (_8131)
    {
        _8141 = abs(from.x) < abs(from.y);
    }
    else
    {
        _8141 = _8131;
    }
    bool column = _8141;
    float2 _8144;
    if (column)
    {
        _8144 = from;
    }
    else
    {
        _8144 = from.yx;
    }
    float2 place = _8144;
    float _8154;
    if (column)
    {
        _8154 = position.x;
    }
    else
    {
        _8154 = position.z + 48.0;
    }
    float street = floor(_8154 / 96.0);
    float _8170;
    if (bridge)
    {
        _8170 = 48.0;
    }
    else
    {
        _8170 = abs(place.y);
    }
    float _8189;
    if (column)
    {
        _8189 = position.z;
    }
    else
    {
        _8189 = position.x;
    }
    float2 _8199;
    if (column)
    {
        _8199 = pixel;
    }
    else
    {
        _8199 = pixel.yx;
    }
    return Avenue{ abs(place.x), _8170, ((2.0 * street) + step(0.0, place.x)) + (column ? 0.0 : 999.0), _8189, _8199, short(((from.x * from.y) > 0.0) == column) };
}

static inline __attribute__((always_inline))
float laneMiddle(thread const float& across)
{
    return abs(across - ((across < 3.650000095367431640625) ? 1.85000002384185791015625 : 5.400000095367431640625));
}

static inline __attribute__((always_inline))
float wheelPath(thread const float& middle)
{
    return 1.0 - smoothstep(0.1599999964237213134765625, 0.560000002384185791015625, abs(middle - 0.819999992847442626953125));
}

static inline __attribute__((always_inline))
float paintTread(thread float3& position, thread float3& stepX, thread float3& stepY, thread float4& tint)
{
    bool _9247 = !isLine(tint);
    bool _9257;
    if (_9247)
    {
        float3 param = float3(0.749019622802734375, 0.72549021244049072265625, 0.650980412960052490234375);
        _9257 = !painted(param, tint);
    }
    else
    {
        _9257 = _9247;
    }
    if (_9257)
    {
        return 0.300000011920928955078125;
    }
    bool _9262 = isLine(tint);
    bool _9266;
    if (_9262)
    {
        _9266 = lineOnBridge(tint);
    }
    else
    {
        _9266 = _9262;
    }
    bool param_1 = _9266;
    float across = avenueHere(param_1, position, stepX, stepY).across;
    float _9272;
    if (across < 7.5)
    {
        float param_2 = across;
        float param_3 = laneMiddle(param_2);
        _9272 = wheelPath(param_3);
    }
    else
    {
        _9272 = 0.300000011920928955078125;
    }
    return _9272;
}

static inline __attribute__((always_inline))
float paintLeft(thread const float& tread, thread const Grain& chips, constant Frame& _1849, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr)
{
    float scale = 0.5590000152587890625;
    float2 dx = stepX.xz * scale;
    float2 dy = stepY.xz * scale;
    float param = scale;
    float3 _9199 = float3(ground(param, _1849, offset), 14.0);
    float split = materialMap.sample(materialMapSmplr, _9199.xy, uint(rint(_9199.z)), gradient2d(dx, dy)).x;
    float pixel = fast::max(length(stepX.xz), length(stepY.xz));
    Face param_1 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_2 = 0.189999997615814208984375;
    float worn = ((-0.0199999995529651641845703125) + (0.20000000298023223876953125 * tread)) + (0.3400000035762786865234375 * (noiseOn(param_1, param_2, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY).x - 0.5));
    float soft = mix(0.070000000298023223876953125, 0.2599999904632568359375, smoothstep(0.0040000001899898052215576171875, 0.0500000007450580596923828125, pixel));
    float bare = smoothstep(-soft, soft, (chips.height - 0.7799999713897705078125) + worn);
    return (1.0 - bare) * (1.0 - (0.60000002384185791015625 * split));
}

static inline __attribute__((always_inline))
void roadPaint(thread const float3& paint, thread const float& cover, thread const Grain& chips, thread float3& color, thread Finish& finish, constant Frame& _1849, thread float3& offset, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, thread float4& tint)
{
    float param = paintTread(position, stepX, stepY, tint);
    Grain param_1 = chips;
    float left = cover * paintLeft(param, param_1, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr);
    color = mix(color, paint * (float3(0.89999997615814208984375) + (chips.tone * 0.100000001490116119384765625)), float3(left));
    finish.gloss = mix(finish.gloss, 0.1599999964237213134765625, left);
}

static inline __attribute__((always_inline))
void markings(thread float3& color, thread Finish& finish, constant Frame& _1849, thread float& reliefWater, thread float& tileBlend, thread float& mineralShare, thread float3& offset, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr, thread float2& firstShift, thread float2& secondShift, thread float& tileDetail, thread float4& tint)
{
    int param = 5;
    Face param_1 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float2 param_2 = float2(0.0);
    Grain _9333 = material(param, param_1, param_2, _1849, reliefWater, tileBlend, mineralShare, offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, firstShift, secondShift, tileDetail);
    Grain param_3 = _9333;
    Grain _9335 = dryGrain(param_3, reliefWater);
    Grain chips = _9335;
    float3 paint = color;
    color = float3(0.3400000035762786865234375);
    Grain param_4 = chips;
    Face param_5 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float3 param_6 = color;
    Finish param_7 = finish;
    apply(param_4, param_5, param_6, param_7);
    color = param_6;
    finish = param_7;
    float3 param_8 = paint;
    float param_9 = 1.0;
    Grain param_10 = chips;
    float3 param_11 = color;
    Finish param_12 = finish;
    roadPaint(param_8, param_9, param_10, param_11, param_12, _1849, offset, position, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, tint);
    color = param_11;
    finish = param_12;
}

static inline __attribute__((always_inline))
float twill(thread const Face& face, constant Frame& _1849, thread float3& offset, thread float3& stepX, thread float3& stepY)
{
    Face param = face;
    float3 param_1 = stepX;
    Face param_2 = face;
    float3 param_3 = stepY;
    float2 pace = float2(dot(float2(2.0, 1.0), along(param, param_1)), dot(float2(2.0, 1.0), along(param_2, param_3))) * 112.0;
    float seen = 1.0 - smoothstep(0.20000000298023223876953125, 0.4199999868869781494140625, length(pace));
    float _5842;
    if (seen > 0.0)
    {
        Face param_4 = face;
        float param_5 = 112.0;
        _5842 = seen * sin(6.283185482025146484375 * dot(float2(2.0, 1.0), pattern(param_4, param_5, _1849, offset)));
    }
    else
    {
        _5842 = 0.0;
    }
    return _5842;
}

static inline __attribute__((always_inline))
float4 brushed(thread const Cloth& cloth, thread const Face& face, thread const float& share, thread const float2& seen, constant Frame& _1849, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    if (share <= 0.0)
    {
        return float4(0.0);
    }
    Face param = face;
    float param_1 = cloth.repeats.x;
    float4 tuft = noiseOn(param, param_1, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY) - float4(0.5);
    float2 lean = float2(tuft.x, tuft.w) * (seen.x * cloth.lean.x);
    float tone = (seen.x * cloth.mottle.x) * tuft.y;
    if (seen.y > 0.0)
    {
        Face param_2 = face;
        float param_3 = cloth.repeats.y;
        float4 fibre = noiseOn(param_2, param_3, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY) - float4(0.5);
        lean += (float2(fibre.x, fibre.w) * (seen.y * cloth.lean.y));
        tone += ((seen.y * cloth.mottle.y) * fibre.y);
    }
    if (cloth.rib > 0.0)
    {
        Face param_4 = face;
        tone += (cloth.rib * twill(param_4, _1849, offset, stepX, stepY));
    }
    return float4((face.side * lean.x) + (face.up * lean.y), tone) * share;
}

static inline __attribute__((always_inline))
float4 nap(thread const Cloth& cloth, thread const float3& n, thread const float2& seen, constant Frame& _1849, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    float3 share = fast::max((n * n) - float3(0.20000000298023223876953125), float3(0.0));
    share /= float3(dot(share, float3(1.0)));
    Cloth param = cloth;
    Face param_1 = Face{ float3(0.0, 0.0, 1.0), float3(0.0, 1.0, 0.0) };
    float param_2 = share.x;
    float2 param_3 = seen;
    Cloth param_4 = cloth;
    Face param_5 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_6 = share.y;
    float2 param_7 = seen;
    Cloth param_8 = cloth;
    Face param_9 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0) };
    float param_10 = share.z;
    float2 param_11 = seen;
    return (brushed(param, param_1, param_2, param_3, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY) + brushed(param_4, param_5, param_6, param_7, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY)) + brushed(param_8, param_9, param_10, param_11, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
}

static inline __attribute__((always_inline))
Woven woven(thread const int& tag_1, thread const float3& color, thread const float3& n, thread const float3& view, constant Frame& _1849, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    Cloth _6013;
    if (tag_1 == 19)
    {
        _6013 = Cloth{ float2(0.89999997615814208984375, 7.0), float2(0.550000011920928955078125, 0.449999988079071044921875), float2(0.07999999821186065673828125, 0.319999992847442626953125), 0.0, 0.89999997615814208984375, 1.0 };
    }
    else
    {
        _6013 = Cloth{ float2(1.7000000476837158203125, 9.0), float2(0.2199999988079071044921875, 0.5), float2(0.119999997317790985107421875, 0.36000001430511474609375), 0.04500000178813934326171875, 0.9700000286102294921875, 0.3499999940395355224609375 };
    }
    Cloth cloth = _6013;
    float pixel = sqrt(length(stepX) * length(stepY));
    float2 seen = float2(1.0 - smoothstep(0.004999999888241291046142578125, 0.01600000075995922088623046875, pixel), 1.0 - smoothstep(0.001000000047497451305389404296875, 0.0040000001899898052215576171875, pixel));
    float4 _6050;
    if (seen.x > 0.0)
    {
        Cloth param = cloth;
        float3 param_1 = n;
        float2 param_2 = seen;
        _6050 = nap(param, param_1, param_2, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    }
    else
    {
        _6050 = float4(0.0);
    }
    float4 relief = _6050;
    float3 lean = float3(relief.x, relief.y, relief.z);
    float3 normal = fast::normalize((n + lean) - (n * dot(n, lean)));
    float edge = 1.0 - fast::clamp(dot(normal, view), 0.0, 1.0);
    float pale = fast::max(color.x, fast::max(color.y, color.z));
    float shine = (1.0 + relief.w) * (cloth.front + (((cloth.rim * edge) * edge) * (1.0 - pale)));
    return Woven{ color * fast::min(shine, 1.0 / fast::max(pale, 0.00999999977648258209228515625)), normal };
}

static inline __attribute__((always_inline))
void paint(thread const bool& bent, thread const float& near, thread float3& color, thread Finish& finish, constant Frame& _1849, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    float3 param = finish.normal;
    bool param_1 = bent;
    Face _5768 = faceOf(param, param_1);
    Face face = _5768;
    Face param_2 = face;
    float param_3 = 0.0610000006854534149169921875;
    float4 broad = noiseOn(param_2, param_3, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_4 = face;
    float param_5 = 0.5299999713897705078125;
    float4 fine = noiseOn(param_4, param_5, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    color *= ((1.0 + (0.100000001490116119384765625 * (broad.x - 0.5))) + (near * ((0.070000000298023223876953125 * (fine.w - 0.5)) + (0.0500000007450580596923828125 * (fine.y - 0.5)))));
    finish.gloss = 0.23999999463558197021484375;
}

static inline __attribute__((always_inline))
void lacquer(thread const bool& bent, thread const float& near, thread float3& color, thread Finish& finish, thread float& metal, constant Frame& _1849, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    bool param = bent;
    float param_1 = near;
    float3 param_2 = color;
    Finish param_3 = finish;
    paint(param, param_1, param_2, param_3, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    color = param_2;
    finish = param_3;
    if (_1849.polish == 0.0)
    {
        return;
    }
    finish.gloss = 0.89999997615814208984375;
    metal = 0.2199999988079071044921875;
}

static inline __attribute__((always_inline))
float3 mapped(thread const float3& n, thread float3& stepX, thread float3& stepY, thread float2& uv, texture2d<float> normalMap, sampler normalMapSmplr, constant Draw& _22987)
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
    float2 slope = ((texel.xy * _22987.body.z) * sign(dot(cross(stepX, stepY), n))) * rsqrt(size);
    return fast::normalize(((right * slope.x) - (down * slope.y)) + (n * texel.z));
}

static inline __attribute__((always_inline))
void crafted(thread Finish& finish, thread float& metal, thread float3& stepX, thread float3& stepY, thread float2& uv, texture2d<float> normalMap, sampler normalMapSmplr, constant Draw& _22987, texture2d<float> finishMap, sampler finishMapSmplr)
{
    float3 share = finishMap.sample(finishMapSmplr, uv).xyz;
    metal = _22987.body.y * share.z;
    finish.gloss = 1.0 - (_22987.body.x * share.y);
    finish.open = mix(1.0, share.x, _22987.body.w);
    if (_22987.body.z > 0.0)
    {
        float3 param = finish.normal;
        finish.normal = mapped(param, stepX, stepY, uv, normalMap, normalMapSmplr, _22987);
    }
}

static inline __attribute__((always_inline))
float layerAt(thread const float& height)
{
    float fine = 29.25;
    float gap = 3.75;
    return ((fast::min(height, fine) / 1.5) + fast::clamp((height - fine) / gap, 0.0, 1.0)) + (fast::max((height - fine) - gap, 0.0) / 6.0);
}

static inline __attribute__((always_inline))
float2 surroundings(thread const float3& n, constant Frame& _1849, thread float3& position, texture3d<float> skyVolume, sampler skyVolumeSmplr)
{
    if (_1849.skylight.w == 0.0)
    {
        return float2(1.0, 0.0);
    }
    float3 place = (position - _1849.skylight.xyz) + (n * 1.2000000476837158203125);
    float param = place.y;
    float layer = layerAt(param);
    float2 q = place.xz / float2(144.0);
    float2 border = fast::min(q, float2(1.0) - q) * 8.0;
    float inside = fast::clamp(fast::min(fast::min(border.x, border.y), fast::min(layer / 2.0, (36.0 - layer) / 3.0)), 0.0, 1.0);
    return mix(float2(1.0, 0.0), skyVolume.sample(skyVolumeSmplr, float3(q, layer / 36.0)).xy, float2(inside));
}

static inline __attribute__((always_inline))
RoadEdge roadEdge(thread const float& verge, thread const float& style, thread const float& road, thread const float& pixel, thread const float& near, constant Frame& _1849, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    if (verge > 2.400000095367431640625)
    {
        return RoadEdge{ 0.0, 0.0, 0.0 };
    }
    float urban = road * (1.0 - smoothstep(-0.75, -0.25, style));
    if (verge <= (-fast::max(0.800000011920928955078125, pixel + 0.14000000059604644775390625)))
    {
        return RoadEdge{ road, 1.0 - urban, urban };
    }
    float4 spread = float4(0.0);
    if (urban < 1.0)
    {
        Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
        float param_1 = 0.0949999988079071044921875;
        spread = noiseOn(param, param_1, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY) - float4(0.5);
    }
    float worn = (1.0 - urban) * near;
    float rim = verge + (worn * ((0.119999997317790985107421875 * spread.w) + (0.07999999821186065673828125 * spread.y)));
    float blur = pixel + (0.02500000037252902984619140625 * worn);
    float asphalt = road * (1.0 - smoothstep(-blur, blur, rim));
    float kerb = urban * (1.0 - smoothstep(0.119999997317790985107421875 - pixel, 0.119999997317790985107421875 + pixel, verge));
    float scatter = (1.13999998569488525390625 * spread.x) + (near * ((0.4600000083446502685546875 * spread.w) + (0.23999999463558197021484375 * spread.y)));
    float reach = mix(0.0599999986588954925537109375, 0.800000011920928955078125, road) + (mix(0.37999999523162841796875, 1.0, road) * scatter);
    float width = mix(0.2199999988079071044921875, 0.4600000083446502685546875, road) + fast::min(pixel, 0.180000007152557373046875);
    float gravel = (1.0 - urban) * (1.0 - smoothstep(reach - width, reach + width, verge));
    return RoadEdge{ asphalt, gravel, kerb };
}

static inline __attribute__((always_inline))
float slabCover(thread const float3& paint_1)
{
    float margin = fast::min(paint_1.z - 0.63999998569488525390625, fast::min(paint_1.x - 0.689999997615814208984375, paint_1.y - 0.62000000476837158203125));
    return smoothstep(-0.0199999995529651641845703125, 0.0199999995529651641845703125, margin);
}

static inline __attribute__((always_inline))
void slabs(thread float2& grid, thread const float& near, thread const float& pixel, thread float3& color, thread Finish& finish, constant Frame& _1849, thread float& reliefWater, thread float& tileBlend, thread float& mineralShare, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr, thread float2& firstShift, thread float2& secondShift, thread float& tileDetail)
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
    Grain _8016 = material(param_2, param_3, param_4, _1849, reliefWater, tileBlend, mineralShare, offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, firstShift, secondShift, tileDetail);
    Grain param_5 = _8016;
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
void mixGround(thread const float3& top, thread const Finish& surface, thread const float& share, thread float3& color, thread Finish& finish)
{
    if (share >= 1.0)
    {
        color = top;
        finish = surface;
        return;
    }
    color = mix(color, top, float3(share));
    finish = Finish{ fast::normalize(mix(finish.normal, surface.normal, float3(share))), mix(finish.gloss, surface.gloss, share), mix(finish.open, surface.open, share) };
}

static inline __attribute__((always_inline))
float looseStones(thread const float& cover, thread const float& road, thread const float& wet, thread Finish& surface, thread float3& color, thread Finish& finish, constant Frame& _1849, thread float& reliefWater, thread float& tileBlend, thread float& mineralShare, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr, thread float2& firstShift, thread float2& secondShift, thread float& tileDetail)
{
    int param = 2;
    Face param_1 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float2 param_2 = float2(0.0);
    Grain _10344 = material(param, param_1, param_2, _1849, reliefWater, tileBlend, mineralShare, offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, firstShift, secondShift, tileDetail);
    Grain stones = _10344;
    float3 dirt = mix(float3(0.7200000286102294921875, 0.62999999523162841796875, 0.4600000083446502685546875), float3(0.569999992847442626953125, 0.4900000095367431640625, 0.36000001430511474609375), float3(road));
    Grain param_3 = stones;
    Face param_4 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float3 param_5 = dirt;
    Finish param_6 = surface;
    apply(param_3, param_4, param_5, param_6);
    dirt = param_5;
    surface = param_6;
    float damp = wet * (1.0 - smoothstep(0.119999997317790985107421875, 0.519999980926513671875, stones.height));
    dirt *= (1.0 - (0.14000000059604644775390625 * damp));
    surface.gloss += (0.07999999821186065673828125 * damp);
    float raised = cover + (((1.60000002384185791015625 * cover) * (1.0 - cover)) * (stones.height - 0.4000000059604644775390625));
    float share = smoothstep(0.0, 1.0, raised);
    float3 param_7 = dirt;
    Finish param_8 = surface;
    float param_9 = share;
    float3 param_10 = color;
    Finish param_11 = finish;
    mixGround(param_7, param_8, param_9, param_10, param_11);
    color = param_10;
    finish = param_11;
    return share;
}

static inline __attribute__((always_inline))
void repair(thread const float& near, thread float3& color, constant Frame& _1849, thread float3& offset, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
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
    float cut = fast::max(edge.x, edge.y) + (0.083999998867511749267578125 * (noiseOn(param_3, param_4, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY).w - 0.5));
    float pixel = 0.004999999888241291046142578125 + (0.23000000417232513427734375 * (length(stepX.xz) + length(stepY.xz)));
    float sealed = 1.0 - smoothstep(-pixel, pixel, cut);
    float seam = 1.0 - smoothstep(0.0, 0.00999999977648258209228515625 + pixel, abs(cut));
    color *= (1.0 - ((near * step(0.9179999828338623046875, choice)) * ((0.180000007152557373046875 * sealed) + (0.20999999344348907470703125 * seam))));
}

static inline __attribute__((always_inline))
void asphalt(thread const float& wheel, thread const float& near, thread float3& color, thread Finish& finish, constant Frame& _1849, thread float& reliefWater, thread float& tileBlend, thread float& mineralShare, thread float3& offset, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr, thread float2& firstShift, thread float2& secondShift, thread float& tileDetail)
{
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = 0.02300000004470348358154296875;
    float4 patches = noiseOn(param, param_1, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_2 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_3 = 0.14699999988079071044921875;
    float mottling = noiseOn(param_2, param_3, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY).x - 0.5;
    color = mix(color, float3(dot(color, float3(0.333000004291534423828125))), float3(0.5)) * float3(0.959999978542327880859375, 0.949999988079071044921875, 0.930000007152557373046875);
    color *= (((1.0 + (0.2199999988079071044921875 * (patches.w - 0.5))) + ((near * 0.100000001490116119384765625) * mottling)) + (0.04500000178813934326171875 * wheel));
    float param_4 = near;
    float3 param_5 = color;
    repair(param_4, param_5, _1849, offset, position, noiseMap, noiseMapSmplr, stepX, stepY);
    color = param_5;
    int param_6 = 5;
    Face param_7 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float2 param_8 = float2(0.0);
    Grain _9047 = material(param_6, param_7, param_8, _1849, reliefWater, tileBlend, mineralShare, offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, firstShift, secondShift, tileDetail);
    Grain param_9 = _9047;
    Grain _9049 = dryGrain(param_9, reliefWater);
    Grain param_10 = _9049;
    Face param_11 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float3 param_12 = color;
    Finish param_13 = finish;
    apply(param_10, param_11, param_12, param_13);
    color = param_12;
    finish = param_13;
    finish.gloss += ((0.02700000070035457611083984375 * wheel) + (0.039999999105930328369140625 * (patches.x - 0.5)));
}

static inline __attribute__((always_inline))
float stripe(thread const float& from, thread const float& halfWidth, thread const float& pixel)
{
    return 1.0 - smoothstep(halfWidth - pixel, halfWidth + pixel, abs(from));
}

static inline __attribute__((always_inline))
void landscape(thread const float& dist, thread const float& wet, thread float3& color, thread Finish& finish, thread float& paving, constant Frame& _1849, thread float& reliefWater, thread float& tileBlend, thread float& mineralShare, thread float& pavedShare, thread float3& offset, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr, thread float2& firstShift, thread float2& secondShift, thread float& tileDetail, thread float2& uv, thread float2& secondary)
{
    float near = 1.0 - smoothstep(26.0, 90.0, dist);
    float footprint = length(fwidth(offset.xz));
    float pixel = fast::clamp(0.64999997615814208984375 * footprint, 0.008000000379979610443115234375, 1.39999997615814208984375);
    float verge = uv.x;
    float style = secondary.y;
    float station = secondary.x;
    float track = abs(uv.y);
    float seam = fwidth(station) / fast::max(0.00999999977648258209228515625, footprint);
    float road = smoothstep(-1.85000002384185791015625, -1.230000019073486328125, style);
    float param = verge;
    float param_1 = style;
    float param_2 = road;
    float param_3 = pixel;
    float param_4 = near;
    RoadEdge edge = roadEdge(param, param_1, param_2, param_3, param_4, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    float cover = edge.asphalt;
    bool city = style < (-0.5);
    Finish flatFinish = finish;
    paving = cover;
    float2 weights = float2(0.0, 1.0);
    bool _10487 = cover < 1.0;
    bool _10493;
    if (_10487)
    {
        _10493 = edge.gravel < 1.0;
    }
    else
    {
        _10493 = _10487;
    }
    if (_10493)
    {
        float3 param_5 = color;
        float town = slabCover(param_5);
        float3 paved = color;
        if (town < 1.0)
        {
            weights = float2((1.0 - edge.gravel) * (1.0 - town), edge.gravel);
            float param_6 = dist;
            float param_7 = wet;
            float2 param_8 = weights;
            float3 param_9 = color;
            Finish param_10 = finish;
            openGround(param_6, param_7, param_8, param_9, param_10, _1849, reliefWater, tileBlend, mineralShare, offset, position, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, firstShift, secondShift, tileDetail);
            weights = param_8;
            color = param_9;
            finish = param_10;
        }
        if (town > 0.0)
        {
            Finish surface = flatFinish;
            Face param_11 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
            float param_12 = 0.046999998390674591064453125;
            paved *= (1.0 + (0.20000000298023223876953125 * (noiseOn(param_11, param_12, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY).x - 0.5)));
            float2 param_13 = position.xz * float2(1.0, 1.60000002384185791015625);
            float param_14 = near;
            float param_15 = pixel;
            float3 param_16 = paved;
            Finish param_17 = surface;
            slabs(param_13, param_14, param_15, param_16, param_17, _1849, reliefWater, tileBlend, mineralShare, offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, firstShift, secondShift, tileDetail);
            paved = param_16;
            surface = param_17;
            float3 param_18 = paved;
            Finish param_19 = surface;
            float param_20 = town;
            float3 param_21 = color;
            Finish param_22 = finish;
            mixGround(param_18, param_19, param_20, param_21, param_22);
            color = param_21;
            finish = param_22;
            paving = mix(cover, 1.0, town);
        }
        color = mix(color, float3(0.810000002384185791015625, 0.790000021457672119140625, 0.709999978542327880859375), float3(edge.kerb));
    }
    bool _10583 = cover < 1.0;
    bool _10589;
    if (_10583)
    {
        _10589 = edge.gravel > 0.0;
    }
    else
    {
        _10589 = _10583;
    }
    if (_10589)
    {
        mineralShare = weights.y;
        float param_23 = edge.gravel;
        float param_24 = road;
        float param_25 = wet;
        Finish param_26 = flatFinish;
        float3 param_27 = color;
        Finish param_28 = finish;
        float _10608 = looseStones(param_23, param_24, param_25, param_26, param_27, param_28, _1849, reliefWater, tileBlend, mineralShare, offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, firstShift, secondShift, tileDetail);
        color = param_27;
        finish = param_28;
        float gravel = _10608;
        paving = mix(paving, cover, gravel);
    }
    mineralShare = 1.0;
    pavedShare = paving;
    if (cover <= 0.0)
    {
        return;
    }
    float wheel = 1.0 - smoothstep(0.119999997317790985107421875, 0.449999988079071044921875, abs(abs(track - 1.9500000476837158203125) - 0.7400000095367431640625));
    float3 deck = float3(0.3449999988079071044921875, 0.3549999892711639404296875, 0.3650000095367431640625);
    float param_29 = wheel;
    float param_30 = near;
    float3 param_31 = deck;
    Finish param_32 = flatFinish;
    asphalt(param_29, param_30, param_31, param_32, _1849, reliefWater, tileBlend, mineralShare, offset, position, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, firstShift, secondShift, tileDetail);
    deck = param_31;
    flatFinish = param_32;
    float param_33 = verge + 0.319999992847442626953125;
    float param_34 = 0.071000002324581146240234375;
    float param_35 = pixel;
    float line = stripe(param_33, param_34, param_35);
    float param_36 = mod(station + 0.20000000298023223876953125, 8.0) - 4.0;
    float param_37 = 1.64999997615814208984375;
    float param_38 = fast::min(pixel, 0.4199999868869781494140625);
    float dash = stripe(param_36, param_37, param_38);
    float interior = smoothstep(1.67999994754791259765625, 3.03999996185302734375, -verge);
    float param_39 = track;
    float param_40 = 0.0810000002384185791015625;
    float param_41 = pixel;
    float centre = ((stripe(param_39, param_40, param_41) * dash) * interior) * (1.0 - smoothstep(2.0, 5.0, seam));
    float marking = fast::max(centre, line * (city ? 0.2199999988079071044921875 : 0.87999999523162841796875)) * (1.0 - smoothstep(0.085000000894069671630859375, 0.38999998569488525390625, pixel));
    if (marking > 0.0)
    {
        Face param_42 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
        float param_43 = 0.829999983310699462890625;
        marking *= (0.4699999988079071044921875 + (0.560000002384185791015625 * smoothstep(0.2800000011920928955078125, 0.519999980926513671875, noiseOn(param_42, param_43, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY).x)));
    }
    deck = mix(deck, float3(0.87999999523162841796875, 0.87000000476837158203125, 0.790000021457672119140625), float3(fast::min(marking, 0.939999997615814208984375)));
    float3 param_44 = deck;
    Finish param_45 = flatFinish;
    float param_46 = cover;
    float3 param_47 = color;
    Finish param_48 = finish;
    mixGround(param_44, param_45, param_46, param_47, param_48);
    color = param_47;
    finish = param_48;
}

static inline __attribute__((always_inline))
float3 lineBed(thread float4& tint)
{
    float3 _9287;
    if (tint.y < 0.0199999995529651641845703125)
    {
        _9287 = float3(0.3725490272045135498046875, 0.3647058904170989990234375, 0.3529411852359771728515625);
    }
    else
    {
        float3 _9292;
        if (lineOnBridge(tint))
        {
            _9292 = float3(0.3725490272045135498046875, 0.3647058904170989990234375, 0.3490196168422698974609375);
        }
        else
        {
            _9292 = select(float3(0.3098039329051971435546875, 0.3058823645114898681640625, 0.2980392277240753173828125), float3(0.3725490272045135498046875, 0.3647058904170989990234375, 0.3568627536296844482421875), bool3(tint.y < 0.100000001490116119384765625));
        }
        _9287 = _9292;
    }
    return _9287;
}

static inline __attribute__((always_inline))
float hairline(thread const float& from, thread const float& halfWidth, thread const float& pixel)
{
    float size = fast::max(pixel, 0.0040000001899898052215576171875);
    return fast::clamp(((halfWidth - abs(from)) / size) + 0.5, 0.0, 1.0) * fast::min(1.0, (2.0 * halfWidth) / size);
}

static inline __attribute__((always_inline))
float cutOut(thread const float2& from, thread const float2& halfSize, thread const float& pixel, thread const float& tone, thread float3& color)
{
    float2 edge = abs(from) - halfSize;
    float outside = fast::max(edge.x, edge.y);
    float inside = fast::clamp(0.5 - (outside / fast::max(pixel, 0.00999999977648258209228515625)), 0.0, 1.0);
    float param = outside;
    float param_1 = 0.02199999988079071044921875;
    float param_2 = pixel;
    color *= (mix(1.0, tone, inside) * (1.0 - (0.449999988079071044921875 * hairline(param, param_1, param_2))));
    return inside;
}

static inline __attribute__((always_inline))
void junction(thread const Avenue& road, thread const float& ragged, thread float3& color, thread float3& position)
{
    float2 centre = floor((position.xz + float2(24.0, 72.0)) / float2(96.0));
    float2 at = mod(position.xz + float2(24.0, 72.0), float2(96.0)) - float2(48.0);
    float2 param = centre + float2(7.0);
    float2 param_1 = centre + float2(23.0);
    float2 size = float2(grain(param), grain(param_1));
    if ((size.x + size.y) > 1.0)
    {
        return;
    }
    float2 param_2 = centre + float2(61.0);
    float2 param_3 = centre + float2(83.0);
    float2 middle = (float2(grain(param_2), grain(param_3)) * 6.0) - float2(3.0);
    float2 param_4 = (at - middle) + float2(0.0199999995529651641845703125 * ragged);
    float2 param_5 = float2(0.699999988079071044921875) + (size * 1.2999999523162841796875);
    float param_6 = fast::max(road.pixel.x, road.pixel.y);
    float param_7 = 0.7400000095367431640625;
    float3 param_8 = color;
    float _8536 = cutOut(param_4, param_5, param_6, param_7, param_8);
    color = param_8;
}

static inline __attribute__((always_inline))
float repairs(thread const Avenue& road, thread const float& ragged, thread float3& color)
{
    float behind = (road.along - 12.6000003814697265625) - 0.5;
    float second = step(17.3999996185302734375, behind);
    float pixel = fast::max(road.pixel.x, road.pixel.y);
    if (behind < 0.0)
    {
        return 0.0;
    }
    float2 key = float2((2.0 * floor((road.station + 24.0) / 48.0)) + second, road.side);
    float2 param = key + float2(3.099999904632568359375);
    float size = grain(param);
    float2 param_1 = key + float2(17.700000762939453125);
    float place = grain(param_1);
    float2 param_2 = key + float2(41.299999237060546875);
    float kind = grain(param_2);
    float2 here = float2(road.across, behind - (17.3999996185302734375 * second)) + float2(0.0199999995529651641845703125 * ragged);
    float closed = 0.0;
    if (kind < 0.3400000035762786865234375)
    {
        float2 param_3 = here - float2(5.30000019073486328125 + (0.89999997615814208984375 * place), 8.69999980926513671875);
        float2 param_4 = float2(0.4199999868869781494140625, 3.0 + (5.400000095367431640625 * size));
        float param_5 = pixel;
        float param_6 = 0.699999988079071044921875;
        float3 param_7 = color;
        float _8384 = cutOut(param_3, param_4, param_5, param_6, param_7);
        color = param_7;
        closed = _8384;
    }
    else
    {
        if (kind < 0.5)
        {
            float2 param_8 = here - float2(3.2999999523162841796875, 1.0 + (15.0 * place));
            float2 param_9 = float2(3.5, 0.550000011920928955078125);
            float param_10 = pixel;
            float param_11 = 0.7599999904632568359375;
            float3 param_12 = color;
            float _8407 = cutOut(param_8, param_9, param_10, param_11, param_12);
            color = param_12;
            closed = _8407;
        }
    }
    if (size > 0.4199999868869781494140625)
    {
        float2 param_13 = key + float2(77.0);
        float2 param_14 = key + float2(91.0);
        float2 middle = float2(mix(1.60000002384185791015625, 5.599999904632568359375, grain(param_13)), 2.0 + (13.3999996185302734375 * grain(param_14)));
        float tone = (kind > 0.7200000286102294921875) ? 1.12999999523162841796875 : 0.660000026226043701171875;
        float2 param_15 = here - middle;
        float2 param_16 = float2(0.60000002384185791015625, 0.5) + (float2(0.699999988079071044921875, 1.2000000476837158203125) * place);
        float param_17 = pixel;
        float param_18 = tone;
        float3 param_19 = color;
        float _8454 = cutOut(param_15, param_16, param_17, param_18, param_19);
        color = param_19;
        closed = fast::max(closed, _8454);
    }
    return closed;
}

static inline __attribute__((always_inline))
float oilStrip(thread const float& middle)
{
    return 1.0 - smoothstep(0.07999999821186065673828125, 0.519999980926513671875, middle);
}

static inline __attribute__((always_inline))
float2 cracks(thread const Avenue& road, thread const float4& bends, thread const float& ragged)
{
    float stretch = floor(road.station / 13.0);
    float cell = floor(road.station / 8.0);
    float seam = ((road.across - ((road.across < 2.099999904632568359375) ? 0.4600000083446502685546875 : 3.980000019073486328125)) + (0.300000011920928955078125 * (bends.y - 0.5))) + (0.017999999225139617919921875 * ragged);
    float2 param = float2(stretch, road.side + 5.0);
    float state = grain(param);
    float2 sealing = float2(step(state, 0.449999988079071044921875), step(0.449999988079071044921875, state) * step(state, 0.85000002384185791015625));
    float param_1 = seam;
    float param_2 = 0.0320000015199184417724609375;
    float param_3 = road.pixel.x;
    float param_4 = seam;
    float param_5 = 0.007000000216066837310791015625;
    float param_6 = road.pixel.x;
    float2 found = sealing * float2(hairline(param_1, param_2, param_3), hairline(param_4, param_5, param_6));
    float2 key = float2(cell, road.side + 11.0);
    float2 param_7 = key;
    float from = ((road.station - (8.0 * ((cell + 0.300000011920928955078125) + (0.4000000059604644775390625 * grain(param_7))))) + (2.400000095367431640625 * (bends.x - 0.5))) + (0.02999999932944774627685546875 * ragged);
    float2 param_8 = key + float2(29.0);
    float kind = grain(param_8);
    float2 param_9 = key + float2(53.0);
    float reach = step(abs(road.across - 7.5), 3.0 + (9.0 * grain(param_9)));
    float2 open = float2(step(kind, 0.300000011920928955078125), step(0.300000011920928955078125, kind) * step(kind, 0.62000000476837158203125)) * reach;
    float param_10 = from;
    float param_11 = 0.034000001847743988037109375;
    float param_12 = road.pixel.y;
    float param_13 = from;
    float param_14 = 0.007000000216066837310791015625;
    float param_15 = road.pixel.y;
    return fast::max(found, open * float2(hairline(param_10, param_11, param_12), hairline(param_13, param_14, param_15)));
}

static inline __attribute__((always_inline))
void avenueWear(thread const Avenue& road, thread const float4& bends, thread const float& ragged, thread float3& color, thread float& gloss, thread float3& position)
{
    if (road.along < 12.6000003814697265625)
    {
        Avenue param = road;
        float param_1 = ragged;
        float3 param_2 = color;
        junction(param, param_1, param_2, position);
        color = param_2;
        return;
    }
    if (road.across > 7.5)
    {
        return;
    }
    float clear = smoothstep(12.6000003814697265625, 14.80000019073486328125, road.along) * (1.0 - smoothstep(0.699999988079071044921875, 2.0, road.pixel.x));
    Avenue param_3 = road;
    float param_4 = ragged;
    float3 param_5 = color;
    float _8722 = repairs(param_3, param_4, param_5);
    color = param_5;
    float closed = _8722;
    float param_6 = road.across;
    float middle = laneMiddle(param_6);
    float param_7 = middle;
    float wheel = wheelPath(param_7);
    float param_8 = middle;
    float oil = oilStrip(param_8);
    float uneven = 0.64999997615814208984375 + (1.39999997615814208984375 * (bends.w - 0.5));
    color *= (1.0 + (clear * ((0.1500000059604644775390625 * wheel) - ((0.20000000298023223876953125 * oil) * uneven))));
    Avenue param_9 = road;
    float4 param_10 = bends;
    float param_11 = ragged;
    float2 split = (cracks(param_9, param_10, param_11) * clear) * (1.0 - closed);
    color = mix(color, float3(0.1500000059604644775390625, 0.1500000059604644775390625, 0.1550000011920928955078125), float3(0.819999992847442626953125 * split.x));
    color *= (1.0 - (0.550000011920928955078125 * split.y));
    if (bool(road.inbound))
    {
        float braking = smoothstep(12.69999980926513671875, 13.80000019073486328125, road.along) * (1.0 - smoothstep(16.0, 27.0, road.along));
        color *= (1.0 - (((0.300000011920928955078125 * braking) * wheel) * uneven));
    }
    float dirt = clear * smoothstep(6.099999904632568359375, 7.400000095367431640625, road.across + (1.5 * (bends.x - 0.5)));
    color *= mix(float3(1.0), float3(0.62000000476837158203125, 0.589999973773956298828125, 0.5299999713897705078125), float3(dirt));
    gloss += (((clear * ((0.0500000007450580596923828125 * wheel) + (0.0500000007450580596923828125 * oil))) + (0.1599999964237213134765625 * split.x)) - (0.0500000007450580596923828125 * dirt));
}

static inline __attribute__((always_inline))
bool isHighway(thread float4& tint)
{
    int param = 20;
    bool _8843 = tagged(param, tint);
    bool _8849;
    if (_8843)
    {
        _8849 = tint.x < 0.0500000007450580596923828125;
    }
    else
    {
        _8849 = _8843;
    }
    return _8849;
}

static inline __attribute__((always_inline))
void highwayWear(thread const float4& bends, thread float3& color, thread float& gloss, thread float4& tint)
{
    bool ramp = tint.y > 0.02999999932944774627685546875;
    float across = abs(tint.z - 0.5) * 20.3999996185302734375;
    float pixel = length(float2(dfdx(tint.z), dfdy(tint.z))) * 20.3999996185302734375;
    float _8875;
    if (ramp)
    {
        _8875 = across;
    }
    else
    {
        _8875 = abs(abs(across - 4.590000152587890625) - 2.0499999523162841796875);
    }
    float middle = _8875;
    float edge = ramp ? 3.5 : 8.6000003814697265625;
    float near = 1.0 - smoothstep(0.699999988079071044921875, 2.0, pixel);
    float uneven = 0.64999997615814208984375 + (1.39999997615814208984375 * (bends.w - 0.5));
    float param = middle;
    float wheel = near * wheelPath(param);
    float param_1 = middle;
    float oil = near * oilStrip(param_1);
    float dirt = near * smoothstep(edge, edge + 0.699999988079071044921875, across + (0.800000011920928955078125 * (bends.x - 0.5)));
    color *= ((1.0 + (0.12999999523162841796875 * wheel)) - ((0.17000000178813934326171875 * oil) * uneven));
    float param_2 = (across - 4.269999980926513671875) + (0.0599999986588954925537109375 * (bends.y - 0.5));
    float param_3 = 0.008000000379979610443115234375;
    float param_4 = pixel;
    color *= (1.0 - ((ramp ? 0.0 : 0.550000011920928955078125) * hairline(param_2, param_3, param_4)));
    color *= mix(float3(1.0), float3(0.660000026226043701171875, 0.62999999523162841796875, 0.569999992847442626953125), float3(dirt));
    gloss += (((0.0500000007450580596923828125 * wheel) + (0.0500000007450580596923828125 * oil)) - (0.0500000007450580596923828125 * dirt));
}

static inline __attribute__((always_inline))
Grain cityAsphalt(thread const bool& avenue, thread const bool& bridge, thread float3& color, thread Finish& finish, constant Frame& _1849, thread float& reliefWater, thread float& tileBlend, thread float& mineralShare, thread float3& offset, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr, thread float2& firstShift, thread float2& secondShift, thread float& tileDetail, thread float4& tint)
{
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = 0.041000001132488250732421875;
    float4 bends = noiseOn(param, param_1, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_2 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_3 = 0.430000007152557373046875;
    float ragged = (2.0 * noiseOn(param_2, param_3, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY).w) - 1.0;
    float gloss = 0.0;
    color *= ((1.0 + (0.1599999964237213134765625 * (bends.w - 0.5))) + (0.0500000007450580596923828125 * ragged));
    color *= (1.0 - (0.3400000035762786865234375 * smoothstep(0.0, 0.3499999940395355224609375, reliefWater)));
    if (avenue || bridge)
    {
        bool param_4 = bridge;
        Avenue param_5 = avenueHere(param_4, position, stepX, stepY);
        float4 param_6 = bends;
        float param_7 = ragged;
        float3 param_8 = color;
        float param_9 = gloss;
        avenueWear(param_5, param_6, param_7, param_8, param_9, position);
        color = param_8;
        gloss = param_9;
    }
    else
    {
        if (isHighway(tint))
        {
            float4 param_10 = bends;
            float3 param_11 = color;
            float param_12 = gloss;
            highwayWear(param_10, param_11, param_12, tint);
            color = param_11;
            gloss = param_12;
        }
    }
    int param_13 = 5;
    Face param_14 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float2 param_15 = float2(0.0);
    Grain _9137 = material(param_13, param_14, param_15, _1849, reliefWater, tileBlend, mineralShare, offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, firstShift, secondShift, tileDetail);
    Grain param_16 = _9137;
    Grain _9139 = dryGrain(param_16, reliefWater);
    Grain chips = _9139;
    Grain param_17 = chips;
    Face param_18 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float3 param_19 = color;
    Finish param_20 = finish;
    apply(param_17, param_18, param_19, param_20);
    color = param_19;
    finish = param_20;
    finish.gloss = fast::clamp(finish.gloss + gloss, 0.0, 1.0);
    return chips;
}

static inline __attribute__((always_inline))
void paintedLine(thread const Grain& chips, thread float3& color, thread Finish& finish, constant Frame& _1849, thread float3& offset, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, thread float4& tint)
{
    float pixel = fast::max(length(float2(dfdx(tint.z), dfdy(tint.z))) * 0.512000024318695068359375, 0.001000000047497451305389404296875);
    bool yellow = tint.x > 0.02999999932944774627685546875;
    float param = (tint.z - 0.5) * 0.512000024318695068359375;
    float param_1 = (tint.y > 0.100000001490116119384765625) ? 0.070000000298023223876953125 : 0.0500000007450580596923828125;
    float param_2 = pixel;
    float cover = hairline(param, param_1, param_2);
    float _9392;
    if (yellow)
    {
        _9392 = sqrt(cover);
    }
    else
    {
        _9392 = cover;
    }
    cover = _9392 * (1.0 - smoothstep(0.23999999463558197021484375, yellow ? 1.2000000476837158203125 : 0.60000002384185791015625, pixel));
    if (cover <= 0.0)
    {
        return;
    }
    float3 param_3 = select(float3(0.749019622802734375, 0.72549021244049072265625, 0.650980412960052490234375), float3(0.749019622802734375, 0.56862747669219970703125, 0.23137255012989044189453125), bool3(yellow));
    float param_4 = cover;
    Grain param_5 = chips;
    float3 param_6 = color;
    Finish param_7 = finish;
    roadPaint(param_3, param_4, param_5, param_6, param_7, _1849, offset, position, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, tint);
    color = param_6;
    finish = param_7;
}

static inline __attribute__((always_inline))
bool cityRoad(thread float4& tint)
{
    float3 param = float3(0.3725490272045135498046875, 0.3647058904170989990234375, 0.3529411852359771728515625);
    bool _8069 = painted(param, tint);
    bool _8077;
    if (!_8069)
    {
        float3 param_1 = float3(0.3725490272045135498046875, 0.3647058904170989990234375, 0.3490196168422698974609375);
        _8077 = painted(param_1, tint);
    }
    else
    {
        _8077 = _8069;
    }
    bool _8085;
    if (!_8077)
    {
        float3 param_2 = float3(0.3725490272045135498046875, 0.3647058904170989990234375, 0.3568627536296844482421875);
        _8085 = painted(param_2, tint);
    }
    else
    {
        _8085 = _8077;
    }
    bool _8095;
    if (!_8085)
    {
        float3 param_3 = float3(0.3098039329051971435546875, 0.3058823645114898681640625, 0.2980392277240753173828125);
        _8095 = painted(param_3, tint);
    }
    else
    {
        _8095 = _8085;
    }
    bool _8100;
    if (!_8095)
    {
        _8100 = isHighway(tint);
    }
    else
    {
        _8100 = _8095;
    }
    return _8100;
}

static inline __attribute__((always_inline))
void street(thread const float& dist, thread float3& color, thread Finish& finish, constant Frame& _1849, thread float& reliefWater, thread float& tileBlend, thread float& mineralShare, thread float3& offset, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr, thread float2& firstShift, thread float2& secondShift, thread float& tileDetail, thread float4& tint)
{
    float near = 1.0 - smoothstep(18.0, 60.0, dist);
    float2 p = position.xz;
    if (isLine(tint))
    {
        color = lineBed(tint);
        bool param = tint.y < 0.0199999995529651641845703125;
        bool param_1 = lineOnBridge(tint);
        float3 param_2 = color;
        Finish param_3 = finish;
        Grain _10753 = cityAsphalt(param, param_1, param_2, param_3, _1849, reliefWater, tileBlend, mineralShare, offset, position, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, firstShift, secondShift, tileDetail, tint);
        color = param_2;
        finish = param_3;
        Grain chips = _10753;
        Grain param_4 = chips;
        float3 param_5 = color;
        Finish param_6 = finish;
        paintedLine(param_4, param_5, param_6, _1849, offset, position, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, tint);
        color = param_5;
        finish = param_6;
        return;
    }
    if (cityRoad(tint))
    {
        if (isHighway(tint))
        {
            color = float3(0.3098039329051971435546875, 0.3058823645114898681640625, 0.2980392277240753173828125);
        }
        float3 param_7 = float3(0.3725490272045135498046875, 0.3647058904170989990234375, 0.3529411852359771728515625);
        float3 param_8 = float3(0.3725490272045135498046875, 0.3647058904170989990234375, 0.3490196168422698974609375);
        bool param_9 = painted(param_7, tint);
        bool param_10 = painted(param_8, tint);
        float3 param_11 = color;
        Finish param_12 = finish;
        Grain _10782 = cityAsphalt(param_9, param_10, param_11, param_12, _1849, reliefWater, tileBlend, mineralShare, offset, position, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, firstShift, secondShift, tileDetail, tint);
        color = param_11;
        finish = param_12;
        return;
    }
    if (color.x < 0.60000002384185791015625)
    {
        float track = abs(abs(mod(p.y + 11.5, 48.0) - 24.0) - 1.559999942779541015625);
        float wheel = smoothstep(0.2700000107288360595703125, 0.36000001430511474609375, color.x) * (1.0 - smoothstep(0.100000001490116119384765625, 0.5, abs(track - 0.7599999904632568359375)));
        float param_13 = wheel;
        float param_14 = near;
        float3 param_15 = color;
        Finish param_16 = finish;
        asphalt(param_13, param_14, param_15, param_16, _1849, reliefWater, tileBlend, mineralShare, offset, position, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, firstShift, secondShift, tileDetail);
        color = param_15;
        finish = param_16;
        return;
    }
    float2 slab = floor(p * float2(0.5, 1.0));
    float2 param_17 = slab;
    float2 param_18 = slab + float2(31.700000762939453125);
    float2 tone = float2(grain(param_17), grain(param_18)) - float2(0.5);
    int param_19 = 6;
    Face param_20 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float2 param_21 = tone;
    Grain _10845 = material(param_19, param_20, param_21, _1849, reliefWater, tileBlend, mineralShare, offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, firstShift, secondShift, tileDetail);
    Grain param_22 = _10845;
    Face param_23 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float3 param_24 = color;
    Finish param_25 = finish;
    apply(param_22, param_23, param_24, param_25);
    color = param_24;
    finish = param_25;
    finish.normal = fast::normalize(finish.normal + ((float3(tone.x, 0.0, tone.y) * near) * 0.017999999225139617919921875));
    Face param_26 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_27 = 0.071000002324581146240234375;
    color *= ((0.9700000286102294921875 + (0.300000011920928955078125 * (noiseOn(param_26, param_27, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY).x - 0.5))) + ((near * 0.12999999523162841796875) * tone.x));
}

static inline __attribute__((always_inline))
float3 paintedSteel(thread const Face& face, thread const float& share, thread Finish& finish, constant Frame& _1849, thread float3& offset, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr)
{
    if (int3(materialMap.get_width(), materialMap.get_height(), materialMap.get_array_size()).z <= 15)
    {
        return float3(1.0, 0.0, 0.0);
    }
    float scale = 0.800000011920928955078125;
    Face param = face;
    float param_1 = scale;
    float3 at = float3(pattern(param, param_1, _1849, offset), 15.0);
    Face param_2 = face;
    float3 param_3 = stepX;
    float2 dx = along(param_2, param_3) * scale;
    Face param_4 = face;
    float3 param_5 = stepY;
    float2 dy = along(param_4, param_5) * scale;
    float3 coat_1 = sqrt(materialMap.sample(materialMapSmplr, at.xy, uint(rint(at.z)), gradient2d(dx, dy)).xyz);
    float4 shape = reliefMap.sample(reliefMapSmplr, at.xy, uint(rint(at.z)), gradient2d(dx, dy));
    float3 param_6 = finish.normal;
    Face param_7 = face;
    float2 param_8 = ((shape.xy * 2.0) - float2(1.0039999485015869140625)) * share;
    finish = Finish{ tilt(param_6, param_7, param_8), mix(finish.gloss, 1.0 - shape.z, share), mix(1.0, shape.w, share) };
    return float3(coat_1.x / 0.62000000476837158203125, coat_1.y, coat_1.z - 0.5);
}

static inline __attribute__((always_inline))
bool hasWallUV(thread float2& secondary)
{
    return secondary.x >= 0.00999999977648258209228515625;
}

static inline __attribute__((always_inline))
float pavingRunoff(thread float4& dirt, constant Frame& _1849, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = 0.0719999969005584716796875;
    dirt = noiseOn(param, param_1, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    return smoothstep(0.5099999904632568359375, 0.730000019073486328125, dirt.w + (0.2199999988079071044921875 * (dirt.y - 0.5)));
}

static inline __attribute__((always_inline))
float2 pavingWater(thread const float& stain, thread const float& grit, constant Frame& _1849, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, thread float2& uv)
{
    float4 param;
    float _6996 = pavingRunoff(param, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    float4 dirt = param;
    float runoff = _6996;
    float pool = smoothstep(0.36000001430511474609375, 0.670000016689300537109375, (0.560000002384185791015625 * dirt.x) + (0.439999997615814208984375 * stain));
    float reach = 1.0 - smoothstep(0.0, mix(0.119999997317790985107421875, 0.3300000131130218505859375, runoff), uv.y);
    return float2((0.0900000035762786865234375 + (0.430000007152557373046875 * pool)) + (0.1500000059604644775390625 * runoff), reach * ((0.20999999344348907470703125 + (0.519999980926513671875 * runoff)) + (0.2700000107288360595703125 * grit)));
}

static inline __attribute__((always_inline))
void iron(thread const bool& bent, thread const float& dist, thread const float& rainExposure, thread const float& sky, thread float3& color, thread Finish& finish, thread float4& weather, constant Frame& _1849, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr, thread float2& uv, thread float2& secondary)
{
    float close = 1.0 - smoothstep(9.0, 62.0, dist);
    float exposed_1 = smoothstep(0.1500000059604644775390625, 0.64999997615814208984375, rainExposure);
    float3 param = finish.normal;
    bool param_1 = bent;
    Face _7730 = faceOf(param, param_1);
    Face face = _7730;
    finish.gloss = 0.319999992847442626953125;
    if (close <= 0.0)
    {
        return;
    }
    float painted_1 = close * fast::max(exposed_1, 0.75 * smoothstep(0.0599999986588954925537109375, 0.23999999463558197021484375, sky));
    float near = close * exposed_1;
    Face param_2 = face;
    float param_3 = painted_1;
    Finish param_4 = finish;
    float3 _7756 = paintedSteel(param_2, param_3, param_4, _1849, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
    finish = param_4;
    float3 coat_1 = _7756;
    Face param_5 = face;
    float param_6 = 0.1640000045299530029296875;
    float4 group = noiseOn(param_5, param_6, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_7 = face;
    float param_8 = 1.58000004291534423828125;
    float4 chip = noiseOn(param_7, param_8, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_9 = Face{ face.side, face.up * 0.104999996721744537353515625 };
    float param_10 = 0.430000007152557373046875;
    float4 flow = noiseOn(param_9, param_10, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    float splash = 0.0;
    bool _7784 = face.up.y >= 0.939999997615814208984375;
    bool _7788;
    if (_7784)
    {
        _7788 = hasWallUV(secondary);
    }
    else
    {
        _7788 = _7784;
    }
    bool _7794;
    if (_7788)
    {
        _7794 = uv.y < 0.3300000131130218505859375;
    }
    else
    {
        _7794 = _7788;
    }
    if (_7794)
    {
        float param_11 = group.w;
        float param_12 = chip.y;
        splash = pavingWater(param_11, param_12, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY, uv).y;
    }
    float flaking = ((((0.62000000476837158203125 * group.x) + (0.23999999463558197021484375 * chip.w)) + (0.14000000059604644775390625 * chip.x)) + (0.0810000002384185791015625 * splash)) + (0.550000011920928955078125 * coat_1.z);
    float rust = smoothstep(0.689999997615814208984375, 0.72200000286102294921875, flaking);
    float bare = (coat_1.y * smoothstep(0.540000021457672119140625, 0.660000026226043701171875, (0.699999988079071044921875 * group.w) + (0.300000011920928955078125 * chip.w))) * (1.0 - rust);
    float trail = smoothstep(0.5099999904632568359375, 0.730000019073486328125, flow.x) * smoothstep(0.430000007152557373046875, 0.699999988079071044921875, group.w);
    color *= (mix(1.0, coat_1.x, painted_1) * (1.0 + ((painted_1 * (group.w - 0.5)) * 0.310000002384185791015625)));
    color *= (float3(1.0) - (((float3(0.119999997317790985107421875, 0.3499999940395355224609375, 0.4699999988079071044921875) * trail) + float3(0.2199999988079071044921875 * splash)) * near));
    float3 oxide = mix(float3(0.20000000298023223876953125, 0.0900000035762786865234375, 0.04500000178813934326171875), float3(0.660000026226043701171875, 0.3300000131130218505859375, 0.119999997317790985107421875), float3(fast::clamp((0.5 + (2.2000000476837158203125 * coat_1.z)) + (0.699999988079071044921875 * (chip.y - 0.5)), 0.0, 1.0)));
    float lip = smoothstep(0.6549999713897705078125, 0.689999997615814208984375, flaking) * (1.0 - rust);
    color *= (1.0 - ((0.37999999523162841796875 * near) * lip));
    color = mix(color, oxide, float3(near * rust));
    color = mix(color, float3(0.300000011920928955078125, 0.17000000178813934326171875, 0.10999999940395355224609375) * coat_1.x, float3(near * bare));
    finish.gloss *= (1.0 - (near * fast::max(rust, 0.699999988079071044921875 * bare)));
    float fresh = ((near * rainExposure) * pouring(weather, _1849)) * splash;
    color *= (1.0 - (0.1599999964237213134765625 * fresh));
    finish.gloss = mix(finish.gloss, 0.560000002384185791015625, fresh * (1.0 - rust));
}

static inline __attribute__((always_inline))
Damp wetWall(thread const float4& stain, thread const float4& fleck, thread const float& flow, thread const float& wick, constant Frame& _1849, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, thread float2& uv, thread float2& secondary)
{
    if (!hasWallUV(secondary))
    {
        return Damp{ 0.0, 0.0, 0.0, 0.0 };
    }
    float edge = secondary.x - abs(uv.x);
    float pipe = 1.0 - smoothstep(0.0599999986588954925537109375, 0.20999999344348907470703125 + (0.23000000417232513427734375 * stain.y), abs(edge - 0.540000021457672119140625));
    float leak = (pipe * smoothstep(0.2899999916553497314453125, 0.62000000476837158203125, flow)) * (0.25 + (0.75 * stain.w));
    if (uv.y > 1.2999999523162841796875)
    {
        return Damp{ 0.0, 0.0, 0.0, leak };
    }
    float param = stain.w;
    float param_1 = fleck.y;
    float2 paving = pavingWater(param, param_1, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY, uv);
    float rise = (paving.x + (0.1599999964237213134765625 * leak)) + wick;
    float line = ((uv.y - rise) - (0.20000000298023223876953125 * (fleck.x - 0.5))) - (0.07999999821186065673828125 * (fleck.w - 0.5));
    float base = 1.0 - smoothstep(-0.189999997615814208984375, 0.0599999986588954925537109375, line);
    float rim = (1.0 - smoothstep(0.0, 0.07500000298023223876953125, abs(line))) * smoothstep(0.4000000059604644775390625, 0.63999998569488525390625, fleck.w);
    return Damp{ base, rim, paving.y, leak };
}

static inline __attribute__((always_inline))
void masonry(thread const bool& salt, thread const float& joint, thread const float4& fleck, thread const float& exposure, thread const float& near, thread float3& color, thread Finish& finish)
{
    float rough = ((0.38999998569488525390625 * fleck.w) + (0.2700000107288360595703125 * fleck.y)) + (0.3400000035762786865234375 * fleck.x);
    float chalk = smoothstep(0.5, 0.769999980926513671875, rough + (0.189999997615814208984375 * joint));
    float deposit = (near * exposure) * chalk;
    float3 lime = select(float3(0.730000019073486328125, 0.670000016689300537109375, 0.569999992847442626953125), float3(0.88999998569488525390625, 0.85000002384185791015625, 0.7599999904632568359375), bool3(salt));
    color = mix(color, lime, float3(deposit * (salt ? 0.62999999523162841796875 : 0.2599999904632568359375)));
    finish.gloss *= (1.0 - deposit);
}

static inline __attribute__((always_inline))
float wallMoisture(thread const float& shade, thread float4& weather, constant Frame& _1849)
{
    float retained = smoothstep(0.3499999940395355224609375 * (1.0 - shade), 1.0, weather.w);
    return mix(retained, weather.w, rainfall(weather)) * (1.0 - cold(_1849));
}

static inline __attribute__((always_inline))
void patina(thread const int& tag_1, thread const bool& bent, thread const float& dist, thread const float& rainExposure, thread float3& color, thread Finish& finish, thread float4& weather, constant Frame& _1849, thread float& reliefWater, thread float& tileBlend, thread float& mineralShare, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr, thread float2& firstShift, thread float2& secondShift, thread float& tileDetail, thread float2& uv, thread float2& secondary)
{
    float3 param = finish.normal;
    bool param_1 = bent;
    Face _7149 = faceOf(param, param_1);
    Face face = _7149;
    bool salt = tag_1 == 60;
    int _7155;
    if (salt)
    {
        _7155 = 8;
    }
    else
    {
        _7155 = tag_1 - 48;
    }
    int layer = _7155;
    int param_2 = layer;
    Face param_3 = face;
    float2 param_4 = float2(0.0);
    Grain _7168 = material(param_2, param_3, param_4, _1849, reliefWater, tileBlend, mineralShare, offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, firstShift, secondShift, tileDetail);
    Grain surface = _7168;
    float far = smoothstep(40.0, 160.0, dist);
    surface.tone = mix(surface.tone, float3(1.0), float3(((layer == 8) ? 0.5 : 0.85000002384185791015625) * smoothstep(80.0, 240.0, dist)));
    Face param_5 = face;
    float param_6 = 0.0529999993741512298583984375;
    float4 stain = noiseOn(param_5, param_6, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    bool _7195 = face.up.y >= 0.939999997615814208984375;
    bool _7199;
    if (_7195)
    {
        _7199 = hasWallUV(secondary);
    }
    else
    {
        _7199 = _7195;
    }
    bool wall = _7199;
    float shade = fast::clamp(0.4799999892711639404296875 - dot(finish.normal, float3(0.1599999964237213134765625, 0.0, wall ? 0.37000000476837158203125 : (-0.37000000476837158203125))), 0.0, 1.0);
    Grain param_7 = surface;
    Face param_8 = face;
    float3 param_9 = color;
    Finish param_10 = finish;
    apply(param_7, param_8, param_9, param_10);
    color = param_9;
    finish = param_10;
    color *= (1.0 + (0.23999999463558197021484375 * (stain.x - 0.5)));
    if (layer == 8)
    {
        color *= (float3(1.0) + (float3(0.3400000035762786865234375, 0.5, 0.560000002384185791015625) * (far * (stain.y - 0.5))));
    }
    float near = 1.0 - smoothstep(16.0, 79.0, dist);
    if (near <= 0.0)
    {
        return;
    }
    Face param_11 = face;
    float param_12 = 0.689999997615814208984375;
    float4 fleck = noiseOn(param_11, param_12, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    float island = (0.680000007152557373046875 * stain.w) + (0.319999992847442626953125 * fleck.x);
    bool _7268 = layer == 9;
    bool _7277;
    if (!_7268)
    {
        _7277 = (layer == 6) && (!wall);
    }
    else
    {
        _7277 = _7268;
    }
    if (_7277)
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
    Face param_13 = Face{ face.side, face.up * 0.082999996840953826904296875 };
    float param_14 = 0.2899999916553497314453125;
    float4 streak = noiseOn(param_13, param_14, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    float runoff = smoothstep(0.4799999892711639404296875, 0.73500001430511474609375, (0.550000011920928955078125 * stain.x) + (0.449999988079071044921875 * streak.x));
    float drip = smoothstep(0.550000011920928955078125, 0.810000002384185791015625, streak.w) * smoothstep(0.4000000059604644775390625, 0.670000016689300537109375, stain.w);
    float recess_1 = 1.0 - smoothstep(0.23000000417232513427734375, 0.87000000476837158203125, surface.height);
    float4 param_15 = stain;
    float4 param_16 = fleck;
    float param_17 = streak.w;
    float param_18 = (0.14000000059604644775390625 * shade) + (0.07999999821186065673828125 * recess_1);
    Damp wet = wetWall(param_15, param_16, param_17, param_18, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY, uv, secondary);
    color *= (float3(1.0) - (((float3(0.23000000417232513427734375, 0.23000000417232513427734375, 0.189999997615814208984375) * runoff) + (float3(0.20000000298023223876953125, 0.2599999904632568359375, 0.310000002384185791015625) * drip)) * near));
    if ((layer == 6) && wall)
    {
        float moss_1 = (fast::max(wet.base, 0.699999988079071044921875 * wet.leak) * (0.3499999940395355224609375 + (0.64999997615814208984375 * shade))) * smoothstep(0.4199999868869781494140625, 0.660000026226043701171875, (0.60000002384185791015625 * fleck.x) + (0.4000000059604644775390625 * recess_1));
        color = mix(color, float3(0.20000000298023223876953125, 0.23000000417232513427734375, 0.14000000059604644775390625), float3((0.4199999868869781494140625 * near) * moss_1));
    }
    else
    {
        if (layer == 8)
        {
            float bloom = fast::max(smoothstep(0.5299999713897705078125, 0.74500000476837158203125, island), ((0.37999999523162841796875 * wet.base) + (0.60000002384185791015625 * wet.rim)) + (0.4199999868869781494140625 * wet.leak));
            bool param_19 = salt;
            float param_20 = recess_1;
            float4 param_21 = fleck;
            float param_22 = fast::min(1.0, bloom);
            float param_23 = near;
            float3 param_24 = color;
            Finish param_25 = finish;
            masonry(param_19, param_20, param_21, param_22, param_23, param_24, param_25);
            color = param_24;
            finish = param_25;
        }
        else
        {
            if (layer == 7)
            {
                float chip = (((0.569999992847442626953125 * island) + (0.2800000011920928955078125 * fleck.w)) + (0.1500000059604644775390625 * streak.x)) + (0.0500000007450580596923828125 * (wet.base + wet.rim));
                float edge = smoothstep(0.670000016689300537109375, 0.709999978542327880859375, chip);
                color *= (1.0 - ((near * 0.23999999463558197021484375) * edge));
                color = mix(color, float3(0.550000011920928955078125, 0.4799999892711639404296875, 0.37999999523162841796875) * (0.730000019073486328125 + (0.430000007152557373046875 * fleck.y)), float3(near * smoothstep(0.699999988079071044921875, 0.7400000095367431640625, chip)));
            }
            else
            {
                if (layer == 10)
                {
                    float bare = smoothstep(0.540000021457672119140625, 0.7599999904632568359375, ((0.37999999523162841796875 * streak.w) + (0.38999998569488525390625 * island)) + (0.23000000417232513427734375 * fleck.y));
                    float3 wood = mix(float3(0.61000001430511474609375, 0.5299999713897705078125, 0.430000007152557373046875), float3(0.430000007152557373046875, 0.449999988079071044921875, 0.38999998569488525390625), float3(wet.base * shade));
                    color = mix(color, wood * surface.tone, float3((near * bare) * 0.7799999713897705078125));
                }
            }
        }
    }
    if (!wall)
    {
        return;
    }
    if ((layer == 6) || (layer == 7))
    {
        color = mix(color, float3(0.790000021457672119140625, 0.769999980926513671875, 0.699999988079071044921875), float3((near * wet.rim) * (0.12999999523162841796875 - (0.070000000298023223876953125 * shade))));
    }
    float grime = wet.splash + ((wet.base * recess_1) * (0.25 + (0.60000002384185791015625 * fleck.y)));
    color *= (1.0 - (near * (((wet.base * (0.07999999821186065673828125 + (0.100000001490116119384765625 * shade))) + (0.25 * wet.leak)) + (0.14000000059604644775390625 * grime))));
    float running = pouring(weather, _1849) * fast::max(wet.splash, fast::max(wet.leak, drip));
    float param_26 = shade;
    float fresh = (near * rainExposure) * fast::max(running, wallMoisture(param_26, weather, _1849) * wet.base);
    color *= (float3(1.0) - (float3(0.189999997615814208984375, 0.17000000178813934326171875, 0.1500000059604644775390625) * fresh));
    finish.gloss = mix(finish.gloss, 0.4799999892711639404296875, fresh * (0.680000007152557373046875 - (0.36000001430511474609375 * recess_1)));
}

static inline __attribute__((always_inline))
float3 restNormal(thread const float3& n, thread float3& stepX, thread float3& stepY, thread float3& rest)
{
    float3 facing = cross(dfdx(rest), dfdy(rest));
    return (facing * sign(dot(cross(stepX, stepY), n))) / float3(fast::max(length(facing), 9.9999999600419720025001879548654e-13));
}

static inline __attribute__((always_inline))
float outside(thread const float3& n, thread const bool& lacquered, thread float3& rest, thread float3& weathered)
{
    bool _14171;
    if (!lacquered)
    {
        _14171 = weathered.z < 0.0;
    }
    else
    {
        _14171 = lacquered;
    }
    if (_14171)
    {
        return 1.0;
    }
    float away = dot(n, rest - float3(0.0, 0.75, 0.0));
    return fast::max(smoothstep(0.5, 0.7200000286102294921875, away), smoothstep(0.550000011920928955078125, 0.4000000059604644775390625, rest.y) * smoothstep(0.0, 0.20000000298023223876953125, away));
}

static inline __attribute__((always_inline))
Side standing(thread const float3& n, thread float3& rest)
{
    float3 a = abs(n);
    if (a.y > fast::max(a.x, a.z))
    {
        return Side{ n, float2(rest.x, rest.z) };
    }
    float _13686;
    if (a.x > a.z)
    {
        _13686 = rest.z;
    }
    else
    {
        _13686 = rest.x;
    }
    return Side{ n, float2(_13686, -rest.y) };
}

static inline __attribute__((always_inline))
float4 stain(thread const float2& place, thread const float2& scale, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    return noiseMap.sample(noiseMapSmplr, (place * scale), gradient2d(scale * dfdx(place), scale * dfdy(place)));
}

static inline __attribute__((always_inline))
float dirtOn(thread const Side& side, thread const float& speckle, thread const float& cloud, thread float3& rest, thread float3& weathered)
{
    if (weathered.z == (-1.0))
    {
        return 0.550000011920928955078125 + (0.449999988079071044921875 * cloud);
    }
    float height = rest.y + (0.550000011920928955078125 * (cloud - 0.5));
    float low = 1.0 - smoothstep(0.300000011920928955078125, 0.920000016689300537109375, height);
    float tail = smoothstep(0.3499999940395355224609375, 0.75, side.normal.z) * (1.0 - smoothstep(0.60000002384185791015625, 1.60000002384185791015625, height));
    float splashes = smoothstep(0.540000021457672119140625, 0.660000026226043701171875, speckle) * (1.0 - smoothstep(0.550000011920928955078125, 1.2000000476837158203125, height));
    return fast::max(fast::max(low, 0.89999997615814208984375 * tail), fast::max(0.85000002384185791015625 * splashes, (0.300000011920928955078125 * cloud) + 0.0500000007450580596923828125));
}

static inline __attribute__((always_inline))
Side driving(thread const float3& n, thread float3& rest)
{
    float3 a = abs(n);
    if (a.z > fast::max(a.x, a.y))
    {
        float _13721;
        if (n.z < 0.0)
        {
            _13721 = rest.y;
        }
        else
        {
            _13721 = -rest.y;
        }
        return Side{ n, float2(rest.x, _13721) };
    }
    float _13740;
    if (a.x > a.y)
    {
        _13740 = rest.y;
    }
    else
    {
        _13740 = rest.x;
    }
    return Side{ n, float2(_13740, rest.z) };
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
float3 runsOn(thread const float2& place, thread const float& share, thread const float& pixel, constant Frame& _1849)
{
    float column = floor(place.x / 0.034000001847743988037109375);
    float2 param = float2(column, 3.7000000476837158203125);
    float seed = grain(param);
    float turn = ((place.y / 0.4600000083446502685546875) + (9.0 * seed)) - (_1849.time * (0.1599999964237213134765625 + (0.300000011920928955078125 * seed)));
    float age = 1.0 - fract(turn);
    float fade = 1.0 - smoothstep(0.0024999999441206455230712890625, 0.0089999996125698089599609375, pixel);
    bool _13916 = fade <= 0.0;
    bool _13930;
    if (!_13916)
    {
        float2 param_1 = float2(column, mod(floor(turn), 512.0) + 0.5);
        _13930 = grain(param_1) >= share;
    }
    else
    {
        _13930 = _13916;
    }
    if (_13930)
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
float filmOn(thread const Side& still, thread const Side& moving, thread const float& level0, thread const float& speed, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float2 param = still.place;
    float2 param_1 = mix(float2(1.89999997615814208984375, 0.14000000059604644775390625), float2(0.800000011920928955078125), float2(step(0.5, level0)));
    float resting = stain(param, param_1, noiseMap, noiseMapSmplr).x;
    float2 param_2 = moving.place;
    float2 param_3 = float2(1.89999997615814208984375, 0.14000000059604644775390625);
    return smoothstep(0.300000011920928955078125, 0.699999988079071044921875, mix(resting, stain(param_2, param_3, noiseMap, noiseMapSmplr).x, speed));
}

static inline __attribute__((always_inline))
float waterOn(thread const float3& n, thread const float& wet, thread const float& speed, thread float3& bent, constant Frame& _1849, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, thread float3& rest)
{
    float3 param = n;
    Side still = standing(param, rest);
    float3 param_1 = n;
    Side moving = driving(param_1, rest);
    float pixel = length(fwidth(rest));
    float running = fast::clamp((1.39999997615814208984375 * wet) - 0.4000000059604644775390625, 0.0, 1.0);
    float level0 = smoothstep(0.75, 0.89999997615814208984375, n.y);
    float2 param_2 = still.place;
    float param_3 = 0.01600000075995922088623046875;
    float param_4 = 0.85000002384185791015625 * wet;
    float param_5 = pixel;
    float2 param_6 = still.place + float2(3.2999999523162841796875);
    float param_7 = 0.0089999996125698089599609375;
    float param_8 = 0.699999988079071044921875 * wet;
    float param_9 = pixel;
    float3 beads = beadsOn(param_2, param_3, param_4, param_5) + (beadsOn(param_6, param_7, param_8, param_9) * 0.699999988079071044921875);
    float2 param_10 = still.place;
    float param_11 = 0.800000011920928955078125 * running;
    float param_12 = pixel;
    float3 down = runsOn(param_10, param_11, param_12, _1849) * ((1.0 - speed) * (1.0 - level0));
    float2 param_13 = moving.place;
    float param_14 = 0.949999988079071044921875 * running;
    float param_15 = pixel;
    float3 back = runsOn(param_13, param_14, param_15, _1849) * speed;
    float3 param_16 = bent;
    float2 param_17 = still.place;
    float2 param_18 = beads.xy + down.xy;
    bent = rippled(param_16, param_17, param_18, stepX, stepY);
    float3 param_19 = bent;
    float2 param_20 = moving.place;
    float2 param_21 = back.xy;
    bent = rippled(param_19, param_20, param_21, stepX, stepY);
    Side param_22 = still;
    Side param_23 = moving;
    float param_24 = level0;
    float param_25 = speed;
    return fast::max(wet * (0.5 + (0.2199999988079071044921875 * filmOn(param_22, param_23, param_24, param_25, noiseMap, noiseMapSmplr))), fast::max(beads.z, fast::max(down.z, back.z)));
}

static inline __attribute__((always_inline))
void driven(thread const bool& lacquered, thread float3& base, thread Finish& finish, thread float& metal, constant Frame& _1849, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, thread float3& rest, thread float3& weathered)
{
    float3 param = finish.normal;
    float3 n = restNormal(param, stepX, stepY, rest);
    float3 param_1 = n;
    bool param_2 = lacquered;
    float skin = outside(param_1, param_2, rest, weathered);
    if (skin <= 0.0)
    {
        return;
    }
    float wet = fast::max(weathered.x, 0.0) * skin;
    if (weathered.y > 0.0)
    {
        float3 param_3 = n;
        Side side = standing(param_3, rest);
        float2 param_4 = side.place;
        float2 param_5 = float2(0.89999997615814208984375);
        float4 broad = stain(param_4, param_5, noiseMap, noiseMapSmplr);
        float2 param_6 = side.place + float2(0.37000000476837158203125);
        float2 param_7 = float2(5.0);
        float4 fine = stain(param_6, param_7, noiseMap, noiseMapSmplr);
        Side param_8 = side;
        float param_9 = fine.w;
        float param_10 = broad.x;
        float cover = ((sqrt(weathered.y) * skin) * dirtOn(param_8, param_9, param_10, rest, weathered)) * (0.75 + (0.5 * fine.x));
        bool _14317;
        if (!lacquered)
        {
            _14317 = weathered.z == (-1.0);
        }
        else
        {
            _14317 = lacquered;
        }
        cover = fast::min(cover, 1.0) * (_14317 ? 0.87999999523162841796875 : 0.4199999868869781494140625);
        float3 dirt = mix(float3(0.560000002384185791015625, 0.5, 0.4199999868869781494140625), float3(0.449999988079071044921875, 0.38999998569488525390625, 0.310000002384185791015625), float3(broad.w)) * mix(1.0, 0.62000000476837158203125, wet);
        base = mix(base, dirt, float3(cover));
        finish.gloss *= (1.0 - (0.85000002384185791015625 * cover));
        metal *= (1.0 - cover);
    }
    if (wet <= 0.0)
    {
        return;
    }
    float _14355;
    if (weathered.z < 0.0)
    {
        _14355 = 0.0;
    }
    else
    {
        _14355 = fract(weathered.z);
    }
    float3 param_11 = n;
    float param_12 = wet;
    float param_13 = _14355;
    float3 param_14 = finish.normal;
    float _14371 = waterOn(param_11, param_12, param_13, param_14, _1849, noiseMap, noiseMapSmplr, stepX, stepY, rest);
    finish.normal = param_14;
    float water = _14371;
    finish.gloss = mix(finish.gloss, 0.920000016689300537109375, water);
    base *= (1.0 - (0.23999999463558197021484375 * water));
}

static inline __attribute__((always_inline))
void wear(thread const float& dist, thread const float& traffic, thread const float& edge, thread const bool& sealed, thread float3& color, thread Finish& finish, constant Frame& _1849, thread float& pavedShare, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr)
{
    if (dist >= 73.0)
    {
        return;
    }
    float near = pavedShare * (1.0 - smoothstep(22.0, 73.0, dist));
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = 0.006099999882280826568603515625;
    float4 site = noiseOn(param, param_1, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    float4 param_2;
    float _6659 = pavingRunoff(param_2, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    float4 dirt = param_2;
    float runoff = _6659;
    float stress = ((((0.62999999523162841796875 * site.x) + (0.1599999964237213134765625 * site.w)) + (0.20999999344348907470703125 * dirt.x)) + (0.04500000178813934326171875 * traffic)) + (0.0350000001490116119384765625 * edge);
    float age = smoothstep(0.4900000095367431640625, 0.665000021457672119140625, stress);
    float amount = age * smoothstep(0.2899999916553497314453125, 0.579999983310699462890625, dirt.x + (0.1599999964237213134765625 * (dirt.w - 0.5)));
    float scale = 0.12999999523162841796875;
    float param_3 = scale;
    float3 at = float3(ground(param_3, _1849, offset), 14.0);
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
    color = mix(color, aggregate, float3(hole * (sealed ? 0.439999997615814208984375 : 0.89999997615814208984375)));
    color *= (1.0 - (exposed_1 * ((0.5299999713897705078125 * mask.x) + (0.23000000417232513427734375 * mask.y))));
    color *= (float3(1.0) - (float3(0.839999973773956298828125, 0.89999997615814208984375, 1.0) * (near * ((edge * 0.14000000059604644775390625) + (runoff * (0.07299999892711639404296875 + (0.180000007152557373046875 * age)))))));
    color = mix(color, float3(0.2700000107288360595703125, 0.2899999916553497314453125, 0.1599999964237213134765625), float3((((near * edge) * runoff) * (1.0 - traffic)) * 0.3300000131130218505859375));
    float3 param_4 = finish.normal;
    Face param_5 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float2 param_6 = ((depth.xy * 2.0) - float2(1.0039999485015869140625)) * exposed_1;
    finish.normal = tilt(param_4, param_5, param_6);
    finish.open *= mix(1.0, depth.w, exposed_1);
    finish.gloss = mix(finish.gloss, 0.0900000035762786865234375, hole);
}

static inline __attribute__((always_inline))
float trackShade(thread const float2& place, thread const float3& color, constant Frame& _1849, texture2d_array<float> stampMap, sampler stampMapSmplr)
{
    float4 param = _1849.trodden[0];
    float2 param_1 = place;
    float flattened = smoothstep(0.75, 1.0, stampAt(param, param_1, stampMap, stampMapSmplr).w);
    return 1.0 - ((0.2599999904632568359375 * flattened) * smoothstep(0.00999999977648258209228515625, 0.0900000035762786865234375, color.y - fast::max(color.x, color.z)));
}

static inline __attribute__((always_inline))
float lane(thread float3& position, thread float2& uv, thread float2& secondary, thread float4& tint)
{
    int param = 16;
    bool _24117 = tagged(param, tint);
    bool _24123;
    if (_24117)
    {
        _24123 = uv.x < 0.0;
    }
    else
    {
        _24123 = _24117;
    }
    if (_24123)
    {
        float wheel = 1.0 - smoothstep(0.300000011920928955078125, 0.62000000476837158203125, abs(abs(abs(uv.y) - 1.9500000476837158203125) - 0.7400000095367431640625));
        float road = smoothstep(-1.85000002384185791015625, -1.230000019073486328125, secondary.y);
        return mix(0.25, mix(0.5, 1.0, wheel), road) * (1.0 - smoothstep(-0.3499999940395355224609375, 0.0, uv.x));
    }
    int param_1 = 31;
    if (tagged(param_1, tint))
    {
        return isLine(tint) ? 0.5 : 0.550000011920928955078125;
    }
    int param_2 = 20;
    bool _24159 = !tagged(param_2, tint);
    bool _24166;
    if (!_24159)
    {
        _24166 = tint.x >= 0.60000002384185791015625;
    }
    else
    {
        _24166 = _24159;
    }
    if (_24166)
    {
        return 0.0;
    }
    if (cityRoad(tint))
    {
        return 0.5;
    }
    float track = abs(abs(mod(position.z + 11.5, 48.0) - 24.0) - 1.559999942779541015625);
    return mix(0.5, 1.0, smoothstep(0.2700000107288360595703125, 0.36000001430511474609375, tint.x) * (1.0 - smoothstep(0.20000000298023223876953125, 0.62000000476837158203125, abs(track - 0.7599999904632568359375))));
}

static inline __attribute__((always_inline))
float3 kerbed(thread const float3& n, thread const bool& ground_1, thread const float& dist, thread float3& rest)
{
    float height = abs(rest.y);
    float _24293;
    if (height < 0.0199999995529651641845703125)
    {
        _24293 = 1.0;
    }
    else
    {
        _24293 = smoothstep(25.0, 50.0, dist);
    }
    float filled = _24293;
    float3 _24305;
    if (ground_1 || (height < 0.119999997317790985107421875))
    {
        _24305 = fast::normalize(mix(n, float3(0.0, 1.0, 0.0), float3(filled)));
    }
    else
    {
        _24305 = n;
    }
    return _24305;
}

static inline __attribute__((always_inline))
float rime(thread const float3& n, thread const float& free, thread const float& sheltered, constant Frame& _1849, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    float night = 1.0 - smoothstep(0.0500000007450580596923828125, 0.37999999523162841796875, _1849.skySun.y);
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = 3.7000000476837158203125;
    Face param_2 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_3 = 0.310000002384185791015625;
    float crystals = smoothstep(0.300000011920928955078125, 0.62000000476837158203125, (0.60000002384185791015625 * noiseOn(param, param_1, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY).x) + (0.4000000059604644775390625 * noiseOn(param_2, param_3, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY).w));
    return (((((0.5 * cold(_1849)) * night) * crystals) * smoothstep(0.100000001490116119384765625, 0.800000011920928955078125, n.y)) * (1.0 - sheltered)) * step(free, 0.300000011920928955078125);
}

static inline __attribute__((always_inline))
float crowned(thread const float3& n, constant Frame& _1849, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = 0.430000007152557373046875;
    Face param_2 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_3 = 1.7000000476837158203125;
    float lumps = (0.5 * noiseOn(param, param_1, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY).x) + (0.5 * noiseOn(param_2, param_3, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY).w);
    return 0.85000002384185791015625 * smoothstep(0.62000000476837158203125, 1.0499999523162841796875, (_1849.snow * smoothstep(-0.75, 0.89999997615814208984375, n.y)) + (0.89999997615814208984375 * (lumps - 0.3499999940395355224609375)));
}

static inline __attribute__((always_inline))
float ashore(thread float3& position, thread float2& uv, thread float2& secondary, thread float4& tint)
{
    int param = 16;
    bool _24197 = tagged(param, tint);
    bool _24203;
    if (_24197)
    {
        _24203 = uv.x > 8.0;
    }
    else
    {
        _24203 = _24197;
    }
    bool _24209;
    if (_24203)
    {
        _24209 = secondary.y < (-2.0);
    }
    else
    {
        _24209 = _24203;
    }
    bool beach = _24209;
    float _24211;
    if (beach)
    {
        _24211 = smoothstep(0.60000002384185791015625, 1.2000000476837158203125, position.y - secondary.y);
    }
    else
    {
        _24211 = 1.0;
    }
    return _24211;
}

static inline __attribute__((always_inline))
float snowOn(thread const float3& n, thread const bool& leaf, thread const float& free, thread const float& hollow, thread const float& sheltered, thread float4& weather, constant Frame& _1849, thread float3& offset, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, thread float2& uv, thread float2& secondary, thread float4& tint, thread float3& rest, thread float3& weathered)
{
    bool _24320 = _1849.snow <= 0.0;
    bool _24327;
    if (!_24320)
    {
        _24327 = _1849.pass > 1;
    }
    else
    {
        _24327 = _24320;
    }
    bool _24332;
    if (!_24327)
    {
        _24332 = submerged(_1849);
    }
    else
    {
        _24332 = _24327;
    }
    if (_24332)
    {
        return 0.0;
    }
    float3 param = n;
    float param_1 = free;
    float param_2 = sheltered;
    float frosted = rime(param, param_1, param_2, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    bool _24350;
    if (leaf)
    {
        int param_3 = 48;
        _24350 = !tagged(param_3, tint);
    }
    else
    {
        _24350 = leaf;
    }
    if (_24350)
    {
        float3 param_4 = n;
        return fast::max(crowned(param_4, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY) * (1.0 - sheltered), frosted);
    }
    float hold = (smoothstep(0.300000011920928955078125, 0.7200000286102294921875, n.y) * (1.0 - sheltered)) * ashore(position, uv, secondary, tint);
    bool _24376;
    if (false)
    {
        _24376 = weathered.x < 0.0;
    }
    else
    {
        _24376 = false;
    }
    if (_24376)
    {
        float3 param_5 = n;
        int param_6 = 61;
        float3 param_7 = restNormal(param_5, stepX, stepY, rest);
        bool param_8 = tagged(param_6, tint);
        hold *= ((1.0 + weathered.x) * outside(param_7, param_8, rest, weathered));
    }
    float depth = (hold * (1.0 - free)) * fast::clamp(_1849.snow * (0.85000002384185791015625 + (0.3499999940395355224609375 * weather.w)), 0.0, 1.0);
    bool _24412;
    if (false)
    {
        _24412 = weathered.x < 0.0;
    }
    else
    {
        _24412 = false;
    }
    if (_24412)
    {
        frosted *= (1.0 + weathered.x);
    }
    if (depth <= 0.0)
    {
        return frosted;
    }
    Face param_9 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_10 = 0.12999999523162841796875;
    Face param_11 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_12 = 0.709999978542327880859375;
    float uneven = ((0.550000011920928955078125 * noiseOn(param_9, param_10, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY).x) + (0.449999988079071044921875 * noiseOn(param_11, param_12, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY).w)) + (0.2199999988079071044921875 * (hollow - 1.0));
    return fast::max(smoothstep(uneven - 0.0900000035762786865234375, uneven + 0.0900000035762786865234375, 1.019999980926513671875 * depth) * smoothstep(0.0, 0.20000000298023223876953125, depth), frosted);
}

static inline __attribute__((always_inline))
void snowed(thread const float& amount, thread const float& free, thread const float3& below, thread float3& base, thread Finish& finish, constant Frame& _1849, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = 0.37000000476837158203125;
    float4 drift = noiseOn(param, param_1, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_2 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_3 = 2.900000095367431640625;
    float4 grit = noiseOn(param_2, param_3, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    float3 fresh = float3(0.7799999713897705078125, 0.819999992847442626953125, 0.87999999523162841796875) * (0.939999997615814208984375 + (0.119999997317790985107421875 * grit.x));
    base = mix(base, mix(fresh, float3(0.300000011920928955078125, 0.2899999916553497314453125, 0.2800000011920928955078125), float3(0.75 * free)), float3(amount));
    float3 soft = fast::normalize((below + (float3(drift.x - 0.5, 0.0, drift.w - 0.5) * 0.1599999964237213134765625)) + (float3(grit.y - 0.5, 0.0, grit.w - 0.5) * 0.100000001490116119384765625));
    finish.normal = fast::normalize(mix(finish.normal, soft, float3(0.85000002384185791015625 * amount)));
    finish.gloss = mix(finish.gloss, 0.119999997317790985107421875, amount);
    finish.open = mix(finish.open, 1.0, amount);
}

static inline __attribute__((always_inline))
float gorge(thread const float2& around, thread const float& dist)
{
    float depth = 1.0 - smoothstep(0.119999997317790985107421875, 0.519999980926513671875, around.x);
    return 1.0 - (((0.5 * depth) * (1.0 - around.y)) * (1.0 - smoothstep(24.0, 72.0, dist)));
}

static inline __attribute__((always_inline))
float3 drySheen(thread const float3& base, thread const float& gloss, thread const float& metal, constant Frame& _1849)
{
    return mix(float3(1.0), base * 25.0, float3(metal)) * (_1849.polish * smoothstep(0.039999999105930328369140625, 0.300000011920928955078125, gloss));
}

static inline __attribute__((always_inline))
float moisture(thread const float& salted, thread float4& weather, constant Frame& _1849)
{
    float _20113;
    if (_1849.snow > 0.0)
    {
        _20113 = mix(weather.w, fast::max(0.550000011920928955078125 * salted, 0.5 * weather.w), cold(_1849));
    }
    else
    {
        _20113 = weather.w;
    }
    return _20113;
}

static inline __attribute__((always_inline))
float surfTop(thread const float4& air, thread const float& exposure)
{
    float4 param = air;
    return mix(0.100000001490116119384765625, 0.579999983310699462890625, seaState(param).x) * exposure;
}

static inline __attribute__((always_inline))
Puddle fillPuddle(thread const float4& bed, thread const float4& detail, thread const float& soak, thread const float& drainage, thread const float& pixel, constant Frame& _1849)
{
    float depth = ((((0.699999988079071044921875 * bed.x) + (0.17000000178813934326171875 * bed.w)) + (0.12999999523162841796875 * detail.w)) - 0.5) - drainage;
    float line = (depth - 0.054999999701976776123046875) - (0.319999992847442626953125 * (1.0 - soak));
    float edge = 0.02500000037252902984619140625 + fast::min(0.07999999821186065673828125, 0.36000001430511474609375 * pixel);
    float pool = smoothstep(-edge, edge, line) * smoothstep(0.449999988079071044921875, 0.699999988079071044921875, soak);
    return Puddle{ depth, line, edge, pool * (1.0 - cold(_1849)) };
}

static inline __attribute__((always_inline))
float paleMarking(thread const float3& color, thread const float& road, thread float4& tint)
{
    int param = 31;
    bool _20179 = tagged(param, tint);
    bool _20184;
    if (_20179)
    {
        _20184 = !isLine(tint);
    }
    else
    {
        _20184 = _20179;
    }
    if (_20184)
    {
        return 1.0;
    }
    int param_1 = 16;
    bool _20189 = tagged(param_1, tint);
    bool _20195;
    if (!_20189)
    {
        int param_2 = 31;
        _20195 = tagged(param_2, tint);
    }
    else
    {
        _20195 = _20189;
    }
    float _20196;
    if (_20195)
    {
        float3 param_3 = color;
        _20196 = road * smoothstep(0.180000007152557373046875, 0.4199999868869781494140625, luma(param_3));
    }
    else
    {
        _20196 = 0.0;
    }
    return _20196;
}

static inline __attribute__((always_inline))
WetPatch wetPatch(thread const float3& color, thread const float& soak, thread const float& pixel, thread const float& path, thread float4& weather, constant Frame& _1849, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, thread float4& tint, thread float3& normal)
{
    float road = fast::min(2.0 * path, 1.0);
    float wheels = fast::max((2.0 * path) - 1.0, 0.0);
    float grade = length(normal.xz) / fast::max(normal.y, 0.001000000047497451305389404296875);
    float flatness = 1.0 - smoothstep(0.0199999995529651641845703125, 0.07999999821186065673828125, grade);
    float drainage = ((0.04500000178813934326171875 * (1.0 - road)) + (0.0350000001490116119384765625 * wheels)) + (0.0900000035762786865234375 * (1.0 - flatness));
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = 0.05200000107288360595703125;
    float4 bed = noiseOn(param, param_1, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_2 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_3 = 0.17000000178813934326171875;
    float4 grit = noiseOn(param_2, param_3, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    float4 param_4 = bed;
    float4 param_5 = grit;
    float param_6 = soak;
    float param_7 = drainage;
    float param_8 = pixel;
    Puddle water = fillPuddle(param_4, param_5, param_6, param_7, param_8, _1849);
    float pores = (grit.x - 0.5) + (0.3400000035762786865234375 * (grit.y - 0.5));
    float damp = smoothstep(0.180000007152557373046875, 0.7200000286102294921875, (soak + (1.39999997615814208984375 * water.depth)) + (0.550000011920928955078125 * pores));
    damp *= smoothstep(0.0, 0.300000011920928955078125, soak);
    float rim = smoothstep((-0.10999999940395355224609375) - water.edge, water.edge, water.line + (0.12999999523162841796875 * pores)) * damp;
    float pool = water.pool * flatness;
    float3 param_9 = color;
    float param_10 = road;
    float absorb = 1.0 - (0.60000002384185791015625 * paleMarking(param_9, param_10, tint));
    float darkening = ((0.14000000059604644775390625 * soak) + ((0.23000000417232513427734375 + (0.070000000298023223876953125 * road)) * damp)) + (0.12999999523162841796875 * rim);
    float rain = (rainfall(weather) * (1.0 - cold(_1849))) * smoothstep(0.300000011920928955078125, 0.5, path);
    float film = mix(((0.10999999940395355224609375 * damp) * damp) + ((0.17000000178813934326171875 * rim) * flatness), 0.959999978542327880859375, pool);
    film += (((0.2800000011920928955078125 * rain) * fast::min(soak, damp)) * (1.0 - pool));
    return WetPatch{ darkening * absorb, (film * absorb) * (1.0 - (0.2199999988079071044921875 * wheels)), pool };
}

static inline __attribute__((always_inline))
float2 rings(thread const float& scale, thread const float& seed, constant Frame& _1849, thread float3& offset, thread float3& position)
{
    float param = scale;
    float2 p = ground(param, _1849, offset);
    float2 cell = round((position.xz * scale) - fract(p));
    float2 param_1 = cell + float2(seed);
    float phase = (_1849.time * 1.14999997615814208984375) + grain(param_1);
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
float3 wetGround(thread const float3& color, thread float3& n, thread float& film, thread float& soak, thread const float& dist, thread const float& path, thread float4& weather, constant Frame& _1849, thread float3& offset, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, thread float2& uv, thread float2& secondary, thread float4& tint, thread float3& normal)
{
    int param = 16;
    bool _20371 = tagged(param, tint);
    bool _20377;
    if (_20371)
    {
        _20377 = secondary.y < (-2.0);
    }
    else
    {
        _20377 = _20371;
    }
    if (_20377)
    {
        float exposure = fast::clamp(secondary.x, 0.0, 1.0) * smoothstep(8.0, 10.0, uv.x);
        float4 param_1 = weather;
        float param_2 = exposure;
        float top = surfTop(param_1, param_2) * (1.0 - smoothstep(90.0, 170.0, dist));
        float above = smoothstep(0.5 * top, fast::max(top, 0.00999999977648258209228515625), position.y - secondary.y);
        float shore = smoothstep(6.0, 8.0, uv.x) * (1.0 - smoothstep(-2.5, -2.0, secondary.y));
        soak *= mix(1.0, above, shore);
    }
    if (soak <= 0.0)
    {
        return color;
    }
    float pixel = fast::max(length(stepX.xz), length(stepY.xz));
    float3 param_3 = color;
    float param_4 = soak;
    float param_5 = pixel;
    float param_6 = path;
    WetPatch wet = wetPatch(param_3, param_4, param_5, param_6, weather, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY, tint, normal);
    film = wet.film;
    if (wet.pool > 0.0)
    {
        float2 slope = float2(0.0);
        float falling = (weather.y * (1.0 - smoothstep(9.0, 22.0, dist))) * (1.0 - smoothstep(0.006000000052154064178466796875, 0.02199999988079071044921875, pixel));
        if (falling > 0.0)
        {
            float param_7 = 3.099999904632568359375;
            float param_8 = 0.0;
            float param_9 = 4.30000019073486328125;
            float param_10 = 19.0;
            slope = (rings(param_7, param_8, _1849, offset, position) + rings(param_9, param_10, _1849, offset, position)) * ((0.07500000298023223876953125 * falling) * wet.pool);
        }
        n = fast::normalize(mix(n, float3(0.0, 1.0, 0.0), float3(0.959999978542327880859375 * wet.pool)) + float3(slope.x, 0.0, slope.y));
    }
    return color * (1.0 - wet.darkening);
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
Swash swashAt(thread const float& height, thread const float& top, thread const float& pixel, constant Frame& _1849, thread float3& offset, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    float2 param = position.xz;
    float param_1 = 0.0;
    float cycle = surfCycle(param, param_1, _1849);
    float number = floor(cycle);
    float phase = cycle - number;
    Swash wash = Swash{ -1.0, 0.0, 0.0, 0.0 };
    float _19605;
    float _19632;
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
        float3 cloud = float3(noiseOn(param_3, param_4, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY).w, noiseMap.sample(noiseMapSmplr, (ground(param_5, _1849, offset) + place)).x, noiseMap.sample(noiseMapSmplr, (ground(param_6, _1849, offset) - place)).x);
        float param_7 = wave;
        float param_8 = top;
        float3 param_9 = cloud;
        float peak = surfPeak(param_7, param_8, param_9);
        float up = 1.0 - (run / 0.36000001430511474609375);
        float down = (run - 0.36000001430511474609375) / 0.63999998569488525390625;
        if (run < 0.36000001430511474609375)
        {
            _19605 = 1.0 - (up * up);
        }
        else
        {
            _19605 = 1.0 - (down * down);
        }
        float share = _19605;
        float now = mix(-0.119999997317790985107421875, peak, share);
        if (now > wash.level0)
        {
            wash.level0 = now;
            if (run < 0.36000001430511474609375)
            {
                _19632 = 1.0;
            }
            else
            {
                _19632 = 1.0 - smoothstep(0.0, 0.800000011920928955078125, down);
            }
            wash.rush = _19632;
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
void washBeach(thread const float& dist, thread const float& exposure, thread float3& base, thread float3& n, thread float& film, thread float& gloss, thread float3& sheen, thread float4& weather, constant Frame& _1849, thread float3& offset, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, thread float2& secondary)
{
    float height = position.y - secondary.y;
    float near = 1.0 - smoothstep(90.0, 170.0, dist);
    float4 param = weather;
    float param_1 = exposure;
    float top = surfTop(param, param_1) * near;
    if (height > (top + 0.1500000059604644775390625))
    {
        return;
    }
    float pixel = fast::max(abs(dfdx(height)), abs(dfdy(height)));
    float param_2 = height;
    float param_3 = top;
    float param_4 = pixel;
    Swash wash = swashAt(param_2, param_3, param_4, _1849, offset, position, noiseMap, noiseMapSmplr, stepX, stepY);
    float deep = wash.level0 - height;
    float sheet = smoothstep(-pixel, 0.01200000010430812835693359375 + pixel, deep);
    float damp = fast::max(fast::max(wash.damp, sheet), 1.0 - smoothstep(0.0199999995529651641845703125, 0.070000000298023223876953125, height));
    base *= mix(1.0, 0.4199999868869781494140625, damp);
    float edge = exp2(((-deep) * deep) / (0.0003000000142492353916168212890625 + (pixel * pixel))) * mix(0.3499999940395355224609375, 1.0, wash.rush);
    float2 param_5 = position.xz;
    float apron = surfApron(param_5, _1849);
    float cover = sheet * mix(apron, 0.300000011920928955078125 + (0.449999988079071044921875 * wash.rush), exp2((-14.0) * fast::max(deep, 0.0)));
    float2 drift = foamDrift(_1849);
    float param_6 = 0.800000011920928955078125;
    float2 param_7 = drift;
    float param_8 = cover;
    float2 param_9 = drift;
    float foam = fast::max((edge * (0.3499999940395355224609375 + (0.64999997615814208984375 * lace(param_6, param_7, _1849, offset, noiseMap, noiseMapSmplr)))) * step(-pixel, deep), lace(param_8, param_9, _1849, offset, noiseMap, noiseMapSmplr));
    float param_10 = 0.60000002384185791015625;
    float2 param_11 = float2(0.0);
    foam = fast::max(foam, (0.449999988079071044921875 * wash.mark) * lace(param_10, param_11, _1849, offset, noiseMap, noiseMapSmplr));
    foam *= smoothstep(0.0500000007450580596923828125, 0.25, exposure);
    Face param_12 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_13 = 0.61000001430511474609375;
    float2 ripple = ((noiseOn(param_12, param_13, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY).xw - float2(0.5)) * 0.100000001490116119384765625) * sheet;
    n = fast::normalize(mix(n, float3(0.0, 1.0, 0.0), float3(0.85000002384185791015625 * damp)) + float3(ripple.x, 0.0, ripple.y));
    float param_14 = foam;
    base = mix(base, spume(param_14, _1849, offset, noiseMap, noiseMapSmplr), float3(foam));
    film = fast::max(film, fast::max(0.920000016689300537109375 * sheet, (0.4199999868869781494140625 * damp) * damp)) * (1.0 - foam);
    gloss = mix(gloss, mix(0.62000000476837158203125, 0.89999997615814208984375, sheet), damp);
    sheen *= (1.0 - damp);
}

static inline __attribute__((always_inline))
float3 metalSurroundings(thread const float3& ray, thread const float& gloss, thread const float& open, thread float4& weather, constant Frame& _1849, thread float& veil, thread float3& veilLight, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& airLight, thread float3& emberLight, thread float3& position, texture3d<float> skyVolume, sampler skyVolumeSmplr)
{
    float blur = 0.01200000010430812835693359375 + (0.439999997615814208984375 * (1.0 - gloss));
    float3 floorLight = float3(0.20000000298023223876953125, 0.1599999964237213134765625, 0.119999997317790985107421875) * (domeLight + ((sunLight * 0.449999988079071044921875) * fast::max(_1849.sun[1u], 0.0)));
    float3 wall = (domeLight * 0.04500000178813934326171875) + (sunLight * 0.01200000010430812835693359375);
    float3 ceiling = (domeLight * 0.37999999523162841796875) + (sunLight * 0.054999999701976776123046875);
    float height = ray.y;
    float opening = smoothstep((-0.0900000035762786865234375) - blur, (-0.0900000035762786865234375) + blur, height) * (1.0 - smoothstep(0.37999999523162841796875 - blur, 0.37999999523162841796875 + blur, height));
    float3 param = ray * 3.0;
    float exposureToSky = surroundings(param, _1849, position, skyVolume, skyVolumeSmplr).x;
    float3 room = mix(wall, ceiling, float3(smoothstep(0.37999999523162841796875 - blur, 0.37999999523162841796875 + blur, height)));
    room += ((domeLight + (sunLight * 0.2199999988079071044921875)) * (opening * (0.319999992847442626953125 + (1.7999999523162841796875 * exposureToSky))));
    float3 param_1 = ray;
    float param_2 = 0.60000002384185791015625;
    float3 upper = mix(room, skyMirror(param_1, param_2, weather, _1849, veil, veilLight, sunLight, domeLight, zenithLight, airLight, emberLight), float3(open));
    return mix(floorLight, upper, float3(smoothstep((-0.4000000059604644775390625) - blur, (-0.4000000059604644775390625) + blur, height)));
}

static inline __attribute__((always_inline))
float3 softMirror(thread const float3& n, thread const float3& v, thread const float3& base, thread const float& gloss, thread const float& metal, thread const float& open, thread float4& weather, constant Frame& _1849, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& airLight, thread float3& emberLight, thread float3& position, texture2d<float> echoMap, sampler echoMapSmplr, texture3d<float> skyVolume, sampler skyVolumeSmplr)
{
    float3 ray = reflect(-v, n);
    float3 front = mix(float3(0.039999999105930328369140625), base, float3(metal));
    float edge = 1.0 - fast::clamp(dot(n, v), 0.0, 1.0);
    float3 fresnel_1 = front + ((fast::max(float3(gloss * gloss), front) - front) * powr(edge, 5.0));
    float3 param = ray;
    float param_1 = open;
    float3 param_2 = ray;
    float param_3 = 0.60000002384185791015625;
    float3 image = mix(ambientLight(param, param_1, _1849, sunLight, domeLight, airLight), skyMirror(param_2, param_3, weather, _1849, veil, veilLight, sunLight, domeLight, zenithLight, airLight, emberLight), float3(gloss * open));
    float polished = metal * smoothstep(0.550000011920928955078125, 0.88999998569488525390625, gloss);
    if (polished > 0.0)
    {
        float3 param_4 = ray;
        float param_5 = gloss;
        float param_6 = open;
        image = mix(image, metalSurroundings(param_4, param_5, param_6, weather, _1849, veil, veilLight, sunLight, domeLight, zenithLight, airLight, emberLight, position, skyVolume, skyVolumeSmplr), float3(polished));
    }
    if (gloss > 0.449999988079071044921875)
    {
        float3 param_7 = ray;
        float param_8 = 0.3499999940395355224609375 * (1.0 - gloss);
        float4 found = echo(param_7, param_8, _1849, offset, echoMap, echoMapSmplr);
        image = mix(image, found.xyz, float3(found.w * smoothstep(0.449999988079071044921875, 0.699999988079071044921875, gloss)));
    }
    return (fresnel_1 * image) * fast::max(metal, smoothstep(0.20000000298023223876953125, 0.89999997615814208984375, gloss));
}

static inline __attribute__((always_inline))
bool transparent(thread float4& tint)
{
    int param = tag(tint);
    int kind = kindOf(param);
    int param_1 = 6;
    bool _23632 = (!drawnElsewhere(param_1)) && (kind == 4);
    bool _23642;
    if (!_23632)
    {
        int param_2 = 10;
        _23642 = (!drawnElsewhere(param_2)) && (kind == 3);
    }
    else
    {
        _23642 = _23632;
    }
    return _23642;
}

static inline __attribute__((always_inline))
float ownShade(thread const float& layer, constant Frame& _1849, thread float3& offset)
{
    if (layer >= 42.0)
    {
        return 1.0;
    }
    int param = 0;
    float3 param_1 = float3(0.0);
    int param_2 = 1;
    float3 param_3 = float3(0.0);
    int param_4 = 2;
    float3 param_5 = float3(0.0);
    return 1.0 - (0.4199999868869781494140625 * fast::max(inLayer(param, param_1, _1849, offset).w, fast::max(inLayer(param_2, param_3, _1849, offset).w, inLayer(param_4, param_5, _1849, offset).w)));
}

static inline __attribute__((always_inline))
float leavesAbove(thread const float& thick, constant Frame& _1849, thread float3& offset, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr)
{
    for (int i = 0; i < 3; i++)
    {
        int param = i;
        float3 param_1 = float3(0.0);
        float4 at = inLayer(param, param_1, _1849, offset);
        if (at.w < 0.5)
        {
            continue;
        }
        float light = 0.0;
        for (int j = 0; j < 2; j++)
        {
            float2 near = ((_3852[(4 * j) + 1] * 0.119999997317790985107421875) / float2(_1849.cascade[i].x)) * _1849.cascade[i].y;
            float2 param_2 = at.xy + near;
            float2 _4280 = renderUV(param_2);
            float3 _4285 = float3(_4280, float(i));
            float depth = shadowDepth.sample(shadowDepthSmplr, _4285.xy, uint(rint(_4285.z)), level(0.0)).x;
            light += (0.5 * exp(-fast::max((at.z - depth) * _1849.cascade[i].z, 0.0)));
        }
        return -log(fast::max(light, 9.9999997473787516355514526367188e-05));
    }
    return thick;
}

static inline __attribute__((always_inline))
float3 backlight(thread const float3& v, thread const float& thick, thread float4& weather, constant Frame& _1849, thread float3& offset, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr)
{
    float path = (2.5 * thick) * thick;
    float glow = (powr(fast::max(dot(-v, float3(_1849.sun)), 0.0), 5.0) * exp((-1.10000002384185791015625) * path)) - 0.014999999664723873138427734375;
    if (glow <= 0.0)
    {
        return float3(0.0);
    }
    float param = path;
    return ((float3(1.35000002384185791015625, 1.4500000476837158203125, 0.60000002384185791015625) * glow) * exp((-1.89999997615814208984375) * fast::max(leavesAbove(param, _1849, offset, shadowDepth, shadowDepthSmplr) - path, 0.0))) * cloudLight(weather, _1849, position, noiseMap, noiseMapSmplr);
}

static inline __attribute__((always_inline))
float3 waterLight(thread const float3& n, thread const float& visible, thread float4& weather, constant Frame& _1849, thread float3& offset, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float depth = fast::max(0.0, (-3.0) - position.y);
    float2 shift = (_1849.skySun.xz * depth) * 0.4199999868869781494140625;
    float param = 0.06800000369548797607421875;
    float2 a = noiseMap.sample(noiseMapSmplr, ((ground(param, _1849, offset) + (shift * 0.06800000369548797607421875)) + (float2(0.01200000010430812835693359375, -0.014999999664723873138427734375) * _1849.time))).xw;
    float param_1 = 0.11200000345706939697265625;
    float2 b = noiseMap.sample(noiseMapSmplr, ((ground(param_1, _1849, offset) + (shift * 0.11200000345706939697265625)) + (float2(-0.01600000075995922088623046875, 0.02099999971687793731689453125) * _1849.time))).wx;
    float web = 1.0 - smoothstep(0.0, 0.12999999523162841796875, abs((a.x - b.x) + ((a.y - b.y) * 0.4099999964237213134765625)));
    float pool = (((web * visible) * fast::max(n.y, 0.0)) * daylight(_1849)) * (1.0 - weather.x);
    return (exp(float3(0.1640000045299530029296875, 0.085000000894069671630859375, 0.0599999986588954925537109375) * (-depth)) * float3(0.769999980926513671875, 0.87000000476837158203125, 0.89999997615814208984375)) * (0.819999992847442626953125 + (0.540000021457672119140625 * pool));
}

static inline __attribute__((always_inline))
float mirage(thread const float& slope, thread float4& weather, constant Frame& _1849, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = 0.0309999994933605194091796875;
    Face param_2 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_3 = 0.189999997615814208984375;
    float edge = (0.00999999977648258209228515625 * (noiseOn(param, param_1, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY).x - 0.5)) + (0.0040000001899898052215576171875 * (noiseOn(param_2, param_3, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY).w - 0.5));
    return (_1849.heat.x * smoothstep(0.0240000002086162567138671875, 0.010999999940395355224609375, slope + edge)) * (1.0 - smoothstep(0.0, 0.25, weather.w));
}

static inline __attribute__((always_inline))
float3 shimmered(thread const float3& rgb, thread const float3& facet, thread const float3& v, thread const float& paving, thread float4& weather, constant Frame& _1849, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& airLight, thread float3& emberLight, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d<float> echoMap, sampler echoMapSmplr)
{
    float param = dot(facet, v);
    float share = paving * mirage(param, weather, _1849, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    if (share == 0.0)
    {
        return rgb;
    }
    float3 ray = reflect(-v, facet);
    float3 param_1 = ray;
    float param_2 = 0.0;
    float3 param_3 = skyMirror(param_1, param_2, weather, _1849, veil, veilLight, sunLight, domeLight, zenithLight, airLight, emberLight);
    float3 param_4 = ray;
    float param_5 = 0.0199999995529651641845703125;
    return mix(rgb, withEcho(param_3, param_4, param_5, _1849, offset, echoMap, echoMapSmplr), float3(share));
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
Pane paneHere(thread const float2& share, thread float3& stepX, thread float3& stepY, thread float2& uv)
{
    float3 width = abs(stepX) + abs(stepY);
    float2 pixel = float2(width.x + width.z, width.y);
    float2 size = pixel / fast::max(share, float2(9.9999999747524270787835121154785e-07));
    return Pane{ uv * size, size, pixel };
}

static inline __attribute__((always_inline))
Pane glazing(thread const Pane& pane)
{
    return Pane{ pane.at - float2(0.10999999940395355224609375), pane.size - float2(0.2199999988079071044921875), pane.pixel };
}

static inline __attribute__((always_inline))
float2 glassUpTo(thread const float2& at, thread const float2& size)
{
    float2 middle = size * float2(0.5, 0.709999978542327880859375);
    return fast::clamp(at, float2(0.0), middle - float2(0.0324999988079071044921875)) + fast::clamp(at, middle + float2(0.0324999988079071044921875), size);
}

static inline __attribute__((always_inline))
float settled(thread const float2& share, thread const float2& average, thread const float2& pixel)
{
    float calm = 1.0 - (0.62000000476837158203125 * (1.0 - (average.x * average.y)));
    return mix(share.x * share.y, calm, smoothstep(0.100000001490116119384765625, 0.23999999463558197021484375, fast::max(pixel.x, pixel.y)));
}

static inline __attribute__((always_inline))
float glassShare(thread const Pane& glass)
{
    float2 low = fast::clamp(glass.at - (glass.pixel * 0.5), float2(-0.10999999940395355224609375), glass.size + float2(0.10999999940395355224609375));
    float2 high = fast::clamp(glass.at + (glass.pixel * 0.5), float2(-0.10999999940395355224609375), glass.size + float2(0.10999999940395355224609375));
    float2 param = high;
    float2 param_1 = glass.size;
    float2 param_2 = low;
    float2 param_3 = glass.size;
    float2 share = (glassUpTo(param, param_1) - glassUpTo(param_2, param_3)) / fast::max(high - low, float2(9.9999997473787516355514526367188e-06));
    float2 param_4 = share;
    float2 param_5 = (glass.size - float2(0.064999997615814208984375)) / (glass.size + float2(0.2199999988079071044921875));
    float2 param_6 = glass.pixel;
    return settled(param_4, param_5, param_6);
}

static inline __attribute__((always_inline))
bool tall(thread const Pane& pane)
{
    return pane.size.y > 2.2999999523162841796875;
}

static inline __attribute__((always_inline))
float slimShare(thread const Pane& pane)
{
    float2 low = pane.at - (pane.pixel * 0.5);
    float2 high = pane.at + (pane.pixel * 0.5);
    float2 open = fast::clamp(high, float2(0.054999999701976776123046875), pane.size - float2(0.054999999701976776123046875)) - fast::clamp(low, float2(0.054999999701976776123046875), pane.size - float2(0.054999999701976776123046875));
    if (pane.size.x > 2.599999904632568359375)
    {
        float2 stile = float2(0.5 * pane.size.x) + float2(-0.032999999821186065673828125, 0.032999999821186065673828125);
        open.x -= fast::max(fast::min(high.x, stile.y) - fast::max(low.x, stile.x), 0.0);
    }
    float2 share = fast::clamp(open / fast::max(pane.pixel, float2(9.9999997473787516355514526367188e-06)), float2(0.0), float2(1.0));
    float2 param = share;
    float2 param_1 = float2(1.0) - ((float2((pane.size.x > 2.599999904632568359375) ? 3.2000000476837158203125 : 2.0, 2.0) * 0.054999999701976776123046875) / pane.size);
    float2 param_2 = pane.pixel;
    return settled(param, param_1, param_2);
}

static inline __attribute__((always_inline))
int roomStyle(thread float4& tint)
{
    int3 rgb = int3(round(tint.xyz * 255.0));
    int style = (rgb.z - rgb.x) - 24;
    bool _16184 = rgb.x < 40;
    bool _16192;
    if (!_16184)
    {
        _16192 = rgb.x > 72;
    }
    else
    {
        _16192 = _16184;
    }
    bool _16200;
    if (!_16192)
    {
        _16200 = (rgb.x & 7) != 0;
    }
    else
    {
        _16200 = _16192;
    }
    bool _16210;
    if (!_16200)
    {
        _16210 = rgb.y != (rgb.x + 16);
    }
    else
    {
        _16210 = _16200;
    }
    if (_16210)
    {
        return -1;
    }
    return ((style >= 0) && (style <= 12)) ? style : (-1);
}

static inline __attribute__((always_inline))
Room roomBehind(thread const Pane& pane, thread const float3& n, thread const float3& v, thread float2& secondary, thread float4& tint)
{
    float key = round(secondary.x / fast::max(secondary.y, 9.9999999747524270787835121154785e-07));
    float2 param = float2(key, 63.40000152587890625);
    float seed = grain(param);
    Room room;
    room.seed = seed;
    room.style = roomStyle(tint);
    room.assigned = short(room.style >= 0);
    bool _17297 = !bool(room.assigned);
    bool _17303;
    if (_17297)
    {
        _17303 = pane.size.y > 2.2999999523162841796875;
    }
    else
    {
        _17303 = _17297;
    }
    bool _17310;
    if (_17303)
    {
        _17310 = pane.size.x > 1.4700000286102294921875;
    }
    else
    {
        _17310 = _17303;
    }
    room.shop = short(_17310);
    float reverse = (fract(seed * 11.36999988555908203125) > 0.5) ? (-1.0) : 1.0;
    float3 side = float3(n.z, 0.0, -n.x) * reverse;
    room.ray = (-float2(dot(side, v), v.y)) / float2(fast::max(dot(n, v), 0.119999997317790985107421875));
    room.opening = (pane.at - (pane.size * 0.5)) * float2(reverse, 1.0);
    room.sill = fast::max(0.23000000417232513427734375, 1.480000019073486328125 - (pane.size.y * 0.4900000095367431640625));
    room.high = fast::max(2.8199999332427978515625, (room.sill + pane.size.y) + 0.2700000107288360595703125);
    room.wood = mix(float3(0.10999999940395355224609375, 0.3400000035762786865234375, 0.319999992847442626953125), float3(0.2199999988079071044921875, 0.3300000131130218505859375, 0.449999988079071044921875), float3(fract(seed * 9.2399997711181640625)));
    if (bool(room.shop) || bool(room.assigned))
    {
        room.wood = mix(room.wood, float3(0.689999997615814208984375, 0.180000007152557373046875, 0.07400000095367431640625), float3(fract(seed * 23.700000762939453125) * 0.7400000095367431640625));
    }
    if (!bool(room.assigned))
    {
        int _17400;
        if (bool(room.shop))
        {
            _17400 = (seed < 0.37999999523162841796875) ? 1 : 3;
        }
        else
        {
            _17400 = int(key) & 3;
        }
        room.style = _17400;
    }
    if (room.style == 9)
    {
        room.wood = float3(0.4199999868869781494140625, 0.119999997317790985107421875, 0.10999999940395355224609375);
    }
    bool _17421 = room.style == 9;
    bool _17428;
    if (!_17421)
    {
        _17428 = room.style == 4;
    }
    else
    {
        _17428 = _17421;
    }
    room.bedside = short(_17428);
    bool _17458;
    if (bool(room.assigned))
    {
        bool _17436 = room.style == 3;
        bool _17443;
        if (!_17436)
        {
            _17443 = room.style == 5;
        }
        else
        {
            _17443 = _17436;
        }
        bool _17450;
        if (!_17443)
        {
            _17450 = room.style == 6;
        }
        else
        {
            _17450 = _17443;
        }
        bool _17457;
        if (!_17450)
        {
            _17457 = room.style == 7;
        }
        else
        {
            _17457 = _17450;
        }
        _17458 = _17457;
    }
    else
    {
        _17458 = bool(room.assigned);
    }
    room.strip = short(_17458);
    return room;
}

static inline __attribute__((always_inline))
float3 roomDaylight(thread const float3& n, thread const float& sky, thread const float& visible, constant Frame& _1849, thread float3& sunLight, thread float3& domeLight)
{
    return ((domeLight * 0.980000019073486328125) * (0.60000002384185791015625 + (0.4000000059604644775390625 * sky))) + (((sunLight * 0.12999999523162841796875) * visible) * fast::max(0.0, dot(n, float3(_1849.sun))));
}

static inline __attribute__((always_inline))
float3 bulbOf(thread const float& seed, thread const int& style, thread const bool& assigned)
{
    if (style == 10)
    {
        return mix(float3(1.7999999523162841796875, 0.14000000059604644775390625, 0.5299999713897705078125), float3(0.2899999916553497314453125, 0.4099999964237213134765625, 2.2999999523162841796875), float3(seed));
    }
    if ((style == 9) || (style == 4))
    {
        return float3(1.53999996185302734375, 0.7400000095367431640625, 0.310000002384185791015625);
    }
    bool _16258;
    if (assigned)
    {
        _16258 = (((style == 3) || (style == 5)) || (style == 6)) || (style == 7);
    }
    else
    {
        _16258 = assigned;
    }
    if (_16258)
    {
        return float3(0.85000002384185791015625, 1.0, 1.17999994754791259765625);
    }
    return mix(float3(1.559999942779541015625, 0.85000002384185791015625, 0.37000000476837158203125), float3(0.709999978542327880859375, 0.959999978542327880859375, 1.16999995708465576171875), float3(step(0.75, fract(seed * 5.309999942779541015625))));
}

static inline __attribute__((always_inline))
float bulbPower(thread const float& seed)
{
    return 0.7599999904632568359375 + (0.4000000059604644775390625 * fract(seed * 7.099999904632568359375));
}

static inline __attribute__((always_inline))
float3 roomBulb(thread const Room& room, thread const bool& lit, thread float& night, constant Frame& _1849)
{
    if (bool(room.assigned))
    {
        night = 1.0 - smoothstep(-0.1500000059604644775390625, 0.02999999932944774627685546875 + (0.180000007152557373046875 * room.seed), _1849.skySun.y);
    }
    float param = room.seed;
    int param_1 = room.style;
    bool param_2 = bool(room.assigned);
    float _17507;
    if (lit)
    {
        float param_3 = room.seed;
        _17507 = bulbPower(param_3);
    }
    else
    {
        _17507 = bool(room.shop) ? 0.20999999344348907470703125 : 0.0;
    }
    return (bulbOf(param, param_1, param_2) * night) * _17507;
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
float3 roomFromAfar(thread const Room& room, thread const Pane& pane, thread const float3& light, thread const float3& glowing, thread float& pen)
{
    pen = fast::max(1.60000002384185791015625 * fast::max(pane.pixel.x, pane.pixel.y), 0.0500000007450580596923828125);
    float2 back = (room.opening + float2(0.0, room.sill + (pane.size.y * 0.5))) + (room.ray * 1.89999997615814208984375);
    float3 wall = mix(float3(0.910000026226043701171875, 0.839999973773956298828125, 0.680000007152557373046875), room.wood, float3(0.25 + (0.5 * fract(room.seed * 3.4300000667572021484375)))) * 0.5;
    float2 param = back;
    float param_1 = (2.0 * room.seed) - 1.0;
    float param_2 = 0.449999988079071044921875;
    float param_3 = 1.89999997615814208984375;
    float param_4 = 0.89999997615814208984375;
    wall = mix(wall, room.wood * 0.300000011920928955078125, float3(panel(param, param_1, param_2, param_3, param_4, pen)));
    float param_5 = back.y;
    wall = mix(wall, float3(0.1920000016689300537109375, 0.11200000345706939697265625, 0.05200000107288360595703125), float3(edgeInk(param_5, pen)));
    float param_6 = room.high - back.y;
    wall = mix(wall, float3(0.564199984073638916015625, 0.52079999446868896484375, 0.4216000139713287353515625), float3(edgeInk(param_6, pen)));
    float3 param_7 = wall;
    return (light * wall) + (glowing * mix(float3(luma(param_7)), wall, float3(0.3499999940395355224609375)));
}

static inline __attribute__((always_inline))
int shopStock(thread float4& tint)
{
    int3 rgb = int3(round(tint.xyz * 255.0));
    bool _15481 = rgb.x == 63;
    bool _15488;
    if (_15481)
    {
        _15488 = rgb.y == 94;
    }
    else
    {
        _15488 = _15481;
    }
    bool _15495;
    if (_15488)
    {
        _15495 = rgb.z >= 96;
    }
    else
    {
        _15495 = _15488;
    }
    bool _15502;
    if (_15495)
    {
        _15502 = rgb.z <= 113;
    }
    else
    {
        _15502 = _15495;
    }
    if (_15502)
    {
        return rgb.z - 96;
    }
    return 0;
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
    float3 _14955 = herb(param_32, param_33, pen);
    return _14955;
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
        float3 _15542 = printFrame(param_2, param_3, pen);
        return _15542;
    }
    if ((((stock == 6) || (stock == 7)) || (stock == 11)) || (stock == 16))
    {
        float2 param_4 = p;
        float3 param_5 = wall;
        float3 param_6 = paint_1;
        float3 _15563 = kitchenette(param_4, param_5, param_6, pen);
        return _15563;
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
    bool _15735 = pick < 0.180000007152557373046875;
    bool _15743;
    if (!_15735)
    {
        _15743 = p.y < 1.0889999866485595703125;
    }
    else
    {
        _15743 = _15735;
    }
    if (_15743)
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
float3 pinboard(thread const float2& p, thread float3& wall, thread const float& seed, thread float& pen)
{
    float2 param = p;
    float param_1 = 0.0;
    float param_2 = 1.7400000095367431640625;
    float param_3 = 2.0799999237060546875;
    float param_4 = 1.03999996185302734375;
    wall = mix(wall, float3(0.307200014591217041015625, 0.179199993610382080078125, 0.083200000226497650146484375), float3(panel(param, param_1, param_2, param_3, param_4, pen)));
    float2 cell = (p - float2(0.0, 1.7400000095367431640625)) / float2(0.4600000083446502685546875, 0.430000007152557373046875);
    float2 param_5 = floor(cell) + float2(seed);
    float pick = grain(param_5);
    float2 sheet = (fract(cell) - float2(0.5)) * float2(0.4600000083446502685546875, 0.430000007152557373046875);
    bool _16477 = abs(cell.x) < 2.0;
    bool _16484;
    if (_16477)
    {
        _16484 = abs(cell.y) < 1.0;
    }
    else
    {
        _16484 = _16477;
    }
    if (_16484 && (pick > 0.20999999344348907470703125))
    {
        float2 param_6 = sheet;
        float param_7 = 0.0;
        float param_8 = 0.0;
        float param_9 = 0.2899999916553497314453125;
        float param_10 = 0.3499999940395355224609375;
        wall = mix(wall, mix(float3(0.910000026226043701171875, 0.839999973773956298828125, 0.680000007152557373046875), float3(0.689999997615814208984375, 0.180000007152557373046875, 0.07400000095367431640625), float3(pick * pick)), float3(panel(param_6, param_7, param_8, param_9, param_10, pen)));
        float2 param_11 = sheet;
        float param_12 = 0.0;
        float param_13 = 0.1480000019073486328125;
        float param_14 = 0.0350000001490116119384765625;
        float param_15 = 0.0350000001490116119384765625;
        wall = mix(wall, float3(0.026000000536441802978515625, 0.03599999845027923583984375, 0.0430000014603137969970703125), float3(panel(param_11, param_12, param_13, param_14, param_15, pen)));
    }
    return wall;
}

static inline __attribute__((always_inline))
float3 cartons(thread const float2& p, thread float3& wall, thread const float& seed, thread float& pen)
{
    float2 cell = p / float2(0.800000011920928955078125, 0.62000000476837158203125);
    float2 param = floor(cell) + float2(seed);
    float pick = grain(param);
    float2 q = fract(cell) * float2(0.800000011920928955078125, 0.62000000476837158203125);
    float param_1 = fast::min(q.x, q.y) - 0.0540000014007091522216796875;
    float rack = edgeInk(param_1, pen);
    float height = 0.310000002384185791015625 + (pick * 0.23000000417232513427734375);
    float2 param_2 = q;
    float param_3 = 0.430000007152557373046875;
    float param_4 = (height * 0.5) + 0.0500000007450580596923828125;
    float param_5 = 0.670000016689300537109375;
    float param_6 = height;
    float box = panel(param_2, param_3, param_4, param_5, param_6, pen);
    float3 card = mix(float3(0.4799999892711639404296875, 0.2800000011920928955078125, 0.12999999523162841796875), float3(0.910000026226043701171875, 0.839999973773956298828125, 0.680000007152557373046875), float3(pick * 0.61000001430511474609375));
    float param_7 = abs(q.x - 0.430000007152557373046875) - 0.041000001132488250732421875;
    card *= (1.0 - (0.3499999940395355224609375 * edgeInk(param_7, pen)));
    float2 param_8 = q;
    float param_9 = 0.23000000417232513427734375;
    float param_10 = 0.2599999904632568359375;
    float param_11 = 0.17000000178813934326171875;
    float param_12 = 0.100000001490116119384765625;
    card = mix(card, float3(0.910000026226043701171875, 0.839999973773956298828125, 0.680000007152557373046875), float3(panel(param_8, param_9, param_10, param_11, param_12, pen)));
    wall = mix(wall, card, float3(box * step(0.12999999523162841796875, pick)));
    return mix(wall, float3(0.026000000536441802978515625, 0.03599999845027923583984375, 0.0430000014603137969970703125), float3(rack));
}

static inline __attribute__((always_inline))
float3 speakers(thread const float2& p, thread float3& wall, thread float& pen)
{
    float2 q = float2(abs(p.x) - 0.730000019073486328125, p.y - 1.46000003814697265625);
    float2 param = q;
    float param_1 = 0.0;
    float param_2 = 0.0;
    float param_3 = 0.62000000476837158203125;
    float param_4 = 1.2200000286102294921875;
    wall = mix(wall, float3(0.026000000536441802978515625, 0.03599999845027923583984375, 0.0430000014603137969970703125), float3(panel(param, param_1, param_2, param_3, param_4, pen)));
    float cone = fast::min(length(q - float2(0.0, 0.2800000011920928955078125)), 1.46000003814697265625 * length(q + float2(0.0, 0.2700000107288360595703125)));
    float param_5 = cone - 0.23999999463558197021484375;
    wall = mix(wall, float3(0.1599999964237213134765625, 0.12999999523162841796875, 0.2199999988079071044921875), float3(edgeInk(param_5, pen)));
    float param_6 = cone - 0.0949999988079071044921875;
    return mix(wall, float3(0.026000000536441802978515625, 0.03599999845027923583984375, 0.0430000014603137969970703125), float3(edgeInk(param_6, pen)));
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
    float3 _15468 = herb(param_27, param_28, pen);
    return _15468;
}

static inline __attribute__((always_inline))
float3 stairs(thread const float2& p, thread float3& wall, thread float& pen)
{
    float run = fast::clamp(p.x + 1.36000001430511474609375, 0.0, 2.7200000286102294921875);
    float tread = floor(run / 0.301999986171722412109375) * 0.17000000178813934326171875;
    float rail = p.y - (run * 0.560000002384185791015625);
    float post = fast::max(abs(rail - 0.4600000083446502685546875) - 0.5299999713897705078125, abs(mod(run, 0.301999986171722412109375) - 0.1500000059604644775390625) - 0.017999999225139617919921875);
    float param = fast::min(post, abs(rail - 0.959999978542327880859375) - 0.0320000015199184417724609375);
    wall = mix(wall, float3(0.026000000536441802978515625, 0.03599999845027923583984375, 0.0430000014603137969970703125), float3(edgeInk(param, pen)));
    float param_1 = p.y - tread;
    return mix(wall, float3(0.2700000107288360595703125, 0.2899999916553497314453125, 0.2800000011920928955078125), float3(edgeInk(param_1, pen)));
}

static inline __attribute__((always_inline))
float3 bedding(thread const float2& p, thread float3& wall, thread const float3& fabric, thread const bool& guest, thread float& pen)
{
    float2 q = float2(abs(p.x), p.y);
    float _16344;
    if (guest)
    {
        float param = abs(mod(q.x, 0.23999999463558197021484375) - 0.119999997317790985107421875) - 0.01200000010430812835693359375;
        _16344 = 0.2800000011920928955078125 * edgeInk(param, pen);
    }
    else
    {
        _16344 = 0.0;
    }
    float seam = _16344;
    float2 param_1 = p;
    float param_2 = 0.0;
    float param_3 = 0.800000011920928955078125;
    float param_4 = 1.940000057220458984375;
    float param_5 = 1.38999998569488525390625;
    wall = mix(wall, fabric * (0.660000026226043701171875 - seam), float3(panel(param_1, param_2, param_3, param_4, param_5, pen)));
    float2 param_6 = q;
    float param_7 = 1.14999997615814208984375;
    float param_8 = 0.38999998569488525390625;
    float param_9 = 0.4600000083446502685546875;
    float param_10 = 0.7799999713897705078125;
    wall = mix(wall, float3(0.2544000148773193359375, 0.14839999377727508544921875, 0.068899996578693389892578125), float3(panel(param_6, param_7, param_8, param_9, param_10, pen)));
    float2 pillow = abs(q - float2(0.439999997615814208984375, 0.954999983310699462890625)) - float2(0.310000002384185791015625, 0.09700000286102294921875);
    float param_11 = length(fast::max(pillow, float2(0.0))) - 0.092000000178813934326171875;
    wall = mix(wall, float3(0.910000026226043701171875, 0.839999973773956298828125, 0.680000007152557373046875), float3(edgeInk(param_11, pen)));
    float2 param_12 = p;
    float param_13 = 0.0;
    float param_14 = 0.4600000083446502685546875;
    float param_15 = 1.90999996662139892578125;
    float param_16 = 0.75;
    wall = mix(wall, float3(0.910000026226043701171875, 0.839999973773956298828125, 0.680000007152557373046875) * (0.769999980926513671875 + (0.20999999344348907470703125 * smoothstep(0.540000021457672119140625, 0.730000019073486328125, p.y))), float3(panel(param_12, param_13, param_14, param_15, param_16, pen)));
    float2 param_17 = p;
    float param_18 = 0.0;
    float param_19 = 0.5099999904632568359375;
    float param_20 = 1.91999995708465576171875;
    float param_21 = 0.2700000107288360595703125;
    return mix(wall, fabric, float3(panel(param_17, param_18, param_19, param_20, param_21, pen)));
}

static inline __attribute__((always_inline))
float3 meetingTable(thread const float2& p, thread float3& wall, thread const float3& paint_1, thread float& pen)
{
    float2 chair = float2(mod(p.x + 0.4000000059604644775390625, 0.800000011920928955078125) - 0.4000000059604644775390625, p.y);
    if (abs(p.x) < 1.2000000476837158203125)
    {
        float2 param = chair;
        float param_1 = 0.0;
        float param_2 = 0.4099999964237213134765625;
        float param_3 = 0.086000002920627593994140625;
        float param_4 = 0.819999992847442626953125;
        wall = mix(wall, float3(0.026000000536441802978515625, 0.03599999845027923583984375, 0.0430000014603137969970703125), float3(panel(param, param_1, param_2, param_3, param_4, pen)));
        float2 param_5 = chair;
        float param_6 = 0.0;
        float param_7 = 0.939999997615814208984375;
        float param_8 = 0.540000021457672119140625;
        float param_9 = 0.63999998569488525390625;
        wall = mix(wall, paint_1, float3(panel(param_5, param_6, param_7, param_8, param_9, pen)));
    }
    float2 param_10 = abs(p);
    float param_11 = 0.980000019073486328125;
    float param_12 = 0.4000000059604644775390625;
    float param_13 = 0.086000002920627593994140625;
    float param_14 = 0.800000011920928955078125;
    wall = mix(wall, float3(0.026000000536441802978515625, 0.03599999845027923583984375, 0.0430000014603137969970703125), float3(panel(param_10, param_11, param_12, param_13, param_14, pen)));
    float2 param_15 = p;
    float param_16 = 0.0;
    float param_17 = 0.810000002384185791015625;
    float param_18 = 2.5099999904632568359375;
    float param_19 = 0.10999999940395355224609375;
    return mix(wall, float3(0.4799999892711639404296875, 0.2800000011920928955078125, 0.12999999523162841796875), float3(panel(param_15, param_16, param_17, param_18, param_19, pen)));
}

static inline __attribute__((always_inline))
float3 workbench(thread const float2& p, thread float3& wall, thread float& pen)
{
    float2 param = p;
    float param_1 = 0.0;
    float param_2 = 0.4799999892711639404296875;
    float param_3 = 2.1700000762939453125;
    float param_4 = 0.939999997615814208984375;
    wall = mix(wall, float3(0.026000000536441802978515625, 0.03599999845027923583984375, 0.0430000014603137969970703125), float3(panel(param, param_1, param_2, param_3, param_4, pen)));
    float2 param_5 = p;
    float param_6 = 0.0;
    float param_7 = 0.959999978542327880859375;
    float param_8 = 2.309999942779541015625;
    float param_9 = 0.10999999940395355224609375;
    wall = mix(wall, float3(0.4799999892711639404296875, 0.2800000011920928955078125, 0.12999999523162841796875), float3(panel(param_5, param_6, param_7, param_8, param_9, pen)));
    float2 param_10 = p;
    float param_11 = 0.5299999713897705078125;
    float param_12 = 1.25;
    float param_13 = 0.689999997615814208984375;
    float param_14 = 0.4699999988079071044921875;
    wall = mix(wall, float3(0.689999997615814208984375, 0.180000007152557373046875, 0.07400000095367431640625), float3(panel(param_10, param_11, param_12, param_13, param_14, pen)));
    float2 param_15 = p;
    float param_16 = 0.5299999713897705078125;
    float param_17 = 1.2999999523162841796875;
    float param_18 = 0.699999988079071044921875;
    float param_19 = 0.039999999105930328369140625;
    wall = mix(wall, float3(0.026000000536441802978515625, 0.03599999845027923583984375, 0.0430000014603137969970703125), float3(panel(param_15, param_16, param_17, param_18, param_19, pen)));
    float2 param_20 = p;
    float param_21 = -0.64999997615814208984375;
    float param_22 = 1.5;
    float param_23 = 0.10300000011920928955078125;
    float param_24 = 1.0499999523162841796875;
    wall = mix(wall, float3(0.026000000536441802978515625, 0.03599999845027923583984375, 0.0430000014603137969970703125), float3(panel(param_20, param_21, param_22, param_23, param_24, pen)));
    float2 param_25 = p;
    float param_26 = -0.36000001430511474609375;
    float param_27 = 1.269999980926513671875;
    float param_28 = 0.64999997615814208984375;
    float param_29 = 0.071000002324581146240234375;
    wall = mix(wall, float3(0.026000000536441802978515625, 0.03599999845027923583984375, 0.0430000014603137969970703125), float3(panel(param_25, param_26, param_27, param_28, param_29, pen)));
    float2 param_30 = p;
    float param_31 = -0.189999997615814208984375;
    float param_32 = 1.66999995708465576171875;
    float param_33 = 0.070000000298023223876953125;
    float param_34 = 0.4900000095367431640625;
    wall = mix(wall, float3(0.026000000536441802978515625, 0.03599999845027923583984375, 0.0430000014603137969970703125), float3(panel(param_30, param_31, param_32, param_33, param_34, pen)));
    float2 param_35 = p;
    float param_36 = -0.412000000476837158203125;
    float param_37 = 1.96000003814697265625;
    float param_38 = 0.7400000095367431640625;
    float param_39 = 0.3400000035762786865234375;
    wall = mix(wall, float3(0.14000000059604644775390625, 0.3400000035762786865234375, 0.3300000131130218505859375), float3(panel(param_35, param_36, param_37, param_38, param_39, pen)));
    float param_40 = abs(length(p - float2(-0.4900000095367431640625, 1.88999998569488525390625)) - 0.14000000059604644775390625) - 0.032999999821186065673828125;
    return mix(wall, float3(0.026000000536441802978515625, 0.03599999845027923583984375, 0.0430000014603137969970703125), float3(edgeInk(param_40, pen)));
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
    float3 _15324 = herb(param_91, param_92, pen);
    return _15324;
}

static inline __attribute__((always_inline))
float daylightAt(thread const float& t)
{
    return 0.1599999964237213134765625 + (1.25 / (1.0 + ((3.2000000476837158203125 * t) * t)));
}

static inline __attribute__((always_inline))
float4 roomBody(thread const float2& p, thread const float2& ray, thread const float2& size, thread const float& high, thread const float& seed, thread const float3& wood, thread const int& style, thread const bool& shop, thread float4& tint, thread float& pen)
{
    float halfSpan = fast::max(1.480000019073486328125, (0.5 * size.x) + 0.7400000095367431640625);
    float depth = 1.7000000476837158203125 + (seed * 0.4799999892711639404296875);
    float _16844;
    if (ray.y > 0.0)
    {
        _16844 = high - p.y;
    }
    else
    {
        _16844 = p.y;
    }
    float2 gap = float2(halfSpan - (sign(ray.x) * p.x), _16844);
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
            float3 _16900 = showroom(param, param_1, param_2, param_3, pen);
            wall = _16900;
        }
        else
        {
            if (style == 12)
            {
                wall = float3(0.8190000057220458984375, 0.755999982357025146484375, 0.611999988555908203125);
            }
            else
            {
                if (style == 11)
                {
                    wall *= mix(0.569999992847442626953125, 1.0, step(1.42999994754791259765625, q.y));
                }
                else
                {
                    if ((style == 4) || (style == 9))
                    {
                        float2 param_4 = q - float2(0.0, 1.9900000095367431640625);
                        float3 param_5 = wall;
                        float3 _16937 = printFrame(param_4, param_5, pen);
                        wall = _16937;
                    }
                    else
                    {
                        if (style == 5)
                        {
                            float2 param_6 = q;
                            float3 param_7 = wall;
                            float param_8 = seed;
                            float3 _16949 = pinboard(param_6, param_7, param_8, pen);
                            wall = _16949;
                        }
                        else
                        {
                            if ((style == 6) || (style == 7))
                            {
                                float2 param_9 = q;
                                float3 param_10 = wall;
                                float param_11 = seed;
                                float3 _16964 = cartons(param_9, param_10, param_11, pen);
                                wall = _16964;
                            }
                            else
                            {
                                if (style == 10)
                                {
                                    float2 param_12 = q;
                                    float3 param_13 = wall * 0.2599999904632568359375;
                                    float3 _16975 = speakers(param_12, param_13, pen);
                                    wall = _16975;
                                }
                                else
                                {
                                    if (style == 0)
                                    {
                                        float2 param_14 = q - float2(-0.119999997317790985107421875, 1.769999980926513671875);
                                        float3 param_15 = wall;
                                        float3 _16987 = printFrame(param_14, param_15, pen);
                                        wall = _16987;
                                    }
                                    else
                                    {
                                        if (style == 1)
                                        {
                                            float2 param_16 = q;
                                            float3 param_17 = wall;
                                            float3 param_18 = wood;
                                            float3 _16999 = kitchenette(param_16, param_17, param_18, pen);
                                            wall = _16999;
                                        }
                                        else
                                        {
                                            float2 shelves = q;
                                            if (style == 2)
                                            {
                                                shelves.x -= 2.4200000762939453125;
                                            }
                                            float2 param_19 = shelves;
                                            float3 param_20 = wall;
                                            wall = library(param_19, param_20, pen);
                                        }
                                    }
                                }
                            }
                        }
                    }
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
            if ((style == 7) || (style == 6))
            {
                float2 param_21 = float2(t, q.y);
                float3 param_22 = wall;
                float param_23 = seed;
                float3 _17083 = cartons(param_21, param_22, param_23, pen);
                wall = _17083;
            }
            else
            {
                if ((((style != 0) && (style != 10)) && (style != 11)) && (style != 12))
                {
                    float2 param_24 = float2(t - 0.87000000476837158203125, q.y - 1.62999999523162841796875);
                    float3 param_25 = wall;
                    float3 _17108 = printFrame(param_24, param_25, pen);
                    wall = _17108;
                }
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
    if ((t > 0.939999997615814208984375) && (style != 12))
    {
        float2 near = p + (ray * 0.939999997615814208984375);
        if (shop || (style == 10))
        {
            float2 param_26 = near;
            float3 param_27 = wall;
            float3 param_28 = wood;
            float3 _17161 = counter(param_26, param_27, param_28, pen);
            wall = _17161;
        }
        else
        {
            if (style == 11)
            {
                float2 param_29 = near;
                float3 param_30 = wall;
                float3 _17171 = stairs(param_29, param_30, pen);
                wall = _17171;
            }
            else
            {
                if ((style == 4) || (style == 9))
                {
                    float2 param_31 = near;
                    float3 param_32 = wall;
                    float3 param_33 = wood;
                    bool param_34 = style == 9;
                    float3 _17189 = bedding(param_31, param_32, param_33, param_34, pen);
                    wall = _17189;
                }
                else
                {
                    if (style == 5)
                    {
                        float2 param_35 = near;
                        float3 param_36 = wall;
                        float3 param_37 = wood;
                        float3 _17201 = meetingTable(param_35, param_36, param_37, pen);
                        wall = _17201;
                    }
                    else
                    {
                        if (style == 6)
                        {
                            float2 param_38 = near;
                            float3 param_39 = wall;
                            float3 _17211 = workbench(param_38, param_39, pen);
                            wall = _17211;
                        }
                        else
                        {
                            if (style == 7)
                            {
                                bool _17220 = near.y < 1.2400000095367431640625;
                                bool _17227;
                                if (_17220)
                                {
                                    _17227 = abs(near.x) < 0.800000011920928955078125;
                                }
                                else
                                {
                                    _17227 = _17220;
                                }
                                if (_17227)
                                {
                                    float2 param_40 = near;
                                    float3 param_41 = wall;
                                    float param_42 = seed + 3.0;
                                    float3 _17237 = cartons(param_40, param_41, param_42, pen);
                                    wall = _17237;
                                }
                            }
                            else
                            {
                                float2 param_43 = near;
                                float3 param_44 = wall;
                                int param_45 = (style == 8) ? 0 : style;
                                float3 param_46 = wood;
                                float3 _17250 = furniture(param_43, param_44, param_45, param_46, pen);
                                wall = _17250;
                            }
                        }
                    }
                }
            }
        }
    }
    float param_47 = t;
    return float4(wall * (1.0 - (0.20000000298023223876953125 * smoothstep(0.2599999904632568359375, 0.85000002384185791015625, abs(q.x - (0.1500000059604644775390625 * q.y))))), daylightAt(param_47));
}

static inline __attribute__((always_inline))
float3 interior(thread const Room& room, thread const Pane& pane, thread const float3& light, thread const float3& bulb, thread float4& tint, thread float& pen)
{
    pen = fast::clamp(1.60000002384185791015625 * fast::max(pane.pixel.x, pane.pixel.y), 0.004999999888241291046142578125, 0.064999997615814208984375);
    float2 p = room.opening + float2(0.0, room.sill + (pane.size.y * 0.5));
    float2 param = p;
    float2 param_1 = room.ray;
    float2 param_2 = pane.size;
    float param_3 = room.high;
    float param_4 = room.seed;
    float3 param_5 = room.wood;
    int param_6 = room.style;
    bool param_7 = bool(room.shop);
    float4 body = roomBody(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, tint, pen);
    float3 wall = body.xyz;
    float hanging = 1.980000019073486328125 + (0.2899999916553497314453125 * fract(room.seed * 7.69999980926513671875));
    float2 lamp = (p + (room.ray * 0.61000001430511474609375)) - float2(0.4600000083446502685546875, hanging);
    float shade = 0.0;
    if (bool(room.shop))
    {
        lamp.x = mod(lamp.x + 1.059999942779541015625, 2.11999988555908203125) - 1.059999942779541015625;
    }
    else
    {
        if (bool(room.bedside))
        {
            lamp = p + (room.ray * 0.939999997615814208984375);
            float _17611;
            if (room.style == 9)
            {
                _17611 = abs(lamp.x);
            }
            else
            {
                _17611 = lamp.x;
            }
            lamp.x = _17611 - 0.5299999713897705078125;
            lamp.y -= 1.559999942779541015625;
            float2 param_8 = lamp;
            float param_9 = 0.0;
            float param_10 = -0.17000000178813934326171875;
            float param_11 = 0.0439999997615814208984375;
            float param_12 = 0.23999999463558197021484375;
            wall = mix(wall, float3(0.4799999892711639404296875, 0.2800000011920928955078125, 0.12999999523162841796875), float3(panel(param_8, param_9, param_10, param_11, param_12, pen)));
            float2 param_13 = lamp;
            float param_14 = 0.0;
            float param_15 = 0.0;
            float param_16 = 0.2899999916553497314453125 - (0.4199999868869781494140625 * lamp.y);
            float param_17 = 0.23000000417232513427734375;
            shade = panel(param_13, param_14, param_15, param_16, param_17, pen);
            wall = mix(wall, float3(0.910000026226043701171875, 0.839999973773956298828125, 0.680000007152557373046875), float3(shade));
        }
        else
        {
            if (bool(room.strip))
            {
                lamp = (p + (room.ray * 0.709999978542327880859375)) - float2(0.0, room.high - 0.540000021457672119140625);
                float2 param_18 = lamp;
                float param_19 = 0.0;
                float param_20 = 0.0;
                float param_21 = 1.38999998569488525390625;
                float param_22 = 0.090999998152256011962890625;
                shade = panel(param_18, param_19, param_20, param_21, param_22, pen);
                float2 param_23 = float2(abs(lamp.x), lamp.y);
                float param_24 = 0.540000021457672119140625;
                float param_25 = 0.2700000107288360595703125;
                float param_26 = 0.01600000075995922088623046875;
                float param_27 = 0.540000021457672119140625;
                wall = mix(wall, float3(0.026000000536441802978515625, 0.03599999845027923583984375, 0.0430000014603137969970703125), float3(panel(param_23, param_24, param_25, param_26, param_27, pen)));
                wall = mix(wall, float3(0.910000026226043701171875, 0.839999973773956298828125, 0.680000007152557373046875), float3(shade));
            }
            else
            {
                float param_28 = fast::max(length(lamp * float2(0.86000001430511474609375, 1.10000002384185791015625)) - 0.15899999439716339111328125, (-lamp.y) - 0.0280000008642673492431640625);
                shade = edgeInk(param_28, pen);
                float cord = room.high - hanging;
                float2 param_29 = lamp;
                float param_30 = 0.0;
                float param_31 = 0.5 * cord;
                float param_32 = 0.017999999225139617919921875;
                float param_33 = cord;
                wall = mix(wall, float3(0.026000000536441802978515625, 0.03599999845027923583984375, 0.0430000014603137969970703125), float3(panel(param_29, param_30, param_31, param_32, param_33, pen)));
                wall = mix(wall, float3(0.910000026226043701171875, 0.839999973773956298828125, 0.680000007152557373046875), float3(shade));
            }
        }
    }
    float halo = 1.0 / (1.0 + (2.7999999523162841796875 * dot(lamp, lamp)));
    float _17741;
    if (bool(room.shop))
    {
        _17741 = 1.0;
    }
    else
    {
        _17741 = body.w;
    }
    return (wall * ((light * _17741) + (bulb * (0.540000021457672119140625 + (1.08000004291534423828125 * halo))))) + (bulb * ((shade * 1.7000000476837158203125) + (0.119999997317790985107421875 * halo)));
}

static inline __attribute__((always_inline))
float tintStep(thread float4& tint)
{
    return fast::clamp(((tint.x * 255.0) - 40.0) / 32.0, 0.0, 1.0);
}

static inline __attribute__((always_inline))
float3 clothOf(thread const float& pick)
{
    if (pick < 0.37999999523162841796875)
    {
        return float3(0.86000001430511474609375, 0.85000002384185791015625, 0.810000002384185791015625);
    }
    if (pick < 0.62000000476837158203125)
    {
        return float3(0.910000026226043701171875, 0.839999973773956298828125, 0.680000007152557373046875);
    }
    if (pick < 0.800000011920928955078125)
    {
        return float3(0.36000001430511474609375, 0.37000000476837158203125, 0.37999999523162841796875);
    }
    if (pick < 0.920000016689300537109375)
    {
        return float3(0.4799999892711639404296875, 0.2800000011920928955078125, 0.12999999523162841796875);
    }
    return select(float3(0.100000001490116119384765625, 0.300000011920928955078125, 0.3300000131130218505859375), float3(0.689999997615814208984375, 0.180000007152557373046875, 0.07400000095367431640625), bool3(pick < 0.959999978542327880859375));
}

static inline __attribute__((always_inline))
float3 blinded(thread const Room& room, thread const Pane& pane, thread const float2& cloth, thread const float3& inside, thread const float3& front, thread const float& coarse, thread float4& tint, thread float& pen)
{
    float habit = fract(room.seed * 17.299999237060546875);
    float shut = fract(room.seed * 29.8999996185302734375);
    float pick = fract(room.seed * 13.69999980926513671875);
    bool alike = bool(room.strip) && (habit < 0.800000011920928955078125);
    bool slatted = bool(room.strip) || (habit > 0.20000000298023223876953125);
    bool paper = (!bool(room.strip)) && (habit < 0.039999999105930328369140625);
    float _17962;
    if (alike)
    {
        _17962 = 0.100000001490116119384765625 + (0.7200000286102294921875 * tintStep(tint));
    }
    else
    {
        _17962 = mix(0.100000001490116119384765625, 1.03999996185302734375, shut * shut);
    }
    float share = _17962;
    float3 _17976;
    if (alike)
    {
        _17976 = mix(float3(0.800000011920928955078125, 0.800000011920928955078125, 0.769999980926513671875), float3(0.4199999868869781494140625, 0.430000007152557373046875, 0.430000007152557373046875), float3(step(0.5, fract(1.60000002384185791015625 * tintStep(tint)))));
    }
    else
    {
        float param = pick;
        _17976 = clothOf(param);
    }
    float3 color = _17976;
    bool _18002;
    if (slatted)
    {
        _18002 = fract(room.seed * 41.09999847412109375) > 0.7400000095367431640625;
    }
    else
    {
        _18002 = slatted;
    }
    float _18003;
    if (_18002)
    {
        _18003 = (0.5 * pick) - 0.25;
    }
    else
    {
        _18003 = 0.0;
    }
    float skew = _18003;
    float _18016;
    if (paper)
    {
        _18016 = cloth.y;
    }
    else
    {
        _18016 = -cloth.y;
    }
    float down = (0.5 * pane.size.y) + _18016;
    float lowered = pane.size.y * share;
    down += (((skew * cloth.x) * down) / pane.size.y);
    float param_1 = abs((down - lowered) + 0.0199999995529651641845703125) - 0.0199999995529651641845703125;
    float shade = (1.0 - (0.300000011920928955078125 * smoothstep(0.89999997615814208984375, 0.0, down))) * (1.0 - (0.449999988079071044921875 * edgeInk(param_1, pen)));
    float dense = 1.0;
    if (slatted)
    {
        float param_2 = abs(mod(down, 0.070000000298023223876953125) - 0.0350000001490116119384765625) - 0.02500000037252902984619140625;
        float slat = mix(0.7200000286102294921875, edgeInk(param_2, pen), 1.0 - smoothstep(0.01200000010430812835693359375, 0.02999999932944774627685546875, coarse));
        shade *= (0.7200000286102294921875 + (0.2800000011920928955078125 * slat));
        dense = mix(slat, 1.0, (fract(room.seed * 7.900000095367431640625) > 0.449999988079071044921875) ? 0.85000002384185791015625 : 0.20000000298023223876953125);
    }
    float param_3 = down - lowered;
    return mix(inside, (front * color) * shade, float3(dense * edgeInk(param_3, pen)));
}

static inline __attribute__((always_inline))
float foldsAt(thread const float& across, thread const float& seed, thread const float& coarse)
{
    float broad = sin((across * 21.0) + (2.099999904632568359375 * sin((across * 5.30000019073486328125) + (40.0 * seed))));
    return ((0.20000000298023223876953125 * sin(across * 63.0)) * (1.0 - smoothstep(0.0199999995529651641845703125, 0.0599999986588954925537109375, coarse))) + ((0.100000001490116119384765625 * broad) * (1.0 - smoothstep(0.039999999105930328369140625, 0.0900000035762786865234375, coarse)));
}

static inline __attribute__((always_inline))
float3 draped(thread const Room& room, thread const Pane& pane, thread const float2& cloth, thread float3& inside, thread const float3& front, thread const float& coarse, thread float& pen)
{
    float habit = fract(room.seed * 17.299999237060546875);
    float down = (0.5 * pane.size.y) - cloth.y;
    float2 pulled = float2(fract(room.seed * 4.69999980926513671875), fract(room.seed * 29.8999996185302734375));
    pulled = (float2(0.0500000007450580596923828125) + ((pulled * (bool(room.bedside) ? 0.5 : 0.4199999868869781494140625)) * pulled)) * pane.size.x;
    Pane param = pane;
    if (!tall(param))
    {
        pulled += float2(0.048000000417232513427734375 * abs(((cloth.y + room.sill) + (0.5 * pane.size.y)) - 1.10000002384185791015625));
    }
    float2 hem = float2(0.5 * pane.size.x) + float2(cloth.x, -cloth.x);
    float param_1 = fast::min(hem.x, hem.y) + (0.0130000002682209014892578125 * cloth.y);
    float param_2 = room.seed;
    float param_3 = coarse;
    float fold = foldsAt(param_1, param_2, param_3);
    float shade = 1.0 - (0.300000011920928955078125 * smoothstep(0.89999997615814208984375, 0.0, down));
    if (habit > 0.839999973773956298828125)
    {
        inside = mix(inside, ((front * float3(0.910000026226043701171875, 0.839999973773956298828125, 0.680000007152557373046875)) * (0.62000000476837158203125 + (0.699999988079071044921875 * fold))) * shade, float3(0.579999983310699462890625));
    }
    float param_4 = hem.x - pulled.x;
    float param_5 = hem.y - pulled.y;
    float drawn = fast::max(edgeInk(param_4, pen), edgeInk(param_5, pen));
    float param_6 = fract(room.seed * 13.69999980926513671875);
    return mix(inside, ((front * clothOf(param_6)) * (0.7400000095367431640625 + fold)) * shade, float3(0.939999997615814208984375 * drawn));
}

static inline __attribute__((always_inline))
float3 curtained(thread const Room& room, thread const Pane& pane, thread const float3& inside, thread const float3& front, thread const float& coarse, thread float4& tint, thread float& pen)
{
    bool _18255;
    if (!bool(room.shop))
    {
        _18255 = room.style == 10;
    }
    else
    {
        _18255 = bool(room.shop);
    }
    bool _18262;
    if (!_18255)
    {
        _18262 = room.style == 11;
    }
    else
    {
        _18262 = _18255;
    }
    if (_18262)
    {
        return inside;
    }
    float2 cloth = room.opening + (room.ray * 0.189999997615814208984375);
    float habit = fract(room.seed * 17.299999237060546875);
    if (bool(room.strip) || (habit < 0.4600000083446502685546875))
    {
        Room param = room;
        Pane param_1 = pane;
        float2 param_2 = cloth;
        float3 param_3 = inside;
        float3 param_4 = front;
        float param_5 = coarse;
        return blinded(param, param_1, param_2, param_3, param_4, param_5, tint, pen);
    }
    bool _18302 = habit > 0.930000007152557373046875;
    bool _18314;
    if (!_18302)
    {
        bool _18313;
        if (bool(room.assigned))
        {
            _18313 = room.style == 2;
        }
        else
        {
            _18313 = bool(room.assigned);
        }
        _18314 = _18313;
    }
    else
    {
        _18314 = _18302;
    }
    bool naked = _18314;
    float3 _18316;
    if (naked)
    {
        _18316 = inside;
    }
    else
    {
        Room param_6 = room;
        Pane param_7 = pane;
        float2 param_8 = cloth;
        float3 param_9 = inside;
        float3 param_10 = front;
        float param_11 = coarse;
        float3 _18333 = draped(param_6, param_7, param_8, param_9, param_10, param_11, pen);
        _18316 = _18333;
    }
    return _18316;
}

static inline __attribute__((always_inline))
float dustOn(thread const Room& room, thread const Pane& pane)
{
    float2 edge = fast::min(pane.at, pane.size - pane.at);
    float rim = 1.0 - smoothstep(0.0, 0.3400000035762786865234375, fast::min(edge.x, 0.699999988079071044921875 * edge.y));
    Pane param = pane;
    return ((tall(param) ? 0.0 : 0.1599999964237213134765625) * smoothstep(0.550000011920928955078125, 1.0, fract(room.seed * 23.8999996185302734375))) * (0.300000011920928955078125 + (0.699999988079071044921875 * rim));
}

static inline __attribute__((always_inline))
float3 dressed(thread const Room& room, thread const Pane& pane, thread float3& inside, thread const float3& front, thread float4& tint, thread float& pen)
{
    float coarse = fast::max(pane.pixel.x, pane.pixel.y);
    float fine = 1.0 - smoothstep(0.0199999995529651641845703125, 0.0599999986588954925537109375, coarse);
    pen = fast::max(1.60000002384185791015625 * coarse, 0.004999999888241291046142578125);
    Room param = room;
    Pane param_1 = pane;
    float3 param_2 = inside;
    float3 param_3 = front;
    float param_4 = coarse;
    inside = curtained(param, param_1, param_2, param_3, param_4, tint, pen);
    float2 reveal = (pane.size * 0.5) - abs(room.opening + (room.ray * 0.125));
    bool _18508 = room.opening.y < 0.0;
    bool _18516;
    if (_18508)
    {
        _18516 = reveal.y < reveal.x;
    }
    else
    {
        _18516 = _18508;
    }
    float3 trim = select(float3(0.4277000129222869873046875, 0.394800007343292236328125, 0.31959998607635498046875), float3(0.4799999892711639404296875, 0.2800000011920928955078125, 0.12999999523162841796875), bool3(_18516));
    float param_5 = fast::min(reveal.x, reveal.y) - 0.0280000008642673492431640625;
    inside = mix(inside, front * trim, float3(fine * edgeInk(param_5, pen)));
    float2 edge = fast::min(pane.at, pane.size - pane.at);
    inside *= mix(1.0, 0.4600000083446502685546875 + (0.540000021457672119140625 * smoothstep(0.0, 0.085000000894069671630859375, fast::min(edge.x, edge.y))), 1.0 - smoothstep(0.0199999995529651641845703125, 0.0500000007450580596923828125, coarse));
    Room param_6 = room;
    Pane param_7 = pane;
    return mix(inside, front * 0.5, float3(dustOn(param_6, param_7)));
}

static inline __attribute__((always_inline))
float2 askewOf(thread const Room& room, thread const Pane& pane, thread const float& dist)
{
    float2 hung = (fract(float2(31.700000762939453125, 53.90000152587890625) * room.seed) - float2(0.5)) * (0.0500000007450580596923828125 * (1.0 - (0.699999988079071044921875 * smoothstep(60.0, 240.0, dist))));
    Pane param = pane;
    float _18374;
    if (tall(param))
    {
        _18374 = 0.0;
    }
    else
    {
        _18374 = 0.007000000216066837310791015625 * smoothstep(0.300000011920928955078125, 0.89999997615814208984375, fract(room.seed * 19.1000003814697265625));
    }
    float old = _18374;
    old *= (1.0 - smoothstep(0.0199999995529651641845703125, 0.0599999986588954925537109375, fast::max(pane.pixel.x, pane.pixel.y)));
    return hung + (sin(((pane.at * float2(8.30000019073486328125, 5.099999904632568359375)) + (sin(pane.at.yx * 3.7000000476837158203125) * 1.89999997615814208984375)) + float2(40.0 * room.seed)) * old);
}

static inline __attribute__((always_inline))
float shineOf(thread const Room& room, thread const Pane& pane)
{
    Pane param = pane;
    float _18423;
    if (tall(param))
    {
        _18423 = 0.20000000298023223876953125;
    }
    else
    {
        _18423 = mix(0.0900000035762786865234375, 0.17000000178813934326171875, fract(room.seed * 3.099999904632568359375));
    }
    return _18423;
}

static inline __attribute__((always_inline))
float3 distantBlinds(thread const float3& rgb, thread const float3& front, thread const float& dist, thread float4& tint)
{
    float drawn = smoothstep(0.23499999940395355224609375, 0.2849999964237213134765625, tint.x) * smoothstep(90.0, 200.0, dist);
    return mix(rgb, front * float3(0.910000026226043701171875, 0.839999973773956298828125, 0.680000007152557373046875), float3(0.60000002384185791015625 * drawn));
}

static inline __attribute__((always_inline))
float3 paneNormal(thread const float3& n, thread const float2& askew, constant Frame& _1849, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float3 param = n;
    bool param_1 = false;
    Face _18578 = faceOf(param, param_1);
    Face face = _18578;
    Face param_2 = face;
    float param_3 = 0.037000000476837158203125;
    float2 bend = noiseMap.sample(noiseMapSmplr, pattern(param_2, param_3, _1849, offset), level(4.0)).xw;
    Face param_4 = face;
    float param_5 = 0.20999999344348907470703125;
    float2 wave = noiseMap.sample(noiseMapSmplr, pattern(param_4, param_5, _1849, offset), level(4.0)).xw;
    float3 param_6 = n;
    Face param_7 = face;
    float2 param_8 = (((bend - float2(0.5)) * 0.0500000007450580596923828125) + ((wave - float2(0.5)) * 0.006000000052154064178466796875)) + askew;
    return tilt(param_6, param_7, param_8);
}

static inline __attribute__((always_inline))
float3 streetOutlook(thread const float3& ray, thread const float3& facing, thread float4& weather, constant Frame& _1849, thread float& thunder, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, thread float3& emberLight, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, texture2d<float> billowOld, sampler billowOldSmplr, texture2d<float> billowNew, sampler billowNewSmplr)
{
    float3 met = position + ((ray * 22.0) / float3(fast::max(dot(ray, facing), 0.20000000298023223876953125)));
    float along_1 = dot(met.xz, float2(facing.z, -facing.x));
    float2 param = float2(floor(along_1 / 14.0), 17.0);
    float pick = grain(param);
    float roof = 9.0 + ((32.0 * pick) * pick);
    float lit = fast::max(-dot(ray.xz, float2(_1849.sun[0], _1849.sun[2])), 0.0) * smoothstep(0.20000000298023223876953125, 0.800000011920928955078125, met.y / roof);
    float2 bay = abs(fract(float2(along_1 / 2.7999999523162841796875, met.y / 3.2999999523162841796875)) - float2(0.5));
    float hole = (1.0 - smoothstep(0.2199999988079071044921875, 0.300000011920928955078125, fast::max(bay.x, bay.y))) * (1.0 - smoothstep(30.0, 90.0, length(offset)));
    float3 front = mix(float3(0.949999988079071044921875, 0.62000000476837158203125, 0.4799999892711639404296875), float3(0.949999988079071044921875, 0.89999997615814208984375, 0.800000011920928955078125), float3(fract(7.0 * pick))) * (1.0 - (0.5 * hole));
    front *= ((domeLight * 0.1599999964237213134765625) + ((sunLight * 0.2199999988079071044921875) * lit));
    float3 param_1 = ray;
    float3 _18775 = skyColor(param_1, weather, _1849, thunder, veil, veilLight, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight, noiseMap, noiseMapSmplr, billowOld, billowOldSmplr, billowNew, billowNewSmplr);
    return mix(_18775, front, float3(1.0 - smoothstep(roof - 0.5, roof + 0.5, met.y)));
}

static inline __attribute__((always_inline))
float3 outlook(thread const float3& ray, thread float4& weather, constant Frame& _1849, thread float& thunder, thread float& veil, thread float3& veilLight, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, thread float3& emberLight, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, texture2d<float> billowOld, sampler billowOldSmplr, texture2d<float> billowNew, sampler billowNewSmplr)
{
    float crest = (0.20000000298023223876953125 * noiseMap.sample(noiseMapSmplr, ((ray.xz * 1.89999997615814208984375) + float2(0.5)), level(2.0)).x) - 0.0500000007450580596923828125;
    float town = 0.85000002384185791015625 * (1.0 - smoothstep(25.0, 90.0, position.y));
    float3 walls = ((domeLight * 0.189999997615814208984375) + (sunLight * 0.070000000298023223876953125)) * float3(0.85000002384185791015625, 1.0, 0.800000011920928955078125);
    float3 param = ray;
    float3 _18662 = skyColor(param, weather, _1849, thunder, veil, veilLight, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight, noiseMap, noiseMapSmplr, billowOld, billowOldSmplr, billowNew, billowNewSmplr);
    return mix(_18662, walls, float3(town * (1.0 - smoothstep(crest - 0.02999999932944774627685546875, crest + 0.02999999932944774627685546875, ray.y))));
}

static inline __attribute__((always_inline))
float3 paneMirror(thread const float3& image, thread const float3& ray, constant Frame& _1849, thread float3& offset, texture2d<float> echoMap, sampler echoMapSmplr)
{
    float3 param = ray;
    float param_1 = 0.00999999977648258209228515625;
    float4 found = echo(param, param_1, _1849, offset, echoMap, echoMapSmplr);
    return mix(image, found.xyz, float3(found.w * (1.0 - smoothstep(28.0, 60.0, length(offset)))));
}

static inline __attribute__((always_inline))
float3 paneColor(thread const float3& room, thread float3& n, thread const float2& askew, thread const float& shine, thread const bool& street_1, thread const float3& v, thread const float& open, thread const float& visible, thread float4& weather, constant Frame& _1849, thread float& thunder, thread float& veil, thread float3& veilLight, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, thread float3& emberLight, thread float3& position, texture2d<float> noiseMap, sampler noiseMapSmplr, texture2d<float> billowOld, sampler billowOldSmplr, texture2d<float> billowNew, sampler billowNewSmplr, texture2d<float> echoMap, sampler echoMapSmplr)
{
    float3 facing = n;
    float3 param = n;
    float2 param_1 = askew;
    n = paneNormal(param, param_1, _1849, offset, noiseMap, noiseMapSmplr);
    float3 ray = reflect(-v, n);
    float3 _18803;
    if (street_1)
    {
        float3 param_2 = ray;
        float3 param_3 = facing;
        float3 _18810 = streetOutlook(param_2, param_3, weather, _1849, thunder, veil, veilLight, offset, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight, position, noiseMap, noiseMapSmplr, billowOld, billowOldSmplr, billowNew, billowNewSmplr);
        _18803 = _18810;
    }
    else
    {
        float3 param_4 = ray;
        float3 _18814 = outlook(param_4, weather, _1849, thunder, veil, veilLight, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight, position, noiseMap, noiseMapSmplr, billowOld, billowOldSmplr, billowNew, billowNewSmplr);
        _18803 = _18814;
    }
    float3 param_5 = _18803 * mix(0.20000000298023223876953125, 1.0, open);
    float3 param_6 = ray;
    float3 image = paneMirror(param_5, param_6, _1849, offset, echoMap, echoMapSmplr);
    float3 param_7 = n;
    float3 param_8 = v;
    float3 param_9 = float3(_1849.sun);
    float param_10 = 0.86000001430511474609375;
    image += (((sunLight * visible) * highlight(param_7, param_8, param_9, param_10)) * 0.5);
    float param_11 = fast::max(dot(n, v), 0.0);
    return mix(room * 0.680000007152557373046875, image, float3(shine + ((1.0 - shine) * fresnel(param_11))));
}

static inline __attribute__((always_inline))
float3 withoutGlow(thread const float3& reflected, thread const float3& lit, thread const float3& glowing)
{
    float3 param = lit;
    float3 param_1 = glowing;
    return reflected * fast::min(1.0, luma(param) / fast::max(luma(param_1), 9.9999997473787516355514526367188e-05));
}

static inline __attribute__((always_inline))
bool onGlass(constant Frame& _1849, thread float3& offset)
{
    float before = dot(offset.xz, _1849.glass[0].xy) - _1849.glass[0].z;
    bool _14397 = _1849.reflectionPlane.y >= 0.0;
    bool _14403;
    if (_14397)
    {
        _14403 = _1849.glass[0].w != 0.0;
    }
    else
    {
        _14403 = _14397;
    }
    return (_14403 && (before > (-0.001000000047497451305389404296875))) && (before < 0.00999999977648258209228515625);
}

static inline __attribute__((always_inline))
float4 lookingGlass(constant Frame& _1849, thread float3& offset, texture2d<float> reflectionMap, sampler reflectionMapSmplr)
{
    float3 screen = (_1849.viewProjection * float4(offset, 1.0)).xyw;
    float2 at = (((screen.xy / float2(screen.z)) - _1849.jitter) - _1849.glass[1].xy) / _1849.glass[1].zw;
    if (fast::max(abs(at.x), abs(at.y)) > 1.0)
    {
        return float4(0.0);
    }
    float2 param = (at * float2(-0.5, 0.5)) + float2(0.5);
    float2 _14460 = renderUV(param);
    float3 image = reflectionMap.sample(reflectionMapSmplr, _14460, level(0.0)).xyz;
    float3 param_1 = image;
    bool param_2 = _1849.glass[0].w > 0.0;
    return float4(float3(0.89999997615814208984375, 0.930000007152557373046875, 0.910000026226043701171875) * storedLight(param_1, param_2), abs(_1849.glass[0].w));
}

static inline __attribute__((always_inline))
float contactShade(thread const float& dist, constant Frame& _1849, thread float3& position)
{
    float strength = 0.0;
    for (int i = 0; i < _1849.contactCount; i++)
    {
        float3 from = position - _1849.contact[2 * i].xyz;
        if (dot(from, from) > 0.63999998569488525390625)
        {
            continue;
        }
        float3 edge = _1849.contact[(2 * i) + 1].xyz - _1849.contact[2 * i].xyz;
        float u = fast::clamp(dot(from, edge) / fast::max(9.9999997473787516355514526367188e-05, dot(edge, edge)), 0.0, 1.0);
        float3 delta = from - (edge * u);
        float d2 = dot(delta.xz, delta.xz);
        float fade = exp2((-12.0) * abs(delta.y));
        strength = fast::max(strength, fade * ((0.550000011920928955078125 * exp2((-89.0) * d2)) + (0.23999999463558197021484375 * exp2((-11.0) * d2))));
    }
    return 1.0 - (strength * (1.0 - smoothstep(7.5, 11.0, dist)));
}

static inline __attribute__((always_inline))
float brittleness(thread const int& tag_1, thread const float& shelter)
{
    int _6132;
    if ((tag_1 >= 54) && (tag_1 <= 58))
    {
        _6132 = tag_1 - 48;
    }
    else
    {
        _6132 = tag_1 - 32;
    }
    int layer = _6132;
    if (tag_1 == 54)
    {
        return 0.3499999940395355224609375;
    }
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
        return ((tag_1 < 48) && (shelter > 0.5)) ? 0.0 : 0.60000002384185791015625;
    }
    if ((layer == 9) || (tag_1 == 20))
    {
        return 0.5;
    }
    return (layer == 10) ? 0.300000011920928955078125 : 0.0;
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _1849 [[buffer(0)]], constant Draw& _22987 [[buffer(1)]], const device Lamps& _21084 [[buffer(2)]], const device Cells& _21055 [[buffer(3)]], texture2d<float> texture0 [[texture(0)]], texture2d_array<float> shadowMap [[texture(1)]], texture2d_array<float> shadowDepth [[texture(2)]], texture2d<float> noiseMap [[texture(3)]], texture2d_array<float> materialMap [[texture(4)]], texture2d_array<float> reliefMap [[texture(5)]], texture2d<float> billowOld [[texture(6)]], texture2d<float> billowNew [[texture(7)]], texture2d<float> echoMap [[texture(8)]], texture2d<float> reflectionMap [[texture(9)]], texture3d<float> skyVolume [[texture(10)]], texture2d_array<float> lampShadow [[texture(11)]], texture2d<float> normalMap [[texture(12)]], texture2d<float> finishMap [[texture(13)]], texture3d<float> windowVolume [[texture(14)]], texture2d_array<float> stampMap [[texture(15)]], sampler texture0Smplr [[sampler(0)]], sampler shadowMapSmplr [[sampler(1)]], sampler shadowDepthSmplr [[sampler(2)]], sampler noiseMapSmplr [[sampler(3)]], sampler materialMapSmplr [[sampler(4)]], sampler reliefMapSmplr [[sampler(5)]], sampler billowOldSmplr [[sampler(6)]], sampler billowNewSmplr [[sampler(7)]], sampler echoMapSmplr [[sampler(8)]], sampler reflectionMapSmplr [[sampler(9)]], sampler skyVolumeSmplr [[sampler(10)]], sampler lampShadowSmplr [[sampler(11)]], sampler normalMapSmplr [[sampler(12)]], sampler finishMapSmplr [[sampler(13)]], sampler windowVolumeSmplr [[sampler(14)]], sampler stampMapSmplr [[sampler(15)]], bool gl_FrontFacing [[front_facing]])
{
    rpc_main_out out = {};
    float4 weather = _1849.weatherHere;
    float thunder = _1849.storm.w;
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
    bool _25901;
    if (false)
    {
        float2 param = in.uv;
        _25901 = hearthUV(param);
    }
    else
    {
        _25901 = false;
    }
    bool burning = _25901;
    bool param_1 = true && (!burning);
    bool param_2 = false;
    recordMotion(param_1, param_2, _1849, in.offset, in.former, out.finalMotion);
    float3 param_3 = float3(0.0);
    float param_4 = 1.0;
    recordAlbedo(param_3, param_4, out.finalAlbedo);
    position = in.offset + float3(_1849.origin);
    float2 param_5 = position.xz;
    setDaylight(param_5, weather, _1849, thunder, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight);
    dimHalls(_1849, sunLight, domeLight, zenithLight, airLight, position);
    bool _25920 = submerged(_1849);
    bool _25931;
    if (_25920)
    {
        int param_6 = 8;
        bool _25924 = tagged(param_6, in.tint);
        bool _25930;
        if (!_25924)
        {
            int param_7 = 7;
            _25930 = tagged(param_7, in.tint);
        }
        else
        {
            _25930 = _25924;
        }
        _25931 = _25930;
    }
    else
    {
        _25931 = _25920;
    }
    if (_25931)
    {
        float3 param_8 = fast::normalize(in.offset);
        float param_9 = length(in.offset);
        float3 _25941 = underside(param_8, param_9, weather, _1849, veil, veilLight, in.offset, sunLight, domeLight, airLight, emberLight, position, noiseMap, noiseMapSmplr, stampMap, stampMapSmplr);
        float3 param_10 = _25941;
        out.finalColor = float4(exposed(param_10, _1849), 1.0);
        return out;
    }
    int param_11 = 8;
    if (tagged(param_11, in.tint))
    {
        float3 param_12 = fast::normalize(in.offset);
        float3 _25956 = skyColor(param_12, weather, _1849, thunder, veil, veilLight, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight, noiseMap, noiseMapSmplr, billowOld, billowOldSmplr, billowNew, billowNewSmplr);
        float3 param_13 = _25956;
        out.finalColor = float4(exposed(param_13, _1849), 1.0);
        return out;
    }
    if (false)
    {
        float4 _25970;
        if (in.secondary.y <= (-100.0))
        {
            float4 _25973 = flakeColor(weather, _1849, veil, veilLight, sheltered, in.offset, sunLight, domeLight, airLight, emberLight, position, noiseMap, noiseMapSmplr, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr, in.uv, in.secondary, in.tint, in.normal, _21055, _21084, lampShadow, lampShadowSmplr, windowVolume, windowVolumeSmplr);
            _25970 = _25973;
        }
        else
        {
            float4 _25979;
            if (in.secondary.y <= (-50.0))
            {
                float4 _25982 = runoffColor(weather, _1849, veil, veilLight, in.offset, sunLight, domeLight, zenithLight, airLight, emberLight, position, noiseMap, noiseMapSmplr, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr, in.uv, in.tint, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr);
                _25979 = _25982;
            }
            else
            {
                float4 _25987;
                if (in.secondary.y < 0.0)
                {
                    float4 _25990 = fountainColor(weather, _1849, veil, veilLight, sheltered, in.offset, sunLight, domeLight, zenithLight, airLight, emberLight, position, noiseMap, noiseMapSmplr, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr, in.uv, in.secondary, in.tint, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr, _21055, _21084, lampShadow, lampShadowSmplr, windowVolume, windowVolumeSmplr);
                    _25987 = _25990;
                }
                else
                {
                    float4 _25995;
                    if (in.secondary.y < 2.0)
                    {
                        _25995 = rainColor(weather, _1849, in.offset, sunLight, domeLight, airLight, position, in.uv, in.secondary);
                    }
                    else
                    {
                        float4 _26000 = sprayColor(_1849, veil, veilLight, in.offset, sunLight, domeLight, airLight, position, in.uv, in.tint);
                        _25995 = _26000;
                    }
                    _25987 = _25995;
                }
                _25979 = _25987;
            }
            _25970 = _25979;
        }
        out.finalColor = _25970;
        return out;
    }
    float dist = length(in.offset);
    float3 v = (-in.offset) / float3(dist);
    bool _26015 = submerged(_1849);
    bool _26023;
    if (_26015)
    {
        _26023 = dist >= (-_1849.fogDistance);
    }
    else
    {
        _26023 = _26015;
    }
    if (_26023)
    {
        float3 param_14 = -v;
        float3 param_15 = airColor(param_14, weather, _1849, veil, veilLight, sunLight, airLight, emberLight);
        out.finalColor = float4(exposed(param_15, _1849), 1.0);
        return out;
    }
    stepX = dfdx(in.offset);
    stepY = dfdy(in.offset);
    if (burning)
    {
        float t = _1849.time + in.secondary.x;
        float3 _26055;
        if (in.uv.x < (-49.0))
        {
            float2 param_16 = in.uv + float2(64.0);
            float param_17 = t;
            _26055 = hearth(param_16, param_17);
        }
        else
        {
            float param_18 = (0.9900000095367431640625 - (0.7200000286102294921875 * (in.uv.y + 64.0))) + (0.1599999964237213134765625 * sin((t * 9.30000019073486328125) + ((in.uv.x + 48.0) * 43.0)));
            _26055 = incandescent(param_18);
        }
        float3 fire = _26055;
        float3 param_19 = -v;
        float param_20 = dist;
        float3 _26093 = hazeAt(param_20, _1849, veil, veilLight, position);
        float3 param_21 = mix(fire, airColor(param_19, weather, _1849, veil, veilLight, sunLight, airLight, emberLight), _26093);
        float3 param_22 = float3(0.0);
        out.finalColor = collected(param_21, param_22, _1849);
        return out;
    }
    int param_23 = 7;
    if (tagged(param_23, in.tint))
    {
        float3 param_24 = v;
        float param_25 = dist;
        float3 _26108 = seaColor(param_24, param_25, weather, _1849, reliefWater, tileBlend, mineralShare, veil, veilLight, sheltered, in.offset, sunLight, domeLight, zenithLight, airLight, emberLight, position, noiseMap, noiseMapSmplr, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, firstShift, secondShift, tileDetail, in.uv, in.tint, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr, _21055, _21084, lampShadow, lampShadowSmplr, windowVolume, windowVolumeSmplr, stampMap, stampMapSmplr);
        float3 water = _26108;
        float param_26 = dist;
        float3 _26112 = hazeAt(param_26, _1849, veil, veilLight, position);
        float3 haze = _26112;
        float3 param_27 = -v;
        float3 param_28 = mix(water, airColor(param_27, weather, _1849, veil, veilLight, sunLight, airLight, emberLight), haze);
        float3 param_29 = float3(0.0);
        out.finalColor = collected(param_28, param_29, _1849);
        return out;
    }
    float2 panePixel = fwidth(in.uv);
    float3 n = fast::normalize(in.normal);
    bool _26136;
    if (false)
    {
        _26136 = !gl_FrontFacing;
    }
    else
    {
        _26136 = false;
    }
    if (_26136)
    {
        n = -n;
    }
    bool bent = dot(fwidth(in.normal), float3(1.0)) > 1.9999999494757503271102905273438e-05;
    float close = 1.0 - smoothstep(14.0, 48.0, dist);
    float3 _26151;
    if (false)
    {
        _26151 = texture0.sample(texture0Smplr, in.uv).xyz;
    }
    else
    {
        _26151 = float3(0.0);
    }
    float3 texel = _26151;
    float3 _26162;
    if (false)
    {
        _26162 = texel * _22987.colDiffuse.xyz;
    }
    else
    {
        _26162 = in.tint.xyz;
    }
    float3 base = _26162;
    float paving = 0.0;
    float metal = 0.0;
    int layer = tag(in.tint) - 32;
    int param_30 = 32;
    bool coated = !drawnElsewhere(param_30);
    int param_31 = 23;
    bool _26185 = tagged(param_31, in.tint);
    bool _26191;
    if (!_26185)
    {
        int param_32 = 30;
        _26191 = tagged(param_32, in.tint);
    }
    else
    {
        _26191 = _26185;
    }
    bool pavingStone = _26191;
    bool _26197 = (layer == 12) || (layer == 13);
    bool _26203;
    if (!_26197)
    {
        int param_33 = 47;
        _26203 = tagged(param_33, in.tint);
    }
    else
    {
        _26203 = _26197;
    }
    bool _26209;
    if (!_26203)
    {
        int param_34 = 48;
        _26209 = tagged(param_34, in.tint);
    }
    else
    {
        _26209 = _26203;
    }
    bool leaf = _26209;
    Finish finish = Finish{ n, 0.0, 1.0 };
    float thick = leaf ? 0.0 : (-1.0);
    int param_35 = 17;
    if (tagged(param_35, in.tint))
    {
        float3 param_36 = base;
        float3 param_37 = n;
        distantGround(param_36, param_37, _1849, in.offset, position, noiseMap, noiseMapSmplr, stepX, stepY);
        base = param_36;
    }
    else
    {
        int param_38 = 47;
        if (tagged(param_38, in.tint))
        {
            float3 param_39 = in.normal;
            float2 param_40 = in.uv;
            float param_41 = in.secondary.x;
            float3 param_42 = v;
            float3 param_43 = base;
            Finish param_44 = finish;
            float _26244 = portrait(param_39, param_40, param_41, param_42, param_43, param_44, in.tint);
            base = param_43;
            finish = param_44;
            thick = _26244;
        }
        else
        {
            bool _26255;
            if (leaf)
            {
                _26255 = in.secondary.y < (-4.000999927520751953125);
            }
            else
            {
                _26255 = leaf;
            }
            if (_26255)
            {
                int param_45 = layer;
                float param_46 = dist;
                float3 param_47 = v;
                float3 param_48 = base;
                Finish param_49 = finish;
                canopy(param_45, param_46, param_47, param_48, param_49, _1849, reliefWater, in.offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, in.uv);
                base = param_48;
                finish = param_49;
            }
            else
            {
                bool _26279;
                if (leaf)
                {
                    _26279 = in.secondary.y < (-3.5);
                }
                else
                {
                    _26279 = leaf;
                }
                if (_26279)
                {
                    int param_50 = layer;
                    float param_51 = dist;
                    float3 param_52 = base;
                    Finish param_53 = finish;
                    crown(param_50, param_51, param_52, param_53, _1849, reliefWater, in.offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, in.uv);
                    base = param_52;
                    finish = param_53;
                }
                else
                {
                    if ((coated && (layer >= 0)) && (layer <= 13))
                    {
                        int param_54 = layer;
                        bool param_55 = bent || (layer == 11);
                        float3 param_56 = base;
                        Finish param_57 = finish;
                        coat(param_54, param_55, param_56, param_57, _1849, reliefWater, tileBlend, mineralShare, in.offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, firstShift, secondShift, tileDetail);
                        base = param_56;
                        finish = param_57;
                    }
                    else
                    {
                        if (pavingStone)
                        {
                            int param_58 = 23;
                            int param_59 = tagged(param_58, in.tint) ? 6 : 8;
                            bool param_60 = n.y > 0.7200000286102294921875;
                            float3 param_61 = base;
                            Finish param_62 = finish;
                            coat(param_59, param_60, param_61, param_62, _1849, reliefWater, tileBlend, mineralShare, in.offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, firstShift, secondShift, tileDetail);
                            base = param_61;
                            finish = param_62;
                            paving = 1.0;
                        }
                        else
                        {
                            int param_63 = 31;
                            bool _26338 = tagged(param_63, in.tint);
                            bool _26343;
                            if (_26338)
                            {
                                _26343 = !isLine(in.tint);
                            }
                            else
                            {
                                _26343 = _26338;
                            }
                            if (_26343)
                            {
                                float3 param_64 = base;
                                Finish param_65 = finish;
                                markings(param_64, param_65, _1849, reliefWater, tileBlend, mineralShare, in.offset, position, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, firstShift, secondShift, tileDetail, in.tint);
                                base = param_64;
                                finish = param_65;
                                paving = 1.0;
                            }
                            else
                            {
                                int param_66 = 18;
                                bool _26356 = tagged(param_66, in.tint);
                                bool _26362;
                                if (!_26356)
                                {
                                    int param_67 = 19;
                                    _26362 = tagged(param_67, in.tint);
                                }
                                else
                                {
                                    _26362 = _26356;
                                }
                                if (_26362)
                                {
                                    int param_68 = tag(in.tint);
                                    float3 param_69 = base;
                                    float3 param_70 = n;
                                    float3 param_71 = v;
                                    Woven cloth = woven(param_68, param_69, param_70, param_71, _1849, in.offset, noiseMap, noiseMapSmplr, stepX, stepY);
                                    base = cloth.color;
                                    finish.normal = cloth.normal;
                                }
                                else
                                {
                                    int param_72 = 255;
                                    bool _26383 = tagged(param_72, in.tint);
                                    bool _26389;
                                    if (!_26383)
                                    {
                                        int param_73 = 0;
                                        _26389 = tagged(param_73, in.tint);
                                    }
                                    else
                                    {
                                        _26389 = _26383;
                                    }
                                    if (_26389)
                                    {
                                        bool param_74 = bent;
                                        float param_75 = close;
                                        float3 param_76 = base;
                                        Finish param_77 = finish;
                                        paint(param_74, param_75, param_76, param_77, _1849, in.offset, noiseMap, noiseMapSmplr, stepX, stepY);
                                        base = param_76;
                                        finish = param_77;
                                    }
                                    else
                                    {
                                        int param_78 = 61;
                                        if (tagged(param_78, in.tint))
                                        {
                                            bool param_79 = bent;
                                            float param_80 = close;
                                            float3 param_81 = base;
                                            Finish param_82 = finish;
                                            float param_83 = metal;
                                            lacquer(param_79, param_80, param_81, param_82, param_83, _1849, in.offset, noiseMap, noiseMapSmplr, stepX, stepY);
                                            base = param_81;
                                            finish = param_82;
                                            metal = param_83;
                                        }
                                        else
                                        {
                                            bool _26428;
                                            if (false)
                                            {
                                                _26428 = _1849.polish > 0.0;
                                            }
                                            else
                                            {
                                                _26428 = false;
                                            }
                                            if (_26428)
                                            {
                                                Finish param_84 = finish;
                                                float param_85;
                                                crafted(param_84, param_85, stepX, stepY, in.uv, normalMap, normalMapSmplr, _22987, finishMap, finishMapSmplr);
                                                finish = param_84;
                                                metal = param_85;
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
    int param_86 = 47;
    float3 _26440;
    if (tagged(param_86, in.tint))
    {
        _26440 = finish.normal;
    }
    else
    {
        _26440 = fast::normalize(in.normal);
    }
    float3 facet = _26440;
    float3 param_87 = facet;
    float2 around = surroundings(param_87, _1849, position, skyVolume, skyVolumeSmplr);
    float rainExposure = 1.0 - around.y;
    int param_88 = 16;
    bool _26459 = tagged(param_88, in.tint);
    bool _26465;
    if (!_26459)
    {
        int param_89 = 20;
        _26465 = tagged(param_89, in.tint);
    }
    else
    {
        _26465 = _26459;
    }
    bool _26470;
    if (!_26465)
    {
        _26470 = isLine(in.tint);
    }
    else
    {
        _26470 = _26465;
    }
    bool road = _26470;
    if (road)
    {
        float wet = (weather.w * (1.0 - cold(_1849))) * rainExposure;
        bool _26483 = !submerged(_1849);
        bool _26489;
        if (_26483)
        {
            _26489 = n.y > 0.7200000286102294921875;
        }
        else
        {
            _26489 = _26483;
        }
        if (_26489)
        {
            reliefWater = wet;
        }
        int param_90 = 16;
        if (tagged(param_90, in.tint))
        {
            float param_91 = dist;
            float param_92 = wet;
            float3 param_93 = base;
            Finish param_94 = finish;
            float param_95;
            landscape(param_91, param_92, param_93, param_94, param_95, _1849, reliefWater, tileBlend, mineralShare, pavedShare, in.offset, position, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, firstShift, secondShift, tileDetail, in.uv, in.secondary);
            base = param_93;
            finish = param_94;
            paving = param_95;
        }
        else
        {
            float param_96 = dist;
            float3 param_97 = base;
            Finish param_98 = finish;
            street(param_96, param_97, param_98, _1849, reliefWater, tileBlend, mineralShare, in.offset, position, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, firstShift, secondShift, tileDetail, in.tint);
            base = param_97;
            finish = param_98;
            paving = 1.0;
        }
    }
    else
    {
        int param_99 = 59;
        if (tagged(param_99, in.tint))
        {
            bool param_100 = bent;
            float param_101 = dist;
            float param_102 = rainExposure;
            float param_103 = around.x;
            float3 param_104 = base;
            Finish param_105 = finish;
            iron(param_100, param_101, param_102, param_103, param_104, param_105, weather, _1849, in.offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, in.uv, in.secondary);
            base = param_104;
            finish = param_105;
        }
        else
        {
            bool _26548;
            if (coated)
            {
                _26548 = tag(in.tint) >= 54;
            }
            else
            {
                _26548 = coated;
            }
            bool _26553;
            if (_26548)
            {
                _26553 = tag(in.tint) <= 60;
            }
            else
            {
                _26553 = _26548;
            }
            if (_26553)
            {
                int param_106 = tag(in.tint);
                bool param_107 = bent;
                float param_108 = dist;
                float param_109 = rainExposure;
                float3 param_110 = base;
                Finish param_111 = finish;
                patina(param_106, param_107, param_108, param_109, param_110, param_111, weather, _1849, reliefWater, tileBlend, mineralShare, in.offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, firstShift, secondShift, tileDetail, in.uv, in.secondary);
                base = param_110;
                finish = param_111;
            }
        }
    }
    bool _26589;
    if (false)
    {
        bool _26575 = in.weathered.y > 0.0;
        bool _26588;
        if (!_26575)
        {
            bool _26581 = in.weathered.y == 0.0;
            bool _26587;
            if (_26581)
            {
                _26587 = in.weathered.x > 0.0;
            }
            else
            {
                _26587 = _26581;
            }
            _26588 = _26587;
        }
        else
        {
            _26588 = _26575;
        }
        _26589 = _26588;
    }
    else
    {
        _26589 = false;
    }
    if (_26589)
    {
        int param_112 = 61;
        bool param_113 = tagged(param_112, in.tint);
        float3 param_114 = base;
        Finish param_115 = finish;
        float param_116 = metal;
        driven(param_113, param_114, param_115, param_116, _1849, noiseMap, noiseMapSmplr, stepX, stepY, in.rest, in.weathered);
        base = param_114;
        finish = param_115;
        metal = param_116;
    }
    bool _26608 = road || pavingStone;
    bool _26614;
    if (!_26608)
    {
        int param_117 = 31;
        _26614 = tagged(param_117, in.tint);
    }
    else
    {
        _26614 = _26608;
    }
    bool ground_1 = _26614;
    bool _26618 = ground_1 && (paving > 0.0);
    bool _26624;
    if (_26618)
    {
        _26624 = n.y > 0.7200000286102294921875;
    }
    else
    {
        _26624 = _26618;
    }
    if (_26624)
    {
        int param_118 = 16;
        float _26630;
        if (tagged(param_118, in.tint))
        {
            _26630 = 1.0 - smoothstep(0.180000007152557373046875, 0.7400000095367431640625, abs(in.uv.x));
        }
        else
        {
            _26630 = 0.0;
        }
        float edge = _26630;
        int param_119 = 31;
        bool _26642 = tagged(param_119, in.tint);
        bool _26654;
        if (!_26642)
        {
            int param_120 = 20;
            bool _26647 = tagged(param_120, in.tint);
            bool _26653;
            if (_26647)
            {
                _26653 = in.tint.x < 0.60000002384185791015625;
            }
            else
            {
                _26653 = _26647;
            }
            _26654 = _26653;
        }
        else
        {
            _26654 = _26642;
        }
        bool sealed = _26654;
        int param_121 = 16;
        float _26658;
        if (tagged(param_121, in.tint))
        {
            _26658 = 1.0 - smoothstep(-0.0599999986588954925537109375, 0.0599999986588954925537109375, in.uv.x);
        }
        else
        {
            _26658 = float(sealed);
        }
        float traffic = _26658;
        float param_122 = dist;
        float param_123 = traffic;
        float param_124 = edge;
        bool param_125 = sealed;
        float3 param_126 = base;
        Finish param_127 = finish;
        wear(param_122, param_123, param_124, param_125, param_126, param_127, _1849, pavedShare, in.offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
        base = param_126;
        finish = param_127;
    }
    int param_128 = 16;
    bool _26686 = tagged(param_128, in.tint);
    bool _26692;
    if (!_26686)
    {
        int param_129 = 48;
        _26692 = tagged(param_129, in.tint);
    }
    else
    {
        _26692 = _26686;
    }
    if (_26692)
    {
        float2 param_130 = position.xz;
        float3 param_131 = base;
        base *= trackShade(param_130, param_131, _1849, stampMap, stampMapSmplr);
    }
    float3 param_132 = fast::max(base, float3(0.0));
    base = linear(param_132);
    float free = lane(position, in.uv, in.secondary, in.tint);
    float3 _26712;
    if (leaf)
    {
        _26712 = finish.normal;
    }
    else
    {
        float3 param_133 = facet;
        bool param_134 = ground_1;
        float param_135 = dist;
        _26712 = kerbed(param_133, param_134, param_135, in.rest);
    }
    float3 param_136 = _26712;
    bool param_137 = leaf;
    float param_138 = free;
    float param_139 = finish.open;
    float param_140 = around.y;
    float buried = snowOn(param_136, param_137, param_138, param_139, param_140, weather, _1849, in.offset, position, noiseMap, noiseMapSmplr, stepX, stepY, in.uv, in.secondary, in.tint, in.rest, in.weathered);
    if (buried > 0.0)
    {
        float param_141 = buried;
        float param_142 = free;
        float3 param_143 = facet;
        float3 param_144 = base;
        Finish param_145 = finish;
        snowed(param_141, param_142, param_143, param_144, param_145, _1849, in.offset, noiseMap, noiseMapSmplr, stepX, stepY);
        base = param_144;
        finish = param_145;
    }
    metal *= (1.0 - buried);
    n = finish.normal;
    sheltered = around.y * (1.0 - around.x);
    float open = around.x;
    float2 param_146 = around;
    float param_147 = dist;
    float hollow = finish.open * gorge(param_146, param_147);
    float gloss = finish.gloss;
    float film = 0.0;
    float3 param_148 = base;
    float param_149 = gloss;
    float param_150 = metal;
    float3 sheen = drySheen(param_148, param_149, param_150, _1849);
    float param_151 = free;
    float moist = moisture(param_151, weather, _1849) * (1.0 - buried);
    bool _26804 = ((!submerged(_1849)) && ground_1) && (moist > 0.004999999888241291046142578125);
    bool _26810;
    if (_26804)
    {
        _26810 = n.y > 0.7200000286102294921875;
    }
    else
    {
        _26810 = _26804;
    }
    if (_26810)
    {
        float soak = (moist * mix(0.449999988079071044921875, 1.0, paving)) * rainExposure;
        float3 param_152 = base;
        float3 param_153 = n;
        float param_154 = film;
        float param_155 = soak;
        float param_156 = dist;
        float param_157 = free;
        float3 _26832 = wetGround(param_152, param_153, param_154, param_155, param_156, param_157, weather, _1849, in.offset, position, noiseMap, noiseMapSmplr, stepX, stepY, in.uv, in.secondary, in.tint, in.normal);
        n = param_153;
        film = param_154;
        base = _26832;
        film *= paving;
        gloss = mix(mix(0.449999988079071044921875, gloss, _1849.polish), 0.86000001430511474609375, film);
        sheen *= (1.0 - film);
    }
    bool _26849 = !submerged(_1849);
    bool _26854;
    if (_26849)
    {
        int param_158 = 16;
        _26854 = tagged(param_158, in.tint);
    }
    else
    {
        _26854 = _26849;
    }
    bool _26860;
    if (_26854)
    {
        _26860 = in.uv.x > 8.0;
    }
    else
    {
        _26860 = _26854;
    }
    bool _26866;
    if (_26860)
    {
        _26866 = in.secondary.y < (-2.0);
    }
    else
    {
        _26866 = _26860;
    }
    bool _26875;
    if (_26866)
    {
        _26875 = position.y < (in.secondary.y + 0.800000011920928955078125);
    }
    else
    {
        _26875 = _26866;
    }
    if (_26875)
    {
        float param_159 = dist;
        float param_160 = in.secondary.x * smoothstep(8.0, 10.0, in.uv.x);
        float3 param_161 = base;
        float3 param_162 = n;
        float param_163 = film;
        float param_164 = gloss;
        float3 param_165 = sheen;
        washBeach(param_159, param_160, param_161, param_162, param_163, param_164, param_165, weather, _1849, in.offset, position, noiseMap, noiseMapSmplr, stepX, stepY, in.secondary);
        base = param_161;
        n = param_162;
        film = param_163;
        gloss = param_164;
        sheen = param_165;
    }
    float3 polished = float3(0.0);
    float3 diffuse = base * (1.0 - metal);
    bool _26915;
    if (!false)
    {
        int param_166 = 61;
        _26915 = tagged(param_166, in.tint);
    }
    else
    {
        _26915 = false;
    }
    bool mirroring = _26915;
    bool _26923;
    if (mirroring)
    {
        _26923 = fast::max(gloss, metal) > 0.0;
    }
    else
    {
        _26923 = mirroring;
    }
    if (_26923)
    {
        float3 param_167 = n;
        float3 param_168 = v;
        float3 param_169 = base;
        float param_170 = gloss;
        float param_171 = metal;
        float param_172 = open;
        polished = softMirror(param_167, param_168, param_169, param_170, param_171, param_172, weather, _1849, veil, veilLight, in.offset, sunLight, domeLight, zenithLight, airLight, emberLight, position, echoMap, echoMapSmplr, skyVolume, skyVolumeSmplr) * hollow;
    }
    float incidence = fast::max(dot(n, float3(_1849.sun)), 0.0);
    if (leaf && (thick >= 0.0))
    {
        incidence = 0.7200000286102294921875 * fast::max((dot(n, float3(_1849.sun)) + 0.3499999940395355224609375) / 1.35000002384185791015625, 0.0);
    }
    bool _26969 = ((incidence == 0.0) && (film == 0.0)) && (thick < 0.0);
    bool _26974;
    if (_26969)
    {
        _26974 = !transparent(in.tint);
    }
    else
    {
        _26974 = _26969;
    }
    bool _26979;
    if (_26974)
    {
        _26979 = !submerged(_1849);
    }
    else
    {
        _26979 = _26974;
    }
    bool averted = _26979;
    float _26982;
    if (averted)
    {
        _26982 = 0.0;
    }
    else
    {
        float3 param_173 = facet;
        _26982 = sunlight(param_173, weather, _1849, in.offset, position, noiseMap, noiseMapSmplr, shadowMap, shadowMapSmplr, shadowDepth, shadowDepthSmplr);
    }
    float visible = _26982;
    int param_174 = 47;
    if (tagged(param_174, in.tint))
    {
        float param_175 = in.normal.z;
        visible *= ownShade(param_175, _1849, in.offset);
    }
    int param_176 = 48;
    if (tagged(param_176, in.tint))
    {
        incidence += (0.20000000298023223876953125 * powr(fast::max(dot(-v, float3(_1849.sun)), 0.0), 3.0));
    }
    float3 param_177 = n;
    float param_178 = open;
    float3 soft = polished + ((diffuse * ambientLight(param_177, param_178, _1849, sunLight, domeLight, airLight)) * hollow);
    float3 rgb = soft + (((diffuse * sunLight) * visible) * incidence);
    bool _27037 = thick >= 0.0;
    bool _27043;
    if (_27037)
    {
        int param_179 = 48;
        _27043 = !tagged(param_179, in.tint);
    }
    else
    {
        _27043 = _27037;
    }
    if (_27043)
    {
        float3 param_180 = v;
        float param_181 = thick;
        rgb += ((diffuse * sunLight) * backlight(param_180, param_181, weather, _1849, in.offset, position, noiseMap, noiseMapSmplr, shadowDepth, shadowDepthSmplr));
    }
    if (submerged(_1849))
    {
        float3 param_182 = n;
        float param_183 = visible;
        rgb *= waterLight(param_182, param_183, weather, _1849, in.offset, position, noiseMap, noiseMapSmplr);
    }
    if (film > 0.0)
    {
        float3 ray = reflect(-v, n);
        float3 param_184 = ray;
        float2 param_185 = n.xz * float2(0.4000000059604644775390625, 0.89999997615814208984375);
        float param_186 = 1.39999997615814208984375 - film;
        float param_187 = dist;
        float3 image = mirror(param_184, param_185, param_186, param_187, weather, _1849, veil, veilLight, in.offset, sunLight, domeLight, zenithLight, airLight, emberLight, position, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr) * mix(0.3499999940395355224609375, 1.0, open);
        float param_188 = dot(n, v);
        rgb = mix(rgb, image, float3(film * wetFresnel(param_188)));
    }
    bool _27111 = ((_1849.heat.x > 0.0) && ground_1) && (paving > 0.0);
    bool _27117;
    if (_27111)
    {
        _27117 = n.y > 0.7200000286102294921875;
    }
    else
    {
        _27117 = _27111;
    }
    if (_27117)
    {
        float3 param_189 = rgb;
        float3 param_190 = facet;
        float3 param_191 = v;
        float param_192 = paving;
        rgb = shimmered(param_189, param_190, param_191, param_192, weather, _1849, veil, veilLight, in.offset, sunLight, domeLight, zenithLight, airLight, emberLight, noiseMap, noiseMapSmplr, stepX, stepY, echoMap, echoMapSmplr);
    }
    if ((film > 0.0) || any(sheen != float3(0.0)))
    {
        float param_193 = gloss;
        float3 param_194 = n;
        float3 param_195 = v;
        float3 param_196 = float3(_1849.sun);
        float3 param_197 = sheen;
        float param_198 = film;
        float param_199 = highlightPower(param_193);
        rgb += (((sunLight * visible) * glint(param_194, param_195, param_196, param_197, param_198, param_199)) * 0.039999999105930328369140625);
    }
    int param_200 = 10;
    bool _27162 = tagged(param_200, in.tint);
    bool _27168;
    if (!_27162)
    {
        int param_201 = 11;
        _27168 = tagged(param_201, in.tint);
    }
    else
    {
        _27168 = _27162;
    }
    bool framed = _27168;
    bool _27176;
    if (!framed)
    {
        int param_202 = 25;
        _27176 = tagged(param_202, in.tint);
    }
    else
    {
        _27176 = framed;
    }
    bool _27182;
    if (!_27176)
    {
        int param_203 = 26;
        _27182 = tagged(param_203, in.tint);
    }
    else
    {
        _27182 = _27176;
    }
    bool furnished = _27182;
    float _27185;
    if (furnished)
    {
        _27185 = 1.0 - smoothstep(13.0, 34.0, dist);
    }
    else
    {
        _27185 = 0.0;
    }
    float amount = _27185;
    if ((amount < 1.0) || framed)
    {
        float3 param_204 = diffuse;
        float3 param_205 = n;
        float3 param_206 = v;
        float3 param_207 = sheen;
        float param_208 = film;
        float param_209 = gloss;
        float3 lamps = lampLight(param_204, param_205, param_206, param_207, param_208, param_209, _1849, sheltered, in.offset, sunLight, domeLight, position, _21055, _21084, lampShadow, lampShadowSmplr, windowVolume, windowVolumeSmplr);
        rgb += lamps;
        soft += (lamps * 0.699999988079071044921875);
    }
    float3 dark = rgb;
    int param_210 = 21;
    bool _27224 = tagged(param_210, in.tint);
    bool _27230;
    if (!_27224)
    {
        int param_211 = 22;
        _27230 = tagged(param_211, in.tint);
    }
    else
    {
        _27230 = _27224;
    }
    if (_27230 || furnished)
    {
        int param_212 = 22;
        bool _27237 = tagged(param_212, in.tint);
        bool _27243;
        if (!_27237)
        {
            int param_213 = 26;
            _27243 = tagged(param_213, in.tint);
        }
        else
        {
            _27243 = _27237;
        }
        bool _27249;
        if (!_27243)
        {
            int param_214 = 11;
            _27249 = tagged(param_214, in.tint);
        }
        else
        {
            _27249 = _27243;
        }
        bool lit = _27249;
        float night = 1.0 - smoothstep(-0.119999997317790985107421875, 0.100000001490116119384765625, _1849.skySun.y);
        float glass = 1.0;
        float3 _27258;
        if (framed)
        {
            float3 param_215 = float3(0.944999992847442626953125, 0.875, 0.736999988555908203125);
            _27258 = linear(param_215);
        }
        else
        {
            _27258 = float3(0.02199999988079071044921875, 0.0240000002086162567138671875, 0.026000000536441802978515625);
        }
        float3 rail = _27258;
        float3 wood = (rgb * rail) / base;
        float3 _27278;
        if (lit)
        {
            _27278 = (roomLight(position) * night) * (1.0 - amount);
        }
        else
        {
            _27278 = float3(0.0);
        }
        float3 glowing = _27278;
        float2 askew = float2(0.0);
        float3 front = ((sunLight * 0.550000011920928955078125) * visible) * incidence;
        float shine = 0.20000000298023223876953125;
        bool street_1 = false;
        if (furnished)
        {
            float2 param_216 = panePixel;
            Pane pane = paneHere(param_216, stepX, stepY, in.uv);
            if (framed)
            {
                Pane param_217 = pane;
                pane = glazing(param_217);
                Pane param_218 = pane;
                glass = glassShare(param_218);
            }
            else
            {
                Pane param_219 = pane;
                if (tall(param_219))
                {
                    Pane param_220 = pane;
                    glass = slimShare(param_220);
                }
            }
            Pane param_221 = pane;
            float3 param_222 = n;
            float3 param_223 = v;
            Room room = roomBehind(param_221, param_222, param_223, in.secondary, in.tint);
            float3 param_224 = n;
            float param_225 = open;
            float param_226 = visible;
            float3 light = roomDaylight(param_224, param_225, param_226, _1849, sunLight, domeLight);
            Room param_227 = room;
            bool param_228 = lit;
            float param_229 = night;
            float3 _27347 = roomBulb(param_227, param_228, param_229, _1849);
            float3 bulb = _27347;
            Room param_230 = room;
            Pane param_231 = pane;
            float3 param_232 = light * 0.300000011920928955078125;
            float3 param_233 = glowing * 5.0;
            float3 _27359 = roomFromAfar(param_230, param_231, param_232, param_233, pen);
            float3 inside = _27359;
            if (amount > 0.0)
            {
                Room param_234 = room;
                Pane param_235 = pane;
                float3 param_236 = light * 0.4199999868869781494140625;
                float3 param_237 = bulb;
                float3 _27374 = interior(param_234, param_235, param_236, param_237, in.tint, pen);
                inside = mix(inside, _27374, float3(amount));
            }
            Room param_238 = room;
            Pane param_239 = pane;
            float3 param_240 = inside;
            float3 param_241 = ((front + (light * 0.800000011920928955078125)) + (bulb * (0.519999980926513671875 * amount))) + glowing;
            float3 _27396 = dressed(param_238, param_239, param_240, param_241, in.tint, pen);
            rgb = _27396;
            glowing = float3(0.0);
            Room param_242 = room;
            Pane param_243 = pane;
            float param_244 = dist;
            askew = askewOf(param_242, param_243, param_244);
            Room param_245 = room;
            Pane param_246 = pane;
            shine = shineOf(param_245, param_246);
            street_1 = bool(room.assigned);
        }
        else
        {
            float3 param_247 = n;
            float param_248 = open;
            float param_249 = visible;
            float3 param_250 = rgb;
            float3 param_251 = front + (roomDaylight(param_247, param_248, param_249, _1849, sunLight, domeLight) * 0.800000011920928955078125);
            float param_252 = dist;
            rgb = distantBlinds(param_250, param_251, param_252, in.tint);
        }
        float3 param_253 = rgb;
        float3 param_254 = n;
        float2 param_255 = askew;
        float param_256 = shine;
        bool param_257 = street_1;
        float3 param_258 = v;
        float param_259 = open;
        float param_260 = visible;
        float3 _27444 = paneColor(param_253, param_254, param_255, param_256, param_257, param_258, param_259, param_260, weather, _1849, thunder, veil, veilLight, in.offset, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight, position, noiseMap, noiseMapSmplr, billowOld, billowOldSmplr, billowNew, billowNewSmplr, echoMap, echoMapSmplr);
        rgb = _27444 + glowing;
        rgb = mix(wood, rgb, float3(glass));
        soft = mix((soft * rail) / base, soft, float3(glass));
        diffuse = mix(rail, diffuse * (1.0 - amount), float3(glass));
    }
    int param_261 = 1;
    if (tagged(param_261, in.tint))
    {
        float3 param_262 = in.tint.xyz;
        rgb = linear(param_262) * 1.89999997615814208984375;
    }
    int param_263 = 2;
    if (tagged(param_263, in.tint))
    {
        float3 param_264 = in.tint.xyz;
        rgb = linear(param_264) * 9.0;
    }
    int param_265 = 24;
    if (tagged(param_265, in.tint))
    {
        float3 param_266 = in.tint.xyz;
        rgb = mix(rgb * float3(0.36000001430511474609375, 0.4699999988079071044921875, 0.7200000286102294921875), linear(param_266) * 5.0, float3(_1849.skySun.w));
    }
    int param_267 = 63;
    if (tagged(param_267, in.tint))
    {
        float3 param_268 = in.tint.xyz;
        rgb += (linear(param_268) * (0.119999997317790985107421875 * _1849.skySun.w));
    }
    int param_269 = 3;
    if (tagged(param_269, in.tint))
    {
        float3 param_270 = v;
        float param_271 = dist;
        float param_272 = visible;
        float3 param_273 = float3(0.0350000001490116119384765625, 0.125, 0.115000002086162567138671875);
        float2 param_274 = waves(_1849, in.offset, noiseMap, noiseMapSmplr) * 0.550000011920928955078125;
        rgb = waterColor(param_270, param_271, param_272, param_273, param_274, weather, _1849, veil, veilLight, in.offset, sunLight, domeLight, zenithLight, airLight, emberLight, position, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr);
    }
    int param_275 = 6;
    if (tagged(param_275, in.tint))
    {
        float3 param_276 = v;
        float param_277 = dist;
        float param_278 = visible;
        float3 param_279 = float3(0.01200000010430812835693359375, 0.07500000298023223876953125, 0.0949999988079071044921875);
        float2 param_280 = waves(_1849, in.offset, noiseMap, noiseMapSmplr);
        rgb = waterColor(param_276, param_277, param_278, param_279, param_280, weather, _1849, veil, veilLight, in.offset, sunLight, domeLight, zenithLight, airLight, emberLight, position, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr);
    }
    if (false)
    {
        float3 param_281 = texel;
        rgb += ((linear(param_281) * float3(_22987.glow)) * (_1849.emission * _1849.skySun.w));
    }
    float3 param_282 = diffuse;
    float3 param_283 = dark;
    float3 param_284 = rgb;
    diffuse = withoutGlow(param_282, param_283, param_284);
    bool _27572;
    if (false)
    {
        _27572 = onGlass(_1849, in.offset);
    }
    else
    {
        _27572 = false;
    }
    if (_27572)
    {
        float4 seen = lookingGlass(_1849, in.offset, reflectionMap, reflectionMapSmplr);
        rgb = mix(rgb, seen.xyz, float3(seen.w));
        soft *= (1.0 - seen.w);
        diffuse *= (1.0 - seen.w);
    }
    bool _27595 = dist < 11.0;
    bool _27601;
    if (_27595)
    {
        _27601 = n.y > 0.64999997615814208984375;
    }
    else
    {
        _27601 = _27595;
    }
    if (_27601)
    {
        float param_285 = dist;
        float planted = contactShade(param_285, _1849, position);
        rgb *= planted;
        soft *= planted;
    }
    float param_286 = dist;
    float3 _27617 = hazeAt(param_286, _1849, veil, veilLight, position);
    float3 haze_1 = _27617;
    float _27626;
    if (leaf)
    {
        _27626 = 0.0;
    }
    else
    {
        int param_287 = tag(in.tint);
        float param_288 = around.y;
        _27626 = brittleness(param_287, param_288);
    }
    float3 param_289 = (diffuse * hollow) * (float3(1.0) - haze_1);
    float param_290 = 1.0 - (0.5 * _27626);
    recordAlbedo(param_289, param_290, out.finalAlbedo);
    float3 param_291 = -v;
    float3 param_292 = mix(rgb, airColor(param_291, weather, _1849, veil, veilLight, sunLight, airLight, emberLight), haze_1);
    float3 param_293 = soft * (float3(1.0) - haze_1);
    out.finalColor = collected(param_292, param_293, _1849);
    return out;
}
