-- Air conditioners in the windows of tenements and housing blocks, and what runs down the wall below them.
local M = require("games.linden.scenery.materials")
local Masonry = require("games.linden.klint.houses.masonry")
local Units = {width=0.96}
local iron = M.iron+0x2d3132
local shares = {tenement=240,estate=330}
local casings = {M.exterior(M.concrete)+0xa49a86,M.exterior(M.concrete)+0xb9b4a6,M.exterior(M.concrete)+0x8b8674}
local wood = M.exterior(M.planks)+0x73593b

-- Names what stands in this window: a unit, boards or nothing. A floor counts from one, like its columns from the left.
function Units.at(b,floor,column,offset)
    local share = shares[b.style]
    if not share then return end
    local key = b.seed+floor*83+column*3+math.floor(offset)
    if key%7==0 or Masonry.roll(key)<share then return "unit",key end
    if b.style=="tenement" and not b.residents and key%47==9 then return "boards",key end
    return nil,key
end

-- High above the street the grille cannot be made out.
function Units.draw(k,x,y,z,key,high)
    local s,casing = z>0 and 1 or -1,casings[key%#casings+1]
    if k.detail>0 or high then
        k:box(x,y+0.22,z+s*0.24,0.91,0.48,0.56,casing)
        if not high then k:panel(x,y+0.22,z+s*0.53,0.66,0.31,iron) end
        return
    end
    k:box(x,y+0.29,z+s*0.28,Units.width,0.52,0.54,casing)
    for i=1,4 do k:panel(x,y+0.07+0.087*i,z+s*0.56,0.82,0.04,iron) end
end

-- Water from the unit and the ends of old sills leaves tapering streaks.
function Units.streak(k,x,y,z,w,key,wall)
    local s = z>0 and 1 or -1
    local length,at,half = 0.62+key%5*0.13,x+(key%3-1)*w*0.3,s*(0.09+key%4*0.03)
    k:tri(at+half*0.3,y-length,z+s*0.014,at+half,y,z+s*0.014,at-half,y,z+s*0.014,Masonry.shade(wall,0.76))
end

-- The last boarded windows of an empty flat.
function Units.boards(k,x,y,z,w)
    for i=1,3 do
        k:box(x,y-0.91+0.46*i,z+(z>0 and 1 or -1)*0.11,w+0.41,0.21,0.064,wood,(i-2)*0.06)
    end
end

return Units
