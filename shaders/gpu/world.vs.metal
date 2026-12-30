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
};

struct Draw
{
    float4x4 model;
    int surface;
    float4x4 formerModel;
    float4 placement[128];
};

constant spvUnsafeArray<float4, 5> _398 = spvUnsafeArray<float4, 5>({ float4(-0.959999978542327880859375, 0.2800000011920928955078125, 0.12080000340938568115234375, 1.0887000560760498046875), float4(-0.998899996280670166015625, -0.0478000007569789886474609375, 0.19040000438690185546875, 1.36670005321502685546875), float4(-0.71619999408721923828125, 0.697899997234344482421875, 0.3307000100612640380859375, 1.8011000156402587890625), float4(-0.8931000232696533203125, -0.4499000012874603271484375, 0.50269997119903564453125, 2.2205998897552490234375), float4(-0.28799998760223388671875, 0.95759999752044677734375, 0.757000029087066650390625, 2.725100040435791015625) });
constant spvUnsafeArray<float2, 5> _419 = spvUnsafeArray<float2, 5>({ float2(0.4199999868869781494140625, 0.1599999964237213134765625), float2(0.23999999463558197021484375, 0.17000000178813934326171875), float2(0.0599999986588954925537109375, 0.2700000107288360595703125), float2(0.0, 0.189999997615814208984375), float2(0.0, 0.119999997317790985107421875) });

struct rpc_main_out
{
    float3 offset [[user(locn0)]];
    float3 normal [[user(locn1)]];
    float4 tint [[user(locn2)]];
    float2 uv [[user(locn3)]];
    float2 secondary [[user(locn4)]];
    float lodStep [[user(locn5)]];
    float3 former [[user(locn7)]];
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
float3 raindrop(constant Frame& _142, thread float3& vertexPosition, thread float2& vertexTexCoord2, thread float2& vertexTexCoord)
{
    float3 point = vertexPosition;
    float2 lateral = float2(_142.eye[0], _142.eye[2]) - point.xz;
    float distanceXZ = fast::max(length(lateral), 0.0500000007450580596923828125);
    float seed = vertexTexCoord2.y;
    float height = fract(vertexTexCoord2.x - (_142.time * (0.670000016689300537109375 + (0.180000007152557373046875 * seed)))) * 11.0;
    height += ((vertexTexCoord.y * (0.14000000059604644775390625 + (0.12999999523162841796875 * seed))) * (1.0 + (1.10000002384185791015625 * _142.storm.w)));
    point.y += height;
    float2 param = point.xz;
    float param_1 = _142.time;
    float param_2 = gustPhase(param, param_1);
    float param_3 = _142.time;
    float tilt = 0.088500000536441802978515625 + ((0.300000011920928955078125 * _142.storm.w) * gust(param_2, param_3));
    float3 _1062 = point;
    float2 _1064 = _1062.xz + ((float2(-0.959999978542327880859375, 0.2800000011920928955078125) * tilt) * height);
    point.x = _1064.x;
    point.z = _1064.y;
    float2 right = float2(lateral.y, -lateral.x) / float2(distanceXZ);
    float3 _1095 = point;
    float2 _1097 = _1095.xz + (((right * vertexTexCoord.x) * (0.00200000009499490261077880859375 + (0.00069999997504055500030517578125 * distanceXZ))) * (1.0 + (0.60000002384185791015625 * _142.storm.w)));
    point.x = _1097.x;
    point.z = _1097.y;
    return point - float3(_142.origin);
}

static inline __attribute__((always_inline))
float4 placedRotation(constant Draw& _250, thread uint& gl_InstanceIndex)
{
    float4 q = _250.placement[(2 * int(gl_InstanceIndex)) + 1];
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
float3 placedPosition(constant Frame& _142, constant Draw& _250, thread uint& gl_InstanceIndex, thread float3& vertexPosition)
{
    if (_250.surface != 12)
    {
        return float3((_250.model * float4(vertexPosition, 1.0)).xyz);
    }
    float4 place = _250.placement[2 * int(gl_InstanceIndex)];
    float4 rotation = placedRotation(_250, gl_InstanceIndex);
    float3 param = vertexPosition;
    float4 param_1 = rotation;
    return (place.xyz - float3(_142.origin)) + (turn(param, param_1) * place.w);
}

static inline __attribute__((always_inline))
float2 seaState(constant Frame& _142)
{
    float swell = ((0.3300000131130218505859375 + (0.20000000298023223876953125 * _142.weatherHere.x)) + (0.319999992847442626953125 * _142.weatherHere.y)) + (0.1500000059604644775390625 * _142.weatherHere.w);
    float wind = (0.12999999523162841796875 + ((0.3400000035762786865234375 * _142.weatherHere.x) * (1.0 - (0.64999997615814208984375 * _142.weatherHere.z)))) + (0.63999998569488525390625 * _142.weatherHere.y);
    return fast::clamp(float2(swell, wind), float2(0.0), float2(1.0));
}

static inline __attribute__((always_inline))
float3 openWaves(thread const float2& p, thread const float2& state, thread const float& pixel, constant Frame& _142)
{
    float3 sum = float3(0.0);
    for (int i = 0; i < 5; i++)
    {
        float4 wave = _398[i];
        float height = dot(_419[i], state) * (1.0 - smoothstep(0.699999988079071044921875, 2.2000000476837158203125, wave.z * pixel));
        float phase = (wave.z * dot(wave.xy, p)) - (wave.w * _142.time);
        float peak = (0.89999997615814208984375 * height) * wave.z;
        sum.x += (height * (cos(phase) + (peak * cos(2.0 * phase))));
        float3 _489 = sum;
        float2 _491 = _489.yz - (wave.xy * ((height * wave.z) * (sin(phase) + ((2.0 * peak) * sin(2.0 * phase)))));
        sum.y = _491.x;
        sum.z = _491.y;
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
float surfCycle(thread const float2& p, thread const float& offshore, constant Frame& _142)
{
    float bend = (0.300000011920928955078125 * sin((0.01750000007450580596923828125 * p.x) + (1.2999999523162841796875 * sin(0.01200000010430812835693359375 * p.y)))) + (0.23999999463558197021484375 * sin((0.0243999995291233062744140625 * p.y) - (0.010300000198185443878173828125 * p.x)));
    return ((_142.time / 7.400000095367431640625) + ((2.4100000858306884765625 * (sqrt(offshore + 2.0) - 1.414000034332275390625)) / 7.400000095367431640625)) + bend;
}

static inline __attribute__((always_inline))
float surfStrength(thread const float& number)
{
    return 0.63999998569488525390625 + ((0.36000001430511474609375 * sin(2.400000095367431640625 * number)) * sin((0.769999980926513671875 * number) + 1.0));
}

static inline __attribute__((always_inline))
Surf shoreWave(thread const float2& p, thread const float& offshore, thread const float& power, constant Frame& _142)
{
    float2 param = p;
    float param_1 = offshore;
    float cycle = surfCycle(param, param_1, _142);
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
    float _667;
    if (phase < front)
    {
        _667 = phase / front;
    }
    else
    {
        _667 = (1.0 - phase) / (1.0 - front);
    }
    float u = _667;
    float rise = (u * u) * (3.0 - (2.0 * u));
    float steep = (6.0 * u) * (1.0 - u);
    float _699;
    if (phase < front)
    {
        _699 = 1.0 / front;
    }
    else
    {
        _699 = (-1.0) / (1.0 - front);
    }
    steep *= _699;
    float slope = (((((-2.0) * height) * rise) * steep) * 1.20500004291534423828125) / (7.400000095367431640625 * sqrt(offshore + 2.0));
    return Surf{ ((height * rise) * rise) - (0.300000011920928955078125 * mean), slope, smoothstep(0.800000011920928955078125, 1.25, wanted / limit), phase, front };
}

static inline __attribute__((always_inline))
float seaHeight(thread const float2& p, thread const float& offshore, thread const float& exposure, thread const float& distanceToEye, constant Frame& _142)
{
    float _772;
    if (_142.fogDistance > 0.0)
    {
        _772 = _142.fogDistance;
    }
    else
    {
        _772 = 3140.0;
    }
    float reach = 0.039999999105930328369140625 * _772;
    float share = 1.0 - smoothstep(0.550000011920928955078125 * reach, reach, distanceToEye);
    if (share <= 0.0)
    {
        return 0.0;
    }
    float2 state = seaState(_142);
    float2 param = p;
    float2 param_1 = state;
    float param_2 = 0.0;
    float param_3 = offshore;
    float open = (openWaves(param, param_1, param_2, _142).x * exposure) * openShare(param_3);
    float param_4 = state.x;
    float param_5 = exposure;
    float2 param_6 = p;
    float param_7 = offshore;
    float param_8 = surfPower(param_4, param_5);
    return share * (open + shoreWave(param_6, param_7, param_8, _142).height);
}

static inline __attribute__((always_inline))
Card cardFacing(thread const float3& point, thread const float3& shape, thread const float& corner, thread const float3& toward)
{
    Card card;
    card.height = shape.x;
    card.middle = point + float3(0.0, (0.4900000095367431640625 - corner) * shape.x, 0.0);
    float3 dir = fast::normalize(toward);
    float level0 = length(dir.xz);
    float3 _894;
    if (level0 > 0.001000000047497451305389404296875)
    {
        _894 = float3(dir.z, 0.0, -dir.x) / float3(level0);
    }
    else
    {
        _894 = float3(1.0, 0.0, 0.0);
    }
    card.side = _894;
    card.up = cross(dir, card.side);
    float around = precise::atan2(dir.x, dir.z) - shape.y;
    float above = degrees(asin(fast::clamp(dir.y, 0.0, 1.0)));
    float _938;
    if (above < 30.0)
    {
        _938 = above / 30.0;
    }
    else
    {
        _938 = 0.5 + (above / 60.0);
    }
    card.view = float3(fract(around / 6.283185482025146484375) * 8.0, _938, shape.z);
    return card;
}

static inline __attribute__((always_inline))
float3 cardCorner(thread const Card& card, thread const float2& corner)
{
    float2 at = ((corner - float2(0.5)) * float2(0.660000026226043701171875, 1.13999998569488525390625)) * card.height;
    return (card.middle + (card.side * at.x)) + (card.up * at.y);
}

static inline __attribute__((always_inline))
float4 ripple(thread const float2& corner, thread const float& age, thread float2& inside, constant Frame& _142, thread float3& vertexPosition, thread float4& vertexColor)
{
    inside = float2(1.73205077648162841796875 * corner.x, 1.0 - (3.0 * corner.y));
    float3 point = vertexPosition - float3(_142.origin);
    float3 _1327 = point;
    float2 _1329 = _1327.xz + (((inside * 2.0) * vertexColor.x) * (0.119999997317790985107421875 + (0.87999999523162841796875 * age)));
    point.x = _1329.x;
    point.z = _1329.y;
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
float breeze(constant Frame& _142)
{
    return ((0.319999992847442626953125 + (0.25 * _142.weatherHere.x)) + (0.430000007152557373046875 * _142.weatherHere.y)) + (0.550000011920928955078125 * _142.storm.w);
}

static inline __attribute__((always_inline))
float4 drop(thread const float2& corner, thread float2& inside, constant Frame& _142, thread float3& vertexPosition, thread float2& vertexTexCoord2, thread float4& vertexColor, thread float3& vertexNormal)
{
    float life = -vertexTexCoord2.y;
    float turn_1 = vertexTexCoord2.x + (_142.time / life);
    float age = fract(turn_1);
    float number = (127.09999847412109375 * vertexTexCoord2.x) + mod(floor(turn_1), 61.0);
    if (vertexColor.z > 0.5)
    {
        float2 param = corner;
        float param_1 = age;
        float2 param_2 = inside;
        float4 _1388 = ripple(param, param_1, param_2, _142, vertexPosition, vertexColor);
        inside = param_2;
        return _1388;
    }
    float flight = age * life;
    float param_3 = number;
    float param_4 = number + 1.7000000476837158203125;
    float param_5 = number + 3.099999904632568359375;
    float3 push = float3(dice(param_3), dice(param_4), dice(param_5)) - float3(0.5);
    float param_6 = _142.time - flight;
    float param_7 = dot(vertexPosition.xz, float2(2.2999999523162841796875, 3.7000000476837158203125));
    float3 speed = vertexNormal * pumped(param_6, param_7);
    speed += (((push * 2.0) * vertexColor.y) * length(vertexNormal));
    float3 point = (vertexPosition - float3(_142.origin)) + (speed * flight);
    point.y -= ((4.905000209808349609375 * flight) * flight);
    float3 _1464 = point;
    float2 _1466 = _1464.xz + (float2(-0.959999978542327880859375, 0.2800000011920928955078125) * (((0.2199999988079071044921875 * breeze(_142)) * flight) * flight));
    point.x = _1466.x;
    point.z = _1466.y;
    speed.y -= (9.81000041961669921875 * flight);
    float3 view = (float3(_142.eye) - float3(_142.origin)) - point;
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
float4 spray(constant Frame& _142, thread float3& vertexPosition, thread float2& vertexTexCoord2, thread float2& vertexTexCoord)
{
    float seed = fract(0.617999970912933349609375 * floor(vertexTexCoord2.y));
    float exposure = fract(vertexTexCoord2.y);
    float offshore = -vertexTexCoord2.x;
    float3 point = vertexPosition;
    float param = seaState(_142).x;
    float param_1 = exposure;
    float2 param_2 = point.xz;
    float param_3 = offshore;
    float param_4 = surfPower(param, param_1);
    Surf surf = shoreWave(param_2, param_3, param_4, _142);
    float age = (surf.phase - (surf.front * (0.449999988079071044921875 + (0.5 * seed)))) / (0.0599999986588954925537109375 + (0.0599999986588954925537109375 * seed));
    if ((age <= 0.0) || (age >= 1.0))
    {
        return float4(point - float3(_142.origin), 0.0);
    }
    float power = surf.broken * seaState(_142).y;
    point.y += (surf.height + (power * (0.1500000059604644775390625 + ((((0.800000011920928955078125 + (1.7999999523162841796875 * seed)) * age) * (1.0 - age)) * 2.0))));
    float2 lateral = float2(_142.eye[0], _142.eye[2]) - point.xz;
    float2 right = float2(lateral.y, -lateral.x) / float2(fast::max(length(lateral), 0.0500000007450580596923828125));
    float size = 0.070000000298023223876953125 + ((0.1599999964237213134765625 + (0.2199999988079071044921875 * seed)) * age);
    float3 _1235 = point;
    float2 _1237 = _1235.xz + (((right * vertexTexCoord.x) * size) + ((float2(-0.959999978542327880859375, 0.2800000011920928955078125) * age) * power));
    point.x = _1237.x;
    point.z = _1237.y;
    point.y += ((vertexTexCoord.y - 0.36000001430511474609375) * size);
    return float4(point - float3(_142.origin), (((0.800000011920928955078125 - (0.60000002384185791015625 * seed)) * power) * smoothstep(0.0, 0.1500000059604644775390625, age)) * (1.0 - age));
}

static inline __attribute__((always_inline))
float2 wind(thread const float3& point, thread const float& seconds, constant Frame& _142, constant Draw& _250, thread float2& vertexTexCoord2, thread float2& vertexTexCoord)
{
    float2 root = (vertexTexCoord + _250.model[3].xz) + float2(_142.origin[0], _142.origin[2]);
    float2 param = root;
    float param_1 = seconds;
    float phase = gustPhase(param, param_1);
    float param_2 = phase;
    float param_3 = seconds;
    float speed = gust(param_2, param_3) * breeze(_142);
    float ripple_1 = sin((dot(point - _250.model[3].xyz, float3(2.7000000476837158203125, 1.309999942779541015625, 4.400000095367431640625)) + phase) + (3.2999999523162841796875 * seconds));
    return (float2(-0.959999978542327880859375, 0.2800000011920928955078125) + (float2(0.02999999932944774627685546875, 0.0900000035762786865234375) * ripple_1)) * (vertexTexCoord2.x * speed);
}

static inline __attribute__((always_inline))
float4 clipPosition(thread float4& p, constant Frame& _142)
{
    if (_142.pass == 1)
    {
        p.z = (p.z + p.w) * 0.5;
    }
    return p;
}

static inline __attribute__((always_inline))
float mirrorDistance(thread const float3& point, constant Frame& _142)
{
    bool _176 = _142.pass != 0;
    bool _186;
    if (!_176)
    {
        _186 = _142.reflectionPlane.y >= 0.0;
    }
    else
    {
        _186 = _176;
    }
    if (_186)
    {
        return 1.0;
    }
    if (any(_142.glass[0].xy != float2(0.0)))
    {
        return (dot(point.xz, _142.glass[0].xy) - _142.glass[0].z) - 0.0040000001899898052215576171875;
    }
    return ((point.y + _142.origin[1u]) - 0.02500000037252902984619140625) - _142.reflectionPlane.x;
}

vertex rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _142 [[buffer(0)]], constant Draw& _250 [[buffer(1)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])
{
    rpc_main_out out = {};
    float4 weather = _142.weatherHere;
    float thunder = _142.storm.w;
    float _1637;
    if (_250.surface == 0)
    {
        _1637 = _250.model[0].w;
    }
    else
    {
        _1637 = 0.0;
    }
    out.lodStep = _1637;
    if (_250.surface == 12)
    {
        float packedStep = _250.placement[(2 * int(gl_InstanceIndex)) + 1].x;
        if (abs(packedStep) >= 2.0)
        {
            out.lodStep = packedStep - sign(packedStep);
        }
    }
    float3 _1668;
    if (_250.surface == 13)
    {
        _1668 = raindrop(_142, in.vertexPosition, in.vertexTexCoord2, in.vertexTexCoord);
    }
    else
    {
        _1668 = placedPosition(_142, _250, gl_InstanceIndex, in.vertexPosition);
    }
    float3 point = _1668;
    bool _1680 = _142.tracking > 0.0;
    bool _1686;
    if (_1680)
    {
        _1686 = _250.surface == 0;
    }
    else
    {
        _1686 = _1680;
    }
    float3 _1687;
    if (_1686)
    {
        _1687 = float3((_250.formerModel * float4(in.vertexPosition, 1.0)).xyz);
    }
    else
    {
        _1687 = point;
    }
    out.former = _1687;
    float3 _1709;
    if (_250.surface == 12)
    {
        float3 param = in.vertexNormal;
        float4 param_1 = placedRotation(_250, gl_InstanceIndex);
        _1709 = turn(param, param_1);
    }
    else
    {
        float3 _1721;
        if (_250.surface == 13)
        {
            _1721 = in.vertexNormal;
        }
        else
        {
            _1721 = float3x3(_250.model[0].xyz, _250.model[1].xyz, _250.model[2].xyz) * in.vertexNormal;
        }
        _1709 = _1721;
    }
    out.normal = _1709;
    bool _1742 = _250.surface == 0;
    bool _1748;
    if (_1742)
    {
        _1748 = _142.pass == 0;
    }
    else
    {
        _1748 = _1742;
    }
    bool _1759;
    if (_1748)
    {
        _1759 = int((in.vertexColor.w * 255.0) + 0.5) == 7;
    }
    else
    {
        _1759 = _1748;
    }
    if (_1759)
    {
        float away = length((point.xz + float2(_142.origin[0], _142.origin[2])) - float2(_142.eye[0], _142.eye[2]));
        float2 param_2 = point.xz + float2(_142.origin[0], _142.origin[2]);
        float param_3 = fast::max(-in.vertexTexCoord.x, 0.0);
        float param_4 = in.vertexColor.z;
        float param_5 = away;
        point.y += seaHeight(param_2, param_3, param_4, param_5, _142);
        out.former = point;
    }
    bool _1801 = _250.surface == 0;
    bool _1811;
    if (_1801)
    {
        _1811 = int((in.vertexColor.w * 255.0) + 0.5) == 47;
    }
    else
    {
        _1811 = _1801;
    }
    bool pictured = _1811;
    if (pictured)
    {
        float3 param_6 = point;
        float3 param_7 = in.vertexNormal;
        float param_8 = in.vertexTexCoord.y;
        float3 param_9 = (float3(_142.eye) - float3(_142.origin)) - point;
        Card card = cardFacing(param_6, param_7, param_8, param_9);
        Card param_10 = card;
        float2 param_11 = in.vertexTexCoord;
        float3 _1836 = cardCorner(param_10, param_11);
        point = _1836;
        out.former = _1836;
        out.normal = card.view;
    }
    out.tint = in.vertexColor;
    out.uv = in.vertexTexCoord;
    bool _1847 = _250.surface == 13;
    bool _1860;
    if (_1847)
    {
        bool _1852 = in.vertexTexCoord2.y >= 2.0;
        bool _1859;
        if (!_1852)
        {
            _1859 = in.vertexTexCoord2.y < 0.0;
        }
        else
        {
            _1859 = _1852;
        }
        _1860 = _1859;
    }
    else
    {
        _1860 = _1847;
    }
    if (_1860)
    {
        float4 _1867;
        if (in.vertexTexCoord2.y < 0.0)
        {
            float2 param_12 = in.vertexTexCoord;
            float2 param_13 = out.uv;
            float4 _1874 = drop(param_12, param_13, _142, in.vertexPosition, in.vertexTexCoord2, in.vertexColor, in.vertexNormal);
            out.uv = param_13;
            _1867 = _1874;
        }
        else
        {
            _1867 = spray(_142, in.vertexPosition, in.vertexTexCoord2, in.vertexTexCoord);
        }
        float4 moved = _1867;
        point = moved.xyz;
        out.tint.w = moved.w;
    }
    out.offset = point;
    bool _1888 = _250.surface == 0;
    bool _1895;
    if (_1888)
    {
        _1895 = in.vertexTexCoord2.y == (-4.0);
    }
    else
    {
        _1895 = _1888;
    }
    if (_1895)
    {
        float2 _1902;
        if (_142.pass == 0)
        {
            float3 param_14 = point;
            float param_15 = _142.time;
            _1902 = wind(param_14, param_15, _142, _250, in.vertexTexCoord2, in.vertexTexCoord);
        }
        else
        {
            _1902 = float2(0.0);
        }
        float2 bend = _1902;
        if (_142.tracking > 0.0)
        {
            float3 param_16 = point;
            float param_17 = _142.previousTime;
            float3 _1927 = out.former;
            float2 _1929 = _1927.xz + (wind(param_16, param_17, _142, _250, in.vertexTexCoord2, in.vertexTexCoord) - bend);
            out.former.x = _1929.x;
            out.former.z = _1929.y;
        }
        float3 _1935 = point;
        float2 _1937 = _1935.xz + bend;
        point.x = _1937.x;
        point.z = _1937.y;
        int corner = spvSMod(int(gl_VertexIndex), 3);
        out.uv = float2(float(corner == 1), float(corner == 2));
    }
    out.secondary = in.vertexTexCoord2;
    int pane = int((in.vertexColor.w * 255.0) + 0.5) - 25;
    bool _1964 = _250.surface == 0;
    bool _1970;
    if (_1964)
    {
        _1970 = _142.pass == 0;
    }
    else
    {
        _1970 = _1964;
    }
    if ((_1970 && (pane >= 0)) && (pane < 4))
    {
        int corner_1 = spvSMod(int(gl_VertexIndex), 3);
        out.uv = float2(float(corner_1 > 0), float(corner_1 == 2));
        if (pane >= 2)
        {
            out.uv = float2(float(corner_1 == 1), float(corner_1 > 0));
        }
        out.tint.w = float(25 + (pane & 1)) / 255.0;
        float3 cornerCell = floor(in.vertexPosition + float3(0.37000000476837158203125)) + round(_250.model[3].xyz + float3(_142.origin));
        float key = mod(dot(cornerCell, float3(432.0, 137.0, 581.0)), 1021.0);
        float2 _2031;
        if (corner_1 == 0)
        {
            _2031 = float2(key, 1.0);
        }
        else
        {
            _2031 = float2(0.0);
        }
        out.secondary = _2031;
    }
    float4 param_18 = _142.viewProjection * float4(point, 1.0);
    float4 _2051 = clipPosition(param_18, _142);
    out.gl_Position = _2051;
    float3 param_19 = point;
    out.gl_ClipDistance[0] = mirrorDistance(param_19, _142);
    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
    return out;
}
