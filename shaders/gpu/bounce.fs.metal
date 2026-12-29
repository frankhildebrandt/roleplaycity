#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct Draw
{
    float4 lens;
    float2 depthScale;
    float focal;
};

struct rpc_main_out
{
    float4 finalColor [[color(0)]];
};

static inline __attribute__((always_inline))
float2 renderUV(thread float2& uv)
{
    uv.y = 1.0 - uv.y;
    return uv;
}

static inline __attribute__((always_inline))
float3 pointBehind(thread const float2& uv, thread const float& depth, constant Draw& _55)
{
    return float3((((uv * 2.0) - float2(1.0)) * _55.lens.xy) + _55.lens.zw, -1.0) * depth;
}

static inline __attribute__((always_inline))
float2 placeOf(thread const float3& point, constant Draw& _55)
{
    return ((((point.xy / float2(-point.z)) - _55.lens.zw) / _55.lens.xy) * 0.5) + float2(0.5);
}

static inline __attribute__((always_inline))
float gathered(thread const float& angle, thread const float& lean)
{
    return 0.5 * ((angle * sin(lean)) - (0.5 * cos((2.0 * angle) - lean)));
}

static inline __attribute__((always_inline))
float3 arriving(thread const float3& center, thread const float3& normal, thread const float2& along, thread const float& shift, constant Draw& _55, texture2d<float> shape, sampler shapeSmplr, texture2d<float> light, sampler lightSmplr)
{
    float3 eye = fast::normalize(-center);
    float3 side = fast::normalize(float3(along, 0.0) - (eye * dot(float3(along, 0.0), eye)));
    float2 across = float2(dot(normal, side), dot(normal, eye));
    float lean = precise::atan2(across.x, across.y);
    float lowest = fast::min(lean + 1.570796489715576171875, 3.14159297943115234375) - 0.0500000007450580596923828125;
    float3 sum = float3(0.0);
    for (int i = 0; i < 6; i++)
    {
        float t = (float(i) + shift) / 6.0;
        float3 param = center + float3(((along * 4.0) * t) * t, 0.0);
        float2 uv = placeOf(param, _55);
        if (any(abs(uv - float2(0.5)) > float2(0.5)))
        {
            break;
        }
        float2 param_1 = uv;
        float2 _209 = renderUV(param_1);
        float4 found = shape.sample(shapeSmplr, _209, level(0.0));
        float2 param_2 = uv;
        float param_3 = found.w;
        float3 delta = pointBehind(param_2, param_3, _55) - center;
        float far = fast::max(length(delta), 0.001000000047497451305389404296875);
        float angle = acos(fast::clamp(dot(delta, eye) / far, -1.0, 1.0));
        if (angle >= lowest)
        {
            continue;
        }
        float near = 1.0 - smoothstep(1.60000002384185791015625, 4.0, far);
        float facing = smoothstep(0.0, 0.25, (-dot(delta, found.xyz)) / far);
        float2 param_4 = uv;
        float2 _259 = renderUV(param_4);
        float param_5 = lowest;
        float param_6 = lean;
        float param_7 = angle;
        float param_8 = lean;
        sum += (((light.sample(lightSmplr, _259, level(0.0)).xyz * near) * facing) * (gathered(param_5, param_6) - gathered(param_7, param_8)));
        lowest = mix(lowest, angle, near);
    }
    return sum * length(across);
}

fragment rpc_main_out rpc_main(constant Draw& _55 [[buffer(0)]], texture2d<float> shape [[texture(1)]], texture2d<float> light [[texture(2)]], sampler shapeSmplr [[sampler(1)]], sampler lightSmplr [[sampler(2)]], float4 gl_FragCoord [[position]])
{
    rpc_main_out out = {};
    int2 place = int2(gl_FragCoord.xy);
    float4 own = shape.read(uint2(place), 0);
    out.finalColor = float4(0.0, 0.0, 0.0, own.w);
    if (own.w > 70.0)
    {
        return out;
    }
    float2 param = (float2(place) + float2(0.5)) / float2(int2(shape.get_width(), shape.get_height()));
    float2 _329 = renderUV(param);
    float2 param_1 = _329;
    float param_2 = own.w;
    float3 center = pointBehind(param_1, param_2, _55);
    int order = (((place.x + place.y) & 3) << 2) + (place.x & 3);
    float turn = float(order) / 16.0;
    float shift = (float(((order * 7) + 3) & 15) + 0.5) / 16.0;
    for (int i = 0; i < 4; i++)
    {
        float angle = (((float(i) + turn) * 2.0) * 3.14159297943115234375) / 4.0;
        float3 param_3 = center;
        float3 param_4 = own.xyz;
        float2 param_5 = float2(cos(angle), sin(angle));
        float param_6 = shift;
        float4 _398 = out.finalColor;
        float3 _400 = _398.xyz + ((arriving(param_3, param_4, param_5, param_6, _55, shape, shapeSmplr, light, lightSmplr) * 2.0) / float3(4.0));
        out.finalColor.x = _400.x;
        out.finalColor.y = _400.y;
        out.finalColor.z = _400.z;
    }
    float4 _415 = out.finalColor;
    float3 _417 = _415.xyz * (1.0 - smoothstep(42.0, 70.0, own.w));
    out.finalColor.x = _417.x;
    out.finalColor.y = _417.y;
    out.finalColor.z = _417.z;
    return out;
}
