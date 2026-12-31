local Loft = require("games.linden.scenery.city.cycle.loft")
local cos, sin, pi = math.cos, math.sin, math.pi
local x, y, line = -0.085, 0.29, 0.0475
local reach = 0.165

-- The chain hugs the front of the chainring and the back of the sprocket, with two straight runs between them.
local function chain(k, look)
    local path = {}
    local function wrap(cx, cy, r, from, to, steps)
        for i = 0, steps do
            local a, n = from+(to-from)*i/steps, #path
            path[n+1], path[n+2], path[n+3] = cx+r*cos(a), cy+r*sin(a), line
        end
    end
    wrap(x, y, 0.092, -pi/2, pi/2, 10)
    wrap(-0.52, 0.349, 0.036, pi/2, 3*pi/2, 5)
    path[#path+1], path[#path+2], path[#path+3] = x, y-0.092, line
    Loft.tube(k, path, 0.0055, look.chain, 4)
end

local function ring(k, look)
    Loft.turn(k, x, y, {{line+0.002,0.073},{line,0.09},{line-0.002,0.073}}, 24, look.chrome)
    Loft.turn(k, -0.52, 0.349, {{line+0.002,0.012},{line,0.034},{line-0.002,0.012}}, 12, look.steel)
    for i = 1, 5 do
        local a = i*2*pi/5
        Loft.tube(k, {x,y,line, x+0.075*cos(a),y+0.075*sin(a),line}, {0.012,0.005}, look.chrome, 4)
    end
end

-- Two rubber blocks grip the sole, amber reflectors face forward and back.
local function pedal(k, u, v, s, look)
    local z = s*0.128
    Loft.tube(k, {u,v,s*0.07, u,v,s*0.176}, 0.006, look.steel, 6, "tip")
    for t = -1, 1, 2 do
        Loft.tube(k, {u+t*0.024,v,z-0.041, u+t*0.024,v,z+0.041}, 0.0135, look.plastic, 6, true)
        Loft.tube(k, {u+t*0.036,v,z, u+t*0.0395,v,z}, {0.0135,0.009}, look.amber, 4, true)
    end
    Loft.tube(k, {u-0.036,v,z+s*0.044, u+0.036,v,z+s*0.044}, 0.006, look.steel, 4, true)
end

return function(k, look)
    chain(k, look)
    ring(k, look)
    Loft.tube(k, {x,y,-0.068, x,y,0.068}, 0.0115, look.steel, 8, true)
    local a = -0.62
    for s = -1, 1, 2 do
        local u, v = x+s*reach*cos(a), y+s*reach*sin(a)
        Loft.tube(k, {x,y,s*0.062, u,v,s*0.07}, {0.0155,0.01}, look.chrome, 6, "tip")
        pedal(k, u, v, s, look)
    end
end
