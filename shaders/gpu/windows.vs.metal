#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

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
    float4 gl_Position [[position]];
};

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
    bool _125 = rgb.x < 40;
    bool _133;
    if (!_125)
    {
        _133 = rgb.x > 72;
    }
    else
    {
        _133 = _125;
    }
    bool _143;
    if (!_133)
    {
        _143 = (rgb.x & 7) != 0;
    }
    else
    {
        _143 = _133;
    }
    bool _154;
    if (!_143)
    {
        _154 = rgb.y != (rgb.x + 16);
    }
    else
    {
        _154 = _143;
    }
    if (_154)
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
    bool _217;
    if (assigned)
    {
        _217 = (((style == 3) || (style == 5)) || (style == 6)) || (style == 7);
    }
    else
    {
        _217 = assigned;
    }
    if (_217)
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

vertex rpc_main_out rpc_main(constant Draw& _365 [[buffer(0)]], const device Windows& _269 [[buffer(1)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])
{
    rpc_main_out out = {};
    float4 place = _269.windows[3 * int(gl_InstanceIndex)];
    out.pane = _269.windows[(3 * int(gl_InstanceIndex)) + 1];
    float4 tint = _269.windows[(3 * int(gl_InstanceIndex)) + 2];
    out.center = place.xyz;
    float2 param = float2(place.w, 63.40000152587890625);
    float seed = grain(param);
    int style = roomStyle(tint);
    float param_1 = seed;
    float param_2 = seed;
    int param_3 = style;
    bool param_4 = style >= 0;
    float3 param_5 = bulbOf(param_2, param_3, param_4);
    out.glow = warmAndCool(param_5) * bulbPower(param_1);
    float2 corner = float2(float(int(gl_VertexIndex) & 1), float(int(gl_VertexIndex) >> 1));
    float2 side = (float2(out.pane.y, -out.pane.x) * ((2.0 * corner.x) - 1.0)) * ((0.5 * out.pane.z) + 7.5);
    float2 at = (out.center.xz + side) + ((out.pane.xy * corner.y) * 7.5);
    float4 param_6 = float4(_365.slice) + float4(0.0, 1.0, 2.0, 3.0);
    float4 heights = heightOf(param_6);
    bool _385 = out.center.y > ((heights.x - (0.5 * out.pane.w)) - 7.5);
    bool _398;
    if (_385)
    {
        _398 = out.center.y < ((heights.w + (0.5 * out.pane.w)) + 7.5);
    }
    else
    {
        _398 = _385;
    }
    bool near = _398;
    float4 _404;
    if (near)
    {
        _404 = float4(((2.0 * at.x) / 144.0) - 1.0, 1.0 - ((2.0 * at.y) / 144.0), 0.5, 1.0);
    }
    else
    {
        _404 = float4(2.0, 2.0, 2.0, 1.0);
    }
    out.gl_Position = _404;
    return out;
}
