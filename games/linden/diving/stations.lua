local sites = require("games.linden.places.dives")
local Terrain = require("games.linden.island.terrain")
local Stations = {}

-- Keep an open lane between the arrival square and the buoy. Local +Z faces the shore.
for index, site in ipairs(sites) do
    local c, s = math.cos(site.yaw), math.sin(site.yaw)
    local x, z = site.x - 3.2*c + 3.5*s, site.z - 3.2*s - 3.5*c
    Stations[index] = {site = site, number = index, x = x, y = Terrain.height(x, z), z = z,
        yaw = -site.yaw, cos = c, sin = -s, w = 2.7, h = 2.8, d = 0.96, volume = true}
end

function Stations.near(player, radius)
    if (player.state.floor or 0) ~= 0 then return end
    for _, rack in ipairs(Stations) do
        if (rack.x-player.x)^2 + (rack.z-player.z)^2 < radius^2 then return rack end
    end
end

function Stations.rental(player)
    local state = player.state
    if state.depth or state.carry or state.lift or state.climb or state.sitting or state.bed
        or state.car or state.activity or state.ragdoll or state.device then return end
    return Stations.near(player, 2.6)
end

function Stations.mooring(player, radius)
    for _, site in ipairs(sites) do
        local p = site.dive
        local d2 = (p.x-player.x)^2 + (p.z-player.z)^2
        if d2 < radius^2 then return site, math.sqrt(d2) end
    end
end

return Stations
