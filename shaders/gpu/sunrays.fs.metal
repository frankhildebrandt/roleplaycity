#pragma clang diagnostic ignored "-Wmissing-prototypes"
#pragma clang diagnostic ignored "-Wmissing-braces"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

template<typename T, uint Num>
struct spvUnsafeArray
{
    T elements[Num ? Num : 1];

    thread T& operator [] (size_t pos) thread
    {
        return elements[pos];
    }
    constexpr const thread T& operator [] (size_t pos) const thread
    {
        return elements[pos];
    }

    device T& operator [] (size_t pos) device
    {
        return elements[pos];
    }
    constexpr const device T& operator [] (size_t pos) const device
    {
        return elements[pos];
    }

    constexpr const constant T& operator [] (size_t pos) const constant
    {
        return elements[pos];
    }

    threadgroup T& operator [] (size_t pos) threadgroup
    {
        return elements[pos];
    }
    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup
    {
        return elements[pos];
    }
};

template <typename T>
static inline depth2d<T> spvDepthCast(texture2d<T> t)
{
    return reinterpret_cast<thread const depth2d<T> &>(t);
}

template <typename T>
static inline depth2d_array<T> spvDepthCast(texture2d_array<T> t)
{
    return reinterpret_cast<thread const depth2d_array<T> &>(t);
}

template <typename T>
static inline depthcube<T> spvDepthCast(texturecube<T> t)
{
    return reinterpret_cast<thread const depthcube<T> &>(t);
}

template <typename T>
static inline depthcube_array<T> spvDepthCast(texturecube_array<T> t)
{
    return reinterpret_cast<thread const depthcube_array<T> &>(t);
}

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
    packed_float3 rayRight;
    float depthNear;
    packed_float3 rayUp;
    float depthShift;
    float3 rayForward;
};

constant spvUnsafeArray<float2, 12> _732 = spvUnsafeArray<float2, 12>({ float2(0.1599999964237213134765625, 0.100000001490116119384765625), float2(-0.20999999344348907470703125, 0.25), float2(-0.119999997317790985107421875, -0.37000000476837158203125), float2(0.4600000083446502685546875, -0.119999997317790985107421875), float2(0.2700000107288360595703125, 0.5299999713897705078125), float2(-0.589999973773956298828125, -0.119999997317790985107421875), float2(-0.449999988079071044921875, 0.60000002384185791015625), float2(0.36000001430511474609375, -0.660000026226043701171875), float2(0.800000011920928955078125, 0.20999999344348907470703125), float2(-0.5099999904632568359375, -0.689999997615814208984375), float2(0.0500000007450580596923828125, 0.930000007152557373046875), float2(0.7799999713897705078125, -0.569999992847442626953125) });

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
float cold(constant Frame& _92)
{
    return fast::clamp(12.0 * _92.snow, 0.0, 1.0);
}

static inline __attribute__((always_inline))
float curtainDensity(constant Frame& _92)
{
    return mix(0.001550000044517219066619873046875, 0.0062000001780688762664794921875, cold(_92));
}

static inline __attribute__((always_inline))
float airDensity(thread const float4& sky, constant Frame& _92)
{
    float _318;
    if (_92.fogDistance > 0.0)
    {
        _318 = _92.fogDistance;
    }
    else
    {
        _318 = 3140.0;
    }
    float reach = _318;
    float damp = 1.9999999494757503271102905273438e-05 + ((0.00018000000272877514362335205078125 * sky.x) * sky.x);
    return ((((0.0003600000054575502872467041015625 * (3140.0 / reach)) + damp) * (1.0 + (0.699999988079071044921875 * _92.duskGlow.w))) + (curtainDensity(_92) * sky.y)) + (((0.02099999971687793731689453125 * sky.z) * sky.z) * sky.z);
}

static inline __attribute__((always_inline))
float cloudEdge(thread float4& weather)
{
    return mix(0.555000007152557373046875, 0.300000011920928955078125, weather.x);
}

static inline __attribute__((always_inline))
float2 cloudDrift(thread const float2& from, thread const float& moment)
{
    return (from * 0.00120000005699694156646728515625) + (float2(0.01200000010430812835693359375, 0.0040000001899898052215576171875) * moment);
}

static inline __attribute__((always_inline))
float2 cloudsAlong(thread const float3& ray, thread const float2& from, constant Frame& _92)
{
    float2 param = from;
    float param_1 = _92.time;
    return (ray.xz * (1.5499999523162841796875 / (ray.y + 0.100000001490116119384765625))) + cloudDrift(param, param_1);
}

static inline __attribute__((always_inline))
float cloudBody(thread const float2& p, thread const float& level0, thread float2& drift, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float bank = noiseMap.sample(noiseMapSmplr, (p * 0.046999998390674591064453125), level(0.0)).x;
    drift = p + float2(0.550000011920928955078125 * (bank - 0.5));
    float heap = noiseMap.sample(noiseMapSmplr, ((drift * 0.1019999980926513671875) + float2(0.310000002384185791015625)), level(level0)).x;
    float billow = abs((2.0 * noiseMap.sample(noiseMapSmplr, ((drift * 0.09399999678134918212890625) - float2(0.17000000178813934326171875)), level(level0)).w) - 1.0);
    return ((0.5 * bank) + (0.3400000035762786865234375 * heap)) + (0.17000000178813934326171875 * billow);
}

static inline __attribute__((always_inline))
float cloudAt(thread const float2& p, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    float2 param = p;
    float param_1 = 0.0;
    float2 param_2;
    float _195 = cloudBody(param, param_1, param_2, noiseMap, noiseMapSmplr);
    float2 drift = param_2;
    float body = _195;
    return body + (0.100000001490116119384765625 * noiseMap.sample(noiseMapSmplr, ((drift * 0.38999998569488525390625) + float2(0.62999999523162841796875))).w);
}

static inline __attribute__((always_inline))
float cloudLight(thread float4& weather, constant Frame& _92, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position)
{
    float open = 1.0 - smoothstep(0.550000011920928955078125, 1.0, weather.x);
    bool _259 = (_92.cloudShade * open) <= 0.0;
    bool _268;
    if (!_259)
    {
        _268 = _92.sun[1u] <= 0.0199999995529651641845703125;
    }
    else
    {
        _268 = _259;
    }
    if (_268)
    {
        return 1.0;
    }
    float edge = cloudEdge(weather);
    float3 param = float3(_92.sun);
    float2 param_1 = position.xz;
    float2 param_2 = cloudsAlong(param, param_1, _92);
    float cover = smoothstep(edge - 0.0599999986588954925537109375, edge + 0.070000000298023223876953125, cloudAt(param_2, noiseMap, noiseMapSmplr));
    return 1.0 - (((_92.cloudShade * open) * smoothstep(0.0199999995529651641845703125, 0.1500000059604644775390625, _92.sun[1u])) * cover);
}

static inline __attribute__((always_inline))
float sunBelowClouds(thread const float3& place, thread float4& weather, constant Frame& _92, texture2d<float> noiseMap, sampler noiseMapSmplr, thread float3& position)
{
    position = place;
    return mix(cloudLight(weather, _92, noiseMap, noiseMapSmplr, position), 1.0, weather.z);
}

static inline __attribute__((always_inline))
float stagger(thread float4& gl_FragCoord)
{
    int2 place = int2(gl_FragCoord.xy);
    return (float((((place.x + place.y) & 3) << 2) + (place.x & 3)) + 0.5) / 16.0;
}

static inline __attribute__((always_inline))
void enterLayers(thread const float3& ray, constant Frame& _92, thread spvUnsafeArray<float3, 3>& start, thread spvUnsafeArray<float3, 3>& along)
{
    for (int i = 0; i < 3; i++)
    {
        start[i] = (_92.shadowMatrix[i] * float4(float3(_92.eye) - float3(_92.origin), 1.0)).xyz;
        along[i] = float3x3(_92.shadowMatrix[i][0].xyz, _92.shadowMatrix[i][1].xyz, _92.shadowMatrix[i][2].xyz) * ray;
    }
}

static inline __attribute__((always_inline))
float sunAfter(thread const float& way, constant Frame& _92, thread spvUnsafeArray<float3, 3>& start, thread spvUnsafeArray<float3, 3>& along, texture2d_array<float> shadowMap, sampler shadowMapSmplr)
{
    for (int i = 0; i < 3; i++)
    {
        if (_92.cascade[i].w == 0.0)
        {
            continue;
        }
        float3 q = start[i] + (along[i] * way);
        float2 border = abs(q.xy - float2(0.5));
        if (fast::max(border.x, border.y) < 0.4900000095367431640625)
        {
            float2 param = q.xy;
            float2 _492 = renderUV(param);
            float4 _499 = float4(_492, float(i), q.z);
            return spvDepthCast(shadowMap).sample_compare(shadowMapSmplr, _499.xy, uint(rint(_499.z)), _499.w);
        }
    }
    return 1.0;
}

static inline __attribute__((always_inline))
float onwards(thread const float& toward)
{
    return (0.02999999932944774627685546875 + (0.3499999940395355224609375 * powr(toward, 5.0))) + (1.2999999523162841796875 * powr(toward, 14.0));
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _92 [[buffer(0)]], constant Draw& _540 [[buffer(1)]], texture2d<float> depthMap [[texture(0)]], texture2d_array<float> shadowMap [[texture(1)]], texture2d<float> noiseMap [[texture(3)]], sampler depthMapSmplr [[sampler(0)]], sampler shadowMapSmplr [[sampler(1)]], sampler noiseMapSmplr [[sampler(3)]], float4 gl_FragCoord [[position]])
{
    rpc_main_out out = {};
    float4 weather = _92.weatherHere;
    float thunder = _92.storm.w;
    float veil = 0.0;
    float3 veilLight = float3(0.0);
    float2 param = in.fragTexCoord;
    float2 _536 = renderUV(param);
    float param_1 = depthMap.sample(depthMapSmplr, _536, level(0.0)).x;
    float param_2 = _540.depthNear;
    float param_3 = _540.depthShift;
    float depth = viewDepth(param_1, param_2, param_3);
    float2 screen = (in.fragTexCoord * 2.0) - float2(1.0);
    float3 ray = (_540.rayForward + (float3(_540.rayRight) * screen.x)) + (float3(_540.rayUp) * screen.y);
    float scale = length(ray);
    ray /= float3(scale);
    float4 param_4 = weather;
    float density = 0.00019999999494757503271102905273438 + airDensity(param_4, _92);
    float seen = 1.0 - exp((-density) * fast::min(depth * scale, 260.0));
    float3 param_5 = float3(_92.eye);
    float3 position;
    float _598 = sunBelowClouds(param_5, weather, _92, noiseMap, noiseMapSmplr, position);
    float near = _598;
    float3 param_6 = float3(_92.eye) + (ray * fast::min(depth * scale, 260.0));
    float _610 = sunBelowClouds(param_6, weather, _92, noiseMap, noiseMapSmplr, position);
    float far = _610;
    float shift = stagger(gl_FragCoord);
    float lit = 0.0;
    float3 param_7 = ray;
    spvUnsafeArray<float3, 3> start;
    spvUnsafeArray<float3, 3> along;
    enterLayers(param_7, _92, start, along);
    float3 offset;
    float3 sunLight;
    float3 domeLight;
    float3 airLight;
    float3 zenithLight;
    float3 lateLight;
    float3 emberLight;
    float3 coverLight;
    for (int i = 0; i < 8; i++)
    {
        float share = (float(i) + shift) / 8.0;
        float way = (-log(1.0 - (seen * share))) / density;
        float param_8 = way;
        lit += (sunAfter(param_8, _92, start, along, shadowMap, shadowMapSmplr) * mix(near, far, share));
    }
    lit /= 8.0;
    float toward = fast::max(dot(ray, float3(_92.sun)), 0.0);
    float param_9 = toward;
    out.finalColor = float4((((seen * lit) * lit) * lit) * onwards(param_9), seen * (1.0 - lit), 0.0, depth);
    return out;
}
