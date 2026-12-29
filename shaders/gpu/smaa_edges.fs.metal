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

struct Draw
{
    float4 metrics;
};

struct rpc_main_out
{
    float4 finalColor [[color(0)]];
};

static inline __attribute__((always_inline))
void SMAAEdgeDetectionVS(thread const float2& texcoord, thread spvUnsafeArray<float4, 3>& offset, constant Draw& _32)
{
    offset[0] = (_32.metrics.xyxy * float4(-1.0, 0.0, 0.0, -1.0)) + texcoord.xyxy;
    offset[1] = (_32.metrics.xyxy * float4(1.0, 0.0, 0.0, 1.0)) + texcoord.xyxy;
    offset[2] = (_32.metrics.xyxy * float4(-2.0, 0.0, 0.0, -2.0)) + texcoord.xyxy;
}

static inline __attribute__((always_inline))
float2 SMAALumaEdgeDetectionPS(thread const float2& texcoord, thread const spvUnsafeArray<float4, 3>& offset, texture2d<float> colorTex, sampler colorTexSmplr)
{
    float2 threshold = float2(0.100000001490116119384765625);
    float3 weights = float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875);
    float L = dot(colorTex.sample(colorTexSmplr, texcoord).xyz, weights);
    float Lleft = dot(colorTex.sample(colorTexSmplr, offset[0].xy).xyz, weights);
    float Ltop = dot(colorTex.sample(colorTexSmplr, offset[0].zw).xyz, weights);
    float2 _111 = abs(float2(L) - float2(Lleft, Ltop));
    float4 delta;
    delta.x = _111.x;
    delta.y = _111.y;
    float2 edges = step(threshold, delta.xy);
    if (dot(edges, float2(1.0)) == 0.0)
    {
        discard_fragment();
    }
    float Lright = dot(colorTex.sample(colorTexSmplr, offset[1].xy).xyz, weights);
    float Lbottom = dot(colorTex.sample(colorTexSmplr, offset[1].zw).xyz, weights);
    float2 _155 = abs(float2(L) - float2(Lright, Lbottom));
    delta.z = _155.x;
    delta.w = _155.y;
    float2 maxDelta = fast::max(delta.xy, delta.zw);
    float Lleftleft = dot(colorTex.sample(colorTexSmplr, offset[2].xy).xyz, weights);
    float Ltoptop = dot(colorTex.sample(colorTexSmplr, offset[2].zw).xyz, weights);
    float2 _192 = abs(float2(Lleft, Ltop) - float2(Lleftleft, Ltoptop));
    delta.z = _192.x;
    delta.w = _192.y;
    maxDelta = fast::max(maxDelta, delta.zw);
    float finalDelta = fast::max(maxDelta.x, maxDelta.y);
    edges *= step(float2(finalDelta), delta.xy * 2.0);
    return edges;
}

fragment rpc_main_out rpc_main(constant Draw& _32 [[buffer(0)]], texture2d<float> picture [[texture(0)]], sampler pictureSmplr [[sampler(0)]], float4 gl_FragCoord [[position]])
{
    rpc_main_out out = {};
    float2 uv = gl_FragCoord.xy * _32.metrics.xy;
    float2 param = uv;
    spvUnsafeArray<float4, 3> param_1;
    SMAAEdgeDetectionVS(param, param_1, _32);
    spvUnsafeArray<float4, 3> around = param_1;
    float2 param_2 = uv;
    spvUnsafeArray<float4, 3> param_3 = around;
    float2 _241 = SMAALumaEdgeDetectionPS(param_2, param_3, picture, pictureSmplr);
    out.finalColor = float4(_241, 0.0, 0.0);
    return out;
}
