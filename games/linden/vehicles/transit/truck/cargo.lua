-- The box for the freight: even panels between metal edges, with two doors at the back.
local Body = require("games.linden.vehicles.coachwork.body")
local Ends = require("games.linden.vehicles.coachwork.ends")
local Panels = require("games.linden.vehicles.transit.panels")
local Roof = require("games.linden.vehicles.transit.roof")
local Shape = require("games.linden.vehicles.transit.truck.shape")
local metal, steel, black, red, amber = 0xbac6c6, 0x8f9a9d, 0x1a2023, 0xa81f19, 0xe58420
local bend, wall = Panels.bend, Panels.wall

local function shell(body)
    local s, hull = body.shape, body.hull
    local from, to, top = hull:shoulder(-1, 2), hull:shoulder(1, 2), s.roof.top
    wall(body, from, to, s.low, s.rail, metal)
    wall(body, from, from + s.edge, s.rail, s.cornice, metal)
    wall(body, from + s.edge, to - s.edge, s.rail, s.cornice, body.accent)
    wall(body, to - s.edge, to, s.rail, s.cornice, metal)
    wall(body, from, to, s.cornice, top, metal)
    bend(body, -1, {s.low, top}, metal)
    bend(body, 1, {s.low, top}, metal)
    local _, flat = hull:corner(-1)
    Ends.plate(body, -1, {0, flat}, {s.low, top}, body.accent)
    Roof.build(body, body.accent)
    body.g:box(0, s.low, (from+to)/2, 2*flat, 0.02, to-from, black)
end

-- Lips on the rail and the cornice catch the light, and lamps mark the length of the box.
local function trim(body)
    local s, g = body.shape, body.g
    local from, to = body.hull:shoulder(-1, 2), body.hull:shoulder(1, 2)
    for side = -1, 1, 2 do
        for _, y in ipairs({s.rail, s.cornice}) do
            g:box(side*1.121, y, (from+to)/2, 0.01, 0.012, to-from, metal)
        end
        for _, z in ipairs({-1.05, 0.42, 1.9, 3.3}) do
            g:box(side*1.121, 1.05, z, 0.012, 0.05, 0.12, black)
            g:box(side*1.124, 1.05, z, 0.014, 0.036, 0.1, amber)
        end
    end
end

-- The bars that lock a door turn in brackets. A lever at the height of the hands moves each of them.
local function locks(g, side)
    for _, x in ipairs({0.13, 0.93}) do
        g:tube(side*x,1.07,3.5, side*x,3.18,3.5, 0.013,0.013,8,steel)
        for _, y in ipairs({1.075, 1.3, 2.1, 2.9, 3.165}) do g:box(side*x, y, 3.488, 0.07, 0.045, 0.03, metal) end
        g:box(side*(x + (x < 0.5 and 0.1 or -0.1)), 1.62, 3.512, 0.26, 0.03, 0.014, steel)
        g:box(side*x, 1.62, 3.5, 0.06, 0.07, 0.034, black)
    end
end

local function hinges(g, side)
    for _, y in ipairs({1.3, 1.9, 2.5, 3.0}) do
        g:box(side*0.99, y, 3.478, 0.16, 0.05, 0.012, metal)
        g:tube(side*1.085,y-0.045,3.47, side*1.085,y+0.045,3.47, 0.018,0.018,8,metal)
    end
end

-- Both doors lie in a frame of metal. Rubber fills the gaps around them.
local function doors(body)
    local s, g = body.shape, body.g
    local _, flat = body.hull:corner(1)
    Ends.plate(body, 1, {0, flat}, {s.low, 1.115}, metal)
    Ends.plate(body, 1, {0, flat}, {1.115, 3.135}, black)
    Ends.plate(body, 1, {0, flat}, {3.135, s.roof.top}, metal)
    for side = -1, 1, 2 do
        g:box(side*0.5385, 2.125, 3.458, 1.053, 1.99, 0.03, body.accent)
        g:box(side*1.0, 3.172, 3.45, 0.13, 0.04, 0.02, red)
        if body.near then
            locks(g, side)
            hinges(g, side)
        else g:box(side*0.13, 2.125, 3.49, 0.03, 2.1, 0.03, steel) end
    end
end

return function(g, level, paint, accent)
    local body = Body.new(g, Shape.box, level, paint, accent)
    shell(body)
    doors(body)
    if body.near then trim(body) end
end
