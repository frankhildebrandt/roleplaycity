-- Everything large that moves in its place: the bike lifts of Highside Cycles and the doors of the garages for rent.
local parts = {require("games.linden.klint.motors.highside.hoist_view"), require("games.linden.scenery.gardens.doors")}
local Machines = {}
Machines.__index = Machines

function Machines.new()
    local self = setmetatable({}, Machines)
    for i, part in ipairs(parts) do self[i] = part.new() end
    return self
end

function Machines:update(world, eye, time, lod, tiles)
    for _, part in ipairs(self) do part:update(world, eye, time, lod, tiles) end
end

function Machines:draw(renderer)
    for _, part in ipairs(self) do part:draw(renderer) end
end

return Machines
