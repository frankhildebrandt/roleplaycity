#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct rpc_main_out
{
    float4 finalColor [[color(0)]];
};

static inline __attribute__((always_inline))
float4 neighbour(thread const int2& offset, thread float4& gl_FragCoord, texture2d<float> texture0, sampler texture0Smplr)
{
    int2 at = int2(gl_FragCoord.xy) + offset;
    return texture0.read(uint2(clamp(at, int2(0), int2(texture0.get_width(), texture0.get_height()) - int2(1))), 0);
}

static inline __attribute__((always_inline))
float4 weighted(thread const float4& tap, thread const float& expected, thread const float& depth)
{
    float gap = abs(abs(tap.w) - expected) * depth;
    float _74;
    if (tap.w == 0.0)
    {
        _74 = 0.0;
    }
    else
    {
        _74 = 1.0 - smoothstep(0.0040000001899898052215576171875, 0.006000000052154064178466796875, gap);
    }
    float weight = _74;
    float lit = float(tap.w > 0.0);
    return float4(tap.x, tap.z * lit, 1.0, lit) * weight;
}

static inline __attribute__((always_inline))
float slopeAlong(thread const float4& center, thread const int2& direction, thread float4& sum, thread float4& gl_FragCoord, texture2d<float> texture0, sampler texture0Smplr)
{
    int2 param = int2(-2) * direction;
    float4 outer = neighbour(param, gl_FragCoord, texture0, texture0Smplr);
    int2 param_1 = -direction;
    float4 lo = neighbour(param_1, gl_FragCoord, texture0, texture0Smplr);
    int2 param_2 = direction;
    float4 hi = neighbour(param_2, gl_FragCoord, texture0, texture0Smplr);
    float invDepth = abs(center.w);
    float left = invDepth - abs(lo.w);
    float right = abs(hi.w) - invDepth;
    float previous = abs(lo.w) - abs(outer.w);
    previous *= (1.0 - smoothstep(0.07999999821186065673828125, 0.119999997317790985107421875, abs(previous) * lo.y));
    float slope = fast::clamp(previous, fast::min(left, right), fast::max(left, right));
    float4 param_3 = outer;
    float param_4 = invDepth - (2.0 * slope);
    float param_5 = center.y;
    sum += weighted(param_3, param_4, param_5);
    float4 param_6 = lo;
    float param_7 = invDepth - slope;
    float param_8 = center.y;
    float4 param_9 = hi;
    float param_10 = invDepth + slope;
    float param_11 = center.y;
    sum += (weighted(param_6, param_7, param_8) + weighted(param_9, param_10, param_11));
    return slope;
}

fragment rpc_main_out rpc_main(texture2d<float> texture0 [[texture(0)]], sampler texture0Smplr [[sampler(0)]], float4 gl_FragCoord [[position]])
{
    rpc_main_out out = {};
    float4 center = texture0.read(uint2(int2(gl_FragCoord.xy)), 0);
    if (center.w == 0.0)
    {
        out.finalColor = float4(center.xyz, 1.0);
        return out;
    }
    float4 sum = float4(center.xz, 1.0, 1.0);
    float4 param = center;
    int2 param_1 = int2(1, 0);
    float4 param_2 = sum;
    float _240 = slopeAlong(param, param_1, param_2, gl_FragCoord, texture0, texture0Smplr);
    sum = param_2;
    float dx = _240;
    float4 param_3 = center;
    int2 param_4 = int2(0, 1);
    float4 param_5 = sum;
    float _249 = slopeAlong(param_3, param_4, param_5, gl_FragCoord, texture0, texture0Smplr);
    sum = param_5;
    float dy = _249;
    for (int y = -2; y < 2; y++)
    {
        for (int x = -2; x < 2; x++)
        {
            if ((x == 0) || (y == 0))
            {
                continue;
            }
            float expected = (abs(center.w) + (float(x) * dx)) + (float(y) * dy);
            int2 param_6 = int2(x, y);
            float4 param_7 = neighbour(param_6, gl_FragCoord, texture0, texture0Smplr);
            float param_8 = expected;
            float param_9 = center.y;
            sum += weighted(param_7, param_8, param_9);
        }
    }
    float _319;
    if (center.w > 0.0)
    {
        _319 = sum.y / sum.w;
    }
    else
    {
        _319 = 0.0;
    }
    out.finalColor = float4(sum.x / sum.z, center.y, _319, 1.0);
    return out;
}
