local Ends = require("games.linden.vehicles.coachwork.ends")
local House = require("games.linden.vehicles.coachwork.house")
local Joint = require("games.linden.vehicles.coachwork.joint")
local Outline = require("games.linden.vehicles.coachwork.outline")
local Glass = require("games.linden.vehicles.glass")
local Side = require("games.linden.vehicles.transit.cabin.side")
local black, gloss = 0x171d20, 0x3d0d1113

local function same(points) return points end

-- The windscreen reaches a little around the corners. Below it lies the black cowl with the slots of the fan.
local function windscreen(body)
    local s, hull = body.shape, body.hull
    local w, _, _, side = s.windscreen, hull:corner(-1)
    local function place(points)
        local result = {}
        for i, p in ipairs(points) do result[i] = {hull:across(-1, p[1]), p[2], corner = p.corner, edge = p.edge} end
        return result
    end
    local pieces = body.near and {6,8,6} or {2,2,2}
    local field = {{0,w.low}, {side,w.low}, {side,s.roof.top}, {0,s.roof.top}}
    local metal = {{0,w.low}, {w.foot+0.035,w.low}, {w.head+0.035,w.high+0.03}, {0,w.high+0.03}}
    local function loop(shape) return place(Outline.round(shape, 0, 0, body.bends, pieces, true)) end
    local outer = {loop(field)}
    for _, l in ipairs(body.blend(outer[1], loop(metal), body:steps(5, 2))) do outer[#outer+1] = l end
    outer[#outer+1] = loop(metal)
    local shape = {{0,w.low}, {w.foot,w.low}, {w.head,w.high}, {0,w.high}}
    House.window(body, outer, House.smaller(body, shape, {0.03,0,0,0}, 0.05, pieces, true), place, hull:across(-1, 0))
    local low, high = hull:at("wall", hull:across(-1, w.foot), w.low+0.05, 0), hull:at("wall", hull:across(-1, w.head), w.high-0.02, 0)
    Glass.screen(body.g, low, high)
    Ends.plate(body, -1, Ends.spread(0, side, body:steps(10, 3)), {s.cowl, s.cowl+0.012, w.low}, gloss)
end

-- The window of the door, its frame and the metal above it.
local function door(body)
    local s = body.shape
    local d, top = s.door, s.roof.top
    local pieces = body.near and {4,4,4,4} or {1,1,1,1}
    local shape = {{d.corner,d.belt}, {d.rear,d.belt}, {d.rear,d.top}, {d.head,d.top}}
    House.window(body, House.jointed(body, shape, {false,true,true,true}, pieces, same),
        House.smaller(body, {{d.corner,d.belt-d.drop}, {d.rear,d.belt}, {d.rear,d.top}, {d.head,d.top}}, d.glass, d.round, pieces), same)
    local rows, count = {}, body:steps(5, 1)
    for i = 0, count do
        rows[i+1] = {}
        for k, step in ipairs(body.near and Joint.half or {{0,0}}) do
            local y = d.top + step[1]
            local post = Side.post(s, y)
            rows[i+1][k] = {post + (d.rear-post)*i/count, y, sink = step[2]}
        end
        local post = Side.post(s, top)
        rows[i+1][#rows[i+1]+1] = {post + (d.rear-post)*i/count, top}
    end
    body:skin("wall", rows, body.paint)
end

-- Plain metal between the door and the back of the cab, with the slots that let the air out.
local function rear(body)
    local s, d = body.shape, body.shape.door
    local rows = {}
    for i, step in ipairs(body.near and Joint.half or {{0,0}}) do
        rows[i] = {{d.rear + step[1], d.belt, sink = step[2]}, {d.rear + step[1], s.roof.top, sink = step[2]}}
    end
    rows[#rows+1] = {{s.back, d.belt}, {s.back, s.roof.top}}
    body:skin("wall", rows, body.paint)
    body:skin("wall", {{{d.rear-0.01, d.belt, sink = 0.036}, {d.rear-0.01, s.roof.top, sink = 0.036}},
                       {{s.back, d.belt, sink = 0.034}, {s.back, s.roof.top, sink = 0.034}}}, House.lining, true)
    if not body.near then return end
    for i = 0, 4 do
        body:block("wall", Ends.box(d.rear+0.13, d.belt+0.12+0.028*i, s.back-0.1, d.belt+0.134+0.028*i), 0.004, 0.005, black)
    end
end

return function(body)
    windscreen(body)
    door(body)
    rear(body)
end
