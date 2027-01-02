local targets = require("games.linden.island.atlas").targets
local Terminals = require("games.linden.island.terminals")
local Night = require("games.linden.doors.night")
local Places = {}

-- Targets are the actual registers, counters and reception desk, in metres from the venue threshold.
local function counter(id, x, z, label, stock)
    local site = targets[id]
    local origin = site and (site.house or site.origin) or {x = 0, z = 0, yaw = 0}
    local c, s = math.cos(math.rad(origin.yaw)), math.sin(math.rad(origin.yaw))
    local place = {
        id = id, name = site and site.name or "Café Linde", label = label, stock = stock,
        x = origin.x + c*x + s*z, z = origin.z - s*x + c*z,
    }
    Places[#Places+1], Places[id] = place, place
end

counter("cafe", .88, -7.52, "Kasse am Lindenkai", {"pastry", "coffee", "water"})
counter("shop", 3.94, -1.886, "Kasse rechts · Bankservice", {"water", "apple", "bread", "pack", "shopping"})
counter("restaurant", -2.52, -2.04, "Empfang links", {"stew", "water", "coffee"})
counter("pizzeria", 1.29, -7.30, "Pizza zum Mitnehmen", {"moewenrot", "sturmflut", "deichgruen", "leuchtfeuer", "food"})
counter("lindwurm", -4.35, -4.35, "Theke vor der Schubladenwand", {"bandage", "salve", "tablets", "antibiotic", "seeruh", "windstille", "tiefblau", "water"})
counter("kneipe", -.75, -6.66, "Zapfhahn am Tresen", {"beer", "spirit", "water"})
counter("gaengeviertel", -16.619, -23.756, "Seilerei · am Tresen", {"haze", "spark", "tide", "rope"})
counter("motel", 0, -9.055, "Rezeption · Schließfach", {"locker"})
counter("krankenhaus", 0, -2.89, "Empfang · Sanitätsbedarf", {"bandage", "defi"})
counter("klintrook", 3, -3, "Kasse rechts", {"water", "apple", "bread", "coffee", "pack", "shopping"})
counter("klintmorrow", -3, -3, "Empfang links", {"stew", "water", "coffee", "beer"})
-- The desk in the lobby of the hospital in Klint, seen from the waiting area.
local clinic = {id = "klinthospital", name = "East Cut Medical Center", label = "Empfang · Sanitätsbedarf",
                x = 667, z = 11851.86, stock = {"bandage", "defi"}}
Places[#Places+1], Places[clinic.id] = clinic, clinic
for _, file in ipairs({"stores", "community.stores", "gateway.stores"}) do
    for _, site in ipairs(require("games.linden.klint." .. file)) do
        if site.stock then
            local till = site.till or 3
            counter(site.id, till, site.counter or -3, site.label or till<0 and "Kasse links" or "Kasse rechts", site.stock)
            Places[site.id].pawn = site.pawn
        end
    end
end
for _, site in ipairs(require("games.linden.klint.airport.concessions")) do
    if site.stock then Places[#Places+1], Places[site.id] = site, site end
end
for _, name in ipairs({"beach", "tides"}) do
    local bar = require("games.linden.klint." .. name .. ".bar")
    Places[#Places+1], Places[bar.id] = bar, bar
end
Places.shop.bank = true

for _, box in ipairs(Terminals) do
    local site = targets[box.destination]
    local side = box.offset < 0 and "links" or "rechts"
    local place = {
        id = "atm" .. site.id, name = "Inselbank · " .. site.name,
        label = "Draußen " .. side .. " vom Eingang", stock = {}, bank = true,
        x = box.x, z = box.z + box.d / 2 + .08, destination = site.id,
    }
    Places[#Places+1], Places[place.id] = place, place
end

local atm = require("games.linden.klint.airport.atm")
Places[#Places+1], Places[atm.id] = atm, atm

for _, machine in ipairs(require("games.linden.klint.airport.vending")) do
    Places[#Places+1], Places[machine.id] = machine, machine
end

for _, bar in ipairs(require("games.linden.klint.clubs.bars")) do
    counter(bar.id, bar.x, bar.z, bar.label, bar.stock)
    Places[bar.id].bar = bar
end

-- The hatches sell the same goods while the shop door is locked.
for _, shop in ipairs(Night) do
    local hatch = shop.hatch
    local place = {id = shop.id .. "night", name = shop.name, label = hatch.label, stock = Places[shop.id].stock,
                   night = shop, x = hatch.x + 0.15 * hatch.nx, z = hatch.z + 0.15 * hatch.nz}
    Places[#Places+1], Places[place.id] = place, place
end

function Places.bank(id)
    return type(Places[id]) == "table" and Places[id].bank
end

local function inFront(site, dx, dz)
    if site.bar then return site.bar.serves(dx, dz) end
    if site.cabinet then return dz > 0 and math.abs(dx) <= 0.7 and dz <= 1.6 end
    if site == atm then return dz > 0 end
    return not site.destination or dz < 0
end

-- HUD hints can check a short list. Purchases always consider every register.
function Places.at(world, player, candidates)
    local state = player.state
    if (state.floor or 0) ~= 0 or state.car or state.climb or state.lift or state.bed or state.ragdoll then return end
    local nearest, distance = nil, 2.4^2
    for _, site in ipairs(candidates or Places) do
        local dx, dz = site.x - player.x, site.z - player.z
        local d = dx*dx + dz*dz
        if d <= distance and inFront(site, dx, dz) and (not site.night or Night.closed(world, site.night)) then
            local eyes = world:height(player.x, player.z) + (state.sitting and 1.18 or 1.57)
            local target = {x = site.x, z = site.z, y = world:height(site.x, site.z) + 1.58}
            if world:trace({x = player.x, z = player.z, y = eyes}, target) == 1 then
                nearest, distance = site.id, d
            end
        end
    end
    return nearest
end

return Places
