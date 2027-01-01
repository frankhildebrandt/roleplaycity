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
    float4 place [[user(locn0), flat]];
    float4 light [[user(locn1), flat]];
    float4 sides [[user(locn2), flat]];
    float4 levels [[user(locn3), flat]];
};

static inline __attribute__((always_inline))
float4 neonHeight(thread const float4& layer)
{
    return float4(4.5) + ((layer + float4(0.5)) * 0.75);
}

static inline __attribute__((always_inline))
float between(thread const float& at, thread const float2& walls)
{
    float2 past = (float2(-at, at) - walls) / (float2(0.3499999940395355224609375) + (walls * 0.300000011920928955078125));
    return fast::clamp(1.0 - fast::max(past.x, past.y), 0.0, 1.0);
}

static inline __attribute__((always_inline))
float4 lightAt(thread const float2& ground, thread const float& rise, thread float4& place, thread float4& levels, thread float4& sides, thread float4& light)
{
    float far2 = dot(ground, ground) + (rise * rise);
    float fade = fast::max(1.0 - (far2 / (place.w * place.w)), 0.0);
    float param = dot(ground, levels.zw);
    float2 param_1 = sides.xy;
    float param_2 = dot(ground, float2(-levels.w, levels.z));
    float2 param_3 = sides.zw;
    float param_4 = rise;
    float2 param_5 = levels.xy;
    float open = (between(param, param_1) * between(param_2, param_3)) * between(param_4, param_5);
    return float4(light.xyz * (((fade * fade) * open) / (far2 + 0.07999999821186065673828125)), 0.0);
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Draw& _156 [[buffer(0)]], float4 gl_FragCoord [[position]])
{
    rpc_main_out out = {};
    float2 ground = ((gl_FragCoord.xy * 144.0) / float2(288.0)) - in.place.xz;
    float4 param = float4(_156.slice) + float4(0.0, 1.0, 2.0, 3.0);
    float4 rise = neonHeight(param) - float4(in.place.y);
    float2 param_1 = ground;
    float param_2 = rise.x;
    out.light0 = lightAt(param_1, param_2, in.place, in.levels, in.sides, in.light);
    float2 param_3 = ground;
    float param_4 = rise.y;
    out.light1 = lightAt(param_3, param_4, in.place, in.levels, in.sides, in.light);
    float2 param_5 = ground;
    float param_6 = rise.z;
    out.light2 = lightAt(param_5, param_6, in.place, in.levels, in.sides, in.light);
    float2 param_7 = ground;
    float param_8 = rise.w;
    out.light3 = lightAt(param_7, param_8, in.place, in.levels, in.sides, in.light);
    return out;
}
