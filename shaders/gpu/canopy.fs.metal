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
    float shadowDetail;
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
    float4 contact[64];
};

struct Cells
{
    uint4 lampCells[1];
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
    float spare;
};

struct Lamps
{
    float4 lampGrid[2];
    Lamp lamp[255];
};

struct Draw
{
    float4 colDiffuse;
    packed_float3 glow;
    int surface;
    float4 body;
};

constant spvUnsafeArray<float, 14> _1418 = spvUnsafeArray<float, 14>({ 0.550000011920928955078125, 0.5, 0.800000011920928955078125, 0.3300000131130218505859375, 0.2800000011920928955078125, 0.62000000476837158203125, 0.4199999868869781494140625, 0.5, 0.5, 0.4199999868869781494140625, 0.62000000476837158203125, 0.699999988079071044921875, 0.449999988079071044921875, 0.550000011920928955078125 });

struct rpc_main_out
{
    float4 finalColor [[color(0)]];
};

struct rpc_main_in
{
    float3 offset [[user(locn0)]];
    float3 normal [[user(locn1)]];
    float4 tint [[user(locn2)]];
    float2 uv [[user(locn3)]];
    float2 secondary [[user(locn4)]];
};

static inline __attribute__((always_inline))
float3 sunColor(constant Frame& _654)
{
    float height = fast::max(_654.skySun.y, 0.0);
    float path = (1.0 / (height + (0.02500000037252902984619140625 * exp((-11.0) * height)))) - 1.0;
    float3 day = float3(3.0, 2.8599998950958251953125, 2.61999988555908203125) * exp(float3(0.039999999105930328369140625, 0.087999999523162841796875, 0.185000002384185791015625) * (-path));
    float3 key = (day * smoothstep(0.0, 0.07500000298023223876953125, _654.skySun.y)) + (float3(0.0540000014007091522216796875, 0.082999996840953826904296875, 0.14200000464916229248046875) * smoothstep(0.0, 0.14000000059604644775390625, -_654.skySun.y));
    return (key * (1.0 - (0.949999988079071044921875 * _654.weather.x))) * (1.0 - (0.75 * _654.weather.z));
}

static inline __attribute__((always_inline))
float daylight(constant Frame& _654)
{
    return smoothstep(-0.1500000059604644775390625, 0.20999999344348907470703125, _654.skySun.y);
}

static inline __attribute__((always_inline))
float dusk(constant Frame& _654)
{
    return (1.0 - smoothstep(0.0, 0.4600000083446502685546875, abs(_654.skySun.y))) * (1.0 - _654.weather.x);
}

static inline __attribute__((always_inline))
float3 domeColor(constant Frame& _654)
{
    float day = daylight(_654);
    float3 clear = mix(float3(0.0280000008642673492431640625, 0.0439999997615814208984375, 0.09399999678134918212890625), float3(0.449999988079071044921875, 0.5299999713897705078125, 0.660000026226043701171875), float3(day)) + (float3(0.104999996721744537353515625, 0.02999999932944774627685546875, 0.01200000010430812835693359375) * dusk(_654));
    float3 cover = mix(float3(0.04500000178813934326171875, 0.056000001728534698486328125, 0.07999999821186065673828125), float3(0.7200000286102294921875, 0.7599999904632568359375, 0.819999992847442626953125), float3(day));
    return mix(clear, cover, float3(fast::max(_654.weather.x, 0.699999988079071044921875 * _654.weather.z))) * (1.0 - (0.2199999988079071044921875 * _654.weather.y));
}

static inline __attribute__((always_inline))
float3 horizonColor(constant Frame& _654)
{
    float day = daylight(_654);
    float3 clear = mix(float3(0.00650000013411045074462890625, 0.01200000010430812835693359375, 0.02899999916553497314453125), float3(0.579999983310699462890625, 0.920000016689300537109375, 1.2799999713897705078125), float3(day)) + ((float3(0.4199999868869781494140625, 0.100000001490116119384765625, -0.1599999964237213134765625) * dusk(_654)) * day);
    float3 cover = mix(float3(0.008000000379979610443115234375, 0.010999999940395355224609375, 0.0170000009238719940185546875), float3(0.569999992847442626953125, 0.62999999523162841796875, 0.680000007152557373046875), float3(day));
    return mix(clear, cover, float3(fast::clamp((_654.weather.x * 0.85000002384185791015625) + (_654.weather.z * 0.5), 0.0, 1.0))) * (1.0 - (0.25 * _654.weather.y));
}

static inline __attribute__((always_inline))
float3 zenithColor(constant Frame& _654)
{
    float3 clear = mix(float3(0.001599999959580600261688232421875, 0.00319999991916120052337646484375, 0.011500000022351741790771484375), float3(0.02999999932944774627685546875, 0.2150000035762786865234375, 0.7400000095367431640625), float3(daylight(_654)));
    return mix(clear, horizonColor(_654) * 0.89999997615814208984375, float3(fast::max(smoothstep(0.3499999940395355224609375, 1.0, _654.weather.x), 0.800000011920928955078125 * _654.weather.z)));
}

static inline __attribute__((always_inline))
void setDaylight(constant Frame& _654, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& zenithLight)
{
    sunLight = sunColor(_654);
    domeLight = domeColor(_654);
    airLight = horizonColor(_654);
    zenithLight = zenithColor(_654);
}

static inline __attribute__((always_inline))
int tag(thread float4& tint)
{
    return (tint.w < 0.17450980842113494873046875) ? 44 : 45;
}

static inline __attribute__((always_inline))
bool tagged(thread const int& value, thread float4& tint)
{
    return tag(tint) == value;
}

static inline __attribute__((always_inline))
float3 airColor(thread const float3& ray, constant Frame& _654, thread float3& sunLight, thread float3& airLight)
{
    float toward = fast::max(dot(ray, _654.skySun.xyz), 0.0);
    float glow = (0.054999999701976776123046875 * powr(toward, 5.0)) + (0.12999999523162841796875 * powr(toward, 40.0));
    return airLight + ((sunLight * glow) * daylight(_654));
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
float cloudAt(thread const float2& p, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float bank = noiseMap.sample(noiseMapSmplr, (p * 0.046999998390674591064453125)).x;
    float2 drift = p + float2(0.550000011920928955078125 * (bank - 0.5));
    float heap = noiseMap.sample(noiseMapSmplr, ((drift * 0.1019999980926513671875) + float2(0.310000002384185791015625))).x;
    float billow = abs((2.0 * noiseMap.sample(noiseMapSmplr, ((drift * 0.09399999678134918212890625) - float2(0.17000000178813934326171875))).w) - 1.0);
    float wisp = noiseMap.sample(noiseMapSmplr, ((drift * 0.38999998569488525390625) + float2(0.62999999523162841796875))).w;
    return (((0.5 * bank) + (0.3400000035762786865234375 * heap)) + (0.17000000178813934326171875 * billow)) + (0.100000001490116119384765625 * wisp);
}

static inline __attribute__((always_inline))
float4 cloudColor(thread const float3& ray, thread const float& toward, constant Frame& _654, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float2 p = ((ray.xz * (1.5499999523162841796875 / (ray.y + 0.100000001490116119384765625))) + (float2(_654.eye[0], _654.eye[2]) * 0.00120000005699694156646728515625)) + (float2(0.006000000052154064178466796875, 0.00200000009499490261077880859375) * _654.time);
    float2 param = p;
    float density = cloudAt(param, noiseMap, noiseMapSmplr);
    float threshold = mix(0.555000007152557373046875, 0.300000011920928955078125, _654.weather.x);
    float cover = smoothstep(threshold - 0.00999999977648258209228515625, threshold + 0.12999999523162841796875, density);
    cover = mix(cover, 1.0, smoothstep(0.550000011920928955078125, 1.0, _654.weather.x));
    float2 lit = fast::normalize(_654.skySun.xz + float2(9.9999997473787516355514526367188e-05)) * 0.3400000035762786865234375;
    float2 param_1 = p + lit;
    float shade = 1.0 - exp((-1.5) * fast::max(((cloudAt(param_1, noiseMap, noiseMapSmplr) - threshold) * 5.19999980926513671875) + (0.449999988079071044921875 * cover), 0.0));
    float rim = powr(toward, 9.0) * (1.0 - cover);
    float3 body = (domeLight * mix(1.0499999523162841796875, 0.519999980926513671875, shade)) + (airLight * 0.300000011920928955078125);
    float3 direct = sunLight * ((0.4000000059604644775390625 * (1.0 - (0.819999992847442626953125 * shade))) + (1.10000002384185791015625 * rim));
    float3 overcast = (airLight * (0.800000011920928955078125 + (1.0499999523162841796875 * (density - 0.449999988079071044921875)))) * (1.0 - (0.180000007152557373046875 * _654.weather.y));
    body = (body + direct) * mix(0.550000011920928955078125, 1.0, daylight(_654));
    return float4(mix(body, overcast, float3(smoothstep(0.550000011920928955078125, 1.0, _654.weather.x))), cover);
}

static inline __attribute__((always_inline))
float3 skyColor(thread const float3& ray, constant Frame& _654, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& zenithLight, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float3 param = ray;
    float3 air = airColor(param, _654, sunLight, airLight);
    if (ray.y <= 0.0)
    {
        return air;
    }
    float day = daylight(_654);
    float toward = fast::max(dot(ray, _654.skySun.xyz), 0.0);
    float lunar = fast::max(-dot(ray, _654.skySun.xyz), 0.0);
    float3 sky = mix(air, zenithLight, float3(1.0 - exp((-4.0) * ray.y)));
    sky += (((float3(0.550000011920928955078125, 0.1599999964237213134765625, 0.02999999932944774627685546875) * dusk(_654)) * powr(toward, 3.0)) * exp((-4.5) * ray.y));
    if (day < 0.5)
    {
        float3 param_1 = ray;
        sky += float3((((1.0 - (2.0 * day)) * 0.699999988079071044921875) * stars(param_1)) * smoothstep(0.0599999986588954925537109375, 0.37999999523162841796875, ray.y));
    }
    sky += ((sunLight * day) * ((0.0500000007450580596923828125 * powr(toward, 24.0)) + (0.4199999868869781494140625 * powr(toward, 420.0))));
    sky += (((sunLight * day) * 14.0) * smoothstep(0.999859988689422607421875, 0.999949991703033447265625, toward));
    sky += (float3(0.62000000476837158203125, 0.7200000286102294921875, 0.86000001430511474609375) * ((0.0500000007450580596923828125 * powr(lunar, 90.0)) + smoothstep(0.99971997737884521484375, 0.9998400211334228515625, lunar)));
    float3 param_2 = ray;
    float param_3 = toward;
    float4 cloud = cloudColor(param_2, param_3, _654, sunLight, domeLight, airLight, noiseMap, noiseMapSmplr);
    sky = mix(sky, cloud.xyz, float3(cloud.w * smoothstep(0.004999999888241291046142578125, 0.10999999940395355224609375, ray.y)));
    return mix(sky, air, float3(fast::max(_654.weather.z * 0.85000002384185791015625, exp((-32.0) * ray.y))));
}

static inline __attribute__((always_inline))
float3 display(thread const float3& light)
{
    float3 x = light * 1.08000004291534423828125;
    float peak = fast::max(fast::max(x.x, x.y), fast::max(x.z, 9.9999997473787516355514526367188e-05));
    return sqrt(mix(x * ((1.0 - exp(-peak)) / peak), float3(1.0) - exp(-x), float3(0.4000000059604644775390625)));
}

static inline __attribute__((always_inline))
float3 exposed(thread const float3& light, constant Frame& _654)
{
    float3 _660;
    if (_654.linearTarget > 0.0)
    {
        _660 = light;
    }
    else
    {
        float3 param = light;
        _660 = display(param);
    }
    return _660;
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
    float _630;
    if (abs(span) < 0.00200000009499490261077880859375)
    {
        _630 = cover;
    }
    else
    {
        _630 = fast::clamp((light.z - light.x) / span, 0.0, 1.0);
    }
    return _630;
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
float4 developed(thread const float3& shown, thread float& cover, thread const float3& air, constant Frame& _654)
{
    if (_654.linearTarget == 0.0)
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
float4 rainColor(constant Frame& _654, thread float3& domeLight, thread float3& airLight, thread float3& offset, thread float2& uv, thread float2& secondary)
{
    float dist = length(offset);
    float fade = smoothstep(0.800000011920928955078125, 2.400000095367431640625, dist) * (1.0 - smoothstep(7.0, 14.0, dist));
    float density = smoothstep(secondary.y * 0.7400000095367431640625, (secondary.y * 0.7400000095367431640625) + 0.2599999904632568359375, _654.weather.y);
    float alpha = (((1.0 - (uv.y * 0.839999973773956298828125)) * fade) * density) * (0.180000007152557373046875 + (secondary.x * 0.23999999463558197021484375));
    float3 param = (domeLight * 1.5) + float3(0.0199999995529651641845703125);
    float3 param_1 = display(param);
    float param_2 = alpha;
    float3 param_3 = airLight;
    float4 _5202 = developed(param_1, param_2, param_3, _654);
    return _5202;
}

static inline __attribute__((always_inline))
float2 along(thread const Face& face, thread const float3& p)
{
    return float2(dot(p, face.side), dot(p, face.up));
}

static inline __attribute__((always_inline))
float2 tiled(thread const float2& near, thread const float2& start, thread const float& scale)
{
    return (near * scale) + fract(start * scale);
}

static inline __attribute__((always_inline))
float4 noiseOn(thread const Face& face, thread const float& scale, constant Frame& _654, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    Face param = face;
    float3 param_1 = offset;
    Face param_2 = face;
    float3 param_3 = float3(_654.origin);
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
Grain material(thread const int& layer, thread const Face& face, thread const float2& shift, constant Frame& _654, thread float3& offset, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr)
{
    float scale = _1418[layer];
    Face param = face;
    float3 param_1 = offset;
    Face param_2 = face;
    float3 param_3 = float3(_654.origin);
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
    float4 texel = materialMap.sample(materialMapSmplr, at.xy, uint(rint(at.z)), gradient2d(dx, dy));
    float4 relief = reliefMap.sample(reliefMapSmplr, at.xy, uint(rint(at.z)), gradient2d(dx, dy));
    float3 _1488 = float3(0.5, 0.5, float(layer));
    float3 mean = materialMap.sample(materialMapSmplr, _1488.xy, uint(rint(_1488.z)), level(16.0)).xyz;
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
void slabs(thread float2& grid, thread const float& near, thread const float& pixel, thread float3& color, thread Finish& finish, constant Frame& _654, thread float3& offset, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr)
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
    Grain param_5 = material(param_2, param_3, param_4, _654, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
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
void openGround(thread const float& dist, thread float3& color, thread Finish& finish, constant Frame& _654, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr)
{
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = 0.00669999979436397552490234375;
    float4 broad = noiseOn(param, param_1, _654, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_2 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_3 = 0.041000001132488250732421875;
    float4 patches = noiseOn(param_2, param_3, _654, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    float green = smoothstep(0.00999999977648258209228515625, 0.0900000035762786865234375, color.y - fast::max(color.x, color.z));
    float steep = smoothstep(0.86000001430511474609375, 0.660000026226043701171875, finish.normal.y);
    float3 param_4 = color;
    float param_5 = steep;
    float param_6 = patches.w - 0.5;
    int layer = groundLayer(param_4, param_5, param_6);
    float dry = smoothstep(0.4199999868869781494140625, 0.660000026226043701171875, (0.550000011920928955078125 * broad.x) + (0.449999988079071044921875 * patches.x));
    bool _1974 = color.x > color.y;
    bool _1980;
    if (_1974)
    {
        _1980 = color.z < 0.5;
    }
    else
    {
        _1980 = _1974;
    }
    if (_1980)
    {
        float row = dot(offset.xz, float2(3.4300000667572021484375, -0.64999997615814208984375)) + mod(dot(float2(_654.origin[0], _654.origin[2]), float2(3.4300000667572021484375, -0.64999997615814208984375)), 6.283185482025146484375);
        float fade = 1.0 - smoothstep(40.0, 115.0, dist);
        color *= (1.0 + ((0.12999999523162841796875 * sin(row)) * fade));
        finish.normal = fast::normalize(finish.normal + ((float3(0.17000000178813934326171875, 0.0, -0.02999999932944774627685546875) * cos(row)) * fade));
    }
    color *= mix(float3(1.0), mix(float3(0.930000007152557373046875, 0.930000007152557373046875, 0.89999997615814208984375), float3(1.10000002384185791015625, 1.019999980926513671875, 0.86000001430511474609375), float3(dry)), float3(green));
    color *= ((1.0 + (0.2599999904632568359375 * (broad.w - 0.5))) + (0.20000000298023223876953125 * (patches.w - 0.5)));
    int param_7 = layer;
    Face param_8 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float2 param_9 = float2(0.0);
    Grain param_10 = material(param_7, param_8, param_9, _654, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
    Face param_11 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float3 param_12 = color;
    Finish param_13 = finish;
    apply(param_10, param_11, param_12, param_13);
    color = param_12;
    finish = param_13;
    finish.gloss *= (1.0 - green);
}

static inline __attribute__((always_inline))
void asphalt(thread const float& wheel, thread const float& near, thread float3& color, thread Finish& finish, constant Frame& _654, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr)
{
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = 0.02300000004470348358154296875;
    float patches = noiseOn(param, param_1, _654, offset, noiseMap, noiseMapSmplr, stepX, stepY).w - 0.5;
    color = mix(color, float3(dot(color, float3(0.333000004291534423828125))), float3(0.5)) * float3(0.959999978542327880859375, 0.949999988079071044921875, 0.930000007152557373046875);
    color *= ((1.0 + (0.2199999988079071044921875 * patches)) + (0.0599999986588954925537109375 * wheel));
    int param_2 = 5;
    Face param_3 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float2 param_4 = float2(0.0);
    Grain param_5 = material(param_2, param_3, param_4, _654, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
    Face param_6 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float3 param_7 = color;
    Finish param_8 = finish;
    apply(param_5, param_6, param_7, param_8);
    color = param_7;
    finish = param_8;
}

static inline __attribute__((always_inline))
float stripe(thread const float& from, thread const float& halfWidth, thread const float& pixel)
{
    return 1.0 - smoothstep(halfWidth - pixel, halfWidth + pixel, abs(from));
}

static inline __attribute__((always_inline))
void landscape(thread const float& dist, thread float3& color, thread Finish& finish, thread float& paving, constant Frame& _654, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr, thread float2& uv, thread float2& secondary, thread float3& position)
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
        bool _2128 = color.x > 0.689999997615814208984375;
        bool _2134;
        if (_2128)
        {
            _2134 = color.y > 0.62000000476837158203125;
        }
        else
        {
            _2134 = _2128;
        }
        bool _2141;
        if (_2134)
        {
            _2141 = color.z > 0.63999998569488525390625;
        }
        else
        {
            _2141 = _2134;
        }
        bool town = _2141;
        if (town)
        {
            Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
            float param_1 = 0.046999998390674591064453125;
            color *= (1.0 + (0.20000000298023223876953125 * (noiseOn(param, param_1, _654, offset, noiseMap, noiseMapSmplr, stepX, stepY).x - 0.5)));
            float2 param_2 = position.xz * float2(1.0, 1.60000002384185791015625);
            float param_3 = near;
            float param_4 = pixel;
            float3 param_5 = color;
            Finish param_6 = finish;
            slabs(param_2, param_3, param_4, param_5, param_6, _654, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
            color = param_5;
            finish = param_6;
            paving = 1.0;
        }
        else
        {
            float param_7 = dist;
            float3 param_8 = color;
            Finish param_9 = finish;
            openGround(param_7, param_8, param_9, _654, offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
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
            Grain stones = material(param_10, param_11, param_12, _654, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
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
    asphalt(param_16, param_17, param_18, param_19, _654, offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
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
        marking *= (0.800000011920928955078125 + (0.3499999940395355224609375 * smoothstep(0.300000011920928955078125, 0.550000011920928955078125, noiseOn(param_29, param_30, _654, offset, noiseMap, noiseMapSmplr, stepX, stepY).x)));
    }
    deck = mix(deck, float3(0.87999999523162841796875, 0.87000000476837158203125, 0.790000021457672119140625), float3(fast::min(marking, 0.939999997615814208984375)));
    color = mix(color, deck, float3(cover));
    finish = Finish{ fast::normalize(mix(finish.normal, flatFinish.normal, float3(cover))), mix(finish.gloss, flatFinish.gloss, cover), mix(finish.open, flatFinish.open, cover) };
}

static inline __attribute__((always_inline))
void street(thread const float& dist, thread float3& color, thread Finish& finish, constant Frame& _654, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr, thread float3& position)
{
    float near = 1.0 - smoothstep(18.0, 60.0, dist);
    float2 p = position.xz;
    if (color.x < 0.60000002384185791015625)
    {
        float track = abs(abs(mod(p.y + 11.5, 48.0) - 24.0) - 1.559999942779541015625);
        float param = 1.0 - smoothstep(0.100000001490116119384765625, 0.5, abs(track - 0.7599999904632568359375));
        float param_1 = near;
        float3 param_2 = color;
        Finish param_3 = finish;
        asphalt(param, param_1, param_2, param_3, _654, offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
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
    Grain param_9 = material(param_6, param_7, param_8, _654, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
    Face param_10 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float3 param_11 = color;
    Finish param_12 = finish;
    apply(param_9, param_10, param_11, param_12);
    color = param_11;
    finish = param_12;
    finish.normal = fast::normalize(finish.normal + ((float3(tone.x, 0.0, tone.y) * near) * 0.017999999225139617919921875));
    Face param_13 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_14 = 0.071000002324581146240234375;
    color *= ((0.9700000286102294921875 + (0.300000011920928955078125 * (noiseOn(param_13, param_14, _654, offset, noiseMap, noiseMapSmplr, stepX, stepY).x - 0.5))) + ((near * 0.12999999523162841796875) * tone.x));
}

static inline __attribute__((always_inline))
Face faceOf(thread float3& n, thread const bool& bent)
{
    float3 a = abs(n);
    bool _1283 = a.y > 0.999000012874603271484375;
    bool _1299;
    if (!_1283)
    {
        bool _1298;
        if (bent)
        {
            _1298 = a.y > fast::max(a.x, a.z);
        }
        else
        {
            _1298 = bent;
        }
        _1299 = _1298;
    }
    else
    {
        _1299 = _1283;
    }
    if (_1299)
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
void canopy(thread const int& layer, thread const float& distanceToEye, thread const float3& view, thread float3& color, thread Finish& finish, constant Frame& _654, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr, thread float2& uv)
{
    float3 param = fast::normalize(cross(stepX, stepY));
    bool param_1 = true;
    Face _1579 = faceOf(param, param_1);
    Face face = _1579;
    int param_2 = layer;
    Face param_3 = face;
    float2 param_4 = float2(0.0);
    Grain leaves = material(param_2, param_3, param_4, _654, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
    Face param_5 = face;
    float param_6 = 0.709999978542327880859375;
    float4 group = noiseOn(param_5, param_6, _654, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    float rim = 1.0 - abs(dot(finish.normal, view));
    float3 bary = float3(uv, (1.0 - uv.x) - uv.y);
    float corner = smoothstep(0.3499999940395355224609375, 0.87999999523162841796875, dot(bary, bary));
    float _1624;
    if (layer == 12)
    {
        _1624 = (0.37000000476837158203125 + (0.189999997615814208984375 * rim)) + (0.75 * corner);
    }
    else
    {
        _1624 = (0.115000002086162567138671875 + (0.064000003039836883544921875 * rim)) + (0.4000000059604644775390625 * corner);
    }
    float opening = _1624;
    opening += (((layer == 12) ? 0.3499999940395355224609375 : 0.2199999988079071044921875) * (group.x - 0.5));
    float fade = 1.0 - smoothstep(24.0, 89.0, distanceToEye);
    if (leaves.height < (opening * fade))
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
    color *= (0.910000026226043701171875 + (0.25 * group.y));
}

static inline __attribute__((always_inline))
void coat(thread const int& layer, thread const bool& bent, thread float3& color, thread Finish& finish, constant Frame& _654, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr)
{
    float3 param = finish.normal;
    bool param_1 = bent;
    Face _1541 = faceOf(param, param_1);
    Face face = _1541;
    int param_2 = layer;
    Face param_3 = face;
    float2 param_4 = float2(0.0);
    Grain param_5 = material(param_2, param_3, param_4, _654, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
    Face param_6 = face;
    float3 param_7 = color;
    Finish param_8 = finish;
    apply(param_5, param_6, param_7, param_8);
    color = param_7;
    finish = param_8;
    Face param_9 = face;
    float param_10 = 0.0529999993741512298583984375;
    color *= (1.0 + (0.23999999463558197021484375 * (noiseOn(param_9, param_10, _654, offset, noiseMap, noiseMapSmplr, stepX, stepY).x - 0.5)));
}

static inline __attribute__((always_inline))
void paint(thread const bool& bent, thread const float& near, thread float3& color, thread Finish& finish, constant Frame& _654, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    float3 param = finish.normal;
    bool param_1 = bent;
    Face _1693 = faceOf(param, param_1);
    Face face = _1693;
    Face param_2 = face;
    float param_3 = 0.0610000006854534149169921875;
    float4 broad = noiseOn(param_2, param_3, _654, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_4 = face;
    float param_5 = 0.5299999713897705078125;
    float4 fine = noiseOn(param_4, param_5, _654, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    color *= ((1.0 + (0.100000001490116119384765625 * (broad.x - 0.5))) + (near * ((0.070000000298023223876953125 * (fine.w - 0.5)) + (0.0500000007450580596923828125 * (fine.y - 0.5)))));
    finish.gloss = 0.23999999463558197021484375;
}

static inline __attribute__((always_inline))
float3 mapped(thread const float3& n, thread float3& stepX, thread float3& stepY, thread float2& uv, texture2d<float> normalMap, sampler normalMapSmplr, constant Draw& _6083)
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
    float2 slope = ((texel.xy * _6083.body.z) * sign(dot(cross(stepX, stepY), n))) * rsqrt(size);
    return fast::normalize(((right * slope.x) - (down * slope.y)) + (n * texel.z));
}

static inline __attribute__((always_inline))
void crafted(thread Finish& finish, thread float& metal, thread float3& stepX, thread float3& stepY, thread float2& uv, texture2d<float> normalMap, sampler normalMapSmplr, constant Draw& _6083, texture2d<float> finishMap, sampler finishMapSmplr)
{
    float3 share = finishMap.sample(finishMapSmplr, uv).xyz;
    metal = _6083.body.y * share.z;
    finish.gloss = 1.0 - (_6083.body.x * share.y);
    finish.open = mix(1.0, share.x, _6083.body.w);
    if (_6083.body.z > 0.0)
    {
        float3 param = finish.normal;
        finish.normal = mapped(param, stepX, stepY, uv, normalMap, normalMapSmplr, _6083);
    }
}

static inline __attribute__((always_inline))
float3 linear(thread const float3& color)
{
    return color * ((color * ((color * 0.305306017398834228515625) + float3(0.6821711063385009765625))) + float3(0.01252287812530994415283203125));
}

static inline __attribute__((always_inline))
float2 surroundings(thread const float3& n, constant Frame& _654, thread float3& position, texture3d<float> skyVolume, sampler skyVolumeSmplr)
{
    if (_654.skylight.w == 0.0)
    {
        return float2(1.0, 0.0);
    }
    float3 cell = ((position - _654.skylight.xyz) + (n * 1.2000000476837158203125)) / float3(1.5);
    float3 q = cell.xzy / float3(96.0, 96.0, 20.0);
    float3 border = fast::min(q, float3(1.0) - q) * float3(8.0, 8.0, 10.0);
    float inside = fast::clamp(fast::min(fast::min(border.x, border.y), border.z), 0.0, 1.0);
    return mix(float2(1.0, 0.0), skyVolume.sample(skyVolumeSmplr, q).xy, float2(inside));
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
    float2 _942 = renderUV(param);
    q.x = _942.x;
    q.y = _942.y;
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
        float4 _1075 = float4(x.x, y[j], layer, q.z);
        float4 _1087 = float4(x.y, y[j], layer, q.z);
        float4 _1099 = float4(x.z, y[j], layer, q.z);
        float3 row = float3(spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _1075.xy, uint(rint(_1075.z)), _1075.w), spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _1087.xy, uint(rint(_1087.z)), _1087.w), spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _1099.xy, uint(rint(_1099.z)), _1099.w));
        sum += (wy[j] * dot(row, wx));
    }
    return sum / 144.0;
}

static inline __attribute__((always_inline))
float sunlight(thread const float3& n, constant Frame& _654, texture2d_array<float> shadowMap, sampler shadowMapSmplr, thread float3& offset)
{
    float light = 0.0;
    float open = 1.0;
    for (int i = 0; (i < 3) && (open > 0.0040000001899898052215576171875); i++)
    {
        float4 scale = _654.cascade[i];
        if (scale.w == 0.0)
        {
            continue;
        }
        float3 q = (_654.shadowMatrix[i] * float4(offset + ((n * scale.x) * 1.5), 1.0)).xyz;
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
        float _1210 = tent(param, param_1, param_2, shadowMap, shadowMapSmplr);
        light += (share * _1210);
        open -= share;
    }
    return light + open;
}

static inline __attribute__((always_inline))
float3 drySheen(thread const float3& base, thread const float& gloss, thread const float& metal, constant Frame& _654)
{
    return mix(float3(1.0), base * 25.0, float3(metal)) * (_654.polish * smoothstep(0.039999999105930328369140625, 0.300000011920928955078125, gloss));
}

static inline __attribute__((always_inline))
float2 ground(thread const float& scale, constant Frame& _654, thread float3& offset)
{
    float2 param = offset.xz;
    float2 param_1 = float2(_654.origin[0], _654.origin[2]);
    float param_2 = scale;
    return tiled(param, param_1, param_2);
}

static inline __attribute__((always_inline))
float2 rings(thread const float& scale, thread const float& seed, constant Frame& _654, thread float3& offset)
{
    float param = scale;
    float2 p = ground(param, _654, offset);
    float2 cell = floor(p) + floor(float2(_654.origin[0], _654.origin[2]) * scale);
    float2 param_1 = cell + float2(seed);
    float phase = (_654.time * 1.14999997615814208984375) + grain(param_1);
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
float3 wetGround(thread const float3& color, thread float3& n, thread float& film, thread const float& soak, thread const float& dist, constant Frame& _654, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = 0.05200000107288360595703125;
    Face param_2 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_3 = 0.17000000178813934326171875;
    float pool = (0.699999988079071044921875 * noiseOn(param, param_1, _654, offset, noiseMap, noiseMapSmplr, stepX, stepY).x) + (0.300000011920928955078125 * noiseOn(param_2, param_3, _654, offset, noiseMap, noiseMapSmplr, stepX, stepY).w);
    float puddle = smoothstep(0.4699999988079071044921875, 0.550000011920928955078125, pool) * smoothstep(0.3499999940395355224609375, 1.0, soak);
    film = soak * mix(0.60000002384185791015625, 1.0, puddle);
    float2 slope = float2(0.0);
    float close = 1.0 - smoothstep(9.0, 22.0, dist);
    if ((_654.weather.y > 0.0199999995529651641845703125) && (close > 0.0))
    {
        float param_4 = 3.099999904632568359375;
        float param_5 = 0.0;
        float param_6 = 4.30000019073486328125;
        float param_7 = 19.0;
        slope += (((((rings(param_4, param_5, _654, offset) + rings(param_6, param_7, _654, offset)) * 0.085000000894069671630859375) * close) * _654.weather.y) * (0.25 + (0.75 * puddle)));
    }
    n = fast::normalize(mix(n, float3(0.0, 1.0, 0.0), float3(0.89999997615814208984375 * puddle)) + float3(slope.x, 0.0, slope.y));
    return color * mix(1.0, 0.4600000083446502685546875, soak);
}

static inline __attribute__((always_inline))
float3 ambientLight(thread const float3& n, thread const float& open, constant Frame& _654, thread float3& sunLight, thread float3& domeLight, thread float3& airLight)
{
    float3 ground_1 = float3(0.23000000417232513427734375, 0.20000000298023223876953125, 0.1599999964237213134765625) * (domeLight + ((sunLight * 0.550000011920928955078125) * fast::max(_654.sun[1u], 0.0)));
    float3 outside = mix(ground_1, domeLight, float3(0.5 + (0.5 * n.y)));
    float2 side = fast::normalize(float2(_654.sun[0], _654.sun[2]) + float2(9.9999997473787516355514526367188e-05));
    outside += (((sunLight * 0.0599999986588954925537109375) + (airLight * 0.07999999821186065673828125)) * fast::max(dot(n.xz, side), 0.0));
    float3 indoor = ((domeLight * 0.4600000083446502685546875) + (sunLight * 0.0949999988079071044921875)) * (0.86000001430511474609375 + (0.14000000059604644775390625 * n.y));
    return mix(indoor, outside, float3(open));
}

static inline __attribute__((always_inline))
float3 opposite(thread const float3& sky, thread const float3& ray, thread const float& town, thread float3& sunLight, thread float3& domeLight)
{
    float3 walls = (domeLight * 0.300000011920928955078125) + (sunLight * 0.100000001490116119384765625);
    return mix(sky, walls, float3(town * (1.0 - smoothstep(0.0199999995529651641845703125, 0.20000000298023223876953125, ray.y))));
}

static inline __attribute__((always_inline))
float3 skyMirror(thread const float3& ray, thread const float& town, constant Frame& _654, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& zenithLight)
{
    float3 param = ray;
    float3 param_1 = mix(airColor(param, _654, sunLight, airLight), zenithLight, float3(1.0 - exp((-4.0) * fast::max(ray.y, 0.0))));
    float3 param_2 = ray;
    float param_3 = town;
    return opposite(param_1, param_2, param_3, sunLight, domeLight);
}

static inline __attribute__((always_inline))
float3 softMirror(thread const float3& n, thread const float3& v, thread const float3& base, thread const float& gloss, thread const float& metal, thread const float& open, constant Frame& _654, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& zenithLight)
{
    float3 ray = reflect(-v, n);
    float3 front = mix(float3(0.039999999105930328369140625), base, float3(metal));
    float edge = 1.0 - fast::clamp(dot(n, v), 0.0, 1.0);
    float3 fresnel = front + ((fast::max(float3(gloss * gloss), front) - front) * powr(edge, 5.0));
    float3 param = ray;
    float param_1 = open;
    float3 param_2 = ray;
    float param_3 = 0.60000002384185791015625;
    float3 image = mix(ambientLight(param, param_1, _654, sunLight, domeLight, airLight), skyMirror(param_2, param_3, _654, sunLight, domeLight, airLight, zenithLight), float3(gloss * open));
    return (fresnel * image) * fast::max(metal, smoothstep(0.20000000298023223876953125, 0.89999997615814208984375, gloss));
}

static inline __attribute__((always_inline))
float3 reflectionAt(thread const float2& uv, texture2d<float> reflectionMap, sampler reflectionMapSmplr)
{
    float2 param = uv;
    float2 _3094 = renderUV(param);
    return reflectionMap.sample(reflectionMapSmplr, _3094).xyz;
}

static inline __attribute__((always_inline))
float3 mirrorLight(thread const float3& color, constant Frame& _654)
{
    float3 _3070;
    if (_654.reflectionPlane.y > 1.5)
    {
        _3070 = color;
    }
    else
    {
        _3070 = (-log(float3(1.0) - fast::min(color * color, float3(0.9900000095367431640625)))) / float3(1.08000004291534423828125);
    }
    return _3070;
}

static inline __attribute__((always_inline))
float3 mirror(thread const float3& ray, thread const float2& shift, thread const float& blur, thread const float& dist, constant Frame& _654, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& zenithLight, thread float3& offset, thread float3& position, texture2d<float> reflectionMap, sampler reflectionMapSmplr)
{
    float3 param = ray;
    float param_1 = (_654.reflectionPlane.y > 0.0) ? 0.0 : 0.60000002384185791015625;
    float3 sky = skyMirror(param, param_1, _654, sunLight, domeLight, airLight, zenithLight);
    if (_654.reflectionPlane.y <= 0.0)
    {
        return sky;
    }
    float level0 = 1.0 - smoothstep(0.0599999986588954925537109375, 0.300000011920928955078125, abs(position.y - _654.reflectionPlane.x));
    float range = 1.0 - smoothstep(45.0, 80.0, dist);
    if ((level0 * range) <= 0.0)
    {
        return sky;
    }
    float3 screen = (_654.viewProjection * float4(offset, 1.0)).xyw;
    float2 st = (((screen.xy / float2(screen.z)) * float2(0.5, -0.5)) + float2(0.5)) + shift;
    float2 spread = float2(0.00120000005699694156646728515625, 0.006000000052154064178466796875) * blur;
    float2 param_2 = st;
    float3 image = reflectionAt(param_2, reflectionMap, reflectionMapSmplr) * 0.4000000059604644775390625;
    float2 param_3 = st - spread;
    float2 param_4 = st + spread;
    image += ((reflectionAt(param_3, reflectionMap, reflectionMapSmplr) + reflectionAt(param_4, reflectionMap, reflectionMapSmplr)) * 0.20000000298023223876953125);
    float2 param_5 = st - (spread * 2.2000000476837158203125);
    float2 param_6 = st + (spread * 2.2000000476837158203125);
    image += ((reflectionAt(param_5, reflectionMap, reflectionMapSmplr) + reflectionAt(param_6, reflectionMap, reflectionMapSmplr)) * 0.100000001490116119384765625);
    float3 param_7 = image;
    return mix(sky, mirrorLight(param_7, _654), float3(level0 * range));
}

static inline __attribute__((always_inline))
float wetFresnel(thread const float& facing)
{
    return 0.0500000007450580596923828125 + (0.949999988079071044921875 * powr(1.0 - fast::clamp(facing, 0.0, 1.0), 3.599999904632568359375));
}

static inline __attribute__((always_inline))
float skim(thread const float3& v, thread const float3& l)
{
    float edge = 1.0 - sqrt(fast::max(0.5 + (0.5 * dot(v, l)), 0.0));
    float squared = edge * edge;
    return 1.0 + (((14.0 * squared) * squared) * edge);
}

static inline __attribute__((always_inline))
float highlight(thread const float3& n, thread const float3& v, thread const float3& l, thread const float& gloss)
{
    float sharp = exp2(2.0 + (9.0 * gloss));
    return (powr(fast::max(dot(n, fast::normalize(v + l)), 0.0), sharp) * (sharp + 8.0)) * 0.0397999994456768035888671875;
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
uint4 lampCell(thread const int3& cell, thread const int& level0, const device Cells& _5620)
{
    return _5620.lampCells[cell.x + (64 * (cell.z + (64 * (cell.y + (16 * level0)))))];
}

static inline __attribute__((always_inline))
uint4 lampsNearby(thread float3& position, const device Cells& _5620, const device Lamps& _5647)
{
    if (((device float*)&_5647.lampGrid[0])[3u] == 0.0)
    {
        return uint4(4294967295u);
    }
    for (int i = 0; i < 2; i++)
    {
        int3 cell = int3(floor((position - _5647.lampGrid[i].xyz) / float3(((device float*)&_5647.lampGrid[i])[3u])));
        bool _5681 = all(cell >= int3(0));
        bool _5688;
        if (_5681)
        {
            _5688 = all(cell < int3(64, 16, 64));
        }
        else
        {
            _5688 = _5681;
        }
        if (_5688)
        {
            int3 param = cell;
            int param_1 = i;
            return lampCell(param, param_1, _5620);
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
float lampOpen(thread const int& i, thread const float3& n, thread float3& position, const device Lamps& _5647, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float3 ray = position - float3(_5647.lamp[i].position);
    float3 size = abs(ray);
    ray += (n * (0.02999999932944774627685546875 + (0.0199999995529651641845703125 * fast::max(size.x, fast::max(size.y, size.z)))));
    size = abs(ray);
    float3 q = float3(ray.xy, ray.z);
    float face = 4.0;
    bool _5754 = size.x > size.y;
    bool _5762;
    if (_5754)
    {
        _5762 = size.x > size.z;
    }
    else
    {
        _5762 = _5754;
    }
    if (_5762)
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
    float2 place = float2(mod(_5647.lamp[i].place, 12.0), floor(_5647.lamp[i].place / 12.0));
    float compare = 0.5 + ((0.5 * (32.5 - (32.0 / ((depth * 0.9900000095367431640625) - 0.0199999995529651641845703125)))) / 31.5);
    float2 param = uv;
    float2 _5846 = renderUV(param);
    float4 _5854 = float4((place + _5846) / float2(12.0), face, compare);
    return spvDepthCast(lampShadow).sample_compare(lampShadowSmplr, _5854.xy, uint(rint(_5854.z)), _5854.w);
}

static inline __attribute__((always_inline))
void lampPair(thread const int& a, thread int& b, thread const float3& n, thread LampRay& first, thread LampRay& second, thread float3& position, const device Lamps& _5647, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    bool paired = b != 255;
    if (!paired)
    {
        b = a;
    }
    float3 u = float3(_5647.lamp[a].position) - position;
    float3 w = float3(_5647.lamp[b].position) - position;
    float2 d2 = float2(dot(u, u), dot(w, w));
    float2 edge = d2 * float2(_5647.lamp[a].edge, _5647.lamp[b].edge);
    bool _5910;
    if (paired)
    {
        _5910 = edge.y < 1.0;
    }
    else
    {
        _5910 = paired;
    }
    bool2 valid = bool2(edge.x < 1.0, _5910);
    float2 shade = float2(_5647.lamp[a].shade, _5647.lamp[b].shade);
    bool _5928;
    if (valid.x)
    {
        _5928 = shade.x > 0.0;
    }
    else
    {
        _5928 = valid.x;
    }
    float _5929;
    if (_5928)
    {
        int param = a;
        float3 param_1 = n;
        _5929 = lampOpen(param, param_1, position, _5647, lampShadow, lampShadowSmplr);
    }
    else
    {
        _5929 = 1.0;
    }
    float left = _5929;
    bool _5947;
    if (valid.y)
    {
        _5947 = shade.y > 0.0;
    }
    else
    {
        _5947 = valid.y;
    }
    float _5948;
    if (_5947)
    {
        int param_2 = b;
        float3 param_3 = n;
        _5948 = lampOpen(param_2, param_3, position, _5647, lampShadow, lampShadowSmplr);
    }
    else
    {
        _5948 = 1.0;
    }
    float right = _5948;
    float2 inverseLength = rsqrt(fast::max(d2, float2(9.9999997473787516355514526367188e-05)));
    u *= inverseLength.x;
    w *= inverseLength.y;
    float2 falloff = float2(1.0) - (edge * edge);
    float2 energy = (falloff * falloff) / (float2(1.0) + (d2 * float2(_5647.lamp[a].core, _5647.lamp[b].core)));
    energy *= mix(float2(1.0), float2(left, right), shade);
    energy = select(float2(0.0), energy * 2.0, valid);
    first = LampRay{ u, float3(_5647.lamp[a].light) * energy.x };
    second = LampRay{ w, float3(_5647.lamp[b].light) * energy.y };
}

static inline __attribute__((always_inline))
float3 lampLight(thread const float3& base, thread const float3& n, thread const float3& v, thread const float3& sheen, thread const float& film, thread const float& gloss, thread float3& position, const device Cells& _5620, const device Lamps& _5647, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    bool shiny = (film > 0.0) || any(sheen != float3(0.0));
    uint4 nearby = lampsNearby(position, _5620, _5647);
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
        lampPair(param_4, param_5, param_6, param_7, param_8, position, _5647, lampShadow, lampShadowSmplr);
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
    float3 _3710 = herb(param_32, param_33, pen);
    return _3710;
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
    float3 _4233 = herb(param_27, param_28, pen);
    return _4233;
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
    float3 _4088 = herb(param_91, param_92, pen);
    return _4088;
}

static inline __attribute__((always_inline))
float3 roomBody(thread const float2& p, thread const float2& ray, thread const float2& size, thread const float& high, thread const float& seed, thread const float3& wood, thread const int& style, thread const bool& shop, thread float& pen)
{
    float halfSpan = fast::max(1.480000019073486328125, (0.5 * size.x) + 0.7400000095367431640625);
    float depth = 1.7000000476837158203125 + (seed * 0.4799999892711639404296875);
    float _4260;
    if (ray.y > 0.0)
    {
        _4260 = high - p.y;
    }
    else
    {
        _4260 = p.y;
    }
    float2 gap = float2(halfSpan - (sign(ray.x) * p.x), _4260);
    float2 exitAt = gap / fast::max(abs(ray), float2(9.9999997473787516355514526367188e-05));
    float t = fast::min(depth, fast::min(exitAt.x, exitAt.y));
    float2 q = p + (ray * t);
    float3 wall = mix(float3(0.910000026226043701171875, 0.839999973773956298828125, 0.680000007152557373046875), float3(0.430000007152557373046875, 0.61000001430511474609375, 0.569999992847442626953125), float3(fract(seed * 3.4300000667572021484375)));
    if (t == depth)
    {
        if (style == 0)
        {
            float2 param = q - float2(-0.119999997317790985107421875, 1.769999980926513671875);
            float3 param_1 = wall;
            float3 _4318 = printFrame(param, param_1, pen);
            wall = _4318;
        }
        else
        {
            if (style == 1)
            {
                float2 param_2 = q;
                float3 param_3 = wall;
                float3 param_4 = wood;
                float3 _4330 = kitchenette(param_2, param_3, param_4, pen);
                wall = _4330;
            }
            else
            {
                float2 shelves = q;
                if (style == 2)
                {
                    shelves.x -= 2.4200000762939453125;
                }
                if (shop)
                {
                    shelves.x = mod(q.x + 2.0, 4.0) - 2.0;
                }
                float2 param_5 = shelves;
                float3 param_6 = wall;
                wall = library(param_5, param_6, pen);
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
                float2 param_7 = float2(t - 0.87000000476837158203125, q.y - 1.62999999523162841796875);
                float3 param_8 = wall;
                float3 _4422 = printFrame(param_7, param_8, pen);
                wall = _4422;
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
        float3 _4461;
        if (shop)
        {
            float2 param_9 = near;
            float3 param_10 = wall;
            float3 param_11 = wood;
            float3 _4470 = counter(param_9, param_10, param_11, pen);
            _4461 = _4470;
        }
        else
        {
            float2 param_12 = near;
            float3 param_13 = wall;
            int param_14 = style;
            float3 param_15 = wood;
            float3 _4480 = furniture(param_12, param_13, param_14, param_15, pen);
            _4461 = _4480;
        }
        wall = _4461;
    }
    return wall * (1.0 - (0.20000000298023223876953125 * smoothstep(0.2599999904632568359375, 0.85000002384185791015625, abs(q.x - (0.1500000059604644775390625 * q.y)))));
}

static inline __attribute__((always_inline))
float3 room(thread const float3& n, thread const float3& v, thread const float2& pixel, thread const bool& lit, thread const float& night, thread const float& sky, thread const float& visible, constant Frame& _654, thread float3& sunLight, thread float3& domeLight, thread float3& stepX, thread float3& stepY, thread float2& uv, thread float2& secondary, thread float& pen)
{
    float3 width = abs(stepX) + abs(stepY);
    float2 size = float2(width.x + width.z, width.y) / fast::max(pixel, float2(9.9999999747524270787835121154785e-07));
    pen = fast::clamp(1.60000002384185791015625 * fast::max(width.x + width.z, width.y), 0.004999999888241291046142578125, 0.064999997615814208984375);
    float key = round(secondary.x / fast::max(secondary.y, 9.9999999747524270787835121154785e-07));
    float2 param = float2(key, 63.40000152587890625);
    float seed = grain(param);
    bool _4543 = size.y > 2.2999999523162841796875;
    bool _4550;
    if (_4543)
    {
        _4550 = size.x > 1.4700000286102294921875;
    }
    else
    {
        _4550 = _4543;
    }
    bool shop = _4550;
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
    int _4635;
    if (shop)
    {
        _4635 = (seed < 0.37999999523162841796875) ? 1 : 3;
    }
    else
    {
        _4635 = int(key) & 3;
    }
    int style = _4635;
    float2 param_1 = p;
    float2 param_2 = ray;
    float2 param_3 = size;
    float param_4 = high;
    float param_5 = seed;
    float3 param_6 = wood;
    int param_7 = style;
    bool param_8 = shop;
    float3 wall = roomBody(param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, pen);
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
    float _4730;
    if (lit)
    {
        _4730 = 0.7599999904632568359375 + (0.4000000059604644775390625 * fract(seed * 7.099999904632568359375));
    }
    else
    {
        _4730 = shop ? 0.20999999344348907470703125 : 0.0;
    }
    float power = night * _4730;
    float3 bulb = mix(float3(1.559999942779541015625, 0.85000002384185791015625, 0.37000000476837158203125), float3(0.709999978542327880859375, 0.959999978542327880859375, 1.16999995708465576171875), float3(step(0.75, fract(seed * 5.309999942779541015625))));
    float halo = 1.0 / (1.0 + (2.7999999523162841796875 * dot(lamp, lamp)));
    float3 light = ((domeLight * 0.980000019073486328125) * (0.60000002384185791015625 + (0.4000000059604644775390625 * sky))) + (((sunLight * 0.12999999523162841796875) * visible) * fast::max(0.0, dot(n, float3(_654.sun))));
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
    bool _4888 = uv.y < 0.5;
    bool _4896;
    if (_4888)
    {
        _4896 = reveal.y < reveal.x;
    }
    else
    {
        _4896 = _4888;
    }
    float3 trim = select(float3(0.4277000129222869873046875, 0.394800007343292236328125, 0.31959998607635498046875), float3(0.4799999892711639404296875, 0.2800000011920928955078125, 0.12999999523162841796875), bool3(_4896));
    float param_16 = fast::min(reveal.x, reveal.y) - 0.0280000008642673492431640625;
    result = mix(result, front * trim, float3(edgeInk(param_16, pen)));
    float2 edge = fast::min(uv, float2(1.0) - uv) * size;
    return result * (0.4600000083446502685546875 + (0.540000021457672119140625 * smoothstep(0.0, 0.085000000894069671630859375, fast::min(edge.x, edge.y))));
}

static inline __attribute__((always_inline))
float3 paneNormal(thread const float3& n, constant Frame& _654, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    float3 param = n;
    bool param_1 = false;
    Face _4942 = faceOf(param, param_1);
    Face face = _4942;
    Face param_2 = face;
    float param_3 = 0.037000000476837158203125;
    float4 bend = noiseOn(param_2, param_3, _654, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_4 = face;
    float param_5 = 0.20999999344348907470703125;
    float4 wave = noiseOn(param_4, param_5, _654, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    float3 param_6 = n;
    Face param_7 = face;
    float2 param_8 = ((bend.xw - float2(0.5)) * 0.1599999964237213134765625) + ((wave.xw - float2(0.5)) * 0.0350000001490116119384765625);
    return tilt(param_6, param_7, param_8);
}

static inline __attribute__((always_inline))
float fresnel(thread const float& facing)
{
    float edge = 1.0 - fast::clamp(facing, 0.0, 1.0);
    float squared = edge * edge;
    return 0.0199999995529651641845703125 + (((0.980000019073486328125 * squared) * squared) * edge);
}

static inline __attribute__((always_inline))
float3 paneColor(thread const float3& room_1, thread float3& n, thread const float3& v, thread const float& open, thread const float& visible, constant Frame& _654, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& zenithLight, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    float3 param = n;
    n = paneNormal(param, _654, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    float3 ray = reflect(-v, n);
    float3 param_1 = ray;
    float3 param_2 = skyColor(param_1, _654, sunLight, domeLight, airLight, zenithLight, noiseMap, noiseMapSmplr);
    float3 param_3 = ray;
    float param_4 = 0.800000011920928955078125;
    float3 image = opposite(param_2, param_3, param_4, sunLight, domeLight) * mix(0.20000000298023223876953125, 1.0, open);
    float3 param_5 = n;
    float3 param_6 = v;
    float3 param_7 = float3(_654.sun);
    float param_8 = 0.86000001430511474609375;
    image += (((sunLight * visible) * highlight(param_5, param_6, param_7, param_8)) * 0.5);
    float param_9 = fast::max(dot(n, v), 0.0);
    return mix(room_1 * 0.62000000476837158203125, image, float3(0.0900000035762786865234375 + (0.910000026226043701171875 * fresnel(param_9))));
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
float2 waves(constant Frame& _654, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float param = 0.0309999994933605194091796875;
    float2 slow = noiseMap.sample(noiseMapSmplr, (ground(param, _654, offset) + (float2(0.0041999998502433300018310546875, 0.002700000070035457611083984375) * _654.time))).xw - float2(0.5);
    float param_1 = 0.1270000040531158447265625;
    float2 quick = noiseMap.sample(noiseMapSmplr, (ground(param_1, _654, offset) + (float2(-0.010999999940395355224609375, 0.008299999870359897613525390625) * _654.time))).wx - float2(0.5);
    float param_2 = 0.430000007152557373046875;
    float2 small = noiseMap.sample(noiseMapSmplr, (ground(param_2, _654, offset) + (float2(0.0309999994933605194091796875, -0.02199999988079071044921875) * _654.time))).xw - float2(0.5);
    return ((slow * 0.4199999868869781494140625) + (quick * 0.439999997615814208984375)) + (small * 0.300000011920928955078125);
}

static inline __attribute__((always_inline))
float3 waterColor(thread const float3& v, thread const float& dist, thread const float& visible, thread const float3& depth, thread const float& swell, constant Frame& _654, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& zenithLight, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, texture2d<float> reflectionMap, sampler reflectionMapSmplr)
{
    float2 slope = waves(_654, offset, noiseMap, noiseMapSmplr) * swell;
    float3 n = fast::normalize(float3(slope.x, 1.0, slope.y));
    float3 ray = reflect(-v, n);
    ray.y = abs(ray.y) + 0.02999999932944774627685546875;
    float param = fast::max(dot(n, v), 0.04500000178813934326171875);
    float edge = fresnel(param);
    float3 body = depth * (domeLight + (((sunLight * 0.449999988079071044921875) * fast::max(_654.sun[1u], 0.0)) * visible));
    float3 param_1 = fast::normalize(ray);
    float2 param_2 = slope * float2(0.0900000035762786865234375, 0.1599999964237213134765625);
    float param_3 = 1.0;
    float param_4 = dist;
    float3 image = mirror(param_1, param_2, param_3, param_4, _654, sunLight, domeLight, airLight, zenithLight, offset, position, reflectionMap, reflectionMapSmplr);
    float3 param_5 = n;
    float3 param_6 = v;
    float3 param_7 = float3(_654.sun);
    float param_8 = 0.7799999713897705078125;
    float3 glint_1 = ((sunLight * highlight(param_5, param_6, param_7, param_8)) * visible) * 0.0599999986588954925537109375;
    return mix(body, image, float3(edge)) + glint_1;
}

static inline __attribute__((always_inline))
float contactShade(thread const float& dist, constant Frame& _654, thread float3& position)
{
    float strength = 0.0;
    for (int i = 0; i < _654.contactCount; i++)
    {
        float3 from = position - _654.contact[2 * i].xyz;
        if (dot(from, from) > 0.63999998569488525390625)
        {
            continue;
        }
        float3 edge = _654.contact[(2 * i) + 1].xyz - _654.contact[2 * i].xyz;
        float u = fast::clamp(dot(from, edge) / fast::max(9.9999997473787516355514526367188e-05, dot(edge, edge)), 0.0, 1.0);
        float3 delta = from - (edge * u);
        float d2 = dot(delta.xz, delta.xz);
        float fade = exp2((-12.0) * abs(delta.y));
        strength = fast::max(strength, fade * ((0.550000011920928955078125 * exp2((-89.0) * d2)) + (0.23999999463558197021484375 * exp2((-11.0) * d2))));
    }
    return 1.0 - (strength * (1.0 - smoothstep(7.5, 11.0, dist)));
}

static inline __attribute__((always_inline))
float3 hazeAt(thread const float& distanceToEye, constant Frame& _654, thread float3& position)
{
    float fog = _654.weather.z;
    float _2528;
    if (_654.fogDistance > 0.0)
    {
        _2528 = _654.fogDistance;
    }
    else
    {
        _2528 = 3140.0;
    }
    float reach = _2528;
    float density = ((0.0003600000054575502872467041015625 * (3140.0 / reach)) + (0.001550000044517219066619873046875 * _654.weather.y)) + (((0.02099999971687793731689453125 * fog) * fog) * fog);
    float low = exp((-0.006000000052154064178466796875) * fast::max(0.0, fast::min(position.y, _654.eye[1u])));
    density *= mix(1.0, fast::max(0.4199999868869781494140625, low), fog);
    float3 scatter = mix(float3(0.7200000286102294921875, 1.0, 1.41999995708465576171875), float3(1.0), float3(fast::clamp(fog + _654.weather.y, 0.0, 1.0)));
    float3 fade = float3(1.0) - exp(scatter * ((-fast::max(0.0, distanceToEye - 3.0)) * density));
    return mix(fade, float3(1.0), float3(smoothstep(0.4600000083446502685546875 * reach, reach, distanceToEye)));
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _654 [[buffer(0)]], constant Draw& _6083 [[buffer(1)]], const device Lamps& _5647 [[buffer(2)]], const device Cells& _5620 [[buffer(3)]], texture2d<float> texture0 [[texture(0)]], texture2d_array<float> shadowMap [[texture(1)]], texture2d<float> noiseMap [[texture(3)]], texture2d_array<float> materialMap [[texture(4)]], texture2d_array<float> reliefMap [[texture(5)]], texture2d<float> reflectionMap [[texture(6)]], texture3d<float> skyVolume [[texture(7)]], texture2d_array<float> lampShadow [[texture(8)]], texture2d<float> normalMap [[texture(9)]], texture2d<float> finishMap [[texture(10)]], sampler texture0Smplr [[sampler(0)]], sampler shadowMapSmplr [[sampler(1)]], sampler noiseMapSmplr [[sampler(3)]], sampler materialMapSmplr [[sampler(4)]], sampler reliefMapSmplr [[sampler(5)]], sampler reflectionMapSmplr [[sampler(6)]], sampler skyVolumeSmplr [[sampler(7)]], sampler lampShadowSmplr [[sampler(8)]], sampler normalMapSmplr [[sampler(9)]], sampler finishMapSmplr [[sampler(10)]], bool gl_FrontFacing [[front_facing]])
{
    rpc_main_out out = {};
    float3 position = in.offset + float3(_654.origin);
    float3 sunLight;
    float3 domeLight;
    float3 airLight;
    float3 zenithLight;
    setDaylight(_654, sunLight, domeLight, airLight, zenithLight);
    int param = 8;
    float3 stepX;
    float3 stepY;
    float pen;
    if (tagged(param, in.tint))
    {
        float3 param_1 = fast::normalize(in.offset);
        float3 param_2 = skyColor(param_1, _654, sunLight, domeLight, airLight, zenithLight, noiseMap, noiseMapSmplr);
        out.finalColor = float4(exposed(param_2, _654), 1.0);
        return out;
    }
    if (_6083.surface == 13)
    {
        out.finalColor = rainColor(_654, domeLight, airLight, in.offset, in.uv, in.secondary);
        return out;
    }
    float dist = length(in.offset);
    float3 v = (-in.offset) / float3(dist);
    stepX = dfdx(in.offset);
    stepY = dfdy(in.offset);
    float2 panePixel = fwidth(in.uv);
    float3 n = fast::normalize(in.normal);
    bool _6484 = _6083.surface == 12;
    bool _6491;
    if (_6484)
    {
        _6491 = !gl_FrontFacing;
    }
    else
    {
        _6491 = _6484;
    }
    if (_6491)
    {
        n = -n;
    }
    bool bent = dot(fwidth(in.normal), float3(1.0)) > 1.9999999494757503271102905273438e-05;
    float close = 1.0 - smoothstep(14.0, 48.0, dist);
    float3 _6510;
    if (_6083.surface == 12)
    {
        _6510 = texture0.sample(texture0Smplr, in.uv).xyz;
    }
    else
    {
        _6510 = float3(0.0);
    }
    float3 texel = _6510;
    float3 _6524;
    if (_6083.surface == 12)
    {
        _6524 = texel * _6083.colDiffuse.xyz;
    }
    else
    {
        _6524 = in.tint.xyz;
    }
    float3 base = _6524;
    float paving = 0.0;
    float metal = 0.0;
    int layer = tag(in.tint) - 32;
    bool leaf = (layer == 12) || (layer == 13);
    Finish finish = Finish{ n, 0.0, 1.0 };
    int param_3 = 16;
    if (tagged(param_3, in.tint))
    {
        float param_4 = dist;
        float3 param_5 = base;
        Finish param_6 = finish;
        float param_7;
        landscape(param_4, param_5, param_6, param_7, _654, in.offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, in.uv, in.secondary, position);
        base = param_5;
        finish = param_6;
        paving = param_7;
    }
    else
    {
        int param_8 = 20;
        if (tagged(param_8, in.tint))
        {
            float param_9 = dist;
            float3 param_10 = base;
            Finish param_11 = finish;
            street(param_9, param_10, param_11, _654, in.offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, position);
            base = param_10;
            finish = param_11;
            paving = 1.0;
        }
        else
        {
            bool _6589;
            if (leaf)
            {
                _6589 = in.secondary.y < (-3.5);
            }
            else
            {
                _6589 = leaf;
            }
            if (_6589)
            {
                int param_12 = layer;
                float param_13 = dist;
                float3 param_14 = v;
                float3 param_15 = base;
                Finish param_16 = finish;
                canopy(param_12, param_13, param_14, param_15, param_16, _654, in.offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, in.uv);
                base = param_15;
                finish = param_16;
            }
            else
            {
                if ((layer >= 0) && (layer <= 13))
                {
                    int param_17 = layer;
                    bool param_18 = bent || (layer == 11);
                    float3 param_19 = base;
                    Finish param_20 = finish;
                    coat(param_17, param_18, param_19, param_20, _654, in.offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
                    base = param_19;
                    finish = param_20;
                }
                else
                {
                    int param_21 = 255;
                    bool _6629 = tagged(param_21, in.tint);
                    bool _6635;
                    if (!_6629)
                    {
                        int param_22 = 0;
                        _6635 = tagged(param_22, in.tint);
                    }
                    else
                    {
                        _6635 = _6629;
                    }
                    if (_6635)
                    {
                        bool param_23 = bent;
                        float param_24 = close;
                        float3 param_25 = base;
                        Finish param_26 = finish;
                        paint(param_23, param_24, param_25, param_26, _654, in.offset, noiseMap, noiseMapSmplr, stepX, stepY);
                        base = param_25;
                        finish = param_26;
                    }
                    else
                    {
                        bool _6652 = _6083.surface == 12;
                        bool _6658;
                        if (_6652)
                        {
                            _6658 = _654.polish > 0.0;
                        }
                        else
                        {
                            _6658 = _6652;
                        }
                        if (_6658)
                        {
                            Finish param_27 = finish;
                            float param_28;
                            crafted(param_27, param_28, stepX, stepY, in.uv, normalMap, normalMapSmplr, _6083, finishMap, finishMapSmplr);
                            finish = param_27;
                            metal = param_28;
                        }
                    }
                }
            }
        }
    }
    n = finish.normal;
    float3 param_29 = fast::max(base, float3(0.0));
    base = linear(param_29);
    float3 param_30 = fast::normalize(in.normal);
    float2 around = surroundings(param_30, _654, position, skyVolume, skyVolumeSmplr);
    float open = around.x;
    float hollow = finish.open;
    float3 param_31 = fast::normalize(in.normal);
    float visible = sunlight(param_31, _654, shadowMap, shadowMapSmplr, in.offset);
    float gloss = finish.gloss;
    float film = 0.0;
    float3 param_32 = base;
    float param_33 = gloss;
    float param_34 = metal;
    float3 sheen = drySheen(param_32, param_33, param_34, _654);
    int param_35 = 16;
    bool _6704 = tagged(param_35, in.tint);
    bool _6710;
    if (!_6704)
    {
        int param_36 = 20;
        _6710 = tagged(param_36, in.tint);
    }
    else
    {
        _6710 = _6704;
    }
    bool ground_1 = _6710;
    bool _6717;
    if (ground_1)
    {
        _6717 = _654.weather.w > 0.004999999888241291046142578125;
    }
    else
    {
        _6717 = ground_1;
    }
    bool _6723;
    if (_6717)
    {
        _6723 = n.y > 0.7200000286102294921875;
    }
    else
    {
        _6723 = _6717;
    }
    if (_6723)
    {
        float soak = (_654.weather.w * mix(0.449999988079071044921875, 1.0, paving)) * (1.0 - around.y);
        float3 param_37 = base;
        float3 param_38 = n;
        float param_39 = film;
        float param_40 = soak;
        float param_41 = dist;
        float3 _6746 = wetGround(param_37, param_38, param_39, param_40, param_41, _654, in.offset, noiseMap, noiseMapSmplr, stepX, stepY);
        n = param_38;
        film = param_39;
        base = _6746;
        film *= paving;
        gloss = mix(mix(0.449999988079071044921875, gloss, _654.polish), 0.86000001430511474609375, film);
        sheen *= (1.0 - film);
    }
    float3 polished = float3(0.0);
    float3 diffuse = base * (1.0 - metal);
    bool _6770 = _6083.surface == 12;
    bool _6777;
    if (_6770)
    {
        _6777 = fast::max(gloss, metal) > 0.0;
    }
    else
    {
        _6777 = _6770;
    }
    if (_6777)
    {
        float3 param_42 = n;
        float3 param_43 = v;
        float3 param_44 = base;
        float param_45 = gloss;
        float param_46 = metal;
        float param_47 = open;
        polished = softMirror(param_42, param_43, param_44, param_45, param_46, param_47, _654, sunLight, domeLight, airLight, zenithLight) * hollow;
    }
    float incidence = fast::max(dot(n, float3(_654.sun)), 0.0);
    if (leaf)
    {
        incidence = (0.7200000286102294921875 * fast::max((dot(n, float3(_654.sun)) + 0.3499999940395355224609375) / 1.35000002384185791015625, 0.0)) + (0.20000000298023223876953125 * powr(fast::max(dot(-v, float3(_654.sun)), 0.0), 3.0));
    }
    float3 param_48 = n;
    float param_49 = open;
    float3 rgb = polished + (diffuse * ((ambientLight(param_48, param_49, _654, sunLight, domeLight, airLight) * hollow) + ((sunLight * visible) * incidence)));
    if (film > 0.0)
    {
        float3 ray = reflect(-v, n);
        float3 param_50 = ray;
        float2 param_51 = n.xz * float2(0.100000001490116119384765625, 0.2199999988079071044921875);
        float param_52 = 1.39999997615814208984375 - film;
        float param_53 = dist;
        float3 image = mirror(param_50, param_51, param_52, param_53, _654, sunLight, domeLight, airLight, zenithLight, in.offset, position, reflectionMap, reflectionMapSmplr) * mix(0.3499999940395355224609375, 1.0, open);
        float param_54 = dot(n, v);
        rgb = mix(rgb, image, float3(film * wetFresnel(param_54)));
    }
    if ((film > 0.0) || any(sheen != float3(0.0)))
    {
        float3 param_55 = n;
        float3 param_56 = v;
        float3 param_57 = float3(_654.sun);
        float3 param_58 = sheen;
        float param_59 = film;
        float param_60 = gloss;
        rgb += (((sunLight * visible) * glint(param_55, param_56, param_57, param_58, param_59, param_60)) * 0.039999999105930328369140625);
    }
    int param_61 = 25;
    bool _6909 = tagged(param_61, in.tint);
    bool _6916;
    if (!_6909)
    {
        int param_62 = 26;
        _6916 = tagged(param_62, in.tint);
    }
    else
    {
        _6916 = _6909;
    }
    bool furnished = _6916;
    float _6919;
    if (furnished)
    {
        _6919 = 1.0 - smoothstep(13.0, 34.0, dist);
    }
    else
    {
        _6919 = 0.0;
    }
    float amount = _6919;
    if (amount < 1.0)
    {
        float3 param_63 = base;
        float3 param_64 = n;
        float3 param_65 = v;
        float3 param_66 = sheen;
        float param_67 = film;
        float param_68 = gloss;
        rgb += lampLight(param_63, param_64, param_65, param_66, param_67, param_68, position, _5620, _5647, lampShadow, lampShadowSmplr);
    }
    int param_69 = 21;
    bool _6949 = tagged(param_69, in.tint);
    bool _6956;
    if (!_6949)
    {
        int param_70 = 22;
        _6956 = tagged(param_70, in.tint);
    }
    else
    {
        _6956 = _6949;
    }
    if (_6956 || furnished)
    {
        int param_71 = 22;
        bool _6963 = tagged(param_71, in.tint);
        bool _6969;
        if (!_6963)
        {
            int param_72 = 26;
            _6969 = tagged(param_72, in.tint);
        }
        else
        {
            _6969 = _6963;
        }
        bool lit = _6969;
        float night = 1.0 - smoothstep(-0.119999997317790985107421875, 0.100000001490116119384765625, _654.skySun.y);
        if (amount > 0.0)
        {
            float3 param_73 = n;
            float3 param_74 = v;
            float2 param_75 = panePixel;
            bool param_76 = lit;
            float param_77 = night;
            float param_78 = open;
            float param_79 = visible;
            float3 _6994 = room(param_73, param_74, param_75, param_76, param_77, param_78, param_79, _654, sunLight, domeLight, stepX, stepY, in.uv, in.secondary, pen);
            rgb = mix(rgb, _6994, float3(amount));
        }
        float3 param_80 = rgb;
        float3 param_81 = n;
        float3 param_82 = v;
        float param_83 = open;
        float param_84 = visible;
        float3 _7008 = paneColor(param_80, param_81, param_82, param_83, param_84, _654, sunLight, domeLight, airLight, zenithLight, in.offset, noiseMap, noiseMapSmplr, stepX, stepY);
        rgb = _7008;
        if (lit && (amount < 1.0))
        {
            rgb += ((roomLight(position) * night) * (1.0 - amount));
        }
    }
    int param_85 = 1;
    if (tagged(param_85, in.tint))
    {
        float3 param_86 = in.tint.xyz;
        rgb = linear(param_86) * 1.89999997615814208984375;
    }
    int param_87 = 24;
    if (tagged(param_87, in.tint))
    {
        float3 param_88 = in.tint.xyz;
        rgb = mix(rgb * float3(0.36000001430511474609375, 0.4699999988079071044921875, 0.7200000286102294921875), linear(param_88) * 5.0, float3(_654.skySun.w));
    }
    int param_89 = 3;
    if (tagged(param_89, in.tint))
    {
        float3 param_90 = v;
        float param_91 = dist;
        float param_92 = visible;
        float3 param_93 = float3(0.0350000001490116119384765625, 0.125, 0.115000002086162567138671875);
        float param_94 = 0.550000011920928955078125;
        rgb = waterColor(param_90, param_91, param_92, param_93, param_94, _654, sunLight, domeLight, airLight, zenithLight, in.offset, noiseMap, noiseMapSmplr, position, reflectionMap, reflectionMapSmplr);
    }
    int param_95 = 6;
    if (tagged(param_95, in.tint))
    {
        float3 param_96 = v;
        float param_97 = dist;
        float param_98 = visible;
        float3 param_99 = float3(0.01200000010430812835693359375, 0.07500000298023223876953125, 0.0949999988079071044921875);
        float param_100 = 1.0;
        rgb = waterColor(param_96, param_97, param_98, param_99, param_100, _654, sunLight, domeLight, airLight, zenithLight, in.offset, noiseMap, noiseMapSmplr, position, reflectionMap, reflectionMapSmplr);
    }
    if (_6083.surface == 12)
    {
        float3 param_101 = texel;
        rgb += ((linear(param_101) * float3(_6083.glow)) * (_654.emission * _654.skySun.w));
    }
    bool _7098 = dist < 11.0;
    bool _7104;
    if (_7098)
    {
        _7104 = n.y > 0.64999997615814208984375;
    }
    else
    {
        _7104 = _7098;
    }
    if (_7104)
    {
        float param_102 = dist;
        rgb *= contactShade(param_102, _654, position);
    }
    float3 param_103 = -v;
    float param_104 = dist;
    float3 param_105 = mix(rgb, airColor(param_103, _654, sunLight, airLight), hazeAt(param_104, _654, position));
    out.finalColor = float4(exposed(param_105, _654), 1.0);
    return out;
}
