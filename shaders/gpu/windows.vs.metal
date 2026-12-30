#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

// Implementation of signed integer mod accurate to SPIR-V specification
template<typename Tx, typename Ty>
inline Tx spvSMod(Tx x, Ty y)
{
    Tx remainder = x - y * (x / y);
    return select(Tx(remainder + y), remainder, remainder == 0 || (x >= 0) == (y >= 0));
}

struct Windows
{
    float4 windows[1];
};

struct Draw
{
    float slice;
};

struct rpc_main_out
{
    float3 center [[user(locn0)]];
    float2 glow [[user(locn1)]];
    float4 pane [[user(locn2)]];
    float reach [[user(locn3)]];
    float4 gl_Position [[position]];
};

static inline __attribute__((always_inline))
float2 coverAt(thread const float2& at, texture2d<float> texture0, sampler texture0Smplr)
{
    return texture0.sample(texture0Smplr, (at / float2(144.0)), level(0.0)).xy;
}

static inline __attribute__((always_inline))
float throughRoof(thread const float2& ray, thread const float& rise, texture2d<float> texture0, sampler texture0Smplr, thread float3& center)
{
    float2 param = center.xz + (ray * 0.89999997615814208984375);
    float roof = coverAt(param, texture0, texture0Smplr).x;
    if (roof <= center.y)
    {
        return 1.0;
    }
    float2 param_1 = center.xz + ((ray * (roof - center.y)) / float2(rise));
    float2 above = coverAt(param_1, texture0, texture0Smplr);
    float _332;
    if (above.x > (roof - 0.5))
    {
        _332 = 1.0 - above.y;
    }
    else
    {
        _332 = 1.0;
    }
    return _332;
}

static inline __attribute__((always_inline))
float openness(thread const float2& way, texture2d<float> texture0, sampler texture0Smplr, thread float3& center)
{
    float2 aside = float2(way.y, -way.x);
    float sum = 0.0;
    for (int i = 0; i < 9; i++)
    {
        float2 ray = fast::normalize(way + (aside * (float(spvSMod(i, 3)) - 1.0)));
        float rise = 0.119999997317790985107421875 + (0.449999988079071044921875 * float(i / 3));
        float2 param = ray;
        float param_1 = rise;
        float light = throughRoof(param, param_1, texture0, texture0Smplr, center);
        for (float far = 3.0; far < 30.0; far *= 1.7000000476837158203125)
        {
            float2 param_2 = center.xz + (ray * far);
            float2 cover = coverAt(param_2, texture0, texture0Smplr);
            if (cover.x > (center.y + (rise * far)))
            {
                light *= (1.0 - cover.y);
            }
        }
        sum += light;
    }
    return sum / 9.0;
}

static inline __attribute__((always_inline))
void daylight(texture2d<float> texture0, sampler texture0Smplr, thread float3& center, thread float4& pane, thread float2& glow, thread float& reach)
{
    float2 param = pane.xy;
    float ahead = openness(param, texture0, texture0Smplr, center);
    float2 param_1 = -pane.xy;
    float behind = openness(param_1, texture0, texture0Smplr, center);
    if (ahead > behind)
    {
        float4 _449 = pane;
        float2 _451 = -_449.xy;
        pane.x = _451.x;
        pane.y = _451.y;
    }
    float light = fast::max(ahead, behind) * (1.0 - fast::min(ahead, behind));
    glow = float2(light, -light);
    reach = 13.0;
}

static inline __attribute__((always_inline))
float grain(thread const float2& p)
{
    float3 q = fract(p.xyx * float3(0.103100001811981201171875, 0.10300000011920928955078125, 0.097300000488758087158203125));
    q += float3(dot(q, q.yzx + float3(33.3300018310546875)));
    return fract((q.x + q.y) * q.z);
}

static inline __attribute__((always_inline))
int roomStyle(thread float4& tint)
{
    int3 rgb = int3(round(tint.xyz * 255.0));
    int style = (rgb.z - rgb.x) - 24;
    bool _139 = rgb.x < 40;
    bool _147;
    if (!_139)
    {
        _147 = rgb.x > 72;
    }
    else
    {
        _147 = _139;
    }
    bool _157;
    if (!_147)
    {
        _157 = (rgb.x & 7) != 0;
    }
    else
    {
        _157 = _147;
    }
    bool _168;
    if (!_157)
    {
        _168 = rgb.y != (rgb.x + 16);
    }
    else
    {
        _168 = _157;
    }
    if (_168)
    {
        return -1;
    }
    return ((style >= 0) && (style <= 11)) ? style : (-1);
}

static inline __attribute__((always_inline))
float bulbPower(thread const float& seed)
{
    return 0.7599999904632568359375 + (0.4000000059604644775390625 * fract(seed * 7.099999904632568359375));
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
    bool _231;
    if (assigned)
    {
        _231 = (((style == 3) || (style == 5)) || (style == 6)) || (style == 7);
    }
    else
    {
        _231 = assigned;
    }
    if (_231)
    {
        return float3(0.85000002384185791015625, 1.0, 1.17999994754791259765625);
    }
    return mix(float3(1.559999942779541015625, 0.85000002384185791015625, 0.37000000476837158203125), float3(0.709999978542327880859375, 0.959999978542327880859375, 1.16999995708465576171875), float3(step(0.75, fract(seed * 5.309999942779541015625))));
}

static inline __attribute__((always_inline))
float2 warmAndCool(thread const float3& bulb)
{
    float cool = fast::clamp((bulb.z - 0.37000000476837158203125) / 0.800000011920928955078125, 0.0, 1.0);
    return float2(1.0 - cool, cool);
}

static inline __attribute__((always_inline))
float4 heightOf(thread const float4& layer)
{
    return ((fast::min(layer, float4(20.0)) + float4(0.5)) * 1.5) + (step(float4(20.0), layer) * ((((layer - float4(20.0)) + float4(0.5)) * 6.0) - float4(0.75)));
}

vertex rpc_main_out rpc_main(constant Draw& _579 [[buffer(0)]], const device Windows& _477 [[buffer(1)]], texture2d<float> texture0 [[texture(0)]], sampler texture0Smplr [[sampler(0)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])
{
    rpc_main_out out = {};
    float4 place = _477.windows[3 * int(gl_InstanceIndex)];
    out.pane = _477.windows[(3 * int(gl_InstanceIndex)) + 1];
    float4 tint = _477.windows[(3 * int(gl_InstanceIndex)) + 2];
    out.center = place.xyz;
    if (abs(tint.w - 0.24313725531101226806640625) < 0.001000000047497451305389404296875)
    {
        daylight(texture0, texture0Smplr, out.center, out.pane, out.glow, out.reach);
    }
    else
    {
        float2 param = float2(place.w, 63.40000152587890625);
        float seed = grain(param);
        int style = roomStyle(tint);
        float param_1 = seed;
        float param_2 = seed;
        int param_3 = style;
        bool param_4 = style >= 0;
        float3 param_5 = bulbOf(param_2, param_3, param_4);
        out.glow = warmAndCool(param_5) * bulbPower(param_1);
        out.reach = 7.5;
    }
    float2 corner = float2(float(int(gl_VertexIndex) & 1), float(int(gl_VertexIndex) >> 1));
    float2 side = (float2(out.pane.y, -out.pane.x) * ((2.0 * corner.x) - 1.0)) * ((0.5 * out.pane.z) + out.reach);
    float2 at = (out.center.xz + side) + ((out.pane.xy * corner.y) * out.reach);
    float4 param_6 = float4(_579.slice) + float4(0.0, 1.0, 2.0, 3.0);
    float4 heights = heightOf(param_6);
    bool _599 = out.center.y > ((heights.x - (0.5 * out.pane.w)) - out.reach);
    bool _613;
    if (_599)
    {
        _613 = out.center.y < ((heights.w + (0.5 * out.pane.w)) + out.reach);
    }
    else
    {
        _613 = _599;
    }
    bool _624;
    if (_613)
    {
        _624 = (out.glow.x + abs(out.glow.y)) > 0.00999999977648258209228515625;
    }
    else
    {
        _624 = _613;
    }
    bool near = _624;
    float4 _630;
    if (near)
    {
        _630 = float4(((2.0 * at.x) / 144.0) - 1.0, 1.0 - ((2.0 * at.y) / 144.0), 0.5, 1.0);
    }
    else
    {
        _630 = float4(2.0, 2.0, 2.0, 1.0);
    }
    out.gl_Position = _630;
    return out;
}
