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
    float2 fragTexCoord [[user(locn0)]];
};

static inline __attribute__((always_inline))
float viewDepth(thread const float& raw, thread const float& near, thread const float& shift)
{
    return near / (raw + shift);
}

static inline __attribute__((always_inline))
float2 renderUV(thread float2& uv)
{
    uv.y = 1.0 - uv.y;
    return uv;
}

static inline __attribute__((always_inline))
float4 enlarged(texture2d<float> map, sampler mapSmplr, thread const int& channel, thread const float& depth, thread const float2& uv)
{
    int2 size = int2(map.get_width(), map.get_height());
    float2 param = uv;
    float2 _338 = renderUV(param);
    float2 place = (_338 * float2(size)) - float2(0.5);
    int2 base = int2(floor(place));
    float2 part = place - float2(base);
    float4 sum = float4(0.0);
    float weights = 0.0;
    for (int i = 0; i < 4; i++)
    {
        int2 corner = int2(i & 1, i >> 1);
        float4 texel = map.read(uint2(clamp(base + corner, int2(0), size - int2(1))), 0);
        float2 share = mix(float2(1.0) - part, part, float2(corner));
        float weight = ((share.x * share.y) + 0.001000000047497451305389404296875) / (0.0199999995529651641845703125 + (abs(texel[channel] - depth) / depth));
        sum += (texel * weight);
        weights += weight;
    }
    return sum / float4(weights);
}

static inline __attribute__((always_inline))
float3 throughAir(thread const float& height, constant Frame& _80)
{
    float path = (1.0 / (height + (0.02500000037252902984619140625 * exp((-11.0) * height)))) - 1.0;
    return float3(3.0, 2.8599998950958251953125, 2.61999988555908203125) * exp(float3(0.039999999105930328369140625, 0.087999999523162841796875, 0.185000002384185791015625) * ((-path) * (1.0 + (0.449999988079071044921875 * _80.duskGlow.w))));
}

static inline __attribute__((always_inline))
float nightfall(constant Frame& _80)
{
    return smoothstep(0.0199999995529651641845703125, 0.300000011920928955078125, -_80.skySun.y);
}

static inline __attribute__((always_inline))
float moonlight(constant Frame& _80)
{
    return nightfall(_80) * _80.moon.w;
}

static inline __attribute__((always_inline))
float3 sunColor(thread float4& weather, constant Frame& _80)
{
    float param = fast::max(_80.skySun.y, 0.0);
    float3 key = (throughAir(param, _80) * smoothstep(0.0, 0.07500000298023223876953125, _80.skySun.y)) + (float3(0.1500000059604644775390625, 0.22200000286102294921875, 0.3449999988079071044921875) * moonlight(_80));
    return (key * (1.0 - (0.949999988079071044921875 * weather.x))) * (1.0 - (0.75 * weather.z));
}

static inline __attribute__((always_inline))
float luma(thread const float3& color)
{
    return dot(color, float3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));
}

static inline __attribute__((always_inline))
float daylight(constant Frame& _80)
{
    return smoothstep(-0.1500000059604644775390625, 0.20999999344348907470703125, _80.skySun.y);
}

static inline __attribute__((always_inline))
float dusk(thread float4& weather, constant Frame& _80)
{
    return (1.0 - smoothstep(0.0, (_80.skySun.y > 0.0) ? 0.4600000083446502685546875 : 0.17000000178813934326171875, abs(_80.skySun.y))) * (1.0 - weather.x);
}

static inline __attribute__((always_inline))
float twilight(thread float4& weather, constant Frame& _80)
{
    return ((1.0 - smoothstep(-0.100000001490116119384765625, 0.100000001490116119384765625, _80.skySun.y)) * smoothstep(-0.37999999523162841796875, -0.07999999821186065673828125, _80.skySun.y)) * (1.0 - weather.z);
}

static inline __attribute__((always_inline))
float3 greyColor(constant Frame& _80)
{
    return mix(float3(0.008000000379979610443115234375, 0.010999999940395355224609375, 0.0170000009238719940185546875), float3(0.569999992847442626953125, 0.62999999523162841796875, 0.680000007152557373046875), float3(daylight(_80)));
}

static inline __attribute__((always_inline))
float gloom(thread float& thunder)
{
    return 1.0 - (0.449999988079071044921875 * thunder);
}

static inline __attribute__((always_inline))
float3 horizonColor(thread float4& weather, constant Frame& _80, thread float& thunder)
{
    float day = daylight(_80);
    float3 noon = mix(float3(0.579999983310699462890625, 0.920000016689300537109375, 1.2799999713897705078125), float3(0.959999978542327880859375, 1.0, 1.0299999713897705078125), float3(0.5 * _80.duskGlow.w));
    float3 clear = (mix(float3(0.00650000013411045074462890625, 0.01200000010430812835693359375, 0.02899999916553497314453125), noon, float3(day)) + ((((_80.duskGlow.xyz * 0.7599999904632568359375) - float3(0.0, 0.0199999995529651641845703125, 0.180000007152557373046875)) * dusk(weather, _80)) * day)) + (float3(0.0949999988079071044921875, 0.13500000536441802978515625, 0.23499999940395355224609375) * twilight(weather, _80));
    return (mix(clear, greyColor(_80), float3(fast::clamp((weather.x * 0.85000002384185791015625) + (weather.z * 0.5), 0.0, 1.0))) * (1.0 - (0.25 * weather.y))) * gloom(thunder);
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _80 [[buffer(0)]], constant Draw& _439 [[buffer(1)]], texture2d<float> rays [[texture(0)]], texture2d<float> depthMap [[texture(1)]], sampler raysSmplr [[sampler(0)]], sampler depthMapSmplr [[sampler(1)]], float4 gl_FragCoord [[position]])
{
    rpc_main_out out = {};
    float4 weather = _80.weatherHere;
    float thunder = _80.storm.w;
    float param = depthMap.read(uint2(int2(gl_FragCoord.xy)), 0).x;
    float param_1 = _439.depthScale.x;
    float param_2 = _439.depthScale.y;
    float depth = viewDepth(param, param_1, param_2);
    int param_3 = 3;
    float param_4 = depth;
    float2 param_5 = in.fragTexCoord;
    float4 air = enlarged(rays, raysSmplr, param_3, param_4, param_5);
    float3 light = sunColor(weather, _80) * (1.0 + (3.599999904632568359375 * weather.z));
    float3 param_6 = light;
    float3 param_7 = horizonColor(weather, _80, thunder);
    float3 param_8 = light;
    float share = fast::clamp(luma(param_6) / ((0.60000002384185791015625 * luma(param_7)) + luma(param_8)), 0.0, 1.0);
    out.finalColor = float4(light * air.x, (0.800000011920928955078125 * share) * air.y);
    return out;
}
