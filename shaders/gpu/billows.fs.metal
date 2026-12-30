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
    float4 trodden[2];
    float4 wakes;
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
float2 cloudDrift(thread const float2& from, thread const float& moment)
{
    return (from * 0.00120000005699694156646728515625) + (float2(0.01200000010430812835693359375, 0.0040000001899898052215576171875) * moment);
}

static inline __attribute__((always_inline))
float2 cloudsAlong(thread const float3& ray, thread const float2& from, constant Frame& _159)
{
    float2 param = from;
    float param_1 = _159.time;
    return (ray.xz * (1.5499999523162841796875 / (ray.y + 0.100000001490116119384765625))) + cloudDrift(param, param_1);
}

static inline __attribute__((always_inline))
float2 cloudsAbove(thread const float3& ray, thread const float2& from, constant Frame& _159, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float3 param = ray;
    float2 param_1 = from;
    float2 p = cloudsAlong(param, param_1, _159);
    float2 frayed = ((noiseMap.sample(noiseMapSmplr, (p * 0.070000000298023223876953125), level(3.0)).xw - float2(0.5)) * 1500.0) + ((noiseMap.sample(noiseMapSmplr, (p * 0.189999997615814208984375), level(3.0)).wx - float2(0.5)) * 900.0);
    return (from + (ray.xz * (1290.0 / (ray.y + 0.100000001490116119384765625)))) + frayed;
}

static inline __attribute__((always_inline))
float4 withinFront(thread const float& _distance)
{
    float4 t = fast::clamp((float4(1.60000002384185791015625, 1.0, 1.2000000476837158203125, 0.800000011920928955078125) - float4(_distance)) / float4(0.699999988079071044921875, 0.4000000059604644775390625, 0.800000011920928955078125, 0.4000000059604644775390625), float4(0.0), float4(1.0));
    return (t * t) * (float4(3.0) - (t * 2.0));
}

static inline __attribute__((always_inline))
float ease(thread float& t)
{
    t = fast::clamp(t, 0.0, 1.0);
    return (t * t) * (3.0 - (2.0 * t));
}

static inline __attribute__((always_inline))
float frontMoisture(thread const float4& spot, thread const float4& way, thread const float2& from, thread const float& _distance)
{
    float speed = length(way.xy);
    float ahead = dot(from, way.xy) / speed;
    float aside2 = fast::max((_distance * _distance) - (ahead * ahead), 0.0);
    float chord2 = fast::max(((0.36000001430511474609375 * spot.z) * spot.z) - aside2, 0.0);
    float lag = fast::max((-ahead) - sqrt(chord2), 0.0) / speed;
    float _254;
    if (lag > 0.0)
    {
        _254 = sqrt(aside2 + chord2);
    }
    else
    {
        _254 = _distance;
    }
    float nearest = _254;
    float param = (spot.w - lag) / 90.0;
    float _273 = ease(param);
    float param_1 = nearest / spot.z;
    return ((way.w * _273) * fast::max(1.0 - ((lag + way.z) / 240.0), 0.0)) * withinFront(param_1).y;
}

static inline __attribute__((always_inline))
void crossCells(thread const int& count, thread const float2& place, thread float4& air, thread float& storms, constant Frame& _159)
{
    for (int i = 0; i < count; i++)
    {
        float4 spot = _159.front[3 * i];
        float4 way = _159.front[(3 * i) + 1];
        float2 from = place - spot.xy;
        float _distance = length(from);
        if (_distance > ((1.60000002384185791015625 * spot.z) + (240.0 * length(way.xy))))
        {
            continue;
        }
        float param = _distance / spot.z;
        float4 share = _159.front[(3 * i) + 2] * withinFront(param);
        float4 param_1 = spot;
        float4 param_2 = way;
        float2 param_3 = from;
        float param_4 = _distance;
        air = fast::max(air, float4(share.xyz, frontMoisture(param_1, param_2, param_3, param_4)));
        storms = fast::max(storms, share.w);
    }
}

static inline __attribute__((always_inline))
void visitWeather(thread const float2& place, thread float4& weather, constant Frame& _159, thread float& thunder)
{
    if (_159.frontCount == 0)
    {
        return;
    }
    weather = _159.baseWeather;
    thunder = _159.baseThunder;
    int param = _159.frontCount;
    float2 param_1 = place;
    float4 param_2 = weather;
    float param_3 = thunder;
    crossCells(param, param_1, param_2, param_3, _159);
    weather = param_2;
    thunder = param_3;
}

static inline __attribute__((always_inline))
float3 throughAir(thread const float& height, constant Frame& _159)
{
    float path = (1.0 / (height + (0.02500000037252902984619140625 * exp((-11.0) * height)))) - 1.0;
    return float3(3.0, 2.8599998950958251953125, 2.61999988555908203125) * exp(float3(0.039999999105930328369140625, 0.087999999523162841796875, 0.185000002384185791015625) * ((-path) * (1.0 + (0.449999988079071044921875 * _159.duskGlow.w))));
}

static inline __attribute__((always_inline))
float nightfall(constant Frame& _159)
{
    return smoothstep(0.0199999995529651641845703125, 0.300000011920928955078125, -_159.skySun.y);
}

static inline __attribute__((always_inline))
float moonlight(constant Frame& _159)
{
    return nightfall(_159) * _159.moon.w;
}

static inline __attribute__((always_inline))
float3 sunColor(thread float4& weather, constant Frame& _159)
{
    float param = fast::max(_159.skySun.y, 0.0);
    float3 key = (throughAir(param, _159) * smoothstep(0.0, 0.07500000298023223876953125, _159.skySun.y)) + (float3(0.1500000059604644775390625, 0.22200000286102294921875, 0.3449999988079071044921875) * moonlight(_159));
    return (key * (1.0 - (0.949999988079071044921875 * weather.x))) * (1.0 - (0.75 * weather.z));
}

static inline __attribute__((always_inline))
float daylight(constant Frame& _159)
{
    return smoothstep(-0.1500000059604644775390625, 0.20999999344348907470703125, _159.skySun.y);
}

static inline __attribute__((always_inline))
float dusk(thread float4& weather, constant Frame& _159)
{
    return (1.0 - smoothstep(0.0, (_159.skySun.y > 0.0) ? 0.4600000083446502685546875 : 0.17000000178813934326171875, abs(_159.skySun.y))) * (1.0 - weather.x);
}

static inline __attribute__((always_inline))
float twilight(thread float4& weather, constant Frame& _159)
{
    return ((1.0 - smoothstep(-0.100000001490116119384765625, 0.100000001490116119384765625, _159.skySun.y)) * smoothstep(-0.37999999523162841796875, -0.07999999821186065673828125, _159.skySun.y)) * (1.0 - weather.z);
}

static inline __attribute__((always_inline))
float late(thread float4& weather, constant Frame& _159)
{
    return (smoothstep(-0.20999999344348907470703125, -0.039999999105930328369140625, _159.skySun.y) * (1.0 - smoothstep(0.02999999932944774627685546875, 0.2599999904632568359375, _159.skySun.y))) * (1.0 - weather.x);
}

static inline __attribute__((always_inline))
float cold(constant Frame& _159)
{
    return fast::clamp(12.0 * _159.snow, 0.0, 1.0);
}

static inline __attribute__((always_inline))
float gloom(thread float& thunder)
{
    return 1.0 - (0.449999988079071044921875 * thunder);
}

static inline __attribute__((always_inline))
float3 flashLight(constant Frame& _159)
{
    return float3(0.4199999868869781494140625, 0.5, 0.7200000286102294921875) * _159.storm.z;
}

static inline __attribute__((always_inline))
float3 domeColor(thread float4& weather, constant Frame& _159, thread float& thunder)
{
    float day = daylight(_159);
    float3 clear = (((mix(float3(0.0280000008642673492431640625, 0.0439999997615814208984375, 0.09399999678134918212890625), float3(0.449999988079071044921875, 0.5299999713897705078125, 0.660000026226043701171875), float3(day)) + (((_159.duskGlow.xyz * 0.189999997615814208984375) + float3(0.0, 0.0, 0.006000000052154064178466796875)) * dusk(weather, _159))) + (float3(0.0500000007450580596923828125, 0.092000000178813934326171875, 0.20499999821186065673828125) * twilight(weather, _159))) + ((_159.afterglow.xyz * 0.20000000298023223876953125) * late(weather, _159))) + (float3(0.0500000007450580596923828125, 0.0719999969005584716796875, 0.11200000345706939697265625) * (nightfall(_159) - moonlight(_159)));
    float3 cover = mix(float3(0.04500000178813934326171875, 0.056000001728534698486328125, 0.07999999821186065673828125), float3(0.7200000286102294921875, 0.7599999904632568359375, 0.819999992847442626953125), float3(day));
    return ((mix(clear, cover, float3(fast::max(weather.x, 0.699999988079071044921875 * weather.z))) * (1.0 - ((0.2199999988079071044921875 * weather.y) * (1.0 - cold(_159))))) * gloom(thunder)) + flashLight(_159);
}

static inline __attribute__((always_inline))
float3 greyColor(constant Frame& _159)
{
    return mix(float3(0.008000000379979610443115234375, 0.010999999940395355224609375, 0.0170000009238719940185546875), float3(0.569999992847442626953125, 0.62999999523162841796875, 0.680000007152557373046875), float3(daylight(_159)));
}

static inline __attribute__((always_inline))
float3 horizonColor(thread float4& weather, constant Frame& _159, thread float& thunder)
{
    float day = daylight(_159);
    float3 noon = mix(float3(0.579999983310699462890625, 0.920000016689300537109375, 1.2799999713897705078125), float3(0.959999978542327880859375, 1.0, 1.0299999713897705078125), float3(0.5 * _159.duskGlow.w));
    float3 clear = (mix(float3(0.00650000013411045074462890625, 0.01200000010430812835693359375, 0.02899999916553497314453125), noon, float3(day)) + ((((_159.duskGlow.xyz * 0.7599999904632568359375) - float3(0.0, 0.0199999995529651641845703125, 0.180000007152557373046875)) * dusk(weather, _159)) * day)) + (float3(0.0949999988079071044921875, 0.13500000536441802978515625, 0.23499999940395355224609375) * twilight(weather, _159));
    return (mix(clear, greyColor(_159), float3(fast::clamp((weather.x * 0.85000002384185791015625) + (weather.z * 0.5), 0.0, 1.0))) * (1.0 - (0.25 * weather.y))) * gloom(thunder);
}

static inline __attribute__((always_inline))
float3 zenithColor(thread float4& weather, constant Frame& _159, thread float& thunder)
{
    float3 noon = mix(float3(0.02999999932944774627685546875, 0.2150000035762786865234375, 0.7400000095367431640625), float3(0.119999997317790985107421875, 0.3300000131130218505859375, 0.75), float3(0.60000002384185791015625 * _159.duskGlow.w));
    float3 clear = mix(float3(0.001599999959580600261688232421875, 0.00319999991916120052337646484375, 0.011500000022351741790771484375), fast::max(noon, float3(0.0)), float3(daylight(_159))) + (float3(0.01200000010430812835693359375, 0.034000001847743988037109375, 0.119999997317790985107421875) * twilight(weather, _159));
    return mix(clear, horizonColor(weather, _159, thunder) * 0.89999997615814208984375, float3(fast::max(smoothstep(0.3499999940395355224609375, 1.0, weather.x), 0.800000011920928955078125 * weather.z)));
}

static inline __attribute__((always_inline))
void setDaylight(thread float4& weather, constant Frame& _159, thread float& thunder, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, thread float3& emberLight)
{
    sunLight = sunColor(weather, _159);
    domeLight = domeColor(weather, _159, thunder);
    zenithLight = zenithColor(weather, _159, thunder);
    float3 _784 = horizonColor(weather, _159, thunder);
    airLight = _784;
    coverLight = _784;
    lateLight = _159.afterglow.xyz * late(weather, _159);
    emberLight = _159.duskGlow.xyz * late(weather, _159);
    if (_159.frontCount == 0)
    {
        return;
    }
    float4 local = weather;
    float loud = thunder;
    weather = _159.baseWeather;
    thunder = _159.baseThunder;
    airLight = horizonColor(weather, _159, thunder);
    lateLight = _159.afterglow.xyz * late(weather, _159);
    emberLight = _159.duskGlow.xyz * late(weather, _159);
    weather = local;
    thunder = loud;
}

static inline __attribute__((always_inline))
void setDaylight(thread const float2& place, thread float4& weather, constant Frame& _159, thread float& thunder, thread float3& sunLight, thread float3& domeLight, thread float3& zenithLight, thread float3& coverLight, thread float3& airLight, thread float3& lateLight, thread float3& emberLight)
{
    float2 param = place;
    visitWeather(param, weather, _159, thunder);
    setDaylight(weather, _159, thunder, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight);
}

static inline __attribute__((always_inline))
float closedSky(thread float4& weather)
{
    return smoothstep(0.550000011920928955078125, 1.0, weather.x);
}

static inline __attribute__((always_inline))
float cloudEdge(thread float4& weather)
{
    return mix(0.555000007152557373046875, 0.300000011920928955078125, weather.x);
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
    float _1118 = cloudBody(param, param_1, noiseMap, noiseMapSmplr);
    drift = param_1;
    return (((_1118 + 0.0500000007450580596923828125) - edge) - (rise * (0.119999997317790985107421875 + (0.119999997317790985107421875 * rise)))) - (0.0599999986588954925537109375 * smoothstep(0.100000001490116119384765625, 0.0, rise));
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
    float _1144 = heap(param, param_1, param_2, noiseMap, noiseMapSmplr, edge);
    float2 drift = param_2;
    float broad = _1144;
    if (abs(broad - 0.02999999932944774627685546875) > 0.17000000178813934326171875)
    {
        return step(0.0, broad);
    }
    float2 param_3 = drift;
    float param_4 = height;
    return fast::clamp((broad + (0.20000000298023223876953125 * (folds(param_3, param_4, noiseMap, noiseMapSmplr, blur) - 0.5))) * 8.0, 0.0, 1.0);
}

static inline __attribute__((always_inline))
float crossed(thread const float2& p, thread const float& height, constant Frame& _159, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float& edge)
{
    float3 stride = float3(_159.sun) * (0.100000001490116119384765625 / fast::max(_159.sun[1u], 0.25));
    float sum = 0.0;
    float2 param_2;
    for (int i = 0; i < 2; i++)
    {
        float3 way = stride * (0.60000002384185791015625 + (1.7999999523162841796875 * float(i)));
        float level0 = height + way.y;
        float2 param = p + way.xz;
        float param_1 = level0;
        float _1210 = heap(param, param_1, param_2, noiseMap, noiseMapSmplr, edge);
        float2 drift = param_2;
        sum += ((fast::clamp(_1210 * 8.0, 0.0, 1.0) * step(level0, 0.62000000476837158203125)) * (1.2000000476837158203125 + (2.0 * float(i))));
    }
    return sum;
}

static inline __attribute__((always_inline))
float3 cloudDome(constant Frame& _159, thread float3& domeLight)
{
    return domeLight * (1.0 - (0.660000026226043701171875 * (nightfall(_159) - moonlight(_159))));
}

static inline __attribute__((always_inline))
float cloudAt(thread const float2& p, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float2 param = p;
    float2 param_1;
    float _919 = cloudBody(param, param_1, noiseMap, noiseMapSmplr);
    float2 drift = param_1;
    float body = _919;
    return body + (0.100000001490116119384765625 * noiseMap.sample(noiseMapSmplr, ((drift * 0.38999998569488525390625) + float2(0.62999999523162841796875))).w);
}

static inline __attribute__((always_inline))
float3 overcastLight(thread const float& density, thread float4& weather, constant Frame& _159, thread float3& coverLight)
{
    return (coverLight * (0.800000011920928955078125 + (1.0499999523162841796875 * (density - 0.449999988079071044921875)))) * ((1.0 - (0.180000007152557373046875 * weather.y)) - (0.3400000035762786865234375 * fast::max(weather.y - _159.weatherHere.y, 0.0)));
}

fragment rpc_main_out rpc_main(constant Frame& _159 [[buffer(0)]], constant Draw& _1236 [[buffer(1)]], texture2d<float> noiseMap [[texture(0)]], sampler noiseMapSmplr [[sampler(0)]], float4 gl_FragCoord [[position]])
{
    rpc_main_out out = {};
    float4 weather = _159.weatherHere;
    float thunder = _159.storm.w;
    float2 param = (gl_FragCoord.xy + _1236.corner) / float2(_1236.size);
    float3 ray = domeRay(param);
    float3 sunLight;
    float3 domeLight;
    float3 zenithLight;
    float3 coverLight;
    float3 airLight;
    float3 lateLight;
    float3 emberLight;
    float blur;
    float edge;
    float3 position;
    if (ray.y <= 0.0)
    {
        out.finalColor = float4(0.0);
        return out;
    }
    float3 param_1 = ray;
    float2 param_2 = float2(_159.eye[0], _159.eye[2]);
    float2 param_3 = cloudsAbove(param_1, param_2, _159, noiseMap, noiseMapSmplr);
    setDaylight(param_3, weather, _159, thunder, sunLight, domeLight, zenithLight, coverLight, airLight, lateLight, emberLight);
    float toward = dot(ray, float3(_159.sun));
    float low = fast::max(dot(ray, _159.skySun.xyz), 0.0);
    float glow = 0.550000011920928955078125 + (1.60000002384185791015625 * powr(fast::max(toward, 0.0), 8.0));
    float2 param_4 = float2(_159.eye[0], _159.eye[2]);
    float param_5 = _159.time;
    float2 above = cloudDrift(param_4, param_5);
    float3 param_6 = ray;
    float2 param_7 = float2(_159.eye[0], _159.eye[2]);
    float2 reach = cloudsAlong(param_6, param_7, _159) - above;
    float stride = 0.00968750007450580596923828125;
    float slant = fast::min(1.0 / (ray.y + 0.100000001490116119384765625), 4.0);
    float3 light = float3(0.0);
    float clear = 1.0;
    float closed = closedSky(weather);
    edge = cloudEdge(weather) - (0.119999997317790985107421875 * closed);
    blur = log2(((length(reach) * stride) / 1.5499999523162841796875) * float(int2(noiseMap.get_width(), noiseMap.get_height()).x));
    for (int i = 0; (i < 64) && (clear > 0.0199999995529651641845703125); i++)
    {
        float height = (float(i) + 0.5) * stride;
        float2 p = above + (reach * (1.0 + (height / 1.5499999523162841796875)));
        float2 param_8 = p;
        float param_9 = height;
        float density = matter(param_8, param_9, noiseMap, noiseMapSmplr, blur, edge);
        float absorbed = 1.0 - exp((((-density) * 14.0) * stride) * slant);
        if (absorbed <= 0.0)
        {
            continue;
        }
        float2 param_10 = p;
        float param_11 = height;
        float open = exp((-0.89999997615814208984375) * crossed(param_10, param_11, _159, noiseMap, noiseMapSmplr, edge));
        float3 direct = sunLight * (((0.7599999904632568359375 * open) * glow) + 0.039999999105930328369140625);
        float3 around = (cloudDome(_159, domeLight) * mix(0.36000001430511474609375, 1.0499999523162841796875, height / 0.62000000476837158203125)) + (airLight * 0.2199999988079071044921875);
        float3 below = (lateLight * mix(1.5, 0.3499999940395355224609375, height / 0.62000000476837158203125)) * (0.4000000059604644775390625 + ((0.89999997615814208984375 * low) * low));
        float3 lit = ((direct + below) + around) * mix(0.550000011920928955078125, 1.0, daylight(_159));
        float2 param_12 = p;
        float param_13 = ((2.2000000476837158203125 * cloudAt(param_12, noiseMap, noiseMapSmplr)) - 0.62000000476837158203125) + ((0.5 * height) / 0.62000000476837158203125);
        float3 grey = overcastLight(param_13, weather, _159, coverLight);
        light += (mix(lit, grey, float3(closed)) * (clear * absorbed));
        clear *= (1.0 - absorbed);
    }
    out.finalColor = float4(light, 1.0 - clear);
    return out;
}
