local Joint = require("games.linden.vehicles.coachwork.joint")
local Window = require("games.linden.vehicles.transit.bus.window")
local dark, yellow, steel, rubber = 0x0d1215, 0xf2b01e, 0x3d8b9698, 0x14191c
-- Two entrances with a pair of glazed leaves each. The leaves are cut out of the finished body, see doors/shapes.lua,
-- so everything of them lies outside the lining.
local Doors = {}

-- The frame that stays when the leaves turn away, the step below them and the drive above.
local function portal(body, from, to)
    local s, hull = body.shape, body.hull
    local low, high = s.leaf[1] - 0.006, s.leaf[2]
    local function at(z, y, depth) return hull:at("wall", z, y, depth) end
    local corners = {{from, low}, {to, low}, {to, high}, {from, high}}
    for i, a in ipairs(corners) do
        local b, rows, count = corners[i % 4 + 1], {}, i % 2 == 0 and body:steps(6, 2) or 1
        for k = 0, count do
            local z, y = a[1] + (b[1]-a[1])*k/count, a[2] + (b[2]-a[2])*k/count
            rows[k+1] = {at(z, y, 0.002), at(z, y, 0.13)}
        end
        body:grid(rows, i == 1 and yellow or dark)
    end
    Window.grid(body, {from, high, to, s.band[2]}, 1, 1, 0, Window.gloss)
    body:skin("wall", {
        {{from, s.low + 0.012, sink = 0.035}, {from, s.low, sink = 0.003}, {from, s.low + 0.05}, {from, s.leaf[1]}},
        {{to, s.low + 0.012, sink = 0.035}, {to, s.low, sink = 0.003}, {to, s.low + 0.05}, {to, s.leaf[1]}}}, body.plastic)
end

-- "hinge" is the edge at the post, where the leaf turns.
local function leaf(body, from, to, hinge)
    local low, high = unpack(body.shape.leaf)
    Window.build(body, {from, low, to, high}, {from + 0.045, low + 0.1, to - 0.045, high - 0.07},
        {round = 0.05, lining = 0x252d31, pieces = body.near and {2,6,2,6} or nil, glass = {1, 3}})
    if not body.near then return end
    local free = hinge == from and to or from
    local inward = free == to and -1 or 1
    Window.grid(body, {math.min(free, free + inward*0.014), low, math.max(free, free + inward*0.014), high}, 1, 6, -0.003, rubber)
    Window.grid(body, {from + 0.05, low + 0.018, to - 0.05, low + 0.085}, 1, 1, -0.002, steel)
    local g, x, post = body.g, 1.052, hinge - inward*0.075
    g:tube(x,0.95,post, x,1.72,post, 0.013,0.013,7,yellow)
    for _, y in ipairs({0.95, 1.72}) do g:tube(x,y,post, x+0.03,y,post, 0.011,0.011,6,yellow) end
    Window.grid(body, {hinge - inward*0.006 - 0.004, low, hinge - inward*0.006 + 0.004, high}, 1, 6, -0.003, Joint.color)
end

-- The button beside an entrance has a green ring.
local function button(body, z)
    local g, p = body.g, body.hull:wall(z, 1.27)
    g:tube(p[1]-0.004,1.27,z, p[1]+0.012,1.27,z, 0.05,0.046,14,yellow)
    g:tube(p[1]+0.012,1.27,z, p[1]+0.017,1.27,z, 0.031,0.029,14,0x157c6e)
end

-- The black post between the nose and the front entrance. Its heights match those of the leaf.
local function post(body, from, to)
    local s, rows = body.shape, {{}, {}}
    local low, high, count = s.leaf[1], s.leaf[2], body:steps(6, 2)
    for i, z in ipairs({from, to}) do
        rows[i][1] = {z, s.low}
        for k = 0, count do rows[i][k+2] = {z, low + (high-low)*k/count} end
        rows[i][count+3] = {z, s.band[2]}
    end
    body:skin("wall", rows, Window.gloss)
end

function Doors.build(body)
    post(body, body.hull.fore, body.shape.portals[1][1])
    for _, p in ipairs(body.shape.portals) do
        local middle = (p[1]+p[2]) / 2
        portal(body, p[1], p[2])
        leaf(body, p[1], middle, p[1])
        leaf(body, middle, p[2], p[2])
        if body.near then button(body, p[2] + 0.02) end
    end
end

return Doors
