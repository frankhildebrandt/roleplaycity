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
    float4 weather;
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
    float4 glass[2];
    float4 billowView[2];
    float4 storm;
    float relief;
    float4 contact[64];
};

struct Draw
{
    float2 corner;
    float size;
};

struct rpc_main_out
{
    float4 finalColor [[color(0)]];
};

static inline __attribute__((always_inline))
float3 domeRay(thread const float2& place)
{
    float2 way = (place * 2.0) - float2(1.0);
    float square = dot(way, way);
    float height = 1.0 - square;
    if (square >= 1.0)
    {
        return float3(0.0, -1.0, 0.0);
    }
    return float3(way * sqrt(2.0 - square), height).xzy;
}

static inline __attribute__((always_inline))
float3 sunColor(constant Frame& _106)
{
    float height = fast::max(_106.skySun.y, 0.0);
    float path = (1.0 / (height + (0.02500000037252902984619140625 * exp((-11.0) * height)))) - 1.0;
    float3 day = float3(3.0, 2.8599998950958251953125, 2.61999988555908203125) * exp(float3(0.039999999105930328369140625, 0.087999999523162841796875, 0.185000002384185791015625) * (-path));
    float3 key = (day * smoothstep(0.0, 0.07500000298023223876953125, _106.skySun.y)) + (float3(0.1500000059604644775390625, 0.22200000286102294921875, 0.3449999988079071044921875) * smoothstep(0.0199999995529651641845703125, 0.300000011920928955078125, -_106.skySun.y));
    return (key * (1.0 - (0.949999988079071044921875 * _106.weather.x))) * (1.0 - (0.75 * _106.weather.z));
}

static inline __attribute__((always_inline))
float daylight(constant Frame& _106)
{
    return smoothstep(-0.1500000059604644775390625, 0.20999999344348907470703125, _106.skySun.y);
}

static inline __attribute__((always_inline))
float dusk(constant Frame& _106)
{
    return (1.0 - smoothstep(0.0, (_106.skySun.y > 0.0) ? 0.4600000083446502685546875 : 0.17000000178813934326171875, abs(_106.skySun.y))) * (1.0 - _106.weather.x);
}

static inline __attribute__((always_inline))
float twilight(constant Frame& _106)
{
    return ((1.0 - smoothstep(-0.100000001490116119384765625, 0.100000001490116119384765625, _106.skySun.y)) * smoothstep(-0.37999999523162841796875, -0.07999999821186065673828125, _106.skySun.y)) * (1.0 - _106.weather.z);
}

static inline __attribute__((always_inline))
float gloom(constant Frame& _106)
{
    return 1.0 - (0.449999988079071044921875 * _106.storm.w);
}

static inline __attribute__((always_inline))
float3 flashLight(constant Frame& _106)
{
    return float3(0.4199999868869781494140625, 0.5, 0.7200000286102294921875) * _106.storm.z;
}

static inline __attribute__((always_inline))
float3 domeColor(constant Frame& _106)
{
    float day = daylight(_106);
    float3 clear = (mix(float3(0.0280000008642673492431640625, 0.0439999997615814208984375, 0.09399999678134918212890625), float3(0.449999988079071044921875, 0.5299999713897705078125, 0.660000026226043701171875), float3(day)) + (float3(0.104999996721744537353515625, 0.02999999932944774627685546875, 0.01200000010430812835693359375) * dusk(_106))) + (float3(0.0500000007450580596923828125, 0.092000000178813934326171875, 0.20499999821186065673828125) * twilight(_106));
    float3 cover = mix(float3(0.04500000178813934326171875, 0.056000001728534698486328125, 0.07999999821186065673828125), float3(0.7200000286102294921875, 0.7599999904632568359375, 0.819999992847442626953125), float3(day));
    return ((mix(clear, cover, float3(fast::max(_106.weather.x, 0.699999988079071044921875 * _106.weather.z))) * (1.0 - (0.2199999988079071044921875 * _106.weather.y))) * gloom(_106)) + flashLight(_106);
}

static inline __attribute__((always_inline))
float3 horizonColor(constant Frame& _106)
{
    float day = daylight(_106);
    float3 clear = (mix(float3(0.00650000013411045074462890625, 0.01200000010430812835693359375, 0.02899999916553497314453125), float3(0.579999983310699462890625, 0.920000016689300537109375, 1.2799999713897705078125), float3(day)) + ((float3(0.4199999868869781494140625, 0.100000001490116119384765625, -0.1599999964237213134765625) * dusk(_106)) * day)) + (float3(0.0949999988079071044921875, 0.13500000536441802978515625, 0.23499999940395355224609375) * twilight(_106));
    float3 cover = mix(float3(0.008000000379979610443115234375, 0.010999999940395355224609375, 0.0170000009238719940185546875), float3(0.569999992847442626953125, 0.62999999523162841796875, 0.680000007152557373046875), float3(day));
    return (mix(clear, cover, float3(fast::clamp((_106.weather.x * 0.85000002384185791015625) + (_106.weather.z * 0.5), 0.0, 1.0))) * (1.0 - (0.25 * _106.weather.y))) * gloom(_106);
}

static inline __attribute__((always_inline))
float3 zenithColor(constant Frame& _106)
{
    float3 clear = mix(float3(0.001599999959580600261688232421875, 0.00319999991916120052337646484375, 0.011500000022351741790771484375), float3(0.02999999932944774627685546875, 0.2150000035762786865234375, 0.7400000095367431640625), float3(daylight(_106))) + (float3(0.01200000010430812835693359375, 0.034000001847743988037109375, 0.119999997317790985107421875) * twilight(_106));
    return mix(clear, horizonColor(_106) * 0.89999997615814208984375, float3(fast::max(smoothstep(0.3499999940395355224609375, 1.0, _106.weather.x), 0.800000011920928955078125 * _106.weather.z)));
}

static inline __attribute__((always_inline))
void setDaylight(constant Frame& _106, thread float3& sunLight, thread float3& domeLight, thread float3& airLight, thread float3& zenithLight)
{
    sunLight = sunColor(_106);
    domeLight = domeColor(_106);
    airLight = horizonColor(_106);
    zenithLight = zenithColor(_106);
}

static inline __attribute__((always_inline))
float2 cloudDrift(thread const float2& from, thread const float& moment)
{
    return (from * 0.00120000005699694156646728515625) + (float2(0.01200000010430812835693359375, 0.0040000001899898052215576171875) * moment);
}

static inline __attribute__((always_inline))
float2 cloudsAlong(thread const float3& ray, thread const float2& from, constant Frame& _106)
{
    float2 param = from;
    float param_1 = _106.time;
    return (ray.xz * (1.5499999523162841796875 / (ray.y + 0.100000001490116119384765625))) + cloudDrift(param, param_1);
}

static inline __attribute__((always_inline))
float closedSky(constant Frame& _106)
{
    return smoothstep(0.550000011920928955078125, 1.0, _106.weather.x);
}

static inline __attribute__((always_inline))
float cloudEdge(constant Frame& _106)
{
    return mix(0.555000007152557373046875, 0.300000011920928955078125, _106.weather.x);
}

static inline __attribute__((always_inline))
float cloudBody(thread const float2& p, thread float2& drift, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float bank = noiseMap.sample(noiseMapSmplr, (p * 0.046999998390674591064453125), level(0.0)).x;
    drift = p + float2(0.550000011920928955078125 * (bank - 0.5));
    float heap = noiseMap.sample(noiseMapSmplr, ((drift * 0.1019999980926513671875) + float2(0.310000002384185791015625)), level(0.0)).x;
    float billow = abs((2.0 * noiseMap.sample(noiseMapSmplr, ((drift * 0.09399999678134918212890625) - float2(0.17000000178813934326171875)), level(0.0)).w) - 1.0);
    return ((0.5 * bank) + (0.3400000035762786865234375 * heap)) + (0.17000000178813934326171875 * billow);
}

static inline __attribute__((always_inline))
float heap(thread const float2& p, thread const float& height, thread float2& drift, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float& edge)
{
    float rise = height / 0.62000000476837158203125;
    float2 param = p;
    float2 param_1;
    float _637 = cloudBody(param, param_1, noiseMap, noiseMapSmplr);
    drift = param_1;
    return (((_637 + 0.0500000007450580596923828125) - edge) - (rise * (0.119999997317790985107421875 + (0.119999997317790985107421875 * rise)))) - (0.0599999986588954925537109375 * smoothstep(0.100000001490116119384765625, 0.0, rise));
}

static inline __attribute__((always_inline))
float puffs(thread const float2& p, thread const float& scale, thread const float& level0, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float& blur)
{
    float below = floor(level0);
    float way = smoothstep(0.0, 1.0, level0 - below);
    float smoothed = blur + log2(scale);
    float lower = noiseMap.sample(noiseMapSmplr, ((p * scale) + (float2(0.37000000476837158203125, 0.709999978542327880859375) * below)), level(smoothed)).w;
    float upper = noiseMap.sample(noiseMapSmplr, ((p * scale) + (float2(0.37000000476837158203125, 0.709999978542327880859375) * (below + 1.0))), level(smoothed)).w;
    return mix(lower, upper, way);
}

static inline __attribute__((always_inline))
float folds(thread const float2& p, thread const float& height, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float& blur)
{
    float2 param = p;
    float param_1 = 0.38999998569488525390625;
    float param_2 = height * 10.0;
    float2 param_3 = p + float2(0.4000000059604644775390625);
    float param_4 = 0.930000007152557373046875;
    float param_5 = height * 22.0;
    return (0.64999997615814208984375 * puffs(param, param_1, param_2, noiseMap, noiseMapSmplr, blur)) + (0.3499999940395355224609375 * puffs(param_3, param_4, param_5, noiseMap, noiseMapSmplr, blur));
}

static inline __attribute__((always_inline))
float matter(thread const float2& p, thread const float& height, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float& blur, thread float& edge)
{
    float2 param = p;
    float param_1 = height;
    float2 param_2;
    float _663 = heap(param, param_1, param_2, noiseMap, noiseMapSmplr, edge);
    float2 drift = param_2;
    float broad = _663;
    if (abs(broad - 0.02999999932944774627685546875) > 0.17000000178813934326171875)
    {
        return step(0.0, broad);
    }
    float2 param_3 = drift;
    float param_4 = height;
    return fast::clamp((broad + (0.20000000298023223876953125 * (folds(param_3, param_4, noiseMap, noiseMapSmplr, blur) - 0.5))) * 8.0, 0.0, 1.0);
}

static inline __attribute__((always_inline))
float crossed(thread const float2& p, thread const float& height, constant Frame& _106, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float& edge)
{
    float3 stride = float3(_106.sun) * (0.100000001490116119384765625 / fast::max(_106.sun[1u], 0.25));
    float sum = 0.0;
    float2 param_2;
    for (int i = 0; i < 2; i++)
    {
        float3 way = stride * (0.60000002384185791015625 + (1.7999999523162841796875 * float(i)));
        float level0 = height + way.y;
        float2 param = p + way.xz;
        float param_1 = level0;
        float _734 = heap(param, param_1, param_2, noiseMap, noiseMapSmplr, edge);
        float2 drift = param_2;
        sum += ((fast::clamp(_734 * 8.0, 0.0, 1.0) * step(level0, 0.62000000476837158203125)) * (1.2000000476837158203125 + (2.0 * float(i))));
    }
    return sum;
}

static inline __attribute__((always_inline))
float cloudAt(thread const float2& p, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float2 param = p;
    float2 param_1;
    float _477 = cloudBody(param, param_1, noiseMap, noiseMapSmplr);
    float2 drift = param_1;
    float body = _477;
    return body + (0.100000001490116119384765625 * noiseMap.sample(noiseMapSmplr, ((drift * 0.38999998569488525390625) + float2(0.62999999523162841796875))).w);
}

static inline __attribute__((always_inline))
float3 overcastLight(thread const float& density, constant Frame& _106, thread float3& airLight)
{
    return (airLight * (0.800000011920928955078125 + (1.0499999523162841796875 * (density - 0.449999988079071044921875)))) * (1.0 - (0.180000007152557373046875 * _106.weather.y));
}

fragment rpc_main_out rpc_main(constant Frame& _106 [[buffer(0)]], constant Draw& _762 [[buffer(1)]], texture2d<float> noiseMap [[texture(0)]], sampler noiseMapSmplr [[sampler(0)]], float4 gl_FragCoord [[position]])
{
    rpc_main_out out = {};
    float2 param = (gl_FragCoord.xy + _762.corner) / float2(_762.size);
    float3 ray = domeRay(param);
    float3 sunLight;
    float3 domeLight;
    float3 airLight;
    float3 zenithLight;
    float blur;
    float edge;
    float3 position;
    if (ray.y <= 0.0)
    {
        out.finalColor = float4(0.0);
        return out;
    }
    setDaylight(_106, sunLight, domeLight, airLight, zenithLight);
    float toward = dot(ray, float3(_106.sun));
    float glow = 0.550000011920928955078125 + (1.60000002384185791015625 * powr(fast::max(toward, 0.0), 8.0));
    float2 param_1 = float2(_106.eye[0], _106.eye[2]);
    float param_2 = _106.time;
    float2 above = cloudDrift(param_1, param_2);
    float3 param_3 = ray;
    float2 param_4 = float2(_106.eye[0], _106.eye[2]);
    float2 reach = cloudsAlong(param_3, param_4, _106) - above;
    float stride = 0.00968750007450580596923828125;
    float slant = fast::min(1.0 / (ray.y + 0.100000001490116119384765625), 4.0);
    float3 light = float3(0.0);
    float clear = 1.0;
    float closed = closedSky(_106);
    edge = cloudEdge(_106) - (0.119999997317790985107421875 * closed);
    blur = log2(((length(reach) * stride) / 1.5499999523162841796875) * float(int2(noiseMap.get_width(), noiseMap.get_height()).x));
    for (int i = 0; (i < 64) && (clear > 0.0199999995529651641845703125); i++)
    {
        float height = (float(i) + 0.5) * stride;
        float2 p = above + (reach * (1.0 + (height / 1.5499999523162841796875)));
        float2 param_5 = p;
        float param_6 = height;
        float density = matter(param_5, param_6, noiseMap, noiseMapSmplr, blur, edge);
        float absorbed = 1.0 - exp((((-density) * 14.0) * stride) * slant);
        if (absorbed <= 0.0)
        {
            continue;
        }
        float2 param_7 = p;
        float param_8 = height;
        float open = exp((-0.89999997615814208984375) * crossed(param_7, param_8, _106, noiseMap, noiseMapSmplr, edge));
        float3 direct = sunLight * (((0.7599999904632568359375 * open) * glow) + 0.039999999105930328369140625);
        float3 around = (domeLight * mix(0.36000001430511474609375, 1.0499999523162841796875, height / 0.62000000476837158203125)) + (airLight * 0.2199999988079071044921875);
        float3 lit = (direct + around) * mix(0.550000011920928955078125, 1.0, daylight(_106));
        float2 param_9 = p;
        float param_10 = ((2.2000000476837158203125 * cloudAt(param_9, noiseMap, noiseMapSmplr)) - 0.62000000476837158203125) + ((0.5 * height) / 0.62000000476837158203125);
        float3 grey = overcastLight(param_10, _106, airLight);
        light += (mix(lit, grey, float3(closed)) * (clear * absorbed));
        clear *= (1.0 - absorbed);
    }
    out.finalColor = float4(light, 1.0 - clear);
    return out;
}
