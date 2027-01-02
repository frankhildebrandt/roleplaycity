local Materials = require("games.linden.scenery.materials")
local Wall = require("games.linden.scenery.buildings.wall")
local Openings = require("games.linden.scenery.buildings.block.openings")
local porch = require("games.linden.scenery.buildings.block.porch")
local yard = require("games.linden.scenery.buildings.block.yard")
local stone = Materials.concrete + 0x928678
local casing = 2 * Materials.casing

-- A part of the long wall between two places, with its plinth already in place. Doors start above their step.
local function span(k, p, from, to, door)
    local part = Wall.new(k, to - from, p.d / 2, p.base, false, (from + to) / 2)
    part:fill(door and Openings.step or Openings.plinth, stone)
    return part
end

local function cornice(part, p)
    part:fill(Openings.cornice - 0.165)
    part:fill(Openings.cornice + 0.165, part.kit.trim)
    part.color = p.wall
end

local function pane(k, p, x, y, color)
    return k:windowColor(x, y, p.d / 2, color or k.glass)
end

local function window(part, p, column, front)
    local x = column * p.column
    local y, w, h = Openings.ground(front, column)
    part:cut(x, y, w + casing, h + casing, Materials.framed(pane(part.kit, p, x, y)))
end

-- Two neighbouring flats with the same windows from the ground floor up.
local function pair(part, p, side)
    local y, w, h = Openings.ground(true, side)
    part:framed(y, h, 2, p.column, w, function(x) return pane(part.kit, p, x, y) end)
    cornice(part, p)
end

local function storeys(part, p, count)
    for level = 1, p.floors do
        local y = Openings.storey(p, level)
        part:framed(y, Openings.flat.h, count, p.column, Openings.flat.w, function(x)
            return pane(part.kit, p, x, y, p.pane(level, math.floor(x / p.column + 0.5)))
        end)
    end
    part:fill(p.eave)
end

-- The light behind the glass shows from afar. Two rows keep each pane below the height of a furnished window.
local function entrance(part, p, x, opening)
    local y, w = Openings.step, opening.w
    part:cut(x, y + 0.255, w, 0.51, p.door)
    for i = 0, 1 do
        local middle = y + 0.51 + (i + 0.5) * 0.75
        if x == 0 then
            part:row(middle, 0.75, 2, w / 2, w / 2, function(at) return at < 0 and p.door or p.glow end)
        else
            part:cut(x, middle, w * 0.8, 0.75, p.glow)
        end
    end
    part:cut(x, y + (2.01 + opening.h) / 2, w, opening.h - 2.01, p.door)
end

local function staircase(part, p)
    local k = part.kit
    entrance(part, p, 0, Openings.door)
    cornice(part, p)
    local picture = Openings.picture(p)
    if picture then part:cut(0, picture.y, picture.size, picture.size, p.tile) end
    for _, light in ipairs(Openings.stairs(p)) do
        if light.strip then
            part:cut(0, light.y, light.w, light.h, pane(k, p, 0, light.y))
        else
            part:cut(0, light.y, light.w + casing, light.h + casing, Materials.framed(pane(k, p, 0, light.y)))
        end
    end
    part:fill(p.eave)
end

local function front(k, p, inner)
    for side = -1, 1, 2 do
        local part = span(k, p, side < 0 and -p.w / 2 or inner, side < 0 and -inner or p.w / 2)
        pair(part, p, side)
        storeys(part, p, 2)
    end
    staircase(span(k, p, -inner, inner, true), p)
end

local function rear(k, p, inner)
    local edge = 1.5 * p.column
    local outside, door = span(k, p, -p.w / 2, -edge), span(k, p, -edge, -inner, true)
    window(outside, p, -2)
    entrance(door, p, -p.column, Openings.back)
    local middle, flats = span(k, p, -inner, inner), span(k, p, inner, p.w / 2)
    window(middle, p, 0)
    pair(flats, p, 1)
    for _, part in ipairs({outside, door, middle}) do cornice(part, p) end
    local upper = Wall.new(k, p.w, p.d / 2, p.wall)
    upper.bottom = Openings.cornice + 0.165
    storeys(upper, p, 5)
end

local function side(k, p, s)
    local wall = Wall.new(k, p.d, s * p.w / 2, p.base, true)
    wall:fill(Openings.plinth, stone)
    local y, w, h = Openings.side(0)
    local function lights(height, tall)
        wall:framed(height, tall, 3, p.d * 0.28, w, function(z) return k:windowColor(s * p.w / 2, height, z, k.glass) end)
    end
    lights(y, h)
    cornice(wall, p)
    for level = 1, p.floors do lights(Openings.storey(p, level), Openings.flat.h) end
    wall:fill(p.eave)
end

-- Plain walls with every opening cut into them, in the same places as on the near model.
return function(k, back, p)
    local inner = p.w / 2 - 2 * (p.w / 2 - 1.5 * p.column)
    front(k, p, inner)
    rear(back, p, inner)
    for s = -1, 1, 2 do side(k, p, s) end
    if k.detail > 2 then return end
    porch.front(k, p)
    porch.rear(back, p)
    yard(k, back, p)
end
