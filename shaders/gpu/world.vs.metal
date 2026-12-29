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

struct Surf
{
    float height;
    float slope;
    float broken;
    float phase;
    float front;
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
    float4 weather;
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
    float4 contact[64];
};

struct Draw
{
    float4x4 model;
    int surface;
    float4x4 formerModel;
    float4 placement[128];
};

constant spvUnsafeArray<float4, 5> _355 = spvUnsafeArray<float4, 5>({ float4(-0.959999978542327880859375, 0.2800000011920928955078125, 0.12080000340938568115234375, 1.0887000560760498046875), float4(-0.998899996280670166015625, -0.0478000007569789886474609375, 0.19040000438690185546875, 1.36670005321502685546875), float4(-0.71619999408721923828125, 0.697899997234344482421875, 0.3307000100612640380859375, 1.8011000156402587890625), float4(-0.8931000232696533203125, -0.4499000012874603271484375, 0.50269997119903564453125, 2.2205998897552490234375), float4(-0.28799998760223388671875, 0.95759999752044677734375, 0.757000029087066650390625, 2.725100040435791015625) });
constant spvUnsafeArray<float2, 5> _376 = spvUnsafeArray<float2, 5>({ float2(0.4199999868869781494140625, 0.1599999964237213134765625), float2(0.23999999463558197021484375, 0.17000000178813934326171875), float2(0.0599999986588954925537109375, 0.2700000107288360595703125), float2(0.0, 0.189999997615814208984375), float2(0.0, 0.119999997317790985107421875) });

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
float3 raindrop(constant Frame& _106, thread float3& vertexPosition, thread float2& vertexTexCoord2, thread float2& vertexTexCoord)
{
    float3 point = vertexPosition;
    float2 lateral = float2(_106.eye[0], _106.eye[2]) - point.xz;
    float distanceXZ = fast::max(length(lateral), 0.0500000007450580596923828125);
    float seed = vertexTexCoord2.y;
    float height = fract(vertexTexCoord2.x - (_106.time * (0.670000016689300537109375 + (0.180000007152557373046875 * seed)))) * 11.0;
    height += (vertexTexCoord.y * (0.14000000059604644775390625 + (0.12999999523162841796875 * seed)));
    point.y += height;
    float3 _877 = point;
    float2 _879 = _877.xz + (float2(-0.085000000894069671630859375, 0.0240000002086162567138671875) * height);
    point.x = _879.x;
    point.z = _879.y;
    float2 right = float2(lateral.y, -lateral.x) / float2(distanceXZ);
    float3 _904 = point;
    float2 _906 = _904.xz + ((right * vertexTexCoord.x) * (0.00200000009499490261077880859375 + (0.00069999997504055500030517578125 * distanceXZ)));
    point.x = _906.x;
    point.z = _906.y;
    return point - float3(_106.origin);
}

static inline __attribute__((always_inline))
float4 placedRotation(constant Draw& _206, thread uint& gl_InstanceIndex)
{
    float4 q = _206.placement[(2 * int(gl_InstanceIndex)) + 1];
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
float3 placedPosition(constant Frame& _106, constant Draw& _206, thread uint& gl_InstanceIndex, thread float3& vertexPosition)
{
    if (_206.surface != 12)
    {
        return float3((_206.model * float4(vertexPosition, 1.0)).xyz);
    }
    float4 place = _206.placement[2 * int(gl_InstanceIndex)];
    float4 rotation = placedRotation(_206, gl_InstanceIndex);
    float3 param = vertexPosition;
    float4 param_1 = rotation;
    return (place.xyz - float3(_106.origin)) + (turn(param, param_1) * place.w);
}

static inline __attribute__((always_inline))
float2 seaState(constant Frame& _106)
{
    float swell = ((0.3300000131130218505859375 + (0.20000000298023223876953125 * _106.weather.x)) + (0.319999992847442626953125 * _106.weather.y)) + (0.1500000059604644775390625 * _106.weather.w);
    float wind = (0.12999999523162841796875 + ((0.3400000035762786865234375 * _106.weather.x) * (1.0 - (0.64999997615814208984375 * _106.weather.z)))) + (0.63999998569488525390625 * _106.weather.y);
    return fast::clamp(float2(swell, wind), float2(0.0), float2(1.0));
}

static inline __attribute__((always_inline))
float3 openWaves(thread const float2& p, thread const float2& state, thread const float& pixel, constant Frame& _106)
{
    float3 sum = float3(0.0);
    for (int i = 0; i < 5; i++)
    {
        float4 wave = _355[i];
        float height = dot(_376[i], state) * (1.0 - smoothstep(0.699999988079071044921875, 2.2000000476837158203125, wave.z * pixel));
        float phase = (wave.z * dot(wave.xy, p)) - (wave.w * _106.time);
        float peak = (0.89999997615814208984375 * height) * wave.z;
        sum.x += (height * (cos(phase) + (peak * cos(2.0 * phase))));
        float3 _446 = sum;
        float2 _448 = _446.yz - (wave.xy * ((height * wave.z) * (sin(phase) + ((2.0 * peak) * sin(2.0 * phase)))));
        sum.y = _448.x;
        sum.z = _448.y;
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
float surfCycle(thread const float2& p, thread const float& offshore, constant Frame& _106)
{
    float bend = (0.300000011920928955078125 * sin((0.01750000007450580596923828125 * p.x) + (1.2999999523162841796875 * sin(0.01200000010430812835693359375 * p.y)))) + (0.23999999463558197021484375 * sin((0.0243999995291233062744140625 * p.y) - (0.010300000198185443878173828125 * p.x)));
    return ((_106.time / 7.400000095367431640625) + ((2.4100000858306884765625 * (sqrt(offshore + 2.0) - 1.414000034332275390625)) / 7.400000095367431640625)) + bend;
}

static inline __attribute__((always_inline))
float surfStrength(thread const float& number)
{
    return 0.63999998569488525390625 + ((0.36000001430511474609375 * sin(2.400000095367431640625 * number)) * sin((0.769999980926513671875 * number) + 1.0));
}

static inline __attribute__((always_inline))
Surf shoreWave(thread const float2& p, thread const float& offshore, thread const float& power, constant Frame& _106)
{
    float2 param = p;
    float param_1 = offshore;
    float cycle = surfCycle(param, param_1, _106);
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
    float _624;
    if (phase < front)
    {
        _624 = phase / front;
    }
    else
    {
        _624 = (1.0 - phase) / (1.0 - front);
    }
    float u = _624;
    float rise = (u * u) * (3.0 - (2.0 * u));
    float steep = (6.0 * u) * (1.0 - u);
    float _656;
    if (phase < front)
    {
        _656 = 1.0 / front;
    }
    else
    {
        _656 = (-1.0) / (1.0 - front);
    }
    steep *= _656;
    float slope = (((((-2.0) * height) * rise) * steep) * 1.20500004291534423828125) / (7.400000095367431640625 * sqrt(offshore + 2.0));
    return Surf{ ((height * rise) * rise) - (0.300000011920928955078125 * mean), slope, smoothstep(0.800000011920928955078125, 1.25, wanted / limit), phase, front };
}

static inline __attribute__((always_inline))
float seaHeight(thread const float2& p, thread const float& offshore, thread const float& exposure, thread const float& distanceToEye, constant Frame& _106)
{
    float _729;
    if (_106.fogDistance > 0.0)
    {
        _729 = _106.fogDistance;
    }
    else
    {
        _729 = 3140.0;
    }
    float reach = 0.039999999105930328369140625 * _729;
    float share = 1.0 - smoothstep(0.550000011920928955078125 * reach, reach, distanceToEye);
    if (share <= 0.0)
    {
        return 0.0;
    }
    float2 state = seaState(_106);
    float2 param = p;
    float2 param_1 = state;
    float param_2 = 0.0;
    float param_3 = offshore;
    float open = (openWaves(param, param_1, param_2, _106).x * exposure) * openShare(param_3);
    float param_4 = state.x;
    float param_5 = exposure;
    float2 param_6 = p;
    float param_7 = offshore;
    float param_8 = surfPower(param_4, param_5);
    return share * (open + shoreWave(param_6, param_7, param_8, _106).height);
}

static inline __attribute__((always_inline))
float4 spray(constant Frame& _106, thread float3& vertexPosition, thread float2& vertexTexCoord2, thread float2& vertexTexCoord)
{
    float seed = fract(0.617999970912933349609375 * floor(vertexTexCoord2.y));
    float exposure = fract(vertexTexCoord2.y);
    float offshore = -vertexTexCoord2.x;
    float3 point = vertexPosition;
    float param = seaState(_106).x;
    float param_1 = exposure;
    float2 param_2 = point.xz;
    float param_3 = offshore;
    float param_4 = surfPower(param, param_1);
    Surf surf = shoreWave(param_2, param_3, param_4, _106);
    float age = (surf.phase - (surf.front * (0.449999988079071044921875 + (0.5 * seed)))) / (0.0599999986588954925537109375 + (0.0599999986588954925537109375 * seed));
    if ((age <= 0.0) || (age >= 1.0))
    {
        return float4(point - float3(_106.origin), 0.0);
    }
    float power = surf.broken * seaState(_106).y;
    point.y += (surf.height + (power * (0.1500000059604644775390625 + ((((0.800000011920928955078125 + (1.7999999523162841796875 * seed)) * age) * (1.0 - age)) * 2.0))));
    float2 lateral = float2(_106.eye[0], _106.eye[2]) - point.xz;
    float2 right = float2(lateral.y, -lateral.x) / float2(fast::max(length(lateral), 0.0500000007450580596923828125));
    float size = 0.070000000298023223876953125 + ((0.1599999964237213134765625 + (0.2199999988079071044921875 * seed)) * age);
    float3 _1045 = point;
    float2 _1047 = _1045.xz + (((right * vertexTexCoord.x) * size) + ((float2(-0.959999978542327880859375, 0.2800000011920928955078125) * age) * power));
    point.x = _1047.x;
    point.z = _1047.y;
    point.y += ((vertexTexCoord.y - 0.36000001430511474609375) * size);
    return float4(point - float3(_106.origin), (((0.800000011920928955078125 - (0.60000002384185791015625 * seed)) * power) * smoothstep(0.0, 0.1500000059604644775390625, age)) * (1.0 - age));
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
float breeze(constant Frame& _106)
{
    return (0.319999992847442626953125 + (0.25 * _106.weather.x)) + (0.430000007152557373046875 * _106.weather.y);
}

static inline __attribute__((always_inline))
float2 wind(thread const float3& point, thread const float& seconds, constant Frame& _106, constant Draw& _206, thread float2& vertexTexCoord2, thread float2& vertexTexCoord)
{
    float2 root = (vertexTexCoord + _206.model[3].xz) + float2(_106.origin[0], _106.origin[2]);
    float2 param = root;
    float param_1 = seconds;
    float phase = gustPhase(param, param_1);
    float param_2 = phase;
    float param_3 = seconds;
    float speed = gust(param_2, param_3) * breeze(_106);
    float ripple = sin((dot(point - _206.model[3].xyz, float3(2.7000000476837158203125, 1.309999942779541015625, 4.400000095367431640625)) + phase) + (3.2999999523162841796875 * seconds));
    return (float2(-0.959999978542327880859375, 0.2800000011920928955078125) + (float2(0.02999999932944774627685546875, 0.0900000035762786865234375) * ripple)) * (vertexTexCoord2.x * speed);
}

static inline __attribute__((always_inline))
float4 clipPosition(thread float4& p, constant Frame& _106)
{
    if (_106.pass == 1)
    {
        p.z = (p.z + p.w) * 0.5;
    }
    return p;
}

static inline __attribute__((always_inline))
float mirrorDistance(thread const float3& point, constant Frame& _106)
{
    bool _130 = _106.pass != 0;
    bool _141;
    if (!_130)
    {
        _141 = _106.reflectionPlane.y >= 0.0;
    }
    else
    {
        _141 = _130;
    }
    if (_141)
    {
        return 1.0;
    }
    if (any(_106.glass[0].xy != float2(0.0)))
    {
        return (dot(point.xz, _106.glass[0].xy) - _106.glass[0].z) - 0.0040000001899898052215576171875;
    }
    return ((point.y + _106.origin[1u]) - 0.02500000037252902984619140625) - _106.reflectionPlane.x;
}

vertex rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _106 [[buffer(0)]], constant Draw& _206 [[buffer(1)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])
{
    rpc_main_out out = {};
    float _1143;
    if (_206.surface == 0)
    {
        _1143 = _206.model[0].w;
    }
    else
    {
        _1143 = 0.0;
    }
    out.lodStep = _1143;
    if (_206.surface == 12)
    {
        float packedStep = _206.placement[(2 * int(gl_InstanceIndex)) + 1].x;
        if (abs(packedStep) >= 2.0)
        {
            out.lodStep = packedStep - sign(packedStep);
        }
    }
    float3 _1174;
    if (_206.surface == 13)
    {
        _1174 = raindrop(_106, in.vertexPosition, in.vertexTexCoord2, in.vertexTexCoord);
    }
    else
    {
        _1174 = placedPosition(_106, _206, gl_InstanceIndex, in.vertexPosition);
    }
    float3 point = _1174;
    bool _1186 = _106.tracking > 0.0;
    bool _1192;
    if (_1186)
    {
        _1192 = _206.surface == 0;
    }
    else
    {
        _1192 = _1186;
    }
    float3 _1193;
    if (_1192)
    {
        _1193 = float3((_206.formerModel * float4(in.vertexPosition, 1.0)).xyz);
    }
    else
    {
        _1193 = point;
    }
    out.former = _1193;
    float3 _1215;
    if (_206.surface == 12)
    {
        float3 param = in.vertexNormal;
        float4 param_1 = placedRotation(_206, gl_InstanceIndex);
        _1215 = turn(param, param_1);
    }
    else
    {
        float3 _1228;
        if (_206.surface == 13)
        {
            _1228 = in.vertexNormal;
        }
        else
        {
            _1228 = float3x3(_206.model[0].xyz, _206.model[1].xyz, _206.model[2].xyz) * in.vertexNormal;
        }
        _1215 = _1228;
    }
    out.normal = _1215;
    bool _1249 = _206.surface == 0;
    bool _1255;
    if (_1249)
    {
        _1255 = _106.pass == 0;
    }
    else
    {
        _1255 = _1249;
    }
    bool _1268;
    if (_1255)
    {
        _1268 = int((in.vertexColor.w * 255.0) + 0.5) == 7;
    }
    else
    {
        _1268 = _1255;
    }
    if (_1268)
    {
        float away = length((point.xz + float2(_106.origin[0], _106.origin[2])) - float2(_106.eye[0], _106.eye[2]));
        float2 param_2 = point.xz + float2(_106.origin[0], _106.origin[2]);
        float param_3 = fast::max(-in.vertexTexCoord.x, 0.0);
        float param_4 = in.vertexColor.z;
        float param_5 = away;
        point.y += seaHeight(param_2, param_3, param_4, param_5, _106);
        out.former = point;
    }
    out.tint = in.vertexColor;
    bool _1311 = _206.surface == 13;
    bool _1317;
    if (_1311)
    {
        _1317 = in.vertexTexCoord2.y >= 2.0;
    }
    else
    {
        _1317 = _1311;
    }
    if (_1317)
    {
        float4 puff = spray(_106, in.vertexPosition, in.vertexTexCoord2, in.vertexTexCoord);
        point = puff.xyz;
        out.tint.w = puff.w;
    }
    out.offset = point;
    out.uv = in.vertexTexCoord;
    bool _1334 = _206.surface == 0;
    bool _1341;
    if (_1334)
    {
        _1341 = in.vertexTexCoord2.y == (-4.0);
    }
    else
    {
        _1341 = _1334;
    }
    if (_1341)
    {
        float2 _1348;
        if (_106.pass == 0)
        {
            float3 param_6 = point;
            float param_7 = _106.time;
            _1348 = wind(param_6, param_7, _106, _206, in.vertexTexCoord2, in.vertexTexCoord);
        }
        else
        {
            _1348 = float2(0.0);
        }
        float2 bend = _1348;
        if (_106.tracking > 0.0)
        {
            float3 param_8 = point;
            float param_9 = _106.previousTime;
            float3 _1373 = out.former;
            float2 _1375 = _1373.xz + (wind(param_8, param_9, _106, _206, in.vertexTexCoord2, in.vertexTexCoord) - bend);
            out.former.x = _1375.x;
            out.former.z = _1375.y;
        }
        float3 _1381 = point;
        float2 _1383 = _1381.xz + bend;
        point.x = _1383.x;
        point.z = _1383.y;
        int corner = spvSMod(int(gl_VertexIndex), 3);
        out.uv = float2(float(corner == 1), float(corner == 2));
    }
    out.secondary = in.vertexTexCoord2;
    int pane = int((in.vertexColor.w * 255.0) + 0.5) - 25;
    bool _1410 = _206.surface == 0;
    bool _1416;
    if (_1410)
    {
        _1416 = _106.pass == 0;
    }
    else
    {
        _1416 = _1410;
    }
    if ((_1416 && (pane >= 0)) && (pane < 4))
    {
        int corner_1 = spvSMod(int(gl_VertexIndex), 3);
        out.uv = float2(float(corner_1 > 0), float(corner_1 == 2));
        if (pane >= 2)
        {
            out.uv = float2(float(corner_1 == 1), float(corner_1 > 0));
        }
        out.tint.w = float(25 + (pane & 1)) / 255.0;
        float3 cornerCell = floor(in.vertexPosition + float3(0.37000000476837158203125)) + round(_206.model[3].xyz + float3(_106.origin));
        float key = mod(dot(cornerCell, float3(432.0, 137.0, 581.0)), 1021.0);
        float2 _1477;
        if (corner_1 == 0)
        {
            _1477 = float2(key, 1.0);
        }
        else
        {
            _1477 = float2(0.0);
        }
        out.secondary = _1477;
    }
    float4 param_10 = _106.viewProjection * float4(point, 1.0);
    float4 _1497 = clipPosition(param_10, _106);
    out.gl_Position = _1497;
    float3 param_11 = point;
    out.gl_ClipDistance[0] = mirrorDistance(param_11, _106);
    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
    return out;
}
