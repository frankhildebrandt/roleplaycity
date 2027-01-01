local Brake = require("games.linden.vehicles.custom.brake")
local Colour = require("games.linden.vehicles.custom.colour")
local Face = require("games.linden.vehicles.custom.face")
local Hub = require("games.linden.vehicles.custom.hub")
local Makers = require("games.linden.vehicles.makers")
local Tyre = require("games.linden.vehicles.custom.tyre")
local factory = require("games.linden.vehicles.custom.factory")
local rims = require("games.linden.vehicles.custom.rims")
local lacquer, tau = 0x3d000000, 2*math.pi
local bright, well, shadow, plain = lacquer+0xdfe3e2, 0x3f474c, 0x14191c, 0xc3cecf
local lip = 0.035
local Wheel = {names = {}}

for i, rim in ipairs(rims) do Wheel.names[i] = rim.name end

-- The first choice is the wheel the model left the factory with.
function Wheel.rim(kind, index)
    return index == 1 and factory[kind] or rims[index]
end

-- A lip at the tyre, then the bed down to the closed back of the wheel.
local function barrel(w, rim)
    local bore, edge, finish = rim.bore, rim.bore+lip, rim.lip or w.paint
    local rows = {{0.302,edge}, {0.317,edge-0.004,finish}, {0.317,bore+0.008,finish}, {0.296,bore,finish}}
    if rim.deep then rows[#rows+1] = {0.14,bore-0.008,finish} end
    rows[#rows+1] = {-0.08,bore-0.03,well}
    rows[#rows+1] = {-0.08,0,shadow}
    w:turn(Tyre.steps, rows)
    if rim.ring then
        w:turn(Tyre.steps, {{0.317,edge+0.02}, {0.328,edge+0.012,w.paint}, {0.328,bore+0.004,w.paint}, {0.29,bore-0.002,w.paint}})
        w:nuts(16, 0.3275, 0.0025, bore+lip/2+0.008, 0.015, bright)
    end
end

local function near(w, rim)
    w.tip = rim.bore + 0.004
    Tyre.build(w, rim.bore+lip, rim.whitewall)
    barrel(w, rim)
    if not rim.solid then Brake.disc(w, rim.bore) end
    if rim.hub then Hub.pad(w, rim.hub[1], rim.hub[2], rim.hub[3], w.paint, lacquer+0x2a3136) end
    if rim.lock then Hub.lock(w, rim.lock[1], rim.lock[2], w.paint, bright) end
    for i = 1, rim.count do rim.draw(w, i*tau/rim.count, i, rim.count) end
    if rim.cap then Makers.cap(w, rim.kind, rim.cap[1], rim.cap[2]) end
end

-- The middle stage keeps a bright rim with dark openings, the far one just its tone.
local function simple(w, rim, level)
    local steps, edge = level == 1 and 10 or 6, rim.whitewall and 0.86 or rim.bore+lip
    Tyre.simple(w, steps, edge)
    if level == 2 then return w:turn(steps, {{0.32,edge}, {0.32,0,Colour.mid(w.paint, shadow)}}) end
    w:turn(steps, {{0.32,edge}, {0.29,0,w.paint}})
    if rim.solid then return end
    local count = math.min(rim.count, 7)
    for i = 1, count do
        local a, half = (i-0.5)*tau/count, 1.9/count
        w:triangle(w.point(0.315,0.2,a), w.point(0.325,rim.bore-0.03,a-half), w.point(0.325,rim.bore-0.03,a+half), shadow)
    end
end

-- Build the wheel at the origin for the right side of the car, or at a place on either side. "colour" repaints all
-- of its metal, faces left bright by the lathe included.
function Wheel.build(g, rim, radius, level, colour, side, x, y, z)
    local w = Face.new(g, radius, side, x, y, z)
    w.paint, w.bright = lacquer + (colour or rim.tone or plain), colour and lacquer+colour or bright
    if level > 0 then return simple(w, rim, level) end
    near(w, rim)
    if g.smooth then g:smooth(40) end
end

return Wheel
