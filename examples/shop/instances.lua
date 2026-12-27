-- Feed the exact demo placement transforms to Blender, with the entrance as the local origin.
package.path = "./?.lua;./?/init.lua;" .. package.path
local demo = require("games.shop")
local origin = demo.entrance
local height = demo.layout.terrain.height(origin.x, origin.z)
for _, item in ipairs(demo.layout.objects.all) do
    local x, y = item.x - origin.x, origin.z - item.z
    if math.abs(x) < 7 and y > -2 and y < 16 then
        print(item.shape.id, x, y, item.y - height, item.yaw, item.scale)
    end
end
