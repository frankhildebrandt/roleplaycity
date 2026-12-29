-- Saloon coordinates in metres. Both the upholstery and the seated rig use this floor.
local places = {}

local function add(x, floor, z)
    places[#places+1] = {x = x, floor = floor, z = z}
end

for i = 0, 3 do
    local z = -1.12 + i*0.777
    add(-0.864, 0.399, z)
    add(-0.428, 0.399, z)
    if i < 2 then add(0.857, 0.399, z) end
end
for i = 0, 2 do
    local z = 2.179 + i*0.734
    add(-0.826, 0.945, z)
    if i == 2 then
        add(-0.277, 0.945, z)
        add(0.277, 0.945, z)
    end
    add(0.826, 0.945, z)
end

return places
