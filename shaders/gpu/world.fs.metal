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

constant spvUnsafeArray<float, 15> _2067 = spvUnsafeArray<float, 15>({ 0.550000011920928955078125, 0.5, 0.800000011920928955078125, 0.3300000131130218505859375, 0.2800000011920928955078125, 0.62000000476837158203125, 0.4199999868869781494140625, 0.5, 0.5, 0.4199999868869781494140625, 0.62000000476837158203125, 0.699999988079071044921875, 0.449999988079071044921875, 0.550000011920928955078125, 0.12999999523162841796875 });
constant spvUnsafeArray<float4, 5> _9290 = spvUnsafeArray<float4, 5>({ float4(-0.959999978542327880859375, 0.2800000011920928955078125, 0.12080000340938568115234375, 1.0887000560760498046875), float4(-0.998899996280670166015625, -0.0478000007569789886474609375, 0.19040000438690185546875, 1.36670005321502685546875), float4(-0.71619999408721923828125, 0.697899997234344482421875, 0.3307000100612640380859375, 1.8011000156402587890625), float4(-0.8931000232696533203125, -0.4499000012874603271484375, 0.50269997119903564453125, 2.2205998897552490234375), float4(-0.28799998760223388671875, 0.95759999752044677734375, 0.757000029087066650390625, 2.725100040435791015625) });
constant spvUnsafeArray<float2, 5> _9303 = spvUnsafeArray<float2, 5>({ float2(0.4199999868869781494140625, 0.1599999964237213134765625), float2(0.23999999463558197021484375, 0.17000000178813934326171875), float2(0.0599999986588954925537109375, 0.2700000107288360595703125), float2(0.0, 0.189999997615814208984375), float2(0.0, 0.119999997317790985107421875) });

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
bool hearthUV(thread const float2& st)
{
    bool _2270 = abs(st.y + 63.5) < 0.5099999904632568359375;
    bool _2289;
    if (_2270)
    {
        bool _2278 = abs(st.x + 64.0) < 4.0;
        bool _2288;
        if (!_2278)
        {
            _2288 = abs(st.x + 47.5) < 0.5099999904632568359375;
        }
        else
        {
            _2288 = _2278;
        }
        _2289 = _2288;
    }
    else
    {
        _2289 = _2270;
    }
    return _2289;
}

static inline __attribute__((always_inline))
void recordMotion(thread const bool& lasting, thread const bool& cameraOwner, constant Frame& _813, thread float3& offset, thread float3& former, thread float4& finalMotion)
{
    float4 now = _813.viewProjection * float4(offset, 1.0);
    float4 before = _813.previousView * float4(former, 1.0);
    bool _843 = _813.tracking > 0.0;
    bool _850;
    if (_843)
    {
        _850 = before.w > 0.00999999977648258209228515625;
    }
    else
    {
        _850 = _843;
    }
    bool known = _850;
    float2 _853;
    if (known)
    {
        _853 = (((now.xy / float2(now.w)) - _813.jitter) - (before.xy / float2(before.w))) * 0.5;
    }
    else
    {
        _853 = float2(0.0);
    }
    float2 travel = _853;
    float mask = float(cameraOwner);
    float4 _887;
    if (_813.tracking > 0.0)
    {
        _887 = float4(select(float2(4.0), travel, bool2(lasting)), mask, 1.0);
    }
    else
    {
        _887 = float4(mask);
    }
    finalMotion = _887;
}

static inline __attribute__((always_inline))
void recordAlbedo(thread const float3& reflected, thread const float& cover, thread float4& finalAlbedo)
{
    finalAlbedo = float4(sqrt(fast::clamp(reflected, float3(0.0), float3(1.0))), cover);
}

static inline __attribute__((always_inline))
float3 sunColor(constant Frame& _813)
{
    float height = fast::max(_813.skySun.y, 0.0);
    float path = (1.0 / (height + (0.02500000037252902984619140625 * exp((-11.0) * height)))) - 1.0;
    float3 day = float3(3.0, 2.8599998950958251953125, 2.61999988555908203125) * exp(float3(0.039999999105930328369140625, 0.087999999523162841796875, 0.185000002384185791015625) * (-path));
    float3 key = (day * smoothstep(0.0, 0.07500000298023223876953125, _813.skySun.y)) + (float3(0.0540000014007091522216796875, 0.082999996840953826904296875, 0.14200000464916229248046875) * smoothstep(0.0, 0.14000000059604644775390625, -_813.skySun.y));
    return (key * (1.0 - (0.949999988079071044921875 * _813.weather.x))) * (1.0 - (0.75 * _813.weather.z));
}

static inline __attribute__((always_inline))
float daylight(constant Frame& _813)
{
    return smoothstep(-0.1500000059604644775390625, 0.20999999344348907470703125, _813.skySun.y);
}

static inline __attribute__((always_inline))
float dusk(constant Frame& _813)
{
    return (1.0 - smoothstep(0.0, 0.4600000083446502685546875, abs(_813.skySun.y))) * (1.0 - _813.weather.x);
}

static inline __attribute__((always_inline))
float3 domeColor(constant Frame& _813)
{
    float day = daylight(_813);
    float3 clear = mix(float3(0.0280000008642673492431640625, 0.0439999997615814208984375, 0.09399999678134918212890625), float3(0.449999988079071044921875, 0.5299999713897705078125, 0.660000026226043701171875), float3(day)) + (float3(0.104999996721744537353515625, 0.02999999932944774627685546875, 0.01200000010430812835693359375) * dusk(_813));
    float3 cover = mix(float3(0.04500000178813934326171875, 0.056000001728534698486328125, 0.07999999821186065673828125), float3(0.7200000286102294921875, 0.7599999904632568359375, 0.819999992847442626953125), float3(day));
    return mix(clear, cover, float3(fast::max(_813.weather.x, 0.699999988079071044921875 * _813.weather.z))) * (1.0 - (0.2199999988079071044921875 * _813.weather.y));
}

static inline __attribute__((always_inline))
float3 horizonColor(constant Frame& _813)
{
    float day = daylight(_813);
    float3 clear = mix(float3(0.00650000013411045074462890625, 0.01200000010430812835693359375, 0.02899999916553497314453125), float3(0.579999983310699462890625, 0.920000016689300537109375, 1.2799999713897705078125), float3(day)) + ((float3(0.4199999868869781494140625, 0.100000001490116119384765625, -0.1599999964237213134765625) * dusk(_813)) * day);
    float3 cover = mix(float3(0.008000000379979610443115234375, 0.010999999940395355224609375, 0.0170000009238719940185546875), float3(0.569999992847442626953125, 0.62999999523162841796875, 0.680000007152557373046875), float3(day));
    return mix(clear, cover, float3(fast::clamp((_813.weather.x * 0.85000002384185791015625) + (_813.weather.z * 0.5), 0.0, 1.0))) * (1.0 - (0.25 * _813.weather.y));
}

static inline __attribute__((always_inline))
float3 zenithColor(constant Frame& _813)
{
    float3 clear = mix(float3(0.001599999959580600261688232421875, 0.00319999991916120052337646484375, 0.011500000022351741790771484375), float3(0.02999999932944774627685546875, 0.2150000035762786865234375, 0.7400000095367431640625), float3(daylight(_813)));
    return mix(clear, horizonColor(_813) * 0.89999997615814208984375, float3(fast::max(smoothstep(0.3499999940395355224609375, 1.0, _813.weather.x), 0.800000011920928955078125 * _813.weather.z)));
}

static inline __attribute__((always_inline))
void setDaylight(constant Frame& _813, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& zenithLight)
{
    sunLight = sunColor(_813);
    domeLight = domeColor(_813);
    airLight = horizonColor(_813);
    zenithLight = zenithColor(_813);
}

static inline __attribute__((always_inline))
bool submerged(constant Frame& _813)
{
    return _813.fogDistance < 0.0;
}

static inline __attribute__((always_inline))
int tag(thread float4& tint, constant Draw& _11643)
{
    int _11712;
    if (_11643.surface == 0)
    {
        _11712 = int((tint.w * 255.0) + 0.5);
    }
    else
    {
        _11712 = -1;
    }
    return _11712;
}

static inline __attribute__((always_inline))
bool tagged(thread const int& value, thread float4& tint, constant Draw& _11643)
{
    return tag(tint, _11643) == value;
}

static inline __attribute__((always_inline))
float3 airColor(thread const float3& ray, constant Frame& _813, thread float3& sunLight, thread float3& airLight)
{
    if (submerged(_813))
    {
        float sky = smoothstep(-0.75, 0.949999988079071044921875, ray.y);
        float light = mix(0.0949999988079071044921875, 1.0, daylight(_813)) * (1.0 - (0.36000001430511474609375 * _813.weather.y));
        float depth = fast::max(0.0, (-_813.eye[1u]) - 3.0);
        return (mix(float3(0.008000000379979610443115234375, 0.06800000369548797607421875, 0.10999999940395355224609375), float3(0.032999999821186065673828125, 0.319999992847442626953125, 0.3499999940395355224609375), float3(sky)) * light) * exp((-0.078000001609325408935546875) * depth);
    }
    float toward = fast::max(dot(ray, _813.skySun.xyz), 0.0);
    float glow = (0.054999999701976776123046875 * powr(toward, 5.0)) + (0.12999999523162841796875 * powr(toward, 40.0));
    return airLight + ((sunLight * glow) * daylight(_813));
}

static inline __attribute__((always_inline))
float tiled(thread const float3& axis, thread const float3& start, thread const float3& delta)
{
    float3 grid = start / float3(128.0);
    float3 local = delta + (fract(grid) * 128.0);
    return dot(local, axis) + fract(dot(floor(grid), fract(axis * 128.0)));
}

static inline __attribute__((always_inline))
float2 pattern(thread const Face& face, thread const float& scale, constant Frame& _813, thread float3& offset)
{
    float3 param = face.side * scale;
    float3 param_1 = float3(_813.origin);
    float3 param_2 = offset;
    float3 param_3 = face.up * scale;
    float3 param_4 = float3(_813.origin);
    float3 param_5 = offset;
    return float2(tiled(param, param_1, param_2), tiled(param_3, param_4, param_5));
}

static inline __attribute__((always_inline))
float2 ground(thread const float& scale, constant Frame& _813, thread float3& offset)
{
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = scale;
    return pattern(param, param_1, _813, offset);
}

static inline __attribute__((always_inline))
float3 hazeAt(thread const float& distanceToEye, constant Frame& _813, thread float3& position)
{
    if (submerged(_813))
    {
        float d = distanceToEye / (-_813.fogDistance);
        float3 transmission = exp(float3(-3.900000095367431640625, -1.5, -1.17999994754791259765625) * d);
        return float3(1.0) - (transmission * (1.0 - smoothstep(0.37999999523162841796875, 1.0, d)));
    }
    float fog = _813.weather.z;
    float _4530;
    if (_813.fogDistance > 0.0)
    {
        _4530 = _813.fogDistance;
    }
    else
    {
        _4530 = 3140.0;
    }
    float reach = _4530;
    float density = ((0.0003600000054575502872467041015625 * (3140.0 / reach)) + (0.001550000044517219066619873046875 * _813.weather.y)) + (((0.02099999971687793731689453125 * fog) * fog) * fog);
    float2 ends = fast::max(float2(position.y, _813.eye[1u]), float2(0.0));
    float2 low = exp(ends * (-0.006000000052154064178466796875));
    float layer = ((low.x + low.y) + (4.0 * sqrt(low.x * low.y))) / 6.0;
    density *= mix(1.0, fast::max(0.4199999868869781494140625, layer), fog);
    float3 scatter = mix(float3(0.7200000286102294921875, 1.0, 1.41999995708465576171875), float3(1.0), float3(fast::clamp(fog + _813.weather.y, 0.0, 1.0)));
    float3 fade = float3(1.0) - exp(scatter * ((-fast::max(0.0, distanceToEye - 3.0)) * density));
    return mix(fade, float3(1.0), float3(smoothstep(0.4600000083446502685546875 * reach, reach, distanceToEye)));
}

static inline __attribute__((always_inline))
float3 underside(thread const float3& ray, thread const float& dist, constant Frame& _813, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position)
{
    float3 param = ray;
    float3 deep = airColor(param, _813, sunLight, airLight);
    float param_1 = 0.0570000000298023223876953125;
    float2 a = noiseMap.sample(noiseMapSmplr, (ground(param_1, _813, offset) + (float2(0.01899999938905239105224609375, 0.006000000052154064178466796875) * _813.time))).xw;
    float param_2 = 0.12399999797344207763671875;
    float2 b = noiseMap.sample(noiseMapSmplr, (ground(param_2, _813, offset) + (float2(-0.0130000002682209014892578125, -0.017999999225139617919921875) * _813.time))).wx;
    float3 ripple = fast::normalize(ray + (float3(a.x - b.x, 0.0, a.y - b.y) * 0.300000011920928955078125));
    float cone = smoothstep(0.569999992847442626953125, 0.730000019073486328125, ripple.y);
    float flash = powr(fast::max(0.0, dot(ripple, fast::normalize(_813.skySun.xyz + float3(0.0, 0.540000021457672119140625, 0.0)))), 38.0);
    float3 light = (domeLight * (0.7400000095367431640625 + (0.36000001430511474609375 * b.y))) + ((sunLight * flash) * daylight(_813));
    float3 ceiling = mix(deep * (0.730000019073486328125 + (0.800000011920928955078125 * a.x)), float3(0.430000007152557373046875, 0.87000000476837158203125, 0.959999978542327880859375) * light, float3(cone));
    float param_3 = dist * 0.7200000286102294921875;
    return mix(ceiling, deep, hazeAt(param_3, _813, position));
}

static inline __attribute__((always_inline))
float3 display(thread const float3& light)
{
    float3 x = light * 1.08000004291534423828125;
    float peak = fast::max(fast::max(x.x, x.y), fast::max(x.z, 9.9999997473787516355514526367188e-05));
    return sqrt(mix(x * ((1.0 - exp(-peak)) / peak), float3(1.0) - exp(-x), float3(0.4000000059604644775390625)));
}

static inline __attribute__((always_inline))
float3 exposed(thread const float3& light, constant Frame& _813)
{
    float3 _1089;
    if (_813.linearTarget > 0.0)
    {
        _1089 = light;
    }
    else
    {
        float3 param = light;
        _1089 = display(param);
    }
    return _1089;
}

static inline __attribute__((always_inline))
float2 cloudDrift(thread const float2& from, thread const float& moment)
{
    return (from * 0.00120000005699694156646728515625) + (float2(0.01200000010430812835693359375, 0.0040000001899898052215576171875) * moment);
}

static inline __attribute__((always_inline))
float3 beforeDrift(thread const float3& ray, thread const float4& view, constant Frame& _813)
{
    float2 param = float2(_813.eye[0], _813.eye[2]);
    float param_1 = _813.time;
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
    float2 _4768;
    if (level0 > 0.0)
    {
        _4768 = ray.xz / float2(level0);
    }
    else
    {
        _4768 = float2(0.0);
    }
    float2 way = _4768;
    return float2(0.5) + ((way * 0.5) * sqrt(1.0 - fast::clamp(ray.y, 0.0, 1.0)));
}

static inline __attribute__((always_inline))
float4 billows(thread const float3& ray, constant Frame& _813, texture2d<float> billowOld, sampler billowOldSmplr, texture2d<float> billowNew, sampler billowNewSmplr)
{
    float3 param = ray;
    float4 param_1 = _813.billowView[0];
    float3 param_2 = beforeDrift(param, param_1, _813);
    float3 param_3 = ray;
    float4 param_4 = _813.billowView[1];
    float3 param_5 = beforeDrift(param_3, param_4, _813);
    return (billowOld.sample(billowOldSmplr, domePlace(param_2), level(0.0)) * _813.billowView[0].w) + (billowNew.sample(billowNewSmplr, domePlace(param_5), level(0.0)) * _813.billowView[1].w);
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
float3 skyBehind(thread const float3& ray, thread float4& cloud, constant Frame& _813, thread float3& sunLight, thread float3& airLight, thread float3& zenithLight)
{
    float3 param = ray;
    float3 air = airColor(param, _813, sunLight, airLight);
    float day = daylight(_813);
    float toward = fast::max(dot(ray, _813.skySun.xyz), 0.0);
    float lunar = fast::max(-dot(ray, _813.skySun.xyz), 0.0);
    float3 sky = mix(air, zenithLight, float3(1.0 - exp((-4.0) * ray.y)));
    sky += (((float3(0.550000011920928955078125, 0.1599999964237213134765625, 0.02999999932944774627685546875) * dusk(_813)) * powr(toward, 3.0)) * exp((-4.5) * ray.y));
    if (day < 0.5)
    {
        float3 param_1 = ray;
        sky += float3((((1.0 - (2.0 * day)) * 0.699999988079071044921875) * stars(param_1)) * smoothstep(0.0599999986588954925537109375, 0.37999999523162841796875, ray.y));
    }
    sky += ((sunLight * day) * ((0.0500000007450580596923828125 * powr(toward, 24.0)) + (0.4199999868869781494140625 * powr(toward, 420.0))));
    sky += (((sunLight * day) * 14.0) * smoothstep(0.999859988689422607421875, 0.999949991703033447265625, toward));
    sky += (float3(0.62000000476837158203125, 0.7200000286102294921875, 0.86000001430511474609375) * ((0.0500000007450580596923828125 * powr(lunar, 90.0)) + smoothstep(0.99971997737884521484375, 0.9998400211334228515625, lunar)));
    cloud *= smoothstep(0.004999999888241291046142578125, 0.10999999940395355224609375, ray.y);
    sky = (sky * (1.0 - cloud.w)) + cloud.xyz;
    return mix(sky, air, float3(fast::max(_813.weather.z * 0.85000002384185791015625, exp((-32.0) * ray.y))));
}

static inline __attribute__((always_inline))
float2 cloudsAlong(thread const float3& ray, thread const float2& from, constant Frame& _813)
{
    float2 param = from;
    float param_1 = _813.time;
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
    float _1468 = cloudBody(param, param_1, noiseMap, noiseMapSmplr);
    float2 drift = param_1;
    float body = _1468;
    return body + (0.100000001490116119384765625 * noiseMap.sample(noiseMapSmplr, ((drift * 0.38999998569488525390625) + float2(0.62999999523162841796875))).w);
}

static inline __attribute__((always_inline))
float cloudEdge(constant Frame& _813)
{
    return mix(0.555000007152557373046875, 0.300000011920928955078125, _813.weather.x);
}

static inline __attribute__((always_inline))
float closedSky(constant Frame& _813)
{
    return smoothstep(0.550000011920928955078125, 1.0, _813.weather.x);
}

static inline __attribute__((always_inline))
float3 overcastLight(thread const float& density, constant Frame& _813, thread float3& airLight)
{
    return (airLight * (0.800000011920928955078125 + (1.0499999523162841796875 * (density - 0.449999988079071044921875)))) * (1.0 - (0.180000007152557373046875 * _813.weather.y));
}

static inline __attribute__((always_inline))
float4 cloudColor(thread const float3& ray, thread const float& toward, constant Frame& _813, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float3 param = ray;
    float2 param_1 = float2(_813.eye[0], _813.eye[2]);
    float2 p = cloudsAlong(param, param_1, _813);
    float2 param_2 = p;
    float density = cloudAt(param_2, noiseMap, noiseMapSmplr);
    float threshold = cloudEdge(_813);
    float cover = smoothstep(threshold - 0.00999999977648258209228515625, threshold + 0.12999999523162841796875, density);
    cover = mix(cover, 1.0, closedSky(_813));
    float2 lit = fast::normalize(_813.skySun.xz + float2(9.9999997473787516355514526367188e-05)) * 0.3400000035762786865234375;
    float2 param_3 = p + lit;
    float shade = 1.0 - exp((-1.5) * fast::max(((cloudAt(param_3, noiseMap, noiseMapSmplr) - threshold) * 5.19999980926513671875) + (0.449999988079071044921875 * cover), 0.0));
    float rim = powr(toward, 9.0) * (1.0 - cover);
    float3 body = (domeLight * mix(1.0499999523162841796875, 0.519999980926513671875, shade)) + (airLight * 0.300000011920928955078125);
    float3 direct = sunLight * ((0.4000000059604644775390625 * (1.0 - (0.819999992847442626953125 * shade))) + (1.10000002384185791015625 * rim));
    body = (body + direct) * mix(0.550000011920928955078125, 1.0, daylight(_813));
    float param_4 = density;
    return float4(mix(body, overcastLight(param_4, _813, airLight), float3(closedSky(_813))), cover);
}

static inline __attribute__((always_inline))
float3 skyColor(thread const float3& ray, constant Frame& _813, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& zenithLight, texture2d<float> noiseMap, sampler noiseMapSmplr, texture2d<float> billowOld, sampler billowOldSmplr, texture2d<float> billowNew, sampler billowNewSmplr)
{
    if (ray.y <= 0.0)
    {
        float3 param = ray;
        return airColor(param, _813, sunLight, airLight);
    }
    if ((_813.billowView[0].w + _813.billowView[1].w) > 0.0)
    {
        float3 param_1 = ray;
        float3 param_2 = ray;
        float4 param_3 = billows(param_1, _813, billowOld, billowOldSmplr, billowNew, billowNewSmplr);
        float3 _5034 = skyBehind(param_2, param_3, _813, sunLight, airLight, zenithLight);
        return _5034;
    }
    float3 param_4 = ray;
    float param_5 = fast::max(dot(ray, _813.skySun.xyz), 0.0);
    float4 cloud = cloudColor(param_4, param_5, _813, sunLight, domeLight, airLight, noiseMap, noiseMapSmplr);
    float3 param_6 = ray;
    float4 param_7 = float4(cloud.xyz * cloud.w, cloud.w);
    float3 _5061 = skyBehind(param_6, param_7, _813, sunLight, airLight, zenithLight);
    return _5061;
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
    float _1069;
    if (abs(span) < 0.00200000009499490261077880859375)
    {
        _1069 = cover;
    }
    else
    {
        _1069 = fast::clamp((light.z - light.x) / span, 0.0, 1.0);
    }
    return _1069;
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
float4 developed(thread const float3& shown, thread float& cover, thread const float3& air, constant Frame& _813)
{
    if (_813.linearTarget == 0.0)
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
float4 rainColor(constant Frame& _813, thread float3& offset, thread float3& domeLight, thread float3& airLight, thread float2& secondary, thread float2& uv)
{
    float dist = length(offset);
    float fade = smoothstep(0.800000011920928955078125, 2.400000095367431640625, dist) * (1.0 - smoothstep(7.0, 14.0, dist));
    float density = smoothstep(secondary.y * 0.7400000095367431640625, (secondary.y * 0.7400000095367431640625) + 0.2599999904632568359375, _813.weather.y);
    float alpha = (((1.0 - (uv.y * 0.839999973773956298828125)) * fade) * density) * (0.180000007152557373046875 + (secondary.x * 0.23999999463558197021484375));
    float3 param = (domeLight * 1.5) + float3(0.0199999995529651641845703125);
    float3 param_1 = display(param);
    float param_2 = alpha;
    float3 param_3 = airLight;
    float4 _10127 = developed(param_1, param_2, param_3, _813);
    return _10127;
}

static inline __attribute__((always_inline))
float4 sprayColor(constant Frame& _813, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& position, thread float2& uv, thread float4& tint)
{
    float away = length((uv - float2(0.0, 0.36000001430511474609375)) * float2(1.0, 1.35000002384185791015625));
    float puff = 1.0 - smoothstep(0.0199999995529651641845703125, 0.4199999868869781494140625, away);
    float3 light = (domeLight * 1.0499999523162841796875) + (sunLight * 0.20000000298023223876953125);
    float param = length(offset);
    float haze = hazeAt(param, _813, position).y;
    float3 param_1 = mix(light, airLight, float3(haze));
    float3 param_2 = display(param_1);
    float param_3 = tint.w * puff;
    float3 param_4 = airLight;
    float4 _10336 = developed(param_2, param_3, param_4, _813);
    return _10336;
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
float4 collected(thread const float3& light, thread const float3& soft, constant Frame& _813)
{
    float3 param = soft;
    float3 param_1 = light;
    float share = fast::clamp(luma(param) / fast::max(luma(param_1), 9.9999997473787516355514526367188e-05), 0.0, 1.0);
    float3 param_2 = light;
    return float4(exposed(param_2, _813), (_813.linearTarget > 0.0) ? share : 1.0);
}

static inline __attribute__((always_inline))
float2 seaState(constant Frame& _813)
{
    float swell = ((0.3300000131130218505859375 + (0.20000000298023223876953125 * _813.weather.x)) + (0.319999992847442626953125 * _813.weather.y)) + (0.1500000059604644775390625 * _813.weather.w);
    float wind = (0.12999999523162841796875 + ((0.3400000035762786865234375 * _813.weather.x) * (1.0 - (0.64999997615814208984375 * _813.weather.z)))) + (0.63999998569488525390625 * _813.weather.y);
    return fast::clamp(float2(swell, wind), float2(0.0), float2(1.0));
}

static inline __attribute__((always_inline))
float openShare(thread const float& offshore)
{
    return mix(0.100000001490116119384765625, 1.0, smoothstep(35.0, 170.0, offshore)) * smoothstep(1.0, 26.0, offshore);
}

static inline __attribute__((always_inline))
float3 openWaves(thread const float2& p, thread const float2& state, thread const float& pixel, constant Frame& _813)
{
    float3 sum = float3(0.0);
    for (int i = 0; i < 5; i++)
    {
        float4 wave = _9290[i];
        float height = dot(_9303[i], state) * (1.0 - smoothstep(0.699999988079071044921875, 2.2000000476837158203125, wave.z * pixel));
        float phase = (wave.z * dot(wave.xy, p)) - (wave.w * _813.time);
        float peak = (0.89999997615814208984375 * height) * wave.z;
        sum.x += (height * (cos(phase) + (peak * cos(2.0 * phase))));
        float3 _9369 = sum;
        float2 _9371 = _9369.yz - (wave.xy * ((height * wave.z) * (sin(phase) + ((2.0 * peak) * sin(2.0 * phase)))));
        sum.y = _9371.x;
        sum.z = _9371.y;
    }
    return sum;
}

static inline __attribute__((always_inline))
float surfPower(thread const float& swell, thread const float& exposure)
{
    return mix(0.0199999995529651641845703125, 1.2999999523162841796875, swell) * exposure;
}

static inline __attribute__((always_inline))
float surfCycle(thread const float2& p, thread const float& offshore, constant Frame& _813)
{
    float bend = (0.300000011920928955078125 * sin((0.01750000007450580596923828125 * p.x) + (1.2999999523162841796875 * sin(0.01200000010430812835693359375 * p.y)))) + (0.23999999463558197021484375 * sin((0.0243999995291233062744140625 * p.y) - (0.010300000198185443878173828125 * p.x)));
    return ((_813.time / 7.400000095367431640625) + ((2.4100000858306884765625 * (sqrt(offshore + 2.0) - 1.414000034332275390625)) / 7.400000095367431640625)) + bend;
}

static inline __attribute__((always_inline))
float surfStrength(thread const float& number)
{
    return 0.63999998569488525390625 + ((0.36000001430511474609375 * sin(2.400000095367431640625 * number)) * sin((0.769999980926513671875 * number) + 1.0));
}

static inline __attribute__((always_inline))
Surf shoreWave(thread const float2& p, thread const float& offshore, thread const float& power, constant Frame& _813)
{
    float2 param = p;
    float param_1 = offshore;
    float cycle = surfCycle(param, param_1, _813);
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
    float _9528;
    if (phase < front)
    {
        _9528 = phase / front;
    }
    else
    {
        _9528 = (1.0 - phase) / (1.0 - front);
    }
    float u = _9528;
    float rise = (u * u) * (3.0 - (2.0 * u));
    float steep = (6.0 * u) * (1.0 - u);
    float _9558;
    if (phase < front)
    {
        _9558 = 1.0 / front;
    }
    else
    {
        _9558 = (-1.0) / (1.0 - front);
    }
    steep *= _9558;
    float slope = (((((-2.0) * height) * rise) * steep) * 1.20500004291534423828125) / (7.400000095367431640625 * sqrt(offshore + 2.0));
    return Surf{ ((height * rise) * rise) - (0.300000011920928955078125 * mean), slope, smoothstep(0.800000011920928955078125, 1.25, wanted / limit), phase, front };
}

static inline __attribute__((always_inline))
float2 waves(constant Frame& _813, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float param = 0.0309999994933605194091796875;
    float2 slow = noiseMap.sample(noiseMapSmplr, (ground(param, _813, offset) + (float2(0.0041999998502433300018310546875, 0.002700000070035457611083984375) * _813.time))).xw - float2(0.5);
    float param_1 = 0.1270000040531158447265625;
    float2 quick = noiseMap.sample(noiseMapSmplr, (ground(param_1, _813, offset) + (float2(-0.010999999940395355224609375, 0.008299999870359897613525390625) * _813.time))).wx - float2(0.5);
    float param_2 = 0.430000007152557373046875;
    float2 small = noiseMap.sample(noiseMapSmplr, (ground(param_2, _813, offset) + (float2(0.0309999994933605194091796875, -0.02199999988079071044921875) * _813.time))).xw - float2(0.5);
    return ((slow * 0.4199999868869781494140625) + (quick * 0.439999997615814208984375)) + (small * 0.300000011920928955078125);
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
    float2 _1579 = renderUV(param);
    q.x = _1579.x;
    q.y = _1579.y;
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
        float4 _1710 = float4(x.x, y[j], layer, q.z);
        float4 _1722 = float4(x.y, y[j], layer, q.z);
        float4 _1734 = float4(x.z, y[j], layer, q.z);
        float3 row = float3(spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _1710.xy, uint(rint(_1710.z)), _1710.w), spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _1722.xy, uint(rint(_1722.z)), _1722.w), spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _1734.xy, uint(rint(_1734.z)), _1734.w));
        sum += (wy[j] * dot(row, wx));
    }
    return sum / 144.0;
}

static inline __attribute__((always_inline))
float cloudLight(constant Frame& _813, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position)
{
    float open = 1.0 - smoothstep(0.550000011920928955078125, 1.0, _813.weather.x);
    bool _1528 = (_813.cloudShade * open) <= 0.0;
    bool _1537;
    if (!_1528)
    {
        _1537 = _813.sun[1u] <= 0.0199999995529651641845703125;
    }
    else
    {
        _1537 = _1528;
    }
    if (_1537)
    {
        return 1.0;
    }
    float edge = cloudEdge(_813);
    float3 param = float3(_813.sun);
    float2 param_1 = position.xz;
    float2 param_2 = cloudsAlong(param, param_1, _813);
    float cover = smoothstep(edge - 0.0599999986588954925537109375, edge + 0.070000000298023223876953125, cloudAt(param_2, noiseMap, noiseMapSmplr));
    return 1.0 - (((_813.cloudShade * open) * smoothstep(0.0199999995529651641845703125, 0.1500000059604644775390625, _813.sun[1u])) * cover);
}

static inline __attribute__((always_inline))
float sunlight(thread const float3& n, constant Frame& _813, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, texture2d_array<float> shadowMap, sampler shadowMapSmplr)
{
    float light = 0.0;
    float open = 1.0;
    for (int i = 0; (i < 3) && (open > 0.0040000001899898052215576171875); i++)
    {
        float4 scale = _813.cascade[i];
        if (scale.w == 0.0)
        {
            continue;
        }
        float3 q = (_813.shadowMatrix[i] * float4(offset + ((n * scale.x) * 1.5), 1.0)).xyz;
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
        float _1840 = tent(param, param_1, param_2, shadowMap, shadowMapSmplr);
        light += (share * _1840);
        open -= share;
    }
    return (light + open) * cloudLight(_813, noiseMap, noiseMapSmplr, position);
}

static inline __attribute__((always_inline))
float2 along(thread const Face& face, thread const float3& p)
{
    return float2(dot(p, face.side), dot(p, face.up));
}

static inline __attribute__((always_inline))
float4 noiseOn(thread const Face& face, thread const float& scale, constant Frame& _813, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    Face param = face;
    float param_1 = scale;
    float2 uv = pattern(param, param_1, _813, offset);
    Face param_2 = face;
    float3 param_3 = stepX;
    Face param_4 = face;
    float3 param_5 = stepY;
    return noiseMap.sample(noiseMapSmplr, uv, gradient2d(along(param_2, param_3) * scale, along(param_4, param_5) * scale));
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
Grain material(thread const int& layer, thread const Face& face, thread const float2& shift, constant Frame& _813, thread float3& offset, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr)
{
    float scale = _2067[layer];
    Face param = face;
    float param_1 = scale;
    float3 at = float3(pattern(param, param_1, _813, offset) + shift, float(layer));
    Face param_2 = face;
    float3 param_3 = stepX;
    float2 dx = along(param_2, param_3) * (1.39999997615814208984375 * scale);
    Face param_4 = face;
    float3 param_5 = stepY;
    float2 dy = along(param_4, param_5) * (1.39999997615814208984375 * scale);
    float4 texel = materialMap.sample(materialMapSmplr, at.xy, uint(rint(at.z)), gradient2d(dx, dy));
    float4 relief = reliefMap.sample(reliefMapSmplr, at.xy, uint(rint(at.z)), gradient2d(dx, dy));
    float3 _2126 = float3(0.5, 0.5, float(layer));
    float3 mean = materialMap.sample(materialMapSmplr, _2126.xy, uint(rint(_2126.z)), level(16.0)).xyz;
    return Grain{ sqrt(texel.xyz / fast::max(mean, float3(0.00999999977648258209228515625))), (relief.xy * 2.0) - float2(1.0039999485015869140625), texel.w, 1.0 - relief.z, relief.w };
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
void openGround(thread const float& dist, thread float3& color, thread Finish& finish, constant Frame& _813, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr)
{
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = 0.00669999979436397552490234375;
    float4 broad = noiseOn(param, param_1, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_2 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_3 = 0.041000001132488250732421875;
    float4 patches = noiseOn(param_2, param_3, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    float green = smoothstep(0.00999999977648258209228515625, 0.0900000035762786865234375, color.y - fast::max(color.x, color.z));
    float steep = 1.0 - smoothstep(0.660000026226043701171875, 0.86000001430511474609375, finish.normal.y);
    float3 param_4 = color;
    float param_5 = steep;
    float param_6 = patches.w - 0.5;
    int layer = groundLayer(param_4, param_5, param_6);
    float dry = smoothstep(0.4199999868869781494140625, 0.660000026226043701171875, (0.550000011920928955078125 * broad.x) + (0.449999988079071044921875 * patches.x));
    bool _3689 = color.x > color.y;
    bool _3695;
    if (_3689)
    {
        _3695 = color.z < 0.449999988079071044921875;
    }
    else
    {
        _3695 = _3689;
    }
    if (_3695)
    {
        float row = dot(offset.xz, float2(3.4300000667572021484375, -0.64999997615814208984375)) + mod(dot(float2(_813.origin[0], _813.origin[2]), float2(3.4300000667572021484375, -0.64999997615814208984375)), 6.283185482025146484375);
        float fade = 1.0 - smoothstep(40.0, 115.0, dist);
        color *= (1.0 + ((0.12999999523162841796875 * sin(row)) * fade));
        finish.normal = fast::normalize(finish.normal + ((float3(0.17000000178813934326171875, 0.0, -0.02999999932944774627685546875) * cos(row)) * fade));
    }
    color *= mix(float3(1.0), mix(float3(0.930000007152557373046875, 0.930000007152557373046875, 0.89999997615814208984375), float3(1.10000002384185791015625, 1.019999980926513671875, 0.86000001430511474609375), float3(dry)), float3(green));
    color *= ((1.0 + (0.2599999904632568359375 * (broad.w - 0.5))) + (0.20000000298023223876953125 * (patches.w - 0.5)));
    int param_7 = layer;
    Face param_8 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float2 param_9 = float2(0.0);
    Grain param_10 = material(param_7, param_8, param_9, _813, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
    Face param_11 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float3 param_12 = color;
    Finish param_13 = finish;
    apply(param_10, param_11, param_12, param_13);
    color = param_12;
    finish = param_13;
    finish.gloss *= (1.0 - green);
}

static inline __attribute__((always_inline))
float3 ambientLight(thread const float3& n, thread const float& open, constant Frame& _813, thread float3& sunLight, thread float3& domeLight, thread float3& airLight)
{
    float3 ground_1 = float3(0.23000000417232513427734375, 0.20000000298023223876953125, 0.1599999964237213134765625) * (domeLight + ((sunLight * 0.550000011920928955078125) * fast::max(_813.sun[1u], 0.0)));
    float3 outside = mix(ground_1, domeLight, float3(0.5 + (0.5 * n.y)));
    float2 side = fast::normalize(float2(_813.sun[0], _813.sun[2]) + float2(9.9999997473787516355514526367188e-05));
    outside += (((sunLight * 0.0599999986588954925537109375) + (airLight * 0.07999999821186065673828125)) * fast::max(dot(n.xz, side), 0.0));
    float3 indoor = ((domeLight * 0.4600000083446502685546875) + (sunLight * 0.0949999988079071044921875)) * (0.86000001430511474609375 + (0.14000000059604644775390625 * n.y));
    return mix(indoor, outside, float3(open));
}

static inline __attribute__((always_inline))
float3 linear(thread const float3& color)
{
    return color * ((color * ((color * 0.305306017398834228515625) + float3(0.6821711063385009765625))) + float3(0.01252287812530994415283203125));
}

static inline __attribute__((always_inline))
float3 seaBed(thread const float& dist, thread const float& depth, thread const float& visible, constant Frame& _813, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr)
{
    float3 sand = float3(0.834999978542327880859375, 0.7730000019073486328125, 0.596000015735626220703125);
    float3 up = float3(0.0, 1.0, 0.0);
    Finish finish = Finish{ up, 0.0, 1.0 };
    float param = dist;
    float3 param_1 = sand;
    Finish param_2 = finish;
    openGround(param, param_1, param_2, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
    sand = param_1;
    finish = param_2;
    float2 drift = float2(0.0130000002682209014892578125, 0.0089999996125698089599609375) * _813.time;
    float param_3 = 0.10999999940395355224609375;
    float param_4 = 0.12999999523162841796875;
    float net = abs((noiseMap.sample(noiseMapSmplr, (ground(param_3, _813, offset) + drift)).x + noiseMap.sample(noiseMapSmplr, (ground(param_4, _813, offset) - drift)).x) - 1.0);
    float caustic = (exp2((-22.0) * net) * smoothstep(0.07999999821186065673828125, 0.5, depth)) * exp2((-0.60000002384185791015625) * depth);
    float3 param_5 = up;
    float param_6 = 1.0;
    float3 light = ambientLight(param_5, param_6, _813, sunLight, domeLight, airLight) + (((sunLight * visible) * fast::max(_813.sun[1u], 0.0)) * (0.920000016689300537109375 + (1.10000002384185791015625 * caustic)));
    float3 param_7 = fast::max(sand, float3(0.0));
    return (linear(param_7) * 0.4199999868869781494140625) * light;
}

static inline __attribute__((always_inline))
float3 opposite(thread const float3& sky, thread const float3& ray, thread const float& town, thread float3& sunLight, thread float3& domeLight)
{
    float3 walls = (domeLight * 0.300000011920928955078125) + (sunLight * 0.100000001490116119384765625);
    return mix(sky, walls, float3(town * (1.0 - smoothstep(0.0199999995529651641845703125, 0.20000000298023223876953125, ray.y))));
}

static inline __attribute__((always_inline))
float3 skyMirror(thread const float3& ray, thread const float& town, constant Frame& _813, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& zenithLight)
{
    float3 param = ray;
    float3 param_1 = mix(airColor(param, _813, sunLight, airLight), zenithLight, float3(1.0 - exp((-4.0) * fast::max(ray.y, 0.0))));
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
    float2 _5074 = renderUV(param);
    return echoMap.read(uint2(clamp(int2(_5074 * float2(size)), int2(0), size - int2(1))), 0).w;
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
        bool _5207 = behind > (0.0199999995529651641845703125 + (0.004999999888241291046142578125 * point.z));
        bool _5219;
        if (_5207)
        {
            _5219 = behind < (0.300000011920928955078125 + (1.5 * abs(point.z - last)));
        }
        else
        {
            _5219 = _5207;
        }
        if (_5219)
        {
            float3 param_4 = start;
            float3 param_5 = end;
            float param_6 = before;
            float param_7 = share;
            float _5231 = meeting(param_4, param_5, param_6, param_7, echoMap, echoMapSmplr);
            float met = _5231;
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
float4 echo(thread const float3& ray, thread const float& roughness, constant Frame& _813, thread float3& offset, texture2d<float> echoMap, sampler echoMapSmplr)
{
    float ahead = smoothstep(-0.25, 0.100000001490116119384765625, dot(ray, fast::normalize(offset)));
    if ((_813.mirrors == 0.0) || (ahead == 0.0))
    {
        return float4(0.0);
    }
    float4 from = _813.previousView * float4(offset, 1.0);
    float4 along_1 = _813.previousView * float4(ray, 0.0);
    if (from.w < 0.100000001490116119384765625)
    {
        return float4(0.0);
    }
    float _5293;
    if (along_1.w < 0.0)
    {
        _5293 = fast::min(700.0, ((-0.800000011920928955078125) * from.w) / along_1.w);
    }
    else
    {
        _5293 = 700.0;
    }
    float4 to = from + (along_1 * _5293);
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
        bool _5390 = inside < 1.0;
        bool _5397;
        if (!_5390)
        {
            _5397 = along_1.w <= 0.0;
        }
        else
        {
            _5397 = _5390;
        }
        if (_5397)
        {
            return float4(0.0);
        }
        uv = ((along_1.xy * 0.5) / float2(along_1.w)) + float2(0.5);
        bool _5416 = any(abs(uv - float2(0.5)) > float2(0.5));
        bool _5425;
        if (!_5416)
        {
            float2 param_5 = uv;
            _5425 = distanceSeen(param_5, echoMap, echoMapSmplr) < 350.0;
        }
        else
        {
            _5425 = _5416;
        }
        if (_5425)
        {
            return float4(0.0);
        }
    }
    float2 size = float2(int2(echoMap.get_width(), echoMap.get_height()));
    float2 border = smoothstep(float2(0.0), float2(0.119999997317790985107421875), float2(0.5) - abs(uv - float2(0.5)));
    float spread = roughness * length(((uv - (start.xy * 0.5)) - float2(0.5)) * size);
    float2 param_6 = uv;
    float2 _5461 = renderUV(param_6);
    float3 light = echoMap.sample(echoMapSmplr, _5461, level(log2(1.0 + spread))).xyz;
    return float4(light, (ahead * border.x) * border.y);
}

static inline __attribute__((always_inline))
float3 withEcho(thread const float3& image, thread const float3& ray, thread const float& roughness, constant Frame& _813, thread float3& offset, texture2d<float> echoMap, sampler echoMapSmplr)
{
    float3 param = ray;
    float param_1 = roughness;
    float4 found = echo(param, param_1, _813, offset, echoMap, echoMapSmplr);
    return mix(image, found.xyz, float3(found.w));
}

static inline __attribute__((always_inline))
float3 reflectionAt(thread const float2& uv, texture2d<float> reflectionMap, sampler reflectionMapSmplr)
{
    float2 param = uv;
    float2 _5605 = renderUV(param);
    return reflectionMap.sample(reflectionMapSmplr, _5605).xyz;
}

static inline __attribute__((always_inline))
float3 storedLight(thread const float3& color, thread const bool& light)
{
    float3 _5582;
    if (light)
    {
        _5582 = color;
    }
    else
    {
        _5582 = (-log(float3(1.0) - fast::min(color * color, float3(0.9900000095367431640625)))) / float3(1.08000004291534423828125);
    }
    return _5582;
}

static inline __attribute__((always_inline))
float3 mirror(thread const float3& ray, thread const float2& shift, thread const float& blur, thread const float& dist, constant Frame& _813, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& zenithLight, thread float3& position, texture2d<float> echoMap, sampler echoMapSmplr, texture2d<float> reflectionMap, sampler reflectionMapSmplr)
{
    float3 param = ray;
    float param_1 = (_813.reflectionPlane.y > 0.0) ? 0.0 : 0.60000002384185791015625;
    float3 sky = skyMirror(param, param_1, _813, sunLight, domeLight, airLight, zenithLight);
    if (_813.reflectionPlane.y <= 0.0)
    {
        float3 param_2 = sky;
        float3 param_3 = ray;
        float param_4 = 0.0199999995529651641845703125;
        return withEcho(param_2, param_3, param_4, _813, offset, echoMap, echoMapSmplr);
    }
    float level0 = 1.0 - smoothstep(0.0599999986588954925537109375, 0.300000011920928955078125, abs(position.y - _813.reflectionPlane.x));
    float range = 1.0 - smoothstep(45.0, 80.0, dist);
    if ((level0 * range) <= 0.0)
    {
        float3 param_5 = sky;
        float3 param_6 = ray;
        float param_7 = 0.0199999995529651641845703125;
        return withEcho(param_5, param_6, param_7, _813, offset, echoMap, echoMapSmplr);
    }
    float3 screen = (_813.viewProjection * float4(offset, 1.0)).xyw;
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
    bool param_14 = _813.reflectionPlane.y > 1.5;
    return mix(sky, storedLight(param_13, param_14), float3(level0 * range));
}

static inline __attribute__((always_inline))
float wetFresnel(thread const float& facing)
{
    return 0.0500000007450580596923828125 + (0.949999988079071044921875 * powr(1.0 - fast::clamp(facing, 0.0, 1.0), 3.599999904632568359375));
}

static inline __attribute__((always_inline))
float fresnel(thread const float& facing)
{
    float edge = 1.0 - fast::clamp(facing, 0.0, 1.0);
    float squared = edge * edge;
    return 0.0199999995529651641845703125 + (((0.980000019073486328125 * squared) * squared) * edge);
}

static inline __attribute__((always_inline))
float surfApron(thread const float2& p, constant Frame& _813)
{
    float2 param = p;
    float param_1 = 0.0;
    return 0.100000001490116119384765625 + (0.5 * exp2((-3.0) * fract(surfCycle(param, param_1, _813))));
}

static inline __attribute__((always_inline))
float2 foamDrift(constant Frame& _813)
{
    return float2(sin(0.310000002384185791015625 * _813.time), cos(0.23000000417232513427734375 * _813.time)) * 0.02999999932944774627685546875;
}

static inline __attribute__((always_inline))
float lace(thread const float& cover, thread const float2& drift, constant Frame& _813, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float param = 0.17000000178813934326171875;
    float broad = abs((2.0 * noiseMap.sample(noiseMapSmplr, (ground(param, _813, offset) + drift)).x) - 1.0);
    float param_1 = 0.2899999916553497314453125;
    float fine = abs((2.0 * noiseMap.sample(noiseMapSmplr, (ground(param_1, _813, offset) - (drift * 0.699999988079071044921875))).w) - 1.0);
    float web = (0.550000011920928955078125 * broad) + (0.449999988079071044921875 * fine);
    return smoothstep(0.0, 0.25, cover) * (1.0 - smoothstep(0.4199999868869781494140625 * cover, (0.4199999868869781494140625 * cover) + 0.12999999523162841796875, web));
}

static inline __attribute__((always_inline))
float seaFoam(thread const Surf& surf, thread const float3& open, thread const float2& state, thread const float& offshore, thread const float& exposure, constant Frame& _813, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, thread float3& stepX, thread float3& stepY)
{
    float since = surf.phase - surf.front;
    float _12110;
    if (since < 0.0)
    {
        _12110 = smoothstep(0.300000011920928955078125, 0.75, surf.phase / surf.front);
    }
    else
    {
        _12110 = (0.62000000476837158203125 * exp2((-22.0) * since)) + (0.37999999523162841796875 * exp2((-3.0) * since));
    }
    float roller = _12110;
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = 0.046999998390674591064453125;
    float ragged = 0.699999988079071044921875 + (0.89999997615814208984375 * (noiseOn(param, param_1, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY).w - 0.3499999940395355224609375));
    float trail = (((0.949999988079071044921875 * surf.broken) * roller) * ragged) * smoothstep(0.0, 5.0, offshore);
    Face param_2 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_3 = 0.05200000107288360595703125;
    Face param_4 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_5 = 0.007100000046193599700927734375;
    float patches = (noiseOn(param_2, param_3, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY).w - 0.5) + (0.800000011920928955078125 * (noiseOn(param_4, param_5, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY).x - 0.5));
    float cap = (smoothstep(0.62000000476837158203125, 1.5499999523162841796875, open.x + (2.2000000476837158203125 * patches)) * smoothstep(0.3499999940395355224609375, 0.89999997615814208984375, state.y)) * exposure;
    float2 param_6 = position.xz;
    float apron = surfApron(param_6, _813) * exp2((-0.2199999988079071044921875) * offshore);
    float param_7 = fast::clamp(fast::max(trail, fast::max(0.62000000476837158203125 * cap, apron)), 0.0, 1.0);
    float2 param_8 = foamDrift(_813);
    return lace(param_7, param_8, _813, offset, noiseMap, noiseMapSmplr) * smoothstep(0.0500000007450580596923828125, 0.25, exposure);
}

static inline __attribute__((always_inline))
float3 spume(thread const float& cover, constant Frame& _813, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float param = 0.20999999344348907470703125;
    float param_1 = 0.5299999713897705078125;
    float piles = (0.60000002384185791015625 * noiseMap.sample(noiseMapSmplr, (ground(param, _813, offset) + foamDrift(_813))).w) + (0.4000000059604644775390625 * noiseMap.sample(noiseMapSmplr, ground(param_1, _813, offset)).x);
    return (float3(0.800000011920928955078125, 0.829999983310699462890625, 0.829999983310699462890625) * mix(0.7200000286102294921875, 1.0, smoothstep(0.300000011920928955078125, 0.62000000476837158203125, piles))) * mix(0.86000001430511474609375, 1.0, cover);
}

static inline __attribute__((always_inline))
float highlight(thread const float3& n, thread const float3& v, thread const float3& l, thread const float& gloss)
{
    float sharp = exp2(2.0 + (9.0 * gloss));
    return (powr(fast::max(dot(n, fast::normalize(v + l)), 0.0), sharp) * (sharp + 8.0)) * 0.0397999994456768035888671875;
}

static inline __attribute__((always_inline))
uint4 lampCell(thread const int3& cell, thread const int& level0, const device Cells& _10773)
{
    return _10773.lampCells[cell.x + (64 * (cell.z + (64 * (cell.y + (16 * level0)))))];
}

static inline __attribute__((always_inline))
uint4 lampsNearby(thread float3& position, const device Cells& _10773, const device Lamps& _10801)
{
    if (((device float*)&_10801.lampGrid[0])[3u] == 0.0)
    {
        return uint4(4294967295u);
    }
    for (int i = 0; i < 2; i++)
    {
        int3 cell = int3(floor((position - _10801.lampGrid[i].xyz) / float3(((device float*)&_10801.lampGrid[i])[3u])));
        bool _10835 = all(cell >= int3(0));
        bool _10842;
        if (_10835)
        {
            _10842 = all(cell < int3(64, 16, 64));
        }
        else
        {
            _10842 = _10835;
        }
        if (_10842)
        {
            int3 param = cell;
            int param_1 = i;
            return lampCell(param, param_1, _10773);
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
float lampOpen(thread const int& i, thread const float3& n, thread float3& position, const device Lamps& _10801, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float3 ray = position - float3(_10801.lamp[i].position);
    float3 size = abs(ray);
    ray += (n * (0.02999999932944774627685546875 + (0.0199999995529651641845703125 * fast::max(size.x, fast::max(size.y, size.z)))));
    size = abs(ray);
    float3 q = float3(ray.xy, ray.z);
    float face = 4.0;
    bool _10908 = size.x > size.y;
    bool _10916;
    if (_10908)
    {
        _10916 = size.x > size.z;
    }
    else
    {
        _10916 = _10908;
    }
    if (_10916)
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
    float2 place = float2(mod(_10801.lamp[i].place, 12.0), floor(_10801.lamp[i].place / 12.0));
    float compare = 0.5 + ((0.5 * (32.5 - (32.0 / ((depth * 0.9900000095367431640625) - 0.0199999995529651641845703125)))) / 31.5);
    float2 param = uv;
    float2 _10999 = renderUV(param);
    float4 _11007 = float4((place + _10999) / float2(12.0), face, compare);
    return spvDepthCast(lampShadow).sample_compare(lampShadowSmplr, _11007.xy, uint(rint(_11007.z)), _11007.w);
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
float spotOpen(thread const Spot& spot, thread float3& ray, thread const float3& n, thread const float3& right, thread const float3& up, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float near = 0.300000011920928955078125;
    float depth = dot(ray, spot.axis);
    ray += (n * (0.01200000010430812835693359375 + (0.0040000001899898052215576171875 * depth)));
    depth = dot(ray, spot.axis);
    float2 at = float2(dot(ray, right), dot(ray, up)) / float2(depth * spot.slope);
    bool _11133 = depth < near;
    bool _11146;
    if (!_11133)
    {
        _11146 = fast::max(abs(at.x), abs(at.y)) > 0.99500000476837158203125;
    }
    else
    {
        _11146 = _11133;
    }
    if (_11146)
    {
        return 1.0;
    }
    float2 place = float2(mod(spot.picture, 2.0), floor(spot.picture / 2.0));
    float compare = (spot.range / (spot.range - near)) * (1.0 - (near / ((depth * 0.99800002574920654296875) - 0.00999999977648258209228515625)));
    float2 param = (at * 0.5) + float2(0.5);
    float2 _11182 = renderUV(param);
    float4 _11189 = float4((place + _11182) / float2(2.0), 6.0, compare);
    return spvDepthCast(lampShadow).sample_compare(lampShadowSmplr, _11189.xy, uint(rint(_11189.z)), _11189.w);
}

static inline __attribute__((always_inline))
float spotShare(thread const int& i, thread const float3& way, thread const float3& n, const device Lamps& _10801, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float3 ray = -way;
    float depth = dot(ray, float3(_10801.spots[i].axis));
    float aside = dot(ray.xz, _10801.spots[i].right);
    bool _11211 = depth <= 0.0199999995529651641845703125;
    bool _11227;
    if (!_11211)
    {
        _11227 = abs(aside) > ((depth * _10801.spots[i].slope) + _10801.spots[i].twin);
    }
    else
    {
        _11227 = _11211;
    }
    if (_11227)
    {
        return 0.0;
    }
    Spot spot;
    spot.axis = float3(_10801.spots[i].axis);
    spot.stop = _10801.spots[i].stop;
    spot.slope = _10801.spots[i].slope;
    spot.lift = _10801.spots[i].lift;
    spot.twin = _10801.spots[i].twin;
    spot.picture = _10801.spots[i].picture;
    spot.shade = _10801.spots[i].shade;
    spot.range = _10801.spots[i].range;
    spot.right = _10801.spots[i].right;
    float3 right = float3(spot.right.x, 0.0, spot.right.y);
    float3 up = cross(right, spot.axis);
    if (dot(ray, up) > (depth * (fast::min(spot.lift, spot.slope) + 0.0599999986588954925537109375)))
    {
        return 0.0;
    }
    float3 param = ray + (right * spot.twin);
    Spot param_1 = spot;
    float3 param_2 = right;
    float3 param_3 = up;
    float3 param_4 = ray - (right * spot.twin);
    Spot param_5 = spot;
    float3 param_6 = right;
    float3 param_7 = up;
    float light = 0.5 * (spotLobe(param, param_1, param_2, param_3) + spotLobe(param_4, param_5, param_6, param_7));
    light = fast::max(light - 0.00200000009499490261077880859375, 0.0);
    if (light == 0.0)
    {
        return 0.0;
    }
    float _11323;
    if (spot.shade > 0.0)
    {
        Spot param_8 = spot;
        float3 param_9 = ray;
        float3 param_10 = n;
        float3 param_11 = right;
        float3 param_12 = up;
        float _11336 = spotOpen(param_8, param_9, param_10, param_11, param_12, lampShadow, lampShadowSmplr);
        _11323 = _11336;
    }
    else
    {
        _11323 = 1.0;
    }
    float open = _11323;
    float walled = 1.0 - smoothstep(spot.stop + 0.300000011920928955078125, spot.stop + 0.60000002384185791015625, depth);
    return light * mix(walled, open, spot.shade);
}

static inline __attribute__((always_inline))
void lampPair(thread const int& a, thread int& b, thread const float3& n, thread LampRay& first, thread LampRay& second, thread float3& position, const device Lamps& _10801, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    bool paired = b != 255;
    if (!paired)
    {
        b = a;
    }
    float3 u = float3(_10801.lamp[a].position) - position;
    float3 w = float3(_10801.lamp[b].position) - position;
    float2 d2 = float2(dot(u, u), dot(w, w));
    float2 edge = d2 * float2(_10801.lamp[a].edge, _10801.lamp[b].edge);
    bool _11408;
    if (paired)
    {
        _11408 = edge.y < 1.0;
    }
    else
    {
        _11408 = paired;
    }
    bool2 valid = bool2(edge.x < 1.0, _11408);
    float2 shade = float2(_10801.lamp[a].shade, _10801.lamp[b].shade);
    bool _11426;
    if (valid.x)
    {
        _11426 = shade.x > 0.0;
    }
    else
    {
        _11426 = valid.x;
    }
    float _11427;
    if (_11426)
    {
        int param = a;
        float3 param_1 = n;
        _11427 = lampOpen(param, param_1, position, _10801, lampShadow, lampShadowSmplr);
    }
    else
    {
        _11427 = 1.0;
    }
    float left = _11427;
    bool _11445;
    if (valid.y)
    {
        _11445 = shade.y > 0.0;
    }
    else
    {
        _11445 = valid.y;
    }
    float _11446;
    if (_11445)
    {
        int param_2 = b;
        float3 param_3 = n;
        _11446 = lampOpen(param_2, param_3, position, _10801, lampShadow, lampShadowSmplr);
    }
    else
    {
        _11446 = 1.0;
    }
    float right = _11446;
    float2 inverseLength = rsqrt(fast::max(d2, float2(9.9999997473787516355514526367188e-05)));
    u *= inverseLength.x;
    w *= inverseLength.y;
    float2 falloff = float2(1.0) - (edge * edge);
    float2 energy = (falloff * falloff) / (float2(1.0) + (d2 * float2(_10801.lamp[a].core, _10801.lamp[b].core)));
    energy *= mix(float2(1.0), float2(left, right), shade);
    energy = select(float2(0.0), energy * 2.0, valid);
    bool _11505 = energy.x > 0.0;
    bool _11512;
    if (_11505)
    {
        _11512 = _10801.lamp[a].place < (-1.5);
    }
    else
    {
        _11512 = _11505;
    }
    if (_11512)
    {
        int param_4 = int((-1.5) - _10801.lamp[a].place);
        float3 param_5 = float3(_10801.lamp[a].position) - position;
        float3 param_6 = n;
        energy.x *= spotShare(param_4, param_5, param_6, _10801, lampShadow, lampShadowSmplr);
    }
    bool _11536 = energy.y > 0.0;
    bool _11543;
    if (_11536)
    {
        _11543 = _10801.lamp[b].place < (-1.5);
    }
    else
    {
        _11543 = _11536;
    }
    if (_11543)
    {
        int param_7 = int((-1.5) - _10801.lamp[b].place);
        float3 param_8 = float3(_10801.lamp[b].position) - position;
        float3 param_9 = n;
        energy.y *= spotShare(param_7, param_8, param_9, _10801, lampShadow, lampShadowSmplr);
    }
    first = LampRay{ u, float3(_10801.lamp[a].light) * energy.x };
    second = LampRay{ w, float3(_10801.lamp[b].light) * energy.y };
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
float3 lampLight(thread const float3& base, thread const float3& n, thread const float3& v, thread const float3& sheen, thread const float& film, thread const float& gloss, thread float3& position, const device Cells& _10773, const device Lamps& _10801, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    bool shiny = (film > 0.0) || any(sheen != float3(0.0));
    uint4 nearby = lampsNearby(position, _10773, _10801);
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
        lampPair(param_4, param_5, param_6, param_7, param_8, position, _10801, lampShadow, lampShadowSmplr);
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
float3 seaColor(thread const float3& v, thread const float& dist, constant Frame& _813, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& zenithLight, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, texture2d_array<float> shadowMap, sampler shadowMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr, thread float2& uv, texture2d<float> echoMap, sampler echoMapSmplr, texture2d<float> reflectionMap, sampler reflectionMapSmplr, thread float4& tint, const device Cells& _10773, const device Lamps& _10801, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float2 inland = (tint.xy * 2.0) - float2(1.0);
    float2 state = seaState(_813);
    float exposure = tint.z;
    float offshore = fast::max(-uv.x, 0.0);
    float depth = fast::max(position.y - uv.y, 0.0);
    float pixel = fast::max(length(stepX.xz), length(stepY.xz));
    float param = offshore;
    float share = exposure * openShare(param);
    float2 param_1 = position.xz;
    float2 param_2 = state;
    float param_3 = pixel;
    float3 open = openWaves(param_1, param_2, param_3, _813);
    float param_4 = state.x;
    float param_5 = exposure;
    float2 param_6 = position.xz;
    float param_7 = offshore;
    float param_8 = surfPower(param_4, param_5);
    Surf surf = shoreWave(param_6, param_7, param_8, _813);
    float shown = 1.0 - smoothstep(4.0, 14.0, pixel);
    float2 chop = ((waves(_813, offset, noiseMap, noiseMapSmplr) * mix(0.300000011920928955078125, 1.35000002384185791015625, state.y)) * mix(0.449999988079071044921875, 1.0, exposure)) * smoothstep(0.0, 0.60000002384185791015625, depth);
    float2 slope = ((open.yz * share) + ((inland * surf.slope) * shown)) + chop;
    float3 n = fast::normalize(float3(-slope.x, 1.0, -slope.y));
    float3 up = float3(0.0, 1.0, 0.0);
    float3 param_9 = up;
    float visible = sunlight(param_9, _813, offset, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr);
    float facing = fast::max(dot(n, v), 0.04500000178813934326171875 + (0.12999999523162841796875 * state.y));
    float3 day = domeLight + (((sunLight * 0.449999988079071044921875) * fast::max(_813.sun[1u], 0.0)) * visible);
    float3 tone = mix(float3(0.01200000010430812835693359375, 0.07500000298023223876953125, 0.0949999988079071044921875), float3(0.02999999932944774627685546875, 0.070000000298023223876953125, 0.07500000298023223876953125), float3(state.y));
    tone = mix(float3(0.039999999105930328369140625, 0.1500000059604644775390625, 0.13500000536441802978515625), tone, float3(smoothstep(4.0, 90.0, offshore)));
    float crest = fast::max((share * open.x) + surf.height, 0.0);
    tone += ((float3(0.00999999977648258209228515625, 0.085000000894069671630859375, 0.070000000298023223876953125) * crest) * (0.4000000059604644775390625 + powr(fast::max(dot(-v, float3(_813.sun)), 0.0), 3.0)));
    float3 through = exp(float3(1.14999997615814208984375, 0.4000000059604644775390625, 0.4199999868869781494140625) * ((-1.7000000476837158203125) * depth));
    float3 body = tone * day;
    if (through.y > 0.0199999995529651641845703125)
    {
        float param_10 = dist;
        float param_11 = depth;
        float param_12 = visible;
        body = mix(body, seaBed(param_10, param_11, param_12, _813, offset, sunLight, domeLight, airLight, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr), through);
    }
    float3 ray = reflect(-v, n);
    ray.y = abs(ray.y) + 0.02999999932944774627685546875;
    float3 param_13 = fast::normalize(ray);
    float2 param_14 = chop * float2(0.0900000035762786865234375, 0.1599999964237213134765625);
    float param_15 = 1.0;
    float param_16 = dist;
    float3 image = mirror(param_13, param_14, param_15, param_16, _813, offset, sunLight, domeLight, airLight, zenithLight, position, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr);
    image *= (1.0 + ((0.800000011920928955078125 * _813.weather.x) * (fast::min(ray.y, 0.800000011920928955078125) - 0.300000011920928955078125)));
    float param_17 = facing;
    float param_18 = facing;
    float3 rgb = mix(body, image, float3(mix(0.920000016689300537109375 * wetFresnel(param_17), fresnel(param_18), smoothstep(0.0, 0.25, depth))));
    Surf param_19 = surf;
    float3 param_20 = open;
    float2 param_21 = state;
    float param_22 = offshore;
    float param_23 = exposure;
    float foam = seaFoam(param_19, param_20, param_21, param_22, param_23, _813, offset, noiseMap, noiseMapSmplr, position, stepX, stepY);
    float param_24 = foam;
    float3 param_25 = up;
    float param_26 = 1.0;
    rgb = mix(rgb, spume(param_24, _813, offset, noiseMap, noiseMapSmplr) * (ambientLight(param_25, param_26, _813, sunLight, domeLight, airLight) + (((sunLight * 0.89999997615814208984375) * visible) * fast::max(dot(n, float3(_813.sun)), 0.0))), float3(0.930000007152557373046875 * foam));
    float3 param_27 = n;
    float3 param_28 = v;
    float3 param_29 = float3(_813.sun);
    float param_30 = 0.7799999713897705078125;
    rgb += ((((sunLight * highlight(param_27, param_28, param_29, param_30)) * visible) * 0.0599999986588954925537109375) * (1.0 - foam));
    if ((_813.skySun.w > 0.0) && (dist < 120.0))
    {
        float3 param_31 = float3(0.800000011920928955078125, 0.829999983310699462890625, 0.829999983310699462890625) * foam;
        float3 param_32 = n;
        float3 param_33 = v;
        float3 param_34 = float3(0.0);
        float param_35 = 1.0 - foam;
        float param_36 = 0.800000011920928955078125;
        rgb += lampLight(param_31, param_32, param_33, param_34, param_35, param_36, position, _10773, _10801, lampShadow, lampShadowSmplr);
    }
    return rgb;
}

static inline __attribute__((always_inline))
void slabs(thread float2& grid, thread const float& near, thread const float& pixel, thread float3& color, thread Finish& finish, constant Frame& _813, thread float3& offset, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr)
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
    Grain param_5 = material(param_2, param_3, param_4, _813, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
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
void repair(thread const float& near, thread float3& color, constant Frame& _813, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, thread float3& stepX, thread float3& stepY)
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
    float cut = fast::max(edge.x, edge.y) + (0.083999998867511749267578125 * (noiseOn(param_3, param_4, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY).w - 0.5));
    float pixel = 0.004999999888241291046142578125 + (0.23000000417232513427734375 * (length(stepX.xz) + length(stepY.xz)));
    float sealed = 1.0 - smoothstep(-pixel, pixel, cut);
    float seam = 1.0 - smoothstep(0.0, 0.00999999977648258209228515625 + pixel, abs(cut));
    color *= (1.0 - ((near * step(0.9179999828338623046875, choice)) * ((0.180000007152557373046875 * sealed) + (0.20999999344348907470703125 * seam))));
}

static inline __attribute__((always_inline))
void asphalt(thread const float& wheel, thread const float& near, thread float3& color, thread Finish& finish, constant Frame& _813, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr)
{
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = 0.02300000004470348358154296875;
    float4 patches = noiseOn(param, param_1, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_2 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_3 = 0.14699999988079071044921875;
    float mottling = noiseOn(param_2, param_3, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY).x - 0.5;
    color = mix(color, float3(dot(color, float3(0.333000004291534423828125))), float3(0.5)) * float3(0.959999978542327880859375, 0.949999988079071044921875, 0.930000007152557373046875);
    color *= (((1.0 + (0.3499999940395355224609375 * (patches.w - 0.5))) + ((near * 0.23999999463558197021484375) * mottling)) + (0.04500000178813934326171875 * wheel));
    float param_4 = near;
    float3 param_5 = color;
    repair(param_4, param_5, _813, offset, noiseMap, noiseMapSmplr, position, stepX, stepY);
    color = param_5;
    int param_6 = 5;
    Face param_7 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float2 param_8 = float2(0.0);
    Grain param_9 = material(param_6, param_7, param_8, _813, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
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
void landscape(thread const float& dist, thread float3& color, thread Finish& finish, thread float& paving, constant Frame& _813, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr, thread float2& secondary, thread float2& uv)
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
        bool _4067 = color.x > 0.689999997615814208984375;
        bool _4073;
        if (_4067)
        {
            _4073 = color.y > 0.62000000476837158203125;
        }
        else
        {
            _4073 = _4067;
        }
        bool _4080;
        if (_4073)
        {
            _4080 = color.z > 0.63999998569488525390625;
        }
        else
        {
            _4080 = _4073;
        }
        bool town = _4080;
        if (town)
        {
            Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
            float param_1 = 0.046999998390674591064453125;
            color *= (1.0 + (0.20000000298023223876953125 * (noiseOn(param, param_1, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY).x - 0.5)));
            float2 param_2 = position.xz * float2(1.0, 1.60000002384185791015625);
            float param_3 = near;
            float param_4 = pixel;
            float3 param_5 = color;
            Finish param_6 = finish;
            slabs(param_2, param_3, param_4, param_5, param_6, _813, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
            color = param_5;
            finish = param_6;
            paving = 1.0;
        }
        else
        {
            float param_7 = dist;
            float3 param_8 = color;
            Finish param_9 = finish;
            openGround(param_7, param_8, param_9, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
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
            Grain stones = material(param_10, param_11, param_12, _813, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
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
    asphalt(param_16, param_17, param_18, param_19, _813, offset, noiseMap, noiseMapSmplr, position, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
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
        marking *= (0.4699999988079071044921875 + (0.560000002384185791015625 * smoothstep(0.2800000011920928955078125, 0.519999980926513671875, noiseOn(param_29, param_30, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY).x)));
    }
    deck = mix(deck, float3(0.87999999523162841796875, 0.87000000476837158203125, 0.790000021457672119140625), float3(fast::min(marking, 0.939999997615814208984375)));
    color = mix(color, deck, float3(cover));
    finish = Finish{ fast::normalize(mix(finish.normal, flatFinish.normal, float3(cover))), mix(finish.gloss, flatFinish.gloss, cover), mix(finish.open, flatFinish.open, cover) };
}

static inline __attribute__((always_inline))
void distantGround(thread float3& color, thread const float3& normal, constant Frame& _813, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, thread float3& stepX, thread float3& stepY)
{
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = 0.0009399999980814754962921142578125;
    float4 broad = noiseOn(param, param_1, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_2 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_3 = 0.007100000046193599700927734375;
    float4 grain_1 = noiseOn(param_2, param_3, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_4 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_5 = 0.02500000037252902984619140625;
    float4 speckle = noiseOn(param_4, param_5, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY);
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
        bool _3952 = strip >= 1.0;
        bool _3960;
        if (_3952)
        {
            _3960 = mod(column + row, 3.0) < 1.0;
        }
        else
        {
            _3960 = _3952;
        }
        if (_3960)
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
void street(thread const float& dist, thread float3& color, thread Finish& finish, constant Frame& _813, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr)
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
        asphalt(param, param_1, param_2, param_3, _813, offset, noiseMap, noiseMapSmplr, position, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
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
    Grain param_9 = material(param_6, param_7, param_8, _813, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
    Face param_10 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float3 param_11 = color;
    Finish param_12 = finish;
    apply(param_9, param_10, param_11, param_12);
    color = param_11;
    finish = param_12;
    finish.normal = fast::normalize(finish.normal + ((float3(tone.x, 0.0, tone.y) * near) * 0.017999999225139617919921875));
    Face param_13 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_14 = 0.071000002324581146240234375;
    color *= ((0.9700000286102294921875 + (0.300000011920928955078125 * (noiseOn(param_13, param_14, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY).x - 0.5))) + ((near * 0.12999999523162841796875) * tone.x));
}

static inline __attribute__((always_inline))
Face faceOf(thread float3& n, thread const bool& bent)
{
    float3 a = abs(n);
    bool _1950 = a.y > 0.999000012874603271484375;
    bool _1966;
    if (!_1950)
    {
        bool _1965;
        if (bent)
        {
            _1965 = a.y > fast::max(a.x, a.z);
        }
        else
        {
            _1965 = bent;
        }
        _1966 = _1965;
    }
    else
    {
        _1966 = _1950;
    }
    if (_1966)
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
void coat(thread const int& layer, thread const bool& bent, thread float3& color, thread Finish& finish, constant Frame& _813, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr)
{
    float3 param = finish.normal;
    bool param_1 = bent;
    Face _2177 = faceOf(param, param_1);
    Face face = _2177;
    int param_2 = layer;
    Face param_3 = face;
    float2 param_4 = float2(0.0);
    Grain param_5 = material(param_2, param_3, param_4, _813, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
    Face param_6 = face;
    float3 param_7 = color;
    Finish param_8 = finish;
    apply(param_5, param_6, param_7, param_8);
    color = param_7;
    finish = param_8;
    Face param_9 = face;
    float param_10 = 0.0529999993741512298583984375;
    color *= (1.0 + (0.23999999463558197021484375 * (noiseOn(param_9, param_10, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY).x - 0.5)));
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
void iron(thread const bool& bent, thread const float& dist, thread float3& color, thread Finish& finish, constant Frame& _813, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, thread float2& secondary, thread float2& uv)
{
    float near = 1.0 - smoothstep(9.0, 62.0, dist);
    float3 param = finish.normal;
    bool param_1 = bent;
    Face _3308 = faceOf(param, param_1);
    Face face = _3308;
    finish.gloss = 0.319999992847442626953125;
    if (near <= 0.0)
    {
        return;
    }
    Face param_2 = face;
    float param_3 = 0.1640000045299530029296875;
    float4 group = noiseOn(param_2, param_3, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_4 = face;
    float param_5 = 1.58000004291534423828125;
    float4 chip = noiseOn(param_4, param_5, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_6 = Face{ face.side, face.up * 0.104999996721744537353515625 };
    float param_7 = 0.430000007152557373046875;
    float4 flow = noiseOn(param_6, param_7, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY);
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
void patina(thread const int& tag_1, thread const bool& bent, thread const float& dist, thread float3& color, thread Finish& finish, constant Frame& _813, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr, thread float2& secondary, thread float2& uv)
{
    float3 param = finish.normal;
    bool param_1 = bent;
    Face _2988 = faceOf(param, param_1);
    Face face = _2988;
    bool salt = tag_1 == 60;
    int _2995;
    if (salt)
    {
        _2995 = 8;
    }
    else
    {
        _2995 = tag_1 - 48;
    }
    int layer = _2995;
    int param_2 = layer;
    Face param_3 = face;
    float2 param_4 = float2(0.0);
    Grain surface = material(param_2, param_3, param_4, _813, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
    Face param_5 = face;
    float param_6 = 0.0529999993741512298583984375;
    float4 stain = noiseOn(param_5, param_6, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY);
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
    float4 fleck = noiseOn(param_11, param_12, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY);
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
    float4 streak = noiseOn(param_15, param_16, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY);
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
void paint(thread const bool& bent, thread const float& near, thread float3& color, thread Finish& finish, constant Frame& _813, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    float3 param = finish.normal;
    bool param_1 = bent;
    Face _2212 = faceOf(param, param_1);
    Face face = _2212;
    Face param_2 = face;
    float param_3 = 0.0610000006854534149169921875;
    float4 broad = noiseOn(param_2, param_3, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_4 = face;
    float param_5 = 0.5299999713897705078125;
    float4 fine = noiseOn(param_4, param_5, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    color *= ((1.0 + (0.100000001490116119384765625 * (broad.x - 0.5))) + (near * ((0.070000000298023223876953125 * (fine.w - 0.5)) + (0.0500000007450580596923828125 * (fine.y - 0.5)))));
    finish.gloss = 0.23999999463558197021484375;
}

static inline __attribute__((always_inline))
void lacquer(thread const bool& bent, thread const float& near, thread float3& color, thread Finish& finish, thread float& metal, constant Frame& _813, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    bool param = bent;
    float param_1 = near;
    float3 param_2 = color;
    Finish param_3 = finish;
    paint(param, param_1, param_2, param_3, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    color = param_2;
    finish = param_3;
    if (_813.polish == 0.0)
    {
        return;
    }
    finish.gloss = 0.89999997615814208984375;
    metal = 0.2199999988079071044921875;
}

static inline __attribute__((always_inline))
float3 mapped(thread const float3& n, thread float3& stepX, thread float3& stepY, thread float2& uv, texture2d<float> normalMap, sampler normalMapSmplr, constant Draw& _11643)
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
    float2 slope = ((texel.xy * _11643.body.z) * sign(dot(cross(stepX, stepY), n))) * rsqrt(size);
    return fast::normalize(((right * slope.x) - (down * slope.y)) + (n * texel.z));
}

static inline __attribute__((always_inline))
void crafted(thread Finish& finish, thread float& metal, thread float3& stepX, thread float3& stepY, thread float2& uv, texture2d<float> normalMap, sampler normalMapSmplr, constant Draw& _11643, texture2d<float> finishMap, sampler finishMapSmplr)
{
    float3 share = finishMap.sample(finishMapSmplr, uv).xyz;
    metal = _11643.body.y * share.z;
    finish.gloss = 1.0 - (_11643.body.x * share.y);
    finish.open = mix(1.0, share.x, _11643.body.w);
    if (_11643.body.z > 0.0)
    {
        float3 param = finish.normal;
        finish.normal = mapped(param, stepX, stepY, uv, normalMap, normalMapSmplr, _11643);
    }
}

static inline __attribute__((always_inline))
void wear(thread const float& dist, thread const float& traffic, thread const float& edge, thread const bool& sealed, thread float3& color, thread Finish& finish, constant Frame& _813, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr)
{
    if (dist >= 73.0)
    {
        return;
    }
    float near = 1.0 - smoothstep(22.0, 73.0, dist);
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = 0.006099999882280826568603515625;
    float4 site = noiseOn(param, param_1, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_2 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_3 = 0.0719999969005584716796875;
    float4 dirt = noiseOn(param_2, param_3, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    float stress = ((((0.62999999523162841796875 * site.x) + (0.1599999964237213134765625 * site.w)) + (0.20999999344348907470703125 * dirt.x)) + (0.04500000178813934326171875 * traffic)) + (0.0350000001490116119384765625 * edge);
    float age = smoothstep(0.4900000095367431640625, 0.665000021457672119140625, stress);
    float amount = age * smoothstep(0.2899999916553497314453125, 0.579999983310699462890625, dirt.x + (0.1599999964237213134765625 * (dirt.w - 0.5)));
    float scale = 0.12999999523162841796875;
    float param_4 = scale;
    float3 at = float3(ground(param_4, _813, offset), 14.0);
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
float2 surroundings(thread const float3& n, constant Frame& _813, thread float3& position, texture3d<float> skyVolume, sampler skyVolumeSmplr)
{
    if (_813.skylight.w == 0.0)
    {
        return float2(1.0, 0.0);
    }
    float3 place = (position - _813.skylight.xyz) + (n * 1.2000000476837158203125);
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
float3 drySheen(thread const float3& base, thread const float& gloss, thread const float& metal, constant Frame& _813)
{
    return mix(float3(1.0), base * 25.0, float3(metal)) * (_813.polish * smoothstep(0.039999999105930328369140625, 0.300000011920928955078125, gloss));
}

static inline __attribute__((always_inline))
float2 rings(thread const float& scale, thread const float& seed, constant Frame& _813, thread float3& offset, thread float3& position)
{
    float param = scale;
    float2 p = ground(param, _813, offset);
    float2 cell = round((position.xz * scale) - fract(p));
    float2 param_1 = cell + float2(seed);
    float phase = (_813.time * 1.14999997615814208984375) + grain(param_1);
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
float3 wetGround(thread const float3& color, thread float3& n, thread float& film, thread const float& soak, thread const float& dist, constant Frame& _813, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, thread float3& stepX, thread float3& stepY)
{
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = 0.05200000107288360595703125;
    Face param_2 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_3 = 0.17000000178813934326171875;
    float pool = (0.699999988079071044921875 * noiseOn(param, param_1, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY).x) + (0.300000011920928955078125 * noiseOn(param_2, param_3, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY).w);
    float puddle = smoothstep(0.4699999988079071044921875, 0.550000011920928955078125, pool) * smoothstep(0.3499999940395355224609375, 1.0, soak);
    film = soak * mix(0.60000002384185791015625, 1.0, puddle);
    float2 slope = float2(0.0);
    float close = 1.0 - smoothstep(9.0, 22.0, dist);
    if ((_813.weather.y > 0.0199999995529651641845703125) && (close > 0.0))
    {
        float param_4 = 3.099999904632568359375;
        float param_5 = 0.0;
        float param_6 = 4.30000019073486328125;
        float param_7 = 19.0;
        slope += (((((rings(param_4, param_5, _813, offset, position) + rings(param_6, param_7, _813, offset, position)) * 0.085000000894069671630859375) * close) * _813.weather.y) * (0.25 + (0.75 * puddle)));
    }
    n = fast::normalize(mix(n, float3(0.0, 1.0, 0.0), float3(0.89999997615814208984375 * puddle)) + float3(slope.x, 0.0, slope.y));
    return color * mix(1.0, 0.4600000083446502685546875, soak);
}

static inline __attribute__((always_inline))
Swash swashAt(thread const float& height, thread const float& top, thread const float& pixel, constant Frame& _813, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, thread float3& stepX, thread float3& stepY)
{
    float2 param = position.xz;
    float param_1 = 0.0;
    float cycle = surfCycle(param, param_1, _813);
    float number = floor(cycle);
    float phase = cycle - number;
    Swash wash = Swash{ -1.0, 0.0, 0.0, 0.0 };
    float _9804;
    float _9831;
    for (int i = 0; i < 5; i++)
    {
        float wave = number - float(i);
        float age = phase + float(i);
        float run = fast::min(age / 1.5, 1.0);
        float2 place = fract(float2(0.3718999922275543212890625, 0.213699996471405029296875) * wave);
        Face param_2 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
        float param_3 = 0.0130000002682209014892578125;
        float param_4 = 0.0430000014603137969970703125;
        float lobes = (0.7200000286102294921875 * noiseOn(param_2, param_3, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY).w) + (0.2800000011920928955078125 * noiseMap.sample(noiseMapSmplr, (ground(param_4, _813, offset) + place)).x);
        float param_5 = 0.010999999940395355224609375;
        lobes = (0.60000002384185791015625 * lobes) + (0.4000000059604644775390625 * noiseMap.sample(noiseMapSmplr, (ground(param_5, _813, offset) - place)).x);
        float param_6 = wave;
        float peak = (top * surfStrength(param_6)) * (0.1500000059604644775390625 + (1.75 * lobes));
        float up = 1.0 - (run / 0.36000001430511474609375);
        float down = (run - 0.36000001430511474609375) / 0.63999998569488525390625;
        if (run < 0.36000001430511474609375)
        {
            _9804 = 1.0 - (up * up);
        }
        else
        {
            _9804 = 1.0 - (down * down);
        }
        float share = _9804;
        float now = mix(-0.119999997317790985107421875, peak, share);
        if (now > wash.level0)
        {
            wash.level0 = now;
            if (run < 0.36000001430511474609375)
            {
                _9831 = 1.0;
            }
            else
            {
                _9831 = 1.0 - smoothstep(0.0, 0.800000011920928955078125, down);
            }
            wash.rush = _9831;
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
void washBeach(thread const float& dist, thread const float& exposure, thread float3& base, thread float3& n, thread float& film, thread float& gloss, thread float3& sheen, constant Frame& _813, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, thread float3& stepX, thread float3& stepY, thread float2& secondary)
{
    float height = position.y - secondary.y;
    float near = 1.0 - smoothstep(90.0, 170.0, dist);
    float swell = seaState(_813).x;
    float top = (mix(0.100000001490116119384765625, 0.579999983310699462890625, swell) * exposure) * near;
    if (height > (top + 0.1500000059604644775390625))
    {
        return;
    }
    float pixel = fast::max(abs(dfdx(height)), abs(dfdy(height)));
    float param = height;
    float param_1 = top;
    float param_2 = pixel;
    Swash wash = swashAt(param, param_1, param_2, _813, offset, noiseMap, noiseMapSmplr, position, stepX, stepY);
    float deep = wash.level0 - height;
    float sheet = smoothstep(-pixel, 0.01200000010430812835693359375 + pixel, deep);
    float damp = fast::max(fast::max(wash.damp, sheet), 1.0 - smoothstep(0.0199999995529651641845703125, 0.070000000298023223876953125, height));
    base *= mix(1.0, 0.4199999868869781494140625, damp);
    float edge = exp2(((-deep) * deep) / (0.0003000000142492353916168212890625 + (pixel * pixel))) * mix(0.3499999940395355224609375, 1.0, wash.rush);
    float2 param_3 = position.xz;
    float apron = surfApron(param_3, _813);
    float cover = sheet * mix(apron, 0.300000011920928955078125 + (0.449999988079071044921875 * wash.rush), exp2((-14.0) * fast::max(deep, 0.0)));
    float2 drift = foamDrift(_813);
    float param_4 = 0.800000011920928955078125;
    float2 param_5 = drift;
    float param_6 = cover;
    float2 param_7 = drift;
    float foam = fast::max((edge * (0.3499999940395355224609375 + (0.64999997615814208984375 * lace(param_4, param_5, _813, offset, noiseMap, noiseMapSmplr)))) * step(-pixel, deep), lace(param_6, param_7, _813, offset, noiseMap, noiseMapSmplr));
    float param_8 = 0.60000002384185791015625;
    float2 param_9 = float2(0.0);
    foam = fast::max(foam, (0.449999988079071044921875 * wash.mark) * lace(param_8, param_9, _813, offset, noiseMap, noiseMapSmplr));
    foam *= smoothstep(0.0500000007450580596923828125, 0.25, exposure);
    Face param_10 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_11 = 0.61000001430511474609375;
    float2 ripple = ((noiseOn(param_10, param_11, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY).xw - float2(0.5)) * 0.100000001490116119384765625) * sheet;
    n = fast::normalize(mix(n, float3(0.0, 1.0, 0.0), float3(0.85000002384185791015625 * damp)) + float3(ripple.x, 0.0, ripple.y));
    float param_12 = foam;
    base = mix(base, spume(param_12, _813, offset, noiseMap, noiseMapSmplr), float3(foam));
    film = fast::max(film, fast::max(0.920000016689300537109375 * sheet, (0.4199999868869781494140625 * damp) * damp)) * (1.0 - foam);
    gloss = mix(gloss, mix(0.62000000476837158203125, 0.89999997615814208984375, sheet), damp);
    sheen *= (1.0 - damp);
}

static inline __attribute__((always_inline))
float3 metalSurroundings(thread const float3& ray, thread const float& gloss, thread const float& open, constant Frame& _813, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& zenithLight, thread float3& position, texture3d<float> skyVolume, sampler skyVolumeSmplr)
{
    float blur = 0.01200000010430812835693359375 + (0.439999997615814208984375 * (1.0 - gloss));
    float3 floorLight = float3(0.20000000298023223876953125, 0.1599999964237213134765625, 0.119999997317790985107421875) * (domeLight + ((sunLight * 0.449999988079071044921875) * fast::max(_813.sun[1u], 0.0)));
    float3 wall = (domeLight * 0.04500000178813934326171875) + (sunLight * 0.01200000010430812835693359375);
    float3 ceiling = (domeLight * 0.37999999523162841796875) + (sunLight * 0.054999999701976776123046875);
    float height = ray.y;
    float opening = smoothstep((-0.0900000035762786865234375) - blur, (-0.0900000035762786865234375) + blur, height) * (1.0 - smoothstep(0.37999999523162841796875 - blur, 0.37999999523162841796875 + blur, height));
    float3 param = ray * 3.0;
    float exposureToSky = surroundings(param, _813, position, skyVolume, skyVolumeSmplr).x;
    float3 room = mix(wall, ceiling, float3(smoothstep(0.37999999523162841796875 - blur, 0.37999999523162841796875 + blur, height)));
    room += ((domeLight + (sunLight * 0.2199999988079071044921875)) * (opening * (0.319999992847442626953125 + (1.7999999523162841796875 * exposureToSky))));
    float3 param_1 = ray;
    float param_2 = 0.60000002384185791015625;
    float3 upper = mix(room, skyMirror(param_1, param_2, _813, sunLight, domeLight, airLight, zenithLight), float3(open));
    return mix(floorLight, upper, float3(smoothstep((-0.4000000059604644775390625) - blur, (-0.4000000059604644775390625) + blur, height)));
}

static inline __attribute__((always_inline))
float3 softMirror(thread const float3& n, thread const float3& v, thread const float3& base, thread const float& gloss, thread const float& metal, thread const float& open, constant Frame& _813, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& zenithLight, thread float3& position, texture2d<float> echoMap, sampler echoMapSmplr, texture3d<float> skyVolume, sampler skyVolumeSmplr)
{
    float3 ray = reflect(-v, n);
    float3 front = mix(float3(0.039999999105930328369140625), base, float3(metal));
    float edge = 1.0 - fast::clamp(dot(n, v), 0.0, 1.0);
    float3 fresnel_1 = front + ((fast::max(float3(gloss * gloss), front) - front) * powr(edge, 5.0));
    float3 param = ray;
    float param_1 = open;
    float3 param_2 = ray;
    float param_3 = 0.60000002384185791015625;
    float3 image = mix(ambientLight(param, param_1, _813, sunLight, domeLight, airLight), skyMirror(param_2, param_3, _813, sunLight, domeLight, airLight, zenithLight), float3(gloss * open));
    float polished = metal * smoothstep(0.550000011920928955078125, 0.88999998569488525390625, gloss);
    if (polished > 0.0)
    {
        float3 param_4 = ray;
        float param_5 = gloss;
        float param_6 = open;
        image = mix(image, metalSurroundings(param_4, param_5, param_6, _813, sunLight, domeLight, airLight, zenithLight, position, skyVolume, skyVolumeSmplr), float3(polished));
    }
    if (gloss > 0.449999988079071044921875)
    {
        float3 param_7 = ray;
        float param_8 = 0.3499999940395355224609375 * (1.0 - gloss);
        float4 found = echo(param_7, param_8, _813, offset, echoMap, echoMapSmplr);
        image = mix(image, found.xyz, float3(found.w * smoothstep(0.449999988079071044921875, 0.699999988079071044921875, gloss)));
    }
    return (fresnel_1 * image) * fast::max(metal, smoothstep(0.20000000298023223876953125, 0.89999997615814208984375, gloss));
}

static inline __attribute__((always_inline))
float3 waterLight(thread const float3& n, thread const float& visible, constant Frame& _813, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position)
{
    float depth = fast::max(0.0, (-3.0) - position.y);
    float2 shift = (_813.skySun.xz * depth) * 0.4199999868869781494140625;
    float param = 0.06800000369548797607421875;
    float2 a = noiseMap.sample(noiseMapSmplr, ((ground(param, _813, offset) + (shift * 0.06800000369548797607421875)) + (float2(0.01200000010430812835693359375, -0.014999999664723873138427734375) * _813.time))).xw;
    float param_1 = 0.11200000345706939697265625;
    float2 b = noiseMap.sample(noiseMapSmplr, ((ground(param_1, _813, offset) + (shift * 0.11200000345706939697265625)) + (float2(-0.01600000075995922088623046875, 0.02099999971687793731689453125) * _813.time))).wx;
    float web = 1.0 - smoothstep(0.0, 0.12999999523162841796875, abs((a.x - b.x) + ((a.y - b.y) * 0.4099999964237213134765625)));
    float pool = (((web * visible) * fast::max(n.y, 0.0)) * daylight(_813)) * (1.0 - _813.weather.x);
    return (exp(float3(0.1640000045299530029296875, 0.085000000894069671630859375, 0.0599999986588954925537109375) * (-depth)) * float3(0.769999980926513671875, 0.87000000476837158203125, 0.89999997615814208984375)) * (0.819999992847442626953125 + (0.540000021457672119140625 * pool));
}

static inline __attribute__((always_inline))
int roomStyle(thread float4& tint)
{
    int3 rgb = int3(round(tint.xyz * 255.0));
    int style = (rgb.z - rgb.x) - 24;
    bool _7319 = rgb.x < 40;
    bool _7327;
    if (!_7319)
    {
        _7327 = rgb.x > 72;
    }
    else
    {
        _7327 = _7319;
    }
    bool _7335;
    if (!_7327)
    {
        _7335 = (rgb.x & 7) != 0;
    }
    else
    {
        _7335 = _7327;
    }
    bool _7345;
    if (!_7335)
    {
        _7345 = rgb.y != (rgb.x + 16);
    }
    else
    {
        _7345 = _7335;
    }
    if (_7345)
    {
        return -1;
    }
    return ((style >= 0) && (style <= 11)) ? style : (-1);
}

static inline __attribute__((always_inline))
int shopStock(thread float4& tint)
{
    int3 rgb = int3(round(tint.xyz * 255.0));
    bool _6851 = rgb.x == 63;
    bool _6858;
    if (_6851)
    {
        _6858 = rgb.y == 94;
    }
    else
    {
        _6858 = _6851;
    }
    bool _6865;
    if (_6858)
    {
        _6865 = rgb.z >= 96;
    }
    else
    {
        _6865 = _6858;
    }
    bool _6872;
    if (_6865)
    {
        _6872 = rgb.z <= 113;
    }
    else
    {
        _6872 = _6865;
    }
    if (_6872)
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
    float3 _6320 = herb(param_32, param_33, pen);
    return _6320;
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
        float3 _6912 = printFrame(param_2, param_3, pen);
        return _6912;
    }
    if ((((stock == 6) || (stock == 7)) || (stock == 11)) || (stock == 16))
    {
        float2 param_4 = p;
        float3 param_5 = wall;
        float3 param_6 = paint_1;
        float3 _6933 = kitchenette(param_4, param_5, param_6, pen);
        return _6933;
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
    bool _7106 = pick < 0.180000007152557373046875;
    bool _7114;
    if (!_7106)
    {
        _7114 = p.y < 1.0889999866485595703125;
    }
    else
    {
        _7114 = _7106;
    }
    if (_7114)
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
    bool _7555 = abs(cell.x) < 2.0;
    bool _7562;
    if (_7555)
    {
        _7562 = abs(cell.y) < 1.0;
    }
    else
    {
        _7562 = _7555;
    }
    if (_7562 && (pick > 0.20999999344348907470703125))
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
    float3 _6837 = herb(param_27, param_28, pen);
    return _6837;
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
    float _7421;
    if (guest)
    {
        float param = abs(mod(q.x, 0.23999999463558197021484375) - 0.119999997317790985107421875) - 0.01200000010430812835693359375;
        _7421 = 0.2800000011920928955078125 * edgeInk(param, pen);
    }
    else
    {
        _7421 = 0.0;
    }
    float seam = _7421;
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
    float3 _6693 = herb(param_91, param_92, pen);
    return _6693;
}

static inline __attribute__((always_inline))
float3 roomBody(thread const float2& p, thread const float2& ray, thread const float2& size, thread const float& high, thread const float& seed, thread const float3& wood, thread const int& style, thread const bool& shop, thread float& pen, thread float4& tint)
{
    float halfSpan = fast::max(1.480000019073486328125, (0.5 * size.x) + 0.7400000095367431640625);
    float depth = 1.7000000476837158203125 + (seed * 0.4799999892711639404296875);
    float _7916;
    if (ray.y > 0.0)
    {
        _7916 = high - p.y;
    }
    else
    {
        _7916 = p.y;
    }
    float2 gap = float2(halfSpan - (sign(ray.x) * p.x), _7916);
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
            float3 _7972 = showroom(param, param_1, param_2, param_3, pen);
            wall = _7972;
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
                    float3 _8000 = printFrame(param_4, param_5, pen);
                    wall = _8000;
                }
                else
                {
                    if (style == 5)
                    {
                        float2 param_6 = q;
                        float3 param_7 = wall;
                        float param_8 = seed;
                        float3 _8012 = pinboard(param_6, param_7, param_8, pen);
                        wall = _8012;
                    }
                    else
                    {
                        if ((style == 6) || (style == 7))
                        {
                            float2 param_9 = q;
                            float3 param_10 = wall;
                            float param_11 = seed;
                            float3 _8027 = cartons(param_9, param_10, param_11, pen);
                            wall = _8027;
                        }
                        else
                        {
                            if (style == 10)
                            {
                                float2 param_12 = q;
                                float3 param_13 = wall * 0.2599999904632568359375;
                                float3 _8038 = speakers(param_12, param_13, pen);
                                wall = _8038;
                            }
                            else
                            {
                                if (style == 0)
                                {
                                    float2 param_14 = q - float2(-0.119999997317790985107421875, 1.769999980926513671875);
                                    float3 param_15 = wall;
                                    float3 _8051 = printFrame(param_14, param_15, pen);
                                    wall = _8051;
                                }
                                else
                                {
                                    if (style == 1)
                                    {
                                        float2 param_16 = q;
                                        float3 param_17 = wall;
                                        float3 param_18 = wood;
                                        float3 _8063 = kitchenette(param_16, param_17, param_18, pen);
                                        wall = _8063;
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
                float3 _8147 = cartons(param_21, param_22, param_23, pen);
                wall = _8147;
            }
            else
            {
                if (((style != 0) && (style != 10)) && (style != 11))
                {
                    float2 param_24 = float2(t - 0.87000000476837158203125, q.y - 1.62999999523162841796875);
                    float3 param_25 = wall;
                    float3 _8169 = printFrame(param_24, param_25, pen);
                    wall = _8169;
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
    if (t > 0.939999997615814208984375)
    {
        float2 near = p + (ray * 0.939999997615814208984375);
        if (shop || (style == 10))
        {
            float2 param_26 = near;
            float3 param_27 = wall;
            float3 param_28 = wood;
            float3 _8219 = counter(param_26, param_27, param_28, pen);
            wall = _8219;
        }
        else
        {
            if (style == 11)
            {
                float2 param_29 = near;
                float3 param_30 = wall;
                float3 _8229 = stairs(param_29, param_30, pen);
                wall = _8229;
            }
            else
            {
                if ((style == 4) || (style == 9))
                {
                    float2 param_31 = near;
                    float3 param_32 = wall;
                    float3 param_33 = wood;
                    bool param_34 = style == 9;
                    float3 _8247 = bedding(param_31, param_32, param_33, param_34, pen);
                    wall = _8247;
                }
                else
                {
                    if (style == 5)
                    {
                        float2 param_35 = near;
                        float3 param_36 = wall;
                        float3 param_37 = wood;
                        float3 _8259 = meetingTable(param_35, param_36, param_37, pen);
                        wall = _8259;
                    }
                    else
                    {
                        if (style == 6)
                        {
                            float2 param_38 = near;
                            float3 param_39 = wall;
                            float3 _8269 = workbench(param_38, param_39, pen);
                            wall = _8269;
                        }
                        else
                        {
                            if (style == 7)
                            {
                                bool _8278 = near.y < 1.2400000095367431640625;
                                bool _8285;
                                if (_8278)
                                {
                                    _8285 = abs(near.x) < 0.800000011920928955078125;
                                }
                                else
                                {
                                    _8285 = _8278;
                                }
                                if (_8285)
                                {
                                    float2 param_40 = near;
                                    float3 param_41 = wall;
                                    float param_42 = seed + 3.0;
                                    float3 _8295 = cartons(param_40, param_41, param_42, pen);
                                    wall = _8295;
                                }
                            }
                            else
                            {
                                float2 param_43 = near;
                                float3 param_44 = wall;
                                int param_45 = (style == 8) ? 0 : style;
                                float3 param_46 = wood;
                                float3 _8308 = furniture(param_43, param_44, param_45, param_46, pen);
                                wall = _8308;
                            }
                        }
                    }
                }
            }
        }
    }
    return wall * (1.0 - (0.20000000298023223876953125 * smoothstep(0.2599999904632568359375, 0.85000002384185791015625, abs(q.x - (0.1500000059604644775390625 * q.y)))));
}

static inline __attribute__((always_inline))
float3 room(thread const float3& n, thread const float3& v, thread const float2& pixel, thread const bool& lit, thread float& night, thread const float& sky, thread const float& visible, constant Frame& _813, thread float3& sunLight, thread float3& domeLight, thread float3& stepX, thread float3& stepY, thread float2& secondary, thread float2& uv, thread float& pen, thread float4& tint)
{
    float3 width = abs(stepX) + abs(stepY);
    float2 size = float2(width.x + width.z, width.y) / fast::max(pixel, float2(9.9999999747524270787835121154785e-07));
    pen = fast::clamp(1.60000002384185791015625 * fast::max(width.x + width.z, width.y), 0.004999999888241291046142578125, 0.064999997615814208984375);
    float key = round(secondary.x / fast::max(secondary.y, 9.9999999747524270787835121154785e-07));
    float2 param = float2(key, 63.40000152587890625);
    float seed = grain(param);
    int style = roomStyle(tint);
    bool assigned = style >= 0;
    bool _8374 = !assigned;
    bool _8380;
    if (_8374)
    {
        _8380 = size.y > 2.2999999523162841796875;
    }
    else
    {
        _8380 = _8374;
    }
    bool _8387;
    if (_8380)
    {
        _8387 = size.x > 1.4700000286102294921875;
    }
    else
    {
        _8387 = _8380;
    }
    bool shop = _8387;
    float reverse = (fract(seed * 11.36999988555908203125) > 0.5) ? (-1.0) : 1.0;
    float3 side = float3(n.z, 0.0, -n.x) * reverse;
    float2 ray = (-float2(dot(side, v), v.y)) / float2(fast::max(dot(n, v), 0.119999997317790985107421875));
    float2 opening = ((uv - float2(0.5)) * size) * float2(reverse, 1.0);
    float sill = fast::max(0.23000000417232513427734375, 1.480000019073486328125 - (size.y * 0.4900000095367431640625));
    float2 p = opening + float2(0.0, sill + (size.y * 0.5));
    float3 wood = mix(float3(0.10999999940395355224609375, 0.3400000035762786865234375, 0.319999992847442626953125), float3(0.2199999988079071044921875, 0.3300000131130218505859375, 0.449999988079071044921875), float3(fract(seed * 9.2399997711181640625)));
    if (shop || assigned)
    {
        wood = mix(wood, float3(0.689999997615814208984375, 0.180000007152557373046875, 0.07400000095367431640625), float3(fract(seed * 23.700000762939453125) * 0.7400000095367431640625));
    }
    float high = fast::max(2.8199999332427978515625, (sill + size.y) + 0.2700000107288360595703125);
    if (!assigned)
    {
        int _8477;
        if (shop)
        {
            _8477 = (seed < 0.37999999523162841796875) ? 1 : 3;
        }
        else
        {
            _8477 = int(key) & 3;
        }
        style = _8477;
    }
    if (style == 9)
    {
        wood = float3(0.4199999868869781494140625, 0.119999997317790985107421875, 0.10999999940395355224609375);
    }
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
    bool bedside = (style == 9) || (style == 4);
    bool _8549;
    if (assigned)
    {
        _8549 = (((style == 3) || (style == 5)) || (style == 6)) || (style == 7);
    }
    else
    {
        _8549 = assigned;
    }
    bool strip = _8549;
    if (shop)
    {
        lamp.x = mod(lamp.x + 1.059999942779541015625, 2.11999988555908203125) - 1.059999942779541015625;
    }
    else
    {
        if (bedside)
        {
            lamp = p + (ray * 0.939999997615814208984375);
            float _8570;
            if (style == 9)
            {
                _8570 = abs(lamp.x);
            }
            else
            {
                _8570 = lamp.x;
            }
            lamp.x = _8570 - 0.5299999713897705078125;
            lamp.y -= 1.559999942779541015625;
            float2 param_9 = lamp;
            float param_10 = 0.0;
            float param_11 = -0.17000000178813934326171875;
            float param_12 = 0.0439999997615814208984375;
            float param_13 = 0.23999999463558197021484375;
            wall = mix(wall, float3(0.4799999892711639404296875, 0.2800000011920928955078125, 0.12999999523162841796875), float3(panel(param_9, param_10, param_11, param_12, param_13, pen)));
            float2 param_14 = lamp;
            float param_15 = 0.0;
            float param_16 = 0.0;
            float param_17 = 0.2899999916553497314453125 - (0.4199999868869781494140625 * lamp.y);
            float param_18 = 0.23000000417232513427734375;
            shade = panel(param_14, param_15, param_16, param_17, param_18, pen);
            wall = mix(wall, float3(0.910000026226043701171875, 0.839999973773956298828125, 0.680000007152557373046875), float3(shade));
        }
        else
        {
            if (strip)
            {
                lamp = (p + (ray * 0.709999978542327880859375)) - float2(0.0, high - 0.540000021457672119140625);
                float2 param_19 = lamp;
                float param_20 = 0.0;
                float param_21 = 0.0;
                float param_22 = 1.38999998569488525390625;
                float param_23 = 0.090999998152256011962890625;
                shade = panel(param_19, param_20, param_21, param_22, param_23, pen);
                float2 param_24 = float2(abs(lamp.x), lamp.y);
                float param_25 = 0.540000021457672119140625;
                float param_26 = 0.2700000107288360595703125;
                float param_27 = 0.01600000075995922088623046875;
                float param_28 = 0.540000021457672119140625;
                wall = mix(wall, float3(0.026000000536441802978515625, 0.03599999845027923583984375, 0.0430000014603137969970703125), float3(panel(param_24, param_25, param_26, param_27, param_28, pen)));
                wall = mix(wall, float3(0.910000026226043701171875, 0.839999973773956298828125, 0.680000007152557373046875), float3(shade));
            }
            else
            {
                float param_29 = fast::max(length(lamp * float2(0.86000001430511474609375, 1.10000002384185791015625)) - 0.15899999439716339111328125, (-lamp.y) - 0.0280000008642673492431640625);
                shade = edgeInk(param_29, pen);
                float cord = high - hanging;
                float2 param_30 = lamp;
                float param_31 = 0.0;
                float param_32 = 0.5 * cord;
                float param_33 = 0.017999999225139617919921875;
                float param_34 = cord;
                wall = mix(wall, float3(0.026000000536441802978515625, 0.03599999845027923583984375, 0.0430000014603137969970703125), float3(panel(param_30, param_31, param_32, param_33, param_34, pen)));
                wall = mix(wall, float3(0.910000026226043701171875, 0.839999973773956298828125, 0.680000007152557373046875), float3(shade));
            }
        }
    }
    if (assigned)
    {
        night = 1.0 - smoothstep(-0.1500000059604644775390625, 0.02999999932944774627685546875 + (0.180000007152557373046875 * seed), _813.skySun.y);
    }
    float _8698;
    if (lit)
    {
        _8698 = 0.7599999904632568359375 + (0.4000000059604644775390625 * fract(seed * 7.099999904632568359375));
    }
    else
    {
        _8698 = shop ? 0.20999999344348907470703125 : 0.0;
    }
    float power = night * _8698;
    float3 bulb = mix(float3(1.559999942779541015625, 0.85000002384185791015625, 0.37000000476837158203125), float3(0.709999978542327880859375, 0.959999978542327880859375, 1.16999995708465576171875), float3(step(0.75, fract(seed * 5.309999942779541015625))));
    if (strip)
    {
        bulb = float3(0.85000002384185791015625, 1.0, 1.17999994754791259765625);
    }
    if (bedside)
    {
        bulb = float3(1.53999996185302734375, 0.7400000095367431640625, 0.310000002384185791015625);
    }
    if (style == 10)
    {
        bulb = mix(float3(1.7999999523162841796875, 0.14000000059604644775390625, 0.5299999713897705078125), float3(0.2899999916553497314453125, 0.4099999964237213134765625, 2.2999999523162841796875), float3(seed));
    }
    float halo = 1.0 / (1.0 + (2.7999999523162841796875 * dot(lamp, lamp)));
    float3 light = ((domeLight * 0.980000019073486328125) * (0.60000002384185791015625 + (0.4000000059604644775390625 * sky))) + (((sunLight * 0.12999999523162841796875) * visible) * fast::max(0.0, dot(n, float3(_813.sun))));
    float3 result = (wall * (light + ((bulb * power) * (0.540000021457672119140625 + (1.08000004291534423828125 * halo))))) + ((bulb * power) * ((shade * 1.7000000476837158203125) + (0.119999997317790985107421875 * halo)));
    float3 front = light + ((bulb * power) * 0.519999980926513671875);
    if (strip)
    {
        float down = (sill + size.y) - (p.y + (ray.y * 0.189999997615814208984375));
        float param_35 = down - (size.y * (0.070000000298023223876953125 + (0.5099999904632568359375 * seed)));
        float blind = edgeInk(param_35, pen);
        float param_36 = mod(down, 0.09399999678134918212890625) - 0.061999998986721038818359375;
        float slat = edgeInk(param_36, pen);
        result = mix(result, (front * float3(0.910000026226043701171875, 0.839999973773956298828125, 0.680000007152557373046875)) * 0.62999999523162841796875, float3((blind * slat) * 0.86000001430511474609375));
    }
    else
    {
        bool _8840 = !shop;
        bool _8848;
        if (_8840)
        {
            _8848 = (!assigned) || (style != 2);
        }
        else
        {
            _8848 = _8840;
        }
        if ((_8848 && (style != 10)) && (style != 11))
        {
            float2 cloth = p + (ray * 0.189999997615814208984375);
            float hem = (0.5 * size.x) - abs(cloth.x);
            float fold = sin((hem * 63.0) + (0.839999973773956298828125 * cloth.y));
            float drop = (0.07500000298023223876953125 + (0.180000007152557373046875 * fract(seed * 4.69999980926513671875))) + (0.048000000417232513427734375 * abs(cloth.y - 1.10000002384185791015625));
            if (bedside)
            {
                float _8899;
                if (seed < 0.23000000417232513427734375)
                {
                    _8899 = 0.4699999988079071044921875;
                }
                else
                {
                    _8899 = 0.17000000178813934326171875 * seed;
                }
                drop += (size.x * _8899);
            }
            float3 curtain = mix(float3(0.910000026226043701171875, 0.839999973773956298828125, 0.680000007152557373046875), wood, float3(0.5 * fract(seed * 13.0))) * (0.7599999904632568359375 + (0.20000000298023223876953125 * fold));
            float param_37 = hem - drop;
            result = mix(result, front * curtain, float3(0.910000026226043701171875 * edgeInk(param_37, pen)));
        }
    }
    float2 reveal = (size * 0.5) - abs(opening + (ray * 0.125));
    bool _8946 = uv.y < 0.5;
    bool _8954;
    if (_8946)
    {
        _8954 = reveal.y < reveal.x;
    }
    else
    {
        _8954 = _8946;
    }
    float3 trim = select(float3(0.4277000129222869873046875, 0.394800007343292236328125, 0.31959998607635498046875), float3(0.4799999892711639404296875, 0.2800000011920928955078125, 0.12999999523162841796875), bool3(_8954));
    float param_38 = fast::min(reveal.x, reveal.y) - 0.0280000008642673492431640625;
    result = mix(result, front * trim, float3(edgeInk(param_38, pen)));
    float2 edge = fast::min(uv, float2(1.0) - uv) * size;
    return result * (0.4600000083446502685546875 + (0.540000021457672119140625 * smoothstep(0.0, 0.085000000894069671630859375, fast::min(edge.x, edge.y))));
}

static inline __attribute__((always_inline))
float3 paneNormal(thread const float3& n, constant Frame& _813, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    float3 param = n;
    bool param_1 = false;
    Face _9000 = faceOf(param, param_1);
    Face face = _9000;
    Face param_2 = face;
    float param_3 = 0.037000000476837158203125;
    float4 bend = noiseOn(param_2, param_3, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_4 = face;
    float param_5 = 0.20999999344348907470703125;
    float4 wave = noiseOn(param_4, param_5, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    float3 param_6 = n;
    Face param_7 = face;
    float2 param_8 = ((bend.xw - float2(0.5)) * 0.1599999964237213134765625) + ((wave.xw - float2(0.5)) * 0.0350000001490116119384765625);
    return tilt(param_6, param_7, param_8);
}

static inline __attribute__((always_inline))
float3 paneColor(thread const float3& room_1, thread float3& n, thread const float3& v, thread const float& open, thread const float& visible, constant Frame& _813, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& zenithLight, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d<float> billowOld, sampler billowOldSmplr, texture2d<float> billowNew, sampler billowNewSmplr, texture2d<float> echoMap, sampler echoMapSmplr)
{
    float3 param = n;
    n = paneNormal(param, _813, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    float3 ray = reflect(-v, n);
    float3 param_1 = ray;
    float3 param_2 = skyColor(param_1, _813, sunLight, domeLight, airLight, zenithLight, noiseMap, noiseMapSmplr, billowOld, billowOldSmplr, billowNew, billowNewSmplr);
    float3 param_3 = ray;
    float param_4 = 0.800000011920928955078125;
    float3 param_5 = opposite(param_2, param_3, param_4, sunLight, domeLight) * mix(0.20000000298023223876953125, 1.0, open);
    float3 param_6 = ray;
    float param_7 = 0.0;
    float3 image = withEcho(param_5, param_6, param_7, _813, offset, echoMap, echoMapSmplr);
    float3 param_8 = n;
    float3 param_9 = v;
    float3 param_10 = float3(_813.sun);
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
float3 waterColor(thread const float3& v, thread const float& dist, thread const float& visible, thread const float3& depth, thread const float& swell, constant Frame& _813, thread float3& offset, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& zenithLight, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, texture2d<float> echoMap, sampler echoMapSmplr, texture2d<float> reflectionMap, sampler reflectionMapSmplr)
{
    float2 slope = waves(_813, offset, noiseMap, noiseMapSmplr) * swell;
    float3 n = fast::normalize(float3(slope.x, 1.0, slope.y));
    float3 ray = reflect(-v, n);
    ray.y = abs(ray.y) + 0.02999999932944774627685546875;
    float param = fast::max(dot(n, v), 0.04500000178813934326171875);
    float edge = fresnel(param);
    float3 body = depth * (domeLight + (((sunLight * 0.449999988079071044921875) * fast::max(_813.sun[1u], 0.0)) * visible));
    float3 param_1 = fast::normalize(ray);
    float2 param_2 = slope * float2(0.0900000035762786865234375, 0.1599999964237213134765625);
    float param_3 = 1.0;
    float param_4 = dist;
    float3 image = mirror(param_1, param_2, param_3, param_4, _813, offset, sunLight, domeLight, airLight, zenithLight, position, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr);
    float3 param_5 = n;
    float3 param_6 = v;
    float3 param_7 = float3(_813.sun);
    float param_8 = 0.7799999713897705078125;
    float3 glint_1 = ((sunLight * highlight(param_5, param_6, param_7, param_8)) * visible) * 0.0599999986588954925537109375;
    return mix(body, image, float3(edge)) + glint_1;
}

static inline __attribute__((always_inline))
float3 withoutGlow(thread const float3& reflected, thread const float3& lit, thread const float3& glowing)
{
    float3 param = lit;
    float3 param_1 = glowing;
    return reflected * fast::min(1.0, luma(param) / fast::max(luma(param_1), 9.9999997473787516355514526367188e-05));
}

static inline __attribute__((always_inline))
bool onGlass(constant Frame& _813, thread float3& offset)
{
    float before = dot(offset.xz, _813.glass[0].xy) - _813.glass[0].z;
    bool _5751 = _813.reflectionPlane.y >= 0.0;
    bool _5757;
    if (_5751)
    {
        _5757 = _813.glass[0].w != 0.0;
    }
    else
    {
        _5757 = _5751;
    }
    return (_5757 && (before > (-0.001000000047497451305389404296875))) && (before < 0.00999999977648258209228515625);
}

static inline __attribute__((always_inline))
float4 lookingGlass(constant Frame& _813, thread float3& offset, texture2d<float> reflectionMap, sampler reflectionMapSmplr)
{
    float3 screen = (_813.viewProjection * float4(offset, 1.0)).xyw;
    float2 at = (((screen.xy / float2(screen.z)) - _813.jitter) - _813.glass[1].xy) / _813.glass[1].zw;
    if (fast::max(abs(at.x), abs(at.y)) > 1.0)
    {
        return float4(0.0);
    }
    float2 param = (at * float2(-0.5, 0.5)) + float2(0.5);
    float2 _5814 = renderUV(param);
    float3 image = reflectionMap.sample(reflectionMapSmplr, _5814, level(0.0)).xyz;
    float3 param_1 = image;
    bool param_2 = _813.glass[0].w > 0.0;
    return float4(float3(0.89999997615814208984375, 0.930000007152557373046875, 0.910000026226043701171875) * storedLight(param_1, param_2), abs(_813.glass[0].w));
}

static inline __attribute__((always_inline))
float contactShade(thread const float& dist, constant Frame& _813, thread float3& position)
{
    float strength = 0.0;
    for (int i = 0; i < _813.contactCount; i++)
    {
        float3 from = position - _813.contact[2 * i].xyz;
        if (dot(from, from) > 0.63999998569488525390625)
        {
            continue;
        }
        float3 edge = _813.contact[(2 * i) + 1].xyz - _813.contact[2 * i].xyz;
        float u = fast::clamp(dot(from, edge) / fast::max(9.9999997473787516355514526367188e-05, dot(edge, edge)), 0.0, 1.0);
        float3 delta = from - (edge * u);
        float d2 = dot(delta.xz, delta.xz);
        float fade = exp2((-12.0) * abs(delta.y));
        strength = fast::max(strength, fade * ((0.550000011920928955078125 * exp2((-89.0) * d2)) + (0.23999999463558197021484375 * exp2((-11.0) * d2))));
    }
    return 1.0 - (strength * (1.0 - smoothstep(7.5, 11.0, dist)));
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _813 [[buffer(0)]], constant Draw& _11643 [[buffer(1)]], const device Lamps& _10801 [[buffer(2)]], const device Cells& _10773 [[buffer(3)]], texture2d<float> texture0 [[texture(0)]], texture2d_array<float> shadowMap [[texture(1)]], texture2d<float> noiseMap [[texture(3)]], texture2d_array<float> materialMap [[texture(4)]], texture2d_array<float> reliefMap [[texture(5)]], texture2d<float> billowOld [[texture(6)]], texture2d<float> billowNew [[texture(7)]], texture2d<float> echoMap [[texture(8)]], texture2d<float> reflectionMap [[texture(9)]], texture3d<float> skyVolume [[texture(10)]], texture2d_array<float> lampShadow [[texture(11)]], texture2d<float> normalMap [[texture(12)]], texture2d<float> finishMap [[texture(13)]], sampler texture0Smplr [[sampler(0)]], sampler shadowMapSmplr [[sampler(1)]], sampler noiseMapSmplr [[sampler(3)]], sampler materialMapSmplr [[sampler(4)]], sampler reliefMapSmplr [[sampler(5)]], sampler billowOldSmplr [[sampler(6)]], sampler billowNewSmplr [[sampler(7)]], sampler echoMapSmplr [[sampler(8)]], sampler reflectionMapSmplr [[sampler(9)]], sampler skyVolumeSmplr [[sampler(10)]], sampler lampShadowSmplr [[sampler(11)]], sampler normalMapSmplr [[sampler(12)]], sampler finishMapSmplr [[sampler(13)]], bool gl_FrontFacing [[front_facing]])
{
    rpc_main_out out = {};
    bool _12704 = _11643.surface == 12;
    float3 sunLight;
    float3 domeLight;
    float3 airLight;
    float3 zenithLight;
    float3 position;
    float3 stepX;
    float3 stepY;
    float pen;
    bool _12710;
    if (_12704)
    {
        float2 param = in.uv;
        _12710 = hearthUV(param);
    }
    else
    {
        _12710 = _12704;
    }
    bool burning = _12710;
    bool param_1 = (_11643.surface != 13) && (!burning);
    bool param_2 = false;
    recordMotion(param_1, param_2, _813, in.offset, in.former, out.finalMotion);
    float3 param_3 = float3(0.0);
    float param_4 = (_11643.surface == 13) ? 0.0 : 1.0;
    recordAlbedo(param_3, param_4, out.finalAlbedo);
    position = in.offset + float3(_813.origin);
    setDaylight(_813, sunLight, domeLight, airLight, zenithLight);
    bool _12732 = submerged(_813);
    bool _12743;
    if (_12732)
    {
        int param_5 = 8;
        bool _12736 = tagged(param_5, in.tint, _11643);
        bool _12742;
        if (!_12736)
        {
            int param_6 = 7;
            _12742 = tagged(param_6, in.tint, _11643);
        }
        else
        {
            _12742 = _12736;
        }
        _12743 = _12742;
    }
    else
    {
        _12743 = _12732;
    }
    if (_12743)
    {
        float3 param_7 = fast::normalize(in.offset);
        float param_8 = length(in.offset);
        float3 param_9 = underside(param_7, param_8, _813, in.offset, sunLight, domeLight, airLight, noiseMap, noiseMapSmplr, position);
        out.finalColor = float4(exposed(param_9, _813), 1.0);
        return out;
    }
    int param_10 = 8;
    if (tagged(param_10, in.tint, _11643))
    {
        float3 param_11 = fast::normalize(in.offset);
        float3 param_12 = skyColor(param_11, _813, sunLight, domeLight, airLight, zenithLight, noiseMap, noiseMapSmplr, billowOld, billowOldSmplr, billowNew, billowNewSmplr);
        out.finalColor = float4(exposed(param_12, _813), 1.0);
        return out;
    }
    if (_11643.surface == 13)
    {
        float4 _12784;
        if (in.secondary.y < 2.0)
        {
            _12784 = rainColor(_813, in.offset, domeLight, airLight, in.secondary, in.uv);
        }
        else
        {
            _12784 = sprayColor(_813, in.offset, sunLight, domeLight, airLight, position, in.uv, in.tint);
        }
        out.finalColor = _12784;
        return out;
    }
    float dist = length(in.offset);
    float3 v = (-in.offset) / float3(dist);
    bool _12801 = submerged(_813);
    bool _12809;
    if (_12801)
    {
        _12809 = dist >= (-_813.fogDistance);
    }
    else
    {
        _12809 = _12801;
    }
    if (_12809)
    {
        float3 param_13 = -v;
        float3 param_14 = airColor(param_13, _813, sunLight, airLight);
        out.finalColor = float4(exposed(param_14, _813), 1.0);
        return out;
    }
    stepX = dfdx(in.offset);
    stepY = dfdy(in.offset);
    if (burning)
    {
        float t = _813.time + in.secondary.x;
        float3 _12841;
        if (in.uv.x < (-49.0))
        {
            float2 param_15 = in.uv + float2(64.0);
            float param_16 = t;
            _12841 = hearth(param_15, param_16);
        }
        else
        {
            float param_17 = (0.9900000095367431640625 - (0.7200000286102294921875 * (in.uv.y + 64.0))) + (0.1599999964237213134765625 * sin((t * 9.30000019073486328125) + ((in.uv.x + 48.0) * 43.0)));
            _12841 = incandescent(param_17);
        }
        float3 fire = _12841;
        float3 param_18 = -v;
        float param_19 = dist;
        float3 param_20 = mix(fire, airColor(param_18, _813, sunLight, airLight), hazeAt(param_19, _813, position));
        float3 param_21 = float3(0.0);
        out.finalColor = collected(param_20, param_21, _813);
        return out;
    }
    int param_22 = 7;
    if (tagged(param_22, in.tint, _11643))
    {
        float3 param_23 = v;
        float param_24 = dist;
        float3 param_25 = -v;
        float param_26 = dist;
        float3 param_27 = mix(seaColor(param_23, param_24, _813, in.offset, sunLight, domeLight, airLight, zenithLight, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, in.uv, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr, in.tint, _10773, _10801, lampShadow, lampShadowSmplr), airColor(param_25, _813, sunLight, airLight), hazeAt(param_26, _813, position));
        float3 param_28 = float3(0.0);
        out.finalColor = collected(param_27, param_28, _813);
        return out;
    }
    float2 panePixel = fwidth(in.uv);
    float3 n = fast::normalize(in.normal);
    bool _12915 = _11643.surface == 12;
    bool _12922;
    if (_12915)
    {
        _12922 = !gl_FrontFacing;
    }
    else
    {
        _12922 = _12915;
    }
    if (_12922)
    {
        n = -n;
    }
    bool bent = dot(fwidth(in.normal), float3(1.0)) > 1.9999999494757503271102905273438e-05;
    float close = 1.0 - smoothstep(14.0, 48.0, dist);
    float3 _12941;
    if (_11643.surface == 12)
    {
        _12941 = texture0.sample(texture0Smplr, in.uv).xyz;
    }
    else
    {
        _12941 = float3(0.0);
    }
    float3 texel = _12941;
    float3 _12955;
    if (_11643.surface == 12)
    {
        _12955 = texel * _11643.colDiffuse.xyz;
    }
    else
    {
        _12955 = in.tint.xyz;
    }
    float3 base = _12955;
    float paving = 0.0;
    float metal = 0.0;
    int layer = tag(in.tint, _11643) - 32;
    int param_29 = 23;
    bool _12976 = tagged(param_29, in.tint, _11643);
    bool _12983;
    if (!_12976)
    {
        int param_30 = 30;
        _12983 = tagged(param_30, in.tint, _11643);
    }
    else
    {
        _12983 = _12976;
    }
    bool pavingStone = _12983;
    bool leaf = (layer == 12) || (layer == 13);
    Finish finish = Finish{ n, 0.0, 1.0 };
    int param_31 = 16;
    if (tagged(param_31, in.tint, _11643))
    {
        float param_32 = dist;
        float3 param_33 = base;
        Finish param_34 = finish;
        float param_35;
        landscape(param_32, param_33, param_34, param_35, _813, in.offset, noiseMap, noiseMapSmplr, position, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, in.secondary, in.uv);
        base = param_33;
        finish = param_34;
        paving = param_35;
    }
    else
    {
        int param_36 = 17;
        if (tagged(param_36, in.tint, _11643))
        {
            float3 param_37 = base;
            float3 param_38 = n;
            distantGround(param_37, param_38, _813, in.offset, noiseMap, noiseMapSmplr, position, stepX, stepY);
            base = param_37;
        }
        else
        {
            int param_39 = 20;
            if (tagged(param_39, in.tint, _11643))
            {
                float param_40 = dist;
                float3 param_41 = base;
                Finish param_42 = finish;
                street(param_40, param_41, param_42, _813, in.offset, noiseMap, noiseMapSmplr, position, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
                base = param_41;
                finish = param_42;
                paving = 1.0;
            }
            else
            {
                if ((layer >= 0) && (layer <= 13))
                {
                    int param_43 = layer;
                    bool param_44 = bent || (layer == 11);
                    float3 param_45 = base;
                    Finish param_46 = finish;
                    coat(param_43, param_44, param_45, param_46, _813, in.offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
                    base = param_45;
                    finish = param_46;
                }
                else
                {
                    int param_47 = 59;
                    if (tagged(param_47, in.tint, _11643))
                    {
                        bool param_48 = bent;
                        float param_49 = dist;
                        float3 param_50 = base;
                        Finish param_51 = finish;
                        iron(param_48, param_49, param_50, param_51, _813, in.offset, noiseMap, noiseMapSmplr, stepX, stepY, in.secondary, in.uv);
                        base = param_50;
                        finish = param_51;
                    }
                    else
                    {
                        bool _13075 = tag(in.tint, _11643) >= 54;
                        bool _13080;
                        if (_13075)
                        {
                            _13080 = tag(in.tint, _11643) <= 60;
                        }
                        else
                        {
                            _13080 = _13075;
                        }
                        if (_13080)
                        {
                            int param_52 = tag(in.tint, _11643);
                            bool param_53 = bent;
                            float param_54 = dist;
                            float3 param_55 = base;
                            Finish param_56 = finish;
                            patina(param_52, param_53, param_54, param_55, param_56, _813, in.offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, in.secondary, in.uv);
                            base = param_55;
                            finish = param_56;
                        }
                        else
                        {
                            if (pavingStone)
                            {
                                int param_57 = 23;
                                int param_58 = tagged(param_57, in.tint, _11643) ? 6 : 8;
                                bool param_59 = n.y > 0.7200000286102294921875;
                                float3 param_60 = base;
                                Finish param_61 = finish;
                                coat(param_58, param_59, param_60, param_61, _813, in.offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
                                base = param_60;
                                finish = param_61;
                                paving = 1.0;
                            }
                            else
                            {
                                int param_62 = 31;
                                if (tagged(param_62, in.tint, _11643))
                                {
                                    Face param_63 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
                                    float param_64 = 0.829999983310699462890625;
                                    float intact = smoothstep(0.300000011920928955078125, 0.519999980926513671875, noiseOn(param_63, param_64, _813, in.offset, noiseMap, noiseMapSmplr, stepX, stepY).x);
                                    base = mix(float3(0.3400000035762786865234375), base, float3(1.0 - (close * (1.0 - intact))));
                                    paving = 1.0;
                                }
                                else
                                {
                                    int param_65 = 255;
                                    bool _13138 = tagged(param_65, in.tint, _11643);
                                    bool _13144;
                                    if (!_13138)
                                    {
                                        int param_66 = 0;
                                        _13144 = tagged(param_66, in.tint, _11643);
                                    }
                                    else
                                    {
                                        _13144 = _13138;
                                    }
                                    if (_13144)
                                    {
                                        bool param_67 = bent;
                                        float param_68 = close;
                                        float3 param_69 = base;
                                        Finish param_70 = finish;
                                        paint(param_67, param_68, param_69, param_70, _813, in.offset, noiseMap, noiseMapSmplr, stepX, stepY);
                                        base = param_69;
                                        finish = param_70;
                                    }
                                    else
                                    {
                                        int param_71 = 61;
                                        if (tagged(param_71, in.tint, _11643))
                                        {
                                            bool param_72 = bent;
                                            float param_73 = close;
                                            float3 param_74 = base;
                                            Finish param_75 = finish;
                                            float param_76 = metal;
                                            lacquer(param_72, param_73, param_74, param_75, param_76, _813, in.offset, noiseMap, noiseMapSmplr, stepX, stepY);
                                            base = param_74;
                                            finish = param_75;
                                            metal = param_76;
                                        }
                                        else
                                        {
                                            bool _13181 = _11643.surface == 12;
                                            bool _13187;
                                            if (_13181)
                                            {
                                                _13187 = _813.polish > 0.0;
                                            }
                                            else
                                            {
                                                _13187 = _13181;
                                            }
                                            if (_13187)
                                            {
                                                Finish param_77 = finish;
                                                float param_78;
                                                crafted(param_77, param_78, stepX, stepY, in.uv, normalMap, normalMapSmplr, _11643, finishMap, finishMapSmplr);
                                                finish = param_77;
                                                metal = param_78;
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
    int param_79 = 16;
    bool _13198 = tagged(param_79, in.tint, _11643);
    bool _13204;
    if (!_13198)
    {
        int param_80 = 20;
        _13204 = tagged(param_80, in.tint, _11643);
    }
    else
    {
        _13204 = _13198;
    }
    bool _13206 = _13204 || pavingStone;
    bool _13212;
    if (!_13206)
    {
        int param_81 = 31;
        _13212 = tagged(param_81, in.tint, _11643);
    }
    else
    {
        _13212 = _13206;
    }
    bool ground_1 = _13212;
    bool _13216 = ground_1 && (paving > 0.0);
    bool _13222;
    if (_13216)
    {
        _13222 = n.y > 0.7200000286102294921875;
    }
    else
    {
        _13222 = _13216;
    }
    if (_13222)
    {
        int param_82 = 16;
        float _13228;
        if (tagged(param_82, in.tint, _11643))
        {
            _13228 = 1.0 - smoothstep(0.180000007152557373046875, 0.7400000095367431640625, abs(in.uv.x));
        }
        else
        {
            _13228 = 0.0;
        }
        float edge = _13228;
        int param_83 = 31;
        bool _13240 = tagged(param_83, in.tint, _11643);
        bool _13252;
        if (!_13240)
        {
            int param_84 = 16;
            bool _13245 = tagged(param_84, in.tint, _11643);
            bool _13251;
            if (_13245)
            {
                _13251 = in.uv.x < 0.0;
            }
            else
            {
                _13251 = _13245;
            }
            _13252 = _13251;
        }
        else
        {
            _13252 = _13240;
        }
        bool _13264;
        if (!_13252)
        {
            int param_85 = 20;
            bool _13257 = tagged(param_85, in.tint, _11643);
            bool _13263;
            if (_13257)
            {
                _13263 = in.tint.x < 0.60000002384185791015625;
            }
            else
            {
                _13263 = _13257;
            }
            _13264 = _13263;
        }
        else
        {
            _13264 = _13252;
        }
        float traffic = float(_13264);
        int param_86 = 20;
        bool _13271 = tagged(param_86, in.tint, _11643) && (traffic > 0.0);
        bool _13277;
        if (!_13271)
        {
            int param_87 = 31;
            _13277 = tagged(param_87, in.tint, _11643);
        }
        else
        {
            _13277 = _13271;
        }
        bool sealed = _13277;
        float param_88 = dist;
        float param_89 = traffic;
        float param_90 = edge;
        bool param_91 = sealed;
        float3 param_92 = base;
        Finish param_93 = finish;
        wear(param_88, param_89, param_90, param_91, param_92, param_93, _813, in.offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
        base = param_92;
        finish = param_93;
    }
    n = finish.normal;
    float3 param_94 = fast::max(base, float3(0.0));
    base = linear(param_94);
    float3 param_95 = fast::normalize(in.normal);
    float2 around = surroundings(param_95, _813, position, skyVolume, skyVolumeSmplr);
    float open = around.x;
    float2 param_96 = around;
    float param_97 = dist;
    float hollow = finish.open * gorge(param_96, param_97);
    float3 param_98 = fast::normalize(in.normal);
    float visible = sunlight(param_98, _813, in.offset, noiseMap, noiseMapSmplr, position, shadowMap, shadowMapSmplr);
    float gloss = finish.gloss;
    float film = 0.0;
    float3 param_99 = base;
    float param_100 = gloss;
    float param_101 = metal;
    float3 sheen = drySheen(param_99, param_100, param_101, _813);
    bool _13337 = (!submerged(_813)) && ground_1;
    bool _13343;
    if (_13337)
    {
        _13343 = _813.weather.w > 0.004999999888241291046142578125;
    }
    else
    {
        _13343 = _13337;
    }
    bool _13349;
    if (_13343)
    {
        _13349 = n.y > 0.7200000286102294921875;
    }
    else
    {
        _13349 = _13343;
    }
    if (_13349)
    {
        float soak = (_813.weather.w * mix(0.449999988079071044921875, 1.0, paving)) * (1.0 - around.y);
        float3 param_102 = base;
        float3 param_103 = n;
        float param_104 = film;
        float param_105 = soak;
        float param_106 = dist;
        float3 _13372 = wetGround(param_102, param_103, param_104, param_105, param_106, _813, in.offset, noiseMap, noiseMapSmplr, position, stepX, stepY);
        n = param_103;
        film = param_104;
        base = _13372;
        film *= paving;
        gloss = mix(mix(0.449999988079071044921875, gloss, _813.polish), 0.86000001430511474609375, film);
        sheen *= (1.0 - film);
    }
    bool _13389 = !submerged(_813);
    bool _13394;
    if (_13389)
    {
        int param_107 = 16;
        _13394 = tagged(param_107, in.tint, _11643);
    }
    else
    {
        _13394 = _13389;
    }
    bool _13400;
    if (_13394)
    {
        _13400 = in.uv.x > 8.0;
    }
    else
    {
        _13400 = _13394;
    }
    bool _13406;
    if (_13400)
    {
        _13406 = in.secondary.y < (-2.0);
    }
    else
    {
        _13406 = _13400;
    }
    bool _13415;
    if (_13406)
    {
        _13415 = position.y < (in.secondary.y + 0.800000011920928955078125);
    }
    else
    {
        _13415 = _13406;
    }
    if (_13415)
    {
        float param_108 = dist;
        float param_109 = in.secondary.x * smoothstep(8.0, 10.0, in.uv.x);
        float3 param_110 = base;
        float3 param_111 = n;
        float param_112 = film;
        float param_113 = gloss;
        float3 param_114 = sheen;
        washBeach(param_108, param_109, param_110, param_111, param_112, param_113, param_114, _813, in.offset, noiseMap, noiseMapSmplr, position, stepX, stepY, in.secondary);
        base = param_110;
        n = param_111;
        film = param_112;
        gloss = param_113;
        sheen = param_114;
    }
    float3 polished = float3(0.0);
    float3 diffuse = base * (1.0 - metal);
    bool _13452 = _11643.surface == 12;
    bool _13458;
    if (!_13452)
    {
        int param_115 = 61;
        _13458 = tagged(param_115, in.tint, _11643);
    }
    else
    {
        _13458 = _13452;
    }
    bool mirroring = _13458;
    bool _13466;
    if (mirroring)
    {
        _13466 = fast::max(gloss, metal) > 0.0;
    }
    else
    {
        _13466 = mirroring;
    }
    if (_13466)
    {
        float3 param_116 = n;
        float3 param_117 = v;
        float3 param_118 = base;
        float param_119 = gloss;
        float param_120 = metal;
        float param_121 = open;
        polished = softMirror(param_116, param_117, param_118, param_119, param_120, param_121, _813, in.offset, sunLight, domeLight, airLight, zenithLight, position, echoMap, echoMapSmplr, skyVolume, skyVolumeSmplr) * hollow;
    }
    float incidence = fast::max(dot(n, float3(_813.sun)), 0.0);
    if (leaf)
    {
        incidence = (0.7200000286102294921875 * fast::max((dot(n, float3(_813.sun)) + 0.3499999940395355224609375) / 1.35000002384185791015625, 0.0)) + (0.20000000298023223876953125 * powr(fast::max(dot(-v, float3(_813.sun)), 0.0), 3.0));
    }
    float3 param_122 = n;
    float param_123 = open;
    float3 soft = polished + ((diffuse * ambientLight(param_122, param_123, _813, sunLight, domeLight, airLight)) * hollow);
    float3 rgb = soft + (((diffuse * sunLight) * visible) * incidence);
    if (submerged(_813))
    {
        float3 param_124 = n;
        float param_125 = visible;
        rgb *= waterLight(param_124, param_125, _813, in.offset, noiseMap, noiseMapSmplr, position);
    }
    if (film > 0.0)
    {
        float3 ray = reflect(-v, n);
        float3 param_126 = ray;
        float2 param_127 = n.xz * float2(0.100000001490116119384765625, 0.2199999988079071044921875);
        float param_128 = 1.39999997615814208984375 - film;
        float param_129 = dist;
        float3 image = mirror(param_126, param_127, param_128, param_129, _813, in.offset, sunLight, domeLight, airLight, zenithLight, position, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr) * mix(0.3499999940395355224609375, 1.0, open);
        float param_130 = dot(n, v);
        rgb = mix(rgb, image, float3(film * wetFresnel(param_130)));
    }
    if ((film > 0.0) || any(sheen != float3(0.0)))
    {
        float3 param_131 = n;
        float3 param_132 = v;
        float3 param_133 = float3(_813.sun);
        float3 param_134 = sheen;
        float param_135 = film;
        float param_136 = gloss;
        rgb += (((sunLight * visible) * glint(param_131, param_132, param_133, param_134, param_135, param_136)) * 0.039999999105930328369140625);
    }
    int param_137 = 25;
    bool _13610 = tagged(param_137, in.tint, _11643);
    bool _13616;
    if (!_13610)
    {
        int param_138 = 26;
        _13616 = tagged(param_138, in.tint, _11643);
    }
    else
    {
        _13616 = _13610;
    }
    bool furnished = _13616;
    float _13619;
    if (furnished)
    {
        _13619 = 1.0 - smoothstep(13.0, 34.0, dist);
    }
    else
    {
        _13619 = 0.0;
    }
    float amount = _13619;
    if (amount < 1.0)
    {
        float3 param_139 = diffuse;
        float3 param_140 = n;
        float3 param_141 = v;
        float3 param_142 = sheen;
        float param_143 = film;
        float param_144 = gloss;
        float3 lamps = lampLight(param_139, param_140, param_141, param_142, param_143, param_144, position, _10773, _10801, lampShadow, lampShadowSmplr);
        rgb += lamps;
        soft += (lamps * 0.699999988079071044921875);
    }
    float3 dark = rgb;
    int param_145 = 21;
    bool _13657 = tagged(param_145, in.tint, _11643);
    bool _13663;
    if (!_13657)
    {
        int param_146 = 22;
        _13663 = tagged(param_146, in.tint, _11643);
    }
    else
    {
        _13663 = _13657;
    }
    if (_13663 || furnished)
    {
        int param_147 = 22;
        bool _13670 = tagged(param_147, in.tint, _11643);
        bool _13676;
        if (!_13670)
        {
            int param_148 = 26;
            _13676 = tagged(param_148, in.tint, _11643);
        }
        else
        {
            _13676 = _13670;
        }
        bool lit = _13676;
        float night = 1.0 - smoothstep(-0.119999997317790985107421875, 0.100000001490116119384765625, _813.skySun.y);
        if (amount > 0.0)
        {
            float3 param_149 = n;
            float3 param_150 = v;
            float2 param_151 = panePixel;
            bool param_152 = lit;
            float param_153 = night;
            float param_154 = open;
            float param_155 = visible;
            float3 _13701 = room(param_149, param_150, param_151, param_152, param_153, param_154, param_155, _813, sunLight, domeLight, stepX, stepY, in.secondary, in.uv, pen, in.tint);
            rgb = mix(rgb, _13701, float3(amount));
        }
        float3 param_156 = rgb;
        float3 param_157 = n;
        float3 param_158 = v;
        float param_159 = open;
        float param_160 = visible;
        float3 _13715 = paneColor(param_156, param_157, param_158, param_159, param_160, _813, in.offset, sunLight, domeLight, airLight, zenithLight, noiseMap, noiseMapSmplr, stepX, stepY, billowOld, billowOldSmplr, billowNew, billowNewSmplr, echoMap, echoMapSmplr);
        rgb = _13715;
        if (lit && (amount < 1.0))
        {
            rgb += ((roomLight(position) * night) * (1.0 - amount));
        }
    }
    int param_161 = 1;
    if (tagged(param_161, in.tint, _11643))
    {
        float3 param_162 = in.tint.xyz;
        rgb = linear(param_162) * 1.89999997615814208984375;
    }
    int param_163 = 24;
    if (tagged(param_163, in.tint, _11643))
    {
        float3 param_164 = in.tint.xyz;
        rgb = mix(rgb * float3(0.36000001430511474609375, 0.4699999988079071044921875, 0.7200000286102294921875), linear(param_164) * 5.0, float3(_813.skySun.w));
    }
    int param_165 = 63;
    if (tagged(param_165, in.tint, _11643))
    {
        float3 param_166 = in.tint.xyz;
        rgb += (linear(param_166) * (0.119999997317790985107421875 * _813.skySun.w));
    }
    int param_167 = 3;
    if (tagged(param_167, in.tint, _11643))
    {
        float3 param_168 = v;
        float param_169 = dist;
        float param_170 = visible;
        float3 param_171 = float3(0.0350000001490116119384765625, 0.125, 0.115000002086162567138671875);
        float param_172 = 0.550000011920928955078125;
        rgb = waterColor(param_168, param_169, param_170, param_171, param_172, _813, in.offset, sunLight, domeLight, airLight, zenithLight, noiseMap, noiseMapSmplr, position, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr);
    }
    int param_173 = 6;
    if (tagged(param_173, in.tint, _11643))
    {
        float3 param_174 = v;
        float param_175 = dist;
        float param_176 = visible;
        float3 param_177 = float3(0.01200000010430812835693359375, 0.07500000298023223876953125, 0.0949999988079071044921875);
        float param_178 = 1.0;
        rgb = waterColor(param_174, param_175, param_176, param_177, param_178, _813, in.offset, sunLight, domeLight, airLight, zenithLight, noiseMap, noiseMapSmplr, position, echoMap, echoMapSmplr, reflectionMap, reflectionMapSmplr);
    }
    if (_11643.surface == 12)
    {
        float3 param_179 = texel;
        rgb += ((linear(param_179) * float3(_11643.glow)) * (_813.emission * _813.skySun.w));
    }
    float3 param_180 = diffuse;
    float3 param_181 = dark;
    float3 param_182 = rgb;
    diffuse = withoutGlow(param_180, param_181, param_182);
    bool _13825 = _11643.surface == 12;
    bool _13829;
    if (_13825)
    {
        _13829 = onGlass(_813, in.offset);
    }
    else
    {
        _13829 = _13825;
    }
    if (_13829)
    {
        float4 seen = lookingGlass(_813, in.offset, reflectionMap, reflectionMapSmplr);
        rgb = mix(rgb, seen.xyz, float3(seen.w));
        soft *= (1.0 - seen.w);
        diffuse *= (1.0 - seen.w);
    }
    bool _13852 = dist < 11.0;
    bool _13858;
    if (_13852)
    {
        _13858 = n.y > 0.64999997615814208984375;
    }
    else
    {
        _13858 = _13852;
    }
    if (_13858)
    {
        float param_183 = dist;
        float planted = contactShade(param_183, _813, position);
        rgb *= planted;
        soft *= planted;
    }
    float param_184 = dist;
    float3 haze = hazeAt(param_184, _813, position);
    float3 param_185 = ((diffuse * hollow) * (1.0 - amount)) * (float3(1.0) - haze);
    float param_186 = 1.0;
    recordAlbedo(param_185, param_186, out.finalAlbedo);
    float3 param_187 = -v;
    float3 param_188 = mix(rgb, airColor(param_187, _813, sunLight, airLight), haze);
    float3 param_189 = soft * (float3(1.0) - haze);
    out.finalColor = collected(param_188, param_189, _813);
    return out;
}
