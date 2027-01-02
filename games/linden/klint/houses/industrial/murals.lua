-- Advertisements painted on blank side walls long ago. The brick shows through the paint, which fades towards
-- the bottom.
local Letters = require("games.linden.klint.houses.industrial.letters")
local Surface = require("games.linden.klint.houses.industrial.surface")
-- The side counts like that of a house which faces south: one is its right end.
local signs = {
    ["6 Beacon Drive"]={side=1,lines={"MERCER","MARINE"},paint=0x2c475c,ink=0xe6cfa2},
    ["12 Mason Street"]={side=1,lines={"HOLT","STRUCTURAL","STEEL"},paint=0xb5a88e,ink=0x2b3336},
    ["3 Blackwater Boulevard"]={side=1,lines={"KENT","FOUNDRY"},paint=0x6e3b30,ink=0xe9cda4},
    ["19 East Cut Avenue"]={side=-1,lines={"BENTON","PRESS"},paint=0x2b2f3b,ink=0xd9a283},
    ["24 Chain Street"]={side=-1,lines={"UNION","GROCERY"},paint=0x74372f,ink=0xdccb9f},
    ["17 Blackwater Boulevard"]={side=1,lines={"CUTLER","COFFEE"},paint=0xa9997c,ink=0x4b3528},
}
local Murals = {floors=3}

function Murals.of(b,side,offset)
    local sign = side and not b.residents and signs[b.address]
    return sign and (offset>0)==(sign.side>0) and sign or nil
end

-- A lot-line wall: flush brick, few openings below and none behind the paint.
function Murals.wall(look,sign)
    return setmetatable({field=look.pier,set=1,head="arch",width=0.4,height=0.58,pitch=4.4,mural=sign,
        belt=false,columns=false,shutter=false,sill=look.ring},{__index=look})
end

local function mixed(a,b,share)
    local color = 0
    for _,unit in ipairs({0x10000,0x100,1}) do
        local u,v = math.floor(a/unit)%256,math.floor(b/unit)%256
        color = color+unit*math.floor(u+(v-u)*share)
    end
    return color
end

function Murals.draw(k,sign,z,width,low,top,wall)
    local high,out = top-low,z>0 and 0.014 or -0.014
    local n,longest = #sign.lines,0
    for _,line in ipairs(sign.lines) do longest = math.max(longest,#line) end
    local paint = Surface.dye(wall,mixed(wall%0x1000000,sign.paint,0.62))
    local ink = Surface.dye(wall,mixed(wall%0x1000000,sign.ink,0.72))
    Surface.sheet(k,0,low+high*0.47,z+out,width*0.9,high*0.86,Surface.shade(wall,0.95),paint)
    local height = math.min(high*0.66/n,width*0.82/(longest*Letters.advance))
    for i,line in ipairs(sign.lines) do
        Letters.draw(k,line,low+high*0.52+((n+1)/2-i)*height*1.24,z+2*out,height,ink)
    end
end

return Murals
