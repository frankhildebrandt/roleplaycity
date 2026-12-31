local Stock = require("games.linden.klint.homes.stock")
local Storeys = require("games.linden.klint.homes.storeys")
local Ahead = {near=300,far=340}
Ahead.__index = Ahead

function Ahead.new()
    return setmetatable({levels={}},Ahead)
end

-- A row of city cells loads at once and needs all its ground floors. Furnish them on the way there, one per frame.
function Ahead:update(objects,player)
    local ready = true
    for _,b in ipairs(Stock.all()) do
        local gap = math.max(math.abs(b.x-player.x),math.abs(b.z-player.z))
        if gap>Ahead.far then self.levels[b] = nil
        elseif ready and gap<Ahead.near and not self.levels[b] then
            ready = Storeys.loaded(objects,b,0)~=nil
            self.levels[b] = Storeys.get(objects,b,0)
        end
    end
end

return Ahead
