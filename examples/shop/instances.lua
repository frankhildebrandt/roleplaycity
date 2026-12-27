-- Feed the exact demo placement transforms to Blender, with the entrance as the local origin.
package.path = "./?.lua;./?/init.lua;" .. package.path
local demo = require("games.shop")
local origin = demo.entrance
local height = demo.layout.terrain.height(origin.x, origin.z)
for _, item in ipairs(demo.layout.objects.all) do
    local x, y = item.x - origin.x, origin.z - item.z
    local id = item.shape.id
    if id:match("^shop_") or (id == "bank" and math.abs(x) < 7 and math.abs(y) < 2) then
        print(id, x, y, item.y - height, item.yaw, item.scale)
    end
end
