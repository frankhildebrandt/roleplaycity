local Materials = require("games.linden.scenery.materials")
local balcony = require("games.linden.scenery.buildings.balcony")
local Openings = require("games.linden.scenery.buildings.block.openings")
local porch = require("games.linden.scenery.buildings.block.porch")
local picture = require("games.linden.scenery.buildings.block.picture")
local yard = require("games.linden.scenery.buildings.block.yard")
local zinc = Materials.iron + 0x7d8683

-- A barred cellar light in the plinth, with its frame standing proud of the stone.
local function cellar(k, p, x)
    local z = p.d / 2 + 0.07
    k:box(x, 0.245, z, 1.06, 0.34, 0.05, k.trim)
    k:panel(x, 0.245, z + 0.032, 0.92, 0.22, 0x27302e)
    if k.detail > 0 then return end
    for i = -3, 3 do k:box(x + i * 0.13, 0.245, z + 0.04, 0.022, 0.22, 0.022, k.iron) end
end

local function storeys(k, p, front)
    local flat = Openings.flat
    for level = 1, p.floors do
        local y = Openings.storey(p, level)
        for column = -2, 2 do
            local x = column * p.column
            if column ~= 0 or not front then k:window(x, y, p.d / 2, flat.w, flat.h, p.pane(level, column)) end
            if front and math.abs(column) == k.b.seed % 2 + 1 then
                balcony(k, x, y - 1.05, p.d / 2, 2.86, p.d * 0.064, k.iron)
            end
        end
    end
end

local function ground(k, p, front)
    for column = -2, 2 do
        if (front and column ~= 0) or (not front and column ~= -1) then
            local y, w, h = Openings.ground(front, column)
            k:window(column * p.column, y, p.d / 2, w, h, k.glass)
        end
    end
    for s = -1, 1, 2 do cellar(k, p, s * 2 * p.column) end
end

-- Thin bars divide the tall glass at every landing, a frame of trim closes it against the plaster.
local function strip(k, p, light)
    local z, low = p.d / 2, light.y - light.h / 2
    k:panel(0, light.y, z + 0.055, light.w, light.h, k:windowColor(0, light.y, z, k.glass))
    for s = -1, 1, 2 do
        k:box(s * (light.w / 2 + 0.06), light.y, z + 0.05, 0.12, light.h + 0.24, 0.16, k.trim)
        k:box(0, light.y + s * (light.h / 2 + 0.06), z + 0.05, light.w, 0.12, 0.16, k.trim)
    end
    if k.detail > 0 then return end
    local count = math.floor(light.h / 0.75 + 0.5)
    for i = 1, count - 1 do k:box(0, low + i * light.h / count, z + 0.07, light.w, 0.05, 0.05, zinc) end
    k:box(0, light.y, z + 0.075, 0.05, light.h, 0.05, zinc)
end

local function staircase(k, p)
    for _, light in ipairs(Openings.stairs(p)) do
        if light.strip then strip(k, p, light) else k:window(0, light.y, p.d / 2, light.w, light.h, k.glass) end
    end
    if Openings.picture(p) then picture(k, p, Openings.picture(p)) end
end

local function sides(k, p)
    local y, w, h = Openings.side()
    for s = -1, 1, 2 do
        for i = -1, 1 do
            local z = i * p.d * 0.28
            local function light(height, tall)
                k:framed(s * (p.w / 2 + 0.06), height, z, w, tall, k:windowColor(s * p.w / 2, height, z, k.glass), true)
            end
            light(y, h)
            for level = 1, p.floors do light(Openings.storey(p, level), Openings.flat.h) end
            k:box(s * (p.w / 2 + 0.08), y - h / 2 - 0.08, z, 0.22, 0.12, w + 0.3, k.trim)
        end
    end
end

return function(k, back, p)
    local base, top = Openings.plinth, Openings.cornice
    k:body(p.w, p.d, p.eave, p.wall)
    k:box(0, (base + top) / 2, 0, p.w + 0.06, top - base, p.d + 0.06, p.base)
    k:box(0, top, 0, p.w + 0.42, 0.33, p.d + 0.54, k.trim)
    for s = -1, 1, 2 do
        k:box(p.w * 0.48 * s, (top + p.eave) / 2, p.d / 2, 0.48, p.eave - top, 0.28, k.trim)
    end
    storeys(k, p, true)
    storeys(back, p, false)
    ground(k, p, true)
    ground(back, p, false)
    staircase(k, p)
    sides(k, p)
    porch.front(k, p)
    porch.rear(back, p)
    yard(k, back, p)
end
