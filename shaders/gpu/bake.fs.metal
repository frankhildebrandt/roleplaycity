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

struct Cell
{
    float radius;
    float boundary;
    float id;
};

struct Mark
{
    float cover;
    float id;
    float along;
};

struct Sample
{
    float3 color;
    float height;
    float roughness;
    float open;
    float depth;
};

struct Draw
{
    int layer;
    float side;
};

constant spvUnsafeArray<float, 16> _3104 = spvUnsafeArray<float, 16>({ 0.550000011920928955078125, 0.5, 0.800000011920928955078125, 0.3300000131130218505859375, 0.2800000011920928955078125, 0.62000000476837158203125, 0.4199999868869781494140625, 0.5, 0.5, 0.4199999868869781494140625, 0.62000000476837158203125, 0.699999988079071044921875, 0.449999988079071044921875, 0.550000011920928955078125, 0.12999999523162841796875, 0.800000011920928955078125 });
constant spvUnsafeArray<float, 16> _3106 = spvUnsafeArray<float, 16>({ 0.0, 0.01200000010430812835693359375, 0.02999999932944774627685546875, 0.0, 0.039999999105930328369140625, 0.0, 0.0, 0.0, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0 });

struct rpc_main_out
{
    float4 colorMap [[color(0)]];
    float4 reliefMap [[color(1)]];
};

static inline __attribute__((always_inline))
int2 wrap(thread const int2& cell, thread const int2& period)
{
    return spvSMod(cell + (int2(32) * period), period);
}

static inline __attribute__((always_inline))
float hashAt(thread const int2& cell, thread const int& channel, thread const int& seed)
{
    uint h = ((uint(seed) ^ (uint(cell.x) * 374761393u)) ^ (uint(cell.y) * 668265263u)) ^ (uint(channel) * 1274126177u);
    h = (h ^ (h >> uint(16))) * 2246822519u;
    return float(h ^ (h >> uint(13))) / 4294967296.0;
}

static inline __attribute__((always_inline))
float field(thread const float2& uv, thread const int2& period, thread const int& seed)
{
    float2 p = uv * float2(period);
    float2 t = smoothstep(float2(0.0), float2(1.0), fract(p));
    int2 cell = int2(floor(p));
    int2 param = cell;
    int2 param_1 = period;
    int2 a = wrap(param, param_1);
    int2 param_2 = cell + int2(1);
    int2 param_3 = period;
    int2 b = wrap(param_2, param_3);
    int2 param_4 = a;
    int param_5 = 0;
    int param_6 = seed;
    int2 param_7 = int2(b.x, a.y);
    int param_8 = 0;
    int param_9 = seed;
    int2 param_10 = int2(a.x, b.y);
    int param_11 = 0;
    int param_12 = seed;
    int2 param_13 = b;
    int param_14 = 0;
    int param_15 = seed;
    return mix(mix(hashAt(param_4, param_5, param_6), hashAt(param_7, param_8, param_9), t.x), mix(hashAt(param_10, param_11, param_12), hashAt(param_13, param_14, param_15), t.x), t.y);
}

static inline __attribute__((always_inline))
float _noise(thread const float2& uv, thread const int& period, thread const int& seed)
{
    float2 param = uv;
    int2 param_1 = int2(period);
    int param_2 = seed;
    return field(param, param_1, param_2);
}

static inline __attribute__((always_inline))
float fbm(thread const float2& uv, thread const int& period, thread const int& seed, thread const int& octaves, thread const float& gain)
{
    float sum = 0.0;
    float total = 0.0;
    float weight = 1.0;
    for (int i = 0; i < octaves; i++)
    {
        float2 param = uv;
        int param_1 = period << i;
        int param_2 = seed + (17 * i);
        sum += (weight * _noise(param, param_1, param_2));
        total += weight;
        weight *= gain;
    }
    return sum / total;
}

static inline __attribute__((always_inline))
Mark marks(thread const float2& uv, thread const int& period, thread const int& seed, thread const float2& size, thread const float& angle, thread const float& spread)
{
    float2 p = uv * float(period);
    int2 cell = int2(floor(p));
    Mark top = Mark{ 0.0, 0.0, 0.0 };
    float _575;
    for (int i = 0; i < 9; i++)
    {
        int2 at = (cell + int2(spvSMod(i, 3), i / 3)) - int2(1);
        int2 param = at;
        int2 param_1 = int2(period);
        int2 key = wrap(param, param_1);
        int2 param_2 = key;
        int param_3 = 0;
        int param_4 = seed;
        int2 param_5 = key;
        int param_6 = 1;
        int param_7 = seed;
        float2 from = (p - float2(at)) - float2(hashAt(param_2, param_3, param_4), hashAt(param_5, param_6, param_7));
        int2 param_8 = key;
        int param_9 = 2;
        int param_10 = seed;
        float id = hashAt(param_8, param_9, param_10);
        int2 param_11 = key;
        int param_12 = 3;
        int param_13 = seed;
        float turn = angle + (((hashAt(param_11, param_12, param_13) - 0.5) * 6.283185482025146484375) * spread);
        float2 axis = float2(cos(turn), sin(turn));
        float along = (2.0 * dot(from, axis)) / (size.x * (0.60000002384185791015625 + (0.4000000059604644775390625 * id)));
        float across = (2.0 * abs((from.y * axis.x) - (from.x * axis.y))) / (size.y * fast::max(1.0 - (along * along), 0.001000000047497451305389404296875));
        if (abs(along) < 1.0)
        {
            _575 = 1.0 - smoothstep(0.699999988079071044921875, 1.0, across);
        }
        else
        {
            _575 = 0.0;
        }
        float cover = _575;
        bool _585 = cover > 0.0;
        bool _592;
        if (_585)
        {
            _592 = id >= top.id;
        }
        else
        {
            _592 = _585;
        }
        if (_592)
        {
            top = Mark{ cover, id, 0.5 + (0.5 * along) };
        }
    }
    return top;
}

static inline __attribute__((always_inline))
Sample grass(thread const float2& uv)
{
    float2 param = uv;
    int param_1 = 4;
    int param_2 = 1;
    int param_3 = 4;
    float param_4 = 0.5;
    float lush = fbm(param, param_1, param_2, param_3, param_4);
    float depth = 0.0;
    float3 color = mix(float3(0.2700000107288360595703125, 0.319999992847442626953125, 0.1500000059604644775390625), float3(0.3400000035762786865234375, 0.4000000059604644775390625, 0.189999997615814208984375), float3(lush));
    for (int i = 0; i < 4; i++)
    {
        float2 param_5 = uv;
        int param_6 = 40 + (9 * i);
        int param_7 = 3 + (11 * i);
        float2 param_8 = float2(1.89999997615814208984375, 0.17000000178813934326171875);
        float param_9 = 1.2000000476837158203125;
        float param_10 = 0.800000011920928955078125;
        Mark blade = marks(param_5, param_6, param_7, param_8, param_9, param_10);
        float light = ((0.2800000011920928955078125 + (0.1599999964237213134765625 * float(i))) * (0.64999997615814208984375 + (0.5 * blade.along))) + (0.180000007152557373046875 * blade.id);
        float3 fresh = mix(float3(0.2899999916553497314453125, 0.37000000476837158203125, 0.1599999964237213134765625), float3(0.60000002384185791015625, 0.689999997615814208984375, 0.3400000035762786865234375), float3(light));
        color = mix(color, mix(fresh, float3(0.699999988079071044921875, 0.660000026226043701171875, 0.4199999868869781494140625) * (0.5 + (0.60000002384185791015625 * light)), float3(step(0.939999997615814208984375, blade.id))), float3(0.89999997615814208984375 * blade.cover));
        depth = mix(depth, light, blade.cover);
    }
    return Sample{ color * (0.87999999523162841796875 + (0.23999999463558197021484375 * lush)), depth, 0.920000016689300537109375, 0.60000002384185791015625 + (0.4000000059604644775390625 * depth), 0.0130000002682209014892578125 };
}

static inline __attribute__((always_inline))
float2 warp(thread const float2& uv, thread const int& period, thread const int& seed, thread const float& strength)
{
    float2 param = uv;
    int param_1 = period;
    int param_2 = seed;
    float2 param_3 = uv;
    int param_4 = period;
    int param_5 = seed + 1;
    return uv + ((float2(_noise(param, param_1, param_2), _noise(param_3, param_4, param_5)) - float2(0.5)) * strength);
}

static inline __attribute__((always_inline))
Cell cells(thread const float2& uv, thread const int2& count, thread const int& seed)
{
    float2 p = uv * float2(count);
    int2 cell = int2(floor(p));
    float nearest = 9.0;
    float second = 9.0;
    float id = 0.0;
    for (int i = 0; i < 9; i++)
    {
        int2 at = (cell + int2(spvSMod(i, 3), i / 3)) - int2(1);
        int2 param = at;
        int2 param_1 = count;
        int2 key = wrap(param, param_1);
        int2 param_2 = key;
        int param_3 = 0;
        int param_4 = seed;
        int2 param_5 = key;
        int param_6 = 1;
        int param_7 = seed;
        float2 from = (p - float2(at)) - mix(float2(0.1500000059604644775390625), float2(0.85000002384185791015625), float2(hashAt(param_2, param_3, param_4), hashAt(param_5, param_6, param_7)));
        float d = dot(from, from);
        if (d < nearest)
        {
            second = nearest;
            nearest = d;
            int2 param_8 = key;
            int param_9 = 2;
            int param_10 = seed;
            id = hashAt(param_8, param_9, param_10);
        }
        else
        {
            second = fast::min(second, d);
        }
    }
    return Cell{ sqrt(nearest), sqrt(second) - sqrt(nearest), id };
}

static inline __attribute__((always_inline))
Sample soil(thread const float2& uv)
{
    float2 param = uv;
    int param_1 = 31;
    int param_2 = 0;
    int param_3 = 5;
    float param_4 = 0.7200000286102294921875;
    float grit = fbm(param, param_1, param_2, param_3, param_4);
    float2 param_5 = uv;
    int param_6 = 4;
    int param_7 = 4;
    int param_8 = 3;
    float param_9 = 0.5;
    float damp = fbm(param_5, param_6, param_7, param_8, param_9);
    float2 param_10 = uv;
    int param_11 = 47;
    int param_12 = 6;
    float param_13 = 0.01200000010430812835693359375;
    float2 param_14 = warp(param_10, param_11, param_12, param_13);
    int2 param_15 = int2(43);
    int param_16 = 1;
    Cell crumb = cells(param_14, param_15, param_16);
    float2 param_17 = uv;
    int2 param_18 = int2(19);
    int param_19 = 12;
    Cell pebble = cells(param_17, param_18, param_19);
    float lump = step(0.4000000059604644775390625, crumb.id) * (1.0 - smoothstep(0.119999997317790985107421875, 0.4600000083446502685546875, crumb.radius));
    float stone = step(0.89999997615814208984375, pebble.id) * (1.0 - smoothstep(0.100000001490116119384765625, 0.23999999463558197021484375, pebble.radius + (0.100000001490116119384765625 * grit)));
    float3 color = mix(float3(0.2199999988079071044921875, 0.1500000059604644775390625, 0.100000001490116119384765625), float3(0.680000007152557373046875, 0.5299999713897705078125, 0.37000000476837158203125), float3(fast::clamp(((((0.920000016689300537109375 * grit) + (0.1599999964237213134765625 * lump)) + (0.3400000035762786865234375 * stone)) - (0.300000011920928955078125 * damp)) + 0.0599999986588954925537109375, 0.0, 1.0)));
    float height = ((0.449999988079071044921875 * grit) + (0.2599999904632568359375 * lump)) + (0.3400000035762786865234375 * stone);
    for (int i = 0; i < 2; i++)
    {
        float2 param_20 = uv;
        int param_21 = 27 + (14 * i);
        int param_22 = 9 + (7 * i);
        float2 param_23 = float2(1.89999997615814208984375, 0.100000001490116119384765625);
        float param_24 = 0.0;
        float param_25 = 1.0;
        Mark litter = marks(param_20, param_21, param_22, param_23, param_24, param_25);
        color = mix(color, mix(float3(0.3300000131130218505859375, 0.2199999988079071044921875, 0.12999999523162841796875), float3(0.699999988079071044921875, 0.560000002384185791015625, 0.36000001430511474609375), float3(litter.id)), float3(0.62000000476837158203125 * litter.cover));
        height += (0.100000001490116119384765625 * litter.cover);
    }
    return Sample{ color, height, 0.939999997615814208984375 - (0.300000011920928955078125 * damp), 0.699999988079071044921875 + (0.300000011920928955078125 * smoothstep(0.25, 0.60000002384185791015625, height)), 0.01400000043213367462158203125 };
}

static inline __attribute__((always_inline))
Sample gravel(thread const float2& uv)
{
    float2 param = uv;
    int param_1 = 48;
    int param_2 = 5;
    int param_3 = 3;
    float param_4 = 0.60000002384185791015625;
    float dust = fbm(param, param_1, param_2, param_3, param_4);
    float height = 0.100000001490116119384765625 * dust;
    float3 color = mix(float3(0.23999999463558197021484375, 0.20999999344348907470703125, 0.180000007152557373046875), float3(0.5, 0.4600000083446502685546875, 0.4000000059604644775390625), float3(dust));
    for (int i = 0; i < 3; i++)
    {
        float2 param_5 = uv + float2(0.310000002384185791015625 * float(i));
        int2 param_6 = int2(66 - (21 * i));
        int param_7 = 2 + (9 * i);
        Cell stone = cells(param_5, param_6, param_7);
        float size = mix(0.3400000035762786865234375, 0.560000002384185791015625, fract(stone.id * 13.69999980926513671875));
        float dome = 1.0 - powr(stone.radius / size, 2.0);
        bool _958 = dome <= 0.0;
        bool _969;
        if (!_958)
        {
            _969 = stone.id > (0.920000016689300537109375 - (0.23999999463558197021484375 * float(i)));
        }
        else
        {
            _969 = _958;
        }
        if (_969)
        {
            continue;
        }
        float tone = (0.2599999904632568359375 + (0.519999980926513671875 * fract(stone.id * 7.30000019073486328125))) + (0.23999999463558197021484375 * (dust - 0.5));
        float3 tint = mix(float3(0.949999988079071044921875, 0.89999997615814208984375, 0.819999992847442626953125), float3(0.839999973773956298828125, 0.87000000476837158203125, 0.89999997615814208984375), float3(fract(stone.id * 31.0)));
        color = (tint * tone) * mix(0.62000000476837158203125, 1.0, smoothstep(0.0, 0.449999988079071044921875, dome));
        height = (0.1599999964237213134765625 + (0.100000001490116119384765625 * float(i))) + ((0.2199999988079071044921875 + (0.12999999523162841796875 * float(i))) * sqrt(dome));
    }
    return Sample{ color, height, 0.85000002384185791015625, 0.449999988079071044921875 + (0.550000011920928955078125 * smoothstep(0.07999999821186065673828125, 0.4000000059604644775390625, height)), 0.0199999995529651641845703125 };
}

static inline __attribute__((always_inline))
Sample sand(thread const float2& uv)
{
    float2 param = uv;
    int2 param_1 = int2(4, 7);
    int param_2 = 0;
    float drift = field(param, param_1, param_2);
    float2 param_3 = uv;
    int2 param_4 = int2(9, 3);
    int param_5 = 5;
    float phase = 6.283185482025146484375 * (((9.0 * uv.y) + (0.949999988079071044921875 * drift)) + (0.3499999940395355224609375 * field(param_3, param_4, param_5)));
    float ridge = (0.5 + (0.4099999964237213134765625 * sin(phase))) - (0.14000000059604644775390625 * sin(2.0 * phase));
    float2 param_6 = uv;
    int param_7 = 310;
    int param_8 = 1;
    float grain = _noise(param_6, param_7, param_8);
    float2 param_9 = uv;
    int param_10 = 147;
    int param_11 = 2;
    float fleck = _noise(param_9, param_10, param_11);
    float tone = (((0.37999999523162841796875 + (0.119999997317790985107421875 * ridge)) + (0.2599999904632568359375 * grain)) + (0.14000000059604644775390625 * fleck)) - (0.180000007152557373046875 * smoothstep(0.689999997615814208984375, 0.89999997615814208984375, fleck));
    return Sample{ mix(float3(0.569999992847442626953125, 0.4000000059604644775390625, 0.23999999463558197021484375), float3(0.9900000095367431640625, 0.910000026226043701171875, 0.7200000286102294921875), float3(tone)), ((0.2700000107288360595703125 + (0.3400000035762786865234375 * ridge)) + (0.119999997317790985107421875 * drift)) + (0.0500000007450580596923828125 * grain), 0.85000002384185791015625, 0.85000002384185791015625 + (0.1500000059604644775390625 * ridge), 0.007000000216066837310791015625 };
}

static inline __attribute__((always_inline))
float fissure(thread const float2& uv, thread const int2& count, thread const int& seed, thread const float& width)
{
    float2 param = uv;
    int param_1 = count.y + 1;
    int param_2 = seed + 5;
    float open = smoothstep(0.540000021457672119140625, 0.7400000095367431640625, _noise(param, param_1, param_2));
    float2 param_3 = uv;
    int2 param_4 = count;
    int param_5 = seed;
    return open * (1.0 - smoothstep(0.0, (width * open) + 0.001000000047497451305389404296875, cells(param_3, param_4, param_5).boundary));
}

static inline __attribute__((always_inline))
Sample rock(thread const float2& uv)
{
    float2 param = uv;
    int param_1 = 5;
    int param_2 = 3;
    float param_3 = 0.0900000035762786865234375;
    float2 bent = warp(param, param_1, param_2, param_3);
    float2 param_4 = bent;
    int param_5 = 4;
    int param_6 = 0;
    int param_7 = 6;
    float param_8 = 0.579999983310699462890625;
    float body = fbm(param_4, param_5, param_6, param_7, param_8);
    float2 param_9 = bent;
    int2 param_10 = int2(3, 21);
    int param_11 = 14;
    float bed = field(param_9, param_10, param_11);
    float2 param_12 = bent;
    int param_13 = 23;
    int param_14 = 31;
    float param_15 = 0.01600000075995922088623046875;
    float2 rough = warp(param_12, param_13, param_14, param_15);
    float2 param_16 = rough;
    int2 param_17 = int2(3, 5);
    int param_18 = 40;
    float param_19 = 0.0599999986588954925537109375;
    float2 param_20 = rough;
    int2 param_21 = int2(9, 13);
    int param_22 = 60;
    float param_23 = 0.0900000035762786865234375;
    float crack = fast::max(fissure(param_16, param_17, param_18, param_19), 0.5 * fissure(param_20, param_21, param_22, param_23));
    float2 param_24 = uv;
    int param_25 = 240;
    int param_26 = 8;
    float speck = _noise(param_24, param_25, param_26);
    float2 param_27 = uv;
    int param_28 = 170;
    int param_29 = 9;
    float mica = smoothstep(0.800000011920928955078125, 0.920000016689300537109375, _noise(param_27, param_28, param_29));
    float2 param_30 = uv;
    int param_31 = 9;
    int param_32 = 21;
    int param_33 = 5;
    float param_34 = 0.60000002384185791015625;
    float lichen = smoothstep(0.579999983310699462890625, 0.699999988079071044921875, fbm(param_30, param_31, param_32, param_33, param_34));
    float tone = ((((0.14000000059604644775390625 + (0.62000000476837158203125 * body)) + (0.14000000059604644775390625 * (bed - 0.5))) + (0.20000000298023223876953125 * (speck - 0.5))) - (0.20000000298023223876953125 * mica)) - (0.300000011920928955078125 * crack);
    float3 color = mix(float3(0.23999999463558197021484375, 0.23000000417232513427734375, 0.2199999988079071044921875), float3(0.87999999523162841796875, 0.86000001430511474609375, 0.819999992847442626953125), float3(fast::clamp(tone, 0.0, 1.0)));
    color = mix(color, float3(0.730000019073486328125, 0.7400000095367431640625, 0.60000002384185791015625), float3(0.37999999523162841796875 * lichen));
    return Sample{ color, (((0.85000002384185791015625 * body) + (0.100000001490116119384765625 * bed)) + (0.02999999932944774627685546875 * speck)) - (0.300000011920928955078125 * crack), 0.86000001430511474609375, 1.0 - (0.550000011920928955078125 * crack), 0.04500000178813934326171875 };
}

static inline __attribute__((always_inline))
Sample asphalt(thread const float2& uv)
{
    float2 param = uv;
    int param_1 = 17;
    int param_2 = 3;
    int param_3 = 4;
    float param_4 = 0.62999999523162841796875;
    float fines = fbm(param, param_1, param_2, param_3, param_4);
    float2 param_5 = uv;
    int param_6 = 230;
    int param_7 = 5;
    float grit = _noise(param_5, param_6, param_7);
    float2 param_8 = uv;
    int param_9 = 410;
    int param_10 = 21;
    float sand_1 = _noise(param_8, param_9, param_10);
    float binder = ((0.2700000107288360595703125 + (0.100000001490116119384765625 * fines)) + (0.180000007152557373046875 * grit)) + (0.07999999821186065673828125 * sand_1);
    float height = binder;
    float stone = 0.0;
    float shade = 0.0;
    for (int i = 0; i < 3; i++)
    {
        float2 param_11 = uv + float2(0.37000000476837158203125 * float(i));
        int param_12 = 149;
        int param_13 = 47 + (7 * i);
        float param_14 = 0.0052000000141561031341552734375;
        float2 param_15 = warp(param_11, param_12, param_13, param_14);
        int2 param_16 = int2(176 - (37 * i));
        int param_17 = 1 + (9 * i);
        Cell chip = cells(param_15, param_16, param_17);
        float size = mix(0.23999999463558197021484375, 0.60000002384185791015625, fract(chip.id * 13.69999980926513671875));
        float body = step(0.3400000035762786865234375, chip.id) * smoothstep(0.0, 0.4199999868869781494140625, 1.0 - (chip.radius / size));
        float pale = fract(chip.id * 7.30000019073486328125);
        height = mix(height, (binder + 0.1599999964237213134765625) + (0.2199999988079071044921875 * pale), body);
        shade = mix(shade, pale, body);
        stone = fast::max(stone, body);
    }
    float2 param_18 = uv;
    int param_19 = 97;
    int param_20 = 33;
    float pit = smoothstep(0.769999980926513671875, 0.89999997615814208984375, _noise(param_18, param_19, param_20)) * (1.0 - stone);
    float tone = (0.300000011920928955078125 + (stone * (0.02999999932944774627685546875 + ((0.300000011920928955078125 * shade) * shade)))) - (0.1500000059604644775390625 * pit);
    tone += (((0.100000001490116119384765625 * (fines - 0.5)) + (0.14000000059604644775390625 * (grit - 0.5))) + (0.119999997317790985107421875 * (sand_1 - 0.5)));
    float rough = (0.95599997043609619140625 - ((0.085000000894069671630859375 * stone) * shade)) + (0.054999999701976776123046875 * (0.5 - fines));
    float3 color = mix(float3(0.1599999964237213134765625, 0.1599999964237213134765625, 0.17000000178813934326171875), float3(0.87000000476837158203125, 0.86000001430511474609375, 0.829999983310699462890625), float3(fast::clamp(tone, 0.0, 1.0)));
    return Sample{ color, height - (0.2199999988079071044921875 * pit), rough, (0.839999973773956298828125 + (0.1599999964237213134765625 * stone)) - (0.300000011920928955078125 * pit), 0.003899999894201755523681640625 };
}

static inline __attribute__((always_inline))
Sample damage(thread const float2& uv)
{
    float2 param = uv;
    int param_1 = 12;
    int param_2 = 731;
    float param_3 = 0.0670000016689300537109375;
    float2 param_4 = warp(param, param_1, param_2, param_3);
    int param_5 = 51;
    int param_6 = 49;
    float param_7 = 0.017999999225139617919921875;
    float2 param_8 = warp(param_4, param_5, param_6, param_7);
    int param_9 = 194;
    int param_10 = 21;
    float param_11 = 0.006000000052154064178466796875;
    float2 p = warp(param_8, param_9, param_10, param_11);
    float2 param_12 = p;
    int2 param_13 = int2(6, 8);
    int param_14 = 991;
    Cell plate = cells(param_12, param_13, param_14);
    float2 param_15 = p;
    int2 param_16 = int2(24, 21);
    int param_17 = 701;
    Cell flake = cells(param_15, param_16, param_17);
    float2 param_18 = uv;
    int param_19 = 243;
    int param_20 = 98;
    float grit = _noise(param_18, param_19, param_20);
    float seam = plate.boundary + (0.01899999938905239105224609375 * (grit - 0.5));
    float crack = 1.0 - smoothstep(0.001000000047497451305389404296875, 0.0390000008046627044677734375, seam);
    float chips = (1.0 - smoothstep(0.0350000001490116119384765625, 0.189999997615814208984375, seam)) * smoothstep(0.519999980926513671875, 0.87999999523162841796875, flake.id);
    float rim = 1.0 - smoothstep(0.0130000002682209014892578125, 0.082999996840953826904296875, flake.boundary);
    float2 param_21 = p;
    int param_22 = 7;
    int param_23 = 77;
    int param_24 = 5;
    float param_25 = 0.63999998569488525390625;
    float weathered = fbm(param_21, param_22, param_23, param_24, param_25);
    float pit = smoothstep(0.60699999332427978515625, 0.6909999847412109375, weathered + (0.083999998867511749267578125 * (grit - 0.5)));
    float stone = (0.12999999523162841796875 + (0.439999997615814208984375 * grit)) + (0.430000007152557373046875 * flake.id);
    float depth = ((0.64999997615814208984375 * crack) + (0.3499999940395355224609375 * chips)) + (pit * ((0.5299999713897705078125 + (0.180000007152557373046875 * rim)) - (0.17000000178813934326171875 * grit)));
    return Sample{ float3(crack, chips + (pit * rim), pit), fast::clamp(0.910000026226043701171875 - depth, 0.0, 1.0), stone, 1.0 - (0.7400000095367431640625 * depth), 0.004800000227987766265869140625 };
}

static inline __attribute__((always_inline))
Sample steel(thread const float2& uv)
{
    float2 param = uv;
    int param_1 = 9;
    int param_2 = 811;
    float param_3 = 0.0199999995529651641845703125;
    float2 bent = warp(param, param_1, param_2, param_3);
    float2 param_4 = uv;
    int param_5 = 64;
    int param_6 = 823;
    int param_7 = 5;
    float param_8 = 0.7799999713897705078125;
    float peel = fbm(param_4, param_5, param_6, param_7, param_8);
    float2 param_9 = uv;
    int param_10 = 610;
    int param_11 = 887;
    float dust = _noise(param_9, param_10, param_11) - 0.5;
    float2 param_12 = bent;
    int2 param_13 = int2(150, 3);
    int param_14 = 829;
    float2 param_15 = bent;
    int2 param_16 = int2(330, 7);
    int param_17 = 839;
    float brush = (0.60000002384185791015625 * field(param_12, param_13, param_14)) + (0.4000000059604644775390625 * field(param_15, param_16, param_17));
    float2 param_18 = uv;
    int param_19 = 67;
    int param_20 = 853;
    float param_21 = 0.01400000043213367462158203125;
    float2 param_22 = warp(param_18, param_19, param_20, param_21);
    int2 param_23 = int2(34, 29);
    int param_24 = 857;
    Cell flake = cells(param_22, param_23, param_24);
    float loose = (step(0.800000011920928955078125, flake.id) * (flake.id - 0.800000011920928955078125)) / 0.20000000298023223876953125;
    float chip = loose * (1.0 - smoothstep(0.100000001490116119384765625, 0.1599999964237213134765625, (flake.radius - (0.300000011920928955078125 * loose)) + (0.2199999988079071044921875 * (peel - 0.5))));
    chip = smoothstep(0.0199999995529651641845703125, 0.100000001490116119384765625, chip);
    float2 param_25 = uv;
    int2 param_26 = int2(43);
    int param_27 = 859;
    Cell bubble = cells(param_25, param_26, param_27);
    float blister = step(0.949999988079071044921875, bubble.id) * (1.0 - smoothstep(0.100000001490116119384765625, 0.4199999868869781494140625, bubble.radius));
    float2 param_28 = uv;
    int param_29 = 11;
    int param_30 = 863;
    float2 param_31 = float2(1.89999997615814208984375, 0.02999999932944774627685546875);
    float param_32 = 0.300000011920928955078125;
    float param_33 = 0.3499999940395355224609375;
    Mark scrape = marks(param_28, param_29, param_30, param_31, param_32, param_33);
    float scratch = scrape.cover * step(0.699999988079071044921875, scrape.id);
    float2 param_34 = uv;
    int param_35 = 31;
    int param_36 = 877;
    float param_37 = 0.02999999932944774627685546875;
    float2 param_38 = warp(param_34, param_35, param_36, param_37);
    int param_39 = 13;
    int param_40 = 881;
    int param_41 = 6;
    float param_42 = 0.7400000095367431640625;
    float edge = fbm(param_38, param_39, param_40, param_41, param_42);
    float tone = ((((0.62000000476837158203125 + (0.300000011920928955078125 * (peel - 0.5))) + (0.10999999940395355224609375 * (brush - 0.5))) + (0.0500000007450580596923828125 * blister)) + (0.119999997317790985107421875 * scratch)) + (0.070000000298023223876953125 * dust);
    float height = ((((0.62000000476837158203125 + (0.17000000178813934326171875 * (peel - 0.5))) + (0.0500000007450580596923828125 * (brush - 0.5))) + (0.119999997317790985107421875 * blister)) - (0.3400000035762786865234375 * chip)) - (0.119999997317790985107421875 * scratch);
    float rough = ((0.62000000476837158203125 + (0.119999997317790985107421875 * (brush - 0.5))) + (0.2599999904632568359375 * chip)) + (0.119999997317790985107421875 * scratch);
    return Sample{ float3(tone, chip, edge), height, rough, 1.0 - (0.300000011920928955078125 * chip), 0.0030000000260770320892333984375 };
}

static inline __attribute__((always_inline))
Sample concrete(thread const float2& uv)
{
    float2 param = uv;
    int param_1 = 5;
    int param_2 = 0;
    int param_3 = 5;
    float param_4 = 0.550000011920928955078125;
    float cloud = fbm(param, param_1, param_2, param_3, param_4);
    float2 param_5 = uv;
    int param_6 = 90;
    int param_7 = 9;
    int param_8 = 2;
    float param_9 = 0.699999988079071044921875;
    float sand_1 = fbm(param_5, param_6, param_7, param_8, param_9) - 0.5;
    float2 param_10 = uv;
    int param_11 = 233;
    int param_12 = 43;
    float grit = _noise(param_10, param_11, param_12) - 0.5;
    float2 param_13 = uv;
    int2 param_14 = int2(37);
    int param_15 = 4;
    Cell pore = cells(param_13, param_14, param_15);
    float hole = smoothstep(0.829999983310699462890625, 0.959999978542327880859375, pore.id - (1.14999997615814208984375 * pore.radius));
    float spall = ((1.0 - smoothstep(0.01200000010430812835693359375, 0.0500000007450580596923828125, pore.id)) * smoothstep(0.0199999995529651641845703125, 0.20000000298023223876953125, pore.boundary)) * (1.0 - smoothstep(0.20000000298023223876953125, 0.439999997615814208984375, pore.radius + (0.449999988079071044921875 * sand_1)));
    float exposed = fast::max(spall, 1.0 - smoothstep(0.2599999904632568359375, 0.4099999964237213134765625, cloud + (0.1599999964237213134765625 * sand_1)));
    float stone = (exposed * smoothstep(0.1500000059604644775390625, 0.37000000476837158203125, abs(grit))) * (1.0 - hole);
    float recess = (0.2700000107288360595703125 * spall) + (0.4199999868869781494140625 * hole);
    float tone = (((0.62000000476837158203125 + (0.23999999463558197021484375 * (cloud - 0.5))) + (0.23000000417232513427734375 * sand_1)) + ((0.070000000298023223876953125 + (0.4000000059604644775390625 * stone)) * grit)) - (0.63999998569488525390625 * recess);
    float height = (((0.60000002384185791015625 + (0.2700000107288360595703125 * sand_1)) + (0.07999999821186065673828125 * grit)) + (0.100000001490116119384765625 * stone)) - recess;
    float rough = mix((0.839999973773956298828125 + (0.14000000059604644775390625 * (0.5 - cloud))) - (0.07999999821186065673828125 * sand_1), 0.959999978542327880859375, spall + hole);
    return Sample{ mix(float3(0.36000001430511474609375, 0.3499999940395355224609375, 0.3300000131130218505859375), float3(0.87999999523162841796875, 0.87000000476837158203125, 0.839999973773956298828125), float3(fast::clamp(tone, 0.0, 1.0))), height, mix(rough, 0.7200000286102294921875, stone), (1.0 - recess) + ((0.100000001490116119384765625 * stone) * spall), 0.0035000001080334186553955078125 };
}

static inline __attribute__((always_inline))
Sample brick(thread const float2& uv)
{
    float2 param = uv;
    int param_1 = 37;
    int param_2 = 2;
    int param_3 = 3;
    float param_4 = 0.699999988079071044921875;
    float grain = fbm(param, param_1, param_2, param_3, param_4);
    float2 param_5 = uv + float2(0.0130000002682209014892578125 * (grain - 0.5));
    int param_6 = 242;
    int param_7 = 53;
    float sand_1 = _noise(param_5, param_6, param_7);
    float2 p = (uv * float2(8.0, 24.0)) + (float2(0.0199999995529651641845703125, 0.04500000178813934326171875) * (grain - 0.5));
    float row = floor(p.y);
    p.x += (0.5 * mod(row, 2.0));
    float2 edge = float2(0.5) - abs(fract(p) - float2(0.5));
    float joint = fast::min(edge.x * 3.0, edge.y);
    float rim = 1.0 - smoothstep(0.14000000059604644775390625, 0.25, joint);
    float chip = rim * smoothstep(0.64999997615814208984375, 0.86000001430511474609375, grain + (0.1599999964237213134765625 * (sand_1 - 0.5)));
    float bevel = smoothstep(0.0, 0.1599999964237213134765625, joint - (0.0350000001490116119384765625 * chip));
    float clay = smoothstep(0.0, 0.7799999713897705078125, bevel);
    int2 param_8 = int2(int(floor(p.x)), int(row));
    int2 param_9 = int2(8, 24);
    int2 param_10 = wrap(param_8, param_9);
    int param_11 = 0;
    int param_12 = 1;
    float id = hashAt(param_10, param_11, param_12);
    float burnt = smoothstep(0.86000001430511474609375, 0.939999997615814208984375, id + ((0.23999999463558197021484375 * rim) * (1.0 - grain))) * (1.0 - chip);
    float tone = (((0.550000011920928955078125 * id) + (0.689999997615814208984375 * grain)) + (0.10999999940395355224609375 * sand_1)) - 0.1599999964237213134765625;
    float3 fired = mix(float3(0.4199999868869781494140625, 0.180000007152557373046875, 0.12999999523162841796875), float3(0.800000011920928955078125, 0.449999988079071044921875, 0.310000002384185791015625), float3(fast::clamp(tone, 0.0, 1.0)));
    fired = mix(fired, float3(0.300000011920928955078125, 0.1599999964237213134765625, 0.1500000059604644775390625), float3(0.699999988079071044921875 * burnt));
    fired = mix(fired, float3(0.7799999713897705078125, 0.449999988079071044921875, 0.300000011920928955078125) + float3(0.180000007152557373046875 * (sand_1 - 0.5)), float3(0.64999997615814208984375 * chip));
    float3 mortar = mix(float3(0.5, 0.4600000083446502685546875, 0.4099999964237213134765625), float3(0.800000011920928955078125, 0.75, 0.670000016689300537109375), float3(sand_1));
    float height = mix(0.0599999986588954925537109375 + (0.100000001490116119384765625 * sand_1), ((0.62000000476837158203125 + (0.1599999964237213134765625 * id)) + (0.180000007152557373046875 * grain)) - (0.23999999463558197021484375 * chip), bevel);
    float rough = mix(0.959999978542327880859375 - (0.070000000298023223876953125 * sand_1), (0.7200000286102294921875 - (0.180000007152557373046875 * burnt)) + (0.14000000059604644775390625 * chip), clay);
    float open = mix(0.4600000083446502685546875 + (0.180000007152557373046875 * sand_1), 1.0 - (0.1599999964237213134765625 * chip), clay);
    return Sample{ mix(mortar, fired, float3(clay)), height, rough, open, 0.0054999999701976776123046875 };
}

static inline __attribute__((always_inline))
Sample roof(thread const float2& uv)
{
    float2 param = uv;
    int param_1 = 41;
    int param_2 = 3;
    int param_3 = 4;
    float param_4 = 0.64999997615814208984375;
    float grain = fbm(param, param_1, param_2, param_3, param_4);
    float2 p = uv * float2(8.0, 6.0);
    float wave = fract(p.x);
    float bow = 0.5 - (0.5 * cos(6.283185482025146484375 * wave));
    p.y += (0.1599999964237213134765625 * bow);
    float row = floor(p.y);
    float lap = fract(p.y);
    int2 param_5 = int2(int(floor(p.x)), int(row));
    int2 param_6 = int2(8, 6);
    int2 param_7 = wrap(param_5, param_6);
    int param_8 = 0;
    int param_9 = 5;
    float id = hashAt(param_7, param_8, param_9);
    float rise = (0.3400000035762786865234375 * (1.0 - lap)) + (0.5 * bow);
    float gap = fast::max(smoothstep(0.86000001430511474609375, 1.0, lap), 0.60000002384185791015625 * (1.0 - smoothstep(0.0, 0.070000000298023223876953125, fast::min(wave, 1.0 - wave))));
    float2 param_10 = uv;
    int param_11 = 9;
    int param_12 = 31;
    int param_13 = 4;
    float param_14 = 0.60000002384185791015625;
    float moss = smoothstep(0.62000000476837158203125, 0.7799999713897705078125, fbm(param_10, param_11, param_12, param_13, param_14)) * (1.0 - bow);
    float tone = (((0.4600000083446502685546875 + (0.23999999463558197021484375 * (id - 0.5))) + (0.4199999868869781494140625 * (grain - 0.5))) + (0.100000001490116119384765625 * bow)) - (0.3400000035762786865234375 * gap);
    float3 color = mix(mix(float3(0.20000000298023223876953125), float3(0.920000016689300537109375), float3(fast::clamp(tone, 0.0, 1.0))), float3(0.4199999868869781494140625, 0.449999988079071044921875, 0.300000011920928955078125), float3(0.5 * moss));
    return Sample{ color, rise + (0.0500000007450580596923828125 * grain), 0.7200000286102294921875 + (0.20000000298023223876953125 * moss), 1.0 - (0.60000002384185791015625 * gap), 0.02999999932944774627685546875 };
}

static inline __attribute__((always_inline))
float grainOf(thread const float2& uv, thread const int& seed, thread float& split)
{
    float2 param = uv;
    int2 param_1 = int2(6, 3);
    int param_2 = seed;
    float curl = field(param, param_1, param_2);
    float knot = smoothstep(0.61000001430511474609375, 0.959999978542327880859375, curl);
    float x = (uv.x + (0.0610000006854534149169921875 * curl)) + (0.0320000015199184417724609375 * knot);
    float2 param_3 = float2(x, uv.y);
    int2 param_4 = int2(53, 3);
    int param_5 = seed + 1;
    float ring = fract((29.0 * x) + (0.3400000035762786865234375 * field(param_3, param_4, param_5)));
    float late = smoothstep(0.550000011920928955078125, 0.920000016689300537109375, ring) * (1.0 - smoothstep(0.920000016689300537109375, 1.0, ring));
    float2 param_6 = float2(x, uv.y);
    int2 param_7 = int2(260, 12);
    int param_8 = seed + 2;
    float fibre = field(param_6, param_7, param_8);
    split = 1.0 - smoothstep(0.0599999986588954925537109375, 0.319999992847442626953125, fibre);
    return (((0.319999992847442626953125 + (0.4900000095367431640625 * fibre)) + (0.20999999344348907470703125 * curl)) - (0.3400000035762786865234375 * late)) - (0.430000007152557373046875 * knot);
}

static inline __attribute__((always_inline))
Sample planks(thread const float2& uv)
{
    float2 p = float2(uv.x * 10.0, uv.y);
    float column = mod(floor(p.x), 10.0);
    p.y += (0.37000000476837158203125 * mod(column, 3.0));
    int2 param = int2(int(column), 0);
    int param_1 = 0;
    int param_2 = 3;
    float id = hashAt(param, param_1, param_2);
    float2 edge = (float2(0.5) - abs(fract(p) - float2(0.5))) * float2(1.0, 10.0);
    float bevel = smoothstep(0.0, 0.100000001490116119384765625, fast::min(edge.x, edge.y));
    float board = smoothstep(0.0, 0.7799999713897705078125, bevel);
    float2 param_3 = uv + float2(id, 0.0);
    int param_4 = 7;
    float param_5;
    float _2534 = grainOf(param_3, param_4, param_5);
    float split = param_5;
    float sap = _2534;
    float radius = length(edge - float2(0.2199999988079071044921875, 0.449999988079071044921875));
    float dent = 1.0 - smoothstep(0.0350000001490116119384765625, 0.07999999821186065673828125, radius);
    float nail = 1.0 - smoothstep(0.02500000037252902984619140625, 0.04500000178813934326171875, radius);
    float tone = ((0.2800000011920928955078125 + (0.550000011920928955078125 * sap)) + (0.2199999988079071044921875 * (id - 0.5))) - (0.0500000007450580596923828125 * split);
    float3 wood = mix(float3(0.23999999463558197021484375, 0.17000000178813934326171875, 0.119999997317790985107421875), float3(0.87999999523162841796875, 0.7400000095367431640625, 0.579999983310699462890625), float3(fast::clamp(tone, 0.0, 1.0)));
    float3 color = mix(wood * (1.0 - (0.20000000298023223876953125 * dent)), float3(0.2199999988079071044921875), float3(nail));
    float height = (0.699999988079071044921875 + (0.119999997317790985107421875 * id)) + mix(((0.119999997317790985107421875 * sap) - (0.0599999986588954925537109375 * split)) - (0.189999997615814208984375 * dent), -0.0599999986588954925537109375, nail);
    float rough = mix((0.730000019073486328125 + (0.119999997317790985107421875 * split)) - (0.0599999986588954925537109375 * dent), 0.439999997615814208984375, nail);
    float open = mix((1.0 - (0.070000000298023223876953125 * split)) - (0.17000000178813934326171875 * dent), 0.930000007152557373046875, nail);
    return Sample{ mix(float3(0.1599999964237213134765625, 0.10999999940395355224609375, 0.07999999821186065673828125), color, float3(board)), bevel * height, mix(0.86000001430511474609375, rough, board), mix(0.4000000059604644775390625, open, board), 0.007000000216066837310791015625 };
}

static inline __attribute__((always_inline))
Sample bark(thread const float2& uv)
{
    float2 param = uv;
    int2 param_1 = int2(9, 5);
    int param_2 = 0;
    float2 param_3 = uv;
    int param_4 = 25;
    int param_5 = 1;
    float x = (uv.x + (0.02999999932944774627685546875 * field(param, param_1, param_2))) + (0.00999999977648258209228515625 * _noise(param_3, param_4, param_5));
    float2 param_6 = uv;
    int param_7 = 30;
    int param_8 = 11;
    int param_9 = 4;
    float param_10 = 0.699999988079071044921875;
    float rough = fbm(param_6, param_7, param_8, param_9, param_10);
    float2 param_11 = float2(x, uv.y);
    int2 param_12 = int2(190, 23);
    int param_13 = 3;
    float grain = field(param_11, param_12, param_13);
    float2 param_14 = uv;
    int2 param_15 = int2(29, 3);
    int param_16 = 4;
    float2 param_17 = float2(x + (0.00999999977648258209228515625 * rough), (uv.y + (0.0500000007450580596923828125 * rough)) + (0.2199999988079071044921875 * field(param_14, param_15, param_16)));
    int2 param_18 = int2(34, 6);
    int param_19 = 2;
    Cell scale = cells(param_17, param_18, param_19);
    float plate = smoothstep(0.0, 0.4199999868869781494140625, scale.boundary);
    float tone = (((0.2599999904632568359375 + (0.119999997317790985107421875 * scale.id)) + (0.20000000298023223876953125 * plate)) + (0.23999999463558197021484375 * grain)) + (0.5 * (rough - 0.4000000059604644775390625));
    return Sample{ mix(float3(0.20000000298023223876953125, 0.1599999964237213134765625, 0.12999999523162841796875), float3(0.7400000095367431640625, 0.660000026226043701171875, 0.560000002384185791015625), float3(fast::clamp(tone, 0.0, 1.0))), ((0.20000000298023223876953125 * grain) + (0.25 * rough)) + (plate * (0.3499999940395355224609375 + (0.2599999904632568359375 * scale.id))), 0.949999988079071044921875, 0.5 + (0.5 * plate), 0.01600000075995922088623046875 };
}

static inline __attribute__((always_inline))
Sample leaves(thread const float2& uv)
{
    float2 param = uv;
    int param_1 = 4;
    int param_2 = 8;
    int param_3 = 3;
    float param_4 = 0.5;
    float bunch = fbm(param, param_1, param_2, param_3, param_4);
    float depth = 0.0;
    float3 color = float3(0.14000000059604644775390625, 0.189999997615814208984375, 0.07999999821186065673828125);
    for (int i = 0; i < 4; i++)
    {
        float2 param_5 = uv;
        int param_6 = 20 + (3 * i);
        int param_7 = 5 + (13 * i);
        float2 param_8 = float2(1.60000002384185791015625, 0.7400000095367431640625);
        float param_9 = 0.699999988079071044921875;
        float param_10 = 1.0;
        Mark leaf = marks(param_5, param_6, param_7, param_8, param_9, param_10);
        float light = (0.119999997317790985107421875 + (0.23999999463558197021484375 * float(i))) + (0.180000007152557373046875 * leaf.id);
        float fold = 1.0 - (0.1599999964237213134765625 * smoothstep(0.550000011920928955078125, 0.949999988079071044921875, leaf.along));
        color = mix(color, mix(float3(0.1599999964237213134765625, 0.25, 0.07999999821186065673828125), float3(0.660000026226043701171875, 0.7799999713897705078125, 0.36000001430511474609375), float3(light)) * fold, float3(leaf.cover));
        depth = mix(depth, light + (0.119999997317790985107421875 * leaf.along), leaf.cover);
    }
    return Sample{ color * (0.800000011920928955078125 + (0.4000000059604644775390625 * bunch)), depth, 0.62000000476837158203125, 0.300000011920928955078125 + (0.699999988079071044921875 * fast::min(depth, 1.0)), 0.02199999988079071044921875 };
}

static inline __attribute__((always_inline))
Sample needles(thread const float2& uv)
{
    float2 param = uv;
    int param_1 = 6;
    int param_2 = 3;
    int param_3 = 4;
    float param_4 = 0.550000011920928955078125;
    float bunch = fbm(param, param_1, param_2, param_3, param_4);
    float depth = 0.0;
    float3 color = float3(0.119999997317790985107421875, 0.17000000178813934326171875, 0.119999997317790985107421875);
    for (int i = 0; i < 4; i++)
    {
        float2 param_5 = uv;
        int param_6 = 34 + (6 * i);
        int param_7 = 2 + (9 * i);
        float2 param_8 = float2(1.89999997615814208984375, 0.20000000298023223876953125);
        float param_9 = 1.57000005245208740234375;
        float param_10 = 0.2800000011920928955078125;
        Mark spray = marks(param_5, param_6, param_7, param_8, param_9, param_10);
        float light = (0.100000001490116119384765625 + (0.20000000298023223876953125 * float(i))) + (0.300000011920928955078125 * spray.id);
        color = mix(color, mix(float3(0.12999999523162841796875, 0.2199999988079071044921875, 0.12999999523162841796875), float3(0.579999983310699462890625, 0.7200000286102294921875, 0.439999997615814208984375), float3(light)), float3(spray.cover));
        depth = mix(depth, light, spray.cover);
    }
    return Sample{ color * (0.7599999904632568359375 + (0.4799999892711639404296875 * bunch)), depth, 0.75, 0.300000011920928955078125 + (0.699999988079071044921875 * fast::min(depth, 1.0)), 0.0170000009238719940185546875 };
}

static inline __attribute__((always_inline))
Sample plaster(thread const float2& uv)
{
    float2 param = uv;
    int param_1 = 4;
    int param_2 = 2;
    int param_3 = 3;
    float param_4 = 0.5;
    float cloud = fbm(param, param_1, param_2, param_3, param_4);
    float2 param_5 = uv;
    int param_6 = 70;
    int param_7 = 7;
    int param_8 = 3;
    float param_9 = 0.75;
    float grit = fbm(param_5, param_6, param_7, param_8, param_9);
    float2 param_10 = uv + float2(0.0, 0.07999999821186065673828125 * cloud);
    int2 param_11 = int2(7, 21);
    int param_12 = 53;
    float stroke = field(param_10, param_11, param_12);
    float skim = smoothstep(0.4199999868869781494140625, 0.7799999713897705078125, stroke);
    float2 param_13 = uv;
    int param_14 = 33;
    int param_15 = 5;
    float2 param_16 = float2(1.7000000476837158203125, 0.1599999964237213134765625);
    float param_17 = 0.4000000059604644775390625;
    float param_18 = 0.449999988079071044921875;
    Mark scrape = marks(param_13, param_14, param_15, param_16, param_17, param_18);
    float drag = (scrape.cover * (0.4000000059604644775390625 + (0.60000002384185791015625 * scrape.id))) * (1.0 - (1.5 * smoothstep(0.64999997615814208984375, 0.910000026226043701171875, scrape.along)));
    float grain = ((grit - 0.5) - (0.25 * drag)) * (1.0 - (0.4000000059604644775390625 * skim));
    float tone = (0.60000002384185791015625 + (0.20000000298023223876953125 * (cloud - 0.5))) + (0.36000001430511474609375 * grain);
    float height = ((0.5 + (0.62000000476837158203125 * grain)) + ((0.23999999463558197021484375 * skim) * (1.0 - skim))) - (0.0500000007450580596923828125 * skim);
    float rough = (0.949999988079071044921875 - (0.0199999995529651641845703125 * skim)) - (0.0599999986588954925537109375 * grain);
    return Sample{ mix(float3(0.449999988079071044921875), float3(0.949999988079071044921875), float3(tone)), height, rough, 0.819999992847442626953125 + (0.180000007152557373046875 * smoothstep(-0.1500000059604644775390625, 0.0500000007450580596923828125, grain)), 0.00449999980628490447998046875 };
}

static inline __attribute__((always_inline))
Sample recipe(thread const float2& uv, constant Draw& _2906)
{
    switch (_2906.layer)
    {
        case 0:
        {
            float2 param = uv;
            return grass(param);
        }
        case 1:
        {
            float2 param_1 = uv;
            return soil(param_1);
        }
        case 2:
        {
            float2 param_2 = uv;
            return gravel(param_2);
        }
        case 3:
        {
            float2 param_3 = uv;
            return sand(param_3);
        }
        case 4:
        {
            float2 param_4 = uv;
            return rock(param_4);
        }
        case 5:
        {
            float2 param_5 = uv;
            return asphalt(param_5);
        }
        case 14:
        {
            float2 param_6 = uv;
            return damage(param_6);
        }
        case 15:
        {
            float2 param_7 = uv;
            return steel(param_7);
        }
        case 6:
        {
            float2 param_8 = uv;
            return concrete(param_8);
        }
        case 8:
        {
            float2 param_9 = uv;
            return brick(param_9);
        }
        case 9:
        {
            float2 param_10 = uv;
            return roof(param_10);
        }
        case 10:
        {
            float2 param_11 = uv;
            return planks(param_11);
        }
        case 11:
        {
            float2 param_12 = uv;
            return bark(param_12);
        }
        case 12:
        {
            float2 param_13 = uv;
            return leaves(param_13);
        }
        case 13:
        {
            float2 param_14 = uv;
            return needles(param_14);
        }
    }
    float2 param_15 = uv;
    return plaster(param_15);
}

static inline __attribute__((always_inline))
float fall(thread const float2& uv, thread const float2& texel, constant Draw& _2906)
{
    float2 param = uv - texel;
    float2 param_1 = uv + texel;
    return recipe(param, _2906).height - recipe(param_1, _2906).height;
}

static inline __attribute__((always_inline))
float3 bakeColor(thread const float3& color)
{
    return select(powr((color + float3(0.054999999701976776123046875)) / float3(1.05499994754791259765625), float3(2.400000095367431640625)), color / float3(12.9200000762939453125), color <= float3(0.040449999272823333740234375));
}

fragment rpc_main_out rpc_main(constant Draw& _2906 [[buffer(0)]], float4 gl_FragCoord [[position]])
{
    rpc_main_out out = {};
    float2 uv = gl_FragCoord.xy / float2(_2906.side);
    float2 param = uv;
    Sample here = recipe(param, _2906);
    float2 param_1 = uv;
    float2 param_2 = float2(1.0 / _2906.side, 0.0);
    float2 param_3 = uv;
    float2 param_4 = float2(0.0, 1.0 / _2906.side);
    float2 slope = ((float2(fall(param_1, param_2, _2906), fall(param_3, param_4, _2906)) * here.depth) * _2906.side) * 0.5;
    float3 param_5 = fast::clamp(here.color, float3(0.0), float3(1.0));
    out.colorMap = float4(bakeColor(param_5), fast::clamp(here.height, 0.0, 1.0));
    out.reliefMap = fast::clamp(float4(float2(0.5) + (slope * 0.5), here.roughness, here.open), float4(0.0), float4(1.0));
    return out;
}
