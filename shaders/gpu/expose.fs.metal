#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct Draw
{
    float share;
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
float beyondWhite(thread const float3& color)
{
    float top = fast::max(color.x, fast::max(color.y, color.z));
    float peak = -log(fast::max(1.0 - (top * top), 0.001000000047497451305389404296875));
    float share = fast::clamp((peak - 2.2000000476837158203125) / 2.7999999523162841796875, 0.0, 1.0);
    return share * share;
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Draw& _176 [[buffer(0)]], texture2d<float> picture [[texture(0)]], sampler pictureSmplr [[sampler(0)]])
{
    rpc_main_out out = {};
    float2 param = in.fragTexCoord;
    float2 _158 = renderUV(param);
    float3 color = picture.sample(pictureSmplr, _158, level(0.0)).xyz;
    float3 param_1 = color;
    float3 param_2 = color;
    out.finalColor = float4(undisplay(param_1) * (1.0 + (7.0 * beyondWhite(param_2))), _176.share);
    return out;
}
