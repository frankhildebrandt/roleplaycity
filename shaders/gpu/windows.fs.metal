#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct Draw
{
    float slice;
};

struct rpc_main_out
{
    float4 light0 [[color(0)]];
    float4 light1 [[color(1)]];
    float4 light2 [[color(2)]];
    float4 light3 [[color(3)]];
};

struct rpc_main_in
{
    float3 center [[user(locn0), flat]];
    float2 glow [[user(locn1), flat]];
    float4 pane [[user(locn2), flat]];
    float2 reach [[user(locn3), flat]];
};

static inline __attribute__((always_inline))
float4 heightOf(thread const float4& layer)
{
    return ((fast::min(layer, float4(20.0)) + float4(0.5)) * 1.5) + (step(float4(20.0), layer) * ((((layer - float4(20.0)) + float4(0.5)) * 6.0) - float4(0.75)));
}

static inline __attribute__((always_inline))
float4 lightAt(thread const float2& ground, thread float& rise, thread float4& pane, thread float2& reach, thread float2& glow)
{
    float depth = dot(ground, pane.xy);
    float2 side = float2(pane.y, -pane.x);
    float across = dot(ground, side);
    across = sign(across) * fast::max(abs(across) - (0.5 * pane.z), 0.0);
    rise = fast::max(abs(rise) - (0.5 * pane.w), 0.0);
    float far = length(float3(depth, across, rise));
    float area = pane.z * pane.w;
    float fade = fast::max(1.0 - ((far * far) / (reach.x * reach.x)), 0.0);
    float strength = (((area * depth) / (far * (((3.1415998935699462890625 * far) * far) + area))) * fade) * fade;
    if (glow.y < 0.0)
    {
        strength += (((0.449999988079071044921875 * area) / (area + 40.0)) * fade);
    }
    if (reach.y > 0.0)
    {
        strength *= (1.0 - smoothstep(0.0, reach.y, rise));
    }
    float2 toward = (-((pane.xy * depth) + (side * across))) / float2(far);
    return float4(glow, toward * fast::max(glow.x, glow.x + glow.y)) * strength;
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Draw& _224 [[buffer(0)]], float4 gl_FragCoord [[position]])
{
    rpc_main_out out = {};
    float2 ground = ((gl_FragCoord.xy * 144.0) / float2(288.0)) - in.center.xz;
    if (dot(ground, in.pane.xy) <= 0.0500000007450580596923828125)
    {
        discard_fragment();
    }
    float4 param = float4(_224.slice) + float4(0.0, 1.0, 2.0, 3.0);
    float4 rise = heightOf(param) - float4(in.center.y);
    float2 param_1 = ground;
    float param_2 = rise.x;
    float4 _248 = lightAt(param_1, param_2, in.pane, in.reach, in.glow);
    out.light0 = _248;
    float2 param_3 = ground;
    float param_4 = rise.y;
    float4 _255 = lightAt(param_3, param_4, in.pane, in.reach, in.glow);
    out.light1 = _255;
    float2 param_5 = ground;
    float param_6 = rise.z;
    float4 _262 = lightAt(param_5, param_6, in.pane, in.reach, in.glow);
    out.light2 = _262;
    float2 param_7 = ground;
    float param_8 = rise.w;
    float4 _269 = lightAt(param_7, param_8, in.pane, in.reach, in.glow);
    out.light3 = _269;
    return out;
}
