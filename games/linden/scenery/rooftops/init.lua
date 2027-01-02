-- Roofs from a few shared pieces. A programme names the roofing and the pieces in the order of their importance. The seed
-- alone decides the places, so every level, every client and every collider sees the same roof.
local dice = require("games.linden.scenery.rooftops.dice")
local Layout = require("games.linden.scenery.rooftops.layout")
local Roofing = require("games.linden.scenery.rooftops.roofing")
local Spot = require("games.linden.scenery.rooftops.spot")
local Rooftops = {}

-- An entry of the programme is a piece with wishes for its place. A chance leaves it out on some roofs, follow puts it
-- next to the piece before it.
function Rooftops.plan(field,blocked,programme,seed)
    local roll = dice(seed)
    local layout,list,last = Layout.new(field,blocked,roll),{},nil
    for _,entry in ipairs(programme) do
        if roll()<(entry.chance or 1) then
            local p = entry[1]
            local place = layout:take(p.w,p.d,{edge=entry.edge,near=entry.follow and last,quarter=p.quarter,gap=entry.gap})
            if place then
                place.piece,place.seed = p,seed+31*#list
                list[#list+1],last = place,place
            end
        end
    end
    return list
end

-- The field lies at this height in the frame of the house. The look gives the colours of walls, trim and louvres.
function Rooftops.draw(k,field,y,list,roofing,look,seed)
    if roofing then
        Roofing.draw(Spot.new(k,field.x,y+0.03,field.z),field.w,field.d,roofing,dice(seed+7))
    end
    for _,p in ipairs(list) do
        p.piece.draw(Spot.new(k,p.x,y+0.03,p.z,p.quarter),look,dice(p.seed))
    end
end

return Rooftops
