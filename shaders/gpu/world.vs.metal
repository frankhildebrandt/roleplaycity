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

// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()
template<typename Tx, typename Ty>
inline Tx mod(Tx x, Ty y)
{
    return x - y * floor(x / y);
}

// Implementation of signed integer mod accurate to SPIR-V specification
template<typename Tx, typename Ty>
inline Tx spvSMod(Tx x, Ty y)
{
    Tx remainder = x - y * (x / y);
    return select(Tx(remainder + y), remainder, remainder == 0 || (x >= 0) == (y >= 0));
}

// Implementation of the GLSL degrees() function
template<typename T>
inline T degrees(T r)
{
    return r * T(57.2957795131);
}

struct Surf
{
    float height;
    float slope;
    float broken;
    float phase;
    float front;
};

struct Sway
{
    float3 shift;
    float3 lean;
    float3 across;
};

struct Card
{
    float3 middle;
    float3 side;
    float3 up;
    float3 view;
    float height;
};

struct Flake
{
    float3 point;
    float3 facing;
    float3 along;
    float size;
    float cover;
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

struct Draw
{
    float4x4 model;
    int surface;
    float4x4 formerModel;
    float4 placement[128];
};

constant spvUnsafeArray<float4, 5> _804 = spvUnsafeArray<float4, 5>({ float4(-0.959999978542327880859375, 0.2800000011920928955078125, 0.12080000340938568115234375, 1.0887000560760498046875), float4(-0.998899996280670166015625, -0.0478000007569789886474609375, 0.19040000438690185546875, 1.36670005321502685546875), float4(-0.71619999408721923828125, 0.697899997234344482421875, 0.3307000100612640380859375, 1.8011000156402587890625), float4(-0.8931000232696533203125, -0.4499000012874603271484375, 0.50269997119903564453125, 2.2205998897552490234375), float4(-0.28799998760223388671875, 0.95759999752044677734375, 0.757000029087066650390625, 2.725100040435791015625) });
constant spvUnsafeArray<float2, 5> _825 = spvUnsafeArray<float2, 5>({ float2(0.4199999868869781494140625, 0.1599999964237213134765625), float2(0.23999999463558197021484375, 0.17000000178813934326171875), float2(0.0599999986588954925537109375, 0.2700000107288360595703125), float2(0.0, 0.189999997615814208984375), float2(0.0, 0.119999997317790985107421875) });
constant spvUnsafeArray<float, 16> _4300 = spvUnsafeArray<float, 16>({ 0.550000011920928955078125, 0.5, 0.800000011920928955078125, 0.3300000131130218505859375, 0.2800000011920928955078125, 0.62000000476837158203125, 0.4199999868869781494140625, 0.5, 0.5, 0.4199999868869781494140625, 0.62000000476837158203125, 0.699999988079071044921875, 0.449999988079071044921875, 0.550000011920928955078125, 0.12999999523162841796875, 0.800000011920928955078125 });
constant spvUnsafeArray<float, 16> _4301 = spvUnsafeArray<float, 16>({ 0.0, 0.01200000010430812835693359375, 0.02999999932944774627685546875, 0.0, 0.039999999105930328369140625, 0.0, 0.0, 0.0, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0 });

struct rpc_main_out
{
    float3 offset [[user(locn0)]];
    float3 normal [[user(locn1)]];
    float4 tint [[user(locn2)]];
    float2 uv [[user(locn3)]];
    float2 secondary [[user(locn4)]];
    float lodStep [[user(locn5)]];
    float3 rest [[user(locn6)]];
    float3 weathered [[user(locn7)]];
    float3 former [[user(locn8)]];
    float4 gl_Position [[position]];
    float gl_ClipDistance [[clip_distance]] [1];
    float gl_ClipDistance_0 [[user(clip0)]];
};

struct rpc_main_in
{
    float3 vertexPosition [[attribute(0)]];
    float2 vertexTexCoord [[attribute(1)]];
    float3 vertexNormal [[attribute(2)]];
    float4 vertexColor [[attribute(3)]];
    float2 vertexTexCoord2 [[attribute(5)]];
};

static inline __attribute__((always_inline))
float cold(constant Frame& _306)
{
    return fast::clamp(12.0 * _306.snow, 0.0, 1.0);
}

static inline __attribute__((always_inline))
bool flaky(thread const float& seed, constant Frame& _306)
{
    return seed < cold(_306);
}

static inline __attribute__((always_inline))
float gustPhase(thread const float2& place, thread const float& seconds)
{
    return dot(place, float2(0.0439999997615814208984375, -0.0130000002682209014892578125)) + (1.4900000095367431640625 * seconds);
}

static inline __attribute__((always_inline))
float gust(thread const float& phase, thread const float& seconds)
{
    return (0.64999997615814208984375 + (0.2199999988079071044921875 * sin(phase))) + (0.12999999523162841796875 * sin((1.730000019073486328125 * phase) - (0.800000011920928955078125 * seconds)));
}

static inline __attribute__((always_inline))
float breeze(constant Frame& _306)
{
    return ((0.319999992847442626953125 + (0.25 * _306.weatherHere.x)) + (0.430000007152557373046875 * _306.weatherHere.y)) + (0.550000011920928955078125 * _306.storm.w);
}

static inline __attribute__((always_inline))
float3 flake(thread float2& corner, constant Frame& _306, thread float3& vertexPosition, thread float2& vertexTexCoord2, thread float2& vertexTexCoord)
{
    float seed = vertexTexCoord2.y;
    float turn = 6.283199787139892578125 * fract(37.0 * vertexTexCoord2.x);
    float height = fract(vertexTexCoord2.x - (_306.time * (0.104999996721744537353515625 + (0.04500000178813934326171875 * seed)))) * 11.0;
    float2 param = vertexPosition.xz;
    float param_1 = _306.time;
    float param_2 = gustPhase(param, param_1);
    float param_3 = _306.time;
    float strong = gust(param_2, param_3);
    float3 point = vertexPosition + float3(0.0, height, 0.0);
    float3 _2033 = point;
    float2 _2035 = _2033.xz + ((float2(-0.959999978542327880859375, 0.2800000011920928955078125) * (0.1500000059604644775390625 + ((0.449999988079071044921875 * breeze(_306)) * strong))) * height);
    point.x = _2035.x;
    point.z = _2035.y;
    float3 _2058 = point;
    float2 _2060 = _2058.xz + (float2(sin((1.2999999523162841796875 * _306.time) + turn), cos(((1.7000000476837158203125 * _306.time) * (0.699999988079071044921875 + (0.60000002384185791015625 * seed))) + turn)) * 0.1599999964237213134765625);
    point.x = _2060.x;
    point.z = _2060.y;
    float3 toward = float3(_306.eye) - point;
    float away = fast::max(length(toward), 0.0500000007450580596923828125);
    float3 right = fast::normalize(float3(toward.z, 0.0, -toward.x) + float3(9.9999997473787516355514526367188e-05));
    float3 up = cross(toward / float3(away), right);
    corner = float2(1.73205077648162841796875 * vertexTexCoord.x, (3.0 * vertexTexCoord.y) - 1.0);
    float radius = (0.007000000216066837310791015625 + (0.008000000379979610443115234375 * fract(91.0 * seed))) + (0.0010999999940395355224609375 * away);
    return (point + (((right * corner.x) + (up * corner.y)) * radius)) - float3(_306.origin);
}

static inline __attribute__((always_inline))
float3 raindrop(constant Frame& _306, thread float3& vertexPosition, thread float2& vertexTexCoord2, thread float2& vertexTexCoord)
{
    float3 point = vertexPosition;
    float2 lateral = float2(_306.eye[0], _306.eye[2]) - point.xz;
    float distanceXZ = fast::max(length(lateral), 0.0500000007450580596923828125);
    float seed = vertexTexCoord2.y;
    float height = fract(vertexTexCoord2.x - (_306.time * (0.670000016689300537109375 + (0.180000007152557373046875 * seed)))) * 11.0;
    height += ((vertexTexCoord.y * (0.14000000059604644775390625 + (0.12999999523162841796875 * seed))) * (1.0 + (1.10000002384185791015625 * _306.storm.w)));
    point.y += height;
    float2 param = point.xz;
    float param_1 = _306.time;
    float param_2 = gustPhase(param, param_1);
    float param_3 = _306.time;
    float tilt = 0.088500000536441802978515625 + ((0.300000011920928955078125 * _306.storm.w) * gust(param_2, param_3));
    float3 _2206 = point;
    float2 _2208 = _2206.xz + ((float2(-0.959999978542327880859375, 0.2800000011920928955078125) * tilt) * height);
    point.x = _2208.x;
    point.z = _2208.y;
    float2 right = float2(lateral.y, -lateral.x) / float2(distanceXZ);
    float3 _2237 = point;
    float2 _2239 = _2237.xz + (((right * vertexTexCoord.x) * (0.00200000009499490261077880859375 + (0.00069999997504055500030517578125 * distanceXZ))) * (1.0 + (0.60000002384185791015625 * _306.storm.w)));
    point.x = _2239.x;
    point.z = _2239.y;
    return point - float3(_306.origin);
}

static inline __attribute__((always_inline))
float4 placedRotation(constant Draw& _658, thread uint& gl_InstanceIndex)
{
    float4 q = _658.placement[(2 * int(gl_InstanceIndex)) + 1];
    if (abs(q.x) >= 2.0)
    {
        q.x = 0.0;
    }
    return q;
}

static inline __attribute__((always_inline))
float3 turn(thread const float3& point, thread const float4& q)
{
    return point + (cross(q.xyz, cross(q.xyz, point) + (point * q.w)) * 2.0);
}

static inline __attribute__((always_inline))
float3 placedPosition(constant Frame& _306, constant Draw& _658, thread uint& gl_InstanceIndex, thread float3& vertexPosition)
{
    if (_658.surface != 12)
    {
        return float3((_658.model * float4(vertexPosition, 1.0)).xyz);
    }
    float4 place = _658.placement[2 * int(gl_InstanceIndex)];
    float4 rotation = placedRotation(_658, gl_InstanceIndex);
    float3 param = vertexPosition;
    float4 param_1 = rotation;
    return (place.xyz - float3(_306.origin)) + (turn(param, param_1) * place.w);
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
    float _400;
    if (lag > 0.0)
    {
        _400 = sqrt(aside2 + chord2);
    }
    else
    {
        _400 = _distance;
    }
    float nearest = _400;
    float param = (spot.w - lag) / 90.0;
    float _419 = ease(param);
    float param_1 = nearest / spot.z;
    return ((way.w * _419) * fast::max(1.0 - ((lag + way.z) / 240.0), 0.0)) * withinFront(param_1).y;
}

static inline __attribute__((always_inline))
void crossCells(thread const int& count, thread const float2& place, thread float4& air, thread float& storms, constant Frame& _306)
{
    for (int i = 0; i < count; i++)
    {
        float4 spot = _306.front[3 * i];
        float4 way = _306.front[(3 * i) + 1];
        float2 from = place - spot.xy;
        float _distance = length(from);
        if (_distance > ((1.60000002384185791015625 * spot.z) + (240.0 * length(way.xy))))
        {
            continue;
        }
        float param = _distance / spot.z;
        float4 share = _306.front[(3 * i) + 2] * withinFront(param);
        float4 param_1 = spot;
        float4 param_2 = way;
        float2 param_3 = from;
        float param_4 = _distance;
        air = fast::max(air, float4(share.xyz, frontMoisture(param_1, param_2, param_3, param_4)));
        storms = fast::max(storms, share.w);
    }
}

static inline __attribute__((always_inline))
float4 weatherAtSea(thread const float2& place, constant Frame& _306)
{
    float4 air = _306.seaWeather;
    float storms = 0.0;
    int param = _306.seaFronts;
    float2 param_1 = place;
    float4 param_2 = air;
    float param_3 = storms;
    crossCells(param, param_1, param_2, param_3, _306);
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
float3 openWaves(thread const float2& p, thread const float2& state, thread const float& pixel, constant Frame& _306)
{
    float3 sum = float3(0.0);
    for (int i = 0; i < 5; i++)
    {
        float4 wave = _804[i];
        float height = dot(_825[i], state) * (1.0 - smoothstep(0.699999988079071044921875, 2.2000000476837158203125, wave.z * pixel));
        float phase = (wave.z * dot(wave.xy, p)) - (wave.w * _306.time);
        float peak = (0.89999997615814208984375 * height) * wave.z;
        sum.x += (height * (cos(phase) + (peak * cos(2.0 * phase))));
        float3 _894 = sum;
        float2 _896 = _894.yz - (wave.xy * ((height * wave.z) * (sin(phase) + ((2.0 * peak) * sin(2.0 * phase)))));
        sum.y = _896.x;
        sum.z = _896.y;
    }
    return sum;
}

static inline __attribute__((always_inline))
float openShare(thread const float& offshore)
{
    return mix(0.100000001490116119384765625, 1.0, smoothstep(35.0, 170.0, offshore)) * smoothstep(1.0, 26.0, offshore);
}

static inline __attribute__((always_inline))
float surfPower(thread const float& swell, thread const float& exposure)
{
    return mix(0.0199999995529651641845703125, 1.2999999523162841796875, swell) * exposure;
}

static inline __attribute__((always_inline))
float surfCycle(thread const float2& p, thread const float& offshore, constant Frame& _306)
{
    float bend = (0.300000011920928955078125 * sin((0.01750000007450580596923828125 * p.x) + (1.2999999523162841796875 * sin(0.01200000010430812835693359375 * p.y)))) + (0.23999999463558197021484375 * sin((0.0243999995291233062744140625 * p.y) - (0.010300000198185443878173828125 * p.x)));
    return ((_306.time / 7.400000095367431640625) + ((2.4100000858306884765625 * (sqrt(offshore + 2.0) - 1.414000034332275390625)) / 7.400000095367431640625)) + bend;
}

static inline __attribute__((always_inline))
float surfStrength(thread const float& number)
{
    return 0.63999998569488525390625 + ((0.36000001430511474609375 * sin(2.400000095367431640625 * number)) * sin((0.769999980926513671875 * number) + 1.0));
}

static inline __attribute__((always_inline))
Surf shoreWave(thread const float2& p, thread const float& offshore, thread const float& power, constant Frame& _306)
{
    float2 param = p;
    float param_1 = offshore;
    float cycle = surfCycle(param, param_1, _306);
    float number = floor(cycle);
    float phase = cycle - number;
    float along = 0.7799999713897705078125 + (0.2199999988079071044921875 * sin(dot(p, float2(0.041000001132488250732421875, 0.032999999821186065673828125)) + (1.89999997615814208984375 * number)));
    float swell = (power * (1.0 + (0.3499999940395355224609375 * exp((-0.039999999105930328369140625) * offshore)))) * (1.0 - smoothstep(90.0, 205.0, offshore));
    float param_2 = number;
    float wanted = (swell * surfStrength(param_2)) * along;
    float limit = (0.0599999986588954925537109375 * offshore) + 0.0500000007450580596923828125;
    float height = (wanted * limit) / sqrt(sqrt((((wanted * wanted) * wanted) * wanted) + (((limit * limit) * limit) * limit)));
    float mean = ((0.5 * swell) * limit) / sqrt(((0.25 * swell) * swell) + (limit * limit));
    float front = mix(0.189999997615814208984375, 0.439999997615814208984375, smoothstep(8.0, 70.0, offshore));
    float _1070;
    if (phase < front)
    {
        _1070 = phase / front;
    }
    else
    {
        _1070 = (1.0 - phase) / (1.0 - front);
    }
    float u = _1070;
    float rise = (u * u) * (3.0 - (2.0 * u));
    float steep = (6.0 * u) * (1.0 - u);
    float _1101;
    if (phase < front)
    {
        _1101 = 1.0 / front;
    }
    else
    {
        _1101 = (-1.0) / (1.0 - front);
    }
    steep *= _1101;
    float slope = (((((-2.0) * height) * rise) * steep) * 1.20500004291534423828125) / (7.400000095367431640625 * sqrt(offshore + 2.0));
    return Surf{ ((height * rise) * rise) - (0.300000011920928955078125 * mean), slope, smoothstep(0.800000011920928955078125, 1.25, wanted / limit), phase, front };
}

static inline __attribute__((always_inline))
float seaHeight(thread const float2& p, thread const float& offshore, thread const float& exposure, thread const float& distanceToEye, constant Frame& _306)
{
    float _1173;
    if (_306.fogDistance > 0.0)
    {
        _1173 = _306.fogDistance;
    }
    else
    {
        _1173 = 3140.0;
    }
    float reach = 0.039999999105930328369140625 * _1173;
    float share = 1.0 - smoothstep(0.550000011920928955078125 * reach, reach, distanceToEye);
    if (share <= 0.0)
    {
        return 0.0;
    }
    float2 param = p;
    float4 param_1 = weatherAtSea(param, _306);
    float2 state = seaState(param_1);
    float2 param_2 = p;
    float2 param_3 = state;
    float param_4 = 0.0;
    float param_5 = offshore;
    float open = (openWaves(param_2, param_3, param_4, _306).x * exposure) * openShare(param_5);
    float param_6 = state.x;
    float param_7 = exposure;
    float2 param_8 = p;
    float param_9 = offshore;
    float param_10 = surfPower(param_6, param_7);
    return share * (open + shoreWave(param_8, param_9, param_10, _306).height);
}

static inline __attribute__((always_inline))
Card cardFacing(thread const float3& point, thread const float3& shape, thread const float& corner, thread const float3& toward)
{
    Card card;
    card.height = shape.x;
    card.middle = point + float3(0.0, (0.4900000095367431640625 - corner) * shape.x, 0.0);
    float3 dir = fast::normalize(toward);
    float level0 = length(dir.xz);
    float3 _1783;
    if (level0 > 0.001000000047497451305389404296875)
    {
        _1783 = float3(dir.z, 0.0, -dir.x) / float3(level0);
    }
    else
    {
        _1783 = float3(1.0, 0.0, 0.0);
    }
    card.side = _1783;
    card.up = cross(dir, card.side);
    float around = precise::atan2(dir.x, dir.z) - shape.y;
    float above = degrees(asin(fast::clamp(dir.y, 0.0, 1.0)));
    float _1827;
    if (above < 30.0)
    {
        _1827 = above / 30.0;
    }
    else
    {
        _1827 = 0.5 + (above / 60.0);
    }
    card.view = float3(fract(around / 6.283185482025146484375) * 8.0, _1827, shape.z);
    return card;
}

static inline __attribute__((always_inline))
float3 cardCorner(thread const Card& card, thread const float2& corner)
{
    float2 at = ((corner - float2(0.5)) * float2(0.660000026226043701171875, 1.13999998569488525390625)) * card.height;
    return (card.middle + (card.side * at.x)) + (card.up * at.y);
}

static inline __attribute__((always_inline))
float3 foliageTone(thread const float2& root)
{
    float2 wave = float2(sin((1.2999999523162841796875 * root.x) + (0.699999988079071044921875 * root.y)), sin((0.89999997615814208984375 * root.x) - (1.7000000476837158203125 * root.y)));
    return (float3(1.0) + (float3(0.0900000035762786865234375, 0.07999999821186065673828125, 0.0599999986588954925537109375) * wave.x)) + (float3(0.039999999105930328369140625, 0.0, -0.039999999105930328369140625) * wave.y);
}

static inline __attribute__((always_inline))
float dice(thread const float& seed)
{
    return fract(sin(seed) * 4375.85009765625);
}

static inline __attribute__((always_inline))
Flake moteAt(thread const float& n, constant Frame& _306, thread float3& vertexPosition, thread float2& vertexTexCoord2, thread float3& vertexNormal)
{
    float param = n;
    float cycle = 8.0 + (5.0 * dice(param));
    float age = fract((_306.time / cycle) + vertexTexCoord2.x);
    float3 point = vertexPosition - float3(_306.origin);
    float3 _3130 = point;
    float2 _3132 = _3130.xz + (float2(-0.959999978542327880859375, 0.2800000011920928955078125) * ((vertexNormal.y * age) * fast::min(0.4000000059604644775390625 + breeze(_306), 1.0)));
    point.x = _3132.x;
    point.z = _3132.y;
    point.y += ((vertexNormal.x + (vertexNormal.z * age)) + (0.100000001490116119384765625 * sin((6.283199787139892578125 * age) + n)));
    float3 view = (float3(_306.eye) - float3(_306.origin)) - point;
    float3 facing = view / float3(fast::max(length(view), 0.0500000007450580596923828125));
    float dry = 1.0 - smoothstep(0.0500000007450580596923828125, 0.300000011920928955078125, fast::max(_306.weatherHere.y, _306.weatherHere.w));
    float fade = (smoothstep(0.0, 0.20000000298023223876953125, age) * smoothstep(1.0, 0.800000011920928955078125, age)) * smoothstep(0.5, 1.2999999523162841796875, length(view));
    float param_1 = n + 1.7000000476837158203125;
    return Flake{ point, facing, fast::normalize(float3(facing.z, 0.0, -facing.x)), 0.007000000216066837310791015625 + (0.006000000052154064178466796875 * dice(param_1)), dry * fade };
}

static inline __attribute__((always_inline))
float carried(thread const float2& place, thread const float& now, thread const float& seconds)
{
    float then = now - seconds;
    float2 param = place;
    float param_1 = then;
    float2 param_2 = place;
    float param_3 = now;
    float2 phase = float2(gustPhase(param, param_1), gustPhase(param_2, param_3));
    float2 slow = cos(phase);
    float2 quick = cos((phase * 1.730000019073486328125) - (float2(then, now) * 0.800000011920928955078125));
    return ((0.64999997615814208984375 * seconds) + (0.14765100181102752685546875 * (slow.x - slow.y))) + (0.073128201067447662353515625 * (quick.x - quick.y));
}

static inline __attribute__((always_inline))
float3 slid(thread const float& seconds, thread const float& pace, thread float& lift, constant Frame& _306, thread float3& vertexPosition, thread float3& vertexNormal)
{
    float2 param = vertexPosition.xz;
    float param_1 = _306.time;
    float param_2 = seconds;
    float reach = ((breeze(_306) * (0.5 + (0.89999997615814208984375 * breeze(_306)))) * carried(param, param_1, param_2)) / pace;
    float way = pace * (reach - (sin(6.283199787139892578125 * reach) / 6.283199787139892578125));
    float run = vertexNormal.y;
    lift = (0.5 * (1.0 - cos(6.283199787139892578125 * reach))) * smoothstep(0.0, 0.5, run - way);
    way = fast::min(way, run);
    return float3((-0.959999978542327880859375) * way, (vertexNormal.z * way) / fast::max(run, 0.00999999977648258209228515625), 0.2800000011920928955078125 * way);
}

static inline __attribute__((always_inline))
float awake(thread const float& rank, constant Frame& _306)
{
    return smoothstep(rank - 0.0599999986588954925537109375, rank + 0.0599999986588954925537109375, 0.2199999988079071044921875 + (0.699999988079071044921875 * fast::min(breeze(_306), 1.0)));
}

static inline __attribute__((always_inline))
Flake leafAt(thread const float& n, thread const bool& paper, constant Frame& _306, thread float3& vertexPosition, thread float2& vertexTexCoord2, thread float3& vertexNormal)
{
    float param = n;
    float sink = 0.800000011920928955078125 + (0.3499999940395355224609375 * dice(param));
    float descent = vertexNormal.x / sink;
    float cycle = descent + (paper ? 60.0 : 16.0);
    float age = fract((_306.time / cycle) + vertexTexCoord2.x) * cycle;
    float left = fast::max(descent - age, 0.0) * sink;
    float soak = fast::max(_306.weatherHere.y, _306.weatherHere.w);
    float param_1 = n + 1.7000000476837158203125;
    float limit = 0.14000000059604644775390625 + (0.4000000059604644775390625 * dice(param_1));
    float lift = 0.0;
    bool stuck = soak > limit;
    float param_2 = n + 2.900000095367431640625;
    float param_3 = fast::max(age - descent, 0.0);
    float param_4 = 0.699999988079071044921875 + (0.5 * dice(param_2));
    float param_5 = lift;
    float3 _2921 = slid(param_3, param_4, param_5, _306, vertexPosition, vertexNormal);
    lift = param_5;
    float3 way = _2921;
    if (stuck)
    {
        float param_6 = n + 2.900000095367431640625;
        way = float3((-0.959999978542327880859375) * vertexNormal.y, vertexNormal.z, 0.2800000011920928955078125 * vertexNormal.y) * dice(param_6);
        lift = 0.0;
        left = 0.0;
    }
    float loose = fast::min(left, 1.0);
    float _2952;
    if (stuck)
    {
        _2952 = 0.0;
    }
    else
    {
        _2952 = 0.89999997615814208984375 * length(way.xz);
    }
    float turn_1 = ((n + (1.10000002384185791015625 * left)) + (2.0 * lift)) + _2952;
    float3 ahead = float3(cos(turn_1), 0.0, sin(turn_1));
    float tilt = (0.180000007152557373046875 + ((loose * 1.10000002384185791015625) * sin((3.099999904632568359375 * left) + n))) + (1.39999997615814208984375 * lift);
    float3 facing = fast::normalize(float3(0.0, 1.0, 0.0) + (ahead * tilt));
    float3 point = ((vertexPosition - float3(_306.origin)) + way) + float3(0.0, (left + 0.0199999995529651641845703125) + ((paper ? 0.1599999964237213134765625 : 0.0900000035762786865234375) * lift), 0.0);
    float3 _3024 = point;
    float2 _3026 = _3024.xz + ((float2(sin((1.60000002384185791015625 * age) + n), cos((1.2000000476837158203125 * age) + n)) * (loose * 0.23999999463558197021484375)) - (float2(-0.28799998760223388671875, 0.083999998867511749267578125) * left));
    point.x = _3026.x;
    point.z = _3026.y;
    float _3042;
    if (paper)
    {
        _3042 = 1.0;
    }
    else
    {
        float param_7 = n + 4.099999904632568359375;
        float param_8 = dice(param_7);
        _3042 = awake(param_8, _306);
    }
    float grown = abs((2.0 * smoothstep(limit - 0.100000001490116119384765625, limit + 0.100000001490116119384765625, soak)) - 1.0) * _3042;
    if (!stuck)
    {
        grown *= (smoothstep(0.0, 0.699999988079071044921875, age) * smoothstep(cycle, cycle - 1.5, age));
    }
    float _3072;
    if (paper)
    {
        _3072 = 0.12999999523162841796875;
    }
    else
    {
        float param_9 = n + 5.30000019073486328125;
        _3072 = 0.064999997615814208984375 + (0.02999999932944774627685546875 * dice(param_9));
    }
    float size = _3072;
    return Flake{ point, facing, fast::normalize(ahead - (facing * dot(ahead, facing))), size * grown, 1.0 };
}

static inline __attribute__((always_inline))
float3 drift(thread const float2& corner, thread float3& facing, thread float& cover, constant Frame& _306, thread float3& vertexPosition, thread float2& vertexTexCoord2, thread float3& vertexNormal)
{
    int kind = int(((-vertexTexCoord2.y) / 100.0) + 0.5);
    float n = (127.09999847412109375 * vertexTexCoord2.x) + dot(vertexPosition.xz, float2(0.37000000476837158203125, 0.709999978542327880859375));
    n = mod(n, 61.0);
    Flake _3235;
    if (kind == 3)
    {
        float param = n;
        _3235 = moteAt(param, _306, vertexPosition, vertexTexCoord2, vertexNormal);
    }
    else
    {
        float param_1 = n;
        bool param_2 = kind == 2;
        _3235 = leafAt(param_1, param_2, _306, vertexPosition, vertexTexCoord2, vertexNormal);
    }
    Flake flake_1 = _3235;
    float away = distance(float3(_306.eye) - float3(_306.origin), flake_1.point);
    float reach = (kind == 3) ? 14.0 : 26.0;
    float size = fast::max(flake_1.size, (step(0.001000000047497451305389404296875, flake_1.size) * ((kind == 3) ? 0.00179999996908009052276611328125 : 0.0010999999940395355224609375)) * away);
    cover = (flake_1.cover * smoothstep(reach, 0.699999988079071044921875 * reach, away)) * fast::min(flake_1.size / fast::max(size, 9.9999997473787516355514526367188e-05), 1.0);
    if (cover < 0.0040000001899898052215576171875)
    {
        size = 0.0;
    }
    facing = flake_1.facing;
    float3 across = cross(facing, flake_1.along);
    return flake_1.point + ((((flake_1.along * corner.x) * 1.73205077648162841796875) + (across * ((3.0 * corner.y) - 1.0))) * size);
}

static inline __attribute__((always_inline))
float3 flatDisc(thread const float2& corner, thread const float& radius, thread float2& inside)
{
    inside = float2(1.73205077648162841796875 * corner.x, 1.0 - (3.0 * corner.y));
    return float3(inside.x, 0.0, inside.y) * radius;
}

static inline __attribute__((always_inline))
float4 ripple(thread const float2& corner, thread const float& age, thread float2& inside, constant Frame& _306, thread float3& vertexPosition, thread float4& vertexColor)
{
    float2 param = corner;
    float param_1 = (2.0 * vertexColor.x) * (0.119999997317790985107421875 + (0.87999999523162841796875 * age));
    float2 param_2;
    float3 _2568 = flatDisc(param, param_1, param_2);
    inside = param_2;
    float3 point = (vertexPosition - float3(_306.origin)) + _2568;
    return float4(point, ((vertexColor.w * smoothstep(0.0, 0.100000001490116119384765625, age)) * (1.0 - age)) * (1.0 - age));
}

static inline __attribute__((always_inline))
float pumped(thread const float& seconds, thread const float& place)
{
    return (1.0 + (0.0170000009238719940185546875 * sin((5.30000019073486328125 * seconds) + place))) + (0.010999999940395355224609375 * sin((13.1000003814697265625 * seconds) + (2.7000000476837158203125 * place)));
}

static inline __attribute__((always_inline))
float streak(thread const float2& corner, thread const float3& speed, thread const float& size, thread float3& point, constant Frame& _306)
{
    float3 view = (float3(_306.eye) - float3(_306.origin)) - point;
    float quick = fast::max(length(speed), 0.00999999977648258209228515625);
    float away = length(view);
    float3 along = speed / float3(quick);
    float3 aside = cross(along, view / float3(fast::max(away, 0.0500000007450580596923828125)));
    aside /= float3(fast::max(length(aside), 0.0500000007450580596923828125));
    float width = fast::max(size, 0.000600000028498470783233642578125 * away);
    point += ((((aside * corner.x) * 1.73205077648162841796875) * width) + ((along * ((3.0 * corner.y) - 1.0)) * fast::max(0.0130000002682209014892578125 * quick, 1.2999999523162841796875 * width)));
    return size / width;
}

static inline __attribute__((always_inline))
float4 drop(thread const float2& corner, thread float2& inside, constant Frame& _306, thread float3& vertexPosition, thread float2& vertexTexCoord2, thread float4& vertexColor, thread float3& vertexNormal)
{
    float life = -vertexTexCoord2.y;
    float turn_1 = vertexTexCoord2.x + (_306.time / life);
    float age = fract(turn_1);
    float number = (127.09999847412109375 * vertexTexCoord2.x) + mod(floor(turn_1), 61.0);
    if (vertexColor.z > 0.5)
    {
        float2 param = corner;
        float param_1 = age;
        float2 param_2 = inside;
        float4 _2625 = ripple(param, param_1, param_2, _306, vertexPosition, vertexColor);
        inside = param_2;
        return _2625;
    }
    float flight = age * life;
    float param_3 = number;
    float param_4 = number + 1.7000000476837158203125;
    float param_5 = number + 3.099999904632568359375;
    float3 push = float3(dice(param_3), dice(param_4), dice(param_5)) - float3(0.5);
    float param_6 = _306.time - flight;
    float param_7 = dot(vertexPosition.xz, float2(2.2999999523162841796875, 3.7000000476837158203125));
    float3 speed = vertexNormal * pumped(param_6, param_7);
    speed += (((push * 2.0) * vertexColor.y) * length(vertexNormal));
    float3 point = (vertexPosition - float3(_306.origin)) + (speed * flight);
    point.y -= ((4.905000209808349609375 * flight) * flight);
    float3 _2698 = point;
    float2 _2700 = _2698.xz + (float2(-0.959999978542327880859375, 0.2800000011920928955078125) * (((0.2199999988079071044921875 * breeze(_306)) * flight) * flight));
    point.x = _2700.x;
    point.z = _2700.y;
    speed.y -= (9.81000041961669921875 * flight);
    float param_8 = number + 5.30000019073486328125;
    float size = ((0.100000001490116119384765625 * vertexColor.x) * (0.5 + (1.0 * dice(param_8)))) * (1.0 - (0.449999988079071044921875 * smoothstep(0.1500000059604644775390625, 0.60000002384185791015625, age)));
    float2 param_9 = corner;
    float3 param_10 = speed;
    float param_11 = size;
    float3 param_12 = point;
    float _2737 = streak(param_9, param_10, param_11, param_12, _306);
    point = param_12;
    float share = _2737;
    return float4(point, ((vertexColor.w * share) * smoothstep(0.0, 0.02999999932944774627685546875, age)) * smoothstep(1.0, 0.939999997615814208984375, age));
}

static inline __attribute__((always_inline))
float4 spray(constant Frame& _306, thread float3& vertexPosition, thread float2& vertexTexCoord2, thread float2& vertexTexCoord)
{
    float seed = fract(0.617999970912933349609375 * floor(vertexTexCoord2.y));
    float exposure = fract(vertexTexCoord2.y);
    float offshore = -vertexTexCoord2.x;
    float3 point = vertexPosition;
    float2 param = point.xz;
    float4 param_1 = weatherAtSea(param, _306);
    float2 state = seaState(param_1);
    float param_2 = state.x;
    float param_3 = exposure;
    float2 param_4 = point.xz;
    float param_5 = offshore;
    float param_6 = surfPower(param_2, param_3);
    Surf surf = shoreWave(param_4, param_5, param_6, _306);
    float age = (surf.phase - (surf.front * (0.449999988079071044921875 + (0.5 * seed)))) / (0.0599999986588954925537109375 + (0.0599999986588954925537109375 * seed));
    if ((age <= 0.0) || (age >= 1.0))
    {
        return float4(point - float3(_306.origin), 0.0);
    }
    float power = surf.broken * state.y;
    point.y += (surf.height + (power * (0.1500000059604644775390625 + ((((0.800000011920928955078125 + (1.7999999523162841796875 * seed)) * age) * (1.0 - age)) * 2.0))));
    float2 lateral = float2(_306.eye[0], _306.eye[2]) - point.xz;
    float2 right = float2(lateral.y, -lateral.x) / float2(fast::max(length(lateral), 0.0500000007450580596923828125));
    float size = 0.070000000298023223876953125 + ((0.1599999964237213134765625 + (0.2199999988079071044921875 * seed)) * age);
    float3 _2381 = point;
    float2 _2383 = _2381.xz + (((right * vertexTexCoord.x) * size) + ((float2(-0.959999978542327880859375, 0.2800000011920928955078125) * age) * power));
    point.x = _2383.x;
    point.z = _2383.y;
    point.y += ((vertexTexCoord.y - 0.36000001430511474609375) * size);
    return float4(point - float3(_306.origin), (((0.800000011920928955078125 - (0.60000002384185791015625 * seed)) * power) * smoothstep(0.0, 0.1500000059604644775390625, age)) * (1.0 - age));
}

static inline __attribute__((always_inline))
void visitWeather(thread const float2& place, thread float4& weather, constant Frame& _306, thread float& thunder)
{
    if (_306.frontCount == 0)
    {
        return;
    }
    weather = _306.baseWeather;
    thunder = _306.baseThunder;
    int param = _306.frontCount;
    float2 param_1 = place;
    float4 param_2 = weather;
    float param_3 = thunder;
    crossCells(param, param_1, param_2, param_3, _306);
    weather = param_2;
    thunder = param_3;
}

static inline __attribute__((always_inline))
float rainfall(thread float4& weather)
{
    return smoothstep(0.0, 0.60000002384185791015625, weather.y);
}

static inline __attribute__((always_inline))
float pouring(thread float4& weather, constant Frame& _306)
{
    return (1.0 - cold(_306)) * fast::max(rainfall(weather), 0.800000011920928955078125 * smoothstep(0.300000011920928955078125, 1.0, weather.w));
}

static inline __attribute__((always_inline))
float fed(thread float4& weather, constant Frame& _306, thread float& thunder, thread float3& vertexPosition, thread float2& vertexTexCoord2, thread float4& vertexColor)
{
    bool _2760 = vertexColor.z < 0.100000001490116119384765625;
    bool _2767;
    if (!_2760)
    {
        _2767 = vertexColor.z > 0.89999997615814208984375;
    }
    else
    {
        _2767 = _2760;
    }
    if (_2767)
    {
        return 1.0;
    }
    float2 param = vertexPosition.xz;
    visitWeather(param, weather, _306, thunder);
    float param_1 = vertexTexCoord2.x * 91.6999969482421875;
    return step(dice(param_1), pouring(weather, _306));
}

static inline __attribute__((always_inline))
bool isCloth(thread const float2& held)
{
    return held.y <= (-8.0);
}

static inline __attribute__((always_inline))
float3 placedDirection(thread const float3& v, constant Draw& _658, thread uint& gl_InstanceIndex)
{
    float3 _1559;
    if (_658.surface == 12)
    {
        float3 param = v;
        float4 param_1 = placedRotation(_658, gl_InstanceIndex);
        _1559 = turn(param, param_1);
    }
    else
    {
        _1559 = fast::normalize(float3x3(_658.model[0].xyz, _658.model[1].xyz, _658.model[2].xyz) * v);
    }
    return _1559;
}

static inline __attribute__((always_inline))
Sway flagSway(thread const float& loose, thread const float3& along, thread const float3& across, thread const float2& place, thread const float& seconds, constant Frame& _306)
{
    float2 pole = place - (along.xz * loose);
    float2 param = pole;
    float param_1 = seconds;
    float param_2 = gustPhase(param, param_1);
    float param_3 = seconds;
    float speed = breeze(_306) * gust(param_2, param_3);
    float full = fast::min(speed, 1.0);
    float sag = 1.25 * exp((-3.599999904632568359375) * speed);
    float start = dot(pole, float2(1.7000000476837158203125, 2.2999999523162841796875));
    float slow = ((4.599999904632568359375 * loose) - (6.099999904632568359375 * seconds)) + start;
    float quick = ((8.30000019073486328125 * loose) - (13.69999980926513671875 * seconds)) + (1.60000002384185791015625 * start);
    float grown = 1.0 - exp((-1.2999999523162841796875) * loose);
    float swing = (0.23999999463558197021484375 * full) * dot(across.xz, float2(-0.959999978542327880859375, 0.2800000011920928955078125));
    float2 height = float2(0.070000000298023223876953125 + (0.0599999986588954925537109375 * full), 0.04500000178813934326171875 * full);
    float wave = dot(height, float2(sin(slow), sin(quick)));
    float slope = (swing + (grown * dot(height * float2(4.599999904632568359375, 8.30000019073486328125), float2(cos(slow), cos(quick))))) + ((1.2999999523162841796875 * (1.0 - grown)) * wave);
    float3 shift = (((along * (cos(sag) - 1.0)) - float3(0.0, sin(sag), 0.0)) * loose) + (across * ((loose * swing) + (grown * wave)));
    return Sway{ shift, along * (-slope), across };
}

static inline __attribute__((always_inline))
Sway hemSway(thread const float& loose, thread const bool& sheet, thread const float3& along, thread const float3& across, thread const float2& place, thread const float& seconds, constant Frame& _306)
{
    float2 param = place;
    float param_1 = seconds;
    float param_2 = gustPhase(param, param_1);
    float param_3 = seconds;
    float speed = breeze(_306) * gust(param_2, param_3);
    float phase = ((sheet ? 0.20000000298023223876953125 : 3.099999904632568359375) * dot(place, along.xz)) - ((sheet ? 2.599999904632568359375 : 4.69999980926513671875) * seconds);
    float flutter = (0.699999988079071044921875 * sin(phase)) + (0.300000011920928955078125 * sin(((sheet ? 1.0 : 2.2999999523162841796875) * phase) - (3.099999904632568359375 * seconds)));
    float push = (sheet ? 0.60000002384185791015625 : 1.0) * (((0.449999988079071044921875 * speed) * dot(across.xz, float2(-0.959999978542327880859375, 0.2800000011920928955078125))) + ((0.0500000007450580596923828125 + (0.2599999904632568359375 * speed)) * flutter));
    float swing = push / sqrt(1.0 + ((1.7999999523162841796875 * push) * push));
    return Sway{ ((across * swing) + float3(0.0, 1.0 - sqrt(1.0 - (swing * swing)), 0.0)) * loose, float3(0.0, swing, 0.0), across };
}

static inline __attribute__((always_inline))
Sway placedSway(thread const float3& point, thread const float& seconds, constant Frame& _306, constant Draw& _658, thread uint& gl_InstanceIndex, thread float2& vertexTexCoord2)
{
    float _packed = -vertexTexCoord2.y;
    float heading = mod(_packed, 8.0);
    float _1598;
    if (_658.surface == 12)
    {
        _1598 = _658.placement[2 * int(gl_InstanceIndex)].w;
    }
    else
    {
        _1598 = length(float3x3(_658.model[0].xyz, _658.model[1].xyz, _658.model[2].xyz)[0]);
    }
    float size = _1598;
    float loose = vertexTexCoord2.x * size;
    float3 param = float3(cos(heading), 0.0, sin(heading));
    float3 along = placedDirection(param, _658, gl_InstanceIndex);
    float3 param_1 = float3(-sin(heading), 0.0, cos(heading));
    float3 across = placedDirection(param_1, _658, gl_InstanceIndex);
    float2 place = point.xz + float2(_306.origin[0], _306.origin[2]);
    Sway _1650;
    if (_packed < 16.0)
    {
        float param_2 = loose;
        float3 param_3 = along;
        float3 param_4 = across;
        float2 param_5 = place;
        float param_6 = seconds;
        _1650 = flagSway(param_2, param_3, param_4, param_5, param_6, _306);
    }
    else
    {
        float param_7 = loose;
        bool param_8 = _packed >= 24.0;
        float3 param_9 = along;
        float3 param_10 = across;
        float2 param_11 = place;
        float param_12 = seconds;
        _1650 = hemSway(param_7, param_8, param_9, param_10, param_11, param_12, _306);
    }
    return _1650;
}

static inline __attribute__((always_inline))
float3 leaned(thread float3& n, thread const Sway& sway)
{
    n = fast::normalize(n);
    return fast::normalize(n + (sway.lean * dot(n, sway.across)));
}

static inline __attribute__((always_inline))
bool isJoint(thread const float2& mark)
{
    return mark.y == (-5.0);
}

static inline __attribute__((always_inline))
float jointReach(thread const float& thin, thread const float3& fromEye)
{
    float pixel = (0.00200000009499490261077880859375 * dot(fromEye, fromEye)) / fast::max(abs(fromEye.y), 0.20000000298023223876953125);
    return fast::min(thin + pixel, 0.300000011920928955078125);
}

static inline __attribute__((always_inline))
bool isFoliage(thread const float2& mark)
{
    bool _3378 = mark.y <= (-4.0);
    bool _3384;
    if (_3378)
    {
        _3384 = mark.y > (-5.0);
    }
    else
    {
        _3384 = _3378;
    }
    return _3384;
}

static inline __attribute__((always_inline))
float2 wind(thread const float3& point, thread const float& seconds, constant Frame& _306, constant Draw& _658, thread float2& vertexTexCoord2, thread float2& vertexTexCoord)
{
    float2 root = (vertexTexCoord + _658.model[3].xz) + float2(_306.origin[0], _306.origin[2]);
    float2 param = root;
    float param_1 = seconds;
    float phase = gustPhase(param, param_1);
    float param_2 = phase;
    float param_3 = seconds;
    float speed = gust(param_2, param_3) * breeze(_306);
    float ripple_1 = sin((dot(point - _658.model[3].xyz, float3(2.7000000476837158203125, 1.309999942779541015625, 4.400000095367431640625)) + phase) + (3.2999999523162841796875 * seconds));
    return (float2(-0.959999978542327880859375, 0.2800000011920928955078125) + (float2(0.02999999932944774627685546875, 0.0900000035762786865234375) * ripple_1)) * (vertexTexCoord2.x * speed);
}

static inline __attribute__((always_inline))
float4 stampAt(thread const float4& view, thread const float2& place, texture2d_array<float> stampMap, sampler stampMapSmplr)
{
    if (view.w == 0.0)
    {
        return float4(0.0);
    }
    float2 at = (place - view.xy) / float2(view.z);
    float2 border = abs(at - float2(0.5));
    float3 _1927 = float3(at, view.w - 1.0);
    return stampMap.sample(stampMapSmplr, _1927.xy, uint(rint(_1927.z)), level(0.0)) * (1.0 - smoothstep(0.439999997615814208984375, 0.4900000095367431640625, fast::max(border.x, border.y)));
}

static inline __attribute__((always_inline))
float4 treadAt(thread const float4& view, thread const float2& place, texture2d_array<float> stampMap, sampler stampMapSmplr)
{
    float4 param = view;
    float2 param_1 = place;
    float4 here = stampAt(param, param_1, stampMap, stampMapSmplr);
    float4 _1945 = here;
    float4 _1949 = here;
    float2 _1952 = _1949.xy / float2(fast::max(length(_1945.xy), 1.0));
    here.x = _1952.x;
    here.y = _1952.y;
    return float4(here.xy, fast::min(here.z, 1.0), here.w);
}

static inline __attribute__((always_inline))
float3 giving(thread const float4& tread, thread float2& vertexTexCoord2)
{
    float rise = ((-4.0) - vertexTexCoord2.y) / 0.300000011920928955078125;
    float crushed = tread.w * (1.0 - smoothstep(0.3499999940395355224609375, 0.800000011920928955078125, rise));
    float2 aside = tread.xy * fast::max(tread.z * fast::min(0.60000002384185791015625 * rise, 0.300000011920928955078125), (crushed * 0.5) * rise);
    return float3(aside.x, (((-0.89999997615814208984375) * crushed) * rise) - (0.300000011920928955078125 * length(aside)), aside.y);
}

static inline __attribute__((always_inline))
bool isLeaf(thread const float& tag)
{
    return abs(((tag * 255.0) - 44.0) - 0.5) < 1.0;
}

static inline __attribute__((always_inline))
bool hearthUV(thread const float2& st)
{
    bool _1703 = abs(st.y + 63.5) < 0.5099999904632568359375;
    bool _1723;
    if (_1703)
    {
        bool _1712 = abs(st.x + 64.0) < 4.0;
        bool _1722;
        if (!_1712)
        {
            _1722 = abs(st.x + 47.5) < 0.5099999904632568359375;
        }
        else
        {
            _1722 = _1712;
        }
        _1723 = _1722;
    }
    else
    {
        _1723 = _1703;
    }
    return _1723;
}

static inline __attribute__((always_inline))
float4 clipPosition(thread float4& p, constant Frame& _306)
{
    if (_306.pass == 1)
    {
        p.z = (p.z + p.w) * 0.5;
    }
    return p;
}

static inline __attribute__((always_inline))
float mirrorDistance(thread const float3& point, constant Frame& _306)
{
    bool _589 = _306.pass != 0;
    bool _597;
    if (!_589)
    {
        _597 = _306.reflectionPlane.y >= 0.0;
    }
    else
    {
        _597 = _589;
    }
    if (_597)
    {
        return 1.0;
    }
    if (any(_306.glass[0].xy != float2(0.0)))
    {
        return (dot(point.xz, _306.glass[0].xy) - _306.glass[0].z) - 0.0040000001899898052215576171875;
    }
    return ((point.y + _306.origin[1u]) - 0.02500000037252902984619140625) - _306.reflectionPlane.x;
}

vertex rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _306 [[buffer(0)]], constant Draw& _658 [[buffer(1)]], texture2d_array<float> stampMap [[texture(0)]], sampler stampMapSmplr [[sampler(0)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])
{
    rpc_main_out out = {};
    float4 weather = _306.weatherHere;
    float thunder = _306.storm.w;
    float _3445;
    if (_658.surface == 0)
    {
        _3445 = _658.model[0].w;
    }
    else
    {
        _3445 = 0.0;
    }
    out.lodStep = _3445;
    if (_658.surface == 12)
    {
        float packedStep = _658.placement[(2 * int(gl_InstanceIndex)) + 1].x;
        if (abs(packedStep) >= 2.0)
        {
            out.lodStep = packedStep - sign(packedStep);
        }
    }
    out.rest = in.vertexPosition;
    float3 _3479;
    if (_658.surface == 0)
    {
        _3479 = float3(_658.model[1].w, _658.model[2].w, _658.model[3].w);
    }
    else
    {
        _3479 = float3(0.0);
    }
    out.weathered = _3479;
    bool _3494 = _658.surface == 13;
    bool _3500;
    if (_3494)
    {
        _3500 = in.vertexTexCoord2.y >= 0.0;
    }
    else
    {
        _3500 = _3494;
    }
    bool _3506;
    if (_3500)
    {
        _3506 = in.vertexTexCoord2.y < 2.0;
    }
    else
    {
        _3506 = _3500;
    }
    bool _3513;
    if (_3506)
    {
        float param = in.vertexTexCoord2.y;
        _3513 = flaky(param, _306);
    }
    else
    {
        _3513 = _3506;
    }
    bool drifting = _3513;
    float2 corner = in.vertexTexCoord;
    float3 _3518;
    if (drifting)
    {
        float2 param_1;
        float3 _3522 = flake(param_1, _306, in.vertexPosition, in.vertexTexCoord2, in.vertexTexCoord);
        corner = param_1;
        _3518 = _3522;
    }
    else
    {
        float3 _3528;
        if (_658.surface == 13)
        {
            _3528 = raindrop(_306, in.vertexPosition, in.vertexTexCoord2, in.vertexTexCoord);
        }
        else
        {
            _3528 = placedPosition(_306, _658, gl_InstanceIndex, in.vertexPosition);
        }
        _3518 = _3528;
    }
    float3 point = _3518;
    bool _3540 = _306.tracking > 0.0;
    bool _3546;
    if (_3540)
    {
        _3546 = _658.surface == 0;
    }
    else
    {
        _3546 = _3540;
    }
    float3 _3547;
    if (_3546)
    {
        _3547 = float3((_658.formerModel * float4(in.vertexPosition, 1.0)).xyz);
    }
    else
    {
        _3547 = point;
    }
    out.former = _3547;
    float3 _3569;
    if (_658.surface == 12)
    {
        float3 param_2 = in.vertexNormal;
        float4 param_3 = placedRotation(_658, gl_InstanceIndex);
        _3569 = turn(param_2, param_3);
    }
    else
    {
        float3 _3581;
        if (_658.surface == 13)
        {
            _3581 = in.vertexNormal;
        }
        else
        {
            _3581 = float3x3(_658.model[0].xyz, _658.model[1].xyz, _658.model[2].xyz) * in.vertexNormal;
        }
        _3569 = _3581;
    }
    out.normal = _3569;
    bool _3601 = _658.surface == 0;
    bool _3607;
    if (_3601)
    {
        _3607 = _306.pass == 0;
    }
    else
    {
        _3607 = _3601;
    }
    bool _3617;
    if (_3607)
    {
        _3617 = int((in.vertexColor.w * 255.0) + 0.5) == 7;
    }
    else
    {
        _3617 = _3607;
    }
    if (_3617)
    {
        float away = length((point.xz + float2(_306.origin[0], _306.origin[2])) - float2(_306.eye[0], _306.eye[2]));
        float2 param_4 = point.xz + float2(_306.origin[0], _306.origin[2]);
        float param_5 = fast::max(-in.vertexTexCoord.x, 0.0);
        float param_6 = in.vertexColor.z;
        float param_7 = away;
        point.y += seaHeight(param_4, param_5, param_6, param_7, _306);
        out.former = point;
    }
    bool _3658 = _658.surface == 0;
    bool _3668;
    if (_3658)
    {
        _3668 = int((in.vertexColor.w * 255.0) + 0.5) == 47;
    }
    else
    {
        _3668 = _3658;
    }
    bool pictured = _3668;
    Card card;
    if (pictured)
    {
        float3 param_8 = point;
        float3 param_9 = in.vertexNormal;
        float param_10 = in.vertexTexCoord.y;
        float3 param_11 = (float3(_306.eye) - float3(_306.origin)) - point;
        card = cardFacing(param_8, param_9, param_10, param_11);
        Card param_12 = card;
        float2 param_13 = in.vertexTexCoord;
        float3 _3693 = cardCorner(param_12, param_13);
        point = _3693;
        out.former = _3693;
        out.normal = card.view;
    }
    out.tint = in.vertexColor;
    out.uv = corner;
    out.secondary = in.vertexTexCoord2;
    if (pictured)
    {
        out.secondary = float2(card.height, 0.0);
    }
    if (pictured)
    {
        float2 param_14 = (in.vertexPosition.xz + _658.model[3].xz) + float2(_306.origin[0], _306.origin[2]);
        float3 _3724 = foliageTone(param_14);
        out.tint.x = _3724.x;
        out.tint.y = _3724.y;
        out.tint.z = _3724.z;
    }
    bool _3733 = _658.surface == 13;
    bool _3740;
    if (_3733)
    {
        _3740 = in.vertexTexCoord2.y <= (-100.0);
    }
    else
    {
        _3740 = _3733;
    }
    if (_3740)
    {
        float2 param_15 = in.vertexTexCoord;
        float3 param_16;
        float param_17;
        float3 _3747 = drift(param_15, param_16, param_17, _306, in.vertexPosition, in.vertexTexCoord2, in.vertexNormal);
        out.normal = param_16;
        out.secondary.x = param_17;
        point = _3747;
    }
    else
    {
        bool _3754 = _658.surface == 13;
        bool _3761;
        if (_3754)
        {
            _3761 = in.vertexTexCoord2.y <= (-50.0);
        }
        else
        {
            _3761 = _3754;
        }
        if (_3761)
        {
            point = in.vertexPosition - float3(_306.origin);
        }
        else
        {
            bool _3771 = _658.surface == 13;
            bool _3784;
            if (_3771)
            {
                bool _3776 = in.vertexTexCoord2.y >= 2.0;
                bool _3783;
                if (!_3776)
                {
                    _3783 = in.vertexTexCoord2.y < 0.0;
                }
                else
                {
                    _3783 = _3776;
                }
                _3784 = _3783;
            }
            else
            {
                _3784 = _3771;
            }
            if (_3784)
            {
                float4 _3791;
                if (in.vertexTexCoord2.y < 0.0)
                {
                    float2 param_18 = in.vertexTexCoord;
                    float2 param_19 = out.uv;
                    float4 _3798 = drop(param_18, param_19, _306, in.vertexPosition, in.vertexTexCoord2, in.vertexColor, in.vertexNormal);
                    out.uv = param_19;
                    _3791 = _3798;
                }
                else
                {
                    _3791 = spray(_306, in.vertexPosition, in.vertexTexCoord2, in.vertexTexCoord);
                }
                float4 moved = _3791;
                point = moved.xyz;
                out.tint.w = moved.w;
                if (in.vertexTexCoord2.y < 0.0)
                {
                    float _3813 = fed(weather, _306, thunder, in.vertexPosition, in.vertexTexCoord2, in.vertexColor);
                    out.tint.w *= _3813;
                }
            }
            else
            {
                bool _3821 = _658.surface != 13;
                bool _3827;
                if (_3821)
                {
                    _3827 = _306.pass == 0;
                }
                else
                {
                    _3827 = _3821;
                }
                bool _3833;
                if (_3827)
                {
                    float2 param_20 = in.vertexTexCoord2;
                    _3833 = isCloth(param_20);
                }
                else
                {
                    _3833 = _3827;
                }
                if (_3833)
                {
                    float3 param_21 = point;
                    float param_22 = _306.time;
                    Sway sway = placedSway(param_21, param_22, _306, _658, gl_InstanceIndex, in.vertexTexCoord2);
                    float3 _3846;
                    if (_306.tracking > 0.0)
                    {
                        float3 param_23 = point;
                        float param_24 = _306.previousTime;
                        _3846 = placedSway(param_23, param_24, _306, _658, gl_InstanceIndex, in.vertexTexCoord2).shift;
                    }
                    else
                    {
                        _3846 = sway.shift;
                    }
                    out.former += _3846;
                    point += sway.shift;
                    float3 param_25 = out.normal;
                    Sway param_26 = sway;
                    float3 _3871 = leaned(param_25, param_26);
                    out.normal = _3871;
                    out.secondary = float2(0.0);
                }
            }
        }
    }
    bool _3874 = _658.surface == 0;
    bool _3880;
    if (_3874)
    {
        float2 param_27 = in.vertexTexCoord2;
        _3880 = isJoint(param_27);
    }
    else
    {
        _3880 = _3874;
    }
    if (_3880)
    {
        float3 fromEye = point - (float3(_306.eye) - float3(_306.origin));
        float param_28 = in.vertexTexCoord2.x;
        float3 param_29 = fromEye;
        out.uv.x *= jointReach(param_28, param_29);
        float3 moved_1 = (out.normal * out.uv.x) - (fromEye * 0.0030000000260770320892333984375);
        point += moved_1;
        out.former += moved_1;
    }
    out.offset = point;
    bool _3920 = _658.surface == 0;
    bool _3926;
    if (_3920)
    {
        float2 param_30 = in.vertexTexCoord2;
        _3926 = isFoliage(param_30);
    }
    else
    {
        _3926 = _3920;
    }
    if (_3926)
    {
        float2 _3933;
        if (_306.pass == 0)
        {
            float3 param_31 = point;
            float param_32 = _306.time;
            _3933 = wind(param_31, param_32, _306, _658, in.vertexTexCoord2, in.vertexTexCoord);
        }
        else
        {
            _3933 = float2(0.0);
        }
        float2 bend = _3933;
        if (_306.tracking > 0.0)
        {
            float3 param_33 = point;
            float param_34 = _306.previousTime;
            float3 _3957 = out.former;
            float2 _3959 = _3957.xz + (wind(param_33, param_34, _306, _658, in.vertexTexCoord2, in.vertexTexCoord) - bend);
            out.former.x = _3959.x;
            out.former.z = _3959.y;
        }
        float3 _3965 = point;
        float2 _3967 = _3965.xz + bend;
        point.x = _3967.x;
        point.z = _3967.y;
        bool _3974 = _306.pass == 0;
        bool _3980;
        if (_3974)
        {
            _3980 = in.vertexTexCoord2.y < (-4.0);
        }
        else
        {
            _3980 = _3974;
        }
        if (_3980)
        {
            float2 place = out.offset.xz + float2(_306.origin[0], _306.origin[2]);
            float4 param_35 = _306.trodden[0];
            float2 param_36 = place;
            float4 param_37 = treadAt(param_35, param_36, stampMap, stampMapSmplr);
            float3 pushed = giving(param_37, in.vertexTexCoord2);
            if (_306.tracking > 0.0)
            {
                float4 param_38 = _306.trodden[1];
                float2 param_39 = place;
                float4 param_40 = treadAt(param_38, param_39, stampMap, stampMapSmplr);
                out.former += (giving(param_40, in.vertexTexCoord2) - pushed);
            }
            point += pushed;
        }
        int corner_1 = spvSMod(int(gl_VertexIndex), 3);
        out.uv = float2(float(corner_1 == 1), float(corner_1 == 2));
        float param_41 = in.vertexColor.w;
        if (isLeaf(param_41))
        {
            float2 param_42 = (in.vertexTexCoord + _658.model[3].xz) + float2(_306.origin[0], _306.origin[2]);
            float4 _4048 = out.tint;
            float3 _4050 = _4048.xyz * foliageTone(param_42);
            out.tint.x = _4050.x;
            out.tint.y = _4050.y;
            out.tint.z = _4050.z;
        }
    }
    bool _4059 = _658.surface == 12;
    bool _4065;
    if (_4059)
    {
        float2 param_43 = out.uv;
        _4065 = hearthUV(param_43);
    }
    else
    {
        _4065 = _4059;
    }
    if (_4065)
    {
        float4 place_1 = _658.placement[2 * int(gl_InstanceIndex)];
        out.secondary.x = fract(dot(place_1.xz, float2(0.17299999296665191650390625, 0.3170000016689300537109375))) * 17.0;
        if (out.uv.x > (-49.0))
        {
            float tip = out.uv.y + 64.0;
            float phase = ((out.uv.x + 48.0) * 43.0) + out.secondary.x;
            float wave = (_306.time * 8.69999980926513671875) + phase;
            float3 _4135 = point;
            float2 _4137 = _4135.xz + (((float2(sin(wave - (tip * 4.099999904632568359375)), cos((wave * 0.790000021457672119140625) - (tip * 4.80000019073486328125))) * 0.075999997556209564208984375) + (float2(-0.959999978542327880859375, 0.2800000011920928955078125) * (0.04500000178813934326171875 * tip))) * (place_1.w * tip));
            point.x = _4137.x;
            point.z = _4137.y;
            point.y += ((place_1.w * tip) * ((0.079000003635883331298828125 * sin(wave)) + (0.048000000417232513427734375 * sin(wave * 1.7200000286102294921875))));
        }
    }
    int tag = int((in.vertexColor.w * 255.0) + 0.5);
    bool framed = (tag >= 10) && (tag < 14);
    int pane = tag - (framed ? 10 : 25);
    bool _4183 = _658.surface == 0;
    bool _4189;
    if (_4183)
    {
        _4189 = _306.pass == 0;
    }
    else
    {
        _4189 = _4183;
    }
    if ((_4189 && (pane >= 0)) && (pane < 4))
    {
        int corner_2 = spvSMod(int(gl_VertexIndex), 3);
        out.uv = float2(float(corner_2 > 0), float(corner_2 == 2));
        if (pane >= 2)
        {
            out.uv = float2(float(corner_2 == 1), float(corner_2 > 0));
        }
        out.tint.w = float(tag - (pane & 2)) / 255.0;
        float3 start = in.vertexPosition + (float3(in.vertexNormal.z, 1.0, -in.vertexNormal.x) * (framed ? 0.10999999940395355224609375 : 0.0));
        float3 cornerCell = floor(start + float3(0.37000000476837158203125)) + round(_658.model[3].xyz + float3(_306.origin));
        float key = mod(dot(cornerCell, float3(432.0, 137.0, 581.0)), 1021.0);
        float2 _4263;
        if (corner_2 == 0)
        {
            _4263 = float2(key, 1.0);
        }
        else
        {
            _4263 = float2(0.0);
        }
        out.secondary = _4263;
    }
    float4 param_44 = _306.viewProjection * float4(point, 1.0);
    float4 _4283 = clipPosition(param_44, _306);
    out.gl_Position = _4283;
    float3 param_45 = point;
    out.gl_ClipDistance[0] = mirrorDistance(param_45, _306);
    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
    return out;
}
