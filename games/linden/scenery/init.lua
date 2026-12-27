local street = require("games.linden.scenery.street")
local facade = require("games.linden.scenery.facade")
local store = require("games.linden.scenery.shop")
local park = require("games.linden.scenery.park")
local Nature = require("games.linden.scenery.nature")
local Buildings = require("games.linden.scenery.buildings")
local Plots = require("games.linden.scenery.plots")
local City = require("games.linden.scenery.city")
local Coast = require("games.linden.scenery.coast")
local Doors = require("games.linden.placements.polizei.tueren")
local SlidingDoors = require("games.linden.placements.schiebetueren")
local Scenery = {
    horizon = require("games.linden.scenery.horizon"),
    fixtures = require("games.linden.scenery.clocks"),
    precipitation = require("games.linden.scenery.rain"),
}

function Scenery.update(world)
    if world.objects and world.objects.polizeiDoors then Doors.display(world) end
    SlidingDoors.display(world)
end

-- Only level streets can use a single reflected camera. Hills use a rough sky reflection.
function Scenery.reflection(world, player, climate)
    if not climate or climate.weather[4] <= 0.14 then return end
    if player.state and (player.state.floor or 0) > 0 then return end
    local x, z = player.x, player.z
    local y = world:height(x, z)
    for _, step in ipairs({-12, 12}) do
        if math.abs(world:height(x + step, z) - y) > 0.12 then return end
        if math.abs(world:height(x, z + step) - y) > 0.12 then return end
    end
    return y
end

function Scenery.labelDetail(cell)
    return cell.quay and 0 or 1
end

function Scenery.tile(cell, detail)
    local g = Geometry.new()
    if cell.quay then
        street(g, cell, detail)
    else
        Nature.draw(g, cell, detail)
        City.draw(g, cell, detail)
        Coast.draw(g, cell, detail)
        for _, b in ipairs(cell.buildings) do Buildings.draw(g, b, detail) end
        for _, plot in ipairs(cell.plots) do Plots.draw(g, cell, plot, detail) end
    end
    if cell.park then park(g, cell, detail) end
    for _, shop in ipairs(cell.shops) do
        facade(g, shop, cell, detail)
        if not shop.fitted then store(g, shop, detail) end
    end
    g:upload()
    return g
end

function Scenery.door()
    local g = Geometry.new()
    g:box(0, 1.49, 0, 1.86, 2.98, 0.136, 0x183f3b)
    for _, sign in ipairs({-1, 1}) do
        g:box(0, 1.81, sign * 0.079, 1.59, 1.92, 0.035, 0x49696b)
        g:box(0, 1.81, sign * 0.107, 0.07, 2.11, 0.044, 0x173b38)
        g:box(0, 2.29, sign * 0.107, 1.69, 0.067, 0.044, 0x173b38)
        g:box(0, 0.414, sign * 0.086, 1.57, 0.52, 0.045, 0x266052)
        g:box(0.674, 1.27, sign * 0.16, 0.045, 0.53, 0.051, 0xedb963)
        g:box(0, 1.82, sign * 0.127, 0.91, 0.34, 0.049, 0x233d39)
    end
    g:upload()
    return g
end

-- Each kit can supply all eight light slots. Illuminate only the nearest building.
local function venueLights(renderer, cell, player)
    local nearest, distance
    for _, site in ipairs(cell.venues) do
        local dx = math.max(0, math.abs(player.x - site.x) - site.rx)
        local dz = math.max(0, math.abs(player.z - site.z) - site.rz)
        local d = dx*dx + dz*dz
        if d < (distance or 30^2) then nearest, distance = site, d end
    end
    if nearest then nearest.lights(renderer, cell, player) end
end

local function streetLights(renderer, cell, player, climate)
    local power = climate and climate.lamps or 0
    if power == 0 or (player.state and (player.state.floor or 0) > 0) then return end
    local function lamp(x, z)
        if (x - player.x)^2 + (z - player.z)^2 < 16^2 then
            renderer:light(x, 3.94, z, 8.6, 0xffc882, 1.33 * power)
        end
    end
    if cell.quay then
        for _, side in ipairs({-1, 1}) do lamp(cell.x + side * 4.8, cell.z + 8.6) end
        if not cell.park and player.z > cell.z + 1 then
            for _, shop in ipairs(cell.shops) do
                renderer:light(shop.door.x, 2.67, cell.z + 1, 6.3, 0xffc073, power * 0.96)
            end
        end
    end
    for _, item in ipairs(cell.city or {}) do
        if item.kind == "lamp" or item.kind == "banner" then lamp(item.x, item.z) end
    end
end

function Scenery.lights(renderer, cell, player, climate)
    streetLights(renderer, cell, player, climate)
    if cell.venues then return venueLights(renderer, cell, player) end
    local relativeZ = player.z - cell.z
    if relativeZ > 10 or relativeZ < -14 then return end
    for _, shop in ipairs(cell.shops) do
        if math.abs(shop.door.x - player.x) < 6.4 then
            for _, dx in ipairs({-3.75, 3.75, 0}) do
                for _, dz in ipairs({-2.85, -6.85}) do
                    renderer:light(shop.door.x + dx, 2.54, cell.z + dz, 4.65, 0xffc674, 0.78)
                end
            end
        end
    end
end

function Scenery.labels(fonts, cell, open)
    if not cell.quay then
        Coast.label(fonts, cell)
        for _, b in ipairs(cell.buildings) do Buildings.label(fonts, b, cell.x + b.x, cell.z + b.z) end
        for _, plot in ipairs(cell.plots) do Plots.label(fonts, cell, plot) end
        return
    end
    if cell.park then return end
    local cream = 0xffebc7
    local x, z = cell.x, cell.z
    for _, shop in ipairs(cell.shops) do
        local door = shop.door
        if not shop.fitted then
            fonts.serif:sign(shop.sign, door.x, 3.628, z + 0.35, 0.635, 0, cream, 0.12)
        end
        if not open[door.id] then
            fonts.bold:sign(shop.plaque, door.x, 1.82, z + 0.158, 0.146, 0, cream, 0.08)
        end
    end
    if cell.shops[2].fitted then return end
    fonts.serif:sign("Kaffee", x + 2.15, 0.91, z + 1.35, 0.17, 0, cream, 0.02)
    fonts.body:sign("Espresso", x + 2.15, 0.638, z + 1.35, 0.108, 0, cream, 0.02)
    fonts.body:sign("Flat White", x + 2.15, 0.475, z + 1.35, 0.108, 0, cream, 0.02)
    fonts.body:sign("Kuchen", x + 2.15, 0.32, z + 1.35, 0.108, 0, cream, 0.02)
end

return Scenery
