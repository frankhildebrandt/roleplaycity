-- List each static model once per placement, including the shared hotel floor once per tower.
package.path = "./?/init.lua;"..package.path
local objects = require("games.linden").layout.objects
local counts, ids = {}, {}
local function count(item)
    local id = item.shape.id
    if not counts[id] then ids[#ids+1] = id end
    counts[id] = (counts[id] or 0)+1
end

for _,item in ipairs(objects.all) do
    if item.z>10000 then count(item) end
end
for _,hotel in pairs(objects.hotels) do
    for _,item in ipairs(hotel.items) do count(item) end
end
table.sort(ids)
for _,id in ipairs(ids) do print(id,counts[id]) end
