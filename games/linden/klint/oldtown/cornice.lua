local Paint = require("games.linden.scenery.traces.paint")
local Masonry = require("games.linden.klint.oldtown.masonry")

-- Consoles carry the crown. Some tinsmiths set a few large ones between the windows, others a close row of small blocks.
local function consoles(k,b,p,y,z,color)
    local fine = math.floor(b.seed/37)%3==0
    local count = math.max(2,math.floor(b.w/p.pitch))*(fine and k.detail<2 and 3 or 1)
    local w,h = fine and 0.15 or 0.21,fine and 0.3 or 0.76
    local at = y+0.55-h/2
    for i=0,count do
        local x = (i/count-0.5)*(b.w-0.5)
        if k.detail<2 and not fine then k:box(x,at,z+0.43,w,h,0.4,color)
        else Paint.face(k,x,at,z+0.6,w,h,color) end
    end
end

-- A pressed metal cornice closes the front above the top windows. The outline stays the same from every distance.
return function(k,b,p,y)
    local z = b.d/2
    local color = math.floor(b.seed/59)%2==0 and p.paint or p.trim
    y = y or b.h
    if k.detail>2 then
        Masonry.ledge(k,0,y+0.63,z,b.w+0.52,0.17,0.74,color)
        return Paint.face(k,0,y+0.12,z+0.25,b.w+0.24,0.86,color)
    end
    k:box(0,y+0.63,z+0.27,b.w+0.52,0.17,0.94,color)
    k:box(0,y+0.125,z+0.1,b.w+0.24,0.85,0.3,color)
    consoles(k,b,p,y,z,color)
    if k.detail==0 then k:box(0,y-0.2,z+0.29,b.w+0.34,0.09,0.1,color) end
end
