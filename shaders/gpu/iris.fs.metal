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
    float seconds;
};

struct rpc_main_out
{
    float4 finalColor [[color(0)]];
};

static inline __attribute__((always_inline))
float seen(texture2d<float> meter, sampler meterSmplr)
{
    int2 size = int2(meter.get_width(), meter.get_height());
    float sum = 0.0;
    float weights = 0.0;
    for (int y = 0; y < size.y; y++)
    {
        for (int x = 0; x < size.x; x++)
        {
            float2 place = (((float2(float(x), float(y)) + float2(0.5)) / float2(size)) * 2.0) - float2(1.0);
            float weight = exp((-1.60000002384185791015625) * dot(place, place));
            sum += (weight * meter.read(uint2(int2(x, y)), 0).x);
            weights += weight;
        }
    }
    return sum / weights;
}

static inline __attribute__((always_inline))
float daylight(constant Frame& _66)
{
    return smoothstep(-0.1500000059604644775390625, 0.20999999344348907470703125, _66.skySun.y);
}

static inline __attribute__((always_inline))
float dusk(thread float4& weather, constant Frame& _66)
{
    return (1.0 - smoothstep(0.0, (_66.skySun.y > 0.0) ? 0.4600000083446502685546875 : 0.17000000178813934326171875, abs(_66.skySun.y))) * (1.0 - weather.x);
}

static inline __attribute__((always_inline))
float twilight(thread float4& weather, constant Frame& _66)
{
    return ((1.0 - smoothstep(-0.100000001490116119384765625, 0.100000001490116119384765625, _66.skySun.y)) * smoothstep(-0.37999999523162841796875, -0.07999999821186065673828125, _66.skySun.y)) * (1.0 - weather.z);
}

static inline __attribute__((always_inline))
float late(thread float4& weather, constant Frame& _66)
{
    return (smoothstep(-0.20999999344348907470703125, -0.039999999105930328369140625, _66.skySun.y) * (1.0 - smoothstep(0.02999999932944774627685546875, 0.2599999904632568359375, _66.skySun.y))) * (1.0 - weather.x);
}

static inline __attribute__((always_inline))
float nightfall(constant Frame& _66)
{
    return smoothstep(0.0199999995529651641845703125, 0.300000011920928955078125, -_66.skySun.y);
}

static inline __attribute__((always_inline))
float moonlight(constant Frame& _66)
{
    return nightfall(_66) * _66.moon.w;
}

static inline __attribute__((always_inline))
float cold(constant Frame& _66)
{
    return fast::clamp(12.0 * _66.snow, 0.0, 1.0);
}

static inline __attribute__((always_inline))
float gloom(thread float& thunder)
{
    return 1.0 - (0.449999988079071044921875 * thunder);
}

static inline __attribute__((always_inline))
float3 flashLight(constant Frame& _66)
{
    return float3(0.4199999868869781494140625, 0.5, 0.7200000286102294921875) * _66.storm.z;
}

static inline __attribute__((always_inline))
float3 domeColor(thread float4& weather, constant Frame& _66, thread float& thunder)
{
    float day = daylight(_66);
    float3 clear = (((mix(float3(0.0280000008642673492431640625, 0.0439999997615814208984375, 0.09399999678134918212890625), float3(0.449999988079071044921875, 0.5299999713897705078125, 0.660000026226043701171875), float3(day)) + (((_66.duskGlow.xyz * 0.189999997615814208984375) + float3(0.0, 0.0, 0.006000000052154064178466796875)) * dusk(weather, _66))) + (float3(0.0500000007450580596923828125, 0.092000000178813934326171875, 0.20499999821186065673828125) * twilight(weather, _66))) + ((_66.afterglow.xyz * 0.20000000298023223876953125) * late(weather, _66))) + (float3(0.0500000007450580596923828125, 0.0719999969005584716796875, 0.11200000345706939697265625) * (nightfall(_66) - moonlight(_66)));
    float3 cover = mix(float3(0.04500000178813934326171875, 0.056000001728534698486328125, 0.07999999821186065673828125), float3(0.7200000286102294921875, 0.7599999904632568359375, 0.819999992847442626953125), float3(day));
    return ((mix(clear, cover, float3(fast::max(weather.x, 0.699999988079071044921875 * weather.z))) * (1.0 - ((0.2199999988079071044921875 * weather.y) * (1.0 - cold(_66))))) * gloom(thunder)) + flashLight(_66);
}

static inline __attribute__((always_inline))
float luma(thread const float3& color)
{
    return dot(color, float3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));
}

static inline __attribute__((always_inline))
float3 throughAir(thread const float& height, constant Frame& _66)
{
    float path = (1.0 / (height + (0.02500000037252902984619140625 * exp((-11.0) * height)))) - 1.0;
    return float3(3.0, 2.8599998950958251953125, 2.61999988555908203125) * exp(float3(0.039999999105930328369140625, 0.087999999523162841796875, 0.185000002384185791015625) * ((-path) * (1.0 + (0.449999988079071044921875 * _66.duskGlow.w))));
}

static inline __attribute__((always_inline))
float3 sunColor(thread float4& weather, constant Frame& _66)
{
    float param = fast::max(_66.skySun.y, 0.0);
    float3 key = (throughAir(param, _66) * smoothstep(0.0, 0.07500000298023223876953125, _66.skySun.y)) + (float3(0.1500000059604644775390625, 0.22200000286102294921875, 0.3449999988079071044921875) * moonlight(_66));
    return (key * (1.0 - (0.949999988079071044921875 * weather.x))) * (1.0 - (0.75 * weather.z));
}

static inline __attribute__((always_inline))
float outdoors(thread float4& weather, constant Frame& _66, thread float& thunder)
{
    float3 param = domeColor(weather, _66, thunder);
    float3 param_1 = sunColor(weather, _66);
    return log2(((0.17000000178813934326171875 * luma(param)) + (0.0900000035762786865234375 * luma(param_1))) + (0.0350000001490116119384765625 * _66.skySun.w));
}

fragment rpc_main_out rpc_main(constant Frame& _66 [[buffer(0)]], constant Draw& _442 [[buffer(1)]], texture2d<float> meter [[texture(0)]], texture2d<float> before [[texture(1)]], sampler meterSmplr [[sampler(0)]], sampler beforeSmplr [[sampler(1)]])
{
    rpc_main_out out = {};
    float4 weather = _66.weatherHere;
    float thunder = _66.storm.w;
    float now = seen(meter, meterSmplr);
    if (_442.seconds >= 0.0)
    {
        float known = before.read(uint2(int2(0)), 0).x;
        now = mix(known, now, 1.0 - exp((-_442.seconds) * ((now > known) ? 1.39999997615814208984375 : 0.75)));
    }
    float _474;
    if (_66.fogDistance < 0.0)
    {
        _474 = 0.0;
    }
    else
    {
        _474 = 0.20000000298023223876953125 * daylight(_66);
    }
    float most = _474;
    float shift = fast::clamp(0.3499999940395355224609375 * (outdoors(weather, _66, thunder) - now), -0.2800000011920928955078125, most);
    out.finalColor = float4(now, exp2(shift), 0.0, 1.0);
    return out;
}
