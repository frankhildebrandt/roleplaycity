-- An independent instance of Lindenholm with its own placement index and spawn.
local Linden = require("games.linden")
local placements = require("games.linden.placements.base")()
local build = require("games.linden.placements.shop")
local entrance = {x = -238, z = 72, yaw = 0}
local garden = placements:group(entrance)
garden:row("kiefer", {x = -10.6, z = -1, count = 3, dz = -6.5, scale = 1.14})
garden:row("kiefer", {x = 10.7, z = -4, count = 2, dz = -7, scale = 0.94})
garden:place("kiefer", {x = -4.5, z = -19, yaw = 117})
garden:place("kiefer", {x = 3, z = -21, yaw = 35, scale = 1.28})
for _, z in ipairs({-15.6, -13.2, -10.8, 1.2, 3.6, 6, 8.4}) do
    garden:row("shop_pflaster", {x = -8.4, z = z, count = 8, dx = 2.4})
end
for _, x in ipairs({-8.4, -6, 6, 8.4}) do
    garden:row("shop_pflaster", {x = x, z = -1.2, count = 4, dz = -2.4})
end
garden:place("bank", {x = 3.08, z = 1.04})
local demo = setmetatable({
    id = "shop", title = "Lindenholm · Korn & Koje", entrance = entrance,
    lights = build(placements, entrance), layout = Linden.layout.withObjects(placements),
}, {__index = Linden})

function demo.spawn(id, name)
    local player = Linden.spawn(id, name)
    player.x, player.z = entrance.x + player.x, entrance.z + player.z + 1.7
    return player
end

return demo
