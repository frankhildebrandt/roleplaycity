-- Two people who open handcuffs without asking, one behind the houses of each island. Nobody in cuffs gets on the ferry.
-- They take cash, and whoever has less gives what is there.
local Atlas = require("games.linden.island.atlas")
local Locksmith = {reach = 1.9, seconds = 15, price = 8000}

local yard = Atlas.targets.gaengeviertel.origin
local c, s = math.cos(math.rad(yard.yaw)), math.sin(math.rad(yard.yaw))

-- "x" and "z" name the spot of the feet. The looks are those of people who have stood there for years.
Locksmith.list = {
    {name = "Hinnerk Blech", x = yard.x + c * 12.04 - s * 26.45, z = yard.z - s * 12.04 - c * 26.45, yaw = math.rad(yard.yaw) + 1.1},
    {name = "Odile Marsh", x = 266.6, z = 11926.1, yaw = math.pi},
}

function Locksmith.near(player)
    if (player.state.floor or 0) ~= 0 or player.state.car then return end
    for _, post in ipairs(Locksmith.list) do
        if (player.x - post.x)^2 + (player.z - post.z)^2 < Locksmith.reach^2 then return post end
    end
end

-- Both are as solid as anybody else. There is room to walk around them.
function Locksmith.stand(objects)
    local girth, half = 0.38, objects.size / 2
    for _, post in ipairs(Locksmith.list) do
        local u, v, r = post.x + half, post.z + half, girth / 2
        objects.solids:add({x = post.x, y = 0, z = post.z, w = girth, d = girth, h = 1.75, rx = r, rz = r, volume = true},
            u - r, v - r, u + r, v + r)
    end
end

return Locksmith
