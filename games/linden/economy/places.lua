local targets = require("games.linden.island.atlas").targets
local Places = {}

-- Targets are the actual registers, counters and reception desk, in metres from the venue threshold.
local function counter(id, x, z, label, stock)
    local site = targets[id]
    local origin = site and site.origin or {x = 0, z = 0, yaw = 0}
    local c, s = math.cos(math.rad(origin.yaw)), math.sin(math.rad(origin.yaw))
    local place = {
        id = id, name = site and site.name or "Café Linde", label = label, stock = stock,
        x = origin.x + c*x + s*z, z = origin.z - s*x + c*z,
    }
    Places[#Places+1], Places[id] = place, place
end

counter("cafe", .88, -7.52, "Kasse am Lindenkai", {"pastry", "coffee", "water"})
counter("shop", 3.94, -1.886, "Kasse rechts · Bankservice", {"water", "apple", "bread", "pack"})
counter("restaurant", -2.52, -2.04, "Empfang links", {"stew", "water", "coffee"})
counter("kneipe", -.75, -6.66, "Zapfhahn am Tresen", {"beer", "spirit", "water"})
counter("gaengeviertel", -16.619, -23.756, "Seilerei · am Tresen", {"haze", "spark", "tide"})
counter("motel", 0, -4.675, "Rezeption · Schließfach", {"locker"})
Places.shop.bank = true

function Places.bank(id)
    return type(Places[id]) == "table" and Places[id].bank
end

function Places.at(world, player)
    local state = player.state
    if (state.floor or 0) ~= 0 or state.car or state.climb or state.lift or state.bed or state.ragdoll then return end
    for _, site in ipairs(Places) do
        if (site.x-player.x)^2 + (site.z-player.z)^2 <= 2.4^2 then
            local eyes = world:height(player.x, player.z) + (state.sitting and 1.18 or 1.57)
            local target = {x = site.x, z = site.z, y = world:height(site.x, site.z) + 1.58}
            if world:trace({x = player.x, z = player.z, y = eyes}, target) == 1 then return site.id end
        end
    end
end

return Places
