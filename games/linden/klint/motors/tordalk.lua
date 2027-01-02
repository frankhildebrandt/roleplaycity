-- The sports cars of Tordalk at Halcyon Motors, two of them before its windows with the nose to the street. They join the fleet last, so all others keep their IDs.
local Sites = require("games.linden.klint.motors.sites")
local list = {}

for _, site in ipairs(Sites) do
    if site.kind == "classic" then
        for _, car in ipairs({{18, 30, -9.2, 76}, {19, 8, -6, 155}, {20, -8, -6, -155}}) do
            local kind, right, back, turn = unpack(car)
            local x, z = Sites.point(site, right, back)
            list[#list+1] = {x = x, z = z, yaw = (site.turn + turn + 180) % 360 - 180, kind = kind, marked = true}
        end
    end
end

return list
