local site = require("games.linden.klint.salons.sites")[3]
local origin = site.origin
local Cellar = {top=0.012, start=4.5, count=15, run=0.29, rise=0.17, lane=-5.15, width=1.7}
Cellar.finish = Cellar.start+(Cellar.count-1)*Cellar.run
Cellar.base = Cellar.top-Cellar.count*Cellar.rise

-- Include the next terrain vertex beyond each cellar wall, under the sealed ground floor.
function Cellar.bed(x,z)
    if math.abs(x-origin.x)<=7 and z>=origin.z-18 and z<=origin.z-2 then return -2.85 end
end

local function flight(x)
    return math.abs(x-origin.x-Cellar.lane)<=Cellar.width/2
end

-- The stair belongs to the lower layer from the first riser to the bottom landing.
function Cellar.height(level,x,z)
    if level~=site.floor or math.abs(x-origin.x)>site.half then return end
    local depth = origin.z-z
    if depth<site.offset or depth>site.offset+12 then return end
    if flight(x) and depth<Cellar.finish then
        local n = math.max(0,math.floor((depth-Cellar.start)/Cellar.run)+1)
        return Cellar.top-n*Cellar.rise
    end
    return Cellar.base
end

function Cellar.advance(player,previousZ)
    if not previousZ or not flight(player.x) then return end
    local edge = origin.z-Cellar.start
    if previousZ>edge and player.z<=edge then player.state.floor=site.floor
    elseif previousZ<=edge and player.z>edge then player.state.floor=0 end
end

return Cellar
