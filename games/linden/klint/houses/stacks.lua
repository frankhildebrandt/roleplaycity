-- Balconies on the closed floors of a residential tower, above those of the flats that can be entered.
local M = require("games.linden.scenery.materials")
local Stacks = {}
local slab,rail = M.concrete+0xc6b79f,M.iron+0x6d7472

-- The first floor with terrace doors names the columns. A balcony reaches one bay further, at the last bay one back.
local function columns(cuts,bays)
    local lowest
    for floor in pairs(cuts) do lowest = math.min(lowest or floor,floor) end
    local list = {}
    for column in pairs(lowest and cuts[lowest] or {}) do
        list[#list+1] = ((column==bays.count and column-0.5 or column+0.5)-(bays.count+1)/2)*bays.gap
    end
    return list
end

-- The open floors draw their own balconies up to the third level of detail.
function Stacks.draw(face,b,bays,low)
    local k,cuts = face.kit,face.offset>0 and b.cuts.front or b.cuts.rear
    local s,w = face.offset>0 and 1 or -1,2*bays.gap-0.5
    for _,x in ipairs(columns(cuts,bays)) do
        for floor=2,bays.floors do
            if k.detail==3 or not cuts[floor] then
                local y = low+(floor-1)*bays.step
                k:box(x,y-0.1,face.offset+s*0.75,w,0.2,1.5,slab)
                k:box(x,y+0.53,face.offset+s*1.46,w,0.94,0.08,rail)
                for t=-1,1,2 do k:box(x+t*(w/2-0.04),y+0.53,face.offset+s*0.72,0.08,0.94,1.4,rail) end
            end
        end
    end
end

return Stacks
