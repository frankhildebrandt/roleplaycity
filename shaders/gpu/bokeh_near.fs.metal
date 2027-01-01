#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

// Implementation of signed integer mod accurate to SPIR-V specification
template<typename Tx, typename Ty>
inline Tx spvSMod(Tx x, Ty y)
{
    Tx remainder = x - y * (x / y);
    return select(Tx(remainder + y), remainder, remainder == 0 || (x >= 0) == (y >= 0));
}

struct Draw
{
    float reach;
    float squeeze;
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
float2 ovalStep(thread const float2& size, thread float2& fragTexCoord, constant Draw& _61)
{
    float2 aside = (((fragTexCoord * 2.0) - float2(1.0)) * size) / float2(length(size));
    return (aside * _61.squeeze) * 0.616441428661346435546875;
}

static inline __attribute__((always_inline))
float searched(constant Draw& _61, thread float4& gl_FragCoord, texture2d<float> tiles, sampler tilesSmplr)
{
    int2 tile = int2(gl_FragCoord.xy) / int2(16);
    int2 last = int2(tiles.get_width(), tiles.get_height()) - int2(1);
    float blur = 0.0;
    for (int i = 0; i < 9; i++)
    {
        blur = fast::max(blur, tiles.read(uint2(clamp((tile + int2(spvSMod(i, 3), i / 3)) - int2(1), int2(0), last)), 0).x);
    }
    return _61.reach * blur;
}

static inline __attribute__((always_inline))
float2 ringPoint(thread const int& ring, thread const int& i, thread const int& rings)
{
    float angle = (6.283185482025146484375 * (float(i) + (0.5 * float(ring & 1)))) / float(6 * ring);
    return (float2(cos(angle), sin(angle)) * float(ring)) / float2(float(rings));
}

static inline __attribute__((always_inline))
float2 renderUV(thread float2& uv)
{
    uv.y = 1.0 - uv.y;
    return uv;
}

static inline __attribute__((always_inline))
float4 layerAt(thread float2& offset, thread const float2& oval, thread const float2& size, thread float2& fragTexCoord, texture2d<float> layer, sampler layerSmplr)
{
    offset -= (oval * dot(offset, oval));
    float2 param = fragTexCoord + (offset / size);
    float2 _120 = renderUV(param);
    return layer.sample(layerSmplr, _120, level(0.0));
}

fragment rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Draw& _61 [[buffer(0)]], texture2d<float> layer [[texture(0)]], texture2d<float> tiles [[texture(1)]], sampler layerSmplr [[sampler(0)]], sampler tilesSmplr [[sampler(1)]], float4 gl_FragCoord [[position]])
{
    rpc_main_out out = {};
    float2 size = float2(int2(layer.get_width(), layer.get_height()));
    float2 param = size;
    float2 oval = ovalStep(param, in.fragTexCoord, _61);
    float widest = searched(_61, gl_FragCoord, tiles, tilesSmplr);
    if (widest < 0.25)
    {
        out.finalColor = float4(0.0);
        return out;
    }
    float4 sum = float4(0.0);
    float known = 0.0;
    float2 _228;
    for (int ring = 0; ring <= 3; ring++)
    {
        for (int i = 0; i < max(1, (6 * ring)); i++)
        {
            if (ring == 0)
            {
                _228 = float2(0.0);
            }
            else
            {
                int param_1 = ring;
                int param_2 = i;
                int param_3 = 3;
                _228 = ringPoint(param_1, param_2, param_3) * widest;
            }
            float2 offset = _228;
            float2 param_4 = offset;
            float2 param_5 = oval;
            float2 param_6 = size;
            float4 _249 = layerAt(param_4, param_5, param_6, in.fragTexCoord, layer, layerSmplr);
            float4 tap = _249;
            if (tap.w > 1.5)
            {
                continue;
            }
            known += 1.0;
            float radius = _61.reach * fast::max(-tap.w, 0.0);
            float weight = fast::clamp((radius - length(offset)) + 1.0, 0.0, 1.0) * smoothstep(0.25, 1.0, radius);
            sum += (float4(tap.xyz, 1.0) * ((weight * fast::max(widest * widest, 1.0)) / fast::max(radius * radius, 1.0)));
        }
    }
    sum /= float4(fast::max(known, 9.25));
    out.finalColor = sum / float4(fast::max(sum.w, 1.0));
    return out;
}
