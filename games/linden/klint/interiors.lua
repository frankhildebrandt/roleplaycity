local Homes = require("games.linden.klint.homes.interior")
local Hotels = require("games.linden.klint.hotels.interior")
local Interiors = {}
Interiors.__index = Interiors

-- Hotels and homes stream their rooms independently. The scene talks to both at once.
function Interiors.new()
    return setmetatable({Hotels.new(),Homes.new()},Interiors)
end

for _,method in ipairs({"update","draw","lights","labels"}) do
    Interiors[method] = function(self,...)
        for _,interior in ipairs(self) do interior[method](interior,...) end
    end
end

function Interiors:visible(actor)
    return self[1]:visible(actor) and self[2]:visible(actor)
end

function Interiors:shows(door)
    return self[1]:shows(door) or self[2]:shows(door)
end

return Interiors
