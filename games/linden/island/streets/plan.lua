local Atlas = require("games.linden.island.atlas")
local Refuges = require("games.linden.island.streets.refuges")
local bays = require("games.linden.vehicles.parking")
local Plan = {roads = {}, byRoad = {}, bends = {}}
local targets = Atlas.targets

-- Stations follow increasing world X or Z, independent of the direction of travel.
-- A driveway is {side, station, clear half-width}. Side +1 is south or east.
local town = {
    [-110] = {cross = {targets.krankenhaus.x, targets.seide.x}, drives = {{-1, bays[7].x, 2.15}}},
    [-42] = {cross = {1, targets.stadt.x}, drives = {{-1, bays[3].x, 2.45}}, setts = {-42, 25}, cover = {5.7, -1.2}},
    [12] = {cross = {-24, 24, targets.shop.x}, drives = {{1, bays[1].x, 3.8}, {-1, bays[2].x, 3.2}}, cover = {28.5, -0.75}},
    [61] = {cross = {-13}},
    [128] = {cross = {68}},
}
local streets = {
    ["Stadtring West"] = {from = -220, to = 222, marked = true, cross = {100}, cover = {-153, -1.55}},
    ["Am Fährkai"] = {from = 3352, to = 3581, marked = true, cross = {3410, targets.posten.z},
                       drives = {{1, bays[10].z, 2.5}}, cover = {3508, -1.35}},
    ["Kaiweg"] = {cross = {targets.fundstueck.x, targets.mohn.x}, drives = {{1, 389, 3}, {1, 458, 3}}},
    ["Werft"] = {drives = {{1, 3415, 3}, {-1, 3514, 3}}},
    ["Hafenbecken"] = {drives = {{-1, 3415, 3}, {1, 3514, 3}}},
    ["Westbogen"] = {from = -301, to = -192, slope = true, cross = {targets.baudi.x},
                     drives = {{-1, -279.5, 5.8}, {-1, -262.32, 4.5}, {-1, -223.68, 4.5}}},
    ["Osttor"] = {from = 208, to = 270, slope = true, cross = {targets.waescherei.x},
                  drives = {{-1, 232, 4.1}, {-1, bays[4].x, 3.1}}},
    ["Fischerweg"] = {from = -3587, to = -3450, slope = true, cross = {targets.kneipe.x, targets.stich.x, targets.speicher.x},
                      setts = {-3573, -3516}, cover = {-3557, 0.65}, drives = {{-1, bays[9].x, 2.5}, {-1, -3468, 3.5}}},
    ["Seestraße"] = {from = 3080, to = 3232, slope = true, cross = {targets.motel.x, targets.havn.x, 3217},
                    drives = {{-1, bays[8].x, 2.6}}},
    ["Uferallee"] = {from = -2082, to = -2048, slope = true},
    ["Talstraße"] = {from = -1604, to = -1550, slope = true, cross = {-1559}, marked = true},
    ["Mühlenweg"] = {from = -1530, to = -1442, slope = true, marked = true, cross = {targets.land.z},
                     drives = {{-1, -1503, 3.4}}},
}

-- Town streets are single straight spans. On long roads select the straight through the town.
local function alignment(road, spec)
    local mid = spec.from and (spec.from + spec.to) / 2
    for i = 2, #road.points do
        local a, b = road.points[i - 1], road.points[i]
        local horizontal = a.z == b.z
        local u, v = horizontal and a.x or a.z, horizontal and b.x or b.z
        local lo, hi = math.min(u, v), math.max(u, v)
        if (horizontal or a.x == b.x) and (not mid or mid >= lo and mid <= hi) then
            return horizontal, horizontal and a.z or a.x, spec.from or lo, spec.to or hi
        end
    end
    error("No straight through " .. road.name)
end

for _, road in ipairs(Atlas.roads) do
    local first = road.points[1]
    local spec = streets[road.name]
    if road.name == "Altstadt" then spec = town[first.z] end
    if road.bend then
        Plan.bends[#Plan.bends + 1] = road
    elseif spec or road.kind == "street" then
        spec = spec or {}
        local horizontal, axis, a, b = alignment(road, spec)
        local r = {
            road = road, horizontal = horizontal, axis = axis, a = a, b = b,
            radius = road.width / 2, slope = spec.slope, setts = spec.setts, drives = spec.drives, cover = spec.cover,
            marked = spec.marked, refuge = Refuges.stations[road.name], cross = spec.cross or {},
            quay = road.name == "Altstadt" and first.z == 12,
        }
        Plan.roads[#Plan.roads + 1] = r
        Plan.byRoad[road] = r
    end
end

function Plan.point(r, t, offset)
    if r.horizontal then return t, r.axis + offset end
    return r.axis + offset, t
end

function Plan.contains(road, x, z)
    local r = Plan.byRoad[road]
    if not r then return false end
    if road.kind == "street" then return true end
    local t = r.horizontal and x or z
    return t >= r.a and t <= r.b
end

require("games.linden.island.gardens.garages").lower(Plan.roads)
return Plan
