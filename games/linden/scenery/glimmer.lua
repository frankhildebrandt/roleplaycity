-- Takes the place of a renderer to list the lamps in the open of a distant patch, five numbers for each.
local Glimmer = {}
Glimmer.__index = Glimmer

function Glimmer.new()
    return setmetatable({}, Glimmer)
end

function Glimmer:light(x, y, z, _, color, power, open)
    if not open then return end
    for _, value in ipairs({x, y, z, color, power}) do self[#self + 1] = value end
end

return Glimmer
