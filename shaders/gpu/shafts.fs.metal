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
    packed_float3 rayRight;
    int beamCount;
    packed_float3 rayUp;
    float depthNear;
    packed_float3 rayForward;
    float depthShift;
    float4 beams[48];
    float4 quarters[24];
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
float2 insideCone(thread const float3& from, thread const float3& ray, thread const float3& axis, thread const float& edge, thread const float& range, thread const float& reach)
{
    float along = dot(ray, axis);
    float start = dot(from, axis);
    float c2 = edge * edge;
    float a = (along * along) - c2;
    float b = (along * start) - (c2 * dot(from, ray));
    float c = (start * start) - (c2 * dot(from, from));
    float root = (b * b) - (a * c);
    bool _142 = root <= 0.0;
    bool _150;
    if (!_142)
    {
        _150 = abs(a) < 9.9999999747524270787835121154785e-07;
    }
    else
    {
        _150 = _142;
    }
    if (_150)
    {
        return float2(0.0);
    }
    root = sqrt(root);
    float2 hits = float2((-b) - root, (-b) + root) / float2(a);
    float2 _173;
    if (a < 0.0)
    {
        _173 = hits.yx;
    }
    else
    {
        float2 _181;
        if (along > 0.0)
        {
            _181 = float2(fast::max(hits.x, hits.y), reach);
        }
        else
        {
            _181 = float2(0.0, fast::min(hits.x, hits.y));
        }
        _173 = _181;
    }
    float2 part = _173;
    if ((start + ((along * 0.5) * (part.x + part.y))) < 0.0)
    {
        return float2(0.0);
    }
    float cap = (range - start) / ((abs(along) < 9.9999997473787516355514526367188e-05) ? 9.9999997473787516355514526367188e-05 : along);
    if (along > 0.0)
    {
        part.y = fast::min(part.y, cap);
    }
    else
    {
        part.x = fast::max(part.x, cap);
    }
    return fast::clamp(part, float2(0.0), float2(reach));
}

static inline __attribute__((always_inline))
float scatter(thread const float& towards)
{
    return 0.550000011920928955078125 + (1.5 * powr(fast::max(towards, 0.0), 6.0));
}

static inline __attribute__((always_inline))
float3 beamLight(thread const int& i, thread const float3& ray, thread const float& reach, thread float4& weather, constant Frame& _66, constant Draw& _266)
{
    float4 place = _266.beams[3 * i];
    float4 aim = _266.beams[(3 * i) + 1];
    float4 glow = _266.beams[(3 * i) + 2];
    float3 from = float3(_66.eye) - place.xyz;
    float3 param = from;
    float3 param_1 = ray;
    float3 param_2 = aim.xyz;
    float param_3 = aim.w;
    float param_4 = place.w;
    float param_5 = reach;
    float2 part = insideCone(param, param_1, param_2, param_3, param_4, param_5);
    float stride = (part.y - part.x) / 10.0;
    if (stride <= 0.0)
    {
        return float3(0.0);
    }
    float sum = 0.0;
    for (int j = 0; j < 10; j++)
    {
        float3 point = from + (ray * (part.x + ((float(j) + 0.5) * stride)));
        float far = length(point);
        float3 away = point / float3(fast::max(far, 0.001000000047497451305389404296875));
        float core = smoothstep(aim.w, mix(aim.w, 1.0, 0.75), dot(away, aim.xyz));
        float end = 1.0 - (far / (place.w / aim.w));
        float param_6 = -dot(away, ray);
        sum += ((((core * end) * end) / (1.0 + ((24.0 * far) / place.w))) * scatter(param_6));
    }
    float fade = exp((-(part.x + (0.300000011920928955078125 * (part.y - part.x)))) * ((0.00019999999494757503271102905273438 + (0.00150000001303851604461669921875 * weather.y)) + (0.017999999225139617919921875 * powr(weather.z, 3.0))));
    return glow.xyz * ((((sum * stride) * fade) * 12.0) / place.w);
}

static inline __attribute__((always_inline))
float3 townGlow(thread const int& i, thread const float3& ray, thread const float& reach, thread float4& weather, constant Frame& _66, constant Draw& _266)
{
    float4 place = _266.quarters[2 * i];
    float3 from = place.xyz - float3(_66.eye);
    float nearest = dot(from, ray);
    float h = sqrt((dot(from, from) - (nearest * nearest)) + (place.w * place.w));
    float crossed = (((atan((reach - nearest) / h) + atan(nearest / h)) * place.w) * place.w) / (h * h);
    float moist = ((0.25 + (0.5 * weather.x)) + (0.800000011920928955078125 * weather.y)) + (1.2999999523162841796875 * weather.z);
    float fade = exp((-length(from)) * ((0.00019999999494757503271102905273438 + (0.0005000000237487256526947021484375 * weather.y)) + (0.0040000001899898052215576171875 * powr(weather.z, 3.0))));
    return _266.quarters[(2 * i) + 1].xyz * ((((0.0010999999940395355224609375 * moist) * crossed) * fade) * _66.skySun.w);
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _66 [[buffer(0)]], constant Draw& _266 [[buffer(1)]], texture2d<float> depthMap [[texture(0)]], sampler depthMapSmplr [[sampler(0)]])
{
    rpc_main_out out = {};
    float4 weather = _66.weatherHere;
    float thunder = _66.storm.w;
    float2 param = in.fragTexCoord;
    float2 _562 = renderUV(param);
    float param_1 = depthMap.sample(depthMapSmplr, _562, level(0.0)).x;
    float param_2 = _266.depthNear;
    float param_3 = _266.depthShift;
    float depth = viewDepth(param_1, param_2, param_3);
    float2 screen = (in.fragTexCoord * 2.0) - float2(1.0);
    float3 ray = (float3(_266.rayForward) + (float3(_266.rayRight) * screen.x)) + (float3(_266.rayUp) * screen.y);
    float scale = length(ray);
    float3 light = float3(0.0);
    for (int i = 0; i < _266.beamCount; i++)
    {
        int param_4 = i;
        float3 param_5 = ray / float3(scale);
        float param_6 = depth * scale;
        light += beamLight(param_4, param_5, param_6, weather, _66, _266);
    }
    int i_1 = 0;
    for (;;)
    {
        bool _634 = i_1 < 12;
        bool _643;
        if (_634)
        {
            _643 = _266.quarters[(2 * i_1) + 1].w > 0.0;
        }
        else
        {
            _643 = _634;
        }
        if (_643)
        {
            int param_7 = i_1;
            float3 param_8 = ray / float3(scale);
            float param_9 = depth * scale;
            light += townGlow(param_7, param_8, param_9, weather, _66, _266);
            i_1++;
            continue;
        }
        else
        {
            break;
        }
    }
    out.finalColor = float4(light, depth);
    return out;
}
