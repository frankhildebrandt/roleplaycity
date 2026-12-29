-- Feed the same model instances and transforms as the playable courtyard to Blender.
package.path = "./?.lua;./?/init.lua"
local objects = require("engine.world.objects").new(48, function() return 0 end)
require("games.linden.placements.motel")(objects, {x = -10.5, z = 0})

for _, item in ipairs(objects.all) do
    print(item.shape.id, item.x, -item.z, item.y, item.yaw, item.scale)
end
