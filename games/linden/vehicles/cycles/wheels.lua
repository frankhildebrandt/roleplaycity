local Forms = require("games.linden.vehicles.cycles.forms")
local sin, cos, pi = math.sin, math.cos, math.pi
local rubber, shoulder, alloy, graphite = 0x20272b, 0x32383b, 0xc3ccca, 0x435057
local Wheels = {}

-- A single hollow section spans both sidewalls, rim flanges and the inside of the rim.
local function tyre(g, level, r, w, rim, wall, edge)
    if level ~= 0 then
        Forms.ring(g, level == 1 and 16 or 8, {
            {-w,r,rubber}, {w,r,shoulder}, {w,rim,edge}, {-w,rim,shoulder},
        }, 0, 0)
        if level == 2 then
            g:box(0, 0, 0, 2*w, 2*rim, 0.021, graphite)
            g:box(0, 0, 0, 1.8*w, 0.021, 2*rim, graphite)
        end
        return
    end
    local bead, band = rim + (r-rim)*0.23, rim + (r-rim)*0.58
    Forms.ring(g, 32, {
        {-w*0.68,rim,edge}, {-w*0.84,bead,wall}, {-w,band,shoulder},
        {-w*0.83,r-w*0.24,rubber}, {-w*0.39,r,rubber}, {w*0.39,r,rubber},
        {w*0.83,r-w*0.24,shoulder}, {w,band,wall}, {w*0.84,bead,edge},
        {w*0.68,rim,graphite},
    }, 0, 0)
end

local function spokes(g, count, hub, rim, width, thickness, color, sweep)
    for i = 1, count do
        local a = 2*pi*i/count
        local b = a + sweep
        g:tube(0,hub*cos(a),hub*sin(a), 0,rim*cos(b),rim*sin(b), width,thickness,4,color)
    end
end

-- Lace alternate flanges in opposing directions. The hub openings stay clear from both sides.
function Wheels.bicycle(g, level, front)
    tyre(g, level, 0.35, 0.024, 0.298, 0xbd8951, 0x48535a)
    if level == 2 then return end
    g:tube(-0.054,0,0, 0.054,0,0, 0.018,0.018,8,graphite)
    if level == 1 then
        spokes(g, 8, 0.01, 0.3, 0.006, 0.004, alloy, 0)
        if not front then g:tube(0.038,0,0, 0.065,0,0, 0.05,0.046,6,graphite) end
        return
    end
    for s = -1, 1, 2 do
        g:tube(s*0.024,0,0, s*0.034,0,0, 0.029,0.029,10,alloy)
        for i = 1, 14 do
            local a = (i+s*0.25)*pi/7
            local b = a + (i%2 == 0 and 1 or -1)
            g:tube(s*0.029,0.023*cos(b),0.023*sin(b), 0,0.3*cos(a),0.3*sin(a),
                   0.0019,0.0016,3,0x939fa1)
        end
        g:box(0, s*0.221, 0, 0.011, 0.02, 0.062, 0xf6a632)
    end
    g:tube(0,-0.15,0.229, 0,-0.165,0.251, 0.004,0.004,5,graphite)
    g:tube(-0.043,0,0, -0.038,0,0, 0.076,0.076,16,alloy)
    g:tube(-0.045,0,0, -0.042,0,0, 0.048,0.048,10,graphite)
    if not front then
        g:tube(0.038,0,0, 0.049,0,0, 0.061,0.059,16,graphite)
        g:tube(0.048,0,0, 0.056,0,0, 0.054,0.051,16,alloy)
        g:tube(0.055,0,0, 0.069,0,0, 0.047,0.044,16,graphite)
    end
end

-- The scooter carries a sealed motor in the rear wheel and an open six-spoke front wheel.
function Wheels.scooter(g, level, front)
    if level == 2 then
        g:tube(-0.04,0,0, 0.04,0,0, 0.13,0.13,8,rubber)
        return
    end
    tyre(g, level, 0.13, 0.04, 0.076, 0x42494b, alloy)
    local hub = front and 0.032 or 0.083
    g:tube(-0.036,0,0, 0.036,0,0, hub,hub,level == 0 and 16 or 8,graphite)
    if front then spokes(g, 6, 0.02, 0.08, 0.013, 0.009, alloy, 0.35) end
    if level == 1 then return end
    for s = -1, 1, 2 do
        if not front then
            g:tube(s*0.035,0,0, s*0.04,0,0, 0.065,0.058,16,0x263336)
        end
        g:tube(s*0.035,0,0, s*0.053,0,0, 0.024,0.016,10,alloy)
    end
end

function Wheels.moped(g, level, front)
    if level == 2 then
        g:tube(-0.059,0,0, 0.059,0,0, 0.235,0.235,8,rubber)
        g:tube(-0.063,0,0, 0.063,0,0, 0.149,0.149,8,alloy)
        return
    end
    tyre(g, level, 0.235, 0.059, 0.144, 0xf3e7c9, alloy)
    local n = level == 0 and 20 or 8
    g:tube(-0.038,0,0, 0.038,0,0, 0.158,0.158,n,0x577275)
    if level == 1 then return end
    for s = -1, 1, 2 do
        g:tube(s*0.037,0,0, s*0.052,0,0, 0.095,0.076,16,alloy)
        for i = 1, 8 do
            local a = i*pi/4
            g:box(s*0.039, 0.118*cos(a), 0.118*sin(a), 0.004, 0.02, 0.044, rubber, 0, a)
        end
        local r = front and 0.038 or 0.057
        g:tube(s*0.051,0,0, s*0.084,0,0, r,0.025,10,graphite)
    end
end

-- A drilled disc with a five-arm carrier sits outboard of the swept spokes.
local function brake(g, x, r)
    Forms.ring(g, 24, {
        {x-0.004,r,graphite}, {x+0.004,r,alloy}, {x+0.004,r-0.043,graphite}, {x-0.004,r-0.043,alloy},
    }, 0, 0)
    for i = 1, 5 do
        local a = 2*pi*i/5
        local m = (r - 0.021)/2
        g:box(x,m*cos(a),m*sin(a), 0.009,r-0.043,0.025,graphite, 0,a)
    end
    for i = 1, 16 do
        local a = i*pi/8
        local y, z = (r-0.018)*cos(a), (r-0.018)*sin(a)
        g:box(x,y,z, 0.01,0.008,0.008,0x46525b, 0,a)
    end
end

local function sprocket(g)
    Forms.ring(g, 20, {
        {0.094,0.108,rubber}, {0.114,0.108,alloy}, {0.114,0.081,graphite}, {0.094,0.081,alloy},
    }, 0, 0)
    g:tube(0.087,0,0, 0.119,0,0, 0.052,0.044,10,alloy)
    for i = 1, 5 do
        local a = 2*pi*i/5
        g:box(0.105,0.062*cos(a),0.062*sin(a), 0.016,0.052,0.022,alloy, 0,a)
    end
end

function Wheels.motorbike(g, level, front)
    local w = front and 0.068 or 0.093
    tyre(g, level, 0.32, w, 0.216, shoulder, 0xcf934b)
    if level == 2 then return end
    g:tube(-w,0,0, w,0,0, 0.052,0.052,level == 0 and 12 or 6,graphite)
    spokes(g, 5, 0.036, 0.219, 0.029, 0.016, 0xad7742, 0.38)
    if level == 1 then return end
    spokes(g, 5, 0.04, 0.219, 0.019, 0.011, 0xdba562, -0.13)
    brake(g, -w*0.9, front and 0.151 or 0.115)
    if front then
        brake(g, w*0.9, 0.151)
    else
        sprocket(g)
    end
end

return Wheels
