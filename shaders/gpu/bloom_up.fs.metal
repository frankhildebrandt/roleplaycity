#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct Draw
{
    float spread;
};

struct rpc_main_out
{
    float4 finalColor [[color(0)]];
};

struct rpc_main_in
{
    float2 fragTexCoord [[user(locn0)]];
};

static inline __attribute__((always_inline))
float2 renderUV(thread float2& uv)
{
    uv.y = 1.0 - uv.y;
    return uv;
}

static inline __attribute__((always_inline))
float3 lightAt(thread const float2& uv, texture2d<float> source, sampler sourceSmplr)
{
    float2 param = uv;
    float2 _36 = renderUV(param);
    return source.sample(sourceSmplr, _36, level(0.0)).xyz;
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Draw& _131 [[buffer(0)]], texture2d<float> source [[texture(0)]], sampler sourceSmplr [[sampler(0)]])
{
    rpc_main_out out = {};
    float2 pixel = float2(1.0) / float2(int2(source.get_width(), source.get_height()));
    float2 param = in.fragTexCoord;
    float3 sum = lightAt(param, source, sourceSmplr) * 4.0;
    for (int side = -1; side <= 1; side += 2)
    {
        float s = float(side);
        float2 param_1 = in.fragTexCoord + float2(s * pixel.x, 0.0);
        float2 param_2 = in.fragTexCoord + float2(0.0, s * pixel.y);
        sum += ((lightAt(param_1, source, sourceSmplr) + lightAt(param_2, source, sourceSmplr)) * 2.0);
        float2 param_3 = in.fragTexCoord + (pixel * s);
        float2 param_4 = in.fragTexCoord + (float2(pixel.x, -pixel.y) * s);
        sum += (lightAt(param_3, source, sourceSmplr) + lightAt(param_4, source, sourceSmplr));
    }
    out.finalColor = float4(sum * (_131.spread / 16.0), 1.0);
    return out;
}
