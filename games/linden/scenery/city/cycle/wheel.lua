local Loft = require("games.linden.scenery.city.cycle.loft")
local cos, sin, pi = math.cos, math.sin, math.pi
local Wheel = {}
local y = 0.349

-- Tread, shoulders and sidewalls sit on a separate box rim whose inside stays visible between the spokes.
local tyre = {
    {0.0125,0.312}, {0.0205,0.326}, {0.0155,0.342}, {0,0.349}, {-0.0155,0.342}, {-0.0205,0.326},
    {-0.0125,0.312}, {0,0.296},
}

-- Distance from the middle and radius, outwards over the flange to the axle nut. The rear hub holds the gears.
local front = {0.025,0.012, 0.026,0.025, 0.031,0.025, 0.033,0.009, 0.066,0.009}
local rear = {0.031,0.034, 0.033,0.014, 0.074,0.01}

local function hub(k, x, half, color)
    local path, radii = {}, {}
    for side = -1, 1, 2 do
        for i = side < 0 and #half-1 or 1, side < 0 and 1 or #half-1, 2*side do
            local n = #path
            path[n+1], path[n+2], path[n+3] = x, y, side*half[i]
            radii[#radii+1] = half[i+1]
        end
    end
    Loft.tube(k, path, radii, color, 8, true)
end

-- Spokes leave alternate flanges almost at a tangent and cross their neighbours before they reach the rim.
local function lace(k, x, flange, color)
    for i = 1, 24 do
        local side, lean = i%2 == 0 and 1 or -1, i%4 < 2 and 1.05 or -1.05
        local a = i*pi/12
        Loft.tube(k, {x+flange*cos(a+lean),y+flange*sin(a+lean),side*0.031, x+0.299*cos(a),y+0.299*sin(a),side*0.003},
                  0.0014, color, 3)
    end
end

function Wheel.draw(k, x, look)
    local back = x < 0
    local wall, bead = look.wall, look.alloy
    Loft.turn(k, x, y, tyre, 36, {wall,look.rubber,look.tread,look.tread,look.rubber,wall, bead,bead})
    hub(k, x, back and rear or front, look.alloy)
    lace(k, x, back and 0.032 or 0.023, look.alloy)
    for i = 0, 1 do
        local a = 1.1 + i*pi
        local c, s = cos(a), sin(a)
        Loft.tube(k, {x+0.2*c-0.032*s,y+0.2*s+0.032*c,0, x+0.2*c+0.032*s,y+0.2*s-0.032*c,0},
                  0.0085, look.amber, 4, true)
    end
end

-- From afar a flat ring visible from both sides keeps the round outline and the daylight between the spokes.
function Wheel.far(k, x, color)
    local a, b
    for i = 0, 11 do
        local c, s = cos(i*2*pi/11), sin(i*2*pi/11)
        local p, q = {x+0.355*c,y+0.355*s}, {x+0.302*c,y+0.302*s}
        if a then
            k:tri(a[1],a[2],0, p[1],p[2],0, q[1],q[2],0, color)
            k:tri(a[1],a[2],0, q[1],q[2],0, b[1],b[2],0, color)
            k:tri(a[1],a[2],0, q[1],q[2],0, p[1],p[2],0, color)
            k:tri(a[1],a[2],0, b[1],b[2],0, q[1],q[2],0, color)
        end
        a, b = p, q
    end
end

return Wheel
