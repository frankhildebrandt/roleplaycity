#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct Draw
{
    packed_float3 balance;
    float vignette;
    float2 frame;
    float2 shift;
    float grain;
    float peaking;
    float2 depthScale;
    float focus;
    float aperture;
    uint glowing;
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
float3 lightAt(thread const float2& uv, texture2d<float> texture0, sampler texture0Smplr)
{
    float2 param = uv;
    float2 _199 = renderUV(param);
    float3 found = texture0.sample(texture0Smplr, _199, level(0.0)).xyz;
    return found;
}

static inline __attribute__((always_inline))
float3 display(thread const float3& light)
{
    float3 x = light * 1.08000004291534423828125;
    float peak = fast::max(fast::max(x.x, x.y), fast::max(x.z, 9.9999997473787516355514526367188e-05));
    return sqrt(mix(x * ((1.0 - exp(-peak)) / peak), float3(1.0) - exp(-x), float3(0.4000000059604644775390625)));
}

static inline __attribute__((always_inline))
float luma(thread const float3& color)
{
    return dot(color, float3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));
}

static inline __attribute__((always_inline))
float speck(thread const float2& cell)
{
    float3 p = fract(cell.xyx * float3(0.103100001811981201171875, 0.10300000011920928955078125, 0.097300000488758087158203125));
    p += float3(dot(p, p.yzx + float3(33.3300018310546875)));
    return fract((p.x + p.y) * p.z);
}

static inline __attribute__((always_inline))
float clump(thread const float2& p)
{
    float2 cell = floor(p);
    float2 f = fract(p);
    f = (f * f) * (float2(3.0) - (f * 2.0));
    float2 param = cell;
    float2 param_1 = cell + float2(1.0, 0.0);
    float2 param_2 = cell + float2(0.0, 1.0);
    float2 param_3 = cell + float2(1.0);
    return mix(mix(speck(param), speck(param_1), f.x), mix(speck(param_2), speck(param_3), f.x), f.y) - 0.5;
}

static inline __attribute__((always_inline))
float grainAt(thread const float2& place, thread const float& tone, constant Draw& _307)
{
    float2 param = place * 540.0;
    float2 param_1 = ((float2x2(float2(0.800000011920928955078125, 0.60000002384185791015625), float2(-0.60000002384185791015625, 0.800000011920928955078125)) * place) * 1060.0) + float2(71.0);
    float pattern = clump(param) + (0.800000011920928955078125 * clump(param_1));
    return ((_307.grain * pattern) * sqrt(fast::max((4.0 * tone) * (1.0 - tone), 0.0))) * (1.2000000476837158203125 - (0.5 * tone));
}

static inline __attribute__((always_inline))
float viewDepth(thread const float& raw, thread const float& near, thread const float& shift)
{
    return near / (raw + shift);
}

static inline __attribute__((always_inline))
float confusion(thread const float& depth, thread const float& focus, thread const float& aperture)
{
    if (aperture > 0.0)
    {
        return fast::clamp(aperture * (1.0 - (focus / depth)), -1.0, 1.0);
    }
    float behind = (1.0 - smoothstep(24.0, 32.0, focus)) * fast::max(0.0, 1.0 - ((3.0 * focus) / depth));
    float before = fast::clamp(((0.5 * fast::min(focus, 3.0)) / depth) - 1.0, 0.0, 1.0);
    return behind - before;
}

static inline __attribute__((always_inline))
float sharpness(thread const float2& uv, texture2d<float> texture0, sampler texture0Smplr, constant Draw& _307, texture2d<float> depthMap, sampler depthMapSmplr)
{
    float2 param = uv;
    float2 _336 = renderUV(param);
    float param_1 = depthMap.sample(depthMapSmplr, _336, level(0.0)).x;
    float param_2 = _307.depthScale.x;
    float param_3 = _307.depthScale.y;
    float param_4 = viewDepth(param_1, param_2, param_3);
    float param_5 = _307.focus;
    float param_6 = _307.aperture;
    float blur = abs(confusion(param_4, param_5, param_6));
    float2 pixel = float2(1.0) / float2(int2(texture0.get_width(), texture0.get_height()));
    float2 param_7 = uv + float2(pixel.x, 0.0);
    float3 param_8 = lightAt(param_7, texture0, texture0Smplr);
    float2 param_9 = uv - float2(pixel.x, 0.0);
    float3 param_10 = lightAt(param_9, texture0, texture0Smplr);
    float3 across = display(param_8) - display(param_10);
    float2 param_11 = uv + float2(0.0, pixel.y);
    float3 param_12 = lightAt(param_11, texture0, texture0Smplr);
    float2 param_13 = uv - float2(0.0, pixel.y);
    float3 param_14 = lightAt(param_13, texture0, texture0Smplr);
    float3 along = display(param_12) - display(param_14);
    float edge = sqrt(dot(across, across) + dot(along, along));
    return smoothstep(0.119999997317790985107421875, 0.300000011920928955078125, edge) * (1.0 - smoothstep(0.60000002384185791015625, 1.0, blur));
}

static inline __attribute__((always_inline))
float beyondWhite(thread const float3& color)
{
    float top = fast::max(color.x, fast::max(color.y, color.z));
    float peak = -log(fast::max(1.0 - (top * top), 0.001000000047497451305389404296875));
    float share = fast::clamp((peak - 2.2000000476837158203125) / 2.7999999523162841796875, 0.0, 1.0);
    return share * share;
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Draw& _307 [[buffer(0)]], texture2d<float> texture0 [[texture(0)]], texture2d<float> depthMap [[texture(1)]], sampler texture0Smplr [[sampler(0)]], sampler depthMapSmplr [[sampler(1)]])
{
    rpc_main_out out = {};
    float2 size = float2(int2(texture0.get_width(), texture0.get_height())) * _307.frame;
    float2 place = (((in.fragTexCoord + _307.shift) - float2(0.5)) / _307.frame) * float2(size.x / size.y, 1.0);
    float reach = (dot(place, place) * 4.0) / (1.0 + ((size.x * size.x) / (size.y * size.y)));
    float2 param = in.fragTexCoord;
    float3 param_1 = (lightAt(param, texture0, texture0Smplr) * float3(_307.balance)) * (1.0 - ((_307.vignette * reach) * (1.5 - (0.5 * reach))));
    float3 color = display(param_1);
    if (_307.grain > 0.0)
    {
        float3 param_2 = color;
        float2 param_3 = place;
        float param_4 = luma(param_2);
        color = fast::clamp(color + float3(grainAt(param_3, param_4, _307)), float3(0.0), float3(1.0));
    }
    if (_307.peaking > 0.0)
    {
        float2 param_5 = in.fragTexCoord;
        color = mix(color, float3(1.0, 0.62000000476837158203125, 0.100000001490116119384765625), float3(_307.peaking * sharpness(param_5, texture0, texture0Smplr, _307, depthMap, depthMapSmplr)));
    }
    float _541;
    if (_307.glowing != 0u)
    {
        float3 param_6 = color;
        _541 = 1.0 - beyondWhite(param_6);
    }
    else
    {
        _541 = 1.0;
    }
    out.finalColor = float4(color, _541);
    return out;
}
