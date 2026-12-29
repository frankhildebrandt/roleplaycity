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

struct Draw
{
    float2 shift;
    float patience;
    uint fresh;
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
float3 toTones(thread const float3& c)
{
    return float3(((0.25 * c.x) + (0.5 * c.y)) + (0.25 * c.z), (0.5 * c.x) - (0.5 * c.z), ((0.5 * c.y) - (0.25 * c.x)) - (0.25 * c.z));
}

static inline __attribute__((always_inline))
float3 fromTones(thread const float3& c)
{
    return float3((c.x + c.y) - c.z, c.x + c.z, (c.x - c.y) - c.z);
}

static inline __attribute__((always_inline))
float4 remembered(thread const float2& uv, texture2d<float> history, sampler historySmplr)
{
    float2 size = float2(int2(history.get_width(), history.get_height()));
    float2 param = uv;
    float2 _113 = renderUV(param);
    float2 at = _113 * size;
    float2 center = floor(at - float2(0.5)) + float2(0.5);
    float2 f = at - center;
    float2 w0 = f * (float2(-0.5) + (f * (float2(1.0) - (f * 0.5))));
    float2 w1 = float2(1.0) + ((f * f) * (float2(-2.5) + (f * 1.5)));
    float2 w2 = f * (float2(0.5) + (f * (float2(2.0) - (f * 1.5))));
    float2 w3 = (f * f) * (float2(-0.5) + (f * 0.5));
    float2 middle = w1 + w2;
    float2 low = (center - float2(1.0)) / size;
    float2 high = (center + float2(2.0)) / size;
    float2 inner = (center + (w2 / middle)) / size;
    float4 sum = (history.sample(historySmplr, inner, level(0.0)) * middle.x) * middle.y;
    sum += ((history.sample(historySmplr, float2(inner.x, low.y), level(0.0)) * middle.x) * w0.y);
    sum += ((history.sample(historySmplr, float2(low.x, inner.y), level(0.0)) * w0.x) * middle.y);
    sum += ((history.sample(historySmplr, float2(high.x, inner.y), level(0.0)) * w3.x) * middle.y);
    sum += ((history.sample(historySmplr, float2(inner.x, high.y), level(0.0)) * middle.x) * w3.y);
    return fast::max(sum / float4(((middle.x * middle.y) + (middle.x * (w0.y + w3.y))) + (middle.y * (w0.x + w3.x))), float4(0.0));
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Draw& _326 [[buffer(0)]], texture2d<float> picture [[texture(0)]], texture2d<float> history [[texture(1)]], texture2d<float> motionMap [[texture(2)]], texture2d<float> depthMap [[texture(3)]], sampler pictureSmplr [[sampler(0)]], sampler historySmplr [[sampler(1)]], sampler motionMapSmplr [[sampler(2)]], sampler depthMapSmplr [[sampler(3)]])
{
    rpc_main_out out = {};
    int2 last = int2(picture.get_width(), picture.get_height()) - int2(1);
    float2 size = float2(last + int2(1));
    float2 wide = float2(int2(history.get_width(), history.get_height())) / size;
    float2 param = in.fragTexCoord + _326.shift;
    float2 _332 = renderUV(param);
    float2 at = _332 * size;
    int2 base = int2(floor(at));
    int2 front = base;
    float3 sum = float3(0.0);
    float3 mean = float3(0.0);
    float3 square = float3(0.0);
    float3 low = float3(1000.0);
    float3 high = float3(-1000.0);
    float weights = 0.0;
    float nearest = -1.0;
    float certain = 0.0;
    for (int i = 0; i < 9; i++)
    {
        int2 texel = (base + int2(spvSMod(i, 3), i / 3)) - int2(1);
        int2 inside = clamp(texel, int2(0), last);
        float3 param_1 = picture.read(uint2(inside), 0).xyz;
        float3 tones = toTones(param_1);
        float2 away = ((float2(texel) + float2(0.5)) - at) * wide;
        float weight = exp((-2.2999999523162841796875) * dot(away, away));
        sum += (tones * weight);
        weights += weight;
        certain = fast::max(certain, weight);
        mean += (tones / float3(9.0));
        square += ((tones * tones) / float3(9.0));
        low = fast::min(low, tones);
        high = fast::max(high, tones);
        float depth = depthMap.read(uint2(inside), 0).x;
        if (depth > nearest)
        {
            nearest = depth;
            front = inside;
        }
    }
    float3 now = sum / float3(weights);
    float2 motion = motionMap.read(uint2(front), 0).xy;
    bool lasting = fast::max(motion.x, motionMap.read(uint2(clamp(base, int2(0), last)), 0).x) < 2.0;
    float2 from = in.fragTexCoord - select(float2(0.0), motion, bool2(lasting));
    bool _490 = _326.fresh != 0u;
    bool _501;
    if (!_490)
    {
        _501 = any(abs(from - float2(0.5)) > float2(0.5));
    }
    else
    {
        _501 = _490;
    }
    if (_501)
    {
        float3 param_2 = now;
        out.finalColor = float4(fromTones(param_2), 1.0);
        return out;
    }
    float2 param_3 = from;
    float4 old = remembered(param_3, history, historySmplr);
    float travel = fast::min(length(motion * size), 1.0);
    float _526;
    if (lasting)
    {
        _526 = mix(_326.patience, 3.0, travel);
    }
    else
    {
        _526 = 1.0;
    }
    float limit = _526;
    float3 param_4 = old.xyz;
    float3 before = toTones(param_4);
    float3 spread = (sqrt(fast::max(square - (mean * mean), float3(0.0))) * 1.25) + float3(0.00200000009499490261077880859375);
    float3 lower = fast::max(low, mean - spread);
    float3 upper = fast::min(high, mean + spread);
    float3 middle = (lower + upper) * 0.5;
    float3 beyond = abs(before - middle) / fast::max((upper - lower) * 0.5, float3(0.0005000000237487256526947021484375));
    float3 inside_1 = middle + ((before - middle) / float3(fast::max(1.0, fast::max(beyond.x, fast::max(beyond.y, beyond.z)))));
    float young = 1.0 - smoothstep(4.0, 6.0, old.w);
    before = mix(before, inside_1, float3(fast::max(0.3499999940395355224609375, fast::max(travel, young))));
    float frames = fast::min(old.w, limit);
    float share = fast::max(certain, 0.0500000007450580596923828125) / (frames + fast::max(certain, 0.0500000007450580596923828125));
    float3 param_5 = mix(before, now, float3(share));
    out.finalColor = float4(fromTones(param_5), frames + certain);
    return out;
}
