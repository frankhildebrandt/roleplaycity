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
    float shadowDetail;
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
    float4 contact[64];
};

struct Draw
{
    float4x4 model;
    int surface;
    float4 placement[128];
};

constant spvUnsafeArray<float4, 5> _299 = spvUnsafeArray<float4, 5>({ float4(-0.959999978542327880859375, 0.2800000011920928955078125, 0.12080000340938568115234375, 1.0887000560760498046875), float4(-0.998899996280670166015625, -0.0478000007569789886474609375, 0.19040000438690185546875, 1.36670005321502685546875), float4(-0.71619999408721923828125, 0.697899997234344482421875, 0.3307000100612640380859375, 1.8011000156402587890625), float4(-0.8931000232696533203125, -0.4499000012874603271484375, 0.50269997119903564453125, 2.2205998897552490234375), float4(-0.28799998760223388671875, 0.95759999752044677734375, 0.757000029087066650390625, 2.725100040435791015625) });
constant spvUnsafeArray<float2, 5> _320 = spvUnsafeArray<float2, 5>({ float2(0.4199999868869781494140625, 0.1599999964237213134765625), float2(0.23999999463558197021484375, 0.17000000178813934326171875), float2(0.0599999986588954925537109375, 0.2700000107288360595703125), float2(0.0, 0.189999997615814208984375), float2(0.0, 0.119999997317790985107421875) });

struct rpc_main_out
{
    float3 offset [[user(locn0)]];
    float3 normal [[user(locn1)]];
    float4 tint [[user(locn2)]];
    float2 uv [[user(locn3)]];
    float2 secondary [[user(locn4)]];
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
float3 raindrop(constant Frame& _88, thread float3& vertexPosition, thread float2& vertexTexCoord2, thread float2& vertexTexCoord)
{
    float3 point = vertexPosition;
    float2 lateral = float2(_88.eye[0], _88.eye[2]) - point.xz;
    float distanceXZ = fast::max(length(lateral), 0.0500000007450580596923828125);
    float seed = vertexTexCoord2.y;
    float height = fract(vertexTexCoord2.x - (_88.time * (0.670000016689300537109375 + (0.180000007152557373046875 * seed)))) * 11.0;
    height += (vertexTexCoord.y * (0.14000000059604644775390625 + (0.12999999523162841796875 * seed)));
    point.y += height;
    float3 _784 = point;
    float2 _786 = _784.xz + (float2(-0.085000000894069671630859375, 0.0240000002086162567138671875) * height);
    point.x = _786.x;
    point.z = _786.y;
    float2 right = float2(lateral.y, -lateral.x) / float2(distanceXZ);
    float3 _811 = point;
    float2 _813 = _811.xz + ((right * vertexTexCoord.x) * (0.00200000009499490261077880859375 + (0.00069999997504055500030517578125 * distanceXZ)));
    point.x = _813.x;
    point.z = _813.y;
    return point - float3(_88.origin);
}

static inline __attribute__((always_inline))
float3 turn(thread const float3& point, thread const float4& q)
{
    return point + (cross(q.xyz, cross(q.xyz, point) + (point * q.w)) * 2.0);
}

static inline __attribute__((always_inline))
float3 placedPosition(constant Frame& _88, constant Draw& _159, thread float3& vertexPosition, thread uint& gl_InstanceIndex)
{
    if (_159.surface != 12)
    {
        return float3((_159.model * float4(vertexPosition, 1.0)).xyz);
    }
    float4 place = _159.placement[2 * int(gl_InstanceIndex)];
    float4 rotation = _159.placement[(2 * int(gl_InstanceIndex)) + 1];
    float3 param = vertexPosition;
    float4 param_1 = rotation;
    return (place.xyz - float3(_88.origin)) + (turn(param, param_1) * place.w);
}

static inline __attribute__((always_inline))
float2 seaState(constant Frame& _88)
{
    float swell = ((0.3300000131130218505859375 + (0.20000000298023223876953125 * _88.weather.x)) + (0.319999992847442626953125 * _88.weather.y)) + (0.1500000059604644775390625 * _88.weather.w);
    float wind = (0.12999999523162841796875 + ((0.3400000035762786865234375 * _88.weather.x) * (1.0 - (0.64999997615814208984375 * _88.weather.z)))) + (0.63999998569488525390625 * _88.weather.y);
    return fast::clamp(float2(swell, wind), float2(0.0), float2(1.0));
}

static inline __attribute__((always_inline))
float3 openWaves(thread const float2& p, thread const float2& state, thread const float& pixel, constant Frame& _88)
{
    float3 sum = float3(0.0);
    for (int i = 0; i < 5; i++)
    {
        float4 wave = _299[i];
        float height = dot(_320[i], state) * (1.0 - smoothstep(0.699999988079071044921875, 2.2000000476837158203125, wave.z * pixel));
        float phase = (wave.z * dot(wave.xy, p)) - (wave.w * _88.time);
        float peak = (0.89999997615814208984375 * height) * wave.z;
        sum.x += (height * (cos(phase) + (peak * cos(2.0 * phase))));
        float3 _390 = sum;
        float2 _392 = _390.yz - (wave.xy * ((height * wave.z) * (sin(phase) + ((2.0 * peak) * sin(2.0 * phase)))));
        sum.y = _392.x;
        sum.z = _392.y;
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
float surfCycle(thread const float2& p, thread const float& offshore, constant Frame& _88)
{
    float bend = (0.300000011920928955078125 * sin((0.01750000007450580596923828125 * p.x) + (1.2999999523162841796875 * sin(0.01200000010430812835693359375 * p.y)))) + (0.23999999463558197021484375 * sin((0.0243999995291233062744140625 * p.y) - (0.010300000198185443878173828125 * p.x)));
    return ((_88.time / 7.400000095367431640625) + ((2.4100000858306884765625 * (sqrt(offshore + 2.0) - 1.414000034332275390625)) / 7.400000095367431640625)) + bend;
}

static inline __attribute__((always_inline))
float surfStrength(thread const float& number)
{
    return 0.63999998569488525390625 + ((0.36000001430511474609375 * sin(2.400000095367431640625 * number)) * sin((0.769999980926513671875 * number) + 1.0));
}

static inline __attribute__((always_inline))
Surf shoreWave(thread const float2& p, thread const float& offshore, thread const float& power, constant Frame& _88)
{
    float2 param = p;
    float param_1 = offshore;
    float cycle = surfCycle(param, param_1, _88);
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
    float _568;
    if (phase < front)
    {
        _568 = phase / front;
    }
    else
    {
        _568 = (1.0 - phase) / (1.0 - front);
    }
    float u = _568;
    float rise = (u * u) * (3.0 - (2.0 * u));
    float steep = (6.0 * u) * (1.0 - u);
    float _600;
    if (phase < front)
    {
        _600 = 1.0 / front;
    }
    else
    {
        _600 = (-1.0) / (1.0 - front);
    }
    steep *= _600;
    float slope = (((((-2.0) * height) * rise) * steep) * 1.20500004291534423828125) / (7.400000095367431640625 * sqrt(offshore + 2.0));
    return Surf{ ((height * rise) * rise) - (0.300000011920928955078125 * mean), slope, smoothstep(0.800000011920928955078125, 1.25, wanted / limit), phase, front };
}

static inline __attribute__((always_inline))
float seaHeight(thread const float2& p, thread const float& offshore, thread const float& exposure, thread const float& distanceToEye, constant Frame& _88)
{
    float _673;
    if (_88.fogDistance > 0.0)
    {
        _673 = _88.fogDistance;
    }
    else
    {
        _673 = 3140.0;
    }
    float reach = 0.039999999105930328369140625 * _673;
    float share = 1.0 - smoothstep(0.550000011920928955078125 * reach, reach, distanceToEye);
    if (share <= 0.0)
    {
        return 0.0;
    }
    float2 state = seaState(_88);
    float2 param = p;
    float2 param_1 = state;
    float param_2 = 0.0;
    float param_3 = offshore;
    float open = (openWaves(param, param_1, param_2, _88).x * exposure) * openShare(param_3);
    float param_4 = state.x;
    float param_5 = exposure;
    float2 param_6 = p;
    float param_7 = offshore;
    float param_8 = surfPower(param_4, param_5);
    return share * (open + shoreWave(param_6, param_7, param_8, _88).height);
}

static inline __attribute__((always_inline))
float4 spray(constant Frame& _88, thread float3& vertexPosition, thread float2& vertexTexCoord2, thread float2& vertexTexCoord)
{
    float seed = fract(0.617999970912933349609375 * floor(vertexTexCoord2.y));
    float exposure = fract(vertexTexCoord2.y);
    float offshore = -vertexTexCoord2.x;
    float3 point = vertexPosition;
    float param = seaState(_88).x;
    float param_1 = exposure;
    float2 param_2 = point.xz;
    float param_3 = offshore;
    float param_4 = surfPower(param, param_1);
    Surf surf = shoreWave(param_2, param_3, param_4, _88);
    float age = (surf.phase - (surf.front * (0.449999988079071044921875 + (0.5 * seed)))) / (0.0599999986588954925537109375 + (0.0599999986588954925537109375 * seed));
    if ((age <= 0.0) || (age >= 1.0))
    {
        return float4(point - float3(_88.origin), 0.0);
    }
    float power = surf.broken * seaState(_88).y;
    point.y += (surf.height + (power * (0.1500000059604644775390625 + ((((0.800000011920928955078125 + (1.7999999523162841796875 * seed)) * age) * (1.0 - age)) * 2.0))));
    float2 lateral = float2(_88.eye[0], _88.eye[2]) - point.xz;
    float2 right = float2(lateral.y, -lateral.x) / float2(fast::max(length(lateral), 0.0500000007450580596923828125));
    float size = 0.070000000298023223876953125 + ((0.1599999964237213134765625 + (0.2199999988079071044921875 * seed)) * age);
    float3 _952 = point;
    float2 _954 = _952.xz + (((right * vertexTexCoord.x) * size) + ((float2(-0.959999978542327880859375, 0.2800000011920928955078125) * age) * power));
    point.x = _954.x;
    point.z = _954.y;
    point.y += ((vertexTexCoord.y - 0.36000001430511474609375) * size);
    return float4(point - float3(_88.origin), (((0.800000011920928955078125 - (0.60000002384185791015625 * seed)) * power) * smoothstep(0.0, 0.1500000059604644775390625, age)) * (1.0 - age));
}

static inline __attribute__((always_inline))
float2 wind(thread const float3& point, constant Frame& _88, constant Draw& _159, thread float2& vertexTexCoord2, thread float2& vertexTexCoord)
{
    float2 root = (vertexTexCoord + _159.model[3].xz) + float2(_88.origin[0], _88.origin[2]);
    float phase = dot(root, float2(0.0439999997615814208984375, -0.0130000002682209014892578125)) + (1.4900000095367431640625 * _88.time);
    float gust = (0.64999997615814208984375 + (0.2199999988079071044921875 * sin(phase))) + (0.12999999523162841796875 * sin((1.730000019073486328125 * phase) - (0.800000011920928955078125 * _88.time)));
    float speed = gust * ((0.319999992847442626953125 + (0.25 * _88.weather.x)) + (0.430000007152557373046875 * _88.weather.y));
    float ripple = sin((dot(point - _159.model[3].xyz, float3(2.7000000476837158203125, 1.309999942779541015625, 4.400000095367431640625)) + phase) + (3.2999999523162841796875 * _88.time));
    return float2((-0.959999978542327880859375) + (0.02999999932944774627685546875 * ripple), 0.2800000011920928955078125 + (0.0900000035762786865234375 * ripple)) * (vertexTexCoord2.x * speed);
}

static inline __attribute__((always_inline))
float4 clipPosition(thread float4& p, constant Frame& _88)
{
    if (_88.pass == 1)
    {
        p.z = (p.z + p.w) * 0.5;
    }
    return p;
}

static inline __attribute__((always_inline))
float mirrorDistance(thread const float& height, constant Frame& _88)
{
    bool _113 = _88.pass == 0;
    bool _123;
    if (_113)
    {
        _123 = _88.reflectionPlane.y < 0.0;
    }
    else
    {
        _123 = _113;
    }
    float _124;
    if (_123)
    {
        _124 = height - _88.reflectionPlane.x;
    }
    else
    {
        _124 = 1.0;
    }
    return _124;
}

vertex rpc_main_out rpc_main(rpc_main_in in [[stage_in]], constant Frame& _88 [[buffer(0)]], constant Draw& _159 [[buffer(1)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])
{
    rpc_main_out out = {};
    float3 _1077;
    if (_159.surface == 13)
    {
        _1077 = raindrop(_88, in.vertexPosition, in.vertexTexCoord2, in.vertexTexCoord);
    }
    else
    {
        _1077 = placedPosition(_88, _159, in.vertexPosition, gl_InstanceIndex);
    }
    float3 point = _1077;
    float3 _1089;
    if (_159.surface == 12)
    {
        float3 param = in.vertexNormal;
        float4 param_1 = _159.placement[(2 * int(gl_InstanceIndex)) + 1];
        _1089 = turn(param, param_1);
    }
    else
    {
        float3 _1106;
        if (_159.surface == 13)
        {
            _1106 = in.vertexNormal;
        }
        else
        {
            _1106 = float3x3(_159.model[0].xyz, _159.model[1].xyz, _159.model[2].xyz) * in.vertexNormal;
        }
        _1089 = _1106;
    }
    out.normal = _1089;
    bool _1127 = _159.surface == 0;
    bool _1133;
    if (_1127)
    {
        _1133 = _88.pass == 0;
    }
    else
    {
        _1133 = _1127;
    }
    bool _1146;
    if (_1133)
    {
        _1146 = int((in.vertexColor.w * 255.0) + 0.5) == 7;
    }
    else
    {
        _1146 = _1133;
    }
    if (_1146)
    {
        float away = length((point.xz + float2(_88.origin[0], _88.origin[2])) - float2(_88.eye[0], _88.eye[2]));
        float2 param_2 = point.xz + float2(_88.origin[0], _88.origin[2]);
        float param_3 = fast::max(-in.vertexTexCoord.x, 0.0);
        float param_4 = in.vertexColor.z;
        float param_5 = away;
        point.y += seaHeight(param_2, param_3, param_4, param_5, _88);
    }
    out.tint = in.vertexColor;
    bool _1188 = _159.surface == 13;
    bool _1194;
    if (_1188)
    {
        _1194 = in.vertexTexCoord2.y >= 2.0;
    }
    else
    {
        _1194 = _1188;
    }
    if (_1194)
    {
        float4 puff = spray(_88, in.vertexPosition, in.vertexTexCoord2, in.vertexTexCoord);
        point = puff.xyz;
        out.tint.w = puff.w;
    }
    out.offset = point;
    out.uv = in.vertexTexCoord;
    bool _1212 = _159.surface == 0;
    bool _1219;
    if (_1212)
    {
        _1219 = in.vertexTexCoord2.y == (-4.0);
    }
    else
    {
        _1219 = _1212;
    }
    if (_1219)
    {
        if (_88.pass == 0)
        {
            float3 param_6 = point;
            float3 _1230 = point;
            float2 _1232 = _1230.xz + wind(param_6, _88, _159, in.vertexTexCoord2, in.vertexTexCoord);
            point.x = _1232.x;
            point.z = _1232.y;
        }
        int corner = spvSMod(int(gl_VertexIndex), 3);
        out.uv = float2(float(corner == 1), float(corner == 2));
    }
    out.secondary = in.vertexTexCoord2;
    int pane = int((in.vertexColor.w * 255.0) + 0.5) - 25;
    bool _1260 = _159.surface == 0;
    bool _1266;
    if (_1260)
    {
        _1266 = _88.pass == 0;
    }
    else
    {
        _1266 = _1260;
    }
    if ((_1266 && (pane >= 0)) && (pane < 4))
    {
        int corner_1 = spvSMod(int(gl_VertexIndex), 3);
        out.uv = float2(float(corner_1 > 0), float(corner_1 == 2));
        if (pane >= 2)
        {
            out.uv = float2(float(corner_1 == 1), float(corner_1 > 0));
        }
        out.tint.w = float(25 + (pane & 1)) / 255.0;
        float3 cornerCell = floor(in.vertexPosition + float3(0.37000000476837158203125)) + round(_159.model[3].xyz + float3(_88.origin));
        float key = mod(dot(cornerCell, float3(432.0, 137.0, 581.0)), 1021.0);
        float2 _1327;
        if (corner_1 == 0)
        {
            _1327 = float2(key, 1.0);
        }
        else
        {
            _1327 = float2(0.0);
        }
        out.secondary = _1327;
    }
    float4 param_7 = _88.viewProjection * float4(point, 1.0);
    float4 _1348 = clipPosition(param_7, _88);
    out.gl_Position = _1348;
    float param_8 = (point.y + _88.origin[1u]) - 0.02500000037252902984619140625;
    out.gl_ClipDistance[0] = mirrorDistance(param_8, _88);
    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];
    return out;
}
