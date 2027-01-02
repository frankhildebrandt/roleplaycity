local Coastline = require("games.linden.scenery.buildings.coastline")
local Kit = require("games.linden.scenery.buildings.kit")
local Homes = require("games.linden.scenery.buildings.homes")
local Rural = require("games.linden.scenery.buildings.rural")
local Towers = require("games.linden.scenery.buildings.towers")
local Civic = require("games.linden.scenery.buildings.civic")
local Port = require("games.linden.scenery.buildings.port")
local Buildings = {}

local draw = {
    terrace = require("games.linden.scenery.buildings.terrace"),
    captain = Coastline.home, frontage = Coastline.shop,
    house = Homes.cottage, chalet = Homes.cottage, block = require("games.linden.scenery.buildings.block"),
    barn = Rural.barn, lookout = Rural.lookout,
    lighthouse = Towers.lighthouse, mill = Towers.mill,
    hall = Civic.hall, clock = Civic.clock,
    depot = Port.depot, terminal = Port.terminal,
    crane = require("games.linden.scenery.buildings.crane"),
}
local flues = {house = Homes.flue, chalet = Homes.flue, captain = Coastline.flue, frontage = Coastline.flue}
local signs = {
    hall = {title = "MARKTHALLE", font = "serif", y = 0.35, z = 0.45, color = 0x2d544e},
    terminal = {title = "FÄHRHAUS", font = "bold", y = 0.51, z = 0.355, color = 0x315367},
}

function Buildings.draw(g, b, detail)
    local k = Kit.new(g, b, detail)
    draw[b.kind](k, b)
    local sign = signs[b.kind]
    if sign and detail <= 1 then
        local y, z = b.h * sign.y, b.d * sign.z
        k:box(0, y, z + 0.11, 7.4, 1.11, 0.19, k.frame)
        k:box(0, y, z + 0.2, 7.21, 0.95, 0.13, sign.color)
    end
end

-- The top of the chimney from the middle of the tile, or nothing for a house without one.
function Buildings.flue(b)
    if not flues[b.kind] then return end
    local x, z = flues[b.kind](b)
    return b.x + b.facing * x, b.y + b.h + 0.1, b.z + b.facing * z
end

-- About every fourth chimney has a fire below it.
function Buildings.heated(b)
    return math.floor(b.seed / 5) % 4 == 0
end

function Buildings.label(fonts, b, x, z)
    if b.kind == "frontage" or (b.kind == "terrace" and b.name) then return Coastline.label(fonts, b, x, z) end
    local sign = signs[b.kind]
    if not sign then return end
    local front = z + b.facing * (b.d * sign.z + 0.29)
    local yaw = b.facing == 1 and 0 or math.pi
    fonts[sign.font]:sign(sign.title, x, b.y + b.h * sign.y, front, 0.745, yaw, Kit.frame, 0.11)
end

return Buildings
