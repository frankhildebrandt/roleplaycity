#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct Draw
{
    float2 depthScale;
    float focus;
    uint tracked;
    float reach;
    float aperture;
    float coarse;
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
float3 display(thread const float3& light)
{
    float3 x = light * 1.08000004291534423828125;
    float peak = fast::max(fast::max(x.x, x.y), fast::max(x.z, 9.9999997473787516355514526367188e-05));
    return sqrt(mix(x * ((1.0 - exp(-peak)) / peak), float3(1.0) - exp(-x), float3(0.4000000059604644775390625)));
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Draw& _233 [[buffer(0)]], texture2d<float> picture [[texture(0)]], texture2d<float> depthMap [[texture(1)]], texture2d<float> subjectMap [[texture(2)]], texture2d<float> farLayer [[texture(3)]], texture2d<float> nearLayer [[texture(4)]], sampler pictureSmplr [[sampler(0)]], sampler depthMapSmplr [[sampler(1)]], sampler subjectMapSmplr [[sampler(2)]], sampler farLayerSmplr [[sampler(3)]], sampler nearLayerSmplr [[sampler(4)]])
{
    rpc_main_out out = {};
    float2 param = in.fragTexCoord;
    float2 _212 = renderUV(param);
    float2 uv = _212;
    float4 sharp = picture.sample(pictureSmplr, uv, level(0.0));
    float4 mask = subjectMap.sample(subjectMapSmplr, uv, level(0.0));
    out.finalColor = sharp;
    bool _238 = _233.aperture == 0.0;
    bool _255;
    if (_238)
    {
        float _245;
        if (_233.tracked != 0u)
        {
            _245 = mask.z;
        }
        else
        {
            _245 = mask.x;
        }
        _255 = _245 > 0.5;
    }
    else
    {
        _255 = _238;
    }
    if (_255)
    {
        return out;
    }
    float param_1 = depthMap.sample(depthMapSmplr, uv, level(0.0)).x;
    float param_2 = _233.depthScale.x;
    float param_3 = _233.depthScale.y;
    float depth = viewDepth(param_1, param_2, param_3);
    float param_4 = depth;
    float param_5 = _233.focus;
    float param_6 = _233.aperture;
    float radius = _233.reach * abs(confusion(param_4, param_5, param_6));
    float4 behind = farLayer.sample(farLayerSmplr, uv, level(0.0));
    float4 front = nearLayer.sample(nearLayerSmplr, uv, level(0.0));
    float share = smoothstep(0.3499999940395355224609375 * _233.coarse, 2.0 * _233.coarse, radius) * fast::min(4.0 * behind.w, 1.0);
    bool _318 = share == 0.0;
    bool _324;
    if (_318)
    {
        _324 = front.w == 0.0;
    }
    else
    {
        _324 = _318;
    }
    if (_324)
    {
        return out;
    }
    float3 param_7 = sharp.xyz;
    float3 light = mix(undisplay(param_7), behind.xyz / float3(fast::max(behind.w, 0.001000000047497451305389404296875)), float3(share));
    float3 param_8 = (light * (1.0 - front.w)) + front.xyz;
    float3 _353 = display(param_8);
    out.finalColor.x = _353.x;
    out.finalColor.y = _353.y;
    out.finalColor.z = _353.z;
    return out;
}
