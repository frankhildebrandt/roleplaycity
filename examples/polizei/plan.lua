-- Feed the real instance transforms to the optional Blender studio. Heights stay in metres.
package.path = "./?.lua;./?/init.lua"
local objects = require("engine.world.objects").new(48, function() return 0 end)
local origin = {x = 0, z = 0}

if arg[1] == "platz" then
    local game = require("games.polizei")
    objects, origin = game.layout.objects, game.sites.stadt
elseif arg[1] == "trakt" then
    local Doors = require("games.linden.placements.polizei.tueren")
    Doors.enable(objects, 1)
    require("games.linden.placements.polizei.gewahrsam")(objects:group({x = -2.84, z = 11.32}))
    Doors.display({objects = objects, open = {[objects.polizeiDoors[2].id] = true}})
else
    require("games.linden.placements.polizei")(objects, arg[1], origin)
end

local ground = objects.height(origin.x, origin.z)
for _, item in ipairs(objects.all) do
    local x, z = item.x - origin.x, item.z - origin.z
    if math.abs(x) < 40 and math.abs(z) < 40 then
        print(item.shape.id, x, -z, item.y - ground, item.yaw, item.scale)
    end
end
