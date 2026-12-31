local venues = {unpack(require("games.linden.island.venues"))}
for _, site in ipairs(require("games.linden.klint.salons.sites")) do
    if site.service == "salon" then venues[#venues+1] = site end
end
for _, site in ipairs(require("games.linden.klint.stores")) do venues[#venues+1] = site end
for _, site in ipairs(require("games.linden.klint.community.stores")) do venues[#venues+1] = site end

for _, site in ipairs(require("games.linden.klint.airport.concessions")) do
    if site.service then venues[#venues+1] = site end
end

local editors = {salon = true, shop = true, tailor = true}

-- Test the sales floor and a workshop behind it in the same local coordinates used for model placement.
return function(player)
    if (player.state.floor or 0) ~= 0 then return end
    for _, site in ipairs(venues) do
        if editors[site.service] then
            local origin = site.origin
            local angle = math.rad(origin.yaw)
            local dx, dz = player.x - origin.x, player.z - origin.z
            local x = dx * math.cos(angle) - dz * math.sin(angle)
            local z = dx * math.sin(angle) + dz * math.cos(angle)
            if site.workshop and site.workshop.covers(x, z) then return "tailor", site.workshop end
            local salon = site.service == "salon"
            if site.sales then
                if site.sales(x, z) then return site.service, site end
            elseif math.abs(x) < (salon and 6.7 or 9.7) and z < -0.35 and z > (salon and -12.7 or -17.7) then
                return site.service, site
            end
        end
    end
end
