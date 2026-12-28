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

struct Draw
{
    float4 colDiffuse;
    float4 detail;
    int surface;
    float4 blend;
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

constant spvUnsafeArray<float3, 7> _854 = spvUnsafeArray<float3, 7>({ float3(0.930000007152557373046875, 0.75, 0.5099999904632568359375), float3(0.62999999523162841796875, 0.3400000035762786865234375, 0.1599999964237213134765625), float3(0.60000002384185791015625, 0.3499999940395355224609375, 0.4900000095367431640625), float3(0.37000000476837158203125, 0.1599999964237213134765625, 0.3400000035762786865234375), float3(0.37000000476837158203125, 0.4900000095367431640625, 0.36000001430511474609375), float3(0.1500000059604644775390625, 0.23000000417232513427734375, 0.37999999523162841796875), float3(0.20000000298023223876953125, 0.180000007152557373046875, 0.20999999344348907470703125) });
constant spvUnsafeArray<float3, 3> _1025 = spvUnsafeArray<float3, 3>({ float3(1.0, 0.5099999904632568359375, 0.2800000011920928955078125), float3(0.930000007152557373046875, 0.2899999916553497314453125, 0.4000000059604644775390625), float3(0.810000002384185791015625, 0.20000000298023223876953125, 0.10999999940395355224609375) });
constant spvUnsafeArray<float3, 7> _1073 = spvUnsafeArray<float3, 7>({ float3(0.85000002384185791015625, 0.38999998569488525390625, 0.4600000083446502685546875), float3(0.89999997615814208984375, 0.3300000131130218505859375, 0.23999999463558197021484375), float3(0.75, 0.085000000894069671630859375, 0.12999999523162841796875), float3(0.63999998569488525390625, 0.119999997317790985107421875, 0.319999992847442626953125), float3(0.430000007152557373046875, 0.064999997615814208984375, 0.10999999940395355224609375), float3(0.62999999523162841796875, 0.2899999916553497314453125, 0.25), float3(0.4199999868869781494140625, 0.12999999523162841796875, 0.300000011920928955078125) });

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
    float3 fiber [[user(locn5)]];
    float3 rest [[user(locn6)]];
    float3 sunLight [[user(locn7), flat]];
    float3 domeLight [[user(locn8), flat]];
    float3 airLight [[user(locn9), flat]];
};

static inline __attribute__((always_inline))
float grain(thread float3& p)
{
    p = fract(p * float3(0.103100001811981201171875, 0.10300000011920928955078125, 0.097300000488758087158203125));
    p += float3(dot(p, p.yzx + float3(33.3300018310546875)));
    return fract((p.x + p.y) * p.z);
}

static inline __attribute__((always_inline))
float tissue(thread const float3& p)
{
    float3 i = floor(p);
    float3 f = smoothstep(float3(0.0), float3(1.0), fract(p));
    float3 param = i;
    float _1131 = grain(param);
    float3 param_1 = i + float3(1.0, 0.0, 0.0);
    float _1136 = grain(param_1);
    float3 param_2 = i + float3(0.0, 1.0, 0.0);
    float _1141 = grain(param_2);
    float3 param_3 = i + float3(1.0, 1.0, 0.0);
    float _1146 = grain(param_3);
    float4 a = float4(_1131, _1136, _1141, _1146);
    i.z += 1.0;
    float3 param_4 = i;
    float _1155 = grain(param_4);
    float3 param_5 = i + float3(1.0, 0.0, 0.0);
    float _1159 = grain(param_5);
    float3 param_6 = i + float3(0.0, 1.0, 0.0);
    float _1163 = grain(param_6);
    float3 param_7 = i + float3(1.0, 1.0, 0.0);
    float _1167 = grain(param_7);
    float4 b = float4(_1155, _1159, _1163, _1167);
    float4 z = mix(a, b, float4(f.z));
    return mix(mix(z.x, z.y, f.x), mix(z.z, z.w, f.x), f.y) - 0.5;
}

static inline __attribute__((always_inline))
float layerRib(thread const float& _distance, thread const float& period)
{
    float fade = 1.0 - smoothstep(0.319999992847442626953125, 0.949999988079071044921875, fwidth(_distance) / period);
    return cos(_distance * (6.283185482025146484375 / period)) * fade;
}

static inline __attribute__((always_inline))
float layerLine(thread const float& d, thread const float& halfWidth)
{
    float pixel = fast::max(4.9999998736893758177757263183594e-05, 0.60000002384185791015625 * fwidth(d));
    return 1.0 - smoothstep(halfWidth - pixel, halfWidth + pixel, abs(d));
}

static inline __attribute__((always_inline))
float3 shortsColor(thread float3& cloth, constant Draw& _591, thread float2& uv)
{
    float waist = uv.x;
    float hem = uv.y;
    if (_591.detail.w == 3.0)
    {
        float param = hem;
        float param_1 = 0.03599999845027923583984375;
        float stripe = smoothstep(-0.1500000059604644775390625, 0.20000000298023223876953125, layerRib(param, param_1));
        cloth = mix(cloth, float3(0.7799999713897705078125, 0.810000002384185791015625, 0.819999992847442626953125), float3(stripe));
    }
    float3 elastic = _591.colDiffuse.xyz * 0.680000007152557373046875;
    float tape = fast::max(smoothstep(-0.001000000047497451305389404296875, 0.001000000047497451305389404296875, waist), 1.0 - smoothstep(-0.00200000009499490261077880859375, 0.0, hem));
    cloth = mix(cloth, elastic, float3(tape));
    float param_2 = hem - 0.0030000000260770320892333984375;
    float param_3 = 0.0007999999797903001308441162109375;
    float param_4 = waist + 0.0030000000260770320892333984375;
    float param_5 = 0.0007999999797903001308441162109375;
    float seam = layerLine(param_2, param_3) + layerLine(param_4, param_5);
    cloth *= (1.0 - (0.23000000417232513427734375 * seam));
    if (_591.detail.w != 5.0)
    {
        float param_6 = waist - 0.0240000002086162567138671875;
        float param_7 = 0.00200000009499490261077880859375;
        float param_8 = waist - 0.0170000009238719940185546875;
        float param_9 = 0.0007999999797903001308441162109375;
        float trim = layerLine(param_6, param_7) + layerLine(param_8, param_9);
        cloth = mix(cloth, float3(0.85000002384185791015625, 0.819999992847442626953125, 0.730000019073486328125), float3(0.769999980926513671875 * trim));
    }
    return cloth;
}

static inline __attribute__((always_inline))
float3 sockColor(thread float3& cloth, constant Draw& _591, thread float2& uv, thread float3& rest)
{
    float band = smoothstep(-0.001000000047497451305389404296875, 0.00200000009499490261077880859375, uv.y);
    float param = rest.x + rest.z;
    float param_1 = 0.0040000001899898052215576171875;
    cloth *= ((1.0 - (0.14000000059604644775390625 * band)) + ((0.07999999821186065673828125 * band) * layerRib(param, param_1)));
    if (_591.detail.w == 8.0)
    {
        float param_2 = uv.y + 0.0130000002682209014892578125;
        float param_3 = 0.004999999888241291046142578125;
        float param_4 = uv.y + 0.02999999932944774627685546875;
        float param_5 = 0.004999999888241291046142578125;
        float trim = layerLine(param_2, param_3) + layerLine(param_4, param_5);
        cloth = mix(cloth, float3(0.86000001430511474609375, 0.839999973773956298828125, 0.75), float3(trim));
    }
    float toe = 1.0 - smoothstep(-0.0199999995529651641845703125, -0.01600000075995922088623046875, uv.x);
    float param_6 = uv.x + 0.01899999938905239105224609375;
    float param_7 = 0.001000000047497451305389404296875;
    return cloth * ((1.0 - (0.189999997615814208984375 * toe)) - (0.20999999344348907470703125 * layerLine(param_6, param_7)));
}

static inline __attribute__((always_inline))
float3 gloveColor(thread float3& cloth, thread const float& grain_1, constant Frame& _449, constant Draw& _591, thread float2& uv, thread float3& rest, thread float3& normal, thread float3& position)
{
    float cuff = 1.0 - smoothstep(-0.0320000015199184417724609375, -0.02999999932944774627685546875, uv.y);
    float param = uv.y + 0.02500000037252902984619140625;
    float param_1 = 0.0013999999500811100006103515625;
    cloth *= ((1.0 - (0.23000000417232513427734375 * cuff)) - (0.2199999988079071044921875 * layerLine(param, param_1)));
    if (_591.detail.w == 11.0)
    {
        float param_2 = uv.x + (0.449999988079071044921875 * abs(rest.z));
        float param_3 = 0.0030000000260770320892333984375;
        float rib = layerRib(param_2, param_3);
        return cloth * ((1.0 + (0.1500000059604644775390625 * rib)) + (0.2599999904632568359375 * grain_1));
    }
    float grazing = 1.0 - abs(dot(fast::normalize(normal), fast::normalize(float3(_449.eye) - position)));
    return cloth + ((float3(0.10999999940395355224609375, 0.119999997317790985107421875, 0.12999999523162841796875) * grazing) * grazing);
}

static inline __attribute__((always_inline))
float3 layerColor(constant Frame& _449, constant Draw& _591, thread float2& uv, thread float3& rest, thread float2& secondary, thread float3& normal, thread float3& position, texture2d<float> texture0, sampler texture0Smplr)
{
    if (_449.pass == 1)
    {
        return float3(1.0);
    }
    if (_591.detail.w >= 12.0)
    {
        float3 leather = texture0.sample(texture0Smplr, uv).xyz;
        bool _2127 = _591.detail.w == 12.0;
        bool _2134;
        if (!_2127)
        {
            _2134 = secondary.x > 0.5;
        }
        else
        {
            _2134 = _2127;
        }
        if (_2134)
        {
            return leather;
        }
        float light = dot(leather, float3(0.23000000417232513427734375, 0.62999999523162841796875, 0.14000000059604644775390625));
        return _591.colDiffuse.xyz * (0.5 + (0.4199999868869781494140625 * sqrt(fast::min(1.89999997615814208984375, light * 34.0))));
    }
    float close = 1.0 - smoothstep(0.001000000047497451305389404296875, 0.0040000001899898052215576171875, length(fwidth(rest)));
    float _2165;
    if (close > 0.0)
    {
        float3 param = rest * 770.0;
        _2165 = tissue(param) * close;
    }
    else
    {
        _2165 = 0.0;
    }
    float fiber = _2165;
    float3 cloth = _591.colDiffuse.xyz * (1.0 + (0.17000000178813934326171875 * fiber));
    if (_591.detail.w <= 5.0)
    {
        float3 param_1 = cloth;
        float3 _2192 = shortsColor(param_1, _591, uv);
        return _2192;
    }
    if (_591.detail.w <= 8.0)
    {
        float3 param_2 = cloth;
        float3 _2201 = sockColor(param_2, _591, uv, rest);
        return _2201;
    }
    float3 param_3 = cloth;
    float param_4 = fiber;
    float3 _2207 = gloveColor(param_3, param_4, _449, _591, uv, rest, normal, position);
    return _2207;
}

static inline __attribute__((always_inline))
float beardCoverage(thread const float& style, thread const float2& zones, thread const float& x)
{
    if (style == 0.0)
    {
        return 0.0;
    }
    float jaw = zones.x;
    float lip = zones.y;
    if (style == 2.0)
    {
        return lip;
    }
    if (style == 4.0)
    {
        jaw *= (1.0 - smoothstep(0.017999999225139617919921875, 0.0350000001490116119384765625, abs(x)));
    }
    if (style == 5.0)
    {
        return jaw * smoothstep(0.0390000008046627044677734375, 0.0570000000298023223876953125, abs(x));
    }
    return fast::max(jaw, lip);
}

static inline __attribute__((always_inline))
float beard(constant Draw& _591, thread float3& rest, thread float4& tint)
{
    float param = mod(_591.detail.w, 8.0);
    float2 param_1 = tint.xy;
    float param_2 = rest.x;
    return beardCoverage(param, param_1, param_2);
}

static inline __attribute__((always_inline))
float3 beardColor(thread float& opacity, constant Draw& _591, thread float3& rest, thread float4& tint, thread bool& gl_FrontFacing)
{
    float density = beard(_591, rest, tint);
    bool _1213 = density < 0.0599999986588954925537109375;
    bool _1221;
    if (!_1213)
    {
        _1221 = !gl_FrontFacing;
    }
    else
    {
        _1221 = _1213;
    }
    if (_1221)
    {
        discard_fragment();
    }
    float reach = 1.0 - smoothstep(0.001000000047497451305389404296875, 0.0040000001899898052215576171875, length(fwidth(rest)));
    float3 guide = float3(abs(rest.x) + (0.189999997615814208984375 * rest.y), 0.2199999988079071044921875 * rest.y, rest.z * 0.699999988079071044921875);
    float3 param = rest * 149.0;
    guide.x += (0.000720000010915100574493408203125 * tissue(param));
    float3 param_1 = guide * 484.0;
    float body = tissue(param_1);
    float3 param_2 = guide * 1430.0;
    float fiber = tissue(param_2) * reach;
    opacity = smoothstep(0.12999999523162841796875, 0.87000000476837158203125, (density + (0.3300000131130218505859375 * fiber)) + (0.2199999988079071044921875 * body));
    if (opacity < 0.02999999932944774627685546875)
    {
        discard_fragment();
    }
    return _591.colDiffuse.xyz * ((0.85000002384185791015625 + (0.37000000476837158203125 * body)) + (0.589999973773956298828125 * fiber));
}

static inline __attribute__((always_inline))
float3 lockColor(thread float& opacity, constant Frame& _449, constant Draw& _591, thread float2& uv, thread float2& secondary, thread float3& position, texture2d<float> texture0, sampler texture0Smplr)
{
    float index = floor(uv.x);
    float seed = fract(index * 0.61803400516510009765625);
    float across = fract(uv.x);
    float4 root = texture0.sample(texture0Smplr, secondary, level(1.0));
    if (root.w < 0.7200000286102294921875)
    {
        discard_fragment();
    }
    float strand = (across * (1.39999997615814208984375 + (0.800000011920928955078125 * seed))) + (0.1599999964237213134765625 * sin((uv.y * 6.0) + index));
    float resolve = 1.0 - smoothstep(0.20000000298023223876953125, 0.75, fwidth(strand));
    float groove = cos(6.28318500518798828125 * strand);
    float core = smoothstep(0.0, 0.449999988079071044921875, fast::min(across, 1.0 - across));
    float taper = smoothstep(0.0, 0.070000000298023223876953125, uv.y) * (1.0 - smoothstep(0.5, 1.0, uv.y));
    float fade = 1.0 - smoothstep(2.0, 6.5, distance(position, float3(_449.eye)));
    opacity = ((core * taper) * fade) * (0.63999998569488525390625 + ((0.36000001430511474609375 * resolve) * groove));
    if (opacity < 0.01200000010430812835693359375)
    {
        discard_fragment();
    }
    float value = (dot(root.xyz, float3(0.25, 0.62000000476837158203125, 0.12999999523162841796875)) + 0.017999999225139617919921875) / (_591.detail.w + 0.017999999225139617919921875);
    return _591.colDiffuse.xyz * ((0.4000000059604644775390625 + (0.4600000083446502685546875 * seed)) + (0.2700000107288360595703125 * fast::min(1.7000000476837158203125, value)));
}

static inline __attribute__((always_inline))
bool hair(constant Draw& _591)
{
    bool _2212 = _591.surface == 2;
    bool _2219;
    if (!_2212)
    {
        _2219 = _591.surface == 8;
    }
    else
    {
        _2219 = _2212;
    }
    bool _2227;
    if (!_2219)
    {
        _2227 = _591.surface == 10;
    }
    else
    {
        _2227 = _2219;
    }
    return _2227;
}

static inline __attribute__((always_inline))
float linerMask(thread const float& x, thread const float& lid, thread const int& liner, constant Draw& _591)
{
    float _717;
    if (liner == 3)
    {
        _717 = 8.0 * smoothstep(42.0, 53.0, x);
    }
    else
    {
        _717 = 0.0;
    }
    float wing = _717;
    float outer = (liner == 3) ? 53.0 : 46.0;
    float side = smoothstep(22.0, 29.0, x) * (1.0 - smoothstep(outer - 4.0, outer, x));
    float width = (liner == 1) ? 1.0 : 1.4500000476837158203125;
    float stretch = 1.0 + ((2.599999904632568359375 * _591.blend.x) * (1.0 - smoothstep(39.0, 45.0, x)));
    float offset = lid - wing;
    float distanceToLine = abs(fast::max(offset, offset * stretch) - 0.300000011920928955078125);
    return side * (1.0 - smoothstep(width - 0.550000011920928955078125, width + 0.550000011920928955078125, distanceToLine));
}

static inline __attribute__((always_inline))
float3 eyeMakeup(thread float3& base, thread const float2& p, thread const int& shadowIndex, thread const int& liner, thread const float& value, constant Draw& _591)
{
    float x = p.x - 34.59999847412109375;
    float lid = (834.25 + ((0.0240000002086162567138671875 * x) * x)) - p.y;
    if (shadowIndex > 0)
    {
        float side = smoothstep(18.5, 28.0, p.x) * (1.0 - smoothstep(41.0, 54.0, p.x));
        float shade = smoothstep(-3.2000000476837158203125, 0.0, lid) * (1.0 - smoothstep(1.0, 12.0, lid));
        base = mix(base, _854[shadowIndex - 1] * value, float3((0.730000019073486328125 * side) * shade));
    }
    if (liner > 0)
    {
        float3 ink = select(float3(0.0419999994337558746337890625, 0.0280000008642673492431640625, 0.0350000001490116119384765625), float3(0.2199999988079071044921875, 0.100000001490116119384765625, 0.064999997615814208984375), bool3(liner == 1));
        float param = p.x;
        float param_1 = lid;
        int param_2 = liner;
        base = mix(base, ink * value, float3(0.930000007152557373046875 * linerMask(param, param_1, param_2, _591)));
    }
    return base;
}

static inline __attribute__((always_inline))
float lipMask(thread const float2& p, thread float2& secondary)
{
    float bow = 2.5 * (1.0 - smoothstep(0.0, 5.80000019073486328125, p.x));
    float upper = (894.79998779296875 + bow) + ((0.0234999991953372955322265625 * p.x) * p.x);
    float lower = 924.0999755859375 - ((0.026000000536441802978515625 * p.x) * p.x);
    float edge = fast::min(p.y - upper, lower - p.y);
    return smoothstep(-1.39999997615814208984375, 1.7999999523162841796875, edge) * (0.85000002384185791015625 + (0.1500000059604644775390625 * secondary.y));
}

static inline __attribute__((always_inline))
float3 cosmetics(thread float3& base, constant Draw& _591, thread float2& uv, thread float2& secondary, thread float4& tint)
{
    float2 p = float2(abs(uv.y - 0.51683199405670166015625), uv.x) * 1000.0;
    bool _918 = p.y < 820.0;
    bool _926;
    if (!_918)
    {
        _926 = p.y > 926.0;
    }
    else
    {
        _926 = _918;
    }
    bool _934;
    if (!_926)
    {
        _934 = p.x > 90.0;
    }
    else
    {
        _934 = _926;
    }
    if (_934)
    {
        return base;
    }
    int fields = int(_591.detail.w) >> 6;
    int lip = fields & 7;
    int blush = (fields >> 6) & 3;
    float value = 0.36000001430511474609375 + (1.059999942779541015625 * dot(base, float3(0.3499999940395355224609375, 0.540000021457672119140625, 0.10999999940395355224609375)));
    if (p.y < 846.0)
    {
        float3 param = base;
        float2 param_1 = p;
        int param_2 = (fields >> 3) & 7;
        int param_3 = fields >> 8;
        float param_4 = value;
        float3 _981 = eyeMakeup(param, param_1, param_2, param_3, param_4, _591);
        return _981;
    }
    bool _984 = blush > 0;
    bool _991;
    if (_984)
    {
        _991 = p.y < 891.0;
    }
    else
    {
        _991 = _984;
    }
    if (_991)
    {
        float2 cheek = p - float2(49.0, 868.0);
        cheek.y += (0.310000002384185791015625 * cheek.x);
        float falloff = 1.0 - smoothstep(0.0, 1.0, length(cheek / float2(40.0, 21.0)));
        base = mix(base, _1025[blush - 1] * value, float3((0.2199999988079071044921875 * tint.z) * falloff));
    }
    bool _1044 = lip > 0;
    bool _1051;
    if (_1044)
    {
        _1051 = p.y > 892.0;
    }
    else
    {
        _1051 = _1044;
    }
    if (_1051)
    {
        float2 param_5 = p;
        base = mix(base, _1073[lip - 1] * value, float3(0.819999992847442626953125 * lipMask(param_5, secondary)));
    }
    return base;
}

static inline __attribute__((always_inline))
float freckleLayer(thread const float2& p, thread const float& amount)
{
    float footprint = length(fwidth(p));
    float2 cell = floor(p);
    float3 param = float3(cell, 1.0);
    float _1430 = grain(param);
    float3 param_1 = float3(cell, 2.0);
    float _1436 = grain(param_1);
    float2 center = float2(_1430, _1436);
    float2 delta = (fract(p) - float2(0.5)) - ((center - float2(0.5)) * 0.569999992847442626953125);
    float3 param_2 = float3(cell, 3.0);
    float _1457 = grain(param_2);
    float radius = 0.082999996840953826904296875 + (0.125 * _1457);
    float edge = 0.04500000178813934326171875 + (0.37000000476837158203125 * footprint);
    float spot = 1.0 - smoothstep(radius - edge, radius + edge, length(delta));
    float3 param_3 = float3(cell, 4.0);
    float _1482 = grain(param_3);
    float pigment = smoothstep(0.910000026226043701171875, 1.2799999713897705078125, _1482 + (0.1599999964237213134765625 * amount));
    return (spot * pigment) * (1.0 - smoothstep(0.2199999988079071044921875, 0.660000026226043701171875, footprint));
}

static inline __attribute__((always_inline))
float3 stubble(thread const float3& skin, thread const float& density, constant Draw& _591, thread float2& uv)
{
    float2 p = uv * float2(895.0, 660.0);
    float footprint = length(fwidth(p));
    float fade = 1.0 - smoothstep(0.2599999904632568359375, 1.17999994754791259765625, footprint);
    float2 cell = floor(p);
    float3 param = float3(cell, 0.0);
    float _1326 = grain(param);
    float seed = _1326;
    float3 param_1 = float3(cell, 1.0);
    float _1333 = grain(param_1);
    float3 param_2 = float3(cell, 2.0);
    float _1339 = grain(param_2);
    float2 offset = float2(_1333, _1339) - float2(0.5);
    float2 q = (fract(p) - float2(0.5)) - (offset * float2(0.62000000476837158203125, 0.4600000083446502685546875));
    q.x += ((seed - 0.5) * q.y);
    float width = 0.10999999940395355224609375 + (0.1599999964237213134765625 * footprint);
    float hair_1 = 1.0 - smoothstep(0.119999997317790985107421875 - width, 0.119999997317790985107421875 + width, length(q * float2(1.0, 0.550000011920928955078125)));
    float alpha = (mod(_591.detail.w, 8.0) == 1.0) ? 0.23999999463558197021484375 : 0.7799999713897705078125;
    float coverage = alpha + (fade * (((hair_1 - 0.100000001490116119384765625) * 0.589999973773956298828125) + ((seed - 0.5) * 0.10999999940395355224609375)));
    float3 tone = _591.detail.xyz * (0.7799999713897705078125 + (((seed - 0.5) * 0.62000000476837158203125) * fade));
    return mix(skin, tone, float3(fast::clamp(coverage * density, 0.0, 1.0)));
}

static inline __attribute__((always_inline))
float3 skinColor(thread float3& base, constant Draw& _591, thread float2& uv, thread float3& rest, thread float2& secondary, thread float4& tint)
{
    float luminance = dot(base, float3(0.2599999904632568359375, 0.62999999523162841796875, 0.10999999940395355224609375));
    base = mix(base, sqrt(base), float3(0.23999999463558197021484375 * (1.0 - smoothstep(0.17000000178813934326171875, 0.5099999904632568359375, luminance))));
    float area = length(fwidth(rest));
    float close = 1.0 - smoothstep(0.00150000001303851604461669921875, 0.004999999888241291046142578125, area);
    float flush = tint.z;
    if (close > 0.0)
    {
        float3 param = rest * 143.0;
        float patches = tissue(param);
        float3 param_1 = rest * 610.0;
        float flecks = tissue(param_1);
        flush += (close * ((patches * 0.5) + (flecks * 0.2599999904632568359375)));
        base *= (1.0 - (close * ((0.0460000000894069671630859375 * flecks) + ((0.07500000298023223876953125 * tint.z) * smoothstep(0.2599999904632568359375, 0.449999988079071044921875, flecks)))));
    }
    base *= (float3(1.0) + (float3(0.0390000008046627044677734375, -0.06599999964237213134765625, -0.061999998986721038818359375) * flush));
    base *= (float3(1.0) + (float3(0.0350000001490116119384765625, -0.064999997615814208984375, -0.0350000001490116119384765625) * secondary.y));
    if (_591.detail.w >= 64.0)
    {
        float3 param_2 = base;
        float3 _1593 = cosmetics(param_2, _591, uv, secondary, tint);
        base = _1593;
    }
    float amount = mod(floor(_591.detail.w / 8.0), 8.0);
    if ((amount > 0.0) && (close > 0.0))
    {
        float cheek = smoothstep(0.063000001013278961181640625, 0.115999996662139892578125, -rest.z) * smoothstep(0.0199999995529651641845703125, 0.790000021457672119140625, tint.z);
        float2 face = rest.xy;
        face.x += ((sign(rest.x) * fast::max(rest.z + 0.12999999523162841796875, 0.0)) * 0.540000021457672119140625);
        float2 param_3 = face * 220.0;
        float param_4 = amount;
        float2 param_5 = face * 353.0;
        float param_6 = amount;
        float spots = freckleLayer(param_3, param_4) + (0.689999997615814208984375 * freckleLayer(param_5, param_6));
        base *= (float3(1.0) - (((float3(0.310000002384185791015625, 0.4600000083446502685546875, 0.5299999713897705078125) * spots) * cheek) * close));
    }
    if (mod(_591.detail.w, 8.0) > 0.0)
    {
        float3 param_7 = base;
        float param_8 = beard(_591, rest, tint);
        base = stubble(param_7, param_8, _591, uv);
    }
    return base;
}

static inline __attribute__((always_inline))
float3 lashColor(thread const float& alpha, thread float& opacity, constant Draw& _591, thread float2& uv, thread float3& rest)
{
    if (_591.detail.w == 0.0)
    {
        opacity = alpha * 0.579999983310699462890625;
        return float3(0.104999996721744537353515625, 0.063000001013278961181640625, 0.05099999904632568359375);
    }
    bool upper = uv.y < ((rest.x < 0.0) ? 0.63999998569488525390625 : 0.4000000059604644775390625);
    float _625;
    if (_591.detail.w == 1.0)
    {
        _625 = 1.059999942779541015625;
    }
    else
    {
        _625 = (_591.detail.w == 2.0) ? 1.42999994754791259765625 : 1.12999999523162841796875;
    }
    float coat = _625;
    opacity = fast::min(0.910000026226043701171875, alpha * (upper ? coat : 0.709999978542327880859375));
    return select(float3(0.04500000178813934326171875, 0.0320000015199184417724609375, 0.032999999821186065673828125), float3(0.05900000035762786865234375, 0.034000001847743988037109375, 0.026000000536441802978515625), bool3(_591.detail.w == 1.0));
}

static inline __attribute__((always_inline))
float fiberNoise(thread const float& x)
{
    float width = fwidth(x);
    float3 seed = float3(floor(x), 1.0, 0.5);
    float3 param = seed;
    float _2357 = grain(param);
    float3 param_1 = seed + float3(1.0, 0.0, 0.0);
    float _2361 = grain(param_1);
    float value = mix(_2357, _2361, smoothstep(0.0, 1.0, fract(x)));
    return (value - 0.5) * (1.0 - smoothstep(0.449999988079071044921875, 1.7000000476837158203125, width));
}

static inline __attribute__((always_inline))
float3 hairColor(thread const float4& texel, thread float& opacity, constant Draw& _591, thread float2& uv, thread float3& rest, thread float2& secondary, texture2d<float> texture0, sampler texture0Smplr)
{
    bool _2376 = _591.surface == 2;
    bool _2382;
    if (_2376)
    {
        _2382 = texel.w < 0.730000019073486328125;
    }
    else
    {
        _2382 = _2376;
    }
    if (_2382)
    {
        discard_fragment();
    }
    bool _2388 = _591.surface == 8;
    bool _2394;
    if (_2388)
    {
        _2394 = texel.w >= 0.730000019073486328125;
    }
    else
    {
        _2394 = _2388;
    }
    if (_2394)
    {
        discard_fragment();
    }
    float _2401;
    if (_591.surface == 2)
    {
        _2401 = 1.0;
    }
    else
    {
        _2401 = smoothstep(0.0199999995529651641845703125, 0.730000019073486328125, texel.w);
    }
    opacity = _2401;
    float strand = dot(texel.xyz, float3(0.25, 0.62000000476837158203125, 0.12999999523162841796875));
    float4 smoothSample = texture0.sample(texture0Smplr, uv, bias(1.7999999523162841796875));
    float average = dot(smoothSample.xyz, float3(0.25, 0.62000000476837158203125, 0.12999999523162841796875));
    float coverage = smoothstep(0.699999988079071044921875, 0.99800002574920654296875, texel.w);
    float influence = coverage * (1.0 - (0.87999999523162841796875 * smoothstep(0.3499999940395355224609375, 0.560000002384185791015625, _591.detail.w)));
    float contrast = (influence * (strand - average)) / fast::max(0.07500000298023223876953125, average);
    float exposure = (average + 0.017999999225139617919921875) / (_591.detail.w + 0.017999999225139617919921875);
    float value = mix(0.87999999523162841796875, 0.670000016689300537109375 + (0.3300000131130218505859375 * fast::min(1.64999997615814208984375, exposure)), influence);
    if (all(secondary == float2(0.0)))
    {
        float3 param = rest * 245.0;
        float3 param_1 = rest * 632.0;
        float curl = tissue(param) + (0.660000026226043701171875 * tissue(param_1));
        return _591.colDiffuse.xyz * ((0.62999999523162841796875 + (0.2199999988079071044921875 * value)) + (0.7799999713897705078125 * curl));
    }
    float path = secondary.x + (0.00052000000141561031341552734375 * sin((secondary.y * 103.0) + (secondary.x * 139.0)));
    float param_2 = path * 460.0;
    float param_3 = path * 1285.0;
    float fibers = (0.2199999988079071044921875 * fiberNoise(param_2)) + (0.38999998569488525390625 * fiberNoise(param_3));
    float light = 0.23999999463558197021484375 + ((0.86000001430511474609375 * value) / (1.0 + (value * 0.319999992847442626953125)));
    return (_591.colDiffuse.xyz * light) * ((1.0 + (0.4099999964237213134765625 * fast::clamp(contrast, -0.699999988079071044921875, 0.550000011920928955078125))) + fibers);
}

static inline __attribute__((always_inline))
float3 albedo(thread float& opacity, constant Frame& _449, constant Draw& _591, thread float2& uv, thread float3& rest, thread float2& secondary, thread float4& tint, thread bool& gl_FrontFacing, thread float3& normal, thread float3& position, texture2d<float> texture0, sampler texture0Smplr)
{
    opacity = 1.0;
    if (_591.surface == 14)
    {
        return layerColor(_449, _591, uv, rest, secondary, normal, position, texture0, texture0Smplr);
    }
    if (_591.surface == 0)
    {
        return tint.xyz;
    }
    if (_591.surface == 11)
    {
        float param;
        float3 _3329 = beardColor(param, _591, rest, tint, gl_FrontFacing);
        opacity = param;
        return _3329;
    }
    if (_591.surface == 10)
    {
        float param_1;
        float3 _3338 = lockColor(param_1, _449, _591, uv, secondary, position, texture0, texture0Smplr);
        opacity = param_1;
        return _3338;
    }
    float4 texel = texture0.sample(texture0Smplr, uv, bias(hair(_591) ? (-0.64999997615814208984375) : (-0.1500000059604644775390625)));
    bool _3351 = texel.w < 0.039999999105930328369140625;
    bool _3364;
    if (!_3351)
    {
        bool _3357 = _449.pass == 1;
        bool _3363;
        if (_3357)
        {
            _3363 = texel.w < 0.5;
        }
        else
        {
            _3363 = _3357;
        }
        _3364 = _3363;
    }
    else
    {
        _3364 = _3351;
    }
    if (_3364)
    {
        discard_fragment();
    }
    bool _3370 = _591.surface == 1;
    bool _3376;
    if (_3370)
    {
        _3376 = _449.pass != 1;
    }
    else
    {
        _3376 = _3370;
    }
    if (_3376)
    {
        float3 param_2 = texel.xyz * _591.colDiffuse.xyz;
        float3 _3386 = skinColor(param_2, _591, uv, rest, secondary, tint);
        return _3386;
    }
    if (_591.surface == 9)
    {
        opacity = texel.w;
        bool _3397 = _591.detail.w == 1.0;
        bool _3403;
        if (_3397)
        {
            _3403 = uv.x > 0.5;
        }
        else
        {
            _3403 = _3397;
        }
        bool _3409;
        if (_3403)
        {
            _3409 = uv.y > 0.5;
        }
        else
        {
            _3409 = _3403;
        }
        if (_3409)
        {
            if (_449.pass == 1)
            {
                discard_fragment();
            }
            float facing = abs(dot(fast::normalize(normal), fast::normalize(float3(_449.eye) - position)));
            opacity *= (0.100000001490116119384765625 + (0.550000011920928955078125 * powr(1.0 - fast::min(1.0, facing), 5.0)));
        }
    }
    if (_591.surface == 3)
    {
        if (texel.w < 0.5)
        {
            discard_fragment();
        }
        return mix(texel.xyz, float3(dot(texel.xyz, float3(0.2599999904632568359375, 0.62999999523162841796875, 0.10999999940395355224609375))), float3(0.23999999463558197021484375));
    }
    if (_591.surface == 6)
    {
        float param_3 = texel.w;
        float param_4;
        float3 _3465 = lashColor(param_3, param_4, _591, uv, rest);
        opacity = param_4;
        return _3465;
    }
    if (hair(_591))
    {
        float4 param_5 = texel;
        float param_6;
        float3 _3474 = hairColor(param_5, param_6, _591, uv, rest, secondary, texture0, texture0Smplr);
        opacity = param_6;
        return _3474;
    }
    if (_591.surface == 5)
    {
        float strand = dot(texel.xyz, float3(0.25, 0.62000000476837158203125, 0.12999999523162841796875));
        opacity = fast::min(1.0, texel.w * 1.2999999523162841796875);
        return _591.colDiffuse.xyz * (0.3300000131130218505859375 + (strand * 2.0));
    }
    if (_591.surface == 4)
    {
        float shade = dot(texel.xyz, float3(0.23000000417232513427734375, 0.62999999523162841796875, 0.14000000059604644775390625));
        float3 _3512;
        if (secondary.x > 0.5)
        {
            _3512 = _591.detail.xyz;
        }
        else
        {
            _3512 = _591.colDiffuse.xyz;
        }
        float3 fabric = _3512;
        if (all(fabric == float3(1.0)))
        {
            return texel.xyz;
        }
        return (fabric * shade) * ((secondary.x > 0.5) ? 1.7799999713897705078125 : 1.41999995708465576171875);
    }
    return texel.xyz * _591.colDiffuse.xyz;
}

static inline __attribute__((always_inline))
float2 renderUV(thread float2& uv)
{
    uv.y = 1.0 - uv.y;
    return uv;
}

static inline __attribute__((always_inline))
float studioShadow(thread const float3& n, thread const float3& key, constant Frame& _449, thread float3& offset, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr)
{
    float3 shadow = (_449.shadowMatrix[0] * float4(offset, 1.0)).xyz;
    bool _3219 = _449.pass != 3;
    bool _3231;
    if (!_3219)
    {
        _3231 = any(abs(shadow.xy - float2(0.5)) > float2(0.4900000095367431640625));
    }
    else
    {
        _3231 = _3219;
    }
    if (_3231)
    {
        return 0.0;
    }
    float bias0 = 0.0004199999966658651828765869140625 + (0.000780000002123415470123291015625 * (1.0 - fast::max(0.0, dot(n, key))));
    float2 delta = float2(0.001240000012330710887908935546875, 0.0);
    float result = 0.0;
    for (int i = 0; i < 24; i++)
    {
        float2 tap = shadow.xy + (delta * sqrt(float(i) + 0.4000000059604644775390625));
        float2 param = tap;
        float2 _3276 = renderUV(param);
        float3 _3279 = float3(_3276, 0.0);
        float depth = shadowDepth.sample(shadowDepthSmplr, _3279.xy, uint(rint(_3279.z))).x;
        result += smoothstep(0.0, 0.001850000000558793544769287109375, (shadow.z - bias0) - depth);
        delta = float2x2(float2(-0.737370014190673828125, 0.67549002170562744140625), float2(-0.67549002170562744140625, -0.737370014190673828125)) * delta;
    }
    return result / 24.0;
}

static inline __attribute__((always_inline))
float pores(thread float3& rest)
{
    float close = 1.0 - smoothstep(0.00069999997504055500030517578125, 0.00200000009499490261077880859375, length(fwidth(rest)));
    float _1716;
    if (close > 0.0)
    {
        float3 param = rest * 955.0;
        _1716 = tissue(param) * close;
    }
    else
    {
        _1716 = 0.0;
    }
    return _1716;
}

static inline __attribute__((always_inline))
float3 skinLight(thread float3& base, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& pore, constant Draw& _591, thread float3& rest, thread float2& secondary, thread float4& tint)
{
    float nl = dot(n, l);
    float3 wrap = float3(0.560000002384185791015625, 0.3300000131130218505859375, 0.2599999904632568359375);
    float3 diffuse = fast::max(float3(0.0), (float3(nl) + wrap) / (float3(1.0) + wrap));
    float tissueLight = (tint.z * fast::max(0.0, -nl)) * (1.0 - fast::max(0.0, dot(n, v)));
    diffuse += (float3(0.550000011920928955078125, 0.119999997317790985107421875, 0.07999999821186065673828125) * tissueLight);
    float nh = fast::max(0.0, dot(n, fast::normalize(v + l)));
    float wet = secondary.y;
    float oil = secondary.x;
    float specular = (0.0280000008642673492431640625 + (0.0540000014007091522216796875 * oil)) * powr(nh, 24.0);
    specular += (((0.0170000009238719940185546875 + (0.06800000369548797607421875 * oil)) + (0.20000000298023223876953125 * wet)) * powr(nh, 119.0));
    base *= (1.0 + (0.0949999988079071044921875 * pore));
    specular *= (1.0 + (0.709999978542327880859375 * pore));
    specular *= (smoothstep(-0.1500000059604644775390625, 0.4600000083446502685546875, nl) * (1.0 - (beard(_591, rest, tint) * 0.699999988079071044921875)));
    return (base * diffuse) + float3(specular);
}

static inline __attribute__((always_inline))
float3 softHighlights(thread const float3& color)
{
    float peak = fast::max(color.x, fast::max(color.y, color.z));
    float excess = fast::max(0.0, peak - 0.790000021457672119140625);
    return color * (1.0 - ((excess * excess) / ((0.20999999344348907470703125 + excess) * fast::max(peak, 0.790000021457672119140625))));
}

static inline __attribute__((always_inline))
float3 hairSheen(thread const float3& base, thread const float3& n, thread const float3& v, thread const float3& l, constant Draw& _591, thread float2& uv, thread float2& secondary, thread float3& fiber)
{
    float3 h = fast::normalize(v + l);
    float3 t = fast::normalize(fiber + float3(9.9999997473787516355514526367188e-06));
    float _2561;
    if (_591.surface == 10)
    {
        _2561 = fract(floor(uv.x) * 0.61803400516510009765625);
    }
    else
    {
        _2561 = dot(base, float3(0.3300000131130218505859375));
    }
    float shift = _2561;
    float primary = dot(fast::normalize(t + (n * (0.07999999821186065673828125 + (0.119999997317790985107421875 * shift)))), h);
    float alternate = dot(fast::normalize(t - (n * 0.2599999904632568359375)), h);
    float facing = smoothstep(-0.1500000059604644775390625, 0.85000002384185791015625, dot(n, l));
    float3 sheen = float3(0.189999997615814208984375, 0.17000000178813934326171875, 0.1500000059604644775390625) * exp(((-48.0) * primary) * primary);
    sheen += ((float3(0.07999999821186065673828125) + (base * 0.2599999904632568359375)) * exp(((-18.0) * alternate) * alternate));
    if (all(secondary == float2(0.0)))
    {
        sheen *= 0.2199999988079071044921875;
    }
    return (sheen * facing) * (0.4199999868869781494140625 + (0.519999980926513671875 * shift));
}

static inline __attribute__((always_inline))
float3 portrait(thread const float3& base, thread const float3& n, thread const float3& v, constant Frame& _449, thread float3& offset, constant Draw& _591, thread float2& uv, thread float3& rest, thread float2& secondary, thread float4& tint, thread float3& fiber, texture2d_array<float> shadowDepth, sampler shadowDepthSmplr)
{
    float3 key = float3(0.514933288097381591796875, 0.617919921875, -0.59415376186370849609375);
    float3 rim = float3(-0.6859796047210693359375, 0.407879769802093505859375, 0.60254967212677001953125);
    float3 param = n;
    float3 param_1 = key;
    float visibility = 1.0 - ((hair(_591) ? 0.2700000107288360595703125 : 0.670000016689300537109375) * studioShadow(param, param_1, _449, offset, shadowDepth, shadowDepthSmplr));
    float diffuse = fast::max(0.0, (dot(n, key) + 0.12999999523162841796875) / 1.12999999523162841796875);
    float edge = powr(1.0 - fast::clamp(dot(n, v), 0.0, 1.0), 2.0);
    float back = fast::max(0.0, dot(n, rim));
    float3 bounce = float3(0.37999999523162841796875, 0.435000002384185791015625, 0.4900000095367431640625) + float3(0.0949999988079071044921875 * n.y);
    if (_591.surface == 1)
    {
        float3 fill = float3(0.4199999868869781494140625, 0.449999988079071044921875, 0.5099999904632568359375) + float3(0.0610000006854534149169921875 * n.y);
        float3 param_2 = base;
        float3 param_3 = n;
        float3 param_4 = v;
        float3 param_5 = key;
        float param_6 = pores(rest);
        float3 _3692 = skinLight(param_2, param_3, param_4, param_5, param_6, _591, rest, secondary, tint);
        float3 lit = (_3692 * float3(0.709999978542327880859375, 0.670000016689300537109375, 0.62999999523162841796875)) * visibility;
        float3 param_7 = ((base * fill) + lit) + (((base + float3(0.310000002384185791015625 * edge)) * float3(0.4900000095367431640625, 0.670000016689300537109375, 0.7200000286102294921875)) * back);
        return softHighlights(param_7);
    }
    float3 light = bounce + ((float3(0.800000011920928955078125, 0.689999997615814208984375, 0.579999983310699462890625) * diffuse) * visibility);
    light += (float3(0.519999980926513671875, 0.709999978542327880859375, 0.769999980926513671875) * back);
    float gloss = (_591.surface == 3) ? 0.14000000059604644775390625 : 0.02199999988079071044921875;
    float specular = powr(fast::max(dot(n, fast::normalize(v + key)), 0.0), (_591.surface == 3) ? 160.0 : 32.0);
    float3 _3750;
    if (hair(_591))
    {
        _3750 = base * float3(0.23000000417232513427734375, 0.310000002384185791015625, 0.37999999523162841796875);
    }
    else
    {
        _3750 = float3(0.20000000298023223876953125, 0.300000011920928955078125, 0.3300000131130218505859375);
    }
    float3 edgeColor = _3750;
    float3 color = ((base * light) + float3((gloss * specular) * visibility)) + ((edgeColor * edge) * back);
    if (hair(_591))
    {
        float3 param_8 = base;
        float3 param_9 = n;
        float3 param_10 = v;
        float3 param_11 = key;
        float3 param_12 = base;
        float3 param_13 = n;
        float3 param_14 = v;
        float3 param_15 = rim;
        color += ((hairSheen(param_8, param_9, param_10, param_11, _591, uv, secondary, fiber) * visibility) + (hairSheen(param_12, param_13, param_14, param_15, _591, uv, secondary, fiber) * 0.63999998569488525390625));
    }
    bool _3803 = hair(_591);
    bool _3810;
    if (!_3803)
    {
        _3810 = _591.surface == 11;
    }
    else
    {
        _3810 = _3803;
    }
    float3 _3811;
    if (_3810)
    {
        float3 param_16 = color;
        _3811 = softHighlights(param_16);
    }
    else
    {
        _3811 = color;
    }
    return _3811;
}

static inline __attribute__((always_inline))
float3 eyeLight(thread const float3& rgb, thread const float3& base, thread float2& uv)
{
    float2 pupil = select(float2(0.2949999868869781494140625, 0.70200002193450927734375), float2(0.704999983310699462890625, 0.296999990940093994140625), bool2(uv.x > 0.5));
    float2 iris = uv - pupil;
    float glint = 1.0 - smoothstep(0.004999999888241291046142578125, 0.017999999225139617919921875, length(iris - float2(-0.03599999845027923583984375, -0.037000000476837158203125)));
    glint += (0.319999992847442626953125 * (1.0 - smoothstep(0.0030000000260770320892333984375, 0.01200000010430812835693359375, length(iris - float2(0.05099999904632568359375, -0.01400000043213367462158203125)))));
    float radius = length(iris);
    float3 color = mix(rgb, base, float3(0.14000000059604644775390625)) * (0.569999992847442626953125 + (0.38999998569488525390625 * smoothstep(-0.06599999964237213134765625, 0.0089999996125698089599609375, iris.y)));
    color *= (1.0 + (0.14000000059604644775390625 * (1.0 - smoothstep(0.0599999986588954925537109375, 0.10999999940395355224609375, radius))));
    color = mix(float3(0.026000000536441802978515625, 0.0199999995529651641845703125, 0.0170000009238719940185546875), color, float3(smoothstep(0.0320000015199184417724609375, 0.046999998390674591064453125, radius)));
    return color + (float3(0.810000002384185791015625, 0.86000001430511474609375, 0.939999997615814208984375) * glint);
}

static inline __attribute__((always_inline))
float2 surroundings(thread const float3& n, constant Frame& _449, thread float3& position, texture3d<float> skyVolume, sampler skyVolumeSmplr)
{
    if (_449.skylight.w == 0.0)
    {
        return float2(1.0, 0.0);
    }
    float3 cell = ((position - _449.skylight.xyz) + (n * 1.2000000476837158203125)) / float3(1.5);
    float3 q = cell.xzy / float3(96.0, 96.0, 20.0);
    float3 border = fast::min(q, float3(1.0) - q) * float3(8.0, 8.0, 10.0);
    float inside = fast::clamp(fast::min(fast::min(border.x, border.y), border.z), 0.0, 1.0);
    return mix(float2(1.0, 0.0), skyVolume.sample(skyVolumeSmplr, q).xy, float2(inside));
}

static inline __attribute__((always_inline))
float3 ambientLight(thread const float3& n, thread const float& open, constant Frame& _449, thread float3& airLight, thread float3& sunLight, thread float3& domeLight)
{
    float3 ground = float3(0.23000000417232513427734375, 0.20000000298023223876953125, 0.1599999964237213134765625) * (domeLight + ((sunLight * 0.550000011920928955078125) * fast::max(_449.sun[1u], 0.0)));
    float3 outside = mix(ground, domeLight, float3(0.5 + (0.5 * n.y)));
    float2 side = fast::normalize(float2(_449.sun[0], _449.sun[2]) + float2(9.9999997473787516355514526367188e-05));
    outside += (((sunLight * 0.0599999986588954925537109375) + (airLight * 0.07999999821186065673828125)) * fast::max(dot(n.xz, side), 0.0));
    float3 indoor = ((domeLight * 0.4600000083446502685546875) + (sunLight * 0.0949999988079071044921875)) * (0.86000001430511474609375 + (0.14000000059604644775390625 * n.y));
    return mix(indoor, outside, float3(open));
}

static inline __attribute__((always_inline))
float tent(thread float3& q, thread const float& layer, thread const float& texel, texture2d_array<float> shadowMap, sampler shadowMapSmplr)
{
    float2 param = q.xy;
    float2 _242 = renderUV(param);
    q.x = _242.x;
    q.y = _242.y;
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
        float4 _381 = float4(x.x, y[j], layer, q.z);
        float4 _393 = float4(x.y, y[j], layer, q.z);
        float4 _405 = float4(x.z, y[j], layer, q.z);
        float3 row = float3(spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _381.xy, uint(rint(_381.z)), _381.w), spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _393.xy, uint(rint(_393.z)), _393.w), spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _405.xy, uint(rint(_405.z)), _405.w));
        sum += (wy[j] * dot(row, wx));
    }
    return sum / 144.0;
}

static inline __attribute__((always_inline))
float sunlight(thread const float3& n, texture2d_array<float> shadowMap, sampler shadowMapSmplr, constant Frame& _449, thread float3& offset)
{
    float light = 0.0;
    float open = 1.0;
    for (int i = 0; (i < 3) && (open > 0.0040000001899898052215576171875); i++)
    {
        float4 scale = _449.cascade[i];
        if (scale.w == 0.0)
        {
            continue;
        }
        float3 q = (_449.shadowMatrix[i] * float4(offset + ((n * scale.x) * 1.5), 1.0)).xyz;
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
        float _528 = tent(param, param_1, param_2, shadowMap, shadowMapSmplr);
        light += (share * _528);
        open -= share;
    }
    return light + open;
}

static inline __attribute__((always_inline))
float3 received(thread const float3& n, thread const float3& l, constant Draw& _591)
{
    float3 wrap = select(float3(0.0), float3(0.560000002384185791015625, 0.3300000131130218505859375, 0.2599999904632568359375), bool3(_591.surface == 1));
    return fast::max((float3(dot(n, l)) + wrap) / (float3(1.0) + wrap), float3(0.0));
}

static inline __attribute__((always_inline))
float3 lit(thread const float3& base, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& pore, constant Draw& _591, thread float2& uv, thread float3& rest, thread float2& secondary, thread float4& tint, thread float3& fiber)
{
    if (_591.surface == 1)
    {
        float3 param = base;
        float3 param_1 = n;
        float3 param_2 = v;
        float3 param_3 = l;
        float param_4 = pore;
        float3 _3866 = skinLight(param, param_1, param_2, param_3, param_4, _591, rest, secondary, tint);
        return _3866;
    }
    float3 color = base * fast::max(dot(n, l), 0.0);
    float3 _3876;
    if (hair(_591))
    {
        float3 param_5 = base;
        float3 param_6 = n;
        float3 param_7 = v;
        float3 param_8 = l;
        _3876 = color + hairSheen(param_5, param_6, param_7, param_8, _591, uv, secondary, fiber);
    }
    else
    {
        _3876 = color;
    }
    return _3876;
}

static inline __attribute__((always_inline))
uint4 lampCell(thread const int3& cell, thread const int& level0, const device Cells& _2906)
{
    return _2906.lampCells[cell.x + (64 * (cell.z + (64 * (cell.y + (16 * level0)))))];
}

static inline __attribute__((always_inline))
uint4 lampsNearby(thread float3& position, const device Cells& _2906, const device Lamps& _2943)
{
    for (int i = 0; i < 2; i++)
    {
        int3 cell = int3(floor((position - _2943.lampGrid[i].xyz) / float3(((device float*)&_2943.lampGrid[i])[3u])));
        bool _2959 = all(cell >= int3(0));
        bool _2966;
        if (_2959)
        {
            _2966 = all(cell < int3(64, 16, 64));
        }
        else
        {
            _2966 = _2959;
        }
        if (_2966)
        {
            int3 param = cell;
            int param_1 = i;
            return lampCell(param, param_1, _2906);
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
float lampOpen(thread const int& i, thread const float3& n, thread float3& position, const device Lamps& _2943, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float3 ray = position - float3(_2943.lamp[i].position);
    float3 size = abs(ray);
    ray += (n * (0.02999999932944774627685546875 + (0.0199999995529651641845703125 * fast::max(size.x, fast::max(size.y, size.z)))));
    size = abs(ray);
    float3 q = float3(ray.xy, ray.z);
    float face = 4.0;
    bool _3033 = size.x > size.y;
    bool _3041;
    if (_3033)
    {
        _3041 = size.x > size.z;
    }
    else
    {
        _3041 = _3033;
    }
    if (_3041)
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
    float2 place = float2(mod(_2943.lamp[i].place, 12.0), floor(_2943.lamp[i].place / 12.0));
    float compare = 0.5 + ((0.5 * (32.5 - (32.0 / ((depth * 0.9900000095367431640625) - 0.0199999995529651641845703125)))) / 31.5);
    float2 param = uv;
    float2 _3126 = renderUV(param);
    float4 _3134 = float4((place + _3126) / float2(12.0), face, compare);
    return spvDepthCast(lampShadow).sample_compare(lampShadowSmplr, _3134.xy, uint(rint(_3134.z)), _3134.w);
}

static inline __attribute__((always_inline))
float3 lampEnergy(thread const int& i, thread const float3& n, thread float3& l, thread float3& position, const device Lamps& _2943, texture2d_array<float> lampShadow, sampler lampShadowSmplr)
{
    float3 delta = float3(_2943.lamp[i].position) - position;
    float d2 = dot(delta, delta);
    float edge = d2 * _2943.lamp[i].edge;
    l = delta * rsqrt(fast::max(d2, 9.9999997473787516355514526367188e-05));
    if (edge >= 1.0)
    {
        return float3(0.0);
    }
    float share = ((1.0 - (edge * edge)) * (1.0 - (edge * edge))) / (1.0 + (d2 * _2943.lamp[i].core));
    if (_2943.lamp[i].shade > 0.0)
    {
        int param = i;
        float3 param_1 = n;
        share *= mix(1.0, lampOpen(param, param_1, position, _2943, lampShadow, lampShadowSmplr), _2943.lamp[i].shade);
    }
    return float3(_2943.lamp[i].light) * (2.0 * share);
}

static inline __attribute__((always_inline))
float3 display(thread const float3& light)
{
    float3 x = light * 1.08000004291534423828125;
    float peak = fast::max(fast::max(x.x, x.y), fast::max(x.z, 9.9999997473787516355514526367188e-05));
    return sqrt(mix(x * ((1.0 - exp(-peak)) / peak), float3(1.0) - exp(-x), float3(0.4000000059604644775390625)));
}

static inline __attribute__((always_inline))
float3 tone(thread const float3& light)
{
    float3 param = light * 0.21400000154972076416015625;
    return display(param) / float3(0.5);
}

static inline __attribute__((always_inline))
bool unlit(constant Draw& _591, thread float4& tint)
{
    bool _3897 = _591.surface == 0;
    bool _3904;
    if (_3897)
    {
        _3904 = tint.w < 0.00999999977648258209228515625;
    }
    else
    {
        _3904 = _3897;
    }
    return _3904;
}

static inline __attribute__((always_inline))
float daylight(constant Frame& _449)
{
    return smoothstep(-0.1500000059604644775390625, 0.20999999344348907470703125, _449.skySun.y);
}

static inline __attribute__((always_inline))
float3 airColor(thread const float3& ray, constant Frame& _449, thread float3& airLight, thread float3& sunLight)
{
    float toward = fast::max(dot(ray, _449.skySun.xyz), 0.0);
    float glow = (0.054999999701976776123046875 * powr(toward, 5.0)) + (0.12999999523162841796875 * powr(toward, 40.0));
    return airLight + ((sunLight * glow) * daylight(_449));
}

static inline __attribute__((always_inline))
float3 hazeAt(thread const float& distanceToEye, constant Frame& _449, thread float3& position)
{
    float fog = _449.weather.z;
    float _2710;
    if (_449.fogDistance > 0.0)
    {
        _2710 = _449.fogDistance;
    }
    else
    {
        _2710 = 3140.0;
    }
    float reach = _2710;
    float density = ((0.0003600000054575502872467041015625 * (3140.0 / reach)) + (0.001550000044517219066619873046875 * _449.weather.y)) + (((0.02099999971687793731689453125 * fog) * fog) * fog);
    float low = exp((-0.006000000052154064178466796875) * fast::max(0.0, fast::min(position.y, _449.eye[1u])));
    density *= mix(1.0, fast::max(0.4199999868869781494140625, low), fog);
    float3 scatter = mix(float3(0.7200000286102294921875, 1.0, 1.41999995708465576171875), float3(1.0), float3(fast::clamp(fog + _449.weather.y, 0.0, 1.0)));
    float3 fade = float3(1.0) - exp(scatter * ((-fast::max(0.0, distanceToEye - 3.0)) * density));
    return mix(fade, float3(1.0), float3(smoothstep(0.4600000083446502685546875 * reach, reach, distanceToEye)));
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _449 [[buffer(0)]], constant Draw& _591 [[buffer(1)]], const device Lamps& _2943 [[buffer(2)]], const device Cells& _2906 [[buffer(3)]], texture2d<float> texture0 [[texture(0)]], texture2d_array<float> shadowMap [[texture(1)]], texture2d_array<float> shadowDepth [[texture(2)]], texture3d<float> skyVolume [[texture(3)]], texture2d_array<float> lampShadow [[texture(4)]], sampler texture0Smplr [[sampler(0)]], sampler shadowMapSmplr [[sampler(1)]], sampler shadowDepthSmplr [[sampler(2)]], sampler skyVolumeSmplr [[sampler(3)]], sampler lampShadowSmplr [[sampler(4)]], bool gl_FrontFacing [[front_facing]])
{
    rpc_main_out out = {};
    float3 position = in.offset + float3(_449.origin);
    float param;
    float3 _3914 = albedo(param, _449, _591, in.uv, in.rest, in.secondary, in.tint, gl_FrontFacing, in.normal, position, texture0, texture0Smplr);
    float opacity = param;
    float3 base = _3914;
    if (_449.pass == 1)
    {
        out.finalColor = float4(1.0);
        return out;
    }
    float3 n = fast::normalize(in.normal);
    bool _3930 = _591.surface != 0;
    bool _3935;
    if (_3930)
    {
        _3935 = !gl_FrontFacing;
    }
    else
    {
        _3935 = _3930;
    }
    bool _3940;
    if (_3935)
    {
        _3940 = !hair(_591);
    }
    else
    {
        _3940 = _3935;
    }
    if (_3940)
    {
        n = -n;
    }
    float3 v = -fast::normalize(in.offset);
    if (_449.pass >= 2)
    {
        float3 param_1 = base;
        float3 param_2 = n;
        float3 param_3 = v;
        float3 color = portrait(param_1, param_2, param_3, _449, in.offset, _591, in.uv, in.rest, in.secondary, in.tint, in.fiber, shadowDepth, shadowDepthSmplr);
        if (_591.surface == 3)
        {
            float3 param_4 = color;
            float3 param_5 = base;
            color = eyeLight(param_4, param_5, in.uv);
        }
        out.finalColor = float4(color, opacity);
        return out;
    }
    float3 param_6 = float3(0.0);
    float3 param_7 = n;
    float param_8 = surroundings(param_6, _449, position, skyVolume, skyVolumeSmplr).x;
    float3 dome = ambientLight(param_7, param_8, _449, in.airLight, in.sunLight, in.domeLight);
    float3 param_9 = n;
    float3 key = in.sunLight * sunlight(param_9, shadowMap, shadowMapSmplr, _449, in.offset);
    float _3997;
    if (_591.surface == 1)
    {
        _3997 = pores(in.rest);
    }
    else
    {
        _3997 = 0.0;
    }
    float pore = _3997;
    float3 param_10 = n;
    float3 param_11 = float3(_449.sun);
    float3 total = dome + (key * received(param_10, param_11, _591));
    float3 param_12 = base;
    float3 param_13 = n;
    float3 param_14 = v;
    float3 param_15 = float3(_449.sun);
    float param_16 = pore;
    float3 rgb = (base * dome) + (lit(param_12, param_13, param_14, param_15, param_16, _591, in.uv, in.rest, in.secondary, in.tint, in.fiber) * key);
    uint4 nearby = lampsNearby(position, _2906, _2943);
    float3 param_21;
    for (int i = 0; i < 16; i++)
    {
        uint4 param_17 = nearby;
        int param_18 = i;
        int id = lampAt(param_17, param_18);
        if (id == 255)
        {
            break;
        }
        int param_19 = id;
        float3 param_20 = n;
        float3 _4062 = lampEnergy(param_19, param_20, param_21, position, _2943, lampShadow, lampShadowSmplr);
        float3 l = param_21;
        float3 energy = _4062;
        float3 param_22 = n;
        float3 param_23 = l;
        total += (energy * (float3(0.180000007152557373046875) + (received(param_22, param_23, _591) * 0.819999992847442626953125)));
        float3 param_24 = base;
        float3 param_25 = n;
        float3 param_26 = v;
        float3 param_27 = l;
        float param_28 = pore;
        rgb += (((base * 0.180000007152557373046875) + (lit(param_24, param_25, param_26, param_27, param_28, _591, in.uv, in.rest, in.secondary, in.tint, in.fiber) * 0.819999992847442626953125)) * energy);
    }
    float3 param_29 = total;
    rgb *= (tone(param_29) / fast::max(total, float3(9.9999997473787516355514526367188e-05)));
    if (unlit(_591, in.tint))
    {
        rgb = in.tint.xyz;
    }
    bool _4113 = _591.surface == 1;
    bool _4118;
    if (!_4113)
    {
        _4118 = hair(_591);
    }
    else
    {
        _4118 = _4113;
    }
    bool _4125;
    if (!_4118)
    {
        _4125 = _591.surface == 11;
    }
    else
    {
        _4125 = _4118;
    }
    if (_4125)
    {
        float3 param_30 = rgb;
        rgb = softHighlights(param_30);
    }
    if (_591.surface == 3)
    {
        float3 param_31 = rgb;
        float3 param_32 = base;
        rgb = eyeLight(param_31, param_32, in.uv);
    }
    float3 param_33 = -v;
    float3 param_34 = airColor(param_33, _449, in.airLight, in.sunLight);
    float param_35 = length(in.offset);
    out.finalColor = float4(mix(rgb, display(param_34), hazeAt(param_35, _449, position)), opacity);
    return out;
}
