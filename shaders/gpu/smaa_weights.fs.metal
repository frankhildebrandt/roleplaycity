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
void SMAABlendingWeightCalculationVS(thread const float2& texcoord, thread float2& pixcoord, thread spvUnsafeArray<float4, 3>& offset, constant Draw& _152)
{
    pixcoord = texcoord * _152.metrics.zw;
    offset[0] = (_152.metrics.xyxy * float4(-0.25, -0.125, 1.25, -0.125)) + texcoord.xyxy;
    offset[1] = (_152.metrics.xyxy * float4(-0.125, -0.25, -0.125, 1.25)) + texcoord.xyxy;
    offset[2] = ((_152.metrics.xxyy * float4(-2.0, 2.0, -2.0, 2.0)) * 16.0) + float4(offset[0].xz, offset[1].yw);
}

static inline __attribute__((always_inline))
float2 SMAASearchDiag1(texture2d<float> edgesTex, sampler edgesTexSmplr, thread const float2& texcoord, thread const float2& dir, thread float2& e, constant Draw& _152)
{
    float4 coord = float4(texcoord, -1.0, 1.0);
    float3 t = float3(_152.metrics.xy, 1.0);
    for (;;)
    {
        bool _262 = coord.z < 7.0;
        bool _269;
        if (_262)
        {
            _269 = coord.w > 0.89999997615814208984375;
        }
        else
        {
            _269 = _262;
        }
        if (_269)
        {
            float4 _276 = coord;
            float3 _278 = (t * float3(dir, 1.0)) + _276.xyz;
            coord.x = _278.x;
            coord.y = _278.y;
            coord.z = _278.z;
            e = edgesTex.sample(edgesTexSmplr, coord.xy, level(0.0)).xy;
            coord.w = dot(e, float2(0.5));
            continue;
        }
        else
        {
            break;
        }
    }
    return coord.zw;
}

static inline __attribute__((always_inline))
float4 SMAADecodeDiagBilinearAccess(thread float4& e)
{
    float4 _220 = e;
    float4 _222 = e;
    float2 _228 = _220.xz * abs((_222.xz * 5.0) - float2(3.75));
    e.x = _228.x;
    e.z = _228.y;
    return round(e);
}

static inline __attribute__((always_inline))
void SMAAMovc(thread const bool2& cond, thread float2& variable, thread const float2& value)
{
    if (cond.x)
    {
        variable.x = value.x;
    }
    if (cond.y)
    {
        variable.y = value.y;
    }
}

static inline __attribute__((always_inline))
float2 SMAAAreaDiag(texture2d<float> areaTex, sampler areaTexSmplr, thread const float2& dist, thread const float2& e, thread const float& offset)
{
    float2 texcoord = (float2(20.0) * e) + dist;
    texcoord = (float2(0.0062500000931322574615478515625, 0.001785714295692741870880126953125) * texcoord) + float2(0.00312500004656612873077392578125, 0.0008928571478463709354400634765625);
    texcoord.x += 0.5;
    texcoord.y += (0.14285714924335479736328125 * offset);
    return areaTex.sample(areaTexSmplr, texcoord, level(0.0)).xy;
}

static inline __attribute__((always_inline))
float2 SMAADecodeDiagBilinearAccess(thread float2& e)
{
    e.x *= abs((5.0 * e.x) - 3.75);
    return round(e);
}

static inline __attribute__((always_inline))
float2 SMAASearchDiag2(texture2d<float> edgesTex, sampler edgesTexSmplr, thread const float2& texcoord, thread const float2& dir, thread float2& e, constant Draw& _152)
{
    float4 coord = float4(texcoord, -1.0, 1.0);
    coord.x += (0.25 * _152.metrics.x);
    float3 t = float3(_152.metrics.xy, 1.0);
    for (;;)
    {
        bool _328 = coord.z < 7.0;
        bool _334;
        if (_328)
        {
            _334 = coord.w > 0.89999997615814208984375;
        }
        else
        {
            _334 = _328;
        }
        if (_334)
        {
            float4 _341 = coord;
            float3 _343 = (t * float3(dir, 1.0)) + _341.xyz;
            coord.x = _343.x;
            coord.y = _343.y;
            coord.z = _343.z;
            e = edgesTex.sample(edgesTexSmplr, coord.xy, level(0.0)).xy;
            float2 param = e;
            float2 _357 = SMAADecodeDiagBilinearAccess(param);
            e = _357;
            coord.w = dot(e, float2(0.5));
            continue;
        }
        else
        {
            break;
        }
    }
    return coord.zw;
}

static inline __attribute__((always_inline))
float2 SMAACalculateDiagWeights(texture2d<float> edgesTex, sampler edgesTexSmplr, texture2d<float> areaTex, sampler areaTexSmplr, thread const float2& texcoord, thread const float2& e, thread const float4& subsampleIndices, constant Draw& _152)
{
    float2 weights = float2(0.0);
    float4 d;
    float2 end;
    if (e.x > 0.0)
    {
        float2 param = texcoord;
        float2 param_1 = float2(-1.0, 1.0);
        float2 param_2;
        float2 _412 = SMAASearchDiag1(edgesTex, edgesTexSmplr, param, param_1, param_2, _152);
        end = param_2;
        d.x = _412.x;
        d.z = _412.y;
        d.x += float(end.y > 0.89999997615814208984375);
    }
    else
    {
        d.x = 0.0;
        d.z = 0.0;
    }
    float2 param_3 = texcoord;
    float2 param_4 = float2(1.0, -1.0);
    float2 param_5;
    float2 _436 = SMAASearchDiag1(edgesTex, edgesTexSmplr, param_3, param_4, param_5, _152);
    end = param_5;
    d.y = _436.x;
    d.w = _436.y;
    if ((d.x + d.y) > 2.0)
    {
        float4 coords = (float4((-d.x) + 0.25, d.x, d.y, (-d.y) - 0.25) * _152.metrics.xyxy) + texcoord.xyxy;
        float2 _479 = edgesTex.sample(edgesTexSmplr, coords.xy, level(0.0), int2(-1, 0)).xy;
        float4 c;
        c.x = _479.x;
        c.y = _479.y;
        float2 _489 = edgesTex.sample(edgesTexSmplr, coords.zw, level(0.0), int2(1, 0)).xy;
        c.z = _489.x;
        c.w = _489.y;
        float4 param_6 = c;
        float4 _496 = SMAADecodeDiagBilinearAccess(param_6);
        c = float4(_496.y, _496.x, _496.w, _496.z);
        float2 cc = (float2(2.0) * c.xz) + c.yw;
        bool2 param_7 = step(float2(0.89999997615814208984375), d.zw) != float2(0.0);
        float2 param_8 = cc;
        float2 param_9 = float2(0.0);
        SMAAMovc(param_7, param_8, param_9);
        cc = param_8;
        float2 param_10 = d.xy;
        float2 param_11 = cc;
        float param_12 = subsampleIndices.z;
        weights += SMAAAreaDiag(areaTex, areaTexSmplr, param_10, param_11, param_12);
    }
    float2 param_13 = texcoord;
    float2 param_14 = float2(-1.0);
    float2 param_15;
    float2 _534 = SMAASearchDiag2(edgesTex, edgesTexSmplr, param_13, param_14, param_15, _152);
    end = param_15;
    d.x = _534.x;
    d.z = _534.y;
    if (edgesTex.sample(edgesTexSmplr, texcoord, level(0.0), int2(1, 0)).x > 0.0)
    {
        float2 param_16 = texcoord;
        float2 param_17 = float2(1.0);
        float2 param_18;
        float2 _552 = SMAASearchDiag2(edgesTex, edgesTexSmplr, param_16, param_17, param_18, _152);
        end = param_18;
        d.y = _552.x;
        d.w = _552.y;
        d.y += float(end.y > 0.89999997615814208984375);
    }
    else
    {
        d.y = 0.0;
        d.w = 0.0;
    }
    if ((d.x + d.y) > 2.0)
    {
        float4 coords_1 = (float4(-d.x, -d.x, d.y, d.y) * _152.metrics.xyxy) + texcoord.xyxy;
        float4 c_1;
        c_1.x = edgesTex.sample(edgesTexSmplr, coords_1.xy, level(0.0), int2(-1, 0)).y;
        c_1.y = edgesTex.sample(edgesTexSmplr, coords_1.xy, level(0.0), int2(0, -1)).x;
        float2 _616 = edgesTex.sample(edgesTexSmplr, coords_1.zw, level(0.0), int2(1, 0)).yx;
        c_1.z = _616.x;
        c_1.w = _616.y;
        float2 cc_1 = (float2(2.0) * c_1.xz) + c_1.yw;
        bool2 param_19 = step(float2(0.89999997615814208984375), d.zw) != float2(0.0);
        float2 param_20 = cc_1;
        float2 param_21 = float2(0.0);
        SMAAMovc(param_19, param_20, param_21);
        cc_1 = param_20;
        float2 param_22 = d.xy;
        float2 param_23 = cc_1;
        float param_24 = subsampleIndices.w;
        weights += SMAAAreaDiag(areaTex, areaTexSmplr, param_22, param_23, param_24).yx;
    }
    return weights;
}

static inline __attribute__((always_inline))
float SMAASearchLength(texture2d<float> searchTex, sampler searchTexSmplr, thread const float2& e, thread const float& offset)
{
    float2 scale = float2(33.0, -33.0);
    float2 bias0 = float2(66.0, 33.0) * float2(offset, 1.0);
    scale += float2(-1.0, 1.0);
    bias0 += float2(0.5, -0.5);
    scale *= float2(0.015625, 0.0625);
    bias0 *= float2(0.015625, 0.0625);
    return searchTex.sample(searchTexSmplr, ((scale * e) + bias0), level(0.0)).x;
}

static inline __attribute__((always_inline))
float SMAASearchXLeft(texture2d<float> edgesTex, sampler edgesTexSmplr, texture2d<float> searchTex, sampler searchTexSmplr, thread float2& texcoord, thread const float& end, constant Draw& _152)
{
    float2 e = float2(0.0, 1.0);
    for (;;)
    {
        bool _697 = texcoord.x > end;
        bool _704;
        if (_697)
        {
            _704 = e.y > 0.828100025653839111328125;
        }
        else
        {
            _704 = _697;
        }
        bool _710;
        if (_704)
        {
            _710 = e.x == 0.0;
        }
        else
        {
            _710 = _704;
        }
        if (_710)
        {
            e = edgesTex.sample(edgesTexSmplr, texcoord, level(0.0)).xy;
            texcoord = (float2(-2.0, -0.0) * _152.metrics.xy) + texcoord;
            continue;
        }
        else
        {
            break;
        }
    }
    float2 param = e;
    float param_1 = 0.0;
    float offset = ((-2.007874011993408203125) * SMAASearchLength(searchTex, searchTexSmplr, param, param_1)) + 3.25;
    return (_152.metrics.x * offset) + texcoord.x;
}

static inline __attribute__((always_inline))
float SMAASearchXRight(texture2d<float> edgesTex, sampler edgesTexSmplr, texture2d<float> searchTex, sampler searchTexSmplr, thread float2& texcoord, thread const float& end, constant Draw& _152)
{
    float2 e = float2(0.0, 1.0);
    for (;;)
    {
        bool _750 = texcoord.x < end;
        bool _756;
        if (_750)
        {
            _756 = e.y > 0.828100025653839111328125;
        }
        else
        {
            _756 = _750;
        }
        bool _762;
        if (_756)
        {
            _762 = e.x == 0.0;
        }
        else
        {
            _762 = _756;
        }
        if (_762)
        {
            e = edgesTex.sample(edgesTexSmplr, texcoord, level(0.0)).xy;
            texcoord = (float2(2.0, 0.0) * _152.metrics.xy) + texcoord;
            continue;
        }
        else
        {
            break;
        }
    }
    float2 param = e;
    float param_1 = 0.5;
    float offset = ((-2.007874011993408203125) * SMAASearchLength(searchTex, searchTexSmplr, param, param_1)) + 3.25;
    return ((-_152.metrics.x) * offset) + texcoord.x;
}

static inline __attribute__((always_inline))
float2 SMAAArea(texture2d<float> areaTex, sampler areaTexSmplr, thread const float2& dist, thread const float& e1, thread const float& e2, thread const float& offset)
{
    float2 texcoord = (float2(16.0) * round(float2(e1, e2) * 4.0)) + dist;
    texcoord = (float2(0.0062500000931322574615478515625, 0.001785714295692741870880126953125) * texcoord) + float2(0.00312500004656612873077392578125, 0.0008928571478463709354400634765625);
    texcoord.y = (0.14285714924335479736328125 * offset) + texcoord.y;
    return areaTex.sample(areaTexSmplr, texcoord, level(0.0)).xy;
}

static inline __attribute__((always_inline))
void SMAADetectHorizontalCornerPattern(texture2d<float> edgesTex, sampler edgesTexSmplr, thread float2& weights, thread const float4& texcoord, thread const float2& d)
{
    float2 leftRight = step(d, d.yx);
    float2 rounding = leftRight * 0.75;
    rounding /= float2(leftRight.x + leftRight.y);
    float2 factor = float2(1.0);
    factor.x -= (rounding.x * edgesTex.sample(edgesTexSmplr, texcoord.xy, level(0.0), int2(0, 1)).x);
    factor.x -= (rounding.y * edgesTex.sample(edgesTexSmplr, texcoord.zw, level(0.0), int2(1)).x);
    factor.y -= (rounding.x * edgesTex.sample(edgesTexSmplr, texcoord.xy, level(0.0), int2(0, -2)).x);
    factor.y -= (rounding.y * edgesTex.sample(edgesTexSmplr, texcoord.zw, level(0.0), int2(1, -2)).x);
    weights *= fast::clamp(factor, float2(0.0), float2(1.0));
}

static inline __attribute__((always_inline))
float SMAASearchYUp(texture2d<float> edgesTex, sampler edgesTexSmplr, texture2d<float> searchTex, sampler searchTexSmplr, thread float2& texcoord, thread const float& end, constant Draw& _152)
{
    float2 e = float2(1.0, 0.0);
    for (;;)
    {
        bool _801 = texcoord.y > end;
        bool _807;
        if (_801)
        {
            _807 = e.x > 0.828100025653839111328125;
        }
        else
        {
            _807 = _801;
        }
        bool _813;
        if (_807)
        {
            _813 = e.y == 0.0;
        }
        else
        {
            _813 = _807;
        }
        if (_813)
        {
            e = edgesTex.sample(edgesTexSmplr, texcoord, level(0.0)).xy;
            texcoord = (float2(-0.0, -2.0) * _152.metrics.xy) + texcoord;
            continue;
        }
        else
        {
            break;
        }
    }
    float2 param = e.yx;
    float param_1 = 0.0;
    float offset = ((-2.007874011993408203125) * SMAASearchLength(searchTex, searchTexSmplr, param, param_1)) + 3.25;
    return (_152.metrics.y * offset) + texcoord.y;
}

static inline __attribute__((always_inline))
float SMAASearchYDown(texture2d<float> edgesTex, sampler edgesTexSmplr, texture2d<float> searchTex, sampler searchTexSmplr, thread float2& texcoord, thread const float& end, constant Draw& _152)
{
    float2 e = float2(1.0, 0.0);
    for (;;)
    {
        bool _851 = texcoord.y < end;
        bool _857;
        if (_851)
        {
            _857 = e.x > 0.828100025653839111328125;
        }
        else
        {
            _857 = _851;
        }
        bool _863;
        if (_857)
        {
            _863 = e.y == 0.0;
        }
        else
        {
            _863 = _857;
        }
        if (_863)
        {
            e = edgesTex.sample(edgesTexSmplr, texcoord, level(0.0)).xy;
            texcoord = (float2(0.0, 2.0) * _152.metrics.xy) + texcoord;
            continue;
        }
        else
        {
            break;
        }
    }
    float2 param = e.yx;
    float param_1 = 0.5;
    float offset = ((-2.007874011993408203125) * SMAASearchLength(searchTex, searchTexSmplr, param, param_1)) + 3.25;
    return ((-_152.metrics.y) * offset) + texcoord.y;
}

static inline __attribute__((always_inline))
void SMAADetectVerticalCornerPattern(texture2d<float> edgesTex, sampler edgesTexSmplr, thread float2& weights, thread const float4& texcoord, thread const float2& d)
{
    float2 leftRight = step(d, d.yx);
    float2 rounding = leftRight * 0.75;
    rounding /= float2(leftRight.x + leftRight.y);
    float2 factor = float2(1.0);
    factor.x -= (rounding.x * edgesTex.sample(edgesTexSmplr, texcoord.xy, level(0.0), int2(1, 0)).y);
    factor.x -= (rounding.y * edgesTex.sample(edgesTexSmplr, texcoord.zw, level(0.0), int2(1)).y);
    factor.y -= (rounding.x * edgesTex.sample(edgesTexSmplr, texcoord.xy, level(0.0), int2(-2, 0)).y);
    factor.y -= (rounding.y * edgesTex.sample(edgesTexSmplr, texcoord.zw, level(0.0), int2(-2, 1)).y);
    weights *= fast::clamp(factor, float2(0.0), float2(1.0));
}

static inline __attribute__((always_inline))
float4 SMAABlendingWeightCalculationPS(thread const float2& texcoord, thread const float2& pixcoord, thread const spvUnsafeArray<float4, 3>& offset, texture2d<float> edgesTex, sampler edgesTexSmplr, texture2d<float> areaTex, sampler areaTexSmplr, texture2d<float> searchTex, sampler searchTexSmplr, thread const float4& subsampleIndices, constant Draw& _152)
{
    float4 weights = float4(0.0);
    float2 e = edgesTex.sample(edgesTexSmplr, texcoord).xy;
    if (e.y > 0.0)
    {
        float2 param = texcoord;
        float2 param_1 = e;
        float4 param_2 = subsampleIndices;
        float2 _1087 = SMAACalculateDiagWeights(edgesTex, edgesTexSmplr, areaTex, areaTexSmplr, param, param_1, param_2, _152);
        weights.x = _1087.x;
        weights.y = _1087.y;
        if (weights.x == (-weights.y))
        {
            float2 param_3 = offset[0].xy;
            float param_4 = offset[2].x;
            float _1108 = SMAASearchXLeft(edgesTex, edgesTexSmplr, searchTex, searchTexSmplr, param_3, param_4, _152);
            float3 coords;
            coords.x = _1108;
            coords.y = offset[1].y;
            float2 d;
            d.x = coords.x;
            float e1 = edgesTex.sample(edgesTexSmplr, coords.xy, level(0.0)).x;
            float2 param_5 = offset[0].zw;
            float param_6 = offset[2].y;
            float _1130 = SMAASearchXRight(edgesTex, edgesTexSmplr, searchTex, searchTexSmplr, param_5, param_6, _152);
            coords.z = _1130;
            d.y = coords.z;
            d = abs(round((_152.metrics.zz * d) + (-pixcoord.xx)));
            float2 sqrt_d = sqrt(d);
            float e2 = edgesTex.sample(edgesTexSmplr, coords.zy, level(0.0), int2(1, 0)).x;
            float2 param_7 = sqrt_d;
            float param_8 = e1;
            float param_9 = e2;
            float param_10 = subsampleIndices.y;
            float2 _1164 = SMAAArea(areaTex, areaTexSmplr, param_7, param_8, param_9, param_10);
            weights.x = _1164.x;
            weights.y = _1164.y;
            coords.y = texcoord.y;
            float2 param_11 = weights.xy;
            float4 param_12 = coords.xyzy;
            float2 param_13 = d;
            SMAADetectHorizontalCornerPattern(edgesTex, edgesTexSmplr, param_11, param_12, param_13);
            weights.x = param_11.x;
            weights.y = param_11.y;
        }
        else
        {
            e.x = 0.0;
        }
    }
    if (e.x > 0.0)
    {
        float2 param_14 = offset[1].xy;
        float param_15 = offset[2].z;
        float _1201 = SMAASearchYUp(edgesTex, edgesTexSmplr, searchTex, searchTexSmplr, param_14, param_15, _152);
        float3 coords_1;
        coords_1.y = _1201;
        coords_1.x = offset[0].x;
        float2 d_1;
        d_1.x = coords_1.y;
        float e1_1 = edgesTex.sample(edgesTexSmplr, coords_1.xy, level(0.0)).y;
        float2 param_16 = offset[1].zw;
        float param_17 = offset[2].w;
        float _1223 = SMAASearchYDown(edgesTex, edgesTexSmplr, searchTex, searchTexSmplr, param_16, param_17, _152);
        coords_1.z = _1223;
        d_1.y = coords_1.z;
        d_1 = abs(round((_152.metrics.ww * d_1) + (-pixcoord.yy)));
        float2 sqrt_d_1 = sqrt(d_1);
        float e2_1 = edgesTex.sample(edgesTexSmplr, coords_1.xz, level(0.0), int2(0, 1)).y;
        float2 param_18 = sqrt_d_1;
        float param_19 = e1_1;
        float param_20 = e2_1;
        float param_21 = subsampleIndices.x;
        float2 _1257 = SMAAArea(areaTex, areaTexSmplr, param_18, param_19, param_20, param_21);
        weights.z = _1257.x;
        weights.w = _1257.y;
        coords_1.x = texcoord.x;
        float2 param_22 = weights.zw;
        float4 param_23 = coords_1.xyxz;
        float2 param_24 = d_1;
        SMAADetectVerticalCornerPattern(edgesTex, edgesTexSmplr, param_22, param_23, param_24);
        weights.z = param_22.x;
        weights.w = param_22.y;
    }
    return weights;
}

fragment rpc_main_out rpc_main(constant Draw& _152 [[buffer(0)]], texture2d<float> edges [[texture(0)]], texture2d<float> area [[texture(1)]], texture2d<float> search [[texture(2)]], sampler edgesSmplr [[sampler(0)]], sampler areaSmplr [[sampler(1)]], sampler searchSmplr [[sampler(2)]], float4 gl_FragCoord [[position]])
{
    rpc_main_out out = {};
    float2 uv = gl_FragCoord.xy * _152.metrics.xy;
    float2 param = uv;
    float2 param_1;
    spvUnsafeArray<float4, 3> param_2;
    SMAABlendingWeightCalculationVS(param, param_1, param_2, _152);
    float2 pixel = param_1;
    spvUnsafeArray<float4, 3> around = param_2;
    float2 param_3 = uv;
    float2 param_4 = pixel;
    spvUnsafeArray<float4, 3> param_5 = around;
    float4 param_6 = float4(0.0);
    out.finalColor = SMAABlendingWeightCalculationPS(param_3, param_4, param_5, edges, edgesSmplr, area, areaSmplr, search, searchSmplr, param_6, _152);
    return out;
}
