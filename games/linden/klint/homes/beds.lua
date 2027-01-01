local Beds = require("games.linden.rest.beds")
local Stock = require("games.linden.klint.homes.stock")
local Storeys = require("games.linden.klint.homes.storeys")
-- Snapshots carry bed numbers up to 1984. The island takes the lowest, the hotels end at 1720.
local first,storey = 1741,40
local HomeBeds = {}
local owner

-- Only a home whose site asks for it reserves numbers.
local function home()
    if owner==nil then
        owner = false
        for _,b in ipairs(Stock.all()) do
            if b.site.rest then
                assert(not owner,"The numbers suffice for one home")
                owner = b
            end
        end
    end
    return owner
end

local function list(objects,b,n)
    local level = Storeys.get(objects,b,n)
    if not level.beds then
        level.beds = Beds.collect(level.items,first-1+n*storey)
        assert(#level.beds<=storey,b.id)
    end
    return level.beds
end

-- The beds on the storey of this person, or nil away from the home.
function HomeBeds.near(objects,player)
    local b = player.z>10000 and home()
    if not b or Stock.at(player.x,player.z)~=b then return end
    local n = player.state.floor or 0
    return n<=b.top and list(objects,b,n) or nil
end

function HomeBeds.get(objects,id)
    if id<first then return end
    local b,n = home(),math.floor((id-first)/storey)
    return b and n<=b.top and list(objects,b,n)[(id-first)%storey+1] or nil
end

return HomeBeds
