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
    int surface;
};

constant spvUnsafeArray<float, 14> _906 = spvUnsafeArray<float, 14>({ 0.550000011920928955078125, 0.5, 0.800000011920928955078125, 0.3300000131130218505859375, 0.2800000011920928955078125, 0.62000000476837158203125, 0.4199999868869781494140625, 0.5, 0.5, 0.4199999868869781494140625, 0.62000000476837158203125, 0.699999988079071044921875, 0.449999988079071044921875, 0.550000011920928955078125 });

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
    float3 screen [[user(locn5)]];
    float3 sunLight [[user(locn7), flat]];
    float3 domeLight [[user(locn8), flat]];
    float3 airLight [[user(locn9), flat]];
    float3 zenithLight [[user(locn10), flat]];
};

static inline __attribute__((always_inline))
float3 display(thread const float3& light)
{
    float3 x = light * 1.08000004291534423828125;
    float peak = fast::max(fast::max(x.x, x.y), fast::max(x.z, 9.9999997473787516355514526367188e-05));
    return sqrt(mix(x * ((1.0 - exp(-peak)) / peak), float3(1.0) - exp(-x), float3(0.4000000059604644775390625)));
}

static inline __attribute__((always_inline))
float4 rainColor(constant Frame& _395, thread float3& offset, thread float2& uv, thread float2& secondary, thread float3& domeLight)
{
    float dist = length(offset);
    float fade = smoothstep(0.800000011920928955078125, 2.400000095367431640625, dist) * (1.0 - smoothstep(7.0, 14.0, dist));
    float density = smoothstep(secondary.y * 0.7400000095367431640625, (secondary.y * 0.7400000095367431640625) + 0.2599999904632568359375, _395.weather.y);
    float alpha = (((1.0 - (uv.y * 0.839999973773956298828125)) * fade) * density) * (0.180000007152557373046875 + (secondary.x * 0.23999999463558197021484375));
    float3 param = (domeLight * 1.5) + float3(0.0199999995529651641845703125);
    return float4(display(param), alpha);
}

static inline __attribute__((always_inline))
int tag(constant Draw& _3463, thread float4& tint)
{
    int _3468;
    if (_3463.surface == 0)
    {
        _3468 = int((tint.w * 255.0) + 0.5);
    }
    else
    {
        _3468 = -1;
    }
    return _3468;
}

static inline __attribute__((always_inline))
bool tagged(thread const int& value, constant Draw& _3463, thread float4& tint)
{
    return tag(_3463, tint) == value;
}

static inline __attribute__((always_inline))
float daylight(constant Frame& _395)
{
    return smoothstep(-0.1500000059604644775390625, 0.20999999344348907470703125, _395.skySun.y);
}

static inline __attribute__((always_inline))
float3 airColor(thread const float3& ray, constant Frame& _395, thread float3& airLight, thread float3& sunLight)
{
    float toward = fast::max(dot(ray, _395.skySun.xyz), 0.0);
    float glow = (0.054999999701976776123046875 * powr(toward, 5.0)) + (0.12999999523162841796875 * powr(toward, 40.0));
    return airLight + ((sunLight * glow) * daylight(_395));
}

static inline __attribute__((always_inline))
float dusk(constant Frame& _395)
{
    return (1.0 - smoothstep(0.0, 0.4600000083446502685546875, abs(_395.skySun.y))) * (1.0 - _395.weather.x);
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
float4 cloudColor(thread const float3& ray, thread const float& toward, constant Frame& _395, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& airLight, thread float3& sunLight, thread float3& domeLight)
{
    float2 p = ((ray.xz * (1.5499999523162841796875 / (ray.y + 0.100000001490116119384765625))) + (float2(_395.eye[0], _395.eye[2]) * 0.00120000005699694156646728515625)) + (float2(0.006000000052154064178466796875, 0.00200000009499490261077880859375) * _395.time);
    float2 param = p;
    float density = cloudAt(param, noiseMap, noiseMapSmplr);
    float threshold = mix(0.555000007152557373046875, 0.300000011920928955078125, _395.weather.x);
    float cover = smoothstep(threshold - 0.00999999977648258209228515625, threshold + 0.12999999523162841796875, density);
    cover = mix(cover, 1.0, smoothstep(0.550000011920928955078125, 1.0, _395.weather.x));
    float2 lit = fast::normalize(_395.skySun.xz + float2(9.9999997473787516355514526367188e-05)) * 0.3400000035762786865234375;
    float2 param_1 = p + lit;
    float shade = 1.0 - exp((-1.5) * fast::max(((cloudAt(param_1, noiseMap, noiseMapSmplr) - threshold) * 5.19999980926513671875) + (0.449999988079071044921875 * cover), 0.0));
    float rim = powr(toward, 9.0) * (1.0 - cover);
    float3 body = (domeLight * mix(1.0499999523162841796875, 0.519999980926513671875, shade)) + (airLight * 0.300000011920928955078125);
    float3 direct = sunLight * ((0.4000000059604644775390625 * (1.0 - (0.819999992847442626953125 * shade))) + (1.10000002384185791015625 * rim));
    float3 overcast = (airLight * (0.800000011920928955078125 + (1.0499999523162841796875 * (density - 0.449999988079071044921875)))) * (1.0 - (0.180000007152557373046875 * _395.weather.y));
    body = (body + direct) * mix(0.550000011920928955078125, 1.0, daylight(_395));
    return float4(mix(body, overcast, float3(smoothstep(0.550000011920928955078125, 1.0, _395.weather.x))), cover);
}

static inline __attribute__((always_inline))
float3 skyColor(thread const float3& ray, constant Frame& _395, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& airLight, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight)
{
    float3 param = ray;
    float3 air = airColor(param, _395, airLight, sunLight);
    if (ray.y <= 0.0)
    {
        return air;
    }
    float day = daylight(_395);
    float toward = fast::max(dot(ray, _395.skySun.xyz), 0.0);
    float lunar = fast::max(-dot(ray, _395.skySun.xyz), 0.0);
    float3 sky = mix(air, zenithLight, float3(1.0 - exp((-4.0) * ray.y)));
    sky += (((float3(0.550000011920928955078125, 0.1599999964237213134765625, 0.02999999932944774627685546875) * dusk(_395)) * powr(toward, 3.0)) * exp((-4.5) * ray.y));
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
    float4 cloud = cloudColor(param_2, param_3, _395, noiseMap, noiseMapSmplr, airLight, sunLight, domeLight);
    sky = mix(sky, cloud.xyz, float3(cloud.w * smoothstep(0.004999999888241291046142578125, 0.10999999940395355224609375, ray.y)));
    return mix(sky, air, float3(fast::max(_395.weather.z * 0.85000002384185791015625, exp((-32.0) * ray.y))));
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
float4 noiseOn(thread const Face& face, thread const float& scale, constant Frame& _395, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    Face param = face;
    float3 param_1 = offset;
    Face param_2 = face;
    float3 param_3 = float3(_395.origin);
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
Grain material(thread const int& layer, thread const Face& face, thread const float2& shift, constant Frame& _395, thread float3& offset, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr)
{
    float scale = _906[layer];
    Face param = face;
    float3 param_1 = offset;
    Face param_2 = face;
    float3 param_3 = float3(_395.origin);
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
    float3 _976 = float3(0.5, 0.5, float(layer));
    float3 mean = materialMap.sample(materialMapSmplr, _976.xy, uint(rint(_976.z)), level(16.0)).xyz;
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
void slabs(thread float2& grid, thread const float& near, thread const float& pixel, thread float3& color, thread Finish& finish, constant Frame& _395, thread float3& offset, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr)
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
    Grain param_5 = material(param_2, param_3, param_4, _395, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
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
void openGround(thread const float& dist, thread float3& color, thread Finish& finish, constant Frame& _395, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr)
{
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = 0.00669999979436397552490234375;
    float4 broad = noiseOn(param, param_1, _395, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_2 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_3 = 0.041000001132488250732421875;
    float4 patches = noiseOn(param_2, param_3, _395, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    float green = smoothstep(0.00999999977648258209228515625, 0.0900000035762786865234375, color.y - fast::max(color.x, color.z));
    float steep = smoothstep(0.86000001430511474609375, 0.660000026226043701171875, finish.normal.y);
    float3 param_4 = color;
    float param_5 = steep;
    float param_6 = patches.w - 0.5;
    int layer = groundLayer(param_4, param_5, param_6);
    float dry = smoothstep(0.4199999868869781494140625, 0.660000026226043701171875, (0.550000011920928955078125 * broad.x) + (0.449999988079071044921875 * patches.x));
    bool _1353 = color.x > color.y;
    bool _1359;
    if (_1353)
    {
        _1359 = color.z < 0.5;
    }
    else
    {
        _1359 = _1353;
    }
    if (_1359)
    {
        float row = dot(offset.xz, float2(3.4300000667572021484375, -0.64999997615814208984375)) + mod(dot(float2(_395.origin[0], _395.origin[2]), float2(3.4300000667572021484375, -0.64999997615814208984375)), 6.283185482025146484375);
        float fade = 1.0 - smoothstep(40.0, 115.0, dist);
        color *= (1.0 + ((0.12999999523162841796875 * sin(row)) * fade));
        finish.normal = fast::normalize(finish.normal + ((float3(0.17000000178813934326171875, 0.0, -0.02999999932944774627685546875) * cos(row)) * fade));
    }
    color *= mix(float3(1.0), mix(float3(0.930000007152557373046875, 0.930000007152557373046875, 0.89999997615814208984375), float3(1.10000002384185791015625, 1.019999980926513671875, 0.86000001430511474609375), float3(dry)), float3(green));
    color *= ((1.0 + (0.2599999904632568359375 * (broad.w - 0.5))) + (0.20000000298023223876953125 * (patches.w - 0.5)));
    int param_7 = layer;
    Face param_8 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float2 param_9 = float2(0.0);
    Grain param_10 = material(param_7, param_8, param_9, _395, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
    Face param_11 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float3 param_12 = color;
    Finish param_13 = finish;
    apply(param_10, param_11, param_12, param_13);
    color = param_12;
    finish = param_13;
}

static inline __attribute__((always_inline))
void asphalt(thread const float& wheel, thread const float& near, thread float3& color, thread Finish& finish, constant Frame& _395, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr)
{
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = 0.02300000004470348358154296875;
    float patches = noiseOn(param, param_1, _395, offset, noiseMap, noiseMapSmplr, stepX, stepY).w - 0.5;
    color = mix(color, float3(dot(color, float3(0.333000004291534423828125))), float3(0.5)) * float3(0.959999978542327880859375, 0.949999988079071044921875, 0.930000007152557373046875);
    color *= ((1.0 + (0.2199999988079071044921875 * patches)) + (0.0599999986588954925537109375 * wheel));
    int param_2 = 5;
    Face param_3 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float2 param_4 = float2(0.0);
    Grain param_5 = material(param_2, param_3, param_4, _395, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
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
void landscape(thread const float& dist, thread float3& color, thread Finish& finish, thread float& paving, constant Frame& _395, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr, thread float3& position, thread float2& uv, thread float2& secondary)
{
    float near = 1.0 - smoothstep(26.0, 90.0, dist);
    float pixel = fast::clamp(0.64999997615814208984375 * length(fwidth(offset.xz)), 0.008000000379979610443115234375, 1.39999997615814208984375);
    bool _1464 = color.x > 0.689999997615814208984375;
    bool _1470;
    if (_1464)
    {
        _1470 = color.y > 0.62000000476837158203125;
    }
    else
    {
        _1470 = _1464;
    }
    bool _1477;
    if (_1470)
    {
        _1477 = color.z > 0.63999998569488525390625;
    }
    else
    {
        _1477 = _1470;
    }
    bool town = _1477;
    Finish flatFinish = finish;
    if (town)
    {
        Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
        float param_1 = 0.046999998390674591064453125;
        color *= (1.0 + (0.20000000298023223876953125 * (noiseOn(param, param_1, _395, offset, noiseMap, noiseMapSmplr, stepX, stepY).x - 0.5)));
        float2 param_2 = position.xz * float2(1.0, 1.60000002384185791015625);
        float param_3 = near;
        float param_4 = pixel;
        float3 param_5 = color;
        Finish param_6 = finish;
        slabs(param_2, param_3, param_4, param_5, param_6, _395, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
        color = param_5;
        finish = param_6;
    }
    else
    {
        float param_7 = dist;
        float3 param_8 = color;
        Finish param_9 = finish;
        openGround(param_7, param_8, param_9, _395, offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
        color = param_8;
        finish = param_9;
    }
    paving = float(town);
    float verge = uv.x;
    if (verge > 2.400000095367431640625)
    {
        return;
    }
    float style = secondary.y;
    float station = secondary.x;
    float track = abs(uv.y);
    float road = smoothstep(-1.85000002384185791015625, -1.230000019073486328125, style);
    bool city = style < (-0.5);
    int param_10 = 2;
    Face param_11 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float2 param_12 = float2(0.0);
    Grain stones = material(param_10, param_11, param_12, _395, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
    float _1562;
    if (city)
    {
        _1562 = 1.0 - smoothstep(0.119999997317790985107421875 - pixel, 0.119999997317790985107421875 + pixel, verge);
    }
    else
    {
        _1562 = 1.0 - smoothstep(0.3499999940395355224609375, 1.4500000476837158203125, verge + ((1.10000002384185791015625 * near) * (0.449999988079071044921875 - stones.height)));
    }
    float shoulder = _1562;
    float3 _1589;
    if (city)
    {
        _1589 = float3(0.810000002384185791015625, 0.790000021457672119140625, 0.709999978542327880859375);
    }
    else
    {
        _1589 = float3(0.569999992847442626953125, 0.4900000095367431640625, 0.36000001430511474609375) * stones.tone;
    }
    float3 dirt = _1589;
    float cover = (1.0 - smoothstep(-pixel, pixel, verge)) * road;
    if (!city)
    {
        float3 param_13 = flatFinish.normal;
        Face param_14 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
        float2 param_15 = stones.slope;
        finish.normal = mix(finish.normal, tilt(param_13, param_14, param_15), float3(shoulder));
    }
    color = mix(color, dirt, float3(shoulder * mix(0.86000001430511474609375, 1.0, road)));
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
    asphalt(param_16, param_17, param_18, param_19, _395, offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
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
    Face param_29 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_30 = 0.829999983310699462890625;
    marking *= (0.800000011920928955078125 + (0.3499999940395355224609375 * smoothstep(0.300000011920928955078125, 0.550000011920928955078125, noiseOn(param_29, param_30, _395, offset, noiseMap, noiseMapSmplr, stepX, stepY).x)));
    deck = mix(deck, float3(0.87999999523162841796875, 0.87000000476837158203125, 0.790000021457672119140625), float3(fast::min(marking, 0.939999997615814208984375)));
    color = mix(color, deck, float3(cover));
    finish = Finish{ fast::normalize(mix(finish.normal, flatFinish.normal, float3(cover))), mix(finish.gloss, flatFinish.gloss, cover), mix(finish.open, flatFinish.open, cover) };
    paving = fast::max(paving, cover);
}

static inline __attribute__((always_inline))
void street(thread const float& dist, thread float3& color, thread Finish& finish, constant Frame& _395, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr, thread float3& position)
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
        asphalt(param, param_1, param_2, param_3, _395, offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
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
    Grain param_9 = material(param_6, param_7, param_8, _395, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
    Face param_10 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float3 param_11 = color;
    Finish param_12 = finish;
    apply(param_9, param_10, param_11, param_12);
    color = param_11;
    finish = param_12;
    finish.normal = fast::normalize(finish.normal + ((float3(tone.x, 0.0, tone.y) * near) * 0.017999999225139617919921875));
    Face param_13 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_14 = 0.071000002324581146240234375;
    color *= ((0.9700000286102294921875 + (0.300000011920928955078125 * (noiseOn(param_13, param_14, _395, offset, noiseMap, noiseMapSmplr, stepX, stepY).x - 0.5))) + ((near * 0.12999999523162841796875) * tone.x));
}

static inline __attribute__((always_inline))
Face faceOf(thread float3& n, thread const bool& bent)
{
    float3 a = abs(n);
    bool _768 = a.y > 0.999000012874603271484375;
    bool _784;
    if (!_768)
    {
        bool _783;
        if (bent)
        {
            _783 = a.y > fast::max(a.x, a.z);
        }
        else
        {
            _783 = bent;
        }
        _784 = _783;
    }
    else
    {
        _784 = _768;
    }
    if (_784)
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
void coat(thread const int& layer, thread const bool& bent, thread float3& color, thread Finish& finish, constant Frame& _395, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, texture2d_array<float> materialMap, sampler materialMapSmplr, texture2d_array<float> reliefMap, sampler reliefMapSmplr)
{
    float3 param = finish.normal;
    bool param_1 = bent;
    Face _1029 = faceOf(param, param_1);
    Face face = _1029;
    int param_2 = layer;
    Face param_3 = face;
    float2 param_4 = float2(0.0);
    Grain param_5 = material(param_2, param_3, param_4, _395, offset, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
    Face param_6 = face;
    float3 param_7 = color;
    Finish param_8 = finish;
    apply(param_5, param_6, param_7, param_8);
    color = param_7;
    finish = param_8;
    Face param_9 = face;
    float param_10 = 0.0529999993741512298583984375;
    color *= (1.0 + (0.23999999463558197021484375 * (noiseOn(param_9, param_10, _395, offset, noiseMap, noiseMapSmplr, stepX, stepY).x - 0.5)));
}

static inline __attribute__((always_inline))
void paint(thread const bool& bent, thread const float& near, thread float3& color, thread const Finish& finish, constant Frame& _395, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    float3 param = finish.normal;
    bool param_1 = bent;
    Face _1065 = faceOf(param, param_1);
    Face face = _1065;
    Face param_2 = face;
    float param_3 = 0.0610000006854534149169921875;
    float4 broad = noiseOn(param_2, param_3, _395, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_4 = face;
    float param_5 = 0.5299999713897705078125;
    float4 fine = noiseOn(param_4, param_5, _395, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    color *= ((1.0 + (0.100000001490116119384765625 * (broad.x - 0.5))) + (near * ((0.070000000298023223876953125 * (fine.w - 0.5)) + (0.0500000007450580596923828125 * (fine.y - 0.5)))));
}

static inline __attribute__((always_inline))
float3 linear(thread const float3& color)
{
    return color * ((color * ((color * 0.305306017398834228515625) + float3(0.6821711063385009765625))) + float3(0.01252287812530994415283203125));
}

static inline __attribute__((always_inline))
float2 surroundings(thread const float3& n, constant Frame& _395, thread float3& position, texture3d<float> skyVolume, sampler skyVolumeSmplr)
{
    if (_395.skylight.w == 0.0)
    {
        return float2(1.0, 0.0);
    }
    float3 cell = ((position - _395.skylight.xyz) + (n * 1.2000000476837158203125)) / float3(1.5);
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
    float2 _420 = renderUV(param);
    q.x = _420.x;
    q.y = _420.y;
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
        float4 _556 = float4(x.x, y[j], layer, q.z);
        float4 _568 = float4(x.y, y[j], layer, q.z);
        float4 _580 = float4(x.z, y[j], layer, q.z);
        float3 row = float3(spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _556.xy, uint(rint(_556.z)), _556.w), spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _568.xy, uint(rint(_568.z)), _568.w), spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _580.xy, uint(rint(_580.z)), _580.w));
        sum += (wy[j] * dot(row, wx));
    }
    return sum / 144.0;
}

static inline __attribute__((always_inline))
float sunlight(thread const float3& n, constant Frame& _395, texture2d_array<float> shadowMap, sampler shadowMapSmplr, thread float3& offset)
{
    float light = 0.0;
    float open = 1.0;
    for (int i = 0; (i < 3) && (open > 0.0040000001899898052215576171875); i++)
    {
        float4 scale = _395.cascade[i];
        if (scale.w == 0.0)
        {
            continue;
        }
        float3 q = (_395.shadowMatrix[i] * float4(offset + ((n * scale.x) * 1.5), 1.0)).xyz;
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
        float _695 = tent(param, param_1, param_2, shadowMap, shadowMapSmplr);
        light += (share * _695);
        open -= share;
    }
    return light + open;
}

static inline __attribute__((always_inline))
float2 ground(thread const float& scale, constant Frame& _395, thread float3& offset)
{
    float2 param = offset.xz;
    float2 param_1 = float2(_395.origin[0], _395.origin[2]);
    float param_2 = scale;
    return tiled(param, param_1, param_2);
}

static inline __attribute__((always_inline))
float2 rings(thread const float& scale, thread const float& seed, constant Frame& _395, thread float3& offset)
{
    float param = scale;
    float2 p = ground(param, _395, offset);
    float2 cell = floor(p) + floor(float2(_395.origin[0], _395.origin[2]) * scale);
    float2 param_1 = cell + float2(seed);
    float phase = (_395.time * 1.14999997615814208984375) + grain(param_1);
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
float3 wetGround(thread const float3& color, thread float3& n, thread float& film, thread const float& soak, thread const float& dist, constant Frame& _395, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    Face param = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_1 = 0.05200000107288360595703125;
    Face param_2 = Face{ float3(1.0, 0.0, 0.0), float3(0.0, 0.0, 1.0) };
    float param_3 = 0.17000000178813934326171875;
    float pool = (0.699999988079071044921875 * noiseOn(param, param_1, _395, offset, noiseMap, noiseMapSmplr, stepX, stepY).x) + (0.300000011920928955078125 * noiseOn(param_2, param_3, _395, offset, noiseMap, noiseMapSmplr, stepX, stepY).w);
    float puddle = smoothstep(0.4699999988079071044921875, 0.550000011920928955078125, pool) * smoothstep(0.3499999940395355224609375, 1.0, soak);
    film = soak * mix(0.60000002384185791015625, 1.0, puddle);
    float2 slope = float2(0.0);
    float close = 1.0 - smoothstep(9.0, 22.0, dist);
    if ((_395.weather.y > 0.0199999995529651641845703125) && (close > 0.0))
    {
        float param_4 = 3.099999904632568359375;
        float param_5 = 0.0;
        float param_6 = 4.30000019073486328125;
        float param_7 = 19.0;
        slope += (((((rings(param_4, param_5, _395, offset) + rings(param_6, param_7, _395, offset)) * 0.085000000894069671630859375) * close) * _395.weather.y) * (0.25 + (0.75 * puddle)));
    }
    n = fast::normalize(mix(n, float3(0.0, 1.0, 0.0), float3(0.89999997615814208984375 * puddle)) + float3(slope.x, 0.0, slope.y));
    return color * mix(1.0, 0.4600000083446502685546875, soak);
}

static inline __attribute__((always_inline))
float3 ambientLight(thread const float3& n, thread const float& open, constant Frame& _395, thread float3& airLight, thread float3& sunLight, thread float3& domeLight)
{
    float3 ground_1 = float3(0.23000000417232513427734375, 0.20000000298023223876953125, 0.1599999964237213134765625) * (domeLight + ((sunLight * 0.550000011920928955078125) * fast::max(_395.sun[1u], 0.0)));
    float3 outside = mix(ground_1, domeLight, float3(0.5 + (0.5 * n.y)));
    float2 side = fast::normalize(float2(_395.sun[0], _395.sun[2]) + float2(9.9999997473787516355514526367188e-05));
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
float3 skyMirror(thread const float3& ray, thread const float& town, constant Frame& _395, thread float3& airLight, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight)
{
    float3 param = ray;
    float3 param_1 = mix(airColor(param, _395, airLight, sunLight), zenithLight, float3(1.0 - exp((-4.0) * fast::max(ray.y, 0.0))));
    float3 param_2 = ray;
    float param_3 = town;
    return opposite(param_1, param_2, param_3, sunLight, domeLight);
}

static inline __attribute__((always_inline))
float3 reflectionAt(thread const float2& uv, texture2d<float> reflectionMap, sampler reflectionMapSmplr)
{
    float2 param = uv;
    float2 _2474 = renderUV(param);
    return reflectionMap.sample(reflectionMapSmplr, _2474).xyz;
}

static inline __attribute__((always_inline))
float3 undisplay(thread const float3& color)
{
    return (-log(float3(1.0) - fast::min(color * color, float3(0.9900000095367431640625)))) / float3(1.08000004291534423828125);
}

static inline __attribute__((always_inline))
float3 mirror(thread const float3& ray, thread const float2& shift, thread const float& blur, thread const float& dist, constant Frame& _395, thread float3& position, thread float3& airLight, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, texture2d<float> reflectionMap, sampler reflectionMapSmplr, thread float3& screen)
{
    float3 param = ray;
    float param_1 = (_395.reflectionPlane.y > 0.0) ? 0.0 : 0.60000002384185791015625;
    float3 sky = skyMirror(param, param_1, _395, airLight, sunLight, domeLight, zenithLight);
    if (_395.reflectionPlane.y <= 0.0)
    {
        return sky;
    }
    float level0 = 1.0 - smoothstep(0.0599999986588954925537109375, 0.300000011920928955078125, abs(position.y - _395.reflectionPlane.x));
    float range = 1.0 - smoothstep(45.0, 80.0, dist);
    if ((level0 * range) <= 0.0)
    {
        return sky;
    }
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
    return mix(sky, undisplay(param_7), float3(level0 * range));
}

static inline __attribute__((always_inline))
float wetFresnel(thread const float& facing)
{
    return 0.0500000007450580596923828125 + (0.949999988079071044921875 * powr(1.0 - fast::clamp(facing, 0.0, 1.0), 3.599999904632568359375));
}

static inline __attribute__((always_inline))
float highlight(thread const float3& n, thread const float3& v, thread const float3& l, thread const float& gloss)
{
    float sharp = exp2(2.0 + (9.0 * gloss));
    return (powr(fast::max(dot(n, fast::normalize(v + l)), 0.0), sharp) * (sharp + 8.0)) * 0.0397999994456768035888671875;
}

static inline __attribute__((always_inline))
uint4 lampCell(thread const int3& cell, thread const int& level0, const device Cells& _3159)
{
    return _3159.lampCells[cell.x + (64 * (cell.z + (64 * (cell.y + (16 * level0)))))];
}

static inline __attribute__((always_inline))
uint4 lampsNearby(thread float3& position, const device Cells& _3159, const device Lamps& _3196)
{
    for (int i = 0; i < 2; i++)
    {
        int3 cell = int3(floor((position - _3196.lampGrid[i].xyz) / float3(((device float*)&_3196.lampGrid[i])[3u])));
        bool _3212 = all(cell >= int3(0));
        bool _3219;
        if (_3212)
        {
            _3219 = all(cell < int3(64, 16, 64));
        }
        else
        {
            _3219 = _3212;
        }
        if (_3219)
        {
            int3 param = cell;
            int param_1 = i;
            return lampCell(param, param_1, _3159);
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
float lampOpen(thread const int& i, thread const float3& n, thread float3& position, const device Lamps& _3196, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float3 ray = position - float3(_3196.lamp[i].position);
    float3 size = abs(ray);
    ray += (n * (0.02999999932944774627685546875 + (0.0199999995529651641845703125 * fast::max(size.x, fast::max(size.y, size.z)))));
    size = abs(ray);
    float3 q = float3(ray.xy, ray.z);
    float face = 4.0;
    bool _3287 = size.x > size.y;
    bool _3295;
    if (_3287)
    {
        _3295 = size.x > size.z;
    }
    else
    {
        _3295 = _3287;
    }
    if (_3295)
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
    float2 place = float2(mod(_3196.lamp[i].place, 12.0), floor(_3196.lamp[i].place / 12.0));
    float compare = 0.5 + ((0.5 * (32.5 - (32.0 / ((depth * 0.9900000095367431640625) - 0.0199999995529651641845703125)))) / 31.5);
    float2 param = uv;
    float2 _3379 = renderUV(param);
    float4 _3387 = float4((place + _3379) / float2(12.0), face, compare);
    return spvDepthCast(lampShadow).sample_compare(lampShadowSmplr, _3387.xy, uint(rint(_3387.z)), _3387.w);
}

static inline __attribute__((always_inline))
float3 lampEnergy(thread const int& i, thread const float3& n, thread float3& l, thread float3& position, const device Lamps& _3196, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float3 delta = float3(_3196.lamp[i].position) - position;
    float d2 = dot(delta, delta);
    float edge = d2 * _3196.lamp[i].edge;
    l = delta * rsqrt(fast::max(d2, 9.9999997473787516355514526367188e-05));
    if (edge >= 1.0)
    {
        return float3(0.0);
    }
    float share = ((1.0 - (edge * edge)) * (1.0 - (edge * edge))) / (1.0 + (d2 * _3196.lamp[i].core));
    if (_3196.lamp[i].shade > 0.0)
    {
        int param = i;
        float3 param_1 = n;
        share *= mix(1.0, lampOpen(param, param_1, position, _3196, lampShadow, lampShadowSmplr), _3196.lamp[i].shade);
    }
    return float3(_3196.lamp[i].light) * (2.0 * share);
}

static inline __attribute__((always_inline))
float3 lampLight(thread const float3& base, thread const float3& n, thread const float3& v, thread const float& gloss, thread const float& shine, thread float3& position, const device Cells& _3159, const device Lamps& _3196, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    uint4 nearby = lampsNearby(position, _3159, _3196);
    float3 sum = float3(0.0);
    float3 param_4;
    for (int i = 0; i < 16; i++)
    {
        uint4 param = nearby;
        int param_1 = i;
        int id = lampAt(param, param_1);
        if (id == 255)
        {
            break;
        }
        int param_2 = id;
        float3 param_3 = n;
        float3 _3615 = lampEnergy(param_2, param_3, param_4, position, _3196, lampShadow, lampShadowSmplr);
        float3 l = param_4;
        float3 energy = _3615;
        float3 param_5 = n;
        float3 param_6 = v;
        float3 param_7 = l;
        float param_8 = gloss;
        sum += (energy * ((base * (0.1599999964237213134765625 + (0.839999973773956298828125 * fast::max(0.0, dot(n, l))))) + float3((shine * highlight(param_5, param_6, param_7, param_8)) * 0.0900000035762786865234375)));
    }
    return sum;
}

static inline __attribute__((always_inline))
float3 paneNormal(thread const float3& n, constant Frame& _395, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY)
{
    float3 param = n;
    bool param_1 = false;
    Face _2589 = faceOf(param, param_1);
    Face face = _2589;
    Face param_2 = face;
    float param_3 = 0.037000000476837158203125;
    float4 bend = noiseOn(param_2, param_3, _395, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    Face param_4 = face;
    float param_5 = 0.20999999344348907470703125;
    float4 wave = noiseOn(param_4, param_5, _395, offset, noiseMap, noiseMapSmplr, stepX, stepY);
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
float3 paneColor(thread const float3& room, thread float3& n, thread const float3& v, thread const float& open, thread const float& visible, constant Frame& _395, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& stepX, thread float3& stepY, thread float3& airLight, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight)
{
    float3 param = n;
    n = paneNormal(param, _395, offset, noiseMap, noiseMapSmplr, stepX, stepY);
    float3 ray = reflect(-v, n);
    float3 param_1 = ray;
    float3 param_2 = skyColor(param_1, _395, noiseMap, noiseMapSmplr, airLight, sunLight, domeLight, zenithLight);
    float3 param_3 = ray;
    float param_4 = 0.800000011920928955078125;
    float3 image = opposite(param_2, param_3, param_4, sunLight, domeLight) * mix(0.20000000298023223876953125, 1.0, open);
    float3 param_5 = n;
    float3 param_6 = v;
    float3 param_7 = float3(_395.sun);
    float param_8 = 0.86000001430511474609375;
    image += (((sunLight * visible) * highlight(param_5, param_6, param_7, param_8)) * 0.5);
    float param_9 = fast::max(dot(n, v), 0.0);
    return mix(room * 0.62000000476837158203125, image, float3(0.0900000035762786865234375 + (0.910000026226043701171875 * fresnel(param_9))));
}

static inline __attribute__((always_inline))
float3 roomLight(thread const float3& color, thread float3& position)
{
    float2 pane = floor(float2(position.x + position.z, position.y) * float2(0.4099999964237213134765625, 0.3300000131130218505859375));
    float2 param = pane;
    float pick = grain(param);
    float3 warm = mix(float3(1.0, 0.519999980926513671875, 0.17000000178813934326171875), float3(1.0, 0.7799999713897705078125, 0.4799999892711639404296875), float3(pick));
    float2 param_1 = pane + float2(7.30000019073486328125);
    return (warm * (0.300000011920928955078125 + (0.550000011920928955078125 * grain(param_1)))) * (0.7799999713897705078125 + (0.2199999988079071044921875 * sin(position.y * 2.099999904632568359375)));
}

static inline __attribute__((always_inline))
float2 waves(constant Frame& _395, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float param = 0.0309999994933605194091796875;
    float2 slow = noiseMap.sample(noiseMapSmplr, (ground(param, _395, offset) + (float2(0.0041999998502433300018310546875, 0.002700000070035457611083984375) * _395.time))).xw - float2(0.5);
    float param_1 = 0.1270000040531158447265625;
    float2 quick = noiseMap.sample(noiseMapSmplr, (ground(param_1, _395, offset) + (float2(-0.010999999940395355224609375, 0.008299999870359897613525390625) * _395.time))).wx - float2(0.5);
    float param_2 = 0.430000007152557373046875;
    float2 small = noiseMap.sample(noiseMapSmplr, (ground(param_2, _395, offset) + (float2(0.0309999994933605194091796875, -0.02199999988079071044921875) * _395.time))).xw - float2(0.5);
    return ((slow * 0.4199999868869781494140625) + (quick * 0.439999997615814208984375)) + (small * 0.300000011920928955078125);
}

static inline __attribute__((always_inline))
float3 waterColor(thread const float3& v, thread const float& dist, thread const float& visible, thread const float3& depth, thread const float& swell, constant Frame& _395, thread float3& offset, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position, thread float3& airLight, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, texture2d<float> reflectionMap, sampler reflectionMapSmplr, thread float3& screen)
{
    float2 slope = waves(_395, offset, noiseMap, noiseMapSmplr) * swell;
    float3 n = fast::normalize(float3(slope.x, 1.0, slope.y));
    float3 ray = reflect(-v, n);
    ray.y = abs(ray.y) + 0.02999999932944774627685546875;
    float param = fast::max(dot(n, v), 0.04500000178813934326171875);
    float edge = fresnel(param);
    float3 body = depth * (domeLight + (((sunLight * 0.449999988079071044921875) * fast::max(_395.sun[1u], 0.0)) * visible));
    float3 param_1 = fast::normalize(ray);
    float2 param_2 = slope * float2(0.0900000035762786865234375, 0.1599999964237213134765625);
    float param_3 = 1.0;
    float param_4 = dist;
    float3 image = mirror(param_1, param_2, param_3, param_4, _395, position, airLight, sunLight, domeLight, zenithLight, reflectionMap, reflectionMapSmplr, screen);
    float3 param_5 = n;
    float3 param_6 = v;
    float3 param_7 = float3(_395.sun);
    float param_8 = 0.7799999713897705078125;
    float3 glint = ((sunLight * highlight(param_5, param_6, param_7, param_8)) * visible) * 0.0599999986588954925537109375;
    return mix(body, image, float3(edge)) + glint;
}

static inline __attribute__((always_inline))
float contactShade(thread const float& dist, constant Frame& _395, thread float3& position)
{
    float strength = 0.0;
    for (int i = 0; i < _395.contactCount; i++)
    {
        float3 from = position - _395.contact[2 * i].xyz;
        if (dot(from, from) > 0.63999998569488525390625)
        {
            continue;
        }
        float3 edge = _395.contact[(2 * i) + 1].xyz - _395.contact[2 * i].xyz;
        float u = fast::clamp(dot(from, edge) / fast::max(9.9999997473787516355514526367188e-05, dot(edge, edge)), 0.0, 1.0);
        float3 delta = from - (edge * u);
        float d2 = dot(delta.xz, delta.xz);
        float fade = exp2((-12.0) * abs(delta.y));
        strength = fast::max(strength, fade * ((0.550000011920928955078125 * exp2((-89.0) * d2)) + (0.23999999463558197021484375 * exp2((-11.0) * d2))));
    }
    return 1.0 - (strength * (1.0 - smoothstep(7.5, 11.0, dist)));
}

static inline __attribute__((always_inline))
float3 hazeAt(thread const float& distanceToEye, constant Frame& _395, thread float3& position)
{
    float fog = _395.weather.z;
    float _1923;
    if (_395.fogDistance > 0.0)
    {
        _1923 = _395.fogDistance;
    }
    else
    {
        _1923 = 3140.0;
    }
    float reach = _1923;
    float density = ((0.0003600000054575502872467041015625 * (3140.0 / reach)) + (0.001550000044517219066619873046875 * _395.weather.y)) + (((0.02099999971687793731689453125 * fog) * fog) * fog);
    float low = exp((-0.006000000052154064178466796875) * fast::max(0.0, fast::min(position.y, _395.eye[1u])));
    density *= mix(1.0, fast::max(0.4199999868869781494140625, low), fog);
    float3 scatter = mix(float3(0.7200000286102294921875, 1.0, 1.41999995708465576171875), float3(1.0), float3(fast::clamp(fog + _395.weather.y, 0.0, 1.0)));
    float3 fade = float3(1.0) - exp(scatter * ((-fast::max(0.0, distanceToEye - 3.0)) * density));
    return mix(fade, float3(1.0), float3(smoothstep(0.4600000083446502685546875 * reach, reach, distanceToEye)));
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _395 [[buffer(0)]], constant Draw& _3463 [[buffer(1)]], const device Lamps& _3196 [[buffer(2)]], const device Cells& _3159 [[buffer(3)]], texture2d<float> texture0 [[texture(0)]], texture2d_array<float> shadowMap [[texture(1)]], texture2d<float> noiseMap [[texture(3)]], texture2d_array<float> materialMap [[texture(4)]], texture2d_array<float> reliefMap [[texture(5)]], texture2d<float> reflectionMap [[texture(6)]], texture3d<float> skyVolume [[texture(7)]], texture2d_array<float> lampShadow [[texture(8)]], sampler texture0Smplr [[sampler(0)]], sampler shadowMapSmplr [[sampler(1)]], sampler noiseMapSmplr [[sampler(3)]], sampler materialMapSmplr [[sampler(4)]], sampler reliefMapSmplr [[sampler(5)]], sampler reflectionMapSmplr [[sampler(6)]], sampler skyVolumeSmplr [[sampler(7)]], sampler lampShadowSmplr [[sampler(8)]], bool gl_FrontFacing [[front_facing]])
{
    rpc_main_out out = {};
    float3 position = in.offset + float3(_395.origin);
    float3 stepX;
    float3 stepY;
    if (_3463.surface == 13)
    {
        out.finalColor = rainColor(_395, in.offset, in.uv, in.secondary, in.domeLight);
        return out;
    }
    float dist = length(in.offset);
    float3 v = (-in.offset) / float3(dist);
    stepX = dfdx(in.offset);
    stepY = dfdy(in.offset);
    int param = 8;
    if (tagged(param, _3463, in.tint))
    {
        float3 param_1 = -v;
        float3 param_2 = skyColor(param_1, _395, noiseMap, noiseMapSmplr, in.airLight, in.sunLight, in.domeLight, in.zenithLight);
        out.finalColor = float4(display(param_2), 1.0);
        return out;
    }
    float3 n = fast::normalize(in.normal);
    bool _3740 = _3463.surface == 12;
    bool _3747;
    if (_3740)
    {
        _3747 = !gl_FrontFacing;
    }
    else
    {
        _3747 = _3740;
    }
    if (_3747)
    {
        n = -n;
    }
    bool bent = dot(fwidth(in.normal), float3(1.0)) > 1.9999999494757503271102905273438e-05;
    float close = 1.0 - smoothstep(14.0, 48.0, dist);
    float3 _3766;
    if (_3463.surface == 12)
    {
        _3766 = texture0.sample(texture0Smplr, in.uv).xyz * _3463.colDiffuse.xyz;
    }
    else
    {
        _3766 = in.tint.xyz;
    }
    float3 base = _3766;
    float paving = 0.0;
    int layer = tag(_3463, in.tint) - 32;
    bool leaf = (layer == 12) || (layer == 13);
    Finish finish = Finish{ n, 0.3499999940395355224609375, 1.0 };
    int param_3 = 16;
    if (tagged(param_3, _3463, in.tint))
    {
        float param_4 = dist;
        float3 param_5 = base;
        Finish param_6 = finish;
        float param_7;
        landscape(param_4, param_5, param_6, param_7, _395, in.offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, position, in.uv, in.secondary);
        base = param_5;
        finish = param_6;
        paving = param_7;
    }
    else
    {
        int param_8 = 20;
        if (tagged(param_8, _3463, in.tint))
        {
            float param_9 = dist;
            float3 param_10 = base;
            Finish param_11 = finish;
            street(param_9, param_10, param_11, _395, in.offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr, position);
            base = param_10;
            finish = param_11;
            paving = 1.0;
        }
        else
        {
            if ((layer >= 0) && (layer <= 13))
            {
                int param_12 = layer;
                bool param_13 = bent;
                float3 param_14 = base;
                Finish param_15 = finish;
                coat(param_12, param_13, param_14, param_15, _395, in.offset, noiseMap, noiseMapSmplr, stepX, stepY, materialMap, materialMapSmplr, reliefMap, reliefMapSmplr);
                base = param_14;
                finish = param_15;
            }
            else
            {
                int param_16 = 255;
                bool _3847 = tagged(param_16, _3463, in.tint);
                bool _3853;
                if (!_3847)
                {
                    int param_17 = 0;
                    _3853 = tagged(param_17, _3463, in.tint);
                }
                else
                {
                    _3853 = _3847;
                }
                if (_3853)
                {
                    bool param_18 = bent;
                    float param_19 = close;
                    float3 param_20 = base;
                    Finish param_21 = finish;
                    paint(param_18, param_19, param_20, param_21, _395, in.offset, noiseMap, noiseMapSmplr, stepX, stepY);
                    base = param_20;
                    finish = param_21;
                }
            }
        }
    }
    n = finish.normal;
    float3 param_22 = fast::max(base, float3(0.0));
    base = linear(param_22);
    float3 param_23 = fast::normalize(in.normal);
    float2 around = surroundings(param_23, _395, position, skyVolume, skyVolumeSmplr);
    float open = around.x;
    float hollow = finish.open;
    float3 param_24 = fast::normalize(in.normal);
    float visible = sunlight(param_24, _395, shadowMap, shadowMapSmplr, in.offset);
    float gloss = finish.gloss;
    float film = 0.0;
    int param_25 = 16;
    bool _3896 = tagged(param_25, _3463, in.tint);
    bool _3902;
    if (!_3896)
    {
        int param_26 = 20;
        _3902 = tagged(param_26, _3463, in.tint);
    }
    else
    {
        _3902 = _3896;
    }
    bool ground_1 = _3902;
    bool _3909;
    if (ground_1)
    {
        _3909 = _395.weather.w > 0.004999999888241291046142578125;
    }
    else
    {
        _3909 = ground_1;
    }
    bool _3915;
    if (_3909)
    {
        _3915 = n.y > 0.7200000286102294921875;
    }
    else
    {
        _3915 = _3909;
    }
    if (_3915)
    {
        float soak = (_395.weather.w * mix(0.449999988079071044921875, 1.0, paving)) * (1.0 - around.y);
        float3 param_27 = base;
        float3 param_28 = n;
        float param_29 = film;
        float param_30 = soak;
        float param_31 = dist;
        float3 _3938 = wetGround(param_27, param_28, param_29, param_30, param_31, _395, in.offset, noiseMap, noiseMapSmplr, stepX, stepY);
        n = param_28;
        film = param_29;
        base = _3938;
        film *= paving;
        gloss = mix(0.449999988079071044921875, 0.86000001430511474609375, film);
    }
    float incidence = fast::max(dot(n, float3(_395.sun)), 0.0);
    if (leaf)
    {
        incidence = (0.7200000286102294921875 * fast::max((dot(n, float3(_395.sun)) + 0.3499999940395355224609375) / 1.35000002384185791015625, 0.0)) + (0.20000000298023223876953125 * powr(fast::max(dot(-v, float3(_395.sun)), 0.0), 3.0));
    }
    float3 param_32 = n;
    float param_33 = open;
    float3 rgb = base * ((ambientLight(param_32, param_33, _395, in.airLight, in.sunLight, in.domeLight) * hollow) + ((in.sunLight * visible) * incidence));
    if (film > 0.0)
    {
        float3 ray = reflect(-v, n);
        float3 param_34 = ray;
        float2 param_35 = n.xz * float2(0.100000001490116119384765625, 0.2199999988079071044921875);
        float param_36 = 1.39999997615814208984375 - film;
        float param_37 = dist;
        float3 image = mirror(param_34, param_35, param_36, param_37, _395, position, in.airLight, in.sunLight, in.domeLight, in.zenithLight, reflectionMap, reflectionMapSmplr, in.screen) * mix(0.3499999940395355224609375, 1.0, open);
        float param_38 = dot(n, v);
        rgb = mix(rgb, image, float3(film * wetFresnel(param_38)));
        float3 param_39 = n;
        float3 param_40 = v;
        float3 param_41 = float3(_395.sun);
        float param_42 = gloss;
        rgb += ((((in.sunLight * visible) * film) * highlight(param_39, param_40, param_41, param_42)) * 0.039999999105930328369140625);
    }
    float3 param_43 = base;
    float3 param_44 = n;
    float3 param_45 = v;
    float param_46 = gloss;
    float param_47 = film;
    rgb += lampLight(param_43, param_44, param_45, param_46, param_47, position, _3159, _3196, lampShadow, lampShadowSmplr);
    int param_48 = 21;
    bool _4061 = tagged(param_48, _3463, in.tint);
    bool _4068;
    if (!_4061)
    {
        int param_49 = 22;
        _4068 = tagged(param_49, _3463, in.tint);
    }
    else
    {
        _4068 = _4061;
    }
    if (_4068)
    {
        float3 param_50 = rgb;
        float3 param_51 = fast::normalize(in.normal);
        float3 param_52 = v;
        float param_53 = open;
        float param_54 = visible;
        float3 _4082 = paneColor(param_50, param_51, param_52, param_53, param_54, _395, in.offset, noiseMap, noiseMapSmplr, stepX, stepY, in.airLight, in.sunLight, in.domeLight, in.zenithLight);
        rgb = _4082;
    }
    int param_55 = 1;
    if (tagged(param_55, _3463, in.tint))
    {
        float3 param_56 = in.tint.xyz;
        rgb = linear(param_56) * 1.89999997615814208984375;
    }
    int param_57 = 24;
    if (tagged(param_57, _3463, in.tint))
    {
        float3 param_58 = in.tint.xyz;
        rgb = mix(rgb * float3(0.36000001430511474609375, 0.4699999988079071044921875, 0.7200000286102294921875), linear(param_58) * 5.0, float3(_395.skySun.w));
    }
    int param_59 = 22;
    if (tagged(param_59, _3463, in.tint))
    {
        float3 param_60 = base;
        rgb += (roomLight(param_60, position) * (1.0 - smoothstep(-0.119999997317790985107421875, 0.100000001490116119384765625, _395.skySun.y)));
    }
    int param_61 = 3;
    if (tagged(param_61, _3463, in.tint))
    {
        float3 param_62 = v;
        float param_63 = dist;
        float param_64 = visible;
        float3 param_65 = float3(0.0350000001490116119384765625, 0.125, 0.115000002086162567138671875);
        float param_66 = 0.550000011920928955078125;
        rgb = waterColor(param_62, param_63, param_64, param_65, param_66, _395, in.offset, noiseMap, noiseMapSmplr, position, in.airLight, in.sunLight, in.domeLight, in.zenithLight, reflectionMap, reflectionMapSmplr, in.screen);
    }
    int param_67 = 6;
    if (tagged(param_67, _3463, in.tint))
    {
        float3 param_68 = v;
        float param_69 = dist;
        float param_70 = visible;
        float3 param_71 = float3(0.01200000010430812835693359375, 0.07500000298023223876953125, 0.0949999988079071044921875);
        float param_72 = 1.0;
        rgb = waterColor(param_68, param_69, param_70, param_71, param_72, _395, in.offset, noiseMap, noiseMapSmplr, position, in.airLight, in.sunLight, in.domeLight, in.zenithLight, reflectionMap, reflectionMapSmplr, in.screen);
    }
    bool _4158 = dist < 11.0;
    bool _4164;
    if (_4158)
    {
        _4164 = n.y > 0.64999997615814208984375;
    }
    else
    {
        _4164 = _4158;
    }
    if (_4164)
    {
        float param_73 = dist;
        rgb *= contactShade(param_73, _395, position);
    }
    float3 param_74 = -v;
    float param_75 = dist;
    float3 param_76 = mix(rgb, airColor(param_74, _395, in.airLight, in.sunLight), hazeAt(param_75, _395, position));
    out.finalColor = float4(display(param_76), 1.0);
    return out;
}
