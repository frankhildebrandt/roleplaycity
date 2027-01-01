local Body = require("games.linden.vehicles.coachwork.body")
local Cast = require("games.linden.vehicles.coachwork.cast")
local Chassis = require("games.linden.vehicles.chassis")
local Fold = require("games.linden.vehicles.coachwork.open.fold")
local Frame = require("games.linden.vehicles.coachwork.open.frame")
local Shell = require("games.linden.vehicles.coachwork.open.shell")
local Soft = require("games.linden.vehicles.coachwork.open.soft")
local Tub = require("games.linden.vehicles.coachwork.open.tub")
local hoops = require("games.linden.vehicles.coachwork.open.hoops")
local cover = require("games.linden.vehicles.coachwork.open.cover")
local ease = require("games.linden.ease")
local pieces = require("games.linden.vehicles.coachwork.open.pieces")
local far = 9
-- Convertibles: the open cabin in place of a house, and the soft top that render.lua draws on its own.
local Open = {}

function Open.build(body)
    Frame.build(body)
    Tub.build(body)
    if body.near and body.shape.hoops then hoops(body) end
end

local function draw(spec, level, color, make)
    local cast = Cast.new()
    make(Body.new(cast, spec, level, color, Cast.roof))
    return cast
end

-- The side windows left (-1) or right (1) of the middle.
local function half(cast, side)
    local part, list = Cast.new(), cast.faces
    for i = 1, #list, 10 do
        if side*list[i] > 0 then part:triangle(unpack(list, i, i+9)) end
    end
    return part
end

-- All parts of the top for one model and stage, counted from their hinges. The windows slide into the doors.
local function shape(spec, level, at)
    local soft, parts = Soft.spec(spec), {}
    local top = draw(soft, level, Cast.roof, level == 2 and Shell.distant or Shell.fabric)
    parts.front = pieces(top, -far, at.front[2], at.front)
    local edge = level == 2 and soft.coach.cabin.rear - soft.coach.cabin.bend or at.middle[2]
    parts.middle = pieces(top, at.front[2], edge, at.middle)
    parts.rear = pieces(top, edge, far, at.rear)
    if level == 2 then return parts end
    parts.cover = pieces(draw(spec, level, Cast.paint, cover), -far, far, at.lid)
    local panes = draw(soft, level, Cast.roof, Shell.panes)
    parts.left, parts.right = half(panes, -1), half(panes, 1)
    return parts
end

local function mesh(cast, smooth, paint, accent)
    local g = Geometry.new()
    cast:pour(g, paint, accent)
    if g.smooth then g:smooth(smooth) end
    g:upload()
    return g
end

-- A window slides down before its door opens and before the top moves.
local function window(renderer, pane, car, pitch, roll, side, t)
    local door = car.swing and car.swing[side < 0 and 1 or 2]
    local down = ease(math.max(t/0.12, door and door.time/0.3 or 0))
    if not pane or down == 1 then return end
    local x, y, z = Chassis.mount(car, pitch, roll, 0.14*side*down, -0.44*down, 0)
    renderer:draw(pane, x, y, z, car.yaw, pitch, roll)
end

-- The function that draws the top of a model, open at 1 and closed at 0.
function Open.roof(spec)
    local at, shapes = Fold.hinges(spec, Body.hull(Soft.spec(spec))), {}
    return function(renderer, cache, car, pitch, roll, level, t, paint, accent)
        paint, accent = paint or spec.paint, accent or spec.accent
        shapes[level] = shapes[level] or shape(spec, level, at)
        if not cache.rear then
            for name, cast in pairs(shapes[level]) do cache[name] = mesh(cast, spec.smooth, paint, accent) end
        end
        for name, pose in pairs(Fold.pose(at, t)) do
            if cache[name] and (t < 1 or name == "cover") then
                local x, y, z = Chassis.mount(car, pitch, roll, 0, pose.place[1], pose.place[2])
                renderer:draw(cache[name], x, y, z, Chassis.swing(car.yaw, pitch, roll, pose.angle))
            end
        end
        window(renderer, cache.left, car, pitch, roll, -1, t)
        window(renderer, cache.right, car, pitch, roll, 1, t)
    end
end

return Open
