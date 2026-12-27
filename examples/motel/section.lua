-- Feed the exact game transforms to the optional Blender cutaway.
package.path = "./?.lua;./?/init.lua"
local objects = require("engine.world.objects").new(48, function() return 0 end)
require("games.linden.placements.motel")(objects, {x = -6, z = 0}, {"duene", "reede"})

for _, item in ipairs(objects.all) do
    print(item.shape.id, item.x, -item.z, item.y, item.yaw, item.scale)
end
