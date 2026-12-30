local Wall = require("games.linden.scenery.buildings.wall")
local Frame = require("games.linden.scenery.buildings.coastline.frame")
local Downpipes = require("games.linden.scenery.buildings.downpipes")
local Joinery = require("games.linden.scenery.buildings.coastline.joinery")
local Store = require("games.linden.scenery.buildings.coastline.store")
local Materials = require("games.linden.scenery.materials")
local plinth = Materials.exterior(Materials.concrete + 0x726257)
local Walls = {}

-- Lofts and offices have frames in the colour of the house.
local function casement(k, x, y, z, w, h, paint)
    local s = z > 0 and 1 or -1
    k:panel(x, y, z + s*0.056, 0.072, h, paint)
    if k.detail > 0 then return end
    k:panel(x, y + h*0.218, z+s*0.068, w, 0.067, paint)
    for t = -1, 1, 2 do k:panel(x+t*w/2, y, z+s*0.044, 0.099, h+0.06, paint) end
    k:panel(x, y+h/2, z+s*0.072, w+0.18, 0.102, paint)
end

-- Cut the glass directly into the wall. Nearby sills and mullions add relief without
-- a second layer of glass that would flicker across the street.
local function windows(face, p, y, width, n, h, door)
    local k, z = face.kit, face.offset
    local spacing = width/n
    local w = math.min(spacing * (p.business and 0.71 or 0.56), 2.24)
    if door and k.detail > 1 then
        face:row(0.52, 0.94, n, spacing, w + Materials.casing, function(_, col) return col == 0 and p.paint or p.wall end)
    end
    local function pane(x, col)
        if door and col == 0 then return k.detail > 1 and p.paint or p.wall end
        return Joinery.glass(k, x, y, z)
    end
    if p.business then
        face:row(y, h, n, spacing, w, pane)
    else
        face:framed(y, h - Materials.casing, n, spacing, w - Materials.casing, pane)
    end
    if k.detail > 1 then return end
    local s = z > 0 and 1 or -1
    for i = 1, n do
        local x = (i - (n+1)/2) * spacing
        if x == 0 and door then
            Joinery.door(k, 0, z, p.paint, false)
        else
            if p.business then casement(k, x, y, z, w, h, p.paint) end
            if k.detail == 0 then
                k:box(x, y-h/2, z+s*0.071, w+0.28, 0.123, 0.24, Joinery.stone)
            end
        end
    end
end

local function ground(face, p, front, side)
    local k = face.kit
    if front and k.b.name then
        Store.draw(face, p)
        if k.detail == 0 then face:fill(3.88, p.paint) end
    elseif front and p.freight then
        face:fill(0.03)
        face:row(1.63, 3.13, 1, p.w, p.w*0.56, Materials.iron + p.paint)
        if k.detail < 2 then
            k:panel(0, 1.63, face.offset+0.051, 0.13, 3.13, k.iron)
            for s = -1, 1, 2 do
                k:panel(s*p.w*0.141, 2.46, face.offset+0.054, p.w*0.23, 0.54, k.glass)
            end
        end
    else
        face:fill(0.026, plinth)
        windows(face, p, 1.96, face.half*2, 3, 1.8, not side)
    end
end

local function wall(k, p, width, z, side)
    local face = Wall.new(k, width, z, p.wall)
    local front = not side and z > 0
    if k.detail == 3 and not front then return face:fill(p.eave) end
    ground(face, p, front, side)
    local n = math.max(3, math.floor(width/2.63 + 0.5))
    for floor = 2, k.b.floors do
        local y = 5.61 + (floor-2)*3.05
        windows(face, p, y, width, n, p.business and 2.03 or 1.75)
    end
    face:fill(p.eave)
end

function Walls.draw(k, p)
    local endWall = Frame.turn(k)
    for s = -1, 1, 2 do
        wall(k, p, p.w, s*p.d/2, false)
        if not Frame.joined(k.b, s) then
            wall(endWall, p, p.d, s*p.w/2, true)
        else
            local width = Frame.inset
            k:box(s*(p.w+width)/2, (p.eave-1.5)/2, 0, width, p.eave+1.5, p.d+0.12, p.wall)
        end
    end
    if k.detail > 1 then return end
    k:box(0, -0.07, 0, p.w+0.09, 0.79, p.d+0.14, plinth)
    -- Drop the stone lip below the gable soffit at eave minus 20 cm.
    k:box(0, p.eave-0.102, 0, p.w+0.33, 0.22, p.d+0.46, p.stone)
    if k.b.floors > 1 then k:box(0, 3.98, 0, p.w+0.24, 0.16, p.d+0.31, p.stone) end
    for s = -1, 1, 2 do
        k:box(s*(p.w/2-0.08), p.eave/2, p.d/2, 0.24, p.eave-0.06, 0.32, p.stone)
    end
    if k.detail > 0 then return end
    for _, pipe in ipairs(Downpipes.terrace(p.w, p.d)) do
        k:box(pipe[1], p.eave/2, pipe[2], 0.079, p.eave-0.22, 0.087, Materials.iron + k.iron)
    end
end

return Walls
