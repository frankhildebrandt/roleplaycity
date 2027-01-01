#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct Frame
{
    float4x4 viewProjection;
    float4x4 shadowMatrix[3];
    float4 cascade[3];
    packed_float3 origin;
    float time;
    packed_float3 eye;
    float fogDistance;
    packed_float3 sun;
    float cloudShade;
    float4 skySun;
    float4 weatherHere;
    float2 reflectionPlane;
    int contactCount;
    int pass;
    float4 skylight;
    float linearTarget;
    float emission;
    float polish;
    float haloFade;
    float4x4 previousView;
    float2 jitter;
    float previousTime;
    float tracking;
    float skinDepth;
    float mirrors;
    float penumbra;
    float windowGlow;
    float4 glass[2];
    float4 billowView[2];
    float4 storm;
    float relief;
    float baseThunder;
    int frontCount;
    float ripples;
    float4 baseWeather;
    float4 duskGlow;
    float4 afterglow;
    float4 front[24];
    float4 contact[64];
    float4 seaWeather;
    int seaFronts;
    float rainbow;
    float milky;
    float snow;
    float4 moon;
    float raindrops;
    float windowDay;
    float2 heat;
    float clothFolds;
    float neon;
    float4 trodden[2];
    float4 wakes;
};

struct Draw
{
    float2 depthScale;
};

struct rpc_main_out
{
    float4 finalColor [[color(0)]];
};

struct rpc_main_in
{
    float2 spot [[user(locn0)]];
    float3 ray [[user(locn1)]];
    float4 form [[user(locn2), flat]];
    float4 lie [[user(locn3), flat]];
    float away [[user(locn4)]];
    float2 middle [[user(locn5), flat]];
    float amount [[user(locn6), flat]];
    float falloff [[user(locn7), flat]];
};

static inline __attribute__((always_inline))
float viewDepth(thread const float& raw, thread const float& near, thread const float& shift)
{
    return near / (raw + shift);
}

static inline __attribute__((always_inline))
float groove(thread const float& phase, thread const float& span)
{
    float line = 1.0 - smoothstep(0.039999999105930328369140625, 0.12999999523162841796875, abs(fract(phase) - 0.5));
    return line * (1.0 - smoothstep(0.07999999821186065673828125, 0.37999999523162841796875, span));
}

static inline __attribute__((always_inline))
float treadContact(thread const float2& pixel, thread float4& form, thread float2& spot)
{
    if (form.z == 1.0)
    {
        return 1.0;
    }
    float2 size = float2(form.x, abs(form.y));
    float2 p = spot / size;
    float2 span = pixel / size;
    if (form.z == 2.0)
    {
        float param = 4.0 * p.y;
        float param_1 = 4.0 * span.y;
        float ribs = groove(param, param_1);
        float blocks = fast::max(1.0, floor((form.x / (0.01400000043213367462158203125 + (0.23999999463558197021484375 * size.y))) + 0.5));
        float param_2 = (blocks * (p.x + 0.5)) - (1.7999999523162841796875 * abs(p.y));
        float param_3 = (blocks * span.x) + (1.7999999523162841796875 * span.y);
        float cuts = groove(param_2, param_3);
        float shoulder = smoothstep(0.119999997317790985107421875, 0.37999999523162841796875, abs(p.y));
        return (1.0 - (0.300000011920928955078125 * ribs)) - ((((form.w == 2.0) ? 0.07999999821186065673828125 : 0.319999992847442626953125) * shoulder) * cuts);
    }
    float arch = 1.0 - smoothstep(0.0199999995529651641845703125, 0.1500000059604644775390625, abs(p.x + 0.119999997317790985107421875));
    float param_4 = (10.0 * p.x) + (((p.x < (-0.119999997317790985107421875)) ? (-1.0) : 1.0) * abs(p.y));
    float param_5 = (10.0 * span.x) + span.y;
    float chevron = groove(param_4, param_5);
    return (1.0 - (0.2800000011920928955078125 * chevron)) - ((0.4600000083446502685546875 * arch) * (1.0 - smoothstep(-0.1500000059604644775390625, 0.36000001430511474609375, p.y)));
}

static inline __attribute__((always_inline))
float disc(thread const float2& p, thread const float2& centre, thread const float2& size, thread float4& form)
{
    float2 whole = float2(form.x, abs(form.y));
    float2 q = p - (centre * whole);
    float2 r = size * whole;
    float k = length(q / r);
    return (k * (k - 1.0)) / fast::max(length(q / (r * r)), 0.001000000047497451305389404296875);
}

static inline __attribute__((always_inline))
float melt(thread const float& a, thread const float& b, thread const float& soft)
{
    float h = fast::clamp(0.5 + ((0.5 * (b - a)) / soft), 0.0, 1.0);
    return mix(b, a, h) - ((soft * h) * (1.0 - h));
}

static inline __attribute__((always_inline))
float outline(thread const float2& p, thread float4& form)
{
    if (form.z == 2.0)
    {
        return abs(p.y) - (0.5 * abs(form.y));
    }
    if (form.z == 0.0)
    {
        float2 param = p;
        float2 param_1 = float2(0.180000007152557373046875, -0.039999999105930328369140625);
        float2 param_2 = float2(0.319999992847442626953125, 0.5);
        float2 param_3 = p;
        float2 param_4 = float2(-0.319999992847442626953125, 0.0199999995529651641845703125);
        float2 param_5 = float2(0.180000007152557373046875, 0.37999999523162841796875);
        float param_6 = disc(param, param_1, param_2, form);
        float param_7 = disc(param_3, param_4, param_5, form);
        float param_8 = 0.0350000001490116119384765625;
        return melt(param_6, param_7, param_8);
    }
    float2 param_9 = p;
    float2 param_10 = float2(0.14000000059604644775390625, -0.0199999995529651641845703125);
    float2 param_11 = float2(0.17000000178813934326171875, 0.4600000083446502685546875);
    float2 param_12 = p;
    float2 param_13 = float2(-0.3499999940395355224609375, 0.0199999995529651641845703125);
    float2 param_14 = float2(0.1500000059604644775390625, 0.319999992847442626953125);
    float param_15 = disc(param_9, param_10, param_11, form);
    float param_16 = disc(param_12, param_13, param_14, form);
    float param_17 = 0.00999999977648258209228515625;
    float bare = melt(param_15, param_16, param_17);
    float2 param_18 = p;
    float2 param_19 = float2(-0.07999999821186065673828125, 0.20000000298023223876953125);
    float2 param_20 = float2(0.2800000011920928955078125, 0.1500000059604644775390625);
    float param_21 = bare;
    float param_22 = disc(param_18, param_19, param_20, form);
    float param_23 = 0.0199999995529651641845703125;
    bare = melt(param_21, param_22, param_23);
    float2 param_24 = p;
    float2 param_25 = float2(0.4099999964237213134765625, -0.300000011920928955078125);
    float2 param_26 = float2(0.085000000894069671630859375, 0.1500000059604644775390625);
    bare = fast::min(bare, disc(param_24, param_25, param_26, form));
    for (int i = 0; i < 4; i++)
    {
        float2 param_27 = p;
        float2 param_28 = float2(0.4199999868869781494140625 - (0.012500000186264514923095703125 * float(i * (i + 1))), (-0.070000000298023223876953125) + (0.14499999582767486572265625 * float(i)));
        float2 param_29 = float2(0.0500000007450580596923828125, 0.07999999821186065673828125);
        bare = fast::min(bare, disc(param_27, param_28, param_29, form));
    }
    return bare;
}

static inline __attribute__((always_inline))
float pressed(thread const float2& p, thread const float& chip, thread const float& pixel, thread float4& form)
{
    float2 param = p;
    float edge = outline(param, form) + chip;
    float inside = 1.0 - smoothstep((-0.01200000010430812835693359375) - pixel, 0.0030000000260770320892333984375 + pixel, edge);
    float rim = (edge - 0.00999999977648258209228515625) / 0.008000000379979610443115234375;
    return (inside * 0.85000002384185791015625) - ((0.300000011920928955078125 * exp2((-rim) * rim)) * (1.0 - inside));
}

static inline __attribute__((always_inline))
float3 dent(thread const float& cover, thread const float& chip, thread const float& pixel, thread const float& tread, thread float4& weather, constant Frame& _72, thread float4& form, thread float2& spot, thread float4& lie)
{
    float2 forward = lie.xy;
    float2 right = float2(-forward.y, forward.x) * sign(form.y);
    float2 toward = float2(dot(float2(_72.sun[0], _72.sun[2]), forward), dot(float2(_72.sun[0], _72.sun[2]), right));
    float low = length(toward);
    float reach = 0.006000000052154064178466796875;
    float2 aside = (toward / float2(fast::max(low, 0.001000000047497451305389404296875))) * reach;
    float deep = 0.01400000043213367462158203125 * (1.0 + (1.2999999523162841796875 * _72.snow));
    float2 param = spot + aside;
    float param_1 = chip;
    float param_2 = pixel;
    float2 param_3 = spot - aside;
    float param_4 = chip;
    float param_5 = pixel;
    float slope = ((pressed(param, param_1, param_2, form) - pressed(param_3, param_4, param_5, form)) * deep) / (2.0 * reach);
    float direct = (1.0 - (0.89999997615814208984375 * weather.x)) * smoothstep(0.0199999995529651641845703125, 0.1500000059604644775390625, _72.sun[1u]);
    float lit = fast::clamp((slope * low) / fast::max(_72.sun[1u], 0.25), -0.75, 0.60000002384185791015625) * direct;
    float3 hollow = mix(float3(0.300000011920928955078125), float3(0.4000000059604644775390625, 0.3499999940395355224609375, 0.2700000107288360595703125), float3(fast::min(4.0 * _72.snow, 1.0)));
    float2 param_6 = spot;
    float param_7 = chip;
    float param_8 = pixel;
    return float3(1.0) + ((float3(lit) - ((hollow * tread) * fast::max(pressed(param_6, param_7, param_8, form), 0.0))) * cover);
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _72 [[buffer(0)]], constant Draw& _662 [[buffer(1)]], texture2d<float> depthMap [[texture(0)]], texture2d<float> noiseMap [[texture(1)]], sampler depthMapSmplr [[sampler(0)]], sampler noiseMapSmplr [[sampler(1)]], float4 gl_FragCoord [[position]])
{
    rpc_main_out out = {};
    float4 weather = _72.weatherHere;
    float thunder = _72.storm.w;
    float2 span = fwidth(in.spot);
    float4 grain = noiseMap.sample(noiseMapSmplr, (fract(float2(_72.eye[0], _72.eye[2]) * 2.0) + (in.ray.xz * 2.0)));
    float param = depthMap.read(uint2(int2(gl_FragCoord.xy)), 0).x;
    float param_1 = _662.depthScale.x;
    float param_2 = _662.depthScale.y;
    float depth = viewDepth(param, param_1, param_2);
    float3 seen = in.ray * (depth / in.away);
    float above = (seen.y - in.lie.z) - (in.lie.w * dot(seen.xz - in.middle, in.lie.xy));
    float film = in.amount;
    if (in.falloff > 0.0)
    {
        film = fast::min(1.0, in.amount * exp((-in.spot.x) * in.falloff));
    }
    float cover = film * (1.0 - smoothstep(0.02199999988079071044921875, 0.04500000178813934326171875, abs(above) - (0.000600000028498470783233642578125 * depth)));
    if (cover < 0.0040000001899898052215576171875)
    {
        discard_fragment();
    }
    float _737;
    if (in.form.z == 2.0)
    {
        _737 = span.y;
    }
    else
    {
        _737 = fast::max(span.x, span.y);
    }
    float pixel = fast::clamp(0.5 * _737, 0.0005000000237487256526947021484375, 0.01200000010430812835693359375);
    float chip = (0.008000000379979610443115234375 * (grain.w - 0.5)) + (0.0040000001899898052215576171875 * (grain.y - 0.5));
    float2 param_3 = span;
    float tread = treadContact(param_3, in.form, in.spot);
    if (in.form.w == 0.0)
    {
        float param_4 = cover;
        float param_5 = chip;
        float param_6 = pixel;
        float param_7 = tread;
        out.finalColor = float4(dent(param_4, param_5, param_6, param_7, weather, _72, in.form, in.spot, in.lie), 1.0);
        return out;
    }
    float2 param_8 = in.spot;
    float edge = outline(param_8, in.form) + chip;
    float grit = dot(grain.xyw, float3(0.449999988079071044921875, 0.25, 0.300000011920928955078125));
    float3 tone;
    if (in.form.w == 1.0)
    {
        edge += ((fast::min(0.02999999932944774627685546875, 0.2599999904632568359375 * abs(in.form.y)) * (1.0 - film)) * (0.3499999940395355224609375 + grit));
        float grazing = 1.0 - (abs(in.ray.y - (in.lie.w * dot(in.ray.xz, in.lie.xy))) / fast::max(length(in.ray), 0.001000000047497451305389404296875));
        tone = mix(float3(0.37999999523162841796875, 0.4000000059604644775390625, 0.439999997615814208984375), float3(0.660000026226043701171875, 0.7200000286102294921875, 0.790000021457672119140625), float3(smoothstep(0.319999992847442626953125, 0.939999997615814208984375, grazing)));
        cover *= ((0.7799999713897705078125 + (0.2199999988079071044921875 * grain.w)) * smoothstep(0.2199999988079071044921875, 0.560000002384185791015625, grit + (0.20000000298023223876953125 * film)));
    }
    else
    {
        if (in.form.w == 3.0)
        {
            tone = float3(0.75, 0.589999973773956298828125, 0.449999988079071044921875);
            cover *= smoothstep(0.37000000476837158203125, 0.63999998569488525390625, mix(grit, grain.y, 0.5) + (0.20999999344348907470703125 * film));
        }
        else
        {
            tone = float3(0.4099999964237213134765625, 0.4000000059604644775390625, 0.4000000059604644775390625);
            cover *= (((0.699999988079071044921875 + (0.300000011920928955078125 * grain.y)) * smoothstep(0.2599999904632568359375, 0.569999992847442626953125, grit + (0.1500000059604644775390625 * in.amount))) * (1.0 - (0.550000011920928955078125 * weather.w)));
        }
    }
    float feather = (in.form.w == 2.0) ? 0.01600000075995922088623046875 : 0.0040000001899898052215576171875;
    cover *= ((1.0 - smoothstep((-feather) - pixel, pixel, edge)) * tread);
    out.finalColor = float4(mix(float3(1.0), tone, float3(cover)), 1.0);
    return out;
}
