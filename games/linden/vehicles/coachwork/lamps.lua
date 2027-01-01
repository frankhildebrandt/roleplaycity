local Ends = require("games.linden.vehicles.coachwork.ends")
local Glass = require("games.linden.vehicles.glass")
local chrome, mirror, rubber = 0xc9ced0, 0xe3e7e8, 0x14191c
local tints = {red = 0xa81f19, amber = 0xe58420, white = 0xdcdad2}
local Lamps = {}

-- A round headlamp: a chrome ring, the bowl of the reflector with its bulb, and a domed glass with upright ribs.
function Lamps.head(body, field)
    local s = body.shape.headlamp
    local x, y, r = s.x, s.y, s.radius
    local at = Ends.opening(body, -1, field, {corners = Ends.box(x-r, y-r, x+r, y+r), radius = r, steps = 6})
    local function rings(steps)
        local loops = {}
        for i, step in ipairs(steps) do loops[i] = at(step[1], step[2]) end
        return loops
    end
    if not body.near then
        Ends.ring(body, -1, rings({{0,0}, {0.014,0}}), chrome)
        return Ends.ring(body, -1, rings({{0.014,0}, {0.999*r,-0.012}}), mirror)
    end
    Ends.ring(body, -1, rings({{0,0}, {0.002,-0.008}, {0.011,-0.008}, {0.014,0.003}}), chrome)
    Ends.ring(body, -1, rings({{0.014,0.003}, {0.035,0.018}, {0.07,0.03}, {0.999*r,0.034}}), mirror)
    Ends.ring(body, -1, rings({{0.014,0.002}, {0.045,-0.007}, {0.078,-0.011}, {0.999*r,-0.013}}), Glass.clear)
    local u = body.hull:across(-1, x)
    local p = body.hull:at("wall", u, y, 0.014)
    for side = -1, 1, 2 do body.g:oval(side*p[1], p[2], p[3], 0.016, 0.016, 0.022, 8, 0xf6efd8) end
    for i = -3, 3 do
        local across = i*0.025
        local reach = math.sqrt((r-0.018)^2 - across^2)
        local low = body.hull:at("wall", u+across, y, 0.001 - 0.01*(1 - (i/4)^2))
        for side = -1, 1, 2 do body.g:box(side*low[1], y, low[3], 0.0022, 2*reach*0.93, 0.002, 0xb9c4c8) end
    end
end

-- The lamps at the tail lie in a rubber frame. Ribs divide the red part.
function Lamps.tail(body, field)
    local s = body.shape.taillamp
    local function box(b) return Ends.box(b[1], b[2], b[3], b[4]) end
    local at = Ends.opening(body, 1, field, {corners = box(s.frame), radius = 0.016})
    local loops = {at(0,0), at(0.003,-0.004), at(0.009,-0.004), at(0.011,0.003), at(0.08,0.003)}
    if not body.near then loops = {at(0,0), at(0.011,0.002), at(0.08,0.002)} end
    Ends.ring(body, 1, loops, rubber)
    local function carry(places)
        local result = {}
        for i, p in ipairs(places) do result[i] = {body.hull:across(1, p[1]), p[2]} end
        return result
    end
    local function lens(b, color) body:block("wall", box(b), 0.005, 0.006, color, carry, true) end
    local r, ribs = s.red, body:steps(4, 1)
    local step = (r[4]-r[2]) / ribs
    for i = 0, ribs-1 do lens({r[1], r[2] + i*step, r[3], r[2] + (i+1)*step - 0.002}, tints.red) end
    lens(s.amber, tints.amber)
    lens(s.white, tints.white)
end

return Lamps
