local Loft = require("games.linden.scenery.city.cycle.loft")
local cos, sin, pi = math.cos, math.sin, math.pi
local Fittings = {}

-- The swept-back bar carries leather grips in the color of the saddle, two brake levers and a bell.
function Fittings.bar(k, look)
    Loft.tube(k, {0.299,0.84,0, 0.25,0.98,0, 0.26,1.01,0, 0.325,1.022,0},
              {0.0115,0.0115,0.013,0.015}, look.chrome, 8)
    Loft.tube(k, {0.326,1.022,-0.019, 0.326,1.022,0.019}, 0.0165, look.chrome, 8, true)
    Loft.tube(k, {
        0.14,1.064,-0.253, 0.235,1.077,-0.226, 0.303,1.076,-0.172, 0.333,1.051,-0.108, 0.328,1.025,-0.045,
        0.328,1.025,0.045, 0.333,1.051,0.108, 0.303,1.076,0.172, 0.235,1.077,0.226, 0.14,1.064,0.253,
    }, 0.0105, look.chrome, 8)
    for s = -1, 1, 2 do
        Loft.tube(k, {0.243,1.078,s*0.223, 0.238,1.0775,s*0.225, 0.137,1.0635,s*0.254, 0.131,1.063,s*0.2555},
                  {0.0185,0.0155,0.0165,0.0135}, look.leather, 8, true)
        Loft.tube(k, {0.291,1.077,s*0.182, 0.273,1.078,s*0.196}, 0.0145, look.black, 8, true)
        Loft.tube(k, {0.291,1.068,s*0.186, 0.268,1.041,s*0.219, 0.175,1.032,s*0.262}, {0.0065,0.0055,0.0045},
                  look.chrome, 5, "tip")
    end
    Loft.tube(k, {0.316,1.06,-0.139, 0.316,1.079,-0.139, 0.316,1.08,-0.139, 0.316,1.095,-0.139, 0.316,1.101,-0.139},
              {0.008,0.008,0.024,0.02,0.01}, look.chrome, 8, true)
end

-- Bowden cables hang free in front of the head tube before they follow the frame.
function Fittings.cables(k, look)
    Loft.tube(k, {0.291,1.068,0.186, 0.375,1.03,0.12, 0.396,0.92,0.045, 0.378,0.79,0.02, 0.372,0.725,0.012},
              0.0026, look.plastic, 4)
    Loft.tube(k, {0.291,1.068,-0.186, 0.35,1.066,-0.125, 0.366,1.0,-0.062, 0.362,0.885,-0.034,
                  0.312,0.765,-0.025, 0.1,0.515,-0.021, -0.06,0.33,-0.024}, 0.0026, look.plastic, 4)
end

-- Rolled guards follow the tyres with a finger of clearance. Thin stays brace the open ends.
function Fittings.guards(k, look)
    local profile = {{0.0265,0.356},{0.012,0.3665},{-0.012,0.3665},{-0.0265,0.356}}
    for _, arc in ipairs({{-0.52,0.2,3.5}, {0.52,0.72,3.55}}) do
        local x = arc[1]
        Loft.turn(k, x, 0.349, profile, 16, look.paint, arc[2], arc[3])
        local a = arc[3]-0.16
        for s = -1, 1, 2 do
            Loft.tube(k, {x,0.349,s*0.061, x+0.358*cos(a),0.349+0.358*sin(a),s*0.026}, 0.0022, look.steel, 4)
        end
    end
end

function Fittings.lamps(k, look)
    Loft.tube(k, {0.355,0.722,0, 0.4,0.738,0}, 0.006, look.steel, 5)
    Loft.tube(k, {0.392,0.752,0, 0.4,0.752,0, 0.425,0.752,0, 0.459,0.752,0, 0.4595,0.752,0},
              {0.012,0.021,0.033,0.036,0.032}, look.chrome, 10, true)
    Loft.lens(k, 0.459,0.752,0, 0.032,0.032,0.008, look.lens, 10)
    Loft.lens(k, -0.749,0.748,0, 0.045,0.021,0.013, look.black, 10)
    Loft.lens(k, -0.749,0.748,0, 0.045,0.021,-0.02, look.red, 10)
end

-- Bent rods form the carrier. Its spring clip rests on the middle bar.
function Fittings.carrier(k, look)
    local steel, y = look.black, 0.768
    Loft.tube(k, {-0.335,y,-0.042, -0.36,y,-0.06, -0.72,y,-0.064, -0.747,y,-0.044, -0.747,y,0.044, -0.72,y,0.064,
                  -0.36,y,0.06, -0.335,y,0.042, -0.335,y,-0.042}, 0.005, steel, 5)
    Loft.tube(k, {-0.335,y,0, -0.747,y,0}, 0.004, steel, 5)
    for i = 0, 2 do Loft.tube(k, {-0.42-i*0.12,y-0.003,-0.062, -0.42-i*0.12,y-0.003,0.062}, 0.004, steel, 5) end
    for s = -1, 1, 2 do
        Loft.tube(k, {-0.52,0.349,s*0.068, -0.665,y,s*0.063}, 0.0045, steel, 5)
        Loft.tube(k, {-0.34,y,s*0.044, -0.255,0.685,s*0.026}, 0.004, steel, 5)
    end
    Loft.tube(k, {-0.36,y+0.006,-0.03, -0.62,y+0.011,-0.027, -0.645,y+0.018,0,
                  -0.62,y+0.011,0.027, -0.36,y+0.006,0.03}, 0.003, look.steel, 4)
end

-- The basket is slim enough to stand beside a rail. Alternating bands of wicker form its wall.
-- The floor sits inside and a rolled hoop closes the rim.
function Fittings.basket(k, look)
    local x, low, sides = 0.523, 0.881, 20
    local function loop(y, grow)
        local points = {}
        for j = 1, sides do
            local t = -j*2*pi/sides
            local c, s = cos(t), sin(t)
            local function round(v) return (v < 0 and -1 or 1)*math.abs(v)^0.72 end
            points[j] = {x+(0.123+grow)*round(c), low+y, (0.058+grow)*round(s)}
        end
        return points
    end
    local bands = {{}, {}}
    for j = 1, sides do bands[1+j%2][j], bands[2-j%2][j] = look.wicker, look.weave end
    local wall = {}
    for i = 0, 5 do wall[i+1] = loop(i*0.033, i*0.0034) end
    for i = 1, 5 do Loft.skin(k, {wall[i],wall[i+1]}, bands[i%2+1]) end
    Loft.skin(k, {loop(0.165,0.01), loop(0.012,-0.007), Loft.pinch(x,low+0.012,0,sides)}, look.weave)
    Loft.skin(k, {Loft.pinch(x,low,0,sides), wall[1]}, look.weave)
    Loft.skin(k, {loop(0.16,0.02), loop(0.172,0.025), loop(0.177,0.018), loop(0.165,0.01)}, look.wicker)
    for s = -1, 1, 2 do
        Loft.tube(k, {0.52,0.349,s*0.062, 0.516,low,s*0.052}, 0.004, look.black, 6)
        Loft.tube(k, {0.326,1.022,s*0.03, 0.394,1.03,s*0.034}, 0.004, look.steel, 6)
    end
end

-- The stand leans out to the left as far as its rubber sleeve.
function Fittings.stand(k, look)
    Loft.tube(k, {-0.135,0.301,-0.026, -0.156,0.265,-0.045, -0.214,0.012,-0.176}, {0.011,0.008,0.007}, look.steel, 6)
    Loft.tube(k, {-0.21,0.032,-0.166, -0.2145,0.011,-0.177}, 0.0105, look.plastic, 6, true)
end

-- A thin rod slides out of the sleeve until its hinged plate lies flat on the ground below.
-- The callback gives the local ground height at a local place.
function Fittings.foot(k, look, ground)
    local x, y, z = -0.2145, 0.011, -0.177
    local u, v = x, z
    for _ = 1, 3 do
        local reach = (y-ground(u,v))/0.025
        u, v = x-0.006*reach, z-0.013*reach
    end
    local h, d = ground(u,v), 0.015
    local a, b = (ground(u-d,v)-ground(u+d,v))/(2*d), (ground(u,v-d)-ground(u,v+d))/(2*d)
    Loft.tube(k, {x,y,z, u,h+0.003,v}, 0.0055, look.steel, 5)
    Loft.tube(k, {u-0.001*a,h-0.001,v-0.001*b, u+0.006*a,h+0.006,v+0.006*b}, 0.0165, look.plastic, 8, "tip")
end

return Fittings
