-- Authoring only. Feed the exact game transforms to Blender without a second plan.
package.path = "./?.lua;./?/init.lua"

local Objects = require("engine.world.objects")
local objects = Objects.new(48, function() return 0 end)
require("games.linden.placements.krankenhaus")(objects, {x = 0, z = 0})
for _, item in ipairs(objects.all) do
    print(item.shape.id, item.x, item.y, item.z, item.yaw, item.scale)
end
