local Projects = require("games.linden.klint.projects")
local Grounds = require("games.linden.klint.grounds")
local Quays = require("games.linden.klint.quays")
local Stairs = require("games.linden.klint.waterfront.stairs")
local Walk = require("games.linden.klint.sidewalk")
local Backstreets = require("games.linden.klint.lanes")
local Atlas = require("games.linden.island.atlas")
local Buckets = require("engine.world.buckets")
local shore = require("games.linden.island.shore")
local Water = require("games.linden.island.water")
local Lanes = require("games.linden.island.lanes")
local Surface = require("games.linden.island.streets.surface")
local Asphalt = require("games.linden.places.asphalt.floors")
local grade = require("games.linden.island.grade")
local Woodland = require("games.linden.places.woodland.grounds")
local buildings = require("games.linden.island.buildings")
local Forecourts = require("games.linden.island.forecourts")

local Summer = require("games.linden.places.summer.grounds")
local min, max, abs, sin, cos = math.min, math.max, math.abs, math.sin, math.cos
local Terrain = {step = 2, sea = Water.sea, level = Water.level, bed = require("games.linden.island.cellar").bed}

local function fade(t)
    t = min(1, max(0, t))
    return t * t * (3 - 2 * t)
end

local function hill(x, z, width, depth)
    local u, v = x / width, z / depth
    local h = max(0, 1 - u*u - v*v)
    return h * h
end

-- The two mountain chains leave a north/south saddle between them.
local function highland(x, z)
    local ridge = hill(x + 1910, z + 3800, 1610, 2180)
    local east = hill(x - 1180, z + 4780, 1770, 1570)
    local mass = 195 * ridge + 175 * east
               + 227 * hill(x + 2110, z + 3410, 870, 810)
               + 142 * hill(x + 2450, z + 4210, 680, 720)
               + 178 * hill(x - 920, z + 5020, 750, 940)
    local crags = sin(x / 88 + sin(z / 145)) * cos(z / 111) + 0.3 * sin(x / 47 + z / 53)
    return mass + 23 * crags * (ridge^3 + east^3)
end

local function elevation(x, z, distance)
    local city = max(abs(x) - 295, abs(z) - 240)
    if city <= 0 then return 0 end
    local hills = (z < -1550 and highland(x, z) or 0)
                + 53 * hill(x + 1680, z - 1060, 1250, 1140)
                + 38 * hill(x - 1880, z - 590, 840, 1030)
                + 77 * hill(x + 2600, z + 2180, 1080, 1140)
                + 30 * hill(x - 520, z + 1520, 1350, 1100)
    local rolls = 4.5 * sin(x / 238) * cos(z / 141) + 3 * sin((z + x) / 315)
    local height = (hills + 9 + rolls) * fade(city / 360)
    if distance >= 220 then return height end
    local coast = fade((distance - 8) / 212)
    local shelf = Terrain.sea + distance * (0.055 + 0.015 * sin(x / 210 + z / 230))
    if distance < 30 then shelf = shelf + (Water.level(x, z) - Terrain.sea) * (1 - fade(distance/30)) end
    return shelf + (height - shelf) * coast
end

-- Level plots have a small apron and a gradual transition back to the surrounding land.
local pads = Buckets.new(96)
local function platform(x, z, w, d, y, blend, slope)
    local pad = {x = x, z = z, w = w / 2, d = d / 2, y = y, blend = blend, slope = slope or 0}
    local u, v = pad.w + blend, pad.d + blend
    pads:add(pad, x - u, z - v, x + u, z + v)
end
platform(435, 3465, 335, 284, 0, 125)
platform(-3520, -700, 236, 196, 0, 150)
-- A gently descending promenade connects the Oststrand shops without lifting the beach.
platform(3112, -2084, 230, 92, 3.64, 130, -0.017)
platform(-963, -6560, 130, 110, 6, 125)
platform(1303, -2413, 35, 40, 0.5, 10)

local function natural(x, z)
    local distance = shore(x, z)
    if distance < 0 then return Water.bed(x, z, distance), distance end
    local y = elevation(x, z, distance)
    local list = pads:at(x, z)
    if list then
        for i = 1, #list do
            local p = list[i]
            local gap = max(abs(x - p.x) - p.w, abs(z - p.z) - p.d)
            if gap < p.blend then
                local level = p.y + (x - p.x) * p.slope
                y = level + (y - level) * fade(gap / p.blend)
            end
        end
    end
    if distance < 30 then y = min(y, Water.level(x, z) + distance * 0.2) end
    return y, distance
end

for _, road in ipairs(Atlas.roads) do
    if road.kind == "main" or road.kind == "local" then
        road.grade = grade(road, natural)
    end
end

for _, lot in ipairs(Atlas.plots) do
    lot.y = natural(lot.x, lot.z)
    if lot.id == "B05" then lot.y = 0 end
    platform(lot.x, lot.z, lot.w + 8, lot.d + 8, lot.y, 36)
end

for _, site in ipairs(buildings) do
    if not site.street and site.kind ~= "terrace" then
        site.y = natural(site.x, site.z)
        if site.y ~= 0 then platform(site.x, site.z, site.w + 6, site.d + 6, site.y, 10) end
    end
end

-- Grade buildings and forecourts together without changing the existing road profiles.
require("games.linden.places.cape.plan").grade(platform, natural, Lanes)
require("games.linden.places.asphalt.plan").level(platform, natural)
local motel = Atlas.targets.motel.origin
local motelHeight = natural(motel.x + 10, motel.z)
platform(motel.x + 10, motel.z, 46, 24, motelHeight, 16)
local station = Atlas.targets.land.origin
platform(station.x - 2, station.z, 20, 20, natural(station.x - 2, station.z), 15)
local atelier = Atlas.targets.havn.origin
platform(atelier.x, atelier.z + 9, 28, 26, natural(atelier.x, atelier.z + 9), 12)
local studio = Atlas.targets.lichtflut.origin
platform(studio.x, studio.z + 11, 36, 34, natural(studio.x, studio.z + 11), 7)
local warehouse = Atlas.targets.speicher.origin
platform(warehouse.x, warehouse.z + 11, 34, 32, natural(warehouse.x, warehouse.z + 11), 12)
for _, site in pairs(require("games.linden.places.stories.sites")) do
    platform(site.x, site.z, 2*site.rx, 2*site.rz, site.y or natural(site.x, site.z), site.blend)
end
require("games.linden.places.fishery.shore").grade(platform, natural)

Summer.grade(platform, natural)
Woodland.grade(platform, natural)
require("games.linden.places.docks.ground").grade(platform, natural)
local market = Atlas.targets.baudi.origin
local function yard(x, z)
    return abs(x - market.x) <= 48 and z >= market.z - 53 and z <= market.z + 33
end

local terrace, paved = require("games.linden.island.terraces")(natural, fade)

local function foundation(x, z)
    local y, distance = natural(x, z)
    if distance < 0 or (abs(x) <= 280 and abs(z) < 230) or yard(x, z) then return y, distance end
    local gap, segment, t = Lanes.nearest(x, z, true)
    if gap < 12 then
        local level = segment.road.grade(segment.start + t)
        y = level + (y - level) * fade((gap - 1.75) / 10.25)
    end
    return terrace(x, z, y, gap), distance, gap
end

-- Set secondary grades after the main roads, shop entrances and farmyards are fixed.
for _, road in ipairs(Atlas.roads) do
    if road.bend then road.profile = grade(road, foundation) end
end

local function roadbed(x, z)
    local y, distance, gap = foundation(x, z)
    if gap and gap > 2 then
        local edge, segment, t = Lanes.bend(x, z)
        if segment and edge < segment.road.bank then
            -- Taper the hillside cuts before they reach either junction.
            local road, along = segment.road, segment.start + t
            local bank = 3.5 + (road.bank-3.5) * fade((min(along, road.meters-along)-38)/34)
            local level = road.profile(along)
            y = y + (level - y) * fade((bank - edge) / (bank - 0.5)) * fade((gap - 2) / 5)
        end
    end
    return y, distance
end

local graded = require("games.linden.island.rows.foundations")(roadbed, fade)
local marsh = require("games.linden.places.marsh.grounds")
graded = marsh.grade(graded, fade, Terrain.sea)

-- Taper the neighbouring hillside foundations outside both motel wings, including grid vertices.
local function coastal(x, z)
    local y, distance = graded(x, z)
    y = Woodland.ranks(x, z, y)
    local gap = max(abs(x - motel.x - 10) - 22, abs(z - motel.z) - 12)
    if gap < 2 then y = motelHeight + (y - motelHeight) * fade(gap / 2) end
    return y, distance
end
local land = Forecourts.grade(coastal, fade)

-- Follow the graded surface right up to the road instead of floating paving over a slope.
local showroom = Atlas.targets.autohaus.origin
local Lots = require("games.linden.berth.lots")
local function forecourt(x, z)
    if abs(x - warehouse.x) <= 16 and z >= warehouse.z - 20 and z <= warehouse.z + 25 then return true end
    if abs(x - studio.x) <= 16 and z >= studio.z - 20 and z <= studio.z + 25 then return true end
    if yard(x, z) or (abs(x - market.x) <= 45 and z > market.z + 30 and z <= market.z + 38) then return true end
    if abs(x - atelier.x) <= 10 and z < atelier.z and z > atelier.z - 18 then return true end
    if Lots.paved(x, z) then return true end
    if x >= showroom.x - 24 and x <= showroom.x + 41 and z >= showroom.z and z <= showroom.z + 16 then return true end
    if abs(z - station.z) <= 6 and x >= station.x and x <= station.x + 23 then return true end
    if abs(x - motel.x - 12) <= 16 and z >= motel.z - 4 and z <= motel.z + 12 then return true end
    return (abs(x - motel.x) <= 3 or abs(x - motel.x - 17) <= 2.4)
        and z >= motel.z + 11 and z <= motel.z + 28
end

local block = require("games.linden.island.blocks")
local function biome(x, z, y, distance)
    if distance < 0 then return "sea" end
    if x > 3000 and Summer.sand(x, z) then return "sand" end
    if forecourt(x, z) or paved(x, z) or Forecourts.paved(x, z, 0) then return "town" end
    local surface = Woodland.surface(x, z) or block(x, z) or marsh.surface(x, z)
    if surface then return surface end
    if distance < 42 + 14 * sin(x / 52 - z / 49) then return "sand" end
    local edge = 0.67 * sin(x / 145 + z / 93) + sin(z / 282) * cos(x / 291) + 0.2 * sin(z / 30 - x / 43)
    if y > 218 + edge * 30 then return "rock" end
    if z < -2250 + edge * 270 or (x < -1400 and z < -1050 + edge * 420)
        or (y > 28 and z > 0) then
        if edge > -1 and distance > 90 and z > -6200 then return "forest" end
    end
    if (z > -2030 and z < -760 and x > -1480 and x < 1280)
        or (z > 720 and z < 2600 and abs(x) < 1450 and y < 24) then return "field" end
    return "grass"
end

-- Height, ground cover and the signed distance to the shore, negative at sea.
function Terrain.sample(x, z)
    if z > 10000 then return Grounds.sample(x, z) end
    local y, distance = land(x, z)
    return y + Asphalt.excavation(x, z), biome(x, z, y, distance), distance
end

-- The corner of the rendered triangle below a point, the rise along both legs per metre and the way from the corner.
local function triangle(x, z, sample)
    local step = Terrain.step
    local a, b = math.floor(x / step) * step, math.floor(z / step) * step
    if x - a + z - b > step then a, b, step = a + step, b + step, -step end
    local h = sample(a, b)
    return h, (sample(a + step, b) - h) / step, (sample(a, b + step) - h) / step, x - a, z - b
end

-- Barycentric interpolation uses the same diagonal as the rendered grid on every machine.
function Terrain.interpolate(x, z, sample)
    local h, gx, gz, u, v = triangle(x, z, sample)
    return h + gx * u + gz * v
end

-- The chassis and its four corners repeatedly hit the same immutable grid vertices.
-- Reuse an 8 by 8 window without retaining terrain as the vehicle travels across the island.
local function floorHeight(x, z)
    if z <= 10000 then return land(x, z) end
    return Grounds.height(x, z)
end
local nearby = {}
local function contact(x, z)
    local key = (x / Terrain.step) % 8 + 8 * ((z / Terrain.step) % 8)
    local v = nearby[key]
    if not v then
        v = {}
        nearby[key] = v
    end
    if v.x ~= x or v.z ~= z then v.x, v.z, v.y = x, z, floorHeight(x, z) end
    return v.y
end

-- Klint paving stores absolute elevations, including Crown Walk on the bluff.
local Crown = require("games.linden.klint.breakers.crown.site")
local Station = require("games.linden.klint.kcpd.site")

-- The ground floor of a building in Klint, including the flights that start on it.
function Terrain.floor(x,z)
    return z>10000 and (Crown.height(0,x,z) or Station.ground(x,z) or Projects.ground(x,z)) or nil
end

local function surface(x,z,y)
    if z>10000 then
        local ground = Terrain.floor(x,z)
        if ground then return ground end
        y = Quays.height(x,z,y)
        local paving = max(Walk.lift(x,z),Backstreets.lift(x,z))
        y = paving>0 and max(y,paving) or y
        local stair = Stairs.height(x,z)
        return stair and max(y,stair) or y
    end
    return y + Surface.lift(x, z) + Asphalt.rise(x, z)
end

-- A single step asks for the height of the same point several times.
local recent = {}
function Terrain.height(x, z)
    if recent.x ~= x or recent.z ~= z then
        recent.x, recent.z, recent.y = x, z, surface(x,z,Terrain.interpolate(x,z,contact))
    end
    return recent.y
end

-- The way uphill on open ground that is too steep to stand on. The steepest natural hillside has 51 degrees and every path
-- less than 39. Above the limit lie only rock cuts beside roads and the cliffs by the sea, which begin at 59. Paving and
-- floors have no grade of their own.
local steepest = math.tan(math.rad(52))^2
function Terrain.incline(x, z)
    local h, gx, gz, u, v = triangle(x, z, contact)
    local grade = gx * gx + gz * gz
    if grade <= steepest then return end
    h = h + gx * u + gz * v
    if surface(x, z, h) ~= h then return end
    grade = math.sqrt(grade)
    return gx / grade, gz / grade
end

-- A dense local query such as rain only needs to evaluate each shared vertex once.
function Terrain.sampler(bare)
    local rows = {}
    local function vertex(x, z)
        local row = rows[z]
        if not row then
            row = {}
            rows[z] = row
        end
        if not row[x] then row[x] = floorHeight(x, z) end
        return row[x]
    end
    if bare then return function(x, z) return Terrain.interpolate(x, z, vertex) end end
    return function(x, z) return surface(x,z,Terrain.interpolate(x,z,vertex)) end
end

-- Test bridge footprints at the contact point. Interpolating a deck vertex spreads it into open water.
function Terrain.blocked(x, z)
    local y = Terrain.interpolate(x, z, contact)
    if z>10000 and y<0 then
        if Backstreets.lift(x,z)>0 then return false end
        y = Projects.ground(x,z) or Quays.height(x,z,y)
        y = max(y,Stairs.height(x,z) or y)
    end
    return y < Water.level(x, z) + 0.18
end

return Terrain
