local Plan = require("games.linden.klint.homes.plan")
local Profile = require("games.linden.klint.lanes.profile")
local Walk = require("games.linden.klint.sidewalk")
local Aprons = {}

-- The sunken flats of a block stand behind a paved strip: a wide one along the back, two narrow ones at the gables.
-- The narrow ones continue the pavement on its level and reach its edge 12 cm in front of the walls.
function Aprons.block(b)
    if not b.storeys[b.top].below then return {} end
    local top,lap = Walk.slope(Profile.wall)-b.y,0.12
    local list = {{x=0,z=-b.d/2-2.1,w=b.w+7.9,d=4.2,top=top}}
    for side=-1,1,2 do list[#list+1] = {x=side*(b.w/2+1.975),z=lap/2,w=3.95,d=b.d+lap,top=top} end
    return list
end

-- Each garden of a cottage has a lawn with a small terrace at the back door. The terrace stays low enough to walk
-- under the lintel of that door.
function Aprons.garden(s)
    local x,z,w,d = Plan.terrace(s)
    return {x=(s.x1+s.x2)/2,z=(s.z1+s.z2)/2,w=s.x2-s.x1,d=s.z2-s.z1,top=0.022},{x=x,z=z,w=w,d=d,top=0.034}
end

local function cottage(b)
    local list = {}
    for _,s in ipairs(b.plans[0].spaces) do
        if s.kind=="garden" then list[#list+1],list[#list+2] = Aprons.garden(s) end
    end
    return list
end

-- Register the ground around the homes that carries feet, independent of tile streaming.
function Aprons.install(height,homes)
    for _,b in ipairs(homes) do
        local list = b.layout=="block" and Aprons.block(b) or b.layout=="cottage" and cottage(b) or {}
        for _,a in ipairs(list) do
            local x,z = b:point(a.x,a.z)
            height.deck({x=x,z=z,c=b.cos,s=b.sin},a.w,a.d,b.y+a.top)
        end
    end
end

return Aprons
