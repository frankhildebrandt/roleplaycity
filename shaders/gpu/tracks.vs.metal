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

struct Marks
{
    float4 marks[1];
};

constant spvUnsafeArray<float4, 5> _898 = spvUnsafeArray<float4, 5>({ float4(-0.959999978542327880859375, 0.2800000011920928955078125, 0.12080000340938568115234375, 1.0887000560760498046875), float4(-0.998899996280670166015625, -0.0478000007569789886474609375, 0.19040000438690185546875, 1.36670005321502685546875), float4(-0.71619999408721923828125, 0.697899997234344482421875, 0.3307000100612640380859375, 1.8011000156402587890625), float4(-0.8931000232696533203125, -0.4499000012874603271484375, 0.50269997119903564453125, 2.2205998897552490234375), float4(-0.28799998760223388671875, 0.95759999752044677734375, 0.757000029087066650390625, 2.725100040435791015625) });
constant spvUnsafeArray<float2, 5> _912 = spvUnsafeArray<float2, 5>({ float2(0.4199999868869781494140625, 0.1599999964237213134765625), float2(0.23999999463558197021484375, 0.17000000178813934326171875), float2(0.0599999986588954925537109375, 0.2700000107288360595703125), float2(0.0, 0.189999997615814208984375), float2(0.0, 0.119999997317790985107421875) });

struct rpc_main_out
{
    float2 spot [[user(locn0)]];
    float3 ray [[user(locn1)]];
    float4 form [[user(locn2)]];
    float4 lie [[user(locn3)]];
    float away [[user(locn4)]];
    float2 middle [[user(locn5)]];
    float amount [[user(locn6)]];
    float falloff [[user(locn7)]];
    float4 gl_Position [[position]];
    float gl_ClipDistance [[clip_distance]] [1];
    float gl_ClipDistance_0 [[user(clip0)]];
};

static inline __attribute__((always_inline))
float surfCycle(thread const float2& p, thread const float& offshore, constant Frame& _94)
{
    float bend = (0.300000011920928955078125 * sin((0.01750000007450580596923828125 * p.x) + (1.2999999523162841796875 * sin(0.01200000010430812835693359375 * p.y)))) + (0.23999999463558197021484375 * sin((0.0243999995291233062744140625 * p.y) - (0.010300000198185443878173828125 * p.x)));
    return ((_94.time / 7.400000095367431640625) + ((2.4100000858306884765625 * (sqrt(offshore + 2.0) - 1.414000034332275390625)) / 7.400000095367431640625)) + bend;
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
    float _188;
    if (lag > 0.0)
    {
        _188 = sqrt(aside2 + chord2);
    }
    else
    {
        _188 = _distance;
    }
    float nearest = _188;
    float param = (spot.w - lag) / 90.0;
    float _207 = ease(param);
    float param_1 = nearest / spot.z;
    return ((way.w * _207) * fast::max(1.0 - ((lag + way.z) / 240.0), 0.0)) * withinFront(param_1).y;
}

static inline __attribute__((always_inline))
void crossCells(thread const int& count, thread const float2& place, thread float4& air, thread float& storms, constant Frame& _94)
{
    for (int i = 0; i < count; i++)
    {
        float4 spot = _94.front[3 * i];
        float4 way = _94.front[(3 * i) + 1];
        float2 from = place - spot.xy;
        float _distance = length(from);
        if (_distance > ((1.60000002384185791015625 * spot.z) + (240.0 * length(way.xy))))
        {
            continue;
        }
        float param = _distance / spot.z;
        float4 share = _94.front[(3 * i) + 2] * withinFront(param);
        float4 param_1 = spot;
        float4 param_2 = way;
        float2 param_3 = from;
        float param_4 = _distance;
        air = fast::max(air, float4(share.xyz, frontMoisture(param_1, param_2, param_3, param_4)));
        storms = fast::max(storms, share.w);
    }
}

static inline __attribute__((always_inline))
float4 weatherAtSea(thread const float2& place, constant Frame& _94)
{
    float4 air = _94.seaWeather;
    float storms = 0.0;
    int param = _94.seaFronts;
    float2 param_1 = place;
    float4 param_2 = air;
    float param_3 = storms;
    crossCells(param, param_1, param_2, param_3, _94);
    air = param_2;
    storms = param_3;
    return air;
}

static inline __attribute__((always_inline))
float2 seaState(thread const float4& air)
{
    float swell = ((0.3300000131130218505859375 + (0.20000000298023223876953125 * air.x)) + (0.319999992847442626953125 * air.y)) + (0.1500000059604644775390625 * air.w);
    float wind = (0.12999999523162841796875 + ((0.3400000035762786865234375 * air.x) * (1.0 - (0.64999997615814208984375 * air.z)))) + (0.63999998569488525390625 * air.y);
    return fast::clamp(float2(swell, wind), float2(0.0), float2(1.0));
}

static inline __attribute__((always_inline))
float surfTop(thread const float4& air, thread const float& exposure)
{
    float4 param = air;
    return mix(0.100000001490116119384765625, 0.579999983310699462890625, seaState(param).x) * exposure;
}

static inline __attribute__((always_inline))
float2 surfShift(thread const float& number)
{
    return fract(float2(0.3718999922275543212890625, 0.213699996471405029296875) * number);
}

static inline __attribute__((always_inline))
float surfStrength(thread const float& number)
{
    return 0.63999998569488525390625 + ((0.36000001430511474609375 * sin(2.400000095367431640625 * number)) * sin((0.769999980926513671875 * number) + 1.0));
}

static inline __attribute__((always_inline))
float surfPeak(thread const float& number, thread const float& top, thread const float3& cloud)
{
    float lobes = (0.60000002384185791015625 * ((0.7200000286102294921875 * cloud.x) + (0.2800000011920928955078125 * cloud.y))) + (0.4000000059604644775390625 * cloud.z);
    float param = number;
    return (top * surfStrength(param)) * (0.1500000059604644775390625 + (1.75 * lobes));
}

static inline __attribute__((always_inline))
bool washed(thread const float3& place, thread const float& above, thread const float& exposure, thread const float& age, constant Frame& _94, texture2d<float> noiseMap, sampler noiseMapSmplr)
{
    if (exposure <= 0.0)
    {
        return false;
    }
    float2 param = place.xz;
    float param_1 = 0.0;
    float cycle = surfCycle(param, param_1, _94);
    float number = floor(cycle);
    float2 param_2 = place.xz;
    float4 param_3 = weatherAtSea(param_2, _94);
    float param_4 = exposure;
    float top = surfTop(param_3, param_4);
    int waves = int(fast::min((age / 7.400000095367431640625) + 1.0, 12.0));
    float3 cloud;
    cloud.x = noiseMap.sample(noiseMapSmplr, fract(place.xz * 0.0130000002682209014892578125), level(0.0)).w;
    for (int i = 0; i <= waves; i++)
    {
        float wave = number - float(i);
        float since = (cycle - wave) - 0.540000021457672119140625;
        bool _551 = since < 0.0;
        bool _559;
        if (!_551)
        {
            _559 = since > (age / 7.400000095367431640625);
        }
        else
        {
            _559 = _551;
        }
        if (_559)
        {
            continue;
        }
        float param_5 = wave;
        float2 shift = surfShift(param_5);
        cloud.y = noiseMap.sample(noiseMapSmplr, (fract(place.xz * 0.0430000014603137969970703125) + shift), level(0.0)).x;
        cloud.z = noiseMap.sample(noiseMapSmplr, (fract(place.xz * 0.010999999940395355224609375) - shift), level(0.0)).x;
        float param_6 = wave;
        float param_7 = top;
        float3 param_8 = cloud;
        if (surfPeak(param_6, param_7, param_8) > above)
        {
            return true;
        }
    }
    return false;
}

vertex rpc_main_out rpc_main(constant Frame& _94 [[buffer(0)]], const device Marks& _610 [[buffer(1)]], texture2d<float> noiseMap [[texture(0)]], sampler noiseMapSmplr [[sampler(0)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])
{
    rpc_main_out out = {};
    float4 weather = _94.weatherHere;
    float thunder = _94.storm.w;
    float4 place = _610.marks[4 * int(gl_InstanceIndex)];
    float4 look = _610.marks[(4 * int(gl_InstanceIndex)) + 1];
    float4 state = _610.marks[(4 * int(gl_InstanceIndex)) + 2];
    float4 water = _610.marks[(4 * int(gl_InstanceIndex)) + 3];
    float age = _94.time - state.w;
    float rest = 1.0 - fast::clamp(age / fast::max(state.z, 0.001000000047497451305389404296875), 0.0, 1.0);
    out.amount = state.y * (1.0 - smoothstep(24.0, 32.0, length(place.xyz - float3(_94.eye))));
    out.falloff = water.w;
    if (look.w == 1.0)
    {
        out.amount *= (rest * (1.0 - (water.z * smoothstep(0.100000001490116119384765625, 0.449999988079071044921875, weather.w))));
    }
    else
    {
        out.amount *= smoothstep(0.0, 0.300000011920928955078125, rest);
    }
    bool _693 = age < 0.0;
    bool _699;
    if (!_693)
    {
        _699 = out.amount <= 0.0;
    }
    else
    {
        _699 = _693;
    }
    bool _715;
    if (!_699)
    {
        float3 param = place.xyz;
        float param_1 = water.x;
        float param_2 = water.y;
        float param_3 = age;
        _715 = washed(param, param_1, param_2, param_3, _94, noiseMap, noiseMapSmplr);
    }
    else
    {
        _715 = _699;
    }
    if (_715)
    {
        out.gl_Position = float4(2.0, 2.0, 2.0, 1.0);
        out.gl_ClipDistance[0] = 1.0;
        out.middle = float2(0.0);
        out.spot = float2(0.0);
        out.ray = float3(0.0);
        out.away = 1.0;
        out.lie = float4(0.0);
        out.form = float4(0.0);
        out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
        return out;
    }
    float rim = (look.w == 0.0) ? 0.0350000001490116119384765625 : 0.0040000001899898052215576171875;
    float2 corner = (float2(float(int(gl_VertexIndex) & 1), float(int(gl_VertexIndex) >> 1)) * 2.0) - float2(1.0);
    out.spot = corner * ((float2(look.x, abs(look.y)) * 0.5) + float2((look.z == 2.0) ? 0.0 : rim, rim));
    float2 forward = -float2(sin(place.w), cos(place.w));
    float2 right = float2(-forward.y, forward.x);
    out.middle = place.xz - float2(_94.eye[0], _94.eye[2]);
    out.form = look;
    out.lie = float4(forward, place.y - _94.eye[1u], state.x);
    float2 at = (out.middle + (forward * out.spot.x)) + (right * out.spot.y);
    out.ray = float3(at.x, out.lie.z + (state.x * out.spot.x), at.y);
    out.away = dot(float3(_94.viewProjection[0].w, _94.viewProjection[1].w, _94.viewProjection[2].w), out.ray);
    if (look.y < 0.0)
    {
        out.spot.y = -out.spot.y;
    }
    out.gl_Position = _94.viewProjection * float4((out.ray + float3(_94.eye)) - float3(_94.origin), 1.0);
    out.gl_ClipDistance[0] = 1.0;
    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
    return out;
}
