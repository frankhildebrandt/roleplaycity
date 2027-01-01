local design = require("games.linden.klint.oldtown.design")
local Lamps = {}

-- Height, distance from the wall, reach, colour and power of the fixtures in portals.lua.
local lobby = {2.5,0.95,4.8,0xf8c587,0.72}
local doors = {
    lobby=lobby, side=lobby,
    freight={3.05,1,5.2,0xffd697,0.85}, workshop={3.05,1.5,6.4,0xffd895,1},
}

-- Where the front door sits along the street front.
function Lamps.door(b,p)
    return p.entrance=="side" and (b.seed%2==0 and 1 or -1)*(b.w/2-2.04) or 0
end

-- Shops and rebuilt houses bring their own lights, and sheds have none.
function Lamps.lights(renderer,cell,power)
    if power<=0 then return end
    for _,b in ipairs(cell.oldtown or {}) do
        if not (b.rebuilt or b.home or b.shed or b.shop) then
            local _,p = design(b)
            local y,out,reach,color,level = unpack(doors[p.entrance] or lobby)
            local x,z,c,s = Lamps.door(b,p),b.d/2+out,math.cos(b.yaw),math.sin(b.yaw)
            renderer:light(b.x+x*c+z*s,b.y+y,b.z+z*c-x*s,reach,color,level*power)
        end
    end
end

return Lamps
