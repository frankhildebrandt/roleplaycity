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
};

struct Draw
{
    float4x4 model;
    int surface;
    float4x4 formerModel;
    float4 placement[128];
};

constant spvUnsafeArray<float4, 5> _694 = spvUnsafeArray<float4, 5>({ float4(-0.959999978542327880859375, 0.2800000011920928955078125, 0.12080000340938568115234375, 1.0887000560760498046875), float4(-0.998899996280670166015625, -0.0478000007569789886474609375, 0.19040000438690185546875, 1.36670005321502685546875), float4(-0.71619999408721923828125, 0.697899997234344482421875, 0.3307000100612640380859375, 1.8011000156402587890625), float4(-0.8931000232696533203125, -0.4499000012874603271484375, 0.50269997119903564453125, 2.2205998897552490234375), float4(-0.28799998760223388671875, 0.95759999752044677734375, 0.757000029087066650390625, 2.725100040435791015625) });
constant spvUnsafeArray<float2, 5> _715 = spvUnsafeArray<float2, 5>({ float2(0.4199999868869781494140625, 0.1599999964237213134765625), float2(0.23999999463558197021484375, 0.17000000178813934326171875), float2(0.0599999986588954925537109375, 0.2700000107288360595703125), float2(0.0, 0.189999997615814208984375), float2(0.0, 0.119999997317790985107421875) });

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
float cold(constant Frame& _221)
{
    return fast::clamp(12.0 * _221.snow, 0.0, 1.0);
}

static inline __attribute__((always_inline))
bool flaky(thread const float& seed, constant Frame& _221)
{
    return seed < cold(_221);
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
float breeze(constant Frame& _221)
{
    return ((0.319999992847442626953125 + (0.25 * _221.weatherHere.x)) + (0.430000007152557373046875 * _221.weatherHere.y)) + (0.550000011920928955078125 * _221.storm.w);
}

static inline __attribute__((always_inline))
float3 flake(thread float2& corner, constant Frame& _221, thread float3& vertexPosition, thread float2& vertexTexCoord2, thread float2& vertexTexCoord)
{
    float seed = vertexTexCoord2.y;
    float turn = 6.283199787139892578125 * fract(37.0 * vertexTexCoord2.x);
    float height = fract(vertexTexCoord2.x - (_221.time * (0.104999996721744537353515625 + (0.04500000178813934326171875 * seed)))) * 11.0;
    float2 param = vertexPosition.xz;
    float param_1 = _221.time;
    float param_2 = gustPhase(param, param_1);
    float param_3 = _221.time;
    float strong = gust(param_2, param_3);
    float3 point = vertexPosition + float3(0.0, height, 0.0);
    float3 _1745 = point;
    float2 _1747 = _1745.xz + ((float2(-0.959999978542327880859375, 0.2800000011920928955078125) * (0.1500000059604644775390625 + ((0.449999988079071044921875 * breeze(_221)) * strong))) * height);
    point.x = _1747.x;
    point.z = _1747.y;
    float3 _1770 = point;
    float2 _1772 = _1770.xz + (float2(sin((1.2999999523162841796875 * _221.time) + turn), cos(((1.7000000476837158203125 * _221.time) * (0.699999988079071044921875 + (0.60000002384185791015625 * seed))) + turn)) * 0.1599999964237213134765625);
    point.x = _1772.x;
    point.z = _1772.y;
    float3 toward = float3(_221.eye) - point;
    float away = fast::max(length(toward), 0.0500000007450580596923828125);
    float3 right = fast::normalize(float3(toward.z, 0.0, -toward.x) + float3(9.9999997473787516355514526367188e-05));
    float3 up = cross(toward / float3(away), right);
    corner = float2(1.73205077648162841796875 * vertexTexCoord.x, (3.0 * vertexTexCoord.y) - 1.0);
    float radius = (0.007000000216066837310791015625 + (0.008000000379979610443115234375 * fract(91.0 * seed))) + (0.0010999999940395355224609375 * away);
    return (point + (((right * corner.x) + (up * corner.y)) * radius)) - float3(_221.origin);
}

static inline __attribute__((always_inline))
float3 raindrop(constant Frame& _221, thread float3& vertexPosition, thread float2& vertexTexCoord2, thread float2& vertexTexCoord)
{
    float3 point = vertexPosition;
    float2 lateral = float2(_221.eye[0], _221.eye[2]) - point.xz;
    float distanceXZ = fast::max(length(lateral), 0.0500000007450580596923828125);
    float seed = vertexTexCoord2.y;
    float height = fract(vertexTexCoord2.x - (_221.time * (0.670000016689300537109375 + (0.180000007152557373046875 * seed)))) * 11.0;
    height += ((vertexTexCoord.y * (0.14000000059604644775390625 + (0.12999999523162841796875 * seed))) * (1.0 + (1.10000002384185791015625 * _221.storm.w)));
    point.y += height;
    float2 param = point.xz;
    float param_1 = _221.time;
    float param_2 = gustPhase(param, param_1);
    float param_3 = _221.time;
    float tilt = 0.088500000536441802978515625 + ((0.300000011920928955078125 * _221.storm.w) * gust(param_2, param_3));
    float3 _1918 = point;
    float2 _1920 = _1918.xz + ((float2(-0.959999978542327880859375, 0.2800000011920928955078125) * tilt) * height);
    point.x = _1920.x;
    point.z = _1920.y;
    float2 right = float2(lateral.y, -lateral.x) / float2(distanceXZ);
    float3 _1950 = point;
    float2 _1952 = _1950.xz + (((right * vertexTexCoord.x) * (0.00200000009499490261077880859375 + (0.00069999997504055500030517578125 * distanceXZ))) * (1.0 + (0.60000002384185791015625 * _221.storm.w)));
    point.x = _1952.x;
    point.z = _1952.y;
    return point - float3(_221.origin);
}

static inline __attribute__((always_inline))
float4 placedRotation(constant Draw& _548, thread uint& gl_InstanceIndex)
{
    float4 q = _548.placement[(2 * int(gl_InstanceIndex)) + 1];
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
float3 placedPosition(constant Frame& _221, constant Draw& _548, thread uint& gl_InstanceIndex, thread float3& vertexPosition)
{
    if (_548.surface != 12)
    {
        return float3((_548.model * float4(vertexPosition, 1.0)).xyz);
    }
    float4 place = _548.placement[2 * int(gl_InstanceIndex)];
    float4 rotation = placedRotation(_548, gl_InstanceIndex);
    float3 param = vertexPosition;
    float4 param_1 = rotation;
    return (place.xyz - float3(_221.origin)) + (turn(param, param_1) * place.w);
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
    float _315;
    if (lag > 0.0)
    {
        _315 = sqrt(aside2 + chord2);
    }
    else
    {
        _315 = _distance;
    }
    float nearest = _315;
    float param = (spot.w - lag) / 90.0;
    float _334 = ease(param);
    float param_1 = nearest / spot.z;
    return ((way.w * _334) * fast::max(1.0 - ((lag + way.z) / 240.0), 0.0)) * withinFront(param_1).y;
}

static inline __attribute__((always_inline))
void crossCells(thread const int& count, thread const float2& place, thread float4& air, thread float& storms, constant Frame& _221)
{
    for (int i = 0; i < count; i++)
    {
        float4 spot = _221.front[3 * i];
        float4 way = _221.front[(3 * i) + 1];
        float2 from = place - spot.xy;
        float _distance = length(from);
        if (_distance > ((1.60000002384185791015625 * spot.z) + (240.0 * length(way.xy))))
        {
            continue;
        }
        float param = _distance / spot.z;
        float4 share = _221.front[(3 * i) + 2] * withinFront(param);
        float4 param_1 = spot;
        float4 param_2 = way;
        float2 param_3 = from;
        float param_4 = _distance;
        air = fast::max(air, float4(share.xyz, frontMoisture(param_1, param_2, param_3, param_4)));
        storms = fast::max(storms, share.w);
    }
}

static inline __attribute__((always_inline))
float4 weatherAtSea(thread const float2& place, constant Frame& _221)
{
    float4 air = _221.seaWeather;
    float storms = 0.0;
    int param = _221.seaFronts;
    float2 param_1 = place;
    float4 param_2 = air;
    float param_3 = storms;
    crossCells(param, param_1, param_2, param_3, _221);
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
float3 openWaves(thread const float2& p, thread const float2& state, thread const float& pixel, constant Frame& _221)
{
    float3 sum = float3(0.0);
    for (int i = 0; i < 5; i++)
    {
        float4 wave = _694[i];
        float height = dot(_715[i], state) * (1.0 - smoothstep(0.699999988079071044921875, 2.2000000476837158203125, wave.z * pixel));
        float phase = (wave.z * dot(wave.xy, p)) - (wave.w * _221.time);
        float peak = (0.89999997615814208984375 * height) * wave.z;
        sum.x += (height * (cos(phase) + (peak * cos(2.0 * phase))));
        float3 _784 = sum;
        float2 _786 = _784.yz - (wave.xy * ((height * wave.z) * (sin(phase) + ((2.0 * peak) * sin(2.0 * phase)))));
        sum.y = _786.x;
        sum.z = _786.y;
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
float surfCycle(thread const float2& p, thread const float& offshore, constant Frame& _221)
{
    float bend = (0.300000011920928955078125 * sin((0.01750000007450580596923828125 * p.x) + (1.2999999523162841796875 * sin(0.01200000010430812835693359375 * p.y)))) + (0.23999999463558197021484375 * sin((0.0243999995291233062744140625 * p.y) - (0.010300000198185443878173828125 * p.x)));
    return ((_221.time / 7.400000095367431640625) + ((2.4100000858306884765625 * (sqrt(offshore + 2.0) - 1.414000034332275390625)) / 7.400000095367431640625)) + bend;
}

static inline __attribute__((always_inline))
float surfStrength(thread const float& number)
{
    return 0.63999998569488525390625 + ((0.36000001430511474609375 * sin(2.400000095367431640625 * number)) * sin((0.769999980926513671875 * number) + 1.0));
}

static inline __attribute__((always_inline))
Surf shoreWave(thread const float2& p, thread const float& offshore, thread const float& power, constant Frame& _221)
{
    float2 param = p;
    float param_1 = offshore;
    float cycle = surfCycle(param, param_1, _221);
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
    float _960;
    if (phase < front)
    {
        _960 = phase / front;
    }
    else
    {
        _960 = (1.0 - phase) / (1.0 - front);
    }
    float u = _960;
    float rise = (u * u) * (3.0 - (2.0 * u));
    float steep = (6.0 * u) * (1.0 - u);
    float _991;
    if (phase < front)
    {
        _991 = 1.0 / front;
    }
    else
    {
        _991 = (-1.0) / (1.0 - front);
    }
    steep *= _991;
    float slope = (((((-2.0) * height) * rise) * steep) * 1.20500004291534423828125) / (7.400000095367431640625 * sqrt(offshore + 2.0));
    return Surf{ ((height * rise) * rise) - (0.300000011920928955078125 * mean), slope, smoothstep(0.800000011920928955078125, 1.25, wanted / limit), phase, front };
}

static inline __attribute__((always_inline))
float seaHeight(thread const float2& p, thread const float& offshore, thread const float& exposure, thread const float& distanceToEye, constant Frame& _221)
{
    float _1063;
    if (_221.fogDistance > 0.0)
    {
        _1063 = _221.fogDistance;
    }
    else
    {
        _1063 = 3140.0;
    }
    float reach = 0.039999999105930328369140625 * _1063;
    float share = 1.0 - smoothstep(0.550000011920928955078125 * reach, reach, distanceToEye);
    if (share <= 0.0)
    {
        return 0.0;
    }
    float2 param = p;
    float4 param_1 = weatherAtSea(param, _221);
    float2 state = seaState(param_1);
    float2 param_2 = p;
    float2 param_3 = state;
    float param_4 = 0.0;
    float param_5 = offshore;
    float open = (openWaves(param_2, param_3, param_4, _221).x * exposure) * openShare(param_5);
    float param_6 = state.x;
    float param_7 = exposure;
    float2 param_8 = p;
    float param_9 = offshore;
    float param_10 = surfPower(param_6, param_7);
    return share * (open + shoreWave(param_8, param_9, param_10, _221).height);
}

static inline __attribute__((always_inline))
Card cardFacing(thread const float3& point, thread const float3& shape, thread const float& corner, thread const float3& toward)
{
    Card card;
    card.height = shape.x;
    card.middle = point + float3(0.0, (0.4900000095367431640625 - corner) * shape.x, 0.0);
    float3 dir = fast::normalize(toward);
    float level0 = length(dir.xz);
    float3 _1592;
    if (level0 > 0.001000000047497451305389404296875)
    {
        _1592 = float3(dir.z, 0.0, -dir.x) / float3(level0);
    }
    else
    {
        _1592 = float3(1.0, 0.0, 0.0);
    }
    card.side = _1592;
    card.up = cross(dir, card.side);
    float around = precise::atan2(dir.x, dir.z) - shape.y;
    float above = degrees(asin(fast::clamp(dir.y, 0.0, 1.0)));
    float _1636;
    if (above < 30.0)
    {
        _1636 = above / 30.0;
    }
    else
    {
        _1636 = 0.5 + (above / 60.0);
    }
    card.view = float3(fract(around / 6.283185482025146484375) * 8.0, _1636, shape.z);
    return card;
}

static inline __attribute__((always_inline))
float3 cardCorner(thread const Card& card, thread const float2& corner)
{
    float2 at = ((corner - float2(0.5)) * float2(0.660000026226043701171875, 1.13999998569488525390625)) * card.height;
    return (card.middle + (card.side * at.x)) + (card.up * at.y);
}

static inline __attribute__((always_inline))
float4 ripple(thread const float2& corner, thread const float& age, thread float2& inside, constant Frame& _221, thread float3& vertexPosition, thread float4& vertexColor)
{
    inside = float2(1.73205077648162841796875 * corner.x, 1.0 - (3.0 * corner.y));
    float3 point = vertexPosition - float3(_221.origin);
    float3 _2185 = point;
    float2 _2187 = _2185.xz + (((inside * 2.0) * vertexColor.x) * (0.119999997317790985107421875 + (0.87999999523162841796875 * age)));
    point.x = _2187.x;
    point.z = _2187.y;
    return float4(point, ((vertexColor.w * smoothstep(0.0, 0.100000001490116119384765625, age)) * (1.0 - age)) * (1.0 - age));
}

static inline __attribute__((always_inline))
float dice(thread const float& seed)
{
    return fract(sin(seed) * 4375.85009765625);
}

static inline __attribute__((always_inline))
float pumped(thread const float& seconds, thread const float& place)
{
    return (1.0 + (0.0170000009238719940185546875 * sin((5.30000019073486328125 * seconds) + place))) + (0.010999999940395355224609375 * sin((13.1000003814697265625 * seconds) + (2.7000000476837158203125 * place)));
}

static inline __attribute__((always_inline))
float4 drop(thread const float2& corner, thread float2& inside, constant Frame& _221, thread float3& vertexPosition, thread float2& vertexTexCoord2, thread float4& vertexColor, thread float3& vertexNormal)
{
    float life = -vertexTexCoord2.y;
    float turn_1 = vertexTexCoord2.x + (_221.time / life);
    float age = fract(turn_1);
    float number = (127.09999847412109375 * vertexTexCoord2.x) + mod(floor(turn_1), 61.0);
    if (vertexColor.z > 0.5)
    {
        float2 param = corner;
        float param_1 = age;
        float2 param_2 = inside;
        float4 _2246 = ripple(param, param_1, param_2, _221, vertexPosition, vertexColor);
        inside = param_2;
        return _2246;
    }
    float flight = age * life;
    float param_3 = number;
    float param_4 = number + 1.7000000476837158203125;
    float param_5 = number + 3.099999904632568359375;
    float3 push = float3(dice(param_3), dice(param_4), dice(param_5)) - float3(0.5);
    float param_6 = _221.time - flight;
    float param_7 = dot(vertexPosition.xz, float2(2.2999999523162841796875, 3.7000000476837158203125));
    float3 speed = vertexNormal * pumped(param_6, param_7);
    speed += (((push * 2.0) * vertexColor.y) * length(vertexNormal));
    float3 point = (vertexPosition - float3(_221.origin)) + (speed * flight);
    point.y -= ((4.905000209808349609375 * flight) * flight);
    float3 _2319 = point;
    float2 _2321 = _2319.xz + (float2(-0.959999978542327880859375, 0.2800000011920928955078125) * (((0.2199999988079071044921875 * breeze(_221)) * flight) * flight));
    point.x = _2321.x;
    point.z = _2321.y;
    speed.y -= (9.81000041961669921875 * flight);
    float3 view = (float3(_221.eye) - float3(_221.origin)) - point;
    float quick = fast::max(length(speed), 0.00999999977648258209228515625);
    float away = length(view);
    float3 along = speed / float3(quick);
    float3 aside = cross(along, view / float3(fast::max(away, 0.0500000007450580596923828125)));
    aside /= float3(fast::max(length(aside), 0.0500000007450580596923828125));
    float param_8 = number + 5.30000019073486328125;
    float size = ((0.100000001490116119384765625 * vertexColor.x) * (0.5 + (1.0 * dice(param_8)))) * (1.0 - (0.449999988079071044921875 * smoothstep(0.1500000059604644775390625, 0.60000002384185791015625, age)));
    float width = fast::max(size, 0.000600000028498470783233642578125 * away);
    point += ((((aside * corner.x) * 1.73205077648162841796875) * width) + ((along * ((3.0 * corner.y) - 1.0)) * fast::max(0.0130000002682209014892578125 * quick, 1.2999999523162841796875 * width)));
    return float4(point, (((vertexColor.w * size) / width) * smoothstep(0.0, 0.02999999932944774627685546875, age)) * smoothstep(1.0, 0.939999997615814208984375, age));
}

static inline __attribute__((always_inline))
float4 spray(constant Frame& _221, thread float3& vertexPosition, thread float2& vertexTexCoord2, thread float2& vertexTexCoord)
{
    float seed = fract(0.617999970912933349609375 * floor(vertexTexCoord2.y));
    float exposure = fract(vertexTexCoord2.y);
    float offshore = -vertexTexCoord2.x;
    float3 point = vertexPosition;
    float2 param = point.xz;
    float4 param_1 = weatherAtSea(param, _221);
    float2 state = seaState(param_1);
    float param_2 = state.x;
    float param_3 = exposure;
    float2 param_4 = point.xz;
    float param_5 = offshore;
    float param_6 = surfPower(param_2, param_3);
    Surf surf = shoreWave(param_4, param_5, param_6, _221);
    float age = (surf.phase - (surf.front * (0.449999988079071044921875 + (0.5 * seed)))) / (0.0599999986588954925537109375 + (0.0599999986588954925537109375 * seed));
    if ((age <= 0.0) || (age >= 1.0))
    {
        return float4(point - float3(_221.origin), 0.0);
    }
    float power = surf.broken * state.y;
    point.y += (surf.height + (power * (0.1500000059604644775390625 + ((((0.800000011920928955078125 + (1.7999999523162841796875 * seed)) * age) * (1.0 - age)) * 2.0))));
    float2 lateral = float2(_221.eye[0], _221.eye[2]) - point.xz;
    float2 right = float2(lateral.y, -lateral.x) / float2(fast::max(length(lateral), 0.0500000007450580596923828125));
    float size = 0.070000000298023223876953125 + ((0.1599999964237213134765625 + (0.2199999988079071044921875 * seed)) * age);
    float3 _2094 = point;
    float2 _2096 = _2094.xz + (((right * vertexTexCoord.x) * size) + ((float2(-0.959999978542327880859375, 0.2800000011920928955078125) * age) * power));
    point.x = _2096.x;
    point.z = _2096.y;
    point.y += ((vertexTexCoord.y - 0.36000001430511474609375) * size);
    return float4(point - float3(_221.origin), (((0.800000011920928955078125 - (0.60000002384185791015625 * seed)) * power) * smoothstep(0.0, 0.1500000059604644775390625, age)) * (1.0 - age));
}

static inline __attribute__((always_inline))
bool isCloth(thread const float2& held)
{
    return held.y <= (-8.0);
}

static inline __attribute__((always_inline))
float3 placedDirection(thread const float3& v, constant Draw& _548, thread uint& gl_InstanceIndex)
{
    float3 _1401;
    if (_548.surface == 12)
    {
        float3 param = v;
        float4 param_1 = placedRotation(_548, gl_InstanceIndex);
        _1401 = turn(param, param_1);
    }
    else
    {
        _1401 = fast::normalize(float3x3(_548.model[0].xyz, _548.model[1].xyz, _548.model[2].xyz) * v);
    }
    return _1401;
}

static inline __attribute__((always_inline))
Sway flagSway(thread const float& loose, thread const float3& along, thread const float3& across, thread const float2& place, thread const float& seconds, constant Frame& _221)
{
    float2 pole = place - (along.xz * loose);
    float2 param = pole;
    float param_1 = seconds;
    float param_2 = gustPhase(param, param_1);
    float param_3 = seconds;
    float speed = breeze(_221) * gust(param_2, param_3);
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
Sway hemSway(thread const float& loose, thread const bool& sheet, thread const float3& along, thread const float3& across, thread const float2& place, thread const float& seconds, constant Frame& _221)
{
    float2 param = place;
    float param_1 = seconds;
    float param_2 = gustPhase(param, param_1);
    float param_3 = seconds;
    float speed = breeze(_221) * gust(param_2, param_3);
    float phase = ((sheet ? 0.20000000298023223876953125 : 3.099999904632568359375) * dot(place, along.xz)) - ((sheet ? 2.599999904632568359375 : 4.69999980926513671875) * seconds);
    float flutter = (0.699999988079071044921875 * sin(phase)) + (0.300000011920928955078125 * sin(((sheet ? 1.0 : 2.2999999523162841796875) * phase) - (3.099999904632568359375 * seconds)));
    float push = (sheet ? 0.60000002384185791015625 : 1.0) * (((0.449999988079071044921875 * speed) * dot(across.xz, float2(-0.959999978542327880859375, 0.2800000011920928955078125))) + ((0.0500000007450580596923828125 + (0.2599999904632568359375 * speed)) * flutter));
    float swing = push / sqrt(1.0 + ((1.7999999523162841796875 * push) * push));
    return Sway{ ((across * swing) + float3(0.0, 1.0 - sqrt(1.0 - (swing * swing)), 0.0)) * loose, float3(0.0, swing, 0.0), across };
}

static inline __attribute__((always_inline))
Sway placedSway(thread const float3& point, thread const float& seconds, constant Frame& _221, constant Draw& _548, thread uint& gl_InstanceIndex, thread float2& vertexTexCoord2)
{
    float _packed = -vertexTexCoord2.y;
    float heading = mod(_packed, 8.0);
    float _1440;
    if (_548.surface == 12)
    {
        _1440 = _548.placement[2 * int(gl_InstanceIndex)].w;
    }
    else
    {
        _1440 = length(float3x3(_548.model[0].xyz, _548.model[1].xyz, _548.model[2].xyz)[0]);
    }
    float size = _1440;
    float loose = vertexTexCoord2.x * size;
    float3 param = float3(cos(heading), 0.0, sin(heading));
    float3 along = placedDirection(param, _548, gl_InstanceIndex);
    float3 param_1 = float3(-sin(heading), 0.0, cos(heading));
    float3 across = placedDirection(param_1, _548, gl_InstanceIndex);
    float2 place = point.xz + float2(_221.origin[0], _221.origin[2]);
    Sway _1492;
    if (_packed < 16.0)
    {
        float param_2 = loose;
        float3 param_3 = along;
        float3 param_4 = across;
        float2 param_5 = place;
        float param_6 = seconds;
        _1492 = flagSway(param_2, param_3, param_4, param_5, param_6, _221);
    }
    else
    {
        float param_7 = loose;
        bool param_8 = _packed >= 24.0;
        float3 param_9 = along;
        float3 param_10 = across;
        float2 param_11 = place;
        float param_12 = seconds;
        _1492 = hemSway(param_7, param_8, param_9, param_10, param_11, param_12, _221);
    }
    return _1492;
}

static inline __attribute__((always_inline))
float3 leaned(thread float3& n, thread const Sway& sway)
{
    n = fast::normalize(n);
    return fast::normalize(n + (sway.lean * dot(n, sway.across)));
}

static inline __attribute__((always_inline))
float2 wind(thread const float3& point, thread const float& seconds, constant Frame& _221, constant Draw& _548, thread float2& vertexTexCoord2, thread float2& vertexTexCoord)
{
    float2 root = (vertexTexCoord + _548.model[3].xz) + float2(_221.origin[0], _221.origin[2]);
    float2 param = root;
    float param_1 = seconds;
    float phase = gustPhase(param, param_1);
    float param_2 = phase;
    float param_3 = seconds;
    float speed = gust(param_2, param_3) * breeze(_221);
    float ripple_1 = sin((dot(point - _548.model[3].xyz, float3(2.7000000476837158203125, 1.309999942779541015625, 4.400000095367431640625)) + phase) + (3.2999999523162841796875 * seconds));
    return (float2(-0.959999978542327880859375, 0.2800000011920928955078125) + (float2(0.02999999932944774627685546875, 0.0900000035762786865234375) * ripple_1)) * (vertexTexCoord2.x * speed);
}

static inline __attribute__((always_inline))
bool hearthUV(thread const float2& st)
{
    bool _1545 = abs(st.y + 63.5) < 0.5099999904632568359375;
    bool _1565;
    if (_1545)
    {
        bool _1554 = abs(st.x + 64.0) < 4.0;
        bool _1564;
        if (!_1554)
        {
            _1564 = abs(st.x + 47.5) < 0.5099999904632568359375;
        }
        else
        {
            _1564 = _1554;
        }
        _1565 = _1564;
    }
    else
    {
        _1565 = _1545;
    }
    return _1565;
}

static inline __attribute__((always_inline))
float4 clipPosition(thread float4& p, constant Frame& _221)
{
    if (_221.pass == 1)
    {
        p.z = (p.z + p.w) * 0.5;
    }
    return p;
}

static inline __attribute__((always_inline))
float mirrorDistance(thread const float3& point, constant Frame& _221)
{
    bool _479 = _221.pass != 0;
    bool _487;
    if (!_479)
    {
        _487 = _221.reflectionPlane.y >= 0.0;
    }
    else
    {
        _487 = _479;
    }
    if (_487)
    {
        return 1.0;
    }
    if (any(_221.glass[0].xy != float2(0.0)))
    {
        return (dot(point.xz, _221.glass[0].xy) - _221.glass[0].z) - 0.0040000001899898052215576171875;
    }
    return ((point.y + _221.origin[1u]) - 0.02500000037252902984619140625) - _221.reflectionPlane.x;
}

vertex rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _221 [[buffer(0)]], constant Draw& _548 [[buffer(1)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])
{
    rpc_main_out out = {};
    float4 weather = _221.weatherHere;
    float thunder = _221.storm.w;
    float _2492;
    if (_548.surface == 0)
    {
        _2492 = _548.model[0].w;
    }
    else
    {
        _2492 = 0.0;
    }
    out.lodStep = _2492;
    if (_548.surface == 12)
    {
        float packedStep = _548.placement[(2 * int(gl_InstanceIndex)) + 1].x;
        if (abs(packedStep) >= 2.0)
        {
            out.lodStep = packedStep - sign(packedStep);
        }
    }
    out.rest = in.vertexPosition;
    float3 _2526;
    if (_548.surface == 0)
    {
        _2526 = float3(_548.model[1].w, _548.model[2].w, _548.model[3].w);
    }
    else
    {
        _2526 = float3(0.0);
    }
    out.weathered = _2526;
    bool _2541 = _548.surface == 13;
    bool _2547;
    if (_2541)
    {
        _2547 = in.vertexTexCoord2.y >= 0.0;
    }
    else
    {
        _2547 = _2541;
    }
    bool _2553;
    if (_2547)
    {
        _2553 = in.vertexTexCoord2.y < 2.0;
    }
    else
    {
        _2553 = _2547;
    }
    bool _2560;
    if (_2553)
    {
        float param = in.vertexTexCoord2.y;
        _2560 = flaky(param, _221);
    }
    else
    {
        _2560 = _2553;
    }
    bool drifting = _2560;
    float2 corner = in.vertexTexCoord;
    float3 _2565;
    if (drifting)
    {
        float2 param_1;
        float3 _2569 = flake(param_1, _221, in.vertexPosition, in.vertexTexCoord2, in.vertexTexCoord);
        corner = param_1;
        _2565 = _2569;
    }
    else
    {
        float3 _2575;
        if (_548.surface == 13)
        {
            _2575 = raindrop(_221, in.vertexPosition, in.vertexTexCoord2, in.vertexTexCoord);
        }
        else
        {
            _2575 = placedPosition(_221, _548, gl_InstanceIndex, in.vertexPosition);
        }
        _2565 = _2575;
    }
    float3 point = _2565;
    bool _2587 = _221.tracking > 0.0;
    bool _2593;
    if (_2587)
    {
        _2593 = _548.surface == 0;
    }
    else
    {
        _2593 = _2587;
    }
    float3 _2594;
    if (_2593)
    {
        _2594 = float3((_548.formerModel * float4(in.vertexPosition, 1.0)).xyz);
    }
    else
    {
        _2594 = point;
    }
    out.former = _2594;
    float3 _2616;
    if (_548.surface == 12)
    {
        float3 param_2 = in.vertexNormal;
        float4 param_3 = placedRotation(_548, gl_InstanceIndex);
        _2616 = turn(param_2, param_3);
    }
    else
    {
        float3 _2628;
        if (_548.surface == 13)
        {
            _2628 = in.vertexNormal;
        }
        else
        {
            _2628 = float3x3(_548.model[0].xyz, _548.model[1].xyz, _548.model[2].xyz) * in.vertexNormal;
        }
        _2616 = _2628;
    }
    out.normal = _2616;
    bool _2648 = _548.surface == 0;
    bool _2654;
    if (_2648)
    {
        _2654 = _221.pass == 0;
    }
    else
    {
        _2654 = _2648;
    }
    bool _2665;
    if (_2654)
    {
        _2665 = int((in.vertexColor.w * 255.0) + 0.5) == 7;
    }
    else
    {
        _2665 = _2654;
    }
    if (_2665)
    {
        float away = length((point.xz + float2(_221.origin[0], _221.origin[2])) - float2(_221.eye[0], _221.eye[2]));
        float2 param_4 = point.xz + float2(_221.origin[0], _221.origin[2]);
        float param_5 = fast::max(-in.vertexTexCoord.x, 0.0);
        float param_6 = in.vertexColor.z;
        float param_7 = away;
        point.y += seaHeight(param_4, param_5, param_6, param_7, _221);
        out.former = point;
    }
    bool _2706 = _548.surface == 0;
    bool _2716;
    if (_2706)
    {
        _2716 = int((in.vertexColor.w * 255.0) + 0.5) == 47;
    }
    else
    {
        _2716 = _2706;
    }
    bool pictured = _2716;
    if (pictured)
    {
        float3 param_8 = point;
        float3 param_9 = in.vertexNormal;
        float param_10 = in.vertexTexCoord.y;
        float3 param_11 = (float3(_221.eye) - float3(_221.origin)) - point;
        Card card = cardFacing(param_8, param_9, param_10, param_11);
        Card param_12 = card;
        float2 param_13 = in.vertexTexCoord;
        float3 _2741 = cardCorner(param_12, param_13);
        point = _2741;
        out.former = _2741;
        out.normal = card.view;
    }
    out.tint = in.vertexColor;
    out.uv = corner;
    bool _2752 = _548.surface == 13;
    bool _2765;
    if (_2752)
    {
        bool _2757 = in.vertexTexCoord2.y >= 2.0;
        bool _2764;
        if (!_2757)
        {
            _2764 = in.vertexTexCoord2.y < 0.0;
        }
        else
        {
            _2764 = _2757;
        }
        _2765 = _2764;
    }
    else
    {
        _2765 = _2752;
    }
    if (_2765)
    {
        float4 _2772;
        if (in.vertexTexCoord2.y < 0.0)
        {
            float2 param_14 = in.vertexTexCoord;
            float2 param_15 = out.uv;
            float4 _2779 = drop(param_14, param_15, _221, in.vertexPosition, in.vertexTexCoord2, in.vertexColor, in.vertexNormal);
            out.uv = param_15;
            _2772 = _2779;
        }
        else
        {
            _2772 = spray(_221, in.vertexPosition, in.vertexTexCoord2, in.vertexTexCoord);
        }
        float4 moved = _2772;
        point = moved.xyz;
        out.tint.w = moved.w;
    }
    out.secondary = in.vertexTexCoord2;
    bool _2793 = _221.pass == 0;
    bool _2799;
    if (_2793)
    {
        float2 param_16 = in.vertexTexCoord2;
        _2799 = isCloth(param_16);
    }
    else
    {
        _2799 = _2793;
    }
    if (_2799)
    {
        float3 param_17 = point;
        float param_18 = _221.time;
        Sway sway = placedSway(param_17, param_18, _221, _548, gl_InstanceIndex, in.vertexTexCoord2);
        float3 _2812;
        if (_221.tracking > 0.0)
        {
            float3 param_19 = point;
            float param_20 = _221.previousTime;
            _2812 = placedSway(param_19, param_20, _221, _548, gl_InstanceIndex, in.vertexTexCoord2).shift;
        }
        else
        {
            _2812 = sway.shift;
        }
        out.former += _2812;
        point += sway.shift;
        float3 param_21 = out.normal;
        Sway param_22 = sway;
        float3 _2837 = leaned(param_21, param_22);
        out.normal = _2837;
        out.secondary = float2(0.0);
    }
    out.offset = point;
    bool _2842 = _548.surface == 0;
    bool _2849;
    if (_2842)
    {
        _2849 = in.vertexTexCoord2.y == (-4.0);
    }
    else
    {
        _2849 = _2842;
    }
    if (_2849)
    {
        float2 _2856;
        if (_221.pass == 0)
        {
            float3 param_23 = point;
            float param_24 = _221.time;
            _2856 = wind(param_23, param_24, _221, _548, in.vertexTexCoord2, in.vertexTexCoord);
        }
        else
        {
            _2856 = float2(0.0);
        }
        float2 bend = _2856;
        if (_221.tracking > 0.0)
        {
            float3 param_25 = point;
            float param_26 = _221.previousTime;
            float3 _2880 = out.former;
            float2 _2882 = _2880.xz + (wind(param_25, param_26, _221, _548, in.vertexTexCoord2, in.vertexTexCoord) - bend);
            out.former.x = _2882.x;
            out.former.z = _2882.y;
        }
        float3 _2888 = point;
        float2 _2890 = _2888.xz + bend;
        point.x = _2890.x;
        point.z = _2890.y;
        int corner_1 = spvSMod(int(gl_VertexIndex), 3);
        out.uv = float2(float(corner_1 == 1), float(corner_1 == 2));
    }
    bool _2908 = _548.surface == 12;
    bool _2914;
    if (_2908)
    {
        float2 param_27 = out.uv;
        _2914 = hearthUV(param_27);
    }
    else
    {
        _2914 = _2908;
    }
    if (_2914)
    {
        float4 place = _548.placement[2 * int(gl_InstanceIndex)];
        out.secondary.x = fract(dot(place.xz, float2(0.17299999296665191650390625, 0.3170000016689300537109375))) * 17.0;
        if (out.uv.x > (-49.0))
        {
            float tip = out.uv.y + 64.0;
            float phase = ((out.uv.x + 48.0) * 43.0) + out.secondary.x;
            float wave = (_221.time * 8.69999980926513671875) + phase;
            float3 _2985 = point;
            float2 _2987 = _2985.xz + (((float2(sin(wave - (tip * 4.099999904632568359375)), cos((wave * 0.790000021457672119140625) - (tip * 4.80000019073486328125))) * 0.075999997556209564208984375) + (float2(-0.959999978542327880859375, 0.2800000011920928955078125) * (0.04500000178813934326171875 * tip))) * (place.w * tip));
            point.x = _2987.x;
            point.z = _2987.y;
            point.y += ((place.w * tip) * ((0.079000003635883331298828125 * sin(wave)) + (0.048000000417232513427734375 * sin(wave * 1.7200000286102294921875))));
        }
    }
    int pane = int((in.vertexColor.w * 255.0) + 0.5) - 25;
    bool _3022 = _548.surface == 0;
    bool _3028;
    if (_3022)
    {
        _3028 = _221.pass == 0;
    }
    else
    {
        _3028 = _3022;
    }
    if ((_3028 && (pane >= 0)) && (pane < 4))
    {
        int corner_2 = spvSMod(int(gl_VertexIndex), 3);
        out.uv = float2(float(corner_2 > 0), float(corner_2 == 2));
        if (pane >= 2)
        {
            out.uv = float2(float(corner_2 == 1), float(corner_2 > 0));
        }
        out.tint.w = float(25 + (pane & 1)) / 255.0;
        float3 cornerCell = floor(in.vertexPosition + float3(0.37000000476837158203125)) + round(_548.model[3].xyz + float3(_221.origin));
        float key = mod(dot(cornerCell, float3(432.0, 137.0, 581.0)), 1021.0);
        float2 _3089;
        if (corner_2 == 0)
        {
            _3089 = float2(key, 1.0);
        }
        else
        {
            _3089 = float2(0.0);
        }
        out.secondary = _3089;
    }
    float4 param_28 = _221.viewProjection * float4(point, 1.0);
    float4 _3109 = clipPosition(param_28, _221);
    out.gl_Position = _3109;
    float3 param_29 = point;
    out.gl_ClipDistance[0] = mirrorDistance(param_29, _221);
    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
    return out;
}
